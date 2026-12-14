use axum::{
    extract::{Path, Query, State},
    http::{header, HeaderMap, StatusCode},
    response::{Html, IntoResponse, Redirect, Response},
    routing::{get, post},
    Form, Json, Router,
};
use chrono::Utc;
use serde::{Deserialize, Serialize};
use sqlx::Row;
use uuid::Uuid;
use zh_sso::extract_session_from_cookie_header;

use crate::{is_read_only_locked, AppState};

pub fn router() -> Router<AppState> {
    Router::new()
        .route("/api/v1/ohs/search", get(api_ohs_global_search))
        .route("/ohs/hazards/{id}/update", post(ohs_hazard_update))
        .route("/ohs/hazards/{id}/delete", post(ohs_hazard_delete))
        .route("/ohs/permits/{id}/update", post(ohs_permit_update))
        .route("/ohs/permits/{id}/cancel", post(ohs_permit_cancel))
        .route("/ohs/permits/{id}/copy", post(ohs_permit_copy))
        .route("/ohs/permits/{id}/delete", post(ohs_permit_delete))
        .route("/ohs/permits/verify/{permit_number}", get(ohs_permit_verify_public))
}

#[derive(Deserialize)]
struct SearchQuery {
    q: Option<String>,
}

#[derive(Serialize)]
struct SearchHit {
    kind: &'static str,
    code: String,
    title: String,
    subtitle: String,
    url: String,
}

#[derive(Serialize)]
struct SearchResponse {
    query: String,
    results: Vec<SearchHit>,
}

#[derive(Deserialize)]
struct UpdateHazardForm {
    title: String,
    location: String,
    category: String,
    risk_level: String,
    status: String,
}

#[derive(Deserialize)]
struct UpdatePermitForm {
    work_type: String,
    work_description: String,
    location: String,
    contractor_name: Option<String>,
    working_shift: String,
    risk_level: String,
    supervisor_owner: String,
}

fn require_session(
    state: &AppState,
    headers: &HeaderMap,
) -> Option<zh_core::session::SessionClaims> {
    let cookie = headers.get(header::COOKIE).and_then(|v| v.to_str().ok());
    extract_session_from_cookie_header(cookie, &state.config.session_secret)
}

async fn log_audit_event(
    pool: &sqlx::PgPool,
    tenant_id: Uuid,
    actor_email: &str,
    action: &str,
    summary: &str,
) {
    if let Ok(mut tx) = pool.begin().await {
        let _ = sqlx::query("SELECT set_config('app.current_tenant_id', $1, true)")
            .bind(tenant_id.to_string())
            .execute(&mut *tx)
            .await;
        let _ = sqlx::query(
            "INSERT INTO security_audit_logs (id, tenant_id, actor_email, action, metadata) VALUES ($1, $2, $3, $4, jsonb_build_object('summary', $5::text))",
        )
        .bind(Uuid::new_v4())
        .bind(tenant_id)
        .bind(actor_email)
        .bind(action)
        .bind(summary)
        .execute(&mut *tx)
        .await;
        let _ = tx.commit().await;
    }
}

