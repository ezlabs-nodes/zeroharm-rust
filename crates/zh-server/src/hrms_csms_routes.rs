use askama::Template;
use axum::{
    extract::{Path, State},
    http::{HeaderMap, StatusCode},
    response::{Html, IntoResponse, Redirect, Response},
    routing::{get, post},
    Form, Json, Router,
};
use chrono::{Duration, Utc};
use serde_json::{json, Value};
use uuid::Uuid;
use zh_csms::{
    evaluate_pq_score, ml_bridge_status, ContractorRecord, CreateCertificateInput,
    CreateContractorInput, CreateSafetyPlanInput, CsmsCertificateRecord, SafetyPlanRecord,
};
use zh_hrms::{
    face_bridge_status, AttendanceLogRecord, CreateAttendanceInput, CreateEmployeeInput,
    CreateRosterInput, EmployeeRecord, RosterShiftRecord,
};

use crate::{is_read_only_locked, license_chrome, require_session, AppState};

pub fn router() -> Router<AppState> {
    Router::new()
        .route("/hrms", get(hrms_dashboard_get))
        .route("/hrms/employees", post(hrms_employee_create))
        .route("/hrms/roster", post(hrms_roster_create))
        .route("/hrms/attendance", post(hrms_attendance_create))
        .route("/csms", get(csms_dashboard_get))
        .route("/csms/contractors", post(csms_contractor_create))
        .route("/csms/certificates", post(csms_certificate_create))
        .route("/csms/safety-plans", post(csms_safety_plan_create))
        .route("/csms/verify/{code}", get(csms_verify_public_get))
        // Flutter REST API endpoints for HRMS & CSMS
        .route("/api/v1/hrms/employees", get(api_hrms_employees))
        .route("/api/v1/hrms/roster", get(api_hrms_roster))
        .route("/api/v1/hrms/attendance", get(api_hrms_attendance))
        .route("/api/v1/hrms/face/status", get(api_hrms_face_status))
        .route("/api/v1/csms/contractors", get(api_csms_contractors))
        .route("/api/v1/csms/verify/{code}", get(api_csms_verify))
        .route("/api/v1/csms/ml/status", get(api_csms_ml_status))
}

#[derive(Template)]
#[template(path = "modules/hrms_dashboard.html")]
struct HrmsDashboardTemplate {
    app_name: String,
    client_name: String,
    is_read_only: bool,
    face_mode: String,
    employees: Vec<EmployeeRecord>,
    shifts: Vec<RosterShiftRecord>,
    attendance: Vec<AttendanceLogRecord>,
}

#[derive(Template)]
#[template(path = "modules/csms_dashboard.html")]
struct CsmsDashboardTemplate {
    app_name: String,
    client_name: String,
    is_read_only: bool,
    ml_mode: String,
    contractors: Vec<ContractorRecord>,
    certificates: Vec<CsmsCertificateRecord>,
    plans: Vec<SafetyPlanRecord>,
}

#[derive(Template)]
#[template(path = "modules/csms_verify.html")]
struct CsmsVerifyTemplate {
    app_name: String,
    found: bool,
    certificate_no: String,
    company_name: String,
    work_scope: String,
    pq_grade: String,
    expires_date: String,
    status: String,
}

fn render_html<T: Template>(tpl: T) -> Response {
    match tpl.render() {
        Ok(body) => Html(body).into_response(),
        Err(e) => (
            StatusCode::INTERNAL_SERVER_ERROR,
            format!("Template render error: {e}"),
        )
            .into_response(),
    }
}

async fn hrms_dashboard_get(State(state): State<AppState>, headers: HeaderMap) -> Response {
    if require_session(&state, &headers).is_none() {
        return Redirect::to("/login").into_response();
    }
    let (client_name, _, is_read_only) = license_chrome(&state).await;
    let (employees, shifts, attendance) = if let Some(pool) = &state.db {
        (
            zh_hrms::list_employees(pool, state.tenant_id)
                .await
                .unwrap_or_default(),
            zh_hrms::list_roster_shifts(pool, state.tenant_id)
                .await
                .unwrap_or_default(),
            zh_hrms::list_attendance_logs(pool, state.tenant_id)
                .await
                .unwrap_or_default(),
        )
    } else {
        (
            state.demo_employees.read().await.clone(),
            state.demo_roster.read().await.clone(),
            state.demo_attendance.read().await.clone(),
        )
    };
    let face = face_bridge_status();

    render_html(HrmsDashboardTemplate {
        app_name: state.config.app_name.clone(),
        client_name,
        is_read_only,
        face_mode: face.mode.into(),
        employees,
        shifts,
        attendance,
    })
}

