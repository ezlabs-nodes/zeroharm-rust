use askama::Template;
use axum::{
    extract::State,
    http::{HeaderMap, StatusCode},
    response::{Html, IntoResponse, Redirect, Response},
    routing::{get, post},
    Form, Json, Router,
};
use chrono::Utc;
use serde_json::{json, Value};
use uuid::Uuid;
use zh_ops::{
    is_low_stock, CreateAuditInput, CreateDocumentInput, CreateFleetInput, CreateLmsCourseInput,
    CreateProjectInput, CreateTicketInput, CreateWarehouseItemInput, FleetLogRecord,
    IsoAuditRecord, IsoDocumentRecord, ItTicketRecord, LmsCourseRecord, ProjectRecord,
    WarehouseItemRecord,
};

use crate::{is_read_only_locked, license_chrome, require_session, AppState};

pub fn router() -> Router<AppState> {
    Router::new()
        .route("/summit", get(summit_launcher_get))
        .route("/ecosystem", get(ecosystem_get))
        .route("/ops", get(ops_suite_get))
        .route("/ops/audit", post(ops_audit_create))
        .route("/ops/documents", post(ops_document_create))
        .route("/ops/it-desk", post(ops_ticket_create))
        .route("/ops/projects", post(ops_project_create))
        .route("/ops/logistic", post(ops_fleet_create))
        .route("/ops/warehouse", post(ops_warehouse_create))
        .route("/ops/lms", post(ops_lms_create))
        .route("/api/v1/ops/summary", get(api_ops_summary))
}

#[derive(Template)]
#[template(path = "modules/summit/index.html")]
struct SummitLauncherTemplate {
    user_name: String,
    today_label: String,
    client_name: String,
    license_badge: String,
}

#[derive(Template)]
#[template(path = "modules/summit/ecosystem.html")]
struct EcosystemTemplate {
    client_name: String,
}

