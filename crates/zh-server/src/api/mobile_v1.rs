use axum::{
    extract::{Query, State},
    http::{header, HeaderMap, StatusCode},
    response::{IntoResponse, Response},
    routing::{get, post},
    Json, Router,
};
use chrono::{Duration, Utc};
use serde::{Deserialize, Serialize};
use serde_json::{json, Value};
use uuid::Uuid;
use zh_core::{
    password::{verify_password, VerifyOutcome},
    session::{sign_session, verify_session, SessionClaims},
};
use zh_ohs::{
    compute_kpi, required_approval_level, CreateHazardInput, CreateIncidentInput,
    CreateInspectionInput, CreatePermitInput, HazardRecord, IncidentRecord, InspectionRecord,
    PermitRecord,
};

use crate::AppState;

pub fn router() -> Router<AppState> {
    Router::new()
        .route("/api/mobile/v1/auth/login", post(mobile_login))
        .route("/api/mobile/v1/auth/logout", post(mobile_logout))
        .route("/api/mobile/v1/dashboard", get(mobile_dashboard))
        .route(
            "/api/mobile/v1/hazards",
            get(mobile_hazards_list).post(mobile_hazards_create),
        )
        .route("/api/mobile/v1/hazards/close", post(mobile_hazards_close))
        .route(
            "/api/mobile/v1/cow",
            get(mobile_cow_get).post(mobile_cow_post),
        )
        .route(
            "/api/mobile/v1/preuse",
            get(mobile_preuse_get).post(mobile_preuse_post),
        )
        .route("/api/mobile/v1/wallet", get(mobile_wallet_get))
        .route("/api/mobile/v1/profile", get(mobile_profile_get))
        // Clean `/api/v1/ohs/*` aliases
        .route("/api/v1/ohs/hazards", get(mobile_hazards_list))
        .route("/api/v1/ohs/permits", get(mobile_cow_get))
}

#[derive(Deserialize)]
struct MobileLoginRequest {
    identity: Option<String>,
    email: Option<String>,
    username: Option<String>,
    password: String,
}

#[derive(Deserialize)]
struct MobileHazardCreateBody {
    title: Option<String>,
    description: Option<String>,
    category_of_hazard: Option<String>,
    category: Option<String>,
    location: Option<String>,
    area_facility: Option<String>,
    risk_level: Option<String>,
}

#[derive(Deserialize)]
struct MobileHazardCloseBody {
    id_hazard: Option<String>,
    id: Option<String>,
}

#[derive(Deserialize)]
struct CowQuery {
    #[serde(rename = "type")]
    kind: Option<String>,
}

#[derive(Deserialize)]
struct MobileCowCreateBody {
    work_description: Option<String>,
    location_area: Option<String>,
    permit_type: Option<String>,
    working_shift: Option<String>,
    supervisor_owner: Option<String>,
    title: Option<String>,
    incident_type: Option<String>,
    location: Option<String>,
    description: Option<String>,
    risk_level: Option<String>,
}

#[derive(Deserialize)]
struct MobilePreuseCreateBody {
    module_slug: Option<String>,
    equipment_id: Option<String>,
    location: Option<String>,
    shift: Option<String>,
    overall_status: Option<String>,
    notes: Option<String>,
}

#[derive(Serialize)]
struct MobileUserPayload {
    id: String,
    username: String,
    full_name: String,
    email: String,
    role: String,
    position: String,
    division: String,
    badge_id: String,
    id_proyek: i32,
    site_name: String,
    phone: String,
    avatar_url: String,
    two_factor_enabled: bool,
}

fn extract_bearer(headers: &HeaderMap, secret: &str) -> Option<SessionClaims> {
    let auth = headers.get(header::AUTHORIZATION)?.to_str().ok()?;
    let token = auth.strip_prefix("Bearer ")?.trim();
    verify_session(token, secret)
}

fn unauthorized() -> Response {
    (
        StatusCode::UNAUTHORIZED,
        Json(json!({ "ok": false, "error": "Unauthorized: invalid or expired Bearer token" })),
    )
        .into_response()
}