async fn hrms_employee_create(
    State(state): State<AppState>,
    headers: HeaderMap,
    Form(input): Form<CreateEmployeeInput>,
) -> Response {
    if require_session(&state, &headers).is_none() {
        return Redirect::to("/login").into_response();
    }
    if is_read_only_locked(&state).await {
        return Redirect::to("/settings/license").into_response();
    }
    if !input.badge_id.trim().is_empty() && !input.full_name.trim().is_empty() {
        if let Some(pool) = &state.db {
            let _ = zh_hrms::insert_employee(pool, state.tenant_id, &input).await;
        } else {
            let mut list = state.demo_employees.write().await;
            list.insert(
                0,
                EmployeeRecord {
                    id: Uuid::new_v4(),
                    badge_id: input.badge_id.trim().to_string(),
                    full_name: input.full_name.trim().to_string(),
                    email: input.email.unwrap_or_default().trim().to_string(),
                    phone: input.phone.unwrap_or_default().trim().to_string(),
                    position: input.position.trim().to_string(),
                    division: input.division.trim().to_string(),
                    site_name: input.site_name.trim().to_string(),
                    roster_pattern: input.roster_pattern.trim().to_string(),
                    mcu_status: input.mcu_status.trim().to_string(),
                    employment_status: "Active".into(),
                },
            );
        }
    }
    Redirect::to("/hrms").into_response()
}

async fn hrms_roster_create(
    State(state): State<AppState>,
    headers: HeaderMap,
    Form(input): Form<CreateRosterInput>,
) -> Response {
    if require_session(&state, &headers).is_none() {
        return Redirect::to("/login").into_response();
    }
    if is_read_only_locked(&state).await {
        return Redirect::to("/settings/license").into_response();
    }
    if !input.badge_id.trim().is_empty() {
        if let Some(pool) = &state.db {
            let _ = zh_hrms::insert_roster_shift(pool, state.tenant_id, &input).await;
        } else {
            let mut list = state.demo_roster.write().await;
            list.insert(
                0,
                RosterShiftRecord {
                    id: Uuid::new_v4(),
                    badge_id: input.badge_id.trim().to_string(),
                    employee_name: input.employee_name.trim().to_string(),
                    shift_date: input.shift_date.trim().to_string(),
                    shift_code: input.shift_code.trim().to_string(),
                    roster_cycle: input.roster_cycle.trim().to_string(),
                    location: input.location.trim().to_string(),
                    notes: input.notes.unwrap_or_default().trim().to_string(),
                },
            );
        }
    }
    Redirect::to("/hrms").into_response()
}

async fn hrms_attendance_create(
    State(state): State<AppState>,
    headers: HeaderMap,
    Form(input): Form<CreateAttendanceInput>,
) -> Response {
    if require_session(&state, &headers).is_none() {
        return Redirect::to("/login").into_response();
    }
    if is_read_only_locked(&state).await {
        return Redirect::to("/settings/license").into_response();
    }
    if !input.badge_id.trim().is_empty() {
        if let Some(pool) = &state.db {
            let _ = zh_hrms::insert_attendance_log(pool, state.tenant_id, &input).await;
        } else {
            let verified = input.face_verified.is_some();
            let mut list = state.demo_attendance.write().await;
            list.insert(
                0,
                AttendanceLogRecord {
                    id: Uuid::new_v4(),
                    badge_id: input.badge_id.trim().to_string(),
                    employee_name: input.employee_name.trim().to_string(),
                    check_type: input.check_type.trim().to_string(),
                    shift_code: input.shift_code.trim().to_string(),
                    location: input.location.trim().to_string(),
                    face_verified: verified,
                    face_confidence: input.face_confidence.unwrap_or(if verified { 0.96 } else { 0.0 }),
                    recorded_at: Utc::now(),
                },
            );
        }
    }
    Redirect::to("/hrms").into_response()
}

