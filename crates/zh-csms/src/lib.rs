use anyhow::Result;
use chrono::{DateTime, Duration, NaiveDate, Utc};
use serde::{Deserialize, Serialize};
use sqlx::{PgPool, Row};
use std::env;
use uuid::Uuid;
use zh_db::set_rls_tenant;

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct ContractorRecord {
    pub id: Uuid,
    pub contractor_code: String,
    pub company_name: String,
    pub pic_name: String,
    pub pic_email: String,
    pub work_scope: String,
    pub pq_score: u8,
    pub risk_tier: String,
    pub status: String, // Qualified | Conditional | Rejected
    pub created_at: DateTime<Utc>,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct CsmsCertificateRecord {
    pub id: Uuid,
    pub certificate_no: String,
    pub company_name: String,
    pub work_scope: String,
    pub pq_grade: String,
    pub issued_date: String,
    pub expires_date: String,
    pub status: String,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct SafetyPlanRecord {
    pub id: Uuid,
    pub company_name: String,
    pub plan_title: String,
    pub review_status: String,
    pub reviewer_name: String,
    pub notes: String,
}

#[derive(Debug, Deserialize)]
pub struct CreateContractorInput {
    pub company_name: String,
    pub pic_name: String,
    pub pic_email: Option<String>,
    pub work_scope: String,
    pub pq_score: u8,
    pub risk_tier: String,
}

#[derive(Debug, Deserialize)]
pub struct CreateCertificateInput {
    pub company_name: String,
    pub work_scope: String,
    pub pq_grade: String,
    pub valid_days: Option<i64>,
}

#[derive(Debug, Deserialize)]
pub struct CreateSafetyPlanInput {
    pub company_name: String,
    pub plan_title: String,
    pub review_status: String,
    pub notes: Option<String>,
}

#[derive(Debug, Clone, Serialize)]
pub struct MlBridgeStatus {
    pub configured: bool,
    pub service_url: String,
    pub mode: &'static str,
}

/// Evaluate CSMS Pre-Qualification score (0..100) into grade & qualification status.
pub fn evaluate_pq_score(score: u8) -> (&'static str, &'static str) {
    let clamped = score.min(100);
    if clamped >= 80 {
        ("A", "Qualified")
    } else if clamped >= 60 {
        ("B", "Conditional")
    } else {
        ("C", "Rejected")
    }
}

/// Inspect `CSMS_ML_SERVICE_URL` from `.env` (Python `csms_ml_service.py` bridge).
pub fn ml_bridge_status() -> MlBridgeStatus {
    let url = env::var("CSMS_ML_SERVICE_URL").unwrap_or_default();
    let configured = !url.trim().is_empty();
    MlBridgeStatus {
        configured,
        service_url: if configured {
            url
        } else {
            "Not configured (set CSMS_ML_SERVICE_URL in .env)".into()
        },
        mode: if configured {
            "ml-http-bridge"
        } else {
            "deterministic-pq-matrix"
        },
    }
}

pub async fn list_contractors(pool: &PgPool, tenant_id: Uuid) -> Result<Vec<ContractorRecord>> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    let rows = sqlx::query(
        r#"
        SELECT id, contractor_code, company_name, pic_name, pic_email, work_scope,
               pq_score, risk_tier, status, created_at
        FROM csms_contractors
        WHERE tenant_id = $1
        ORDER BY pq_score DESC, created_at DESC
        LIMIT 200
        "#,
    )
    .bind(tenant_id)
    .fetch_all(&mut *tx)
    .await?;
    tx.commit().await?;

    let mut out = Vec::with_capacity(rows.len());
    for r in rows {
        out.push(ContractorRecord {
            id: r.try_get("id")?,
            contractor_code: r.try_get("contractor_code")?,
            company_name: r.try_get("company_name")?,
            pic_name: r.try_get("pic_name")?,
            pic_email: r.try_get("pic_email")?,
            work_scope: r.try_get("work_scope")?,
            pq_score: r.try_get::<i16, _>("pq_score")?.clamp(0, 100) as u8,
            risk_tier: r.try_get("risk_tier")?,
            status: r.try_get("status")?,
            created_at: r.try_get("created_at")?,
        });
    }
    Ok(out)
}

pub async fn insert_contractor(
    pool: &PgPool,
    tenant_id: Uuid,
    input: &CreateContractorInput,
) -> Result<()> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    let count: i64 =
        sqlx::query_scalar("SELECT COUNT(*) FROM csms_contractors WHERE tenant_id = $1")
            .bind(tenant_id)
            .fetch_one(&mut *tx)
            .await?;
    let code = format!("CTR-2026-{:04}", count + 1);
    let score = input.pq_score.min(100);
    let (_, status) = evaluate_pq_score(score);

    sqlx::query(
        r#"
        INSERT INTO csms_contractors (
            tenant_id, contractor_code, company_name, pic_name, pic_email,
            work_scope, pq_score, risk_tier, status
        )
        VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9)
        "#,
    )
    .bind(tenant_id)
    .bind(&code)
    .bind(input.company_name.trim())
    .bind(input.pic_name.trim())
    .bind(input.pic_email.as_deref().unwrap_or("").trim())
    .bind(input.work_scope.trim())
    .bind(score as i16)
    .bind(input.risk_tier.trim())
    .bind(status)
    .execute(&mut *tx)
    .await?;
    tx.commit().await?;
    Ok(())
}

