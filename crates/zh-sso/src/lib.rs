pub mod handoff;
pub mod oauth;
pub mod repo;
pub mod totp;

use chrono::{Duration, Utc};
use zh_core::session::{sign_session, verify_session, SessionClaims};

pub const SESSION_COOKIE_NAME: &str = "zh_session";

pub fn issue_session_cookie(
    user_id: &str,
    tenant_id: &str,
    email: &str,
    full_name: &str,
    role: &str,
    secret: &str,
) -> Result<String, String> {
    let claims = SessionClaims {
        user_id: user_id.to_string(),
        tenant_id: tenant_id.to_string(),
        email: email.to_string(),
        full_name: full_name.to_string(),
        role: role.to_string(),
        exp: (Utc::now() + Duration::hours(12)).timestamp(),
    };
    let token = sign_session(&claims, secret)?;
    let mut cookie = format!(
        "{SESSION_COOKIE_NAME}={token}; HttpOnly; SameSite=Lax; Path=/; Max-Age=43200"
    );
    if let Ok(domain) = std::env::var("COOKIE_DOMAIN") {
        let trimmed = domain.trim();
        if !trimmed.is_empty() {
            cookie.push_str(&format!("; Domain={trimmed}"));
        }
    }
    if std::env::var("APP_ENV").ok().as_deref() == Some("production") {
        cookie.push_str("; Secure");
    }
    Ok(cookie)
}

pub fn extract_session_from_cookie_header(
    cookie_header: Option<&str>,
    secret: &str,
) -> Option<SessionClaims> {
    let raw = cookie_header?;
    for part in raw.split(';') {
        let trimmed = part.trim();
        if let Some(token) = trimmed.strip_prefix(&format!("{SESSION_COOKIE_NAME}=")) {
            return verify_session(token, secret);
        }
    }
    None
}
