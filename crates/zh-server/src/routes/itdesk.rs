use askama::Template;
use axum::{
    extract::{Path, Query, State},
    http::{header, HeaderMap, HeaderValue, StatusCode},
    response::{Html, IntoResponse, Redirect, Response},
    routing::{get, post},
    Form, Router,
};
use chrono::Utc;
use serde::Deserialize;
use sqlx::Row;
use uuid::Uuid;
use zh_core::{notifier::NotifierConfig, password::hash_password};
use zh_ops::ItTicketRecord;
use zh_sso::{
    extract_session_from_cookie_header, issue_session_cookie,
    oauth::{generate_otp_challenge, verify_otp},
};

use crate::AppState;

pub fn router() -> Router<AppState> {
    Router::new()
        .route("/itdesk", get(itdesk_get))
        .route("/itdesk/tickets", post(itdesk_ticket_create))
        .route("/itdesk/tickets/{id}/resolve", post(itdesk_ticket_resolve))
        .route("/itdesk/users", post(itdesk_user_create))
        .route("/itdesk/broadcast", post(itdesk_broadcast_create))
        .route("/auth/otp", get(otp_get))
        .route("/auth/otp/send", post(otp_send_post))
        .route("/auth/otp/verify", post(otp_verify_post))
}

struct SsoUserItem {
    full_name: String,
    email: String,
    role: String,
    status: String,
}

struct AuditLogItem {
    created_at: String,
    actor_email: String,
    action: String,
    summary: String,
}

#[derive(Template)]
#[template(path = "modules/itdesk/index.html")]
struct ItDeskTemplate {
    license_badge: String,
    smtp_status: String,
    wa_status: String,
    flash: String,
    open_tickets: usize,
    tickets: Vec<ItTicketRecord>,
    users: Vec<SsoUserItem>,
    audit_logs: Vec<AuditLogItem>,
}

#[derive(Template)]
#[template(path = "modules/auth/otp.html")]
struct OtpTemplate {
    email: String,
    error: String,
    notice: String,
    smtp_status: String,
    wa_status: String,
}

#[derive(Deserialize)]
struct ItDeskQuery {
    flash: Option<String>,
}

#[derive(Deserialize)]
struct CreateTicketForm {
    subject: String,
    category: String,
    priority: String,
}

#[derive(Deserialize)]
struct CreateSsoUserForm {
    full_name: String,
    email: String,
    role: String,
    password: String,
}

#[derive(Deserialize)]
struct BroadcastForm {
    title: String,
    message: String,
}

#[derive(Deserialize)]
struct OtpSendForm {
    email: String,
    channel: String,
}

#[derive(Deserialize)]
struct OtpVerifyForm {
    email: String,
    code: String,
}

fn render_tpl<T: Template>(tpl: T) -> Response {
    match tpl.render() {
        Ok(html) => Html(html).into_response(),
        Err(err) => (
            StatusCode::INTERNAL_SERVER_ERROR,
            format!("Template render error: {err}"),
        )
            .into_response(),
    }
}

fn require_session(state: &AppState, headers: &HeaderMap) -> Option<zh_core::session::SessionClaims> {
    let cookie = headers.get(header::COOKIE).and_then(|v| v.to_str().ok());
    extract_session_from_cookie_header(cookie, &state.config.session_secret)
}

async fn itdesk_get(
    State(state): State<AppState>,
    headers: HeaderMap,
    Query(q): Query<ItDeskQuery>,
) -> Response {
    let Some(_claims) = require_session(&state, &headers) else {
        return Redirect::to("/login").into_response();
    };

    let notifier = NotifierConfig::from_env();
    let smtp_status = if notifier.smtp_configured() {
        "Configured".to_string()
    } else {
        "Dev Log".to_string()
    };
    let wa_status = if notifier.whatsapp_configured() {
        "Configured".to_string()
    } else {
        "Dev Log".to_string()
    };

    let tickets = if let Some(pool) = &state.db {
        zh_ops::list_tickets(pool, state.tenant_id)
            .await
            .unwrap_or_default()
    } else {
        state.demo_tickets.read().await.clone()
    };
    let open_tickets = tickets.iter().filter(|t| t.status != "Resolved").count();

    let mut users = Vec::new();
    let mut audit_logs = Vec::new();
    if let Some(pool) = &state.db {
        if let Ok(mut tx) = pool.begin().await {
            let _ = sqlx::query("SELECT set_config('app.current_tenant_id', $1, true)")
                .bind(state.tenant_id.to_string())
                .execute(&mut *tx)
                .await;
            if let Ok(rows) = sqlx::query(
                "SELECT full_name, email, role, is_active FROM sso_users ORDER BY created_at DESC LIMIT 100",
            )
            .fetch_all(&mut *tx)
            .await
            {
                for r in rows {
                    let active: bool = r.try_get("is_active").unwrap_or(true);
                    users.push(SsoUserItem {
                        full_name: r.try_get("full_name").unwrap_or_default(),
                        email: r.try_get("email").unwrap_or_default(),
                        role: r.try_get("role").unwrap_or_else(|_| "User".into()),
                        status: if active { "Active".into() } else { "Disabled".into() },
                    });
                }
            }
            if let Ok(rows) = sqlx::query(
                "SELECT created_at, COALESCE(actor_email, 'system') AS actor_email, action, COALESCE(metadata::text, '') AS summary FROM security_audit_logs ORDER BY created_at DESC LIMIT 50",
            )
            .fetch_all(&mut *tx)
            .await
            {
                for r in rows {
                    let ts: chrono::DateTime<Utc> =
                        r.try_get("created_at").unwrap_or_else(|_| Utc::now());
                    audit_logs.push(AuditLogItem {
                        created_at: ts.format("%Y-%m-%d %H:%M").to_string(),
                        actor_email: r.try_get("actor_email").unwrap_or_default(),
                        action: r.try_get("action").unwrap_or_default(),
                        summary: r.try_get("summary").unwrap_or_default(),
                    });
                }
            }
            let _ = tx.commit().await;
        }
    }

    render_tpl(ItDeskTemplate {
        license_badge: state.license_badge().await,
        smtp_status,
        wa_status,
        flash: q.flash.unwrap_or_default(),
        open_tickets,
        tickets,
        users,
        audit_logs,
    })
}