async fn mobile_login(
    State(state): State<AppState>,
    Json(body): Json<MobileLoginRequest>,
) -> Response {
    let identity = body
        .identity
        .or(body.email)
        .or(body.username)
        .unwrap_or_default()
        .trim()
        .to_ascii_lowercase();

    let (uid, tid, email, full_name, role, two_fa) = if let Some(pool) = &state.db {
        match zh_sso::repo::authenticate_local(pool, state.tenant_id, &identity, &body.password)
            .await
        {
            Ok(Some(u)) => (
                u.id.to_string(),
                u.tenant_id.to_string(),
                u.email,
                u.full_name,
                u.global_role,
                u.two_factor_enabled,
            ),
            _ => {
                return (
                    StatusCode::UNAUTHORIZED,
                    Json(json!({ "ok": false, "error": "Invalid credentials" })),
                )
                    .into_response();
            }
        }
    } else {
        let ok = identity == "admin@zeroharm.tech"
            && matches!(
                verify_password(&body.password, &state.demo_admin_hash),
                VerifyOutcome::ValidArgon2 | VerifyOutcome::ValidLegacyBcryptNeedsRehash
            );
        if !ok {
            return (
                StatusCode::UNAUTHORIZED,
                Json(json!({ "ok": false, "error": "Invalid credentials" })),
            )
                .into_response();
        }
        (
            Uuid::new_v4().to_string(),
            state.tenant_id.to_string(),
            identity,
            "HSE Site Administrator".into(),
            "Superadmin".into(),
            false,
        )
    };

    let claims = SessionClaims {
        user_id: uid.clone(),
        tenant_id: tid,
        email: email.clone(),
        full_name: full_name.clone(),
        role: role.clone(),
        exp: (Utc::now() + Duration::minutes(15)).timestamp(),
    };
    let access_token = match sign_session(&claims, &state.config.session_secret) {
        Ok(t) => t,
        Err(e) => {
            return (
                StatusCode::INTERNAL_SERVER_ERROR,
                Json(json!({ "ok": false, "error": e })),
            )
                .into_response();
        }
    };
    let refresh_token = format!("zhr_{}", Uuid::new_v4().simple());
    let username = email.split('@').next().unwrap_or("user").to_string();

    let user = MobileUserPayload {
        id: uid,
        username,
        full_name,
        email,
        role,
        position: "HSE".into(),
        division: "OHS".into(),
        badge_id: "ZH-001".into(),
        id_proyek: 1,
        site_name: state.config.app_name.clone(),
        phone: String::new(),
        avatar_url: String::new(),
        two_factor_enabled: two_fa,
    };

    Json(json!({
        "ok": true,
        "access_token": access_token,
        "refresh_token": refresh_token,
        "expires_in": 900,
        "auth_source": "zeroharm-rust-sso",
        "user": user
    }))
    .into_response()
}

async fn mobile_logout() -> Json<Value> {
    Json(json!({ "ok": true, "message": "Signed out" }))
}

async fn mobile_dashboard(State(state): State<AppState>, headers: HeaderMap) -> Response {
    if extract_bearer(&headers, &state.config.session_secret).is_none() {
        return unauthorized();
    }

    let (hazards, permits, inspections, incidents) = if let Some(pool) = &state.db {
        (
            zh_ohs::repo::list_hazards(pool, state.tenant_id)
                .await
                .unwrap_or_default(),
            zh_ohs::repo::list_permits(pool, state.tenant_id)
                .await
                .unwrap_or_default(),
            zh_ohs::repo::list_inspections(pool, state.tenant_id)
                .await
                .unwrap_or_default(),
            zh_ohs::repo::list_incidents(pool, state.tenant_id)
                .await
                .unwrap_or_default(),
        )
    } else {
        (
            state.demo_hazards.read().await.clone(),
            state.demo_permits.read().await.clone(),
            state.demo_inspections.read().await.clone(),
            state.demo_incidents.read().await.clone(),
        )
    };

    let kpi = compute_kpi(&hazards, &permits, &inspections, &incidents, 0);
    let open_list: Vec<Value> = hazards
        .iter()
        .filter(|h| !h.status.eq_ignore_ascii_case("Closed"))
        .take(10)
        .map(map_hazard_json)
        .collect();
    let closed_list: Vec<Value> = hazards
        .iter()
        .filter(|h| h.status.eq_ignore_ascii_case("Closed"))
        .take(10)
        .map(map_hazard_json)
        .collect();

    Json(json!({
        "ok": true,
        "site": state.config.app_name,
        "period": Utc::now().format("%Y-%m").to_string(),
        "range": "ytd",
        "kpis": kpi,
        "my_kpi": {
            "my_open_actions": kpi.open_hazards,
            "my_open_hazard": kpi.open_hazards,
            "my_hazard": hazards.len(),
            "my_inspection": kpi.total_inspections,
            "my_safety_interaction": 0,
            "my_meeting": 0
        },
        "sidebar_counts": {
            "all_hazards": hazards.len(),
            "open_hazards": kpi.open_hazards,
            "closed_hazards": kpi.closed_hazards,
            "all_events": incidents.len(),
            "permit_total": permits.len(),
            "permit_active": kpi.active_ptw,
            "permit_pending": kpi.pending_ptw,
            "all_inspection": kpi.total_inspections,
            "preuse_inspection": kpi.total_inspections,
            "all_interaction": 0,
            "all_meeting": 0
        },
        "preventive_counts": {
            "hazards": hazards.len(),
            "inspections": kpi.total_inspections,
            "interactions": 0,
            "meetings": 0,
            "permits": permits.len()
        },
        "series_6m": [],
        "top3_energy": [],
        "recent_events": incidents.iter().take(10).map(|i| json!({
            "id": i.id,
            "number": i.report_code,
            "title": i.title,
            "description": i.description,
            "category": i.incident_type,
            "type": i.incident_type,
            "level": i.severity_level,
            "is_hipo": i.is_hipo,
            "location": i.location,
            "date": i.occurred_at.format("%Y-%m-%d").to_string(),
            "reporter": i.reporter_name,
            "status": i.status
        })).collect::<Vec<_>>(),
        "recent_activities": [],
        "recent_hazards": {
            "open": open_list,
            "closed": closed_list
        }
    }))
    .into_response()
}

