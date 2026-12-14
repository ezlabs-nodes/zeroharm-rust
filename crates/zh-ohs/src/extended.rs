use anyhow::Result;
use chrono::{DateTime, Utc};
use serde::{Deserialize, Serialize};
use sqlx::{PgPool, Row};
use uuid::Uuid;
use zh_db::set_rls_tenant;

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct RiskRegisterRecord {
    pub id: Uuid,
    pub risk_code: String,
    pub methodology: String,
    pub activity_or_job: String,
    pub hazard_description: String,
    pub location: String,
    pub likelihood: u8,
    pub severity: u8,
    pub risk_score: u8,
    pub risk_rating: String,
    pub existing_controls: String,
    pub owner_name: String,
    pub status: String,
    pub created_at: DateTime<Utc>,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct EmergencyDrillRecord {
    pub id: Uuid,
    pub drill_code: String,
    pub scenario_type: String,
    pub location: String,
    pub coordinator_name: String,
    pub participants_count: i32,
    pub evacuation_minutes: Option<i32>,
    pub status: String,
    pub evaluation_notes: String,
    pub scheduled_at: DateTime<Utc>,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct EnvLogRecord {
    pub id: Uuid,
    pub log_code: String,
    pub category: String,
    pub location: String,
    pub metric_value: String,
    pub unit: String,
    pub compliance_status: String,
    pub recorded_by: String,
    pub notes: String,
    pub recorded_at: DateTime<Utc>,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct SafetyMomentRecord {
    pub id: Uuid,
    pub title: String,
    pub category: String,
    pub body: String,
    pub author_name: String,
    pub likes_count: i32,
    pub created_at: DateTime<Utc>,
}

#[derive(Debug, Deserialize)]
pub struct CreateRiskInput {
    pub methodology: String,
    pub activity_or_job: String,
    pub hazard_description: String,
    pub location: String,
    pub likelihood: u8,
    pub severity: u8,
    pub existing_controls: Option<String>,
}

#[derive(Debug, Deserialize)]
pub struct CreateEmergencyInput {
    pub scenario_type: String,
    pub location: String,
    pub participants_count: Option<i32>,
    pub evacuation_minutes: Option<i32>,
    pub status: String,
    pub evaluation_notes: Option<String>,
}

#[derive(Debug, Deserialize)]
pub struct CreateEnvLogInput {
    pub category: String,
    pub location: String,
    pub metric_value: String,
    pub unit: Option<String>,
    pub compliance_status: String,
    pub notes: Option<String>,
}

#[derive(Debug, Deserialize)]
pub struct CreateSafetyMomentInput {
    pub title: String,
    pub category: String,
    pub body: String,
}

/// 5x5 ISO 45001 risk matrix score & rating classification.
pub fn compute_risk_rating(likelihood: u8, severity: u8) -> (u8, &'static str) {
    let l = likelihood.clamp(1, 5);
    let s = severity.clamp(1, 5);
    let score = l * s;
    let rating = match score {
        1..=4 => "Low",
        5..=9 => "Medium",
        10..=15 => "High",
        _ => "Extreme",
    };
    (score, rating)
}

pub async fn list_risks(pool: &PgPool, tenant_id: Uuid) -> Result<Vec<RiskRegisterRecord>> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    let rows = sqlx::query(
        r#"
        SELECT id, risk_code, methodology, activity_or_job, hazard_description, location,
               likelihood, severity, risk_score, risk_rating, existing_controls, owner_name, status, created_at
        FROM ohs_risk_registers
        WHERE tenant_id = $1
        ORDER BY risk_score DESC, created_at DESC
        LIMIT 200
        "#,
    )
    .bind(tenant_id)
    .fetch_all(&mut *tx)
    .await?;
    tx.commit().await?;

    let mut out = Vec::with_capacity(rows.len());
    for r in rows {
        out.push(RiskRegisterRecord {
            id: r.try_get("id")?,
            risk_code: r.try_get("risk_code")?,
            methodology: r.try_get("methodology")?,
            activity_or_job: r.try_get("activity_or_job")?,
            hazard_description: r.try_get("hazard_description")?,
            location: r.try_get("location")?,
            likelihood: r.try_get::<i16, _>("likelihood")?.clamp(1, 5) as u8,
            severity: r.try_get::<i16, _>("severity")?.clamp(1, 5) as u8,
            risk_score: r.try_get::<i16, _>("risk_score")?.clamp(1, 25) as u8,
            risk_rating: r.try_get("risk_rating")?,
            existing_controls: r.try_get("existing_controls")?,
            owner_name: r.try_get("owner_name")?,
            status: r.try_get("status")?,
            created_at: r.try_get("created_at")?,
        });
    }
    Ok(out)
}

pub async fn insert_risk(
    pool: &PgPool,
    tenant_id: Uuid,
    owner_name: &str,
    input: &CreateRiskInput,
) -> Result<()> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    let count: i64 =
        sqlx::query_scalar("SELECT COUNT(*) FROM ohs_risk_registers WHERE tenant_id = $1")
            .bind(tenant_id)
            .fetch_one(&mut *tx)
            .await?;
    let code = format!("RSK-2026-{:04}", count + 1);
    let (score, rating) = compute_risk_rating(input.likelihood, input.severity);

    sqlx::query(
        r#"
        INSERT INTO ohs_risk_registers (
            tenant_id, risk_code, methodology, activity_or_job, hazard_description, location,
            likelihood, severity, risk_score, risk_rating, existing_controls, owner_name
        )
        VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12)
        "#,
    )
    .bind(tenant_id)
    .bind(&code)
    .bind(input.methodology.trim())
    .bind(input.activity_or_job.trim())
    .bind(input.hazard_description.trim())
    .bind(input.location.trim())
    .bind(input.likelihood.clamp(1, 5) as i16)
    .bind(input.severity.clamp(1, 5) as i16)
    .bind(score as i16)
    .bind(rating)
    .bind(input.existing_controls.as_deref().unwrap_or("").trim())
    .bind(owner_name.trim())
    .execute(&mut *tx)
    .await?;
    tx.commit().await?;
    Ok(())
}