async fn itdesk_ticket_create(
    State(state): State<AppState>,
    headers: HeaderMap,
    Form(form): Form<CreateTicketForm>,
) -> Response {
    let Some(claims) = require_session(&state, &headers) else {
        return Redirect::to("/login").into_response();
    };
    let input = zh_ops::CreateTicketInput {
        subject: form.subject.trim().to_string(),
        category: form.category.trim().to_string(),
        priority: form.priority.trim().to_string(),
    };
    if let Some(pool) = &state.db {
        let _ = zh_ops::insert_ticket(pool, state.tenant_id, &claims.full_name, &input).await;
    } else {
        let mut list = state.demo_tickets.write().await;
        list.insert(
            0,
            ItTicketRecord {
                id: Uuid::new_v4(),
                ticket_code: format!("IT-{}", Utc::now().format("%m%d%H%M")),
                subject: input.subject,
                category: input.category,
                priority: input.priority,
                requester_name: claims.full_name,
                status: "Open".into(),
            },
        );
    }
    Redirect::to("/itdesk?tab=tickets&flash=Tiket+IT+berhasil+dibuat").into_response()
}

async fn itdesk_ticket_resolve(
    State(state): State<AppState>,
    headers: HeaderMap,
    Path(id): Path<Uuid>,
) -> Response {
    let Some(_claims) = require_session(&state, &headers) else {
        return Redirect::to("/login").into_response();
    };
    if let Some(pool) = &state.db {
        if let Ok(mut tx) = pool.begin().await {
            let _ = sqlx::query("SELECT set_config('app.current_tenant_id', $1, true)")
                .bind(state.tenant_id.to_string())
                .execute(&mut *tx)
                .await;
            let _ = sqlx::query("UPDATE ops_it_tickets SET status = 'Resolved' WHERE id = $1")
                .bind(id)
                .execute(&mut *tx)
                .await;
            let _ = tx.commit().await;
        }
    } else {
        let mut list = state.demo_tickets.write().await;
        if let Some(t) = list.iter_mut().find(|t| t.id == id) {
            t.status = "Resolved".into();
        }
    }
    Redirect::to("/itdesk?tab=tickets&flash=Tiket+IT+diselesaikan").into_response()
}

async fn itdesk_user_create(
    State(state): State<AppState>,
    headers: HeaderMap,
    Form(form): Form<CreateSsoUserForm>,
) -> Response {
    let Some(_claims) = require_session(&state, &headers) else {
        return Redirect::to("/login").into_response();
    };
    let email = form.email.trim().to_ascii_lowercase();
    let full_name = form.full_name.trim().to_string();
    let role = form.role.trim().to_string();
    if let (Some(pool), Ok(pw_hash)) = (&state.db, hash_password(&form.password)) {
        if let Ok(mut tx) = pool.begin().await {
            let _ = sqlx::query("SELECT set_config('app.current_tenant_id', $1, true)")
                .bind(state.tenant_id.to_string())
                .execute(&mut *tx)
                .await;
            let _ = sqlx::query(
                "INSERT INTO sso_users (id, tenant_id, email, full_name, password_hash, role, is_active) VALUES ($1, $2, $3, $4, $5, $6, true) ON CONFLICT DO NOTHING",
            )
            .bind(Uuid::new_v4())
            .bind(state.tenant_id)
            .bind(&email)
            .bind(&full_name)
            .bind(&pw_hash)
            .bind(&role)
            .execute(&mut *tx)
            .await;
            let _ = tx.commit().await;
        }
    }
    Redirect::to("/itdesk?tab=users&flash=Akun+SSO+baru+berhasil+dibuat").into_response()
}