async fn csms_dashboard_get(State(state): State<AppState>, headers: HeaderMap) -> Response {
    if require_session(&state, &headers).is_none() {
        return Redirect::to("/login").into_response();
    }
    let (client_name, _, is_read_only) = license_chrome(&state).await;
    let (contractors, certificates, plans) = if let Some(pool) = &state.db {
        (
            zh_csms::list_contractors(pool, state.tenant_id)
                .await
                .unwrap_or_default(),
            zh_csms::list_certificates(pool, state.tenant_id)
                .await
                .unwrap_or_default(),
            zh_csms::list_safety_plans(pool, state.tenant_id)
                .await
                .unwrap_or_default(),
        )
    } else {
        (
            state.demo_contractors.read().await.clone(),
            state.demo_certificates.read().await.clone(),
            state.demo_safety_plans.read().await.clone(),
        )
    };
    let ml = ml_bridge_status();

    render_html(CsmsDashboardTemplate {
        app_name: state.config.app_name.clone(),
        client_name,
        is_read_only,
        ml_mode: ml.mode.into(),
        contractors,
        certificates,
        plans,
    })
}

async fn csms_contractor_create(
    State(state): State<AppState>,
    headers: HeaderMap,
    Form(input): Form<CreateContractorInput>,
) -> Response {
    if require_session(&state, &headers).is_none() {
        return Redirect::to("/login").into_response();
    }
    if is_read_only_locked(&state).await {
        return Redirect::to("/settings/license").into_response();
    }
    if !input.company_name.trim().is_empty() {
        if let Some(pool) = &state.db {
            let _ = zh_csms::insert_contractor(pool, state.tenant_id, &input).await;
        } else {
            let mut list = state.demo_contractors.write().await;
            let seq = list.len() + 1;
            let score = input.pq_score.min(100);
            let (_, status) = evaluate_pq_score(score);
            list.insert(
                0,
                ContractorRecord {
                    id: Uuid::new_v4(),
                    contractor_code: format!("CTR-2026-{seq:04}"),
                    company_name: input.company_name.trim().to_string(),
                    pic_name: input.pic_name.trim().to_string(),
                    pic_email: input.pic_email.unwrap_or_default().trim().to_string(),
                    work_scope: input.work_scope.trim().to_string(),
                    pq_score: score,
                    risk_tier: input.risk_tier.trim().to_string(),
                    status: status.into(),
                    created_at: Utc::now(),
                },
            );
        }
    }
    Redirect::to("/csms").into_response()
}

async fn csms_certificate_create(
    State(state): State<AppState>,
    headers: HeaderMap,
    Form(input): Form<CreateCertificateInput>,
) -> Response {
    if require_session(&state, &headers).is_none() {
        return Redirect::to("/login").into_response();
    }
    if is_read_only_locked(&state).await {
        return Redirect::to("/settings/license").into_response();
    }
    if !input.company_name.trim().is_empty() {
        if let Some(pool) = &state.db {
            let _ = zh_csms::insert_certificate(pool, state.tenant_id, &input).await;
        } else {
            let mut list = state.demo_certificates.write().await;
            let seq = list.len() + 1;
            let today = Utc::now().date_naive();
            let days = input.valid_days.unwrap_or(365).clamp(30, 1095);
            list.insert(
                0,
                CsmsCertificateRecord {
                    id: Uuid::new_v4(),
                    certificate_no: format!("CERT-CSMS-2026-{seq:04}"),
                    company_name: input.company_name.trim().to_string(),
                    work_scope: input.work_scope.trim().to_string(),
                    pq_grade: input.pq_grade.trim().to_string(),
                    issued_date: today.format("%Y-%m-%d").to_string(),
                    expires_date: (today + Duration::days(days)).format("%Y-%m-%d").to_string(),
                    status: "Valid".into(),
                },
            );
        }
    }
    Redirect::to("/csms").into_response()
}

