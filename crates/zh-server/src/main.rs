use askama::Template;
use axum::{
    extract::State,
    http::{header, HeaderMap, HeaderValue, StatusCode},
    response::{Html, IntoResponse, Redirect, Response},
    routing::{get, post},
    Form, Json, Router,
};
use chrono::Utc;
use serde::{Deserialize, Serialize};
use sqlx::PgPool;
use std::{fs, net::SocketAddr, sync::Arc};
use tokio::sync::RwLock;
use tower_http::{compression::CompressionLayer, services::ServeDir, set_header::SetResponseHeaderLayer};
use tracing::{info, warn};
use uuid::Uuid;
use zh_core::{
    config::AppConfig,
    license::{LicensePayload, LicenseStatus, LicenseVerifier},
    password::{hash_password, verify_password, VerifyOutcome},
};
use zh_ohs::{compute_kpi, CreateHazardInput, HazardRecord};
use zh_sso::{extract_session_from_cookie_header, issue_session_cookie, SESSION_COOKIE_NAME};

#[derive(Clone)]
struct ActiveLicenseState {
    payload: Option<LicensePayload>,
    status: LicenseStatus,
    error_note: Option<String>,
}

#[derive(Clone)]
struct AppState {
    config: AppConfig,
    db: Option<PgPool>,
    license: Arc<RwLock<ActiveLicenseState>>,
    /// Prototype fallback store used only when DATABASE_URL is not yet configured locally.
    demo_hazards: Arc<RwLock<Vec<HazardRecord>>>,
    demo_admin_hash: String,
}

#[derive(Template)]
#[template(path = "modules/login.html")]
struct LoginTemplate {
    app_name: String,
    error: String,
}

#[derive(Template)]
#[template(path = "modules/ohs_dashboard.html")]
struct OhsDashboardTemplate {
    app_name: String,
    user_name: String,
    user_role: String,
    client_name: String,
    license_badge: String,
    is_read_only: bool,
    db_mode: String,
    trir: String,
    safe_man_hours: String,
    open_hazards: usize,
    closed_hazards: usize,
    active_ptw: usize,
    hazards: Vec<HazardRecord>,
}

#[derive(Template)]
#[template(path = "modules/license_settings.html")]
struct LicenseSettingsTemplate {
    app_name: String,
    user_name: String,
    user_role: String,
    domain: String,
    license_id: String,
    client_name: String,
    license_type: String,
    status_label: String,
    expires_at: String,
    modules_csv: String,
    feedback_ok: String,
    feedback_err: String,
}

#[derive(Deserialize)]
struct LoginForm {
    email: String,
    password: String,
}

#[derive(Deserialize)]
struct LicenseUploadForm {
    raw_license_json: String,
}

#[derive(Serialize)]
struct HealthResponse {
    status: &'static str,
    engine: &'static str,
    database: &'static str,
    license_status: String,
}

fn load_license_from_disk(config: &AppConfig) -> ActiveLicenseState {
    if config.license_public_key_b64.trim().is_empty() {
        return ActiveLicenseState {
            payload: None,
            status: LicenseStatus::Unactivated,
            error_note: Some("LICENSE_PUBLIC_KEY_B64 belum dikonfigurasi pada .env".into()),
        };
    }

    let verifier = match LicenseVerifier::from_base64(&config.license_public_key_b64) {
        Ok(v) => v,
        Err(e) => {
            return ActiveLicenseState {
                payload: None,
                status: LicenseStatus::Unactivated,
                error_note: Some(e.to_string()),
            };
        }
    };

    let raw = match fs::read_to_string(&config.license_file_path) {
        Ok(s) => s,
        Err(_) => {
            return ActiveLicenseState {
                payload: None,
                status: LicenseStatus::Unactivated,
                error_note: Some(format!(
                    "File lisensi belum ditemukan di {}",
                    config.license_file_path
                )),
            };
        }
    };

    match verifier.verify_envelope(&raw, &config.domain, None, Utc::now()) {
        Ok((payload, status)) => ActiveLicenseState {
            payload: Some(payload),
            status,
            error_note: None,
        },
        Err(e) => ActiveLicenseState {
            payload: None,
            status: LicenseStatus::Unactivated,
            error_note: Some(e.to_string()),
        },
    }
}

