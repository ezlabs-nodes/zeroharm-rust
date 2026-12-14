mod api;
mod routes;

use askama::Template;
use axum::{
    extract::{Path, Query, State},
    http::{header, HeaderMap, HeaderValue, StatusCode},
    response::{Html, IntoResponse, Redirect, Response},
    routing::{get, post},
    Form, Json, Router,
};
use chrono::{Duration, Utc};
use serde::{Deserialize, Serialize};
use sqlx::PgPool;
use std::{fs, net::SocketAddr, sync::Arc};
use tokio::sync::RwLock;
use tower_http::{
    compression::CompressionLayer,
    services::{ServeDir, ServeFile},
    set_header::SetResponseHeaderLayer,
};
use tracing::{info, warn};
use uuid::Uuid;
use zh_core::{
    config::AppConfig,
    license::{LicensePayload, LicenseStatus, LicenseVerifier},
    password::{hash_password, verify_password, VerifyOutcome},
};
use zh_ohs::{
    apply_permit_decision, compute_kpi,
    extended::{
        compute_risk_rating, CreateEmergencyInput, CreateEnvLogInput, CreateRiskInput,
        CreateSafetyMomentInput, EmergencyDrillRecord, EnvLogRecord, RiskRegisterRecord,
        SafetyMomentRecord,
    },
    export_hazards_csv, export_permits_csv,
    modules_extra::{
        evaluate_training_status, export_training_csv, CalendarTaskRecord, CopilotLogRecord,
        CopilotQueryInput, CreateCalendarTaskInput, CreateKpiIndicatorInput,
        CreateNotificationInput, CreateTrainingInput, CreateUserInput, KpiIndicatorRecord,
        NotificationRecord, TrainingRecord, UserDirectoryRecord,
    },
    required_approval_level, ApprovePermitInput, CreateHazardInput, CreateIncidentInput,
    CreateInspectionInput, CreatePermitInput, FiveWhyRca, HazardRecord, IncidentRecord,
    InspectionRecord, PermitRecord, SaveRcaInput,
};
use zh_sso::{
    extract_session_from_cookie_header,
    handoff::verify_sso_handoff,
    issue_session_cookie,
    oauth::OAuthProviderConfig,
    totp::{build_otpauth_uri, generate_totp_secret, verify_totp},
    SESSION_COOKIE_NAME,
};

#[derive(Clone)]
struct ActiveLicenseState {
    payload: Option<LicensePayload>,
    status: LicenseStatus,
    error_note: Option<String>,
}

#[derive(Clone)]
pub(crate) struct AppState {
    pub(crate) config: AppConfig,
    pub(crate) db: Option<PgPool>,
    pub(crate) tenant_id: Uuid,
    license: Arc<RwLock<ActiveLicenseState>>,
    /// Prototype fallback store used only when DATABASE_URL is not yet configured locally.
    pub(crate) demo_hazards: Arc<RwLock<Vec<HazardRecord>>>,
    pub(crate) demo_permits: Arc<RwLock<Vec<PermitRecord>>>,
    pub(crate) demo_inspections: Arc<RwLock<Vec<InspectionRecord>>>,
    pub(crate) demo_incidents: Arc<RwLock<Vec<IncidentRecord>>>,
    demo_risks: Arc<RwLock<Vec<RiskRegisterRecord>>>,
    demo_drills: Arc<RwLock<Vec<EmergencyDrillRecord>>>,
    demo_env_logs: Arc<RwLock<Vec<EnvLogRecord>>>,
    demo_moments: Arc<RwLock<Vec<SafetyMomentRecord>>>,
    demo_calendar: Arc<RwLock<Vec<CalendarTaskRecord>>>,
    pub(crate) demo_trainings: Arc<RwLock<Vec<TrainingRecord>>>,
    demo_indicators: Arc<RwLock<Vec<KpiIndicatorRecord>>>,
    demo_notifications: Arc<RwLock<Vec<NotificationRecord>>>,
    demo_users: Arc<RwLock<Vec<UserDirectoryRecord>>>,
    demo_copilot: Arc<RwLock<Vec<CopilotLogRecord>>>,
    pub(crate) demo_employees: Arc<RwLock<Vec<zh_hrms::EmployeeRecord>>>,
    pub(crate) demo_roster: Arc<RwLock<Vec<zh_hrms::RosterShiftRecord>>>,
    pub(crate) demo_attendance: Arc<RwLock<Vec<zh_hrms::AttendanceLogRecord>>>,
    pub(crate) demo_contractors: Arc<RwLock<Vec<zh_csms::ContractorRecord>>>,
    pub(crate) demo_certificates: Arc<RwLock<Vec<zh_csms::CsmsCertificateRecord>>>,
    pub(crate) demo_safety_plans: Arc<RwLock<Vec<zh_csms::SafetyPlanRecord>>>,
    pub(crate) demo_audits: Arc<RwLock<Vec<zh_ops::IsoAuditRecord>>>,
    pub(crate) demo_documents: Arc<RwLock<Vec<zh_ops::IsoDocumentRecord>>>,
    pub(crate) demo_tickets: Arc<RwLock<Vec<zh_ops::ItTicketRecord>>>,
    pub(crate) demo_projects: Arc<RwLock<Vec<zh_ops::ProjectRecord>>>,
    pub(crate) demo_fleet: Arc<RwLock<Vec<zh_ops::FleetLogRecord>>>,
    pub(crate) demo_warehouse: Arc<RwLock<Vec<zh_ops::WarehouseItemRecord>>>,
    pub(crate) demo_courses: Arc<RwLock<Vec<zh_ops::LmsCourseRecord>>>,
    pub(crate) demo_admin_hash: String,
    pub(crate) otp_challenges: Arc<RwLock<std::collections::HashMap<String, (String, i64)>>>,
}

impl AppState {
    pub(crate) async fn license_badge(&self) -> String {
        license_chrome(self).await.1
    }
}

#[derive(Template)]
#[template(path = "modules/auth/login.html")]
struct LoginTemplate {
    app_name: String,
    error: String,
}

#[derive(Template)]
#[template(path = "modules/ohs/dashboard/index.html")]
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
    pending_ptw: usize,
    total_permits: usize,
    total_inspections: usize,
    open_inspections: usize,
    total_incidents: usize,
    hazards: Vec<HazardRecord>,
    recent_incidents: Vec<IncidentRecord>,
}

#[derive(Template)]
#[template(path = "modules/ohs/permit/index.html")]
struct OhsPermitsTemplate {
    app_name: String,
    user_name: String,
    user_role: String,
    client_name: String,
    license_badge: String,
    is_read_only: bool,
    active_count: usize,
    pending_count: usize,
    permits: Vec<PermitRecord>,
}

#[derive(Template)]
#[template(path = "modules/ohs/inspection/index.html")]
struct OhsInspectionsTemplate {
    app_name: String,
    client_name: String,
    license_badge: String,
    is_read_only: bool,
    inspections: Vec<InspectionRecord>,
}

#[derive(Template)]
#[template(path = "modules/ohs/incident/index.html")]
struct OhsIncidentsTemplate {
    app_name: String,
    user_name: String,
    client_name: String,
    license_badge: String,
    is_read_only: bool,
    incidents: Vec<IncidentRecord>,
}

#[derive(Template)]
#[template(path = "modules/ohs/risk-register/index.html")]
struct OhsRiskRegisterTemplate {
    app_name: String,
    client_name: String,
    is_read_only: bool,
    risks: Vec<RiskRegisterRecord>,
}

#[derive(Template)]
#[template(path = "modules/ohs/emergency/index.html")]
struct OhsEmergencyTemplate {
    app_name: String,
    client_name: String,
    is_read_only: bool,
    drills: Vec<EmergencyDrillRecord>,
}

#[derive(Template)]
#[template(path = "modules/ohs/environment/index.html")]
struct OhsEnvironmentTemplate {
    app_name: String,
    client_name: String,
    is_read_only: bool,
    logs: Vec<EnvLogRecord>,
}

#[derive(Template)]
#[template(path = "modules/ohs/safety-moment/index.html")]
struct OhsSafetyMomentTemplate {
    app_name: String,
    client_name: String,
    is_read_only: bool,
    moments: Vec<SafetyMomentRecord>,
}

#[derive(Template)]
#[template(path = "modules/ohs/calendar/index.html")]
struct OhsCalendarTemplate {
    app_name: String,
    user_name: String,
    client_name: String,
    is_read_only: bool,
    tasks: Vec<CalendarTaskRecord>,
}

#[derive(Template)]
#[template(path = "modules/ohs/training/index.html")]
struct OhsTrainingTemplate {
    app_name: String,
    client_name: String,
    is_read_only: bool,
    records: Vec<TrainingRecord>,
}

#[derive(Template)]
#[template(path = "modules/ohs/indicator/index.html")]
struct OhsIndicatorsTemplate {
    app_name: String,
    client_name: String,
    is_read_only: bool,
    indicators: Vec<KpiIndicatorRecord>,
}