async fn csms_safety_plan_create(
    State(state): State<AppState>,
    headers: HeaderMap,
    Form(input): Form<CreateSafetyPlanInput>,
) -> Response {
    let Some(session) = require_session(&state, &headers) else {
        return Redirect::to("/login").into_response();
    };
    if is_read_only_locked(&state).await {
        return Redirect::to("/settings/license").into_response();
    }
    if !input.company_name.trim().is_empty() && !input.plan_title.trim().is_empty() {
        if let Some(pool) = &state.db {
            let _ = zh_csms::insert_safety_plan(pool, state.tenant_id, &session.full_name, &input)
                .await;
        } else {
            let mut list = state.demo_safety_plans.write().await;
            list.insert(
                0,
                SafetyPlanRecord {
                    id: Uuid::new_v4(),
                    company_name: input.company_name.trim().to_string(),
                    plan_title: input.plan_title.trim().to_string(),
                    review_status: input.review_status.trim().to_string(),
                    reviewer_name: session.full_name,
                    notes: input.notes.unwrap_or_default().trim().to_string(),
                },
            );
        }
    }
    Redirect::to("/csms").into_response()
}

/// Public QR Certificate Verification page (intentionally requires no login).
async fn csms_verify_public_get(State(state): State<AppState>, Path(code): Path<String>) -> Response {
    let certs = if let Some(pool) = &state.db {
        zh_csms::list_certificates(pool, state.tenant_id)
            .await
            .unwrap_or_default()
    } else {
        state.demo_certificates.read().await.clone()
    };

    if let Some(c) = certs
        .into_iter()
        .find(|x| x.certificate_no.eq_ignore_ascii_case(code.trim()))
    {
        return render_html(CsmsVerifyTemplate {
            app_name: state.config.app_name.clone(),
            found: true,
            certificate_no: c.certificate_no,
            company_name: c.company_name,
            work_scope: c.work_scope,
            pq_grade: c.pq_grade,
            expires_date: c.expires_date,
            status: c.status,
        });
    }

    render_html(CsmsVerifyTemplate {
        app_name: state.config.app_name.clone(),
        found: false,
        certificate_no: code,
        company_name: String::new(),
        work_scope: String::new(),
        pq_grade: String::new(),
        expires_date: String::new(),
        status: String::new(),
    })
}

async fn api_hrms_employees(State(state): State<AppState>) -> Json<Value> {
    let items = if let Some(pool) = &state.db {
        zh_hrms::list_employees(pool, state.tenant_id)
            .await
            .unwrap_or_default()
    } else {
        state.demo_employees.read().await.clone()
    };
    Json(json!({ "ok": true, "total": items.len(), "employees": items }))
}

async fn api_hrms_roster(State(state): State<AppState>) -> Json<Value> {
    let items = if let Some(pool) = &state.db {
        zh_hrms::list_roster_shifts(pool, state.tenant_id)
            .await
            .unwrap_or_default()
    } else {
        state.demo_roster.read().await.clone()
    };
    Json(json!({ "ok": true, "total": items.len(), "roster": items }))
}

async fn api_hrms_attendance(State(state): State<AppState>) -> Json<Value> {
    let items = if let Some(pool) = &state.db {
        zh_hrms::list_attendance_logs(pool, state.tenant_id)
            .await
            .unwrap_or_default()
    } else {
        state.demo_attendance.read().await.clone()
    };
    Json(json!({ "ok": true, "total": items.len(), "attendance": items }))
}

async fn api_hrms_face_status() -> Json<Value> {
    Json(json!({ "ok": true, "face_service": face_bridge_status() }))
}

async fn api_csms_contractors(State(state): State<AppState>) -> Json<Value> {
    let items = if let Some(pool) = &state.db {
        zh_csms::list_contractors(pool, state.tenant_id)
            .await
            .unwrap_or_default()
    } else {
        state.demo_contractors.read().await.clone()
    };
    Json(json!({ "ok": true, "total": items.len(), "contractors": items }))
}

async fn api_csms_verify(State(state): State<AppState>, Path(code): Path<String>) -> Json<Value> {
    let certs = if let Some(pool) = &state.db {
        zh_csms::list_certificates(pool, state.tenant_id)
            .await
            .unwrap_or_default()
    } else {
        state.demo_certificates.read().await.clone()
    };
    if let Some(c) = certs
        .into_iter()
        .find(|x| x.certificate_no.eq_ignore_ascii_case(code.trim()))
    {
        return Json(json!({ "ok": true, "valid": true, "certificate": c }));
    }
    Json(json!({ "ok": true, "valid": false, "certificate": null }))
}

async fn api_csms_ml_status() -> Json<Value> {
    Json(json!({ "ok": true, "ml_service": ml_bridge_status() }))
}