fn format_license_status(status: &LicenseStatus) -> String {
    match status {
        LicenseStatus::Active => "Active".into(),
        LicenseStatus::RenewalSoon { days_remaining } => {
            format!("Renewal due in {days_remaining}d")
        }
        LicenseStatus::GracePeriod { grace_days_left, .. } => {
            format!("Grace Period ({grace_days_left}d left)")
        }
        LicenseStatus::ReadOnlyLock { days_overdue } => {
            format!("Read-Only Lock ({days_overdue}d overdue)")
        }
        LicenseStatus::Unactivated => "Prototype / Unactivated".into(),
    }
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

async fn root_redirect() -> Redirect {
    Redirect::to("/ohs")
}

async fn login_get(State(state): State<AppState>) -> Response {
    render_html(LoginTemplate {
        app_name: state.config.app_name.clone(),
        error: String::new(),
    })
}

async fn login_post(
    State(state): State<AppState>,
    Form(form): Form<LoginForm>,
) -> Response {
    let email_clean = form.email.trim().to_ascii_lowercase();
    let valid_demo = email_clean == "admin@zeroharm.tech"
        && matches!(
            verify_password(&form.password, &state.demo_admin_hash),
            VerifyOutcome::ValidArgon2 | VerifyOutcome::ValidLegacyBcryptNeedsRehash
        );

    if !valid_demo {
        return render_html(LoginTemplate {
            app_name: state.config.app_name.clone(),
            error: "Email atau kata sandi tidak sesuai. Gunakan akun demo admin@zeroharm.tech / ZeroHarm#2026.".into(),
        });
    }

    let cookie = match issue_session_cookie(
        &Uuid::new_v4().to_string(),
        &Uuid::new_v4().to_string(),
        &email_clean,
        "HSE Site Administrator",
        "admin",
        &state.config.session_secret,
    ) {
        Ok(c) => c,
        Err(e) => return (StatusCode::INTERNAL_SERVER_ERROR, e).into_response(),
    };

    let mut resp = Redirect::to("/ohs").into_response();
    if let Ok(val) = HeaderValue::from_str(&cookie) {
        resp.headers_mut().insert(header::SET_COOKIE, val);
    }
    resp
}

async fn logout_post() -> Response {
    let mut resp = Redirect::to("/login").into_response();
    let clear = format!("{SESSION_COOKIE_NAME}=; HttpOnly; SameSite=Lax; Path=/; Max-Age=0");
    if let Ok(val) = HeaderValue::from_str(&clear) {
        resp.headers_mut().insert(header::SET_COOKIE, val);
    }
    resp
}

async fn ohs_dashboard_get(State(state): State<AppState>, headers: HeaderMap) -> Response {
    let cookie_str = headers
        .get(header::COOKIE)
        .and_then(|v| v.to_str().ok());
    let Some(session) = extract_session_from_cookie_header(cookie_str, &state.config.session_secret)
    else {
        return Redirect::to("/login").into_response();
    };

    let lic = state.license.read().await;
    let client_name = lic
        .payload
        .as_ref()
        .map(|p| p.client_name.clone())
        .unwrap_or_else(|| "ZeroHarm Prototype Workspace".into());
    let is_read_only = matches!(lic.status, LicenseStatus::ReadOnlyLock { .. });
    let license_badge = format_license_status(&lic.status);
    drop(lic);

    let hazards = state.demo_hazards.read().await.clone();
    let kpi = compute_kpi(&hazards, 14);
    let db_mode = if state.db.is_some() {
        "PostgreSQL Connected".into()
    } else {
        "Prototype In-Memory (Set DATABASE_URL for PostgreSQL)".into()
    };

    render_html(OhsDashboardTemplate {
        app_name: state.config.app_name.clone(),
        user_name: session.full_name,
        user_role: session.role,
        client_name,
        license_badge,
        is_read_only,
        db_mode,
        trir: kpi.trir,
        safe_man_hours: format!("1,284,500"),
        open_hazards: kpi.open_hazards,
        closed_hazards: kpi.closed_hazards,
        active_ptw: kpi.active_ptw,
        hazards,
    })
}

async fn ohs_hazard_create(
    State(state): State<AppState>,
    headers: HeaderMap,
    Form(input): Form<CreateHazardInput>,
) -> Response {
    let cookie_str = headers
        .get(header::COOKIE)
        .and_then(|v| v.to_str().ok());
    let Some(session) = extract_session_from_cookie_header(cookie_str, &state.config.session_secret)
    else {
        return Redirect::to("/login").into_response();
    };

    // Enforce Read-Only Lock if license is past grace period
    {
        let lic = state.license.read().await;
        if matches!(lic.status, LicenseStatus::ReadOnlyLock { .. }) {
            return Redirect::to("/settings/license").into_response();
        }
    }

    if !input.title.trim().is_empty() && !input.location.trim().is_empty() {
        let mut list = state.demo_hazards.write().await;
        let seq = list.len() + 101;
        list.insert(
            0,
            HazardRecord {
                id: Uuid::new_v4(),
                report_code: format!("HZ-2026-{seq:04}"),
                title: input.title.trim().to_string(),
                location: input.location.trim().to_string(),
                category: input.category.trim().to_string(),
                risk_level: input.risk_level.trim().to_string(),
                status: "Open".into(),
                reporter_name: session.full_name,
                created_at: Utc::now(),
            },
        );
    }

    Redirect::to("/ohs").into_response()
}

async fn license_settings_get(State(state): State<AppState>, headers: HeaderMap) -> Response {
    let cookie_str = headers
        .get(header::COOKIE)
        .and_then(|v| v.to_str().ok());
    let Some(session) = extract_session_from_cookie_header(cookie_str, &state.config.session_secret)
    else {
        return Redirect::to("/login").into_response();
    };

    let lic = state.license.read().await;
    render_license_page(&state, &session.full_name, &session.role, &lic, "", "")
}

async fn license_settings_post(
    State(state): State<AppState>,
    headers: HeaderMap,
    Form(form): Form<LicenseUploadForm>,
) -> Response {
    let cookie_str = headers
        .get(header::COOKIE)
        .and_then(|v| v.to_str().ok());
    let Some(session) = extract_session_from_cookie_header(cookie_str, &state.config.session_secret)
    else {
        return Redirect::to("/login").into_response();
    };

    let verifier = match LicenseVerifier::from_base64(&state.config.license_public_key_b64) {
        Ok(v) => v,
        Err(e) => {
            let lic = state.license.read().await;
            return render_license_page(
                &state,
                &session.full_name,
                &session.role,
                &lic,
                "",
                &format!("Public key server belum valid: {e}"),
            );
        }
    };

    match verifier.verify_envelope(
        form.raw_license_json.trim(),
        &state.config.domain,
        None,
        Utc::now(),
    ) {
        Ok((payload, status)) => {
            let _ = fs::write(&state.config.license_file_path, form.raw_license_json.trim());
            let mut lic = state.license.write().await;
            lic.payload = Some(payload);
            lic.status = status;
            lic.error_note = None;
            render_license_page(
                &state,
                &session.full_name,
                &session.role,
                &lic,
                "Lisensi Ed25519 terverifikasi dan langsung aktif (hot-reload tanpa restart server).",
                "",
            )
        }
        Err(e) => {
            let lic = state.license.read().await;
            render_license_page(
                &state,
                &session.full_name,
                &session.role,
                &lic,
                "",
                &format!("Verifikasi lisensi gagal: {e}"),
            )
        }
    }
}

fn render_license_page(
    state: &AppState,
    user_name: &str,
    user_role: &str,
    lic: &ActiveLicenseState,
    ok_msg: &str,
    err_msg: &str,
) -> Response {
    let (license_id, client_name, license_type, expires_at, modules_csv) =
        if let Some(p) = &lic.payload {
            (
                p.license_id.clone(),
                p.client_name.clone(),
                format!("{:?}", p.license_type),
                p.expires_at
                    .map(|d| d.format("%Y-%m-%d UTC").to_string())
                    .unwrap_or_else(|| "Perpetual (No Expiry)".into()),
                p.enabled_modules.join(", "),
            )
        } else {
            (
                "-".into(),
                "Belum Diaktivasi".into(),
                "-".into(),
                "-".into(),
                "ohs (prototype)".into(),
            )
        };

    let err_combined = if !err_msg.is_empty() {
        err_msg.to_string()
    } else {
        lic.error_note.clone().unwrap_or_default()
    };

    render_html(LicenseSettingsTemplate {
        app_name: state.config.app_name.clone(),
        user_name: user_name.to_string(),
        user_role: user_role.to_string(),
        domain: state.config.domain.clone(),
        license_id,
        client_name,
        license_type,
        status_label: format_license_status(&lic.status),
        expires_at,
        modules_csv,
        feedback_ok: ok_msg.to_string(),
        feedback_err: err_combined,
    })
}

async fn api_health(State(state): State<AppState>) -> Json<HealthResponse> {
    let lic = state.license.read().await;
    Json(HealthResponse {
        status: "ok",
        engine: "zeroharm-rust-axum",
        database: if state.db.is_some() {
            "postgresql"
        } else {
            "in-memory-prototype"
        },
        license_status: format_license_status(&lic.status),
    })
}

async fn api_ohs_summary(State(state): State<AppState>) -> Json<zh_ohs::OhsKpiSummary> {
    let hazards = state.demo_hazards.read().await;
    Json(compute_kpi(&hazards, 14))
}

#[tokio::main]
async fn main() {
    tracing_subscriber::fmt()
        .with_env_filter(
            tracing_subscriber::EnvFilter::try_from_default_env()
                .unwrap_or_else(|_| "zh_server=info,tower_http=info".into()),
        )
        .init();

    let config = AppConfig::from_env();
    let db = if !config.database_url.trim().is_empty() {
        match zh_db::connect_pool(&config.database_url).await {
            Ok(pool) => {
                info!("Connected to PostgreSQL successfully");
                Some(pool)
            }
            Err(e) => {
                warn!("PostgreSQL unavailable ({e}); running in local prototype mode");
                None
            }
        }
    } else {
        info!("DATABASE_URL not set; running in local prototype mode");
        None
    };

    let initial_license = load_license_from_disk(&config);
    let demo_admin_hash = hash_password("ZeroHarm#2026").expect("argon2 hash");

    let initial_hazards = vec![
        HazardRecord {
            id: Uuid::new_v4(),
            report_code: "HZ-2026-0102".into(),
            title: "Guardrail platform scaffolding lantai 3 belum terpasang toeboard".into(),
            location: "Smelter Furnace Bay 2".into(),
            category: "Unsafe Condition".into(),
            risk_level: "High".into(),
            status: "Open".into(),
            reporter_name: "Andi Pratama".into(),
            created_at: Utc::now(),
        },
        HazardRecord {
            id: Uuid::new_v4(),
            report_code: "HZ-2026-0101".into(),
            title: "Kabel las melintas jalur pejalan kaki tanpa pelindung ramp".into(),
            location: "Workshop Fabrikasi Sektor A".into(),
            category: "Housekeeping".into(),
            risk_level: "Medium".into(),
            status: "Closed".into(),
            reporter_name: "Budi Santoso".into(),
            created_at: Utc::now(),
        },
    ];

    let state = AppState {
        config: config.clone(),
        db,
        license: Arc::new(RwLock::new(initial_license)),
        demo_hazards: Arc::new(RwLock::new(initial_hazards)),
        demo_admin_hash,
    };

    let app = Router::new()
        .route("/", get(root_redirect))
        .route("/login", get(login_get).post(login_post))
        .route("/logout", post(logout_post))
        .route("/ohs", get(ohs_dashboard_get))
        .route("/ohs/hazards", post(ohs_hazard_create))
        .route(
            "/settings/license",
            get(license_settings_get).post(license_settings_post),
        )
        .route("/api/v1/health", get(api_health))
        .route("/api/v1/ohs/summary", get(api_ohs_summary))
        .nest_service("/static", ServeDir::new("static"))
        .layer(CompressionLayer::new())
        .layer(SetResponseHeaderLayer::overriding(
            header::X_FRAME_OPTIONS,
            HeaderValue::from_static("DENY"),
        ))
        .layer(SetResponseHeaderLayer::overriding(
            header::X_CONTENT_TYPE_OPTIONS,
            HeaderValue::from_static("nosniff"),
        ))
        .layer(SetResponseHeaderLayer::overriding(
            header::REFERRER_POLICY,
            HeaderValue::from_static("strict-origin-when-cross-origin"),
        ))
        .with_state(state);

    let addr: SocketAddr = config
        .bind_addr()
        .parse()
        .expect("valid APP_HOST:APP_PORT");
    info!("ZeroHarm Enterprise Suite (Rust) listening on http://{addr}");
    let listener = tokio::net::TcpListener::bind(addr).await.expect("bind");
    axum::serve(listener, app).await.expect("serve");
}