/// Global Search API across Hazards, Permits, Incidents, Inspections, and Employees (PostgreSQL RLS).
async fn api_ohs_global_search(
    State(state): State<AppState>,
    headers: HeaderMap,
    Query(q): Query<SearchQuery>,
) -> Response {
    let Some(_claims) = require_session(&state, &headers) else {
        return (StatusCode::UNAUTHORIZED, "Unauthorized").into_response();
    };
    let needle = q.q.unwrap_or_default().trim().to_string();
    if needle.len() < 2 {
        return Json(SearchResponse {
            query: needle,
            results: Vec::new(),
        })
        .into_response();
    }

    let pattern = format!("%{needle}%");
    let mut results = Vec::new();

    if let Some(pool) = &state.db {
        if let Ok(mut tx) = pool.begin().await {
            let _ = sqlx::query("SELECT set_config('app.current_tenant_id', $1, true)")
                .bind(state.tenant_id.to_string())
                .execute(&mut *tx)
                .await;

            if let Ok(rows) = sqlx::query(
                "SELECT report_code, title, location, status FROM ohs_hazards WHERE title ILIKE $1 OR report_code ILIKE $1 OR location ILIKE $1 ORDER BY created_at DESC LIMIT 6",
            )
            .bind(&pattern)
            .fetch_all(&mut *tx)
            .await
            {
                for r in rows {
                    results.push(SearchHit {
                        kind: "Hazard",
                        code: r.try_get("report_code").unwrap_or_default(),
                        title: r.try_get("title").unwrap_or_default(),
                        subtitle: format!(
                            "{} · {}",
                            r.try_get::<String, _>("location").unwrap_or_default(),
                            r.try_get::<String, _>("status").unwrap_or_default()
                        ),
                        url: "/ohs#hazard-register".into(),
                    });
                }
            }

            if let Ok(rows) = sqlx::query(
                "SELECT permit_number, work_description, location, status FROM ohs_permits WHERE permit_number ILIKE $1 OR work_description ILIKE $1 OR location ILIKE $1 ORDER BY created_at DESC LIMIT 5",
            )
            .bind(&pattern)
            .fetch_all(&mut *tx)
            .await
            {
                for r in rows {
                    results.push(SearchHit {
                        kind: "PTW",
                        code: r.try_get("permit_number").unwrap_or_default(),
                        title: r.try_get("work_description").unwrap_or_default(),
                        subtitle: format!(
                            "{} · {}",
                            r.try_get::<String, _>("location").unwrap_or_default(),
                            r.try_get::<String, _>("status").unwrap_or_default()
                        ),
                        url: "/ohs/permits".into(),
                    });
                }
            }

            if let Ok(rows) = sqlx::query(
                "SELECT report_code, title, location, status FROM ohs_incidents WHERE report_code ILIKE $1 OR title ILIKE $1 OR location ILIKE $1 ORDER BY created_at DESC LIMIT 4",
            )
            .bind(&pattern)
            .fetch_all(&mut *tx)
            .await
            {
                for r in rows {
                    results.push(SearchHit {
                        kind: "Incident",
                        code: r.try_get("report_code").unwrap_or_default(),
                        title: r.try_get("title").unwrap_or_default(),
                        subtitle: format!(
                            "{} · {}",
                            r.try_get::<String, _>("location").unwrap_or_default(),
                            r.try_get::<String, _>("status").unwrap_or_default()
                        ),
                        url: "/ohs/incidents".into(),
                    });
                }
            }

            if let Ok(rows) = sqlx::query(
                "SELECT badge_id, full_name, position, site_name FROM hrms_employees WHERE full_name ILIKE $1 OR badge_id ILIKE $1 OR position ILIKE $1 ORDER BY created_at DESC LIMIT 4",
            )
            .bind(&pattern)
            .fetch_all(&mut *tx)
            .await
            {
                for r in rows {
                    results.push(SearchHit {
                        kind: "Employee",
                        code: r.try_get("badge_id").unwrap_or_default(),
                        title: r.try_get("full_name").unwrap_or_default(),
                        subtitle: format!(
                            "{} · {}",
                            r.try_get::<String, _>("position").unwrap_or_default(),
                            r.try_get::<String, _>("site_name").unwrap_or_default()
                        ),
                        url: "/hrms".into(),
                    });
                }
            }

            let _ = tx.commit().await;
        }
    }

    Json(SearchResponse {
        query: needle,
        results,
    })
    .into_response()
}