#[derive(Template)]
#[template(path = "modules/ops/index.html")]
struct OpsSuiteTemplate {
    app_name: String,
    client_name: String,
    is_read_only: bool,
    audits: Vec<IsoAuditRecord>,
    documents: Vec<IsoDocumentRecord>,
    tickets: Vec<ItTicketRecord>,
    projects: Vec<ProjectRecord>,
    fleet: Vec<FleetLogRecord>,
    warehouse: Vec<WarehouseItemRecord>,
    courses: Vec<LmsCourseRecord>,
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

async fn summit_launcher_get(State(state): State<AppState>, headers: HeaderMap) -> Response {
    let Some(session) = require_session(&state, &headers) else {
        return Redirect::to("/login").into_response();
    };
    let (client_name, license_badge, _) = license_chrome(&state).await;
    let today_label = Utc::now().format("%A, %d %B %Y").to_string();
    render_html(SummitLauncherTemplate {
        user_name: session.full_name,
        today_label,
        client_name,
        license_badge,
    })
}

async fn ecosystem_get(State(state): State<AppState>, headers: HeaderMap) -> Response {
    if require_session(&state, &headers).is_none() {
        return Redirect::to("/login").into_response();
    }
    let (client_name, _, _) = license_chrome(&state).await;
    render_html(EcosystemTemplate { client_name })
}

async fn ops_suite_get(State(state): State<AppState>, headers: HeaderMap) -> Response {
    if require_session(&state, &headers).is_none() {
        return Redirect::to("/login").into_response();
    }
    let (client_name, _, is_read_only) = license_chrome(&state).await;
    let (audits, documents, tickets, projects, fleet, warehouse, courses) =
        if let Some(pool) = &state.db {
            (
                zh_ops::list_audits(pool, state.tenant_id)
                    .await
                    .unwrap_or_default(),
                zh_ops::list_documents(pool, state.tenant_id)
                    .await
                    .unwrap_or_default(),
                zh_ops::list_tickets(pool, state.tenant_id)
                    .await
                    .unwrap_or_default(),
                zh_ops::list_projects(pool, state.tenant_id)
                    .await
                    .unwrap_or_default(),
                zh_ops::list_fleet_logs(pool, state.tenant_id)
                    .await
                    .unwrap_or_default(),
                zh_ops::list_warehouse_items(pool, state.tenant_id)
                    .await
                    .unwrap_or_default(),
                zh_ops::list_lms_courses(pool, state.tenant_id)
                    .await
                    .unwrap_or_default(),
            )
        } else {
            (
                state.demo_audits.read().await.clone(),
                state.demo_documents.read().await.clone(),
                state.demo_tickets.read().await.clone(),
                state.demo_projects.read().await.clone(),
                state.demo_fleet.read().await.clone(),
                state.demo_warehouse.read().await.clone(),
                state.demo_courses.read().await.clone(),
            )
        };

    render_html(OpsSuiteTemplate {
        app_name: state.config.app_name.clone(),
        client_name,
        is_read_only,
        audits,
        documents,
        tickets,
        projects,
        fleet,
        warehouse,
        courses,
    })
}

async fn ops_audit_create(
    State(state): State<AppState>,
    headers: HeaderMap,
    Form(input): Form<CreateAuditInput>,
) -> Response {
    let Some(session) = require_session(&state, &headers) else {
        return Redirect::to("/login").into_response();
    };
    if is_read_only_locked(&state).await {
        return Redirect::to("/settings/license").into_response();
    }
    if let Some(pool) = &state.db {
        let _ = zh_ops::insert_audit(pool, state.tenant_id, &session.full_name, &input).await;
    } else {
        let mut list = state.demo_audits.write().await;
        let seq = list.len() + 1;
        list.insert(
            0,
            IsoAuditRecord {
                id: Uuid::new_v4(),
                audit_code: format!("AUD-2026-{seq:04}"),
                standard_name: input.standard_name.trim().to_string(),
                area_audited: input.area_audited.trim().to_string(),
                lead_auditor: session.full_name,
                finding_type: input.finding_type.trim().to_string(),
                summary: input.summary.trim().to_string(),
                status: "Open".into(),
                audit_date: Utc::now().format("%Y-%m-%d").to_string(),
            },
        );
    }
    Redirect::to("/ops").into_response()
}

async fn ops_document_create(
    State(state): State<AppState>,
    headers: HeaderMap,
    Form(input): Form<CreateDocumentInput>,
) -> Response {
    if require_session(&state, &headers).is_none() {
        return Redirect::to("/login").into_response();
    }
    if is_read_only_locked(&state).await {
        return Redirect::to("/settings/license").into_response();
    }
    if let Some(pool) = &state.db {
        let _ = zh_ops::insert_document(pool, state.tenant_id, &input).await;
    } else {
        let mut list = state.demo_documents.write().await;
        list.insert(
            0,
            IsoDocumentRecord {
                id: Uuid::new_v4(),
                doc_number: input.doc_number.trim().to_string(),
                title: input.title.trim().to_string(),
                doc_type: input.doc_type.trim().to_string(),
                revision: input.revision.trim().to_string(),
                owner_dept: input.owner_dept.trim().to_string(),
                status: input.status.trim().to_string(),
            },
        );
    }
    Redirect::to("/ops").into_response()
}

async fn ops_ticket_create(
    State(state): State<AppState>,
    headers: HeaderMap,
    Form(input): Form<CreateTicketInput>,
) -> Response {
    let Some(session) = require_session(&state, &headers) else {
        return Redirect::to("/login").into_response();
    };
    if is_read_only_locked(&state).await {
        return Redirect::to("/settings/license").into_response();
    }
    if let Some(pool) = &state.db {
        let _ = zh_ops::insert_ticket(pool, state.tenant_id, &session.full_name, &input).await;
    } else {
        let mut list = state.demo_tickets.write().await;
        let seq = list.len() + 1;
        list.insert(
            0,
            ItTicketRecord {
                id: Uuid::new_v4(),
                ticket_code: format!("ITD-2026-{seq:04}"),
                requester_name: session.full_name,
                category: input.category.trim().to_string(),
                priority: input.priority.trim().to_string(),
                subject: input.subject.trim().to_string(),
                status: "Open".into(),
            },
        );
    }
    Redirect::to("/ops").into_response()
}

async fn ops_project_create(
    State(state): State<AppState>,
    headers: HeaderMap,
    Form(input): Form<CreateProjectInput>,
) -> Response {
    if require_session(&state, &headers).is_none() {
        return Redirect::to("/login").into_response();
    }
    if is_read_only_locked(&state).await {
        return Redirect::to("/settings/license").into_response();
    }
    if let Some(pool) = &state.db {
        let _ = zh_ops::insert_project(pool, state.tenant_id, &input).await;
    } else {
        let mut list = state.demo_projects.write().await;
        list.insert(
            0,
            ProjectRecord {
                id: Uuid::new_v4(),
                project_code: input.project_code.trim().to_string(),
                project_name: input.project_name.trim().to_string(),
                site_location: input.site_location.trim().to_string(),
                project_manager: input.project_manager.trim().to_string(),
                progress_pct: input.progress_pct.min(100),
                health_status: input.health_status.trim().to_string(),
            },
        );
    }
    Redirect::to("/ops").into_response()
}

async fn ops_fleet_create(
    State(state): State<AppState>,
    headers: HeaderMap,
    Form(input): Form<CreateFleetInput>,
) -> Response {
    if require_session(&state, &headers).is_none() {
        return Redirect::to("/login").into_response();
    }
    if is_read_only_locked(&state).await {
        return Redirect::to("/settings/license").into_response();
    }
    if let Some(pool) = &state.db {
        let _ = zh_ops::insert_fleet_log(pool, state.tenant_id, &input).await;
    } else {
        let mut list = state.demo_fleet.write().await;
        list.insert(
            0,
            FleetLogRecord {
                id: Uuid::new_v4(),
                unit_code: input.unit_code.trim().to_string(),
                vehicle_type: input.vehicle_type.trim().to_string(),
                driver_name: input.driver_name.trim().to_string(),
                route_or_site: input.route_or_site.trim().to_string(),
                odometer_km: input.odometer_km.max(0),
                readiness_status: input.readiness_status.trim().to_string(),
            },
        );
    }
    Redirect::to("/ops").into_response()
}

async fn ops_warehouse_create(
    State(state): State<AppState>,
    headers: HeaderMap,
    Form(input): Form<CreateWarehouseItemInput>,
) -> Response {
    if require_session(&state, &headers).is_none() {
        return Redirect::to("/login").into_response();
    }
    if is_read_only_locked(&state).await {
        return Redirect::to("/settings/license").into_response();
    }
    if let Some(pool) = &state.db {
        let _ = zh_ops::insert_warehouse_item(pool, state.tenant_id, &input).await;
    } else {
        let mut list = state.demo_warehouse.write().await;
        list.insert(
            0,
            WarehouseItemRecord {
                id: Uuid::new_v4(),
                sku_code: input.sku_code.trim().to_string(),
                item_name: input.item_name.trim().to_string(),
                category: input.category.trim().to_string(),
                stock_qty: input.stock_qty.max(0),
                min_stock_qty: input.min_stock_qty.max(0),
                unit: input.unit.trim().to_string(),
                warehouse_location: input.warehouse_location.trim().to_string(),
                low_stock: is_low_stock(input.stock_qty.max(0), input.min_stock_qty.max(0)),
            },
        );
    }
    Redirect::to("/ops").into_response()
}

async fn ops_lms_create(
    State(state): State<AppState>,
    headers: HeaderMap,
    Form(input): Form<CreateLmsCourseInput>,
) -> Response {
    if require_session(&state, &headers).is_none() {
        return Redirect::to("/login").into_response();
    }
    if is_read_only_locked(&state).await {
        return Redirect::to("/settings/license").into_response();
    }
    if let Some(pool) = &state.db {
        let _ = zh_ops::insert_lms_course(pool, state.tenant_id, &input).await;
    } else {
        let mut list = state.demo_courses.write().await;
        list.insert(
            0,
            LmsCourseRecord {
                id: Uuid::new_v4(),
                course_code: input.course_code.trim().to_string(),
                title: input.title.trim().to_string(),
                category: input.category.trim().to_string(),
                duration_minutes: input.duration_minutes.max(5),
                pass_score: input.pass_score.min(100),
                enrolled_count: 0,
                status: "Published".into(),
            },
        );
    }
    Redirect::to("/ops").into_response()
}

async fn api_ops_summary(State(state): State<AppState>) -> Json<Value> {
    let audits = state.demo_audits.read().await.len();
    let documents = state.demo_documents.read().await.len();
    let tickets = state.demo_tickets.read().await.len();
    let projects = state.demo_projects.read().await.len();
    let fleet = state.demo_fleet.read().await.len();
    let warehouse = state.demo_warehouse.read().await.len();
    let courses = state.demo_courses.read().await.len();
    Json(json!({
        "ok": true,
        "modules": {
            "iso_audits": audits,
            "iso_documents": documents,
            "it_tickets": tickets,
            "projects": projects,
            "fleet_logs": fleet,
            "warehouse_items": warehouse,
            "lms_courses": courses
        }
    }))
}