pub async fn list_drills(pool: &PgPool, tenant_id: Uuid) -> Result<Vec<EmergencyDrillRecord>> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    let rows = sqlx::query(
        r#"
        SELECT id, drill_code, scenario_type, location, coordinator_name,
               participants_count, evacuation_minutes, status, evaluation_notes, scheduled_at
        FROM ohs_emergency_drills
        WHERE tenant_id = $1
        ORDER BY scheduled_at DESC
        LIMIT 200
        "#,
    )
    .bind(tenant_id)
    .fetch_all(&mut *tx)
    .await?;
    tx.commit().await?;

    let mut out = Vec::with_capacity(rows.len());
    for r in rows {
        out.push(EmergencyDrillRecord {
            id: r.try_get("id")?,
            drill_code: r.try_get("drill_code")?,
            scenario_type: r.try_get("scenario_type")?,
            location: r.try_get("location")?,
            coordinator_name: r.try_get("coordinator_name")?,
            participants_count: r.try_get("participants_count")?,
            evacuation_minutes: r.try_get("evacuation_minutes")?,
            status: r.try_get("status")?,
            evaluation_notes: r.try_get("evaluation_notes")?,
            scheduled_at: r.try_get("scheduled_at")?,
        });
    }
    Ok(out)
}

pub async fn insert_drill(
    pool: &PgPool,
    tenant_id: Uuid,
    coordinator_name: &str,
    input: &CreateEmergencyInput,
) -> Result<()> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    let count: i64 =
        sqlx::query_scalar("SELECT COUNT(*) FROM ohs_emergency_drills WHERE tenant_id = $1")
            .bind(tenant_id)
            .fetch_one(&mut *tx)
            .await?;
    let code = format!("ERP-2026-{:04}", count + 1);

    sqlx::query(
        r#"
        INSERT INTO ohs_emergency_drills (
            tenant_id, drill_code, scenario_type, location, coordinator_name,
            participants_count, evacuation_minutes, status, evaluation_notes
        )
        VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9)
        "#,
    )
    .bind(tenant_id)
    .bind(&code)
    .bind(input.scenario_type.trim())
    .bind(input.location.trim())
    .bind(coordinator_name.trim())
    .bind(input.participants_count.unwrap_or(0).max(0))
    .bind(input.evacuation_minutes)
    .bind(input.status.trim())
    .bind(input.evaluation_notes.as_deref().unwrap_or("").trim())
    .execute(&mut *tx)
    .await?;
    tx.commit().await?;
    Ok(())
}