async fn ohs_hazard_update(
    State(state): State<AppState>,
    headers: HeaderMap,
    Path(id): Path<Uuid>,
    Form(form): Form<UpdateHazardForm>,
) -> Response {
    let Some(claims) = require_session(&state, &headers) else {
        return Redirect::to("/login").into_response();
    };
    if is_read_only_locked(&state).await {
        return Redirect::to("/ohs").into_response();
    }

    if let Some(pool) = &state.db {
        if let Ok(mut tx) = pool.begin().await {
            let _ = sqlx::query("SELECT set_config('app.current_tenant_id', $1, true)")
                .bind(state.tenant_id.to_string())
                .execute(&mut *tx)
                .await;
            let _ = sqlx::query(
                "UPDATE ohs_hazards SET title = $1, location = $2, category = $3, risk_level = $4, status = $5, closed_at = CASE WHEN $5 = 'Closed' THEN COALESCE(closed_at, NOW()) ELSE NULL END WHERE id = $6",
            )
            .bind(form.title.trim())
            .bind(form.location.trim())
            .bind(form.category.trim())
            .bind(form.risk_level.trim())
            .bind(form.status.trim())
            .bind(id)
            .execute(&mut *tx)
            .await;
            let _ = tx.commit().await;
        }
        log_audit_event(
            pool,
            state.tenant_id,
            &claims.email,
            "ohs_hazard_update",
            &format!("Updated hazard {id}: {}", form.title.trim()),
        )
        .await;
    } else {
        let mut list = state.demo_hazards.write().await;
        if let Some(h) = list.iter_mut().find(|h| h.id == id) {
            h.title = form.title.trim().to_string();
            h.location = form.location.trim().to_string();
            h.category = form.category.trim().to_string();
            h.risk_level = form.risk_level.trim().to_string();
            h.status = form.status.trim().to_string();
        }
    }
    Redirect::to("/ohs#hazard-register").into_response()
}

async fn ohs_hazard_delete(
    State(state): State<AppState>,
    headers: HeaderMap,
    Path(id): Path<Uuid>,
) -> Response {
    let Some(claims) = require_session(&state, &headers) else {
        return Redirect::to("/login").into_response();
    };
    if is_read_only_locked(&state).await {
        return Redirect::to("/ohs").into_response();
    }

    if let Some(pool) = &state.db {
        if let Ok(mut tx) = pool.begin().await {
            let _ = sqlx::query("SELECT set_config('app.current_tenant_id', $1, true)")
                .bind(state.tenant_id.to_string())
                .execute(&mut *tx)
                .await;
            let _ = sqlx::query("DELETE FROM ohs_hazards WHERE id = $1")
                .bind(id)
                .execute(&mut *tx)
                .await;
            let _ = tx.commit().await;
        }
        log_audit_event(
            pool,
            state.tenant_id,
            &claims.email,
            "ohs_hazard_delete",
            &format!("Deleted hazard {id}"),
        )
        .await;
    } else {
        let mut list = state.demo_hazards.write().await;
        list.retain(|h| h.id != id);
    }
    Redirect::to("/ohs#hazard-register").into_response()
}

async fn ohs_permit_update(
    State(state): State<AppState>,
    headers: HeaderMap,
    Path(id): Path<Uuid>,
    Form(form): Form<UpdatePermitForm>,
) -> Response {
    let Some(claims) = require_session(&state, &headers) else {
        return Redirect::to("/login").into_response();
    };
    if is_read_only_locked(&state).await {
        return Redirect::to("/ohs/permits").into_response();
    }

    let contractor = form
        .contractor_name
        .unwrap_or_default()
        .trim()
        .to_string();
    if let Some(pool) = &state.db {
        if let Ok(mut tx) = pool.begin().await {
            let _ = sqlx::query("SELECT set_config('app.current_tenant_id', $1, true)")
                .bind(state.tenant_id.to_string())
                .execute(&mut *tx)
                .await;
            let _ = sqlx::query(
                "UPDATE ohs_permits SET work_type = $1, work_description = $2, location = $3, contractor_name = $4, working_shift = $5, risk_level = $6, supervisor_owner = $7 WHERE id = $8",
            )
            .bind(form.work_type.trim())
            .bind(form.work_description.trim())
            .bind(form.location.trim())
            .bind(&contractor)
            .bind(form.working_shift.trim())
            .bind(form.risk_level.trim())
            .bind(form.supervisor_owner.trim())
            .bind(id)
            .execute(&mut *tx)
            .await;
            let _ = tx.commit().await;
        }
        log_audit_event(
            pool,
            state.tenant_id,
            &claims.email,
            "ohs_permit_update",
            &format!("Updated permit {id}: {}", form.work_description.trim()),
        )
        .await;
    }
    Redirect::to("/ohs/permits").into_response()
}