fn map_hazard_json(h: &HazardRecord) -> Value {
    json!({
        "id": h.id,
        "number": h.report_code,
        "title": h.title,
        "desc": h.title,
        "category": h.category,
        "location": h.location,
        "reporter": h.reporter_name,
        "date": h.created_at.format("%Y-%m-%d").to_string(),
        "risk": h.risk_level,
        "status": h.status,
        "is_mine": true
    })
}

async fn mobile_hazards_list(State(state): State<AppState>, headers: HeaderMap) -> Response {
    if extract_bearer(&headers, &state.config.session_secret).is_none() {
        return unauthorized();
    }
    let hazards = if let Some(pool) = &state.db {
        zh_ohs::repo::list_hazards(pool, state.tenant_id)
            .await
            .unwrap_or_default()
    } else {
        state.demo_hazards.read().await.clone()
    };

    let open: Vec<Value> = hazards
        .iter()
        .filter(|h| !h.status.eq_ignore_ascii_case("Closed"))
        .map(map_hazard_json)
        .collect();
    let closed: Vec<Value> = hazards
        .iter()
        .filter(|h| h.status.eq_ignore_ascii_case("Closed"))
        .map(map_hazard_json)
        .collect();
    let total = hazards.len();
    let closure_rate = if total == 0 {
        0.0
    } else {
        (closed.len() as f64 / total as f64) * 100.0
    };

    Json(json!({
        "ok": true,
        "period": "all",
        "total": total,
        "open_count": open.len(),
        "closed_count": closed.len(),
        "closure_rate": (closure_rate * 10.0).round() / 10.0,
        "open": open,
        "closed": closed,
        "my_hazards": hazards.iter().map(map_hazard_json).collect::<Vec<_>>()
    }))
    .into_response()
}

async fn mobile_hazards_create(
    State(state): State<AppState>,
    headers: HeaderMap,
    Json(body): Json<MobileHazardCreateBody>,
) -> Response {
    let Some(session) = extract_bearer(&headers, &state.config.session_secret) else {
        return unauthorized();
    };
    let input = CreateHazardInput {
        title: body
            .title
            .or(body.description.clone())
            .unwrap_or_else(|| "Field Hazard".into()),
        location: body
            .location
            .or(body.area_facility)
            .unwrap_or_else(|| "Site Area".into()),
        category: body
            .category_of_hazard
            .or(body.category)
            .unwrap_or_else(|| "Unsafe Condition".into()),
        risk_level: body.risk_level.unwrap_or_else(|| "Medium".into()),
        description: body.description,
    };

    let (id, code) = if let Some(pool) = &state.db {
        match zh_ohs::repo::insert_hazard(pool, state.tenant_id, &session.full_name, &input).await {
            Ok(rec) => (rec.id, rec.report_code),
            Err(e) => {
                return (
                    StatusCode::INTERNAL_SERVER_ERROR,
                    Json(json!({ "ok": false, "error": e.to_string() })),
                )
                    .into_response();
            }
        }
    } else {
        let mut list = state.demo_hazards.write().await;
        let seq = list.len() + 101;
        let rec = HazardRecord {
            id: Uuid::new_v4(),
            report_code: format!("HZ-2026-{seq:04}"),
            title: input.title,
            location: input.location,
            category: input.category,
            risk_level: input.risk_level,
            status: "Open".into(),
            reporter_name: session.full_name,
            created_at: Utc::now(),
        };
        let res = (rec.id, rec.report_code.clone());
        list.insert(0, rec);
        res
    };

    (
        StatusCode::CREATED,
        Json(json!({
            "ok": true,
            "id_hazard": id,
            "nomor_hazard": code,
            "photo_file": null,
            "message": "Hazard recorded"
        })),
    )
        .into_response()
}