#[derive(Template)]
#[template(path = "modules/ohs/notifications/index.html")]
struct OhsNotificationsTemplate {
    app_name: String,
    client_name: String,
    is_read_only: bool,
    notifications: Vec<NotificationRecord>,
}

#[derive(Template)]
#[template(path = "modules/ohs/users/index.html")]
struct OhsUsersTemplate {
    app_name: String,
    client_name: String,
    is_read_only: bool,
    users: Vec<UserDirectoryRecord>,
}

#[derive(Template)]
#[template(path = "modules/ohs/ai-copilot/index.html")]
struct OhsAiCopilotTemplate {
    app_name: String,
    client_name: String,
    is_read_only: bool,
    logs: Vec<CopilotLogRecord>,
}

struct PrintRow {
    code: String,
    title: String,
    detail: String,
    level: String,
    status: String,
}

#[derive(Template)]
#[template(path = "modules/ohs/print/report.html")]
struct PrintReportTemplate {
    report_title: String,
    client_name: String,
    generated_at: String,
    rows: Vec<PrintRow>,
}

#[derive(Template)]
#[template(path = "modules/settings/license.html")]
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

#[derive(Template)]
#[template(path = "modules/auth/security_2fa.html")]
struct SecuritySettingsTemplate {
    app_name: String,
    client_name: String,
    user_email: String,
    totp_secret: String,
    otpauth_uri: String,
    google_configured: bool,
    microsoft_configured: bool,
    sso_handoff_configured: bool,
    feedback_ok: String,
    feedback_err: String,
}

#[derive(Deserialize)]
struct OAuthCallbackQuery {
    code: Option<String>,
    error: Option<String>,
}

#[derive(Deserialize)]
struct SsoHandoffQuery {
    token: String,
}

#[derive(Deserialize)]
struct TotpVerifyForm {
    secret_b32: String,
    totp_code: String,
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
        LicenseStatus::GracePeriod {
            grace_days_left, ..
        } => {
            format!("Grace Period ({grace_days_left}d left)")
        }
        LicenseStatus::ReadOnlyLock { days_overdue } => {
            format!("Read-Only Lock ({days_overdue}d overdue)")
        }
        LicenseStatus::Unactivated => "Prototype / Unactivated".into(),
    }
}