async fn ohs_permit_cancel(
    State(state): State<AppState>,
    headers: HeaderMap,
    Path(id): Path<Uuid>,
) -> Response {
    let Some(claims) = require_session(&state, &headers) else {
        return Redirect::to("/login").into_response();
    };
    if is_read_only_locked(&state).await {
        return Redirect::to("/ohs/permits").into_response();
    }

    if let Some(pool) = &state.db {
        if let Ok(mut tx) = pool.begin().await {
            let _ = sqlx::query("SELECT set_config('app.current_tenant_id', $1, true)")
                .bind(state.tenant_id.to_string())
                .execute(&mut *tx)
                .await;
            let _ = sqlx::query("UPDATE ohs_permits SET status = 'Cancelled' WHERE id = $1")
                .bind(id)
                .execute(&mut *tx)
                .await;
            let _ = tx.commit().await;
        }
        log_audit_event(
            pool,
            state.tenant_id,
            &claims.email,
            "ohs_permit_cancel",
            &format!("Cancelled permit {id}"),
        )
        .await;
    }
    Redirect::to("/ohs/permits").into_response()
}

async fn ohs_permit_copy(
    State(state): State<AppState>,
    headers: HeaderMap,
    Path(id): Path<Uuid>,
) -> Response {
    let Some(claims) = require_session(&state, &headers) else {
        return Redirect::to("/login").into_response();
    };
    if is_read_only_locked(&state).await {
        return Redirect::to("/ohs/permits").into_response();
    }

    if let Some(pool) = &state.db {
        let new_num = format!("PTW-CPY-{}", Utc::now().format("%m%d%H%M%S"));
        if let Ok(mut tx) = pool.begin().await {
            let _ = sqlx::query("SELECT set_config('app.current_tenant_id', $1, true)")
                .bind(state.tenant_id.to_string())
                .execute(&mut *tx)
                .await;
            let _ = sqlx::query(
                "INSERT INTO ohs_permits (id, tenant_id, permit_number, work_type, location, contractor_name, status, valid_from, valid_until, working_shift, risk_level, supervisor_owner, current_approval_level, required_approval_level, gas_test_required, loto_required, work_description)
                 SELECT gen_random_uuid(), tenant_id, $1, work_type, location, contractor_name, 'Pending', NOW(), NOW() + INTERVAL '7 days', working_shift, risk_level, supervisor_owner, 0, required_approval_level, gas_test_required, loto_required, work_description || ' (Copy)'
                 FROM ohs_permits WHERE id = $2",
            )
            .bind(&new_num)
            .bind(id)
            .execute(&mut *tx)
            .await;
            let _ = tx.commit().await;
        }
        log_audit_event(
            pool,
            state.tenant_id,
            &claims.email,
            "ohs_permit_copy",
            &format!("Copied permit {id} -> {new_num}"),
        )
        .await;
    }
    Redirect::to("/ohs/permits").into_response()
}

async fn ohs_permit_delete(
    State(state): State<AppState>,
    headers: HeaderMap,
    Path(id): Path<Uuid>,
) -> Response {
    let Some(claims) = require_session(&state, &headers) else {
        return Redirect::to("/login").into_response();
    };
    if is_read_only_locked(&state).await {
        return Redirect::to("/ohs/permits").into_response();
    }

    if let Some(pool) = &state.db {
        if let Ok(mut tx) = pool.begin().await {
            let _ = sqlx::query("SELECT set_config('app.current_tenant_id', $1, true)")
                .bind(state.tenant_id.to_string())
                .execute(&mut *tx)
                .await;
            let _ = sqlx::query("DELETE FROM ohs_permits WHERE id = $1")
                .bind(id)
                .execute(&mut *tx)
                .await;
            let _ = tx.commit().await;
        }
        log_audit_event(
            pool,
            state.tenant_id,
            &claims.email,
            "ohs_permit_delete",
            &format!("Deleted permit {id}"),
        )
        .await;
    }
    Redirect::to("/ohs/permits").into_response()
}