async fn mobile_hazards_close(
    State(state): State<AppState>,
    headers: HeaderMap,
    Json(body): Json<MobileHazardCloseBody>,
) -> Response {
    if extract_bearer(&headers, &state.config.session_secret).is_none() {
        return unauthorized();
    }
    let raw_id = body.id_hazard.or(body.id).unwrap_or_default();
    let Ok(id) = Uuid::parse_str(raw_id.trim()) else {
        return (
            StatusCode::BAD_REQUEST,
            Json(json!({ "ok": false, "error": "Invalid hazard UUID" })),
        )
            .into_response();
    };
    if let Some(pool) = &state.db {
        let _ = zh_ohs::repo::close_hazard(pool, state.tenant_id, id).await;
    } else {
        let mut list = state.demo_hazards.write().await;
        if let Some(h) = list.iter_mut().find(|item| item.id == id) {
            h.status = "Closed".into();
        }
    }
    Json(json!({
        "ok": true,
        "id_hazard": id,
        "status": "Closed",
        "closure_photo": null,
        "message": "Hazard closed"
    }))
    .into_response()
}

async fn mobile_cow_get(
    State(state): State<AppState>,
    headers: HeaderMap,
    Query(q): Query<CowQuery>,
) -> Response {
    if extract_bearer(&headers, &state.config.session_secret).is_none() {
        return unauthorized();
    }
    let kind = q.kind.unwrap_or_else(|| "permits".into());
    if kind.eq_ignore_ascii_case("incidents") {
        let incidents = if let Some(pool) = &state.db {
            zh_ohs::repo::list_incidents(pool, state.tenant_id)
                .await
                .unwrap_or_default()
        } else {
            state.demo_incidents.read().await.clone()
        };
        let mapped: Vec<Value> = incidents
            .iter()
            .map(|i| {
                json!({
                    "id": i.id,
                    "number": i.report_code,
                    "date": i.occurred_at.format("%Y-%m-%d").to_string(),
                    "type": i.incident_type,
                    "title": i.title,
                    "location": i.location,
                    "status": i.status
                })
            })
            .collect();
        return Json(json!({
            "ok": true,
            "zero_lti_days": 0,
            "ltif": "0.00",
            "trir": "0.00",
            "nm_fac_count": incidents.len(),
            "open_icam": incidents.iter().filter(|i| !i.status.eq_ignore_ascii_case("Closed")).count(),
            "incidents": mapped
        }))
        .into_response();
    }

    let permits = if let Some(pool) = &state.db {
        zh_ohs::repo::list_permits(pool, state.tenant_id)
            .await
            .unwrap_or_default()
    } else {
        state.demo_permits.read().await.clone()
    };
    let mapped: Vec<Value> = permits
        .iter()
        .map(|p| {
            json!({
                "id": p.id,
                "number": p.permit_number,
                "shift": p.working_shift,
                "work": p.work_description,
                "location": p.location,
                "type": p.work_type,
                "owner": p.supervisor_owner,
                "start": p.valid_from.format("%Y-%m-%d").to_string(),
                "status": p.status
            })
        })
        .collect();
    Json(json!({
        "ok": true,
        "total": permits.len(),
        "breakdown": {
            "cold": permits.iter().filter(|p| p.work_type.to_ascii_lowercase().contains("cold")).count(),
            "wah": permits.iter().filter(|p| p.work_type.to_ascii_lowercase().contains("height")).count(),
            "hot": permits.iter().filter(|p| p.work_type.to_ascii_lowercase().contains("hot")).count()
        },
        "heatmap": [],
        "permits": mapped
    }))
    .into_response()
}