pub async fn list_certificates(
    pool: &PgPool,
    tenant_id: Uuid,
) -> Result<Vec<CsmsCertificateRecord>> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    let rows = sqlx::query(
        r#"
        SELECT id, certificate_no, company_name, work_scope, pq_grade, issued_date, expires_date, status
        FROM csms_certificates
        WHERE tenant_id = $1
        ORDER BY created_at DESC
        LIMIT 200
        "#,
    )
    .bind(tenant_id)
    .fetch_all(&mut *tx)
    .await?;
    tx.commit().await?;

    let mut out = Vec::with_capacity(rows.len());
    for r in rows {
        let issued: NaiveDate = r.try_get("issued_date")?;
        let expires: NaiveDate = r.try_get("expires_date")?;
        out.push(CsmsCertificateRecord {
            id: r.try_get("id")?,
            certificate_no: r.try_get("certificate_no")?,
            company_name: r.try_get("company_name")?,
            work_scope: r.try_get("work_scope")?,
            pq_grade: r.try_get("pq_grade")?,
            issued_date: issued.format("%Y-%m-%d").to_string(),
            expires_date: expires.format("%Y-%m-%d").to_string(),
            status: r.try_get("status")?,
        });
    }
    Ok(out)
}

pub async fn insert_certificate(
    pool: &PgPool,
    tenant_id: Uuid,
    input: &CreateCertificateInput,
) -> Result<()> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    let count: i64 =
        sqlx::query_scalar("SELECT COUNT(*) FROM csms_certificates WHERE tenant_id = $1")
            .bind(tenant_id)
            .fetch_one(&mut *tx)
            .await?;
    let cert_no = format!("CERT-CSMS-2026-{:04}", count + 1);
    let today = Utc::now().date_naive();
    let days = input.valid_days.unwrap_or(365).clamp(30, 1095);
    let expires = today + Duration::days(days);

    sqlx::query(
        r#"
        INSERT INTO csms_certificates (
            tenant_id, certificate_no, company_name, work_scope, pq_grade,
            issued_date, expires_date, status
        )
        VALUES ($1, $2, $3, $4, $5, $6, $7, 'Valid')
        "#,
    )
    .bind(tenant_id)
    .bind(&cert_no)
    .bind(input.company_name.trim())
    .bind(input.work_scope.trim())
    .bind(input.pq_grade.trim())
    .bind(today)
    .bind(expires)
    .execute(&mut *tx)
    .await?;
    tx.commit().await?;
    Ok(())
}

pub async fn list_safety_plans(pool: &PgPool, tenant_id: Uuid) -> Result<Vec<SafetyPlanRecord>> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    let rows = sqlx::query(
        r#"
        SELECT id, company_name, plan_title, review_status, reviewer_name, notes
        FROM csms_safety_plans
        WHERE tenant_id = $1
        ORDER BY created_at DESC
        LIMIT 200
        "#,
    )
    .bind(tenant_id)
    .fetch_all(&mut *tx)
    .await?;
    tx.commit().await?;

    let mut out = Vec::with_capacity(rows.len());
    for r in rows {
        out.push(SafetyPlanRecord {
            id: r.try_get("id")?,
            company_name: r.try_get("company_name")?,
            plan_title: r.try_get("plan_title")?,
            review_status: r.try_get("review_status")?,
            reviewer_name: r.try_get("reviewer_name")?,
            notes: r.try_get("notes")?,
        });
    }
    Ok(out)
}

pub async fn insert_safety_plan(
    pool: &PgPool,
    tenant_id: Uuid,
    reviewer_name: &str,
    input: &CreateSafetyPlanInput,
) -> Result<()> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    sqlx::query(
        r#"
        INSERT INTO csms_safety_plans (
            tenant_id, company_name, plan_title, review_status, reviewer_name, notes
        )
        VALUES ($1, $2, $3, $4, $5, $6)
        "#,
    )
    .bind(tenant_id)
    .bind(input.company_name.trim())
    .bind(input.plan_title.trim())
    .bind(input.review_status.trim())
    .bind(reviewer_name.trim())
    .bind(input.notes.as_deref().unwrap_or("").trim())
    .execute(&mut *tx)
    .await?;
    tx.commit().await?;
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn pq_scoring_assigns_expected_grade_and_status() {
        assert_eq!(evaluate_pq_score(92), ("A", "Qualified"));
        assert_eq!(evaluate_pq_score(70), ("B", "Conditional"));
        assert_eq!(evaluate_pq_score(45), ("C", "Rejected"));
    }
}