fn format_thousands(n: u64) -> String {
    let s = n.to_string();
    let mut out = String::with_capacity(s.len() + s.len() / 3);
    for (idx, ch) in s.chars().rev().enumerate() {
        if idx > 0 && idx % 3 == 0 {
            out.push(',');
        }
        out.push(ch);
    }
    out.chars().rev().collect()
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

pub(crate) fn require_session(
    state: &AppState,
    headers: &HeaderMap,
) -> Option<zh_core::session::SessionClaims> {
    let cookie_str = headers
        .get(header::COOKIE)
        .and_then(|v| v.to_str().ok());
    extract_session_from_cookie_header(cookie_str, &state.config.session_secret)
}

pub(crate) async fn license_chrome(state: &AppState) -> (String, String, bool) {
    let lic = state.license.read().await;
    let client_name = lic
        .payload
        .as_ref()
        .map(|p| p.client_name.clone())
        .unwrap_or_else(|| "ZeroHarm Prototype Workspace".into());
    let is_read_only = matches!(lic.status, LicenseStatus::ReadOnlyLock { .. });
    let license_badge = format_license_status(&lic.status);
    (client_name, license_badge, is_read_only)
}

pub(crate) async fn is_read_only_locked(state: &AppState) -> bool {
    let lic = state.license.read().await;
    matches!(lic.status, LicenseStatus::ReadOnlyLock { .. })
}

async fn root_redirect(State(state): State<AppState>, headers: HeaderMap) -> Redirect {
    let cookie = headers.get(header::COOKIE).and_then(|v| v.to_str().ok());
    let is_authenticated =
        extract_session_from_cookie_header(cookie, &state.config.session_secret).is_some();
    let host = routes::subdomain::extract_request_host(&headers);
    let target = routes::subdomain::resolve_root_target_from_host(&host, is_authenticated);
    Redirect::to(target)
}

async fn login_get(State(state): State<AppState>) -> Response {
    render_html(LoginTemplate {
        app_name: state.config.app_name.clone(),
        error: String::new(),
    })
}

async fn login_post(State(state): State<AppState>, Form(form): Form<LoginForm>) -> Response {
    let email_clean = form.email.trim().to_ascii_lowercase();

    let (user_id, tenant_id, full_name, role) = if let Some(pool) = &state.db {
        match zh_sso::repo::authenticate_local(pool, state.tenant_id, &email_clean, &form.password)
            .await
        {
            Ok(Some(user)) => (
                user.id.to_string(),
                user.tenant_id.to_string(),
                user.full_name,
                user.global_role,
            ),
            _ => {
                return render_html(LoginTemplate {
                    app_name: state.config.app_name.clone(),
                    error: "Email atau kata sandi tidak sesuai.".into(),
                });
            }
        }
    } else {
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
        (
            Uuid::new_v4().to_string(),
            state.tenant_id.to_string(),
            "HSE Site Administrator".to_string(),
            "Superadmin".to_string(),
        )
    };

    let cookie = match issue_session_cookie(
        &user_id,
        &tenant_id,
        &email_clean,
        &full_name,
        &role,
        &state.config.session_secret,
    ) {
        Ok(c) => c,
        Err(e) => return (StatusCode::INTERNAL_SERVER_ERROR, e).into_response(),
    };

    let mut resp = Redirect::to("/summit").into_response();
    if let Ok(val) = HeaderValue::from_str(&cookie) {
        resp.headers_mut().insert(header::SET_COOKIE, val);
    }
    resp
}

async fn sso_handoff_get(
    State(state): State<AppState>,
    Query(q): Query<SsoHandoffQuery>,
) -> Response {
    match verify_sso_handoff(
        &q.token,
        &state.config.domain,
        &state.config.sso_handoff_secret,
        Utc::now().timestamp(),
    ) {
        Ok(claims) => {
            let cookie = match issue_session_cookie(
                &Uuid::new_v4().to_string(),
                &state.tenant_id.to_string(),
                &claims.email,
                &claims.full_name,
                &claims.role,
                &state.config.session_secret,
            ) {
                Ok(c) => c,
                Err(e) => return (StatusCode::INTERNAL_SERVER_ERROR, e).into_response(),
            };
            let mut resp = Redirect::to("/summit").into_response();
            if let Ok(val) = HeaderValue::from_str(&cookie) {
                resp.headers_mut().insert(header::SET_COOKIE, val);
            }
            resp
        }
        Err(msg) => render_html(LoginTemplate {
            app_name: state.config.app_name.clone(),
            error: msg,
        }),
    }
}

async fn oauth_google_start(State(state): State<AppState>) -> Response {
    let oauth = OAuthProviderConfig::from_env();
    let nonce = Uuid::new_v4().to_string();
    match oauth.google_auth_url(&nonce) {
        Some(url) => Redirect::temporary(&url).into_response(),
        None => render_html(LoginTemplate {
            app_name: state.config.app_name.clone(),
            error: "Google OAuth belum dikonfigurasi pada .env (GOOGLE_CLIENT_ID / GOOGLE_REDIRECT_URI).".into(),
        }),
    }
}

async fn oauth_microsoft_start(State(state): State<AppState>) -> Response {
    let oauth = OAuthProviderConfig::from_env();
    let nonce = Uuid::new_v4().to_string();
    match oauth.microsoft_auth_url(&nonce) {
        Some(url) => Redirect::temporary(&url).into_response(),
        None => render_html(LoginTemplate {
            app_name: state.config.app_name.clone(),
            error: "Microsoft Entra ID belum dikonfigurasi pada .env (MICROSOFT_CLIENT_ID / MICROSOFT_REDIRECT_URI).".into(),
        }),
    }
}

async fn oauth_google_callback(
    State(state): State<AppState>,
    Query(q): Query<OAuthCallbackQuery>,
) -> Response {
    if let Some(err) = q.error {
        return render_html(LoginTemplate {
            app_name: state.config.app_name.clone(),
            error: format!("Login Google dibatalkan atau gagal: {err}"),
        });
    }
    let Some(code) = q.code else {
        return render_html(LoginTemplate {
            app_name: state.config.app_name.clone(),
            error: "Kode otorisasi Google tidak ditemukan.".into(),
        });
    };
    let oauth = OAuthProviderConfig::from_env();
    match oauth.exchange_google_code(&code).await {
        Ok(profile) => {
            let cookie = match issue_session_cookie(
                &Uuid::new_v4().to_string(),
                &state.tenant_id.to_string(),
                &profile.email,
                &profile.full_name,
                "HSE Manager",
                &state.config.session_secret,
            ) {
                Ok(c) => c,
                Err(e) => return (StatusCode::INTERNAL_SERVER_ERROR, e).into_response(),
            };
            let mut resp = Redirect::to("/summit").into_response();
            if let Ok(val) = HeaderValue::from_str(&cookie) {
                resp.headers_mut().insert(header::SET_COOKIE, val);
            }
            resp
        }
        Err(msg) => render_html(LoginTemplate {
            app_name: state.config.app_name.clone(),
            error: msg,
        }),
    }
}

async fn oauth_microsoft_callback(
    State(state): State<AppState>,
    Query(q): Query<OAuthCallbackQuery>,
) -> Response {
    if let Some(err) = q.error {
        return render_html(LoginTemplate {
            app_name: state.config.app_name.clone(),
            error: format!("Login Microsoft M365 dibatalkan atau gagal: {err}"),
        });
    }
    let Some(code) = q.code else {
        return render_html(LoginTemplate {
            app_name: state.config.app_name.clone(),
            error: "Kode otorisasi Microsoft tidak ditemukan.".into(),
        });
    };
    let oauth = OAuthProviderConfig::from_env();
    match oauth.exchange_microsoft_code(&code).await {
        Ok(profile) => {
            let cookie = match issue_session_cookie(
                &Uuid::new_v4().to_string(),
                &state.tenant_id.to_string(),
                &profile.email,
                &profile.full_name,
                "HSE Manager",
                &state.config.session_secret,
            ) {
                Ok(c) => c,
                Err(e) => return (StatusCode::INTERNAL_SERVER_ERROR, e).into_response(),
            };
            let mut resp = Redirect::to("/summit").into_response();
            if let Ok(val) = HeaderValue::from_str(&cookie) {
                resp.headers_mut().insert(header::SET_COOKIE, val);
            }
            resp
        }
        Err(msg) => render_html(LoginTemplate {
            app_name: state.config.app_name.clone(),
            error: msg,
        }),
    }
}

async fn security_settings_get(State(state): State<AppState>, headers: HeaderMap) -> Response {
    let Some(session) = require_session(&state, &headers) else {
        return Redirect::to("/login").into_response();
    };
    let (client_name, _, _) = license_chrome(&state).await;
    let oauth = OAuthProviderConfig::from_env();
    let secret = generate_totp_secret();
    let uri = build_otpauth_uri(&state.config.app_name, &session.email, &secret);

    render_html(SecuritySettingsTemplate {
        app_name: state.config.app_name.clone(),
        client_name,
        user_email: session.email,
        totp_secret: secret,
        otpauth_uri: uri,
        google_configured: !oauth.google_client_id.trim().is_empty(),
        microsoft_configured: !oauth.microsoft_client_id.trim().is_empty(),
        sso_handoff_configured: !state.config.sso_handoff_secret.trim().is_empty(),
        feedback_ok: String::new(),
        feedback_err: String::new(),
    })
}

async fn security_totp_verify_post(
    State(state): State<AppState>,
    headers: HeaderMap,
    Form(form): Form<TotpVerifyForm>,
) -> Response {
    let Some(session) = require_session(&state, &headers) else {
        return Redirect::to("/login").into_response();
    };
    let (client_name, _, _) = license_chrome(&state).await;
    let oauth = OAuthProviderConfig::from_env();
    let now_secs = Utc::now().timestamp().max(0) as u64;
    let valid = verify_totp(&form.secret_b32, &form.totp_code, now_secs, 1);

    let (ok_msg, err_msg) = if valid {
        if let (Some(pool), Ok(uid)) = (&state.db, Uuid::parse_str(&session.user_id)) {
            let _ = zh_sso::repo::save_totp_secret(
                pool,
                state.tenant_id,
                uid,
                form.secret_b32.trim(),
                true,
            )
            .await;
        }
        (
            "Two-Factor Authentication (TOTP) berhasil diverifikasi dan diaktifkan.".to_string(),
            String::new(),
        )
    } else {
        (
            String::new(),
            "Kode TOTP 6 digit tidak valid atau sudah kedaluwarsa. Periksa waktu perangkat Anda."
                .to_string(),
        )
    };

    let uri = build_otpauth_uri(&state.config.app_name, &session.email, form.secret_b32.trim());
    render_html(SecuritySettingsTemplate {
        app_name: state.config.app_name.clone(),
        client_name,
        user_email: session.email,
        totp_secret: form.secret_b32,
        otpauth_uri: uri,
        google_configured: !oauth.google_client_id.trim().is_empty(),
        microsoft_configured: !oauth.microsoft_client_id.trim().is_empty(),
        sso_handoff_configured: !state.config.sso_handoff_secret.trim().is_empty(),
        feedback_ok: ok_msg,
        feedback_err: err_msg,
    })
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
    let Some(session) = require_session(&state, &headers) else {
        return Redirect::to("/login").into_response();
    };

    let (client_name, license_badge, is_read_only) = license_chrome(&state).await;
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

    let db_mode = if state.db.is_some() {
        "PostgreSQL Connected".into()
    } else {
        "Prototype In-Memory (Set DATABASE_URL for PostgreSQL)".into()
    };

    let total_permits = permits.len();
    let total_inspections = inspections.len();
    let open_inspections = inspections
        .iter()
        .filter(|i| i.overall_status != "Pass")
        .count();
    let total_incidents = incidents.len();
    let recent_incidents: Vec<IncidentRecord> = incidents.into_iter().take(3).collect();
    let recent_hazards: Vec<HazardRecord> = hazards.into_iter().take(12).collect();

    render_html(OhsDashboardTemplate {
        app_name: state.config.app_name.clone(),
        user_name: session.full_name,
        user_role: session.role,
        client_name,
        license_badge,
        is_read_only,
        db_mode,
        trir: kpi.trir,
        safe_man_hours: if kpi.safe_man_hours == 0 {
            "0".into()
        } else {
            format_thousands(kpi.safe_man_hours)
        },
        open_hazards: kpi.open_hazards,
        closed_hazards: kpi.closed_hazards,
        active_ptw: kpi.active_ptw,
        pending_ptw: kpi.pending_ptw,
        total_permits,
        total_inspections,
        open_inspections,
        total_incidents,
        hazards: recent_hazards,
        recent_incidents,
    })
}

async fn ohs_hazard_create(
    State(state): State<AppState>,
    headers: HeaderMap,
    Form(input): Form<CreateHazardInput>,
) -> Response {
    let Some(session) = require_session(&state, &headers) else {
        return Redirect::to("/login").into_response();
    };
    if is_read_only_locked(&state).await {
        return Redirect::to("/settings/license").into_response();
    }

    if !input.title.trim().is_empty() && !input.location.trim().is_empty() {
        if let Some(pool) = &state.db {
            if let Err(e) =
                zh_ohs::repo::insert_hazard(pool, state.tenant_id, &session.full_name, &input).await
            {
                warn!("Failed to insert hazard into PostgreSQL: {e}");
            }
        } else {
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
    }

    Redirect::to("/ohs").into_response()
}

async fn ohs_hazard_close(
    State(state): State<AppState>,
    headers: HeaderMap,
    Path(id): Path<Uuid>,
) -> Response {
    if require_session(&state, &headers).is_none() {
        return Redirect::to("/login").into_response();
    }
    if is_read_only_locked(&state).await {
        return Redirect::to("/settings/license").into_response();
    }

    if let Some(pool) = &state.db {
        if let Err(e) = zh_ohs::repo::close_hazard(pool, state.tenant_id, id).await {
            warn!("Failed to close hazard in PostgreSQL: {e}");
        }
    } else {
        let mut list = state.demo_hazards.write().await;
        if let Some(h) = list.iter_mut().find(|item| item.id == id) {
            h.status = "Closed".into();
        }
    }
    Redirect::to("/ohs").into_response()
}

async fn ohs_hazards_export_csv(State(state): State<AppState>, headers: HeaderMap) -> Response {
    if require_session(&state, &headers).is_none() {
        return Redirect::to("/login").into_response();
    }
    let hazards = if let Some(pool) = &state.db {
        zh_ohs::repo::list_hazards(pool, state.tenant_id)
            .await
            .unwrap_or_default()
    } else {
        state.demo_hazards.read().await.clone()
    };
    let body = export_hazards_csv(&hazards);
    let mut resp = (StatusCode::OK, body).into_response();
    resp.headers_mut().insert(
        header::CONTENT_TYPE,
        HeaderValue::from_static("text/csv; charset=utf-8"),
    );
    resp.headers_mut().insert(
        header::CONTENT_DISPOSITION,
        HeaderValue::from_static("attachment; filename=\"zeroharm-hazards.csv\""),
    );
    resp
}

async fn ohs_permits_get(State(state): State<AppState>, headers: HeaderMap) -> Response {
    let Some(session) = require_session(&state, &headers) else {
        return Redirect::to("/login").into_response();
    };
    let (client_name, license_badge, is_read_only) = license_chrome(&state).await;
    let permits = if let Some(pool) = &state.db {
        zh_ohs::repo::list_permits(pool, state.tenant_id)
            .await
            .unwrap_or_default()
    } else {
        state.demo_permits.read().await.clone()
    };
    let active_count = permits
        .iter()
        .filter(|p| p.status.eq_ignore_ascii_case("Active"))
        .count();
    let pending_count = permits
        .iter()
        .filter(|p| p.status.eq_ignore_ascii_case("Waiting Approval"))
        .count();

    render_html(OhsPermitsTemplate {
        app_name: state.config.app_name.clone(),
        user_name: session.full_name,
        user_role: session.role,
        client_name,
        license_badge,
        is_read_only,
        active_count,
        pending_count,
        permits,
    })
}

async fn ohs_permit_create(
    State(state): State<AppState>,
    headers: HeaderMap,
    Form(input): Form<CreatePermitInput>,
) -> Response {
    if require_session(&state, &headers).is_none() {
        return Redirect::to("/login").into_response();
    }
    if is_read_only_locked(&state).await {
        return Redirect::to("/settings/license").into_response();
    }

    if !input.work_description.trim().is_empty() && !input.location.trim().is_empty() {
        if let Some(pool) = &state.db {
            if let Err(e) = zh_ohs::repo::insert_permit(pool, state.tenant_id, &input).await {
                warn!("Failed to insert permit into PostgreSQL: {e}");
            }
        } else {
            let mut list = state.demo_permits.write().await;
            let seq = list.len() + 1;
            let now = Utc::now();
            let hours = input.duration_hours.unwrap_or(12).clamp(1, 168);
            let req_level = required_approval_level(&input.risk_level);
            list.insert(
                0,
                PermitRecord {
                    id: Uuid::new_v4(),
                    permit_number: format!("PTW-2026-{seq:04}"),
                    work_type: input.work_type.trim().to_string(),
                    work_description: input.work_description.trim().to_string(),
                    location: input.location.trim().to_string(),
                    working_shift: input.working_shift.trim().to_string(),
                    contractor_name: input
                        .contractor_name
                        .unwrap_or_default()
                        .trim()
                        .to_string(),
                    supervisor_owner: input.supervisor_owner.trim().to_string(),
                    risk_level: input.risk_level.trim().to_string(),
                    status: "Waiting Approval".into(),
                    current_approval_level: 1,
                    required_approval_level: req_level,
                    gas_test_required: input.gas_test_required.is_some(),
                    loto_required: input.loto_required.is_some(),
                    valid_from: now,
                    valid_until: now + Duration::hours(hours),
                    created_at: now,
                },
            );
        }
    }

    Redirect::to("/ohs/permits").into_response()
}

async fn ohs_permit_approve(
    State(state): State<AppState>,
    headers: HeaderMap,
    Path(id): Path<Uuid>,
    Form(input): Form<ApprovePermitInput>,
) -> Response {
    let Some(session) = require_session(&state, &headers) else {
        return Redirect::to("/login").into_response();
    };
    if is_read_only_locked(&state).await {
        return Redirect::to("/settings/license").into_response();
    }

    if let Some(pool) = &state.db {
        if let Err(e) = zh_ohs::repo::decide_permit(
            pool,
            state.tenant_id,
            id,
            &input.decision,
            &session.full_name,
            &session.role,
            input.notes.as_deref().unwrap_or(""),
        )
        .await
        {
            warn!("Failed to record permit approval in PostgreSQL: {e}");
        }
    } else {
        let mut list = state.demo_permits.write().await;
        if let Some(permit) = list.iter_mut().find(|p| p.id == id) {
            apply_permit_decision(permit, &input.decision);
        }
    }
    Redirect::to("/ohs/permits").into_response()
}

async fn ohs_permits_export_csv(State(state): State<AppState>, headers: HeaderMap) -> Response {
    if require_session(&state, &headers).is_none() {
        return Redirect::to("/login").into_response();
    }
    let permits = if let Some(pool) = &state.db {
        zh_ohs::repo::list_permits(pool, state.tenant_id)
            .await
            .unwrap_or_default()
    } else {
        state.demo_permits.read().await.clone()
    };
    let body = export_permits_csv(&permits);
    let mut resp = (StatusCode::OK, body).into_response();
    resp.headers_mut().insert(
        header::CONTENT_TYPE,
        HeaderValue::from_static("text/csv; charset=utf-8"),
    );
    resp.headers_mut().insert(
        header::CONTENT_DISPOSITION,
        HeaderValue::from_static("attachment; filename=\"zeroharm-permits.csv\""),
    );
    resp
}

async fn ohs_inspections_get(State(state): State<AppState>, headers: HeaderMap) -> Response {
    if require_session(&state, &headers).is_none() {
        return Redirect::to("/login").into_response();
    }
    let (client_name, license_badge, is_read_only) = license_chrome(&state).await;
    let inspections = if let Some(pool) = &state.db {
        zh_ohs::repo::list_inspections(pool, state.tenant_id)
            .await
            .unwrap_or_default()
    } else {
        state.demo_inspections.read().await.clone()
    };

    render_html(OhsInspectionsTemplate {
        app_name: state.config.app_name.clone(),
        client_name,
        license_badge,
        is_read_only,
        inspections,
    })
}

async fn ohs_inspection_create(
    State(state): State<AppState>,
    headers: HeaderMap,
    Form(input): Form<CreateInspectionInput>,
) -> Response {
    let Some(session) = require_session(&state, &headers) else {
        return Redirect::to("/login").into_response();
    };
    if is_read_only_locked(&state).await {
        return Redirect::to("/settings/license").into_response();
    }

    if !input.equipment_or_area.trim().is_empty() && !input.location.trim().is_empty() {
        if let Some(pool) = &state.db {
            if let Err(e) =
                zh_ohs::repo::insert_inspection(pool, state.tenant_id, &session.full_name, &input)
                    .await
            {
                warn!("Failed to insert inspection into PostgreSQL: {e}");
            }
        } else {
            let mut list = state.demo_inspections.write().await;
            let seq = list.len() + 1;
            list.insert(
                0,
                InspectionRecord {
                    id: Uuid::new_v4(),
                    inspection_code: format!("INS-2026-{seq:04}"),
                    inspection_kind: input.inspection_kind.trim().to_string(),
                    module_slug: input.module_slug.trim().to_string(),
                    equipment_or_area: input.equipment_or_area.trim().to_string(),
                    location: input.location.trim().to_string(),
                    inspector_name: session.full_name,
                    shift: input.shift.trim().to_string(),
                    overall_status: input.overall_status.trim().to_string(),
                    summary_notes: input.summary_notes.unwrap_or_default().trim().to_string(),
                    inspected_at: Utc::now(),
                },
            );
        }
    }

    Redirect::to("/ohs/inspections").into_response()
}

async fn ohs_incidents_get(State(state): State<AppState>, headers: HeaderMap) -> Response {
    let Some(session) = require_session(&state, &headers) else {
        return Redirect::to("/login").into_response();
    };
    let (client_name, license_badge, is_read_only) = license_chrome(&state).await;
    let incidents = if let Some(pool) = &state.db {
        zh_ohs::repo::list_incidents(pool, state.tenant_id)
            .await
            .unwrap_or_default()
    } else {
        state.demo_incidents.read().await.clone()
    };

    render_html(OhsIncidentsTemplate {
        app_name: state.config.app_name.clone(),
        user_name: session.full_name,
        client_name,
        license_badge,
        is_read_only,
        incidents,
    })
}

async fn ohs_incident_create(
    State(state): State<AppState>,
    headers: HeaderMap,
    Form(input): Form<CreateIncidentInput>,
) -> Response {
    let Some(session) = require_session(&state, &headers) else {
        return Redirect::to("/login").into_response();
    };
    if is_read_only_locked(&state).await {
        return Redirect::to("/settings/license").into_response();
    }

    if !input.title.trim().is_empty() && !input.location.trim().is_empty() {
        if let Some(pool) = &state.db {
            if let Err(e) =
                zh_ohs::repo::insert_incident(pool, state.tenant_id, &session.full_name, &input)
                    .await
            {
                warn!("Failed to insert incident into PostgreSQL: {e}");
            }
        } else {
            let mut list = state.demo_incidents.write().await;
            let seq = list.len() + 1;
            list.insert(
                0,
                IncidentRecord {
                    id: Uuid::new_v4(),
                    report_code: format!("INC-2026-{seq:04}"),
                    title: input.title.trim().to_string(),
                    incident_type: input.incident_type.trim().to_string(),
                    severity_level: input.severity_level.trim().to_string(),
                    is_hipo: input.is_hipo.is_some(),
                    location: input.location.trim().to_string(),
                    description: input.description.trim().to_string(),
                    immediate_action: input.immediate_action.unwrap_or_default().trim().to_string(),
                    reporter_name: session.full_name,
                    status: "Open".into(),
                    occurred_at: Utc::now(),
                    rca: None,
                },
            );
        }
    }

    Redirect::to("/ohs/incidents").into_response()
}

async fn ohs_incident_save_rca(
    State(state): State<AppState>,
    headers: HeaderMap,
    Path(id): Path<Uuid>,
    Form(input): Form<SaveRcaInput>,
) -> Response {
    let Some(session) = require_session(&state, &headers) else {
        return Redirect::to("/login").into_response();
    };
    if is_read_only_locked(&state).await {
        return Redirect::to("/settings/license").into_response();
    }

    if let Some(pool) = &state.db {
        if let Err(e) =
            zh_ohs::repo::upsert_incident_rca(pool, state.tenant_id, id, &session.full_name, &input)
                .await
        {
            warn!("Failed to save 5-Why RCA in PostgreSQL: {e}");
        }
    } else {
        let mut list = state.demo_incidents.write().await;
        if let Some(inc) = list.iter_mut().find(|item| item.id == id) {
            inc.rca = Some(FiveWhyRca {
                why_1: input.why_1.trim().to_string(),
                why_2: input.why_2.trim().to_string(),
                why_3: input.why_3.trim().to_string(),
                why_4: input.why_4.trim().to_string(),
                why_5: input.why_5.trim().to_string(),
                root_cause_summary: input.root_cause_summary.trim().to_string(),
                corrective_action: input.corrective_action.trim().to_string(),
                pic_name: input.pic_name.trim().to_string(),
            });
            inc.status = if input.mark_closed.is_some() {
                "Closed".into()
            } else {
                "Under Investigation".into()
            };
        }
    }

    Redirect::to("/ohs/incidents").into_response()
}

async fn ohs_risk_register_get(State(state): State<AppState>, headers: HeaderMap) -> Response {
    if require_session(&state, &headers).is_none() {
        return Redirect::to("/login").into_response();
    }
    let (client_name, _, is_read_only) = license_chrome(&state).await;
    let risks = if let Some(pool) = &state.db {
        zh_ohs::extended::list_risks(pool, state.tenant_id)
            .await
            .unwrap_or_default()
    } else {
        state.demo_risks.read().await.clone()
    };
    render_html(OhsRiskRegisterTemplate {
        app_name: state.config.app_name.clone(),
        client_name,
        is_read_only,
        risks,
    })
}

async fn ohs_risk_register_create(
    State(state): State<AppState>,
    headers: HeaderMap,
    Form(input): Form<CreateRiskInput>,
) -> Response {
    let Some(session) = require_session(&state, &headers) else {
        return Redirect::to("/login").into_response();
    };
    if is_read_only_locked(&state).await {
        return Redirect::to("/settings/license").into_response();
    }
    if !input.activity_or_job.trim().is_empty() && !input.hazard_description.trim().is_empty() {
        if let Some(pool) = &state.db {
            if let Err(e) =
                zh_ohs::extended::insert_risk(pool, state.tenant_id, &session.full_name, &input)
                    .await
            {
                warn!("Failed to insert risk register into PostgreSQL: {e}");
            }
        } else {
            let mut list = state.demo_risks.write().await;
            let seq = list.len() + 1;
            let (score, rating) = compute_risk_rating(input.likelihood, input.severity);
            list.insert(
                0,
                RiskRegisterRecord {
                    id: Uuid::new_v4(),
                    risk_code: format!("RSK-2026-{seq:04}"),
                    methodology: input.methodology.trim().to_string(),
                    activity_or_job: input.activity_or_job.trim().to_string(),
                    hazard_description: input.hazard_description.trim().to_string(),
                    location: input.location.trim().to_string(),
                    likelihood: input.likelihood.clamp(1, 5),
                    severity: input.severity.clamp(1, 5),
                    risk_score: score,
                    risk_rating: rating.to_string(),
                    existing_controls: input.existing_controls.unwrap_or_default().trim().to_string(),
                    owner_name: session.full_name,
                    status: "Active".into(),
                    created_at: Utc::now(),
                },
            );
        }
    }
    Redirect::to("/ohs/risk-register").into_response()
}

async fn ohs_emergency_get(State(state): State<AppState>, headers: HeaderMap) -> Response {
    if require_session(&state, &headers).is_none() {
        return Redirect::to("/login").into_response();
    }
    let (client_name, _, is_read_only) = license_chrome(&state).await;
    let drills = if let Some(pool) = &state.db {
        zh_ohs::extended::list_drills(pool, state.tenant_id)
            .await
            .unwrap_or_default()
    } else {
        state.demo_drills.read().await.clone()
    };
    render_html(OhsEmergencyTemplate {
        app_name: state.config.app_name.clone(),
        client_name,
        is_read_only,
        drills,
    })
}

async fn ohs_emergency_create(
    State(state): State<AppState>,
    headers: HeaderMap,
    Form(input): Form<CreateEmergencyInput>,
) -> Response {
    let Some(session) = require_session(&state, &headers) else {
        return Redirect::to("/login").into_response();
    };
    if is_read_only_locked(&state).await {
        return Redirect::to("/settings/license").into_response();
    }
    if !input.location.trim().is_empty() {
        if let Some(pool) = &state.db {
            if let Err(e) =
                zh_ohs::extended::insert_drill(pool, state.tenant_id, &session.full_name, &input)
                    .await
            {
                warn!("Failed to insert emergency drill into PostgreSQL: {e}");
            }
        } else {
            let mut list = state.demo_drills.write().await;
            let seq = list.len() + 1;
            list.insert(
                0,
                EmergencyDrillRecord {
                    id: Uuid::new_v4(),
                    drill_code: format!("ERP-2026-{seq:04}"),
                    scenario_type: input.scenario_type.trim().to_string(),
                    location: input.location.trim().to_string(),
                    coordinator_name: session.full_name,
                    participants_count: input.participants_count.unwrap_or(0).max(0),
                    evacuation_minutes: input.evacuation_minutes,
                    status: input.status.trim().to_string(),
                    evaluation_notes: input.evaluation_notes.unwrap_or_default().trim().to_string(),
                    scheduled_at: Utc::now(),
                },
            );
        }
    }
    Redirect::to("/ohs/emergency").into_response()
}

async fn ohs_environment_get(State(state): State<AppState>, headers: HeaderMap) -> Response {
    if require_session(&state, &headers).is_none() {
        return Redirect::to("/login").into_response();
    }
    let (client_name, _, is_read_only) = license_chrome(&state).await;
    let logs = if let Some(pool) = &state.db {
        zh_ohs::extended::list_env_logs(pool, state.tenant_id)
            .await
            .unwrap_or_default()
    } else {
        state.demo_env_logs.read().await.clone()
    };
    render_html(OhsEnvironmentTemplate {
        app_name: state.config.app_name.clone(),
        client_name,
        is_read_only,
        logs,
    })
}

async fn ohs_environment_create(
    State(state): State<AppState>,
    headers: HeaderMap,
    Form(input): Form<CreateEnvLogInput>,
) -> Response {
    let Some(session) = require_session(&state, &headers) else {
        return Redirect::to("/login").into_response();
    };
    if is_read_only_locked(&state).await {
        return Redirect::to("/settings/license").into_response();
    }
    if !input.location.trim().is_empty() && !input.metric_value.trim().is_empty() {
        if let Some(pool) = &state.db {
            if let Err(e) =
                zh_ohs::extended::insert_env_log(pool, state.tenant_id, &session.full_name, &input)
                    .await
            {
                warn!("Failed to insert env log into PostgreSQL: {e}");
            }
        } else {
            let mut list = state.demo_env_logs.write().await;
            let seq = list.len() + 1;
            list.insert(
                0,
                EnvLogRecord {
                    id: Uuid::new_v4(),
                    log_code: format!("ENV-2026-{seq:04}"),
                    category: input.category.trim().to_string(),
                    location: input.location.trim().to_string(),
                    metric_value: input.metric_value.trim().to_string(),
                    unit: input.unit.unwrap_or_default().trim().to_string(),
                    compliance_status: input.compliance_status.trim().to_string(),
                    recorded_by: session.full_name,
                    notes: input.notes.unwrap_or_default().trim().to_string(),
                    recorded_at: Utc::now(),
                },
            );
        }
    }
    Redirect::to("/ohs/environment").into_response()
}

async fn ohs_safety_moment_get(State(state): State<AppState>, headers: HeaderMap) -> Response {
    if require_session(&state, &headers).is_none() {
        return Redirect::to("/login").into_response();
    }
    let (client_name, _, is_read_only) = license_chrome(&state).await;
    let moments = if let Some(pool) = &state.db {
        zh_ohs::extended::list_safety_moments(pool, state.tenant_id)
            .await
            .unwrap_or_default()
    } else {
        state.demo_moments.read().await.clone()
    };
    render_html(OhsSafetyMomentTemplate {
        app_name: state.config.app_name.clone(),
        client_name,
        is_read_only,
        moments,
    })
}

async fn ohs_safety_moment_create(
    State(state): State<AppState>,
    headers: HeaderMap,
    Form(input): Form<CreateSafetyMomentInput>,
) -> Response {
    let Some(session) = require_session(&state, &headers) else {
        return Redirect::to("/login").into_response();
    };
    if is_read_only_locked(&state).await {
        return Redirect::to("/settings/license").into_response();
    }
    if !input.title.trim().is_empty() && !input.body.trim().is_empty() {
        if let Some(pool) = &state.db {
            if let Err(e) = zh_ohs::extended::insert_safety_moment(
                pool,
                state.tenant_id,
                &session.full_name,
                &input,
            )
            .await
            {
                warn!("Failed to insert safety moment into PostgreSQL: {e}");
            }
        } else {
            let mut list = state.demo_moments.write().await;
            list.insert(
                0,
                SafetyMomentRecord {
                    id: Uuid::new_v4(),
                    title: input.title.trim().to_string(),
                    category: input.category.trim().to_string(),
                    body: input.body.trim().to_string(),
                    author_name: session.full_name,
                    likes_count: 0,
                    created_at: Utc::now(),
                },
            );
        }
    }
    Redirect::to("/ohs/safety-moment").into_response()
}

async fn ohs_safety_moment_like(
    State(state): State<AppState>,
    headers: HeaderMap,
    Path(id): Path<Uuid>,
) -> Response {
    if require_session(&state, &headers).is_none() {
        return Redirect::to("/login").into_response();
    }
    if is_read_only_locked(&state).await {
        return Redirect::to("/settings/license").into_response();
    }
    if let Some(pool) = &state.db {
        let _ = zh_ohs::extended::like_safety_moment(pool, state.tenant_id, id).await;
    } else {
        let mut list = state.demo_moments.write().await;
        if let Some(m) = list.iter_mut().find(|item| item.id == id) {
            m.likes_count += 1;
        }
    }
    Redirect::to("/ohs/safety-moment").into_response()
}

async fn ohs_calendar_get(State(state): State<AppState>, headers: HeaderMap) -> Response {
    let Some(session) = require_session(&state, &headers) else {
        return Redirect::to("/login").into_response();
    };
    let (client_name, _, is_read_only) = license_chrome(&state).await;
    let tasks = if let Some(pool) = &state.db {
        zh_ohs::modules_extra::list_calendar_tasks(pool, state.tenant_id)
            .await
            .unwrap_or_default()
    } else {
        state.demo_calendar.read().await.clone()
    };
    render_html(OhsCalendarTemplate {
        app_name: state.config.app_name.clone(),
        user_name: session.full_name,
        client_name,
        is_read_only,
        tasks,
    })
}

async fn ohs_calendar_create(
    State(state): State<AppState>,
    headers: HeaderMap,
    Form(input): Form<CreateCalendarTaskInput>,
) -> Response {
    if require_session(&state, &headers).is_none() {
        return Redirect::to("/login").into_response();
    }
    if is_read_only_locked(&state).await {
        return Redirect::to("/settings/license").into_response();
    }
    if !input.title.trim().is_empty() {
        if let Some(pool) = &state.db {
            let _ = zh_ohs::modules_extra::insert_calendar_task(pool, state.tenant_id, &input).await;
        } else {
            let mut list = state.demo_calendar.write().await;
            list.insert(
                0,
                CalendarTaskRecord {
                    id: Uuid::new_v4(),
                    title: input.title.trim().to_string(),
                    category: input.category.trim().to_string(),
                    due_date: input.due_date.trim().to_string(),
                    pic_name: input.pic_name.trim().to_string(),
                    is_done: false,
                    notes: input.notes.unwrap_or_default().trim().to_string(),
                },
            );
        }
    }
    Redirect::to("/ohs/calendar").into_response()
}

async fn ohs_calendar_toggle(
    State(state): State<AppState>,
    headers: HeaderMap,
    Path(id): Path<Uuid>,
) -> Response {
    if require_session(&state, &headers).is_none() {
        return Redirect::to("/login").into_response();
    }
    if is_read_only_locked(&state).await {
        return Redirect::to("/settings/license").into_response();
    }
    if let Some(pool) = &state.db {
        let _ = zh_ohs::modules_extra::toggle_calendar_task(pool, state.tenant_id, id).await;
    } else {
        let mut list = state.demo_calendar.write().await;
        if let Some(item) = list.iter_mut().find(|t| t.id == id) {
            item.is_done = !item.is_done;
        }
    }
    Redirect::to("/ohs/calendar").into_response()
}

async fn ohs_training_get(State(state): State<AppState>, headers: HeaderMap) -> Response {
    if require_session(&state, &headers).is_none() {
        return Redirect::to("/login").into_response();
    }
    let (client_name, _, is_read_only) = license_chrome(&state).await;
    let records = if let Some(pool) = &state.db {
        zh_ohs::modules_extra::list_training_records(pool, state.tenant_id)
            .await
            .unwrap_or_default()
    } else {
        state.demo_trainings.read().await.clone()
    };
    render_html(OhsTrainingTemplate {
        app_name: state.config.app_name.clone(),
        client_name,
        is_read_only,
        records,
    })
}

async fn ohs_training_create(
    State(state): State<AppState>,
    headers: HeaderMap,
    Form(input): Form<CreateTrainingInput>,
) -> Response {
    if require_session(&state, &headers).is_none() {
        return Redirect::to("/login").into_response();
    }
    if is_read_only_locked(&state).await {
        return Redirect::to("/settings/license").into_response();
    }
    if !input.badge_id.trim().is_empty() && !input.employee_name.trim().is_empty() {
        if let Some(pool) = &state.db {
            let _ = zh_ohs::modules_extra::insert_training_record(pool, state.tenant_id, &input).await;
        } else {
            let today = Utc::now().date_naive();
            let exp_date = input
                .expires_date
                .as_deref()
                .and_then(|s| chrono::NaiveDate::parse_from_str(s.trim(), "%Y-%m-%d").ok());
            let status = evaluate_training_status(exp_date, today).to_string();
            let mut list = state.demo_trainings.write().await;
            list.insert(
                0,
                TrainingRecord {
                    id: Uuid::new_v4(),
                    badge_id: input.badge_id.trim().to_string(),
                    employee_name: input.employee_name.trim().to_string(),
                    position: input.position.unwrap_or_default().trim().to_string(),
                    course_name: input.course_name.trim().to_string(),
                    certificate_no: input.certificate_no.unwrap_or_default().trim().to_string(),
                    issued_date: input.issued_date.trim().to_string(),
                    expires_date: input
                        .expires_date
                        .filter(|s| !s.trim().is_empty())
                        .unwrap_or_else(|| "No Expiry".into()),
                    status,
                },
            );
        }
    }
    Redirect::to("/ohs/training").into_response()
}

async fn ohs_training_export_csv(State(state): State<AppState>, headers: HeaderMap) -> Response {
    if require_session(&state, &headers).is_none() {
        return Redirect::to("/login").into_response();
    }
    let records = if let Some(pool) = &state.db {
        zh_ohs::modules_extra::list_training_records(pool, state.tenant_id)
            .await
            .unwrap_or_default()
    } else {
        state.demo_trainings.read().await.clone()
    };
    let body = export_training_csv(&records);
    let mut resp = (StatusCode::OK, body).into_response();
    resp.headers_mut().insert(
        header::CONTENT_TYPE,
        HeaderValue::from_static("text/csv; charset=utf-8"),
    );
    resp.headers_mut().insert(
        header::CONTENT_DISPOSITION,
        HeaderValue::from_static("attachment; filename=\"zeroharm-training.csv\""),
    );
    resp
}

async fn ohs_indicators_get(State(state): State<AppState>, headers: HeaderMap) -> Response {
    if require_session(&state, &headers).is_none() {
        return Redirect::to("/login").into_response();
    }
    let (client_name, _, is_read_only) = license_chrome(&state).await;
    let indicators = if let Some(pool) = &state.db {
        zh_ohs::modules_extra::list_kpi_indicators(pool, state.tenant_id)
            .await
            .unwrap_or_default()
    } else {
        state.demo_indicators.read().await.clone()
    };
    render_html(OhsIndicatorsTemplate {
        app_name: state.config.app_name.clone(),
        client_name,
        is_read_only,
        indicators,
    })
}

async fn ohs_indicators_create(
    State(state): State<AppState>,
    headers: HeaderMap,
    Form(input): Form<CreateKpiIndicatorInput>,
) -> Response {
    if require_session(&state, &headers).is_none() {
        return Redirect::to("/login").into_response();
    }
    if is_read_only_locked(&state).await {
        return Redirect::to("/settings/license").into_response();
    }
    if !input.parameter_name.trim().is_empty() {
        if let Some(pool) = &state.db {
            let _ = zh_ohs::modules_extra::insert_kpi_indicator(pool, state.tenant_id, &input).await;
        } else {
            let mut list = state.demo_indicators.write().await;
            list.insert(
                0,
                KpiIndicatorRecord {
                    id: Uuid::new_v4(),
                    period_ym: input.period_ym.trim().to_string(),
                    indicator_type: input.indicator_type.trim().to_string(),
                    parameter_name: input.parameter_name.trim().to_string(),
                    target_value: input.target_value,
                    actual_value: input.actual_value,
                    unit: input.unit.unwrap_or_else(|| "Count".into()).trim().to_string(),
                    notes: input.notes.unwrap_or_default().trim().to_string(),
                },
            );
        }
    }
    Redirect::to("/ohs/indicators").into_response()
}

async fn ohs_notifications_get(State(state): State<AppState>, headers: HeaderMap) -> Response {
    if require_session(&state, &headers).is_none() {
        return Redirect::to("/login").into_response();
    }
    let (client_name, _, is_read_only) = license_chrome(&state).await;
    let notifications = if let Some(pool) = &state.db {
        zh_ohs::modules_extra::list_notifications(pool, state.tenant_id)
            .await
            .unwrap_or_default()
    } else {
        state.demo_notifications.read().await.clone()
    };
    render_html(OhsNotificationsTemplate {
        app_name: state.config.app_name.clone(),
        client_name,
        is_read_only,
        notifications,
    })
}

async fn ohs_notifications_create(
    State(state): State<AppState>,
    headers: HeaderMap,
    Form(input): Form<CreateNotificationInput>,
) -> Response {
    if require_session(&state, &headers).is_none() {
        return Redirect::to("/login").into_response();
    }
    if is_read_only_locked(&state).await {
        return Redirect::to("/settings/license").into_response();
    }
    if !input.title.trim().is_empty() && !input.message.trim().is_empty() {
        if let Some(pool) = &state.db {
            let _ = zh_ohs::modules_extra::insert_notification(pool, state.tenant_id, &input).await;
        } else {
            let mut list = state.demo_notifications.write().await;
            list.insert(
                0,
                NotificationRecord {
                    id: Uuid::new_v4(),
                    title: input.title.trim().to_string(),
                    message: input.message.trim().to_string(),
                    severity: input.severity.trim().to_string(),
                    is_read: false,
                    created_at: Utc::now(),
                },
            );
        }
    }
    Redirect::to("/ohs/notifications").into_response()
}

async fn ohs_notifications_read_all(State(state): State<AppState>, headers: HeaderMap) -> Response {
    if require_session(&state, &headers).is_none() {
        return Redirect::to("/login").into_response();
    }
    if is_read_only_locked(&state).await {
        return Redirect::to("/settings/license").into_response();
    }
    if let Some(pool) = &state.db {
        let _ = zh_ohs::modules_extra::mark_all_notifications_read(pool, state.tenant_id).await;
    } else {
        let mut list = state.demo_notifications.write().await;
        for n in list.iter_mut() {
            n.is_read = true;
        }
    }
    Redirect::to("/ohs/notifications").into_response()
}

async fn ohs_users_get(State(state): State<AppState>, headers: HeaderMap) -> Response {
    let Some(session) = require_session(&state, &headers) else {
        return Redirect::to("/login").into_response();
    };
    if !matches!(
        session.role.to_ascii_lowercase().as_str(),
        "superadmin" | "admin" | "hse manager"
    ) {
        return (StatusCode::FORBIDDEN, "Akses ditolak: khusus Admin / Superadmin").into_response();
    }
    let (client_name, _, is_read_only) = license_chrome(&state).await;
    let users = if let Some(pool) = &state.db {
        zh_ohs::modules_extra::list_tenant_users(pool, state.tenant_id)
            .await
            .unwrap_or_default()
    } else {
        state.demo_users.read().await.clone()
    };
    render_html(OhsUsersTemplate {
        app_name: state.config.app_name.clone(),
        client_name,
        is_read_only,
        users,
    })
}

async fn ohs_users_create(
    State(state): State<AppState>,
    headers: HeaderMap,
    Form(input): Form<CreateUserInput>,
) -> Response {
    let Some(session) = require_session(&state, &headers) else {
        return Redirect::to("/login").into_response();
    };
    if !matches!(
        session.role.to_ascii_lowercase().as_str(),
        "superadmin" | "admin" | "hse manager"
    ) {
        return (StatusCode::FORBIDDEN, "Akses ditolak: khusus Admin / Superadmin").into_response();
    }
    if is_read_only_locked(&state).await {
        return Redirect::to("/settings/license").into_response();
    }
    if !input.email.trim().is_empty() && input.initial_password.len() >= 8 {
        if let Ok(pw_hash) = hash_password(&input.initial_password) {
            if let Some(pool) = &state.db {
                let _ = zh_ohs::modules_extra::create_tenant_user(
                    pool,
                    state.tenant_id,
                    &input.full_name,
                    &input.email,
                    &input.global_role,
                    &pw_hash,
                )
                .await;
            } else {
                let mut list = state.demo_users.write().await;
                let email_norm = input.email.trim().to_ascii_lowercase();
                list.insert(
                    0,
                    UserDirectoryRecord {
                        id: Uuid::new_v4(),
                        username: email_norm.split('@').next().unwrap_or("user").to_string(),
                        full_name: input.full_name.trim().to_string(),
                        email: email_norm,
                        global_role: input.global_role.trim().to_string(),
                        status: "active".into(),
                        two_factor_enabled: false,
                    },
                );
            }
        }
    }
    Redirect::to("/ohs/users").into_response()
}

async fn ohs_ai_copilot_get(State(state): State<AppState>, headers: HeaderMap) -> Response {
    let Some(session) = require_session(&state, &headers) else {
        return Redirect::to("/login").into_response();
    };
    if !matches!(session.role.to_ascii_lowercase().as_str(), "superadmin" | "admin") {
        return (StatusCode::FORBIDDEN, "Akses ditolak: AI Copilot khusus Superadmin")
            .into_response();
    }
    let (client_name, _, is_read_only) = license_chrome(&state).await;
    let logs = if let Some(pool) = &state.db {
        zh_ohs::modules_extra::list_copilot_logs(pool, state.tenant_id)
            .await
            .unwrap_or_default()
    } else {
        state.demo_copilot.read().await.clone()
    };
    render_html(OhsAiCopilotTemplate {
        app_name: state.config.app_name.clone(),
        client_name,
        is_read_only,
        logs,
    })
}

async fn ohs_ai_copilot_query(
    State(state): State<AppState>,
    headers: HeaderMap,
    Form(input): Form<CopilotQueryInput>,
) -> Response {
    let Some(session) = require_session(&state, &headers) else {
        return Redirect::to("/login").into_response();
    };
    if !matches!(session.role.to_ascii_lowercase().as_str(), "superadmin" | "admin") {
        return (StatusCode::FORBIDDEN, "Akses ditolak: AI Copilot khusus Superadmin")
            .into_response();
    }
    if is_read_only_locked(&state).await {
        return Redirect::to("/settings/license").into_response();
    }

    if !input.prompt.trim().is_empty() {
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
        let summary = format!(
            "Ringkasan data OHS langsung: {} hazard terbuka ({} selesai), {} PTW aktif ({} menunggu persetujuan), {} inspeksi tercatat, {} insiden terbuka, TRIR {}.",
            kpi.open_hazards,
            kpi.closed_hazards,
            kpi.active_ptw,
            kpi.pending_ptw,
            kpi.total_inspections,
            kpi.open_incidents,
            kpi.trir
        );

        if let Some(pool) = &state.db {
            let _ = zh_ohs::modules_extra::insert_copilot_log(
                pool,
                state.tenant_id,
                &session.full_name,
                &input.prompt,
                &summary,
            )
            .await;
        } else {
            let mut list = state.demo_copilot.write().await;
            list.insert(
                0,
                CopilotLogRecord {
                    id: Uuid::new_v4(),
                    actor_name: session.full_name,
                    prompt: input.prompt.trim().to_string(),
                    response_summary: summary,
                    created_at: Utc::now(),
                },
            );
        }
    }

    Redirect::to("/ohs/ai-copilot").into_response()
}

async fn ohs_hazards_print_get(State(state): State<AppState>, headers: HeaderMap) -> Response {
    if require_session(&state, &headers).is_none() {
        return Redirect::to("/login").into_response();
    }
    let (client_name, _, _) = license_chrome(&state).await;
    let hazards = if let Some(pool) = &state.db {
        zh_ohs::repo::list_hazards(pool, state.tenant_id)
            .await
            .unwrap_or_default()
    } else {
        state.demo_hazards.read().await.clone()
    };
    let rows = hazards
        .into_iter()
        .map(|h| PrintRow {
            code: h.report_code,
            title: h.title,
            detail: format!("{} ({})", h.location, h.reporter_name),
            level: h.risk_level,
            status: h.status,
        })
        .collect();
    render_html(PrintReportTemplate {
        report_title: "Laporan Bahaya (Hazard Register)".into(),
        client_name,
        generated_at: Utc::now().format("%Y-%m-%d %H:%M UTC").to_string(),
        rows,
    })
}

async fn ohs_permits_print_get(State(state): State<AppState>, headers: HeaderMap) -> Response {
    if require_session(&state, &headers).is_none() {
        return Redirect::to("/login").into_response();
    }
    let (client_name, _, _) = license_chrome(&state).await;
    let permits = if let Some(pool) = &state.db {
        zh_ohs::repo::list_permits(pool, state.tenant_id)
            .await
            .unwrap_or_default()
    } else {
        state.demo_permits.read().await.clone()
    };
    let rows = permits
        .into_iter()
        .map(|p| PrintRow {
            code: p.permit_number,
            title: format!("{} · {}", p.work_type, p.work_description),
            detail: format!("{} · PIC: {}", p.location, p.supervisor_owner),
            level: format!(
                "{} (L{}/{})",
                p.risk_level, p.current_approval_level, p.required_approval_level
            ),
            status: p.status,
        })
        .collect();
    render_html(PrintReportTemplate {
        report_title: "Register Permit-to-Work (PTW)".into(),
        client_name,
        generated_at: Utc::now().format("%Y-%m-%d %H:%M UTC").to_string(),
        rows,
    })
}

async fn license_settings_get(State(state): State<AppState>, headers: HeaderMap) -> Response {
    let Some(session) = require_session(&state, &headers) else {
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
    let Some(session) = require_session(&state, &headers) else {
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
    Json(compute_kpi(&hazards, &permits, &inspections, &incidents, 0))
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
    let (db, tenant_id) = if !config.database_url.trim().is_empty() {
        match zh_db::connect_pool(&config.database_url).await {
            Ok(pool) => {
                info!("Connected to PostgreSQL successfully");
                if let Err(e) = zh_db::run_migrations(&pool).await {
                    warn!("SQLx migrations failed: {e}");
                } else {
                    info!("PostgreSQL migrations applied successfully");
                }
                let tid = zh_db::ensure_tenant(&pool, &config.domain, &config.app_name)
                    .await
                    .unwrap_or_else(|e| {
                        warn!("Failed to ensure default tenant: {e}");
                        Uuid::new_v4()
                    });
                (Some(pool), tid)
            }
            Err(e) => {
                warn!("PostgreSQL unavailable ({e}); running in local prototype mode");
                (None, Uuid::new_v4())
            }
        }
    } else {
        info!("DATABASE_URL not set; running in local prototype mode");
        (None, Uuid::new_v4())
    };

    let initial_license = load_license_from_disk(&config);
    let demo_admin_hash = hash_password("ZeroHarm#2026").expect("argon2 hash");
    if let Some(pool) = &db {
        if let Err(e) = zh_sso::repo::ensure_default_admin(
            pool,
            tenant_id,
            "admin@zeroharm.tech",
            "HSE Site Administrator",
            &demo_admin_hash,
        )
        .await
        {
            warn!("Failed to ensure default admin in sso_users: {e}");
        }
    }

    let state = AppState {
        config: config.clone(),
        db,
        tenant_id,
        license: Arc::new(RwLock::new(initial_license)),
        demo_hazards: Arc::new(RwLock::new(Vec::new())),
        demo_permits: Arc::new(RwLock::new(Vec::new())),
        demo_inspections: Arc::new(RwLock::new(Vec::new())),
        demo_incidents: Arc::new(RwLock::new(Vec::new())),
        demo_risks: Arc::new(RwLock::new(Vec::new())),
        demo_drills: Arc::new(RwLock::new(Vec::new())),
        demo_env_logs: Arc::new(RwLock::new(Vec::new())),
        demo_moments: Arc::new(RwLock::new(Vec::new())),
        demo_calendar: Arc::new(RwLock::new(Vec::new())),
        demo_trainings: Arc::new(RwLock::new(Vec::new())),
        demo_indicators: Arc::new(RwLock::new(Vec::new())),
        demo_notifications: Arc::new(RwLock::new(Vec::new())),
        demo_users: Arc::new(RwLock::new(Vec::new())),
        demo_copilot: Arc::new(RwLock::new(Vec::new())),
        demo_employees: Arc::new(RwLock::new(Vec::new())),
        demo_roster: Arc::new(RwLock::new(Vec::new())),
        demo_attendance: Arc::new(RwLock::new(Vec::new())),
        demo_contractors: Arc::new(RwLock::new(Vec::new())),
        demo_certificates: Arc::new(RwLock::new(Vec::new())),
        demo_safety_plans: Arc::new(RwLock::new(Vec::new())),
        demo_audits: Arc::new(RwLock::new(Vec::new())),
        demo_documents: Arc::new(RwLock::new(Vec::new())),
        demo_tickets: Arc::new(RwLock::new(Vec::new())),
        demo_projects: Arc::new(RwLock::new(Vec::new())),
        demo_fleet: Arc::new(RwLock::new(Vec::new())),
        demo_warehouse: Arc::new(RwLock::new(Vec::new())),
        demo_courses: Arc::new(RwLock::new(Vec::new())),
        demo_admin_hash,
        otp_challenges: Arc::new(RwLock::new(std::collections::HashMap::new())),
    };

    let app = Router::new()
        .route("/", get(root_redirect))
        .route("/login", get(login_get).post(login_post))
        .route("/logout", post(logout_post))
        .route("/auth/sso/handoff", get(sso_handoff_get))
        .route("/auth/google", get(oauth_google_start))
        .route("/auth/google/callback", get(oauth_google_callback))
        .route("/auth/microsoft", get(oauth_microsoft_start))
        .route("/auth/microsoft/callback", get(oauth_microsoft_callback))
        .route("/settings/security", get(security_settings_get))
        .route("/settings/security/totp", post(security_totp_verify_post))
        .route("/ohs", get(ohs_dashboard_get))
        .route("/ohs/hazards", post(ohs_hazard_create))
        .route("/ohs/hazards/{id}/close", post(ohs_hazard_close))
        .route("/ohs/hazards/export.csv", get(ohs_hazards_export_csv))
        .route("/ohs/hazards/print", get(ohs_hazards_print_get))
        .route("/ohs/permits", get(ohs_permits_get).post(ohs_permit_create))
        .route("/ohs/permits/{id}/approve", post(ohs_permit_approve))
        .route("/ohs/permits/export.csv", get(ohs_permits_export_csv))
        .route("/ohs/permits/print", get(ohs_permits_print_get))
        .route(
            "/ohs/inspections",
            get(ohs_inspections_get).post(ohs_inspection_create),
        )
        .route(
            "/ohs/incidents",
            get(ohs_incidents_get).post(ohs_incident_create),
        )
        .route("/ohs/incidents/{id}/rca", post(ohs_incident_save_rca))
        .route(
            "/ohs/risk-register",
            get(ohs_risk_register_get).post(ohs_risk_register_create),
        )
        .route(
            "/ohs/emergency",
            get(ohs_emergency_get).post(ohs_emergency_create),
        )
        .route(
            "/ohs/environment",
            get(ohs_environment_get).post(ohs_environment_create),
        )
        .route(
            "/ohs/safety-moment",
            get(ohs_safety_moment_get).post(ohs_safety_moment_create),
        )
        .route("/ohs/safety-moment/{id}/like", post(ohs_safety_moment_like))
        .route(
            "/ohs/calendar",
            get(ohs_calendar_get).post(ohs_calendar_create),
        )
        .route("/ohs/calendar/{id}/toggle", post(ohs_calendar_toggle))
        .route(
            "/ohs/training",
            get(ohs_training_get).post(ohs_training_create),
        )
        .route("/ohs/training/export.csv", get(ohs_training_export_csv))
        .route(
            "/ohs/indicators",
            get(ohs_indicators_get).post(ohs_indicators_create),
        )
        .route(
            "/ohs/notifications",
            get(ohs_notifications_get).post(ohs_notifications_create),
        )
        .route(
            "/ohs/notifications/read-all",
            post(ohs_notifications_read_all),
        )
        .route("/ohs/users", get(ohs_users_get).post(ohs_users_create))
        .route(
            "/ohs/ai-copilot",
            get(ohs_ai_copilot_get).post(ohs_ai_copilot_query),
        )
        .route(
            "/settings/license",
            get(license_settings_get).post(license_settings_post),
        )
        .route("/api/v1/health", get(api_health))
        .route("/api/v1/ohs/summary", get(api_ohs_summary))
        .merge(api::mobile_v1::router())
        .merge(routes::hrms_csms::router())
        .merge(routes::ops::router())
        .merge(routes::media::router())
        .merge(routes::itdesk::router())
        .merge(routes::ohs_crud::router())
        .nest_service("/assets", ServeDir::new("public/assets"))
        .nest_service("/modules", ServeDir::new("public/modules"))
        .nest_service("/public", ServeDir::new("public"))
        .nest_service("/static", ServeDir::new("public"))
        .route_service("/manifest.json", ServeFile::new("public/manifest.json"))
        .route_service("/robots.txt", ServeFile::new("public/robots.txt"))
        .route_service(
            "/favicon.ico",
            ServeFile::new("public/assets/img/zeroharm-favicon.svg"),
        )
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