async fn mobile_cow_post(
    State(state): State<AppState>,
    headers: HeaderMap,
    Query(q): Query<CowQuery>,
    Json(body): Json<MobileCowCreateBody>,
) -> Response {
    let Some(session) = extract_bearer(&headers, &state.config.session_secret) else {
        return unauthorized();
    };
    let kind = q.kind.unwrap_or_else(|| "permits".into());
    if kind.eq_ignore_ascii_case("incidents") {
        let input = CreateIncidentInput {
            title: body.title.unwrap_or_else(|| "Field Incident".into()),
            incident_type: body.incident_type.unwrap_or_else(|| "Near Miss".into()),
            severity_level: body.risk_level.unwrap_or_else(|| "Medium".into()),
            is_hipo: None,
            location: body.location.unwrap_or_else(|| "Site Area".into()),
            description: body.description.unwrap_or_default(),
            immediate_action: None,
        };
        if let Some(pool) = &state.db {
            let _ = zh_ohs::repo::insert_incident(pool, state.tenant_id, &session.full_name, &input)
                .await;
        } else {
            let mut list = state.demo_incidents.write().await;
            let seq = list.len() + 1;
            list.insert(
                0,
                IncidentRecord {
                    id: Uuid::new_v4(),
                    report_code: format!("INC-2026-{seq:04}"),
                    title: input.title,
                    incident_type: input.incident_type,
                    severity_level: input.severity_level,
                    is_hipo: false,
                    location: input.location,
                    description: input.description,
                    immediate_action: String::new(),
                    reporter_name: session.full_name,
                    status: "Open".into(),
                    occurred_at: Utc::now(),
                    rca: None,
                },
            );
        }
        return (
            StatusCode::CREATED,
            Json(json!({ "ok": true, "message": "Incident submitted" })),
        )
            .into_response();
    }

    let input = CreatePermitInput {
        work_type: body.permit_type.unwrap_or_else(|| "Hot Work".into()),
        work_description: body.work_description.unwrap_or_else(|| "Site Work".into()),
        location: body.location_area.unwrap_or_else(|| "Site Area".into()),
        working_shift: body.working_shift.unwrap_or_else(|| "Day Shift".into()),
        contractor_name: None,
        supervisor_owner: body.supervisor_owner.unwrap_or(session.full_name),
        risk_level: body.risk_level.unwrap_or_else(|| "Medium".into()),
        duration_hours: Some(12),
        gas_test_required: None,
        loto_required: None,
    };
    if let Some(pool) = &state.db {
        let _ = zh_ohs::repo::insert_permit(pool, state.tenant_id, &input).await;
    } else {
        let mut list = state.demo_permits.write().await;
        let seq = list.len() + 1;
        let now = Utc::now();
        list.insert(
            0,
            PermitRecord {
                id: Uuid::new_v4(),
                permit_number: format!("PTW-2026-{seq:04}"),
                work_type: input.work_type,
                work_description: input.work_description,
                location: input.location,
                working_shift: input.working_shift,
                contractor_name: String::new(),
                supervisor_owner: input.supervisor_owner,
                risk_level: input.risk_level.clone(),
                status: "Waiting Approval".into(),
                current_approval_level: 1,
                required_approval_level: required_approval_level(&input.risk_level),
                gas_test_required: false,
                loto_required: false,
                valid_from: now,
                valid_until: now + Duration::hours(12),
                created_at: now,
            },
        );
    }
    (
        StatusCode::CREATED,
        Json(json!({ "ok": true, "message": "Permit submitted" })),
    )
        .into_response()
}

async fn mobile_preuse_get(State(state): State<AppState>, headers: HeaderMap) -> Response {
    if extract_bearer(&headers, &state.config.session_secret).is_none() {
        return unauthorized();
    }
    let inspections = if let Some(pool) = &state.db {
        zh_ohs::repo::list_inspections(pool, state.tenant_id)
            .await
            .unwrap_or_default()
    } else {
        state.demo_inspections.read().await.clone()
    };
    Json(json!({
        "ok": true,
        "modules": [
            { "slug": "light_vehicle", "scope": "Safe Driving", "name": "Light Vehicle", "records": inspections.len() },
            { "slug": "scaffolding", "scope": "Scaffolding", "name": "Scaffolding & Access", "records": 0 },
            { "slug": "lifting_gear", "scope": "Mobile & Lifting", "name": "Lifting Gear", "records": 0 }
        ],
        "periodic": inspections.iter().map(|i| json!({
            "id": i.id,
            "date": i.inspected_at.format("%Y-%m-%d").to_string(),
            "category": i.inspection_kind,
            "title": i.equipment_or_area,
            "inspector": i.inspector_name,
            "location": i.location,
            "status": i.overall_status
        })).collect::<Vec<_>>()
    }))
    .into_response()
}

