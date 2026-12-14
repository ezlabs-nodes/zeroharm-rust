use axum::{
    extract::{Path, State},
    http::{header, HeaderMap, HeaderValue, StatusCode},
    response::{IntoResponse, Response},
    routing::get,
    Router,
};
use zh_core::{session::SessionClaims, storage::StorageConfig};
use zh_sso::extract_session_from_cookie_header;

use crate::AppState;

pub fn router() -> Router<AppState> {
    Router::new().route("/media/{module}/{filename}", get(serve_private_media))
}

fn is_safe_segment(s: &str) -> bool {
    !s.is_empty()
        && s.len() <= 128
        && !s.contains("..")
        && !s.contains('/')
        && !s.contains('\\')
        && s.chars()
            .all(|c| c.is_ascii_alphanumeric() || c == '-' || c == '_' || c == '.')
}

fn extract_authenticated_claims(state: &AppState, headers: &HeaderMap) -> Option<SessionClaims> {
    if let Some(cookie) = headers.get(header::COOKIE).and_then(|v| v.to_str().ok()) {
        if let Some(claims) =
            extract_session_from_cookie_header(Some(cookie), &state.config.session_secret)
        {
            return Some(claims);
        }
    }
    if let Some(auth) = headers
        .get(header::AUTHORIZATION)
        .and_then(|v| v.to_str().ok())
    {
        if let Some(token) = auth.strip_prefix("Bearer ").map(str::trim) {
            if let Some(claims) =
                zh_core::session::verify_session(token, &state.config.session_secret)
            {
                return Some(claims);
            }
        }
    }
    None
}

fn content_type_for_filename(filename: &str) -> &'static str {
    let lower = filename.to_ascii_lowercase();
    if lower.ends_with(".png") {
        "image/png"
    } else if lower.ends_with(".jpg") || lower.ends_with(".jpeg") {
        "image/jpeg"
    } else if lower.ends_with(".pdf") {
        "application/pdf"
    } else if lower.ends_with(".webp") {
        "image/webp"
    } else {
        "application/octet-stream"
    }
}

/// Authenticated, tenant-scoped private media endpoint.
/// Files are stored strictly outside `static/` inside `storage/uploads/<tenant_id>/<module>/<filename>`.
async fn serve_private_media(
    State(state): State<AppState>,
    headers: HeaderMap,
    Path((module, filename)): Path<(String, String)>,
) -> Response {
    let Some(claims) = extract_authenticated_claims(&state, &headers) else {
        return (
            StatusCode::UNAUTHORIZED,
            "Authentication required to access private media",
        )
            .into_response();
    };

    if !is_safe_segment(&module) || !is_safe_segment(&filename) {
        return (StatusCode::BAD_REQUEST, "Invalid media path").into_response();
    }

    let storage = StorageConfig::from_env();
    let tenant_dir = claims.tenant_id.to_string();
    let file_path = storage.local_dir.join(&tenant_dir).join(&module).join(&filename);

    let Ok(bytes) = tokio::fs::read(&file_path).await else {
        return (StatusCode::NOT_FOUND, "Media file not found").into_response();
    };

    let mut resp = (StatusCode::OK, bytes).into_response();
    let resp_headers = resp.headers_mut();
    resp_headers.insert(
        header::CONTENT_TYPE,
        HeaderValue::from_static(content_type_for_filename(&filename)),
    );
    resp_headers.insert(
        header::CACHE_CONTROL,
        HeaderValue::from_static("private, max-age=3600"),
    );
    resp_headers.insert(
        header::X_CONTENT_TYPE_OPTIONS,
        HeaderValue::from_static("nosniff"),
    );
    resp
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn path_traversal_segments_are_rejected() {
        assert!(is_safe_segment("hazard"));
        assert!(is_safe_segment("550e8400-e29b-41d4-a716-446655440000.png"));
        assert!(!is_safe_segment(".."));
        assert!(!is_safe_segment("../.env"));
        assert!(!is_safe_segment("a/b.png"));
        assert!(!is_safe_segment("a\\b.png"));
        assert!(!is_safe_segment(""));
    }
}
