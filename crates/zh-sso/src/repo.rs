use anyhow::Result;
use sqlx::{PgPool, Row};
use uuid::Uuid;
use zh_core::password::{hash_password, verify_password, VerifyOutcome};
use zh_db::set_rls_tenant;

#[derive(Debug, Clone)]
pub struct AuthenticatedUser {
    pub id: Uuid,
    pub tenant_id: Uuid,
    pub email: String,
    pub full_name: String,
    pub global_role: String,
    pub two_factor_enabled: bool,
    pub totp_secret: Option<String>,
}

/// Ensure at least one administrator account exists for a tenant.
pub async fn ensure_default_admin(
    pool: &PgPool,
    tenant_id: Uuid,
    email: &str,
    full_name: &str,
    password_hash: &str,
) -> Result<()> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    let email_norm = email.trim().to_ascii_lowercase();
    let username = email_norm.split('@').next().unwrap_or("admin");

    sqlx::query(
        r#"
        INSERT INTO sso_users (tenant_id, username, full_name, email, password_hash, global_role, status)
        VALUES ($1, $2, $3, $4, $5, 'Superadmin', 'active')
        ON CONFLICT (tenant_id, email) DO NOTHING
        "#,
    )
    .bind(tenant_id)
    .bind(username)
    .bind(full_name.trim())
    .bind(&email_norm)
    .bind(password_hash)
    .execute(&mut *tx)
    .await?;

    tx.commit().await?;
    Ok(())
}

/// Authenticate against PostgreSQL `sso_users` with RLS and transparent bcrypt -> Argon2id upgrade.
pub async fn authenticate_local(
    pool: &PgPool,
    tenant_id: Uuid,
    email: &str,
    plain_password: &str,
) -> Result<Option<AuthenticatedUser>> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;

    let email_norm = email.trim().to_ascii_lowercase();
    let row = sqlx::query(
        r#"
        SELECT id, tenant_id, email, full_name, global_role, password_hash, status,
               two_factor_enabled, totp_secret
        FROM sso_users
        WHERE tenant_id = $1 AND LOWER(email) = $2
        LIMIT 1
        "#,
    )
    .bind(tenant_id)
    .bind(&email_norm)
    .fetch_optional(&mut *tx)
    .await?;

    let Some(r) = row else {
        tx.commit().await?;
        return Ok(None);
    };

    let status: String = r.try_get("status")?;
    if !status.eq_ignore_ascii_case("active") {
        tx.commit().await?;
        return Ok(None);
    }

    let stored_hash: String = r.try_get("password_hash")?;
    let outcome = verify_password(plain_password, &stored_hash);
    if outcome == VerifyOutcome::Invalid {
        tx.commit().await?;
        return Ok(None);
    }

    let user_id: Uuid = r.try_get("id")?;

    // Transparently upgrade legacy PHP bcrypt hash to Argon2id on login
    if outcome == VerifyOutcome::ValidLegacyBcryptNeedsRehash {
        if let Ok(new_hash) = hash_password(plain_password) {
            let _ = sqlx::query(
                "UPDATE sso_users SET password_hash = $1, updated_at = NOW() WHERE tenant_id = $2 AND id = $3",
            )
            .bind(&new_hash)
            .bind(tenant_id)
            .bind(user_id)
            .execute(&mut *tx)
            .await;
        }
    }

    let _ = sqlx::query(
        "UPDATE sso_users SET last_login_at = NOW(), updated_at = NOW() WHERE tenant_id = $1 AND id = $2",
    )
    .bind(tenant_id)
    .bind(user_id)
    .execute(&mut *tx)
    .await;

    let _ = sqlx::query(
        r#"
        INSERT INTO security_audit_logs (tenant_id, actor_user_id, event_type, metadata)
        VALUES ($1, $2, 'login_local_success', $3)
        "#,
    )
    .bind(tenant_id)
    .bind(user_id)
    .bind(serde_json::json!({ "email": email_norm }))
    .execute(&mut *tx)
    .await;

    tx.commit().await?;

    Ok(Some(AuthenticatedUser {
        id: user_id,
        tenant_id: r.try_get("tenant_id")?,
        email: r.try_get("email")?,
        full_name: r.try_get("full_name")?,
        global_role: r.try_get("global_role")?,
        two_factor_enabled: r.try_get("two_factor_enabled")?,
        totp_secret: r.try_get("totp_secret")?,
    }))
}

pub async fn save_totp_secret(
    pool: &PgPool,
    tenant_id: Uuid,
    user_id: Uuid,
    secret_b32: &str,
    enabled: bool,
) -> Result<()> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    sqlx::query(
        r#"
        UPDATE sso_users
        SET totp_secret = $1, two_factor_enabled = $2, updated_at = NOW()
        WHERE tenant_id = $3 AND id = $4
        "#,
    )
    .bind(secret_b32)
    .bind(enabled)
    .bind(tenant_id)
    .bind(user_id)
    .execute(&mut *tx)
    .await?;
    tx.commit().await?;
    Ok(())
}