/// Public QR Verification endpoint for Permit-to-Work (1:1 `permit/verify.php`).
async fn ohs_permit_verify_public(
    State(state): State<AppState>,
    Path(permit_number): Path<String>,
) -> Response {
    let clean = permit_number.trim().to_string();
    let mut found: Option<(String, String, String, String, String)> = None;

    if let Some(pool) = &state.db {
        if let Ok(mut tx) = pool.begin().await {
            let _ = sqlx::query("SELECT set_config('app.current_tenant_id', $1, true)")
                .bind(state.tenant_id.to_string())
                .execute(&mut *tx)
                .await;
            if let Ok(Some(r)) = sqlx::query(
                "SELECT permit_number, work_type, work_description, location, status FROM ohs_permits WHERE permit_number = $1 LIMIT 1",
            )
            .bind(&clean)
            .fetch_optional(&mut *tx)
            .await
            {
                found = Some((
                    r.try_get("permit_number").unwrap_or_default(),
                    r.try_get("work_type").unwrap_or_default(),
                    r.try_get("work_description").unwrap_or_default(),
                    r.try_get("location").unwrap_or_default(),
                    r.try_get("status").unwrap_or_default(),
                ));
            }
            let _ = tx.commit().await;
        }
    }

    let html = if let Some((num, wtype, desc, loc, status)) = found {
        let badge_bg = if status == "Active" { "#ECFDF5" } else { "#FFFBEB" };
        let badge_fg = if status == "Active" { "#047857" } else { "#B45309" };
        format!(
            r#"<!DOCTYPE html><html lang="id"><head><meta charset="utf-8"/><meta name="viewport" content="width=device-width,initial-scale=1"/><title>PTW Verification · zeroharm.tech</title><link rel="stylesheet" href="/assets/css/core/tokens.css"/></head><body style="display:grid;place-items:center;min-height:100dvh;padding:24px;"><main class="card" style="max-width:480px;width:100%;padding:28px;"><div style="display:flex;align-items:center;justify-content:space-between;margin-bottom:18px;"><img src="/assets/img/zeroharm-logo.svg" alt="zeroharm.tech" style="height:24px;"/><span style="padding:4px 12px;border-radius:999px;font-weight:700;font-size:12px;background:{badge_bg};color:{badge_fg};">{status}</span></div><h1 style="font-size:20px;font-weight:800;">Permit-to-Work Terverifikasi</h1><p class="mono" style="margin-top:6px;color:var(--cobalt);font-weight:700;">{num}</p><div style="margin-top:16px;display:grid;gap:10px;font-size:13.5px;"><div><strong>Jenis Pekerjaan:</strong> {wtype}</div><div><strong>Deskripsi:</strong> {desc}</div><div><strong>Lokasi:</strong> {loc}</div></div></main></body></html>"#
        )
    } else {
        r#"<!DOCTYPE html><html lang="id"><head><meta charset="utf-8"/><meta name="viewport" content="width=device-width,initial-scale=1"/><title>PTW Tidak Ditemukan</title><link rel="stylesheet" href="/assets/css/core/tokens.css"/></head><body style="display:grid;place-items:center;min-height:100dvh;padding:24px;"><main class="card" style="max-width:440px;width:100%;padding:28px;text-align:center;"><h1 style="font-size:20px;font-weight:800;color:var(--crimson);">Permit-to-Work Tidak Ditemukan</h1><p style="margin-top:8px;color:var(--muted);">Nomor PTW tidak terdaftar atau sudah dihapus dari sistem.</p></main></body></html>"#.to_string()
    };

    Html(html).into_response()
}