async fn itdesk_broadcast_create(
    State(state): State<AppState>,
    headers: HeaderMap,
    Form(form): Form<BroadcastForm>,
) -> Response {
    let Some(claims) = require_session(&state, &headers) else {
        return Redirect::to("/login").into_response();
    };
    if let Some(pool) = &state.db {
        if let Ok(mut tx) = pool.begin().await {
            let _ = sqlx::query("SELECT set_config('app.current_tenant_id', $1, true)")
                .bind(state.tenant_id.to_string())
                .execute(&mut *tx)
                .await;
            let _ = sqlx::query(
                "INSERT INTO ohs_notifications (id, tenant_id, title, body, category, is_read) VALUES ($1, $2, $3, $4, 'IT & Digital', false)",
            )
            .bind(Uuid::new_v4())
            .bind(state.tenant_id)
            .bind(form.title.trim())
            .bind(format!("{} (oleh {})", form.message.trim(), claims.full_name))
            .execute(&mut *tx)
            .await;
            let _ = tx.commit().await;
        }
    }
    Redirect::to("/itdesk?tab=messages&flash=Pengumuman+resmi+berhasil+diterbitkan").into_response()
}

async fn otp_get() -> Response {
    let notifier = NotifierConfig::from_env();
    render_tpl(OtpTemplate {
        email: "admin@zeroharm.tech".into(),
        error: String::new(),
        notice: String::new(),
        smtp_status: if notifier.smtp_configured() { "Active".into() } else { "Dev Mode".into() },
        wa_status: if notifier.whatsapp_configured() { "Active".into() } else { "Dev Mode".into() },
    })
}

async fn otp_send_post(State(state): State<AppState>, Form(form): Form<OtpSendForm>) -> Response {
    let email = form.email.trim().to_ascii_lowercase();
    let notifier = NotifierConfig::from_env();
    let (code, hash) = generate_otp_challenge(&email);
    let expires_at = Utc::now().timestamp() + 300;
    {
        let mut store = state.otp_challenges.write().await;
        store.insert(email.clone(), (hash, expires_at));
    }

    let notice = if form.channel == "whatsapp" && notifier.whatsapp_configured() {
        format!("Kode OTP 6-digit telah dikirim ke WhatsApp terdaftar untuk {email} (berlaku 5 menit).")
    } else if form.channel == "email" && notifier.smtp_configured() {
        format!("Kode OTP 6-digit telah dikirim ke email {email} via SMTP (berlaku 5 menit).")
    } else {
        tracing::info!("DEV OTP for {email} via {}: {code}", form.channel);
        format!("Mode Lokal (SMTP/WA belum diisi di .env): Kode OTP Anda adalah {code} (berlaku 5 menit).")
    };

    render_tpl(OtpTemplate {
        email,
        error: String::new(),
        notice,
        smtp_status: if notifier.smtp_configured() { "Active".into() } else { "Dev Mode".into() },
        wa_status: if notifier.whatsapp_configured() { "Active".into() } else { "Dev Mode".into() },
    })
}

async fn otp_verify_post(
    State(state): State<AppState>,
    Form(form): Form<OtpVerifyForm>,
) -> Response {
    let email = form.email.trim().to_ascii_lowercase();
    let notifier = NotifierConfig::from_env();
    let now = Utc::now().timestamp();
    let valid = {
        let mut store = state.otp_challenges.write().await;
        if let Some((hash, exp)) = store.get(&email) {
            if now <= *exp && verify_otp(form.code.trim(), &email, hash) {
                store.remove(&email);
                true
            } else {
                false
            }
        } else {
            false
        }
    };

    if !valid {
        return render_tpl(OtpTemplate {
            email,
            error: "Kode OTP tidak valid atau sudah kedaluwarsa. Silakan kirim ulang kode baru.".into(),
            notice: String::new(),
            smtp_status: if notifier.smtp_configured() { "Active".into() } else { "Dev Mode".into() },
            wa_status: if notifier.whatsapp_configured() { "Active".into() } else { "Dev Mode".into() },
        });
    }

    let Ok(cookie) = issue_session_cookie(
        &Uuid::new_v4().to_string(),
        &state.tenant_id.to_string(),
        &email,
        "HSE Site Administrator",
        "Superadmin",
        &state.config.session_secret,
    ) else {
        return (StatusCode::INTERNAL_SERVER_ERROR, "Session error").into_response();
    };

    let mut resp = Redirect::to("/summit").into_response();
    if let Ok(val) = HeaderValue::from_str(&cookie) {
        resp.headers_mut().insert(header::SET_COOKIE, val);
    }
    resp
}