pub async fn list_env_logs(pool: &PgPool, tenant_id: Uuid) -> Result<Vec<EnvLogRecord>> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    let rows = sqlx::query(
        r#"
        SELECT id, log_code, category, location, metric_value, unit,
               compliance_status, recorded_by, notes, recorded_at
        FROM ohs_env_logs
        WHERE tenant_id = $1
        ORDER BY recorded_at DESC
        LIMIT 200
        "#,
    )
    .bind(tenant_id)
    .fetch_all(&mut *tx)
    .await?;
    tx.commit().await?;

    let mut out = Vec::with_capacity(rows.len());
    for r in rows {
        out.push(EnvLogRecord {
            id: r.try_get("id")?,
            log_code: r.try_get("log_code")?,
            category: r.try_get("category")?,
            location: r.try_get("location")?,
            metric_value: r.try_get("metric_value")?,
            unit: r.try_get("unit")?,
            compliance_status: r.try_get("compliance_status")?,
            recorded_by: r.try_get("recorded_by")?,
            notes: r.try_get("notes")?,
            recorded_at: r.try_get("recorded_at")?,
        });
    }
    Ok(out)
}

pub async fn insert_env_log(
    pool: &PgPool,
    tenant_id: Uuid,
    recorded_by: &str,
    input: &CreateEnvLogInput,
) -> Result<()> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    let count: i64 = sqlx::query_scalar("SELECT COUNT(*) FROM ohs_env_logs WHERE tenant_id = $1")
        .bind(tenant_id)
        .fetch_one(&mut *tx)
        .await?;
    let code = format!("ENV-2026-{:04}", count + 1);

    sqlx::query(
        r#"
        INSERT INTO ohs_env_logs (
            tenant_id, log_code, category, location, metric_value, unit,
            compliance_status, recorded_by, notes
        )
        VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9)
        "#,
    )
    .bind(tenant_id)
    .bind(&code)
    .bind(input.category.trim())
    .bind(input.location.trim())
    .bind(input.metric_value.trim())
    .bind(input.unit.as_deref().unwrap_or("").trim())
    .bind(input.compliance_status.trim())
    .bind(recorded_by.trim())
    .bind(input.notes.as_deref().unwrap_or("").trim())
    .execute(&mut *tx)
    .await?;
    tx.commit().await?;
    Ok(())
}

pub async fn list_safety_moments(pool: &PgPool, tenant_id: Uuid) -> Result<Vec<SafetyMomentRecord>> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    let rows = sqlx::query(
        r#"
        SELECT id, title, category, body, author_name, likes_count, created_at
        FROM ohs_safety_moments
        WHERE tenant_id = $1
        ORDER BY created_at DESC
        LIMIT 100
        "#,
    )
    .bind(tenant_id)
    .fetch_all(&mut *tx)
    .await?;
    tx.commit().await?;

    let mut out = Vec::with_capacity(rows.len());
    for r in rows {
        out.push(SafetyMomentRecord {
            id: r.try_get("id")?,
            title: r.try_get("title")?,
            category: r.try_get("category")?,
            body: r.try_get("body")?,
            author_name: r.try_get("author_name")?,
            likes_count: r.try_get("likes_count")?,
            created_at: r.try_get("created_at")?,
        });
    }
    Ok(out)
}

pub async fn insert_safety_moment(
    pool: &PgPool,
    tenant_id: Uuid,
    author_name: &str,
    input: &CreateSafetyMomentInput,
) -> Result<()> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    sqlx::query(
        r#"
        INSERT INTO ohs_safety_moments (tenant_id, title, category, body, author_name)
        VALUES ($1, $2, $3, $4, $5)
        "#,
    )
    .bind(tenant_id)
    .bind(input.title.trim())
    .bind(input.category.trim())
    .bind(input.body.trim())
    .bind(author_name.trim())
    .execute(&mut *tx)
    .await?;
    tx.commit().await?;
    Ok(())
}

pub async fn like_safety_moment(pool: &PgPool, tenant_id: Uuid, id: Uuid) -> Result<()> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    sqlx::query(
        "UPDATE ohs_safety_moments SET likes_count = likes_count + 1 WHERE tenant_id = $1 AND id = $2",
    )
    .bind(tenant_id)
    .bind(id)
    .execute(&mut *tx)
    .await?;
    tx.commit().await?;
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn risk_matrix_scores_and_ratings() {
        assert_eq!(compute_risk_rating(1, 2), (2, "Low"));
        assert_eq!(compute_risk_rating(3, 3), (9, "Medium"));
        assert_eq!(compute_risk_rating(4, 3), (12, "High"));
        assert_eq!(compute_risk_rating(5, 4), (20, "Extreme"));
    }
}