async fn mobile_preuse_post(
    State(state): State<AppState>,
    headers: HeaderMap,
    Json(body): Json<MobilePreuseCreateBody>,
) -> Response {
    let Some(session) = extract_bearer(&headers, &state.config.session_secret) else {
        return unauthorized();
    };
    let input = CreateInspectionInput {
        inspection_kind: "Pre-Use".into(),
        module_slug: body.module_slug.unwrap_or_else(|| "general".into()),
        equipment_or_area: body.equipment_id.unwrap_or_else(|| "Unit-01".into()),
        location: body.location.unwrap_or_else(|| "Site Area".into()),
        shift: body.shift.unwrap_or_else(|| "Day Shift".into()),
        overall_status: body
            .overall_status
            .unwrap_or_else(|| "Safe to Operate".into()),
        summary_notes: body.notes,
    };
    if let Some(pool) = &state.db {
        let _ = zh_ohs::repo::insert_inspection(pool, state.tenant_id, &session.full_name, &input)
            .await;
    } else {
        let mut list = state.demo_inspections.write().await;
        let seq = list.len() + 1;
        list.insert(
            0,
            InspectionRecord {
                id: Uuid::new_v4(),
                inspection_code: format!("INS-2026-{seq:04}"),
                inspection_kind: input.inspection_kind,
                module_slug: input.module_slug,
                equipment_or_area: input.equipment_or_area,
                location: input.location,
                inspector_name: session.full_name,
                shift: input.shift,
                overall_status: input.overall_status,
                summary_notes: input.summary_notes.unwrap_or_default(),
                inspected_at: Utc::now(),
            },
        );
    }
    (
        StatusCode::CREATED,
        Json(json!({ "ok": true, "message": "Pre-use inspection recorded" })),
    )
        .into_response()
}

async fn mobile_wallet_get(State(state): State<AppState>, headers: HeaderMap) -> Response {
    let Some(session) = extract_bearer(&headers, &state.config.session_secret) else {
        return unauthorized();
    };
    let records = if let Some(pool) = &state.db {
        zh_ohs::modules_extra::list_training_records(pool, state.tenant_id)
            .await
            .unwrap_or_default()
    } else {
        state.demo_trainings.read().await.clone()
    };
    let valid_count = records
        .iter()
        .filter(|r| r.status.eq_ignore_ascii_case("Valid"))
        .count();
    let avg_compliance = if records.is_empty() {
        0.0
    } else {
        (valid_count as f64 / records.len() as f64) * 100.0
    };
    Json(json!({
        "ok": true,
        "summary": {
            "avg_compliance": (avg_compliance * 10.0).round() / 10.0,
            "ready_count": valid_count,
            "total_pax": records.len()
        },
        "my_license": {
            "name": session.full_name,
            "badge_id": "ZH-001",
            "role": session.role,
            "site": state.config.app_name,
            "readiness": "Ready",
            "trainings": records
        },
        "workforce": []
    }))
    .into_response()
}

async fn mobile_profile_get(State(state): State<AppState>, headers: HeaderMap) -> Response {
    let Some(session) = extract_bearer(&headers, &state.config.session_secret) else {
        return unauthorized();
    };
    Json(json!({
        "ok": true,
        "profile": {
            "id": session.user_id,
            "username": session.email.split('@').next().unwrap_or("user"),
            "full_name": session.full_name,
            "email": session.email,
            "role": session.role,
            "site_name": state.config.app_name,
            "status": "active",
            "two_factor_enabled": false
        },
        "tickets": []
    }))
    .into_response()
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn mobile_hazard_json_contains_flutter_contract_keys() {
        let rec = HazardRecord {
            id: Uuid::new_v4(),
            report_code: "HZ-2026-0001".into(),
            title: "Loose cable".into(),
            location: "Bay 1".into(),
            category: "Housekeeping".into(),
            risk_level: "Medium".into(),
            status: "Open".into(),
            reporter_name: "Andi".into(),
            created_at: Utc::now(),
        };
        let v = map_hazard_json(&rec);
        for key in ["id", "number", "title", "category", "location", "reporter", "date", "risk", "status"] {
            assert!(v.get(key).is_some(), "missing Flutter key: {key}");
        }
    }
}
