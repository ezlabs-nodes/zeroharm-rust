use anyhow::Result;
use sqlx::{postgres::PgPoolOptions, PgPool, Row};
use std::time::Duration;
use uuid::Uuid;

pub async fn connect_pool(database_url: &str) -> Result<PgPool> {
    let pool = PgPoolOptions::new()
        .max_connections(15)
        .acquire_timeout(Duration::from_secs(5))
        .connect(database_url)
        .await?;
    Ok(pool)
}

/// Run embedded SQLx migrations from the workspace `migrations/` directory.
pub async fn run_migrations(pool: &PgPool) -> Result<()> {
    sqlx::migrate!("../../migrations").run(pool).await?;
    Ok(())
}

/// Ensure a tenant row exists for the configured primary domain and return its UUID.
pub async fn ensure_tenant(pool: &PgPool, domain: &str, company_name: &str) -> Result<Uuid> {
    let domain_clean = domain.trim().to_ascii_lowercase();
    let slug: String = domain_clean
        .chars()
        .map(|c| if c.is_ascii_alphanumeric() { c } else { '-' })
        .collect();

    let row = sqlx::query(
        r#"
        INSERT INTO tenants (slug, company_name, primary_domain)
        VALUES ($1, $2, $3)
        ON CONFLICT (primary_domain) DO UPDATE
            SET updated_at = NOW()
        RETURNING id
        "#,
    )
    .bind(&slug)
    .bind(company_name.trim())
    .bind(&domain_clean)
    .fetch_one(pool)
    .await?;

    Ok(row.try_get::<Uuid, _>("id")?)
}

/// Set PostgreSQL Row-Level Security tenant context for the current transaction.
pub async fn set_rls_tenant(
    tx: &mut sqlx::Transaction<'_, sqlx::Postgres>,
    tenant_id: Uuid,
) -> Result<()> {
    sqlx::query("SELECT set_config('app.current_tenant_id', $1, true)")
        .bind(tenant_id.to_string())
        .execute(&mut **tx)
        .await?;
    Ok(())
}
