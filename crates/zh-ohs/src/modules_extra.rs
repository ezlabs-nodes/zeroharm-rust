use anyhow::Result;
use chrono::{DateTime, NaiveDate, Utc};
use serde::{Deserialize, Serialize};
use sqlx::{PgPool, Row};
use uuid::Uuid;
use zh_db::set_rls_tenant;

use crate::csv_cell;

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct CalendarTaskRecord {
    pub id: Uuid,
    pub title: String,
    pub category: String,
    pub due_date: String,
    pub pic_name: String,
    pub is_done: bool,
    pub notes: String,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct TrainingRecord {
    pub id: Uuid,
    pub badge_id: String,
    pub employee_name: String,
    pub position: String,
    pub course_name: String,
    pub certificate_no: String,
    pub issued_date: String,
    pub expires_date: String,
    pub status: String, // Valid | Expiring Soon | Expired
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct KpiIndicatorRecord {
    pub id: Uuid,
    pub period_ym: String,
    pub indicator_type: String, // Leading | Lagging
    pub parameter_name: String,
    pub target_value: f64,
    pub actual_value: f64,
    pub unit: String,
    pub notes: String,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct NotificationRecord {
    pub id: Uuid,
    pub title: String,
    pub message: String,
    pub severity: String, // Info | Warning | Critical
    pub is_read: bool,
    pub created_at: DateTime<Utc>,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct UserDirectoryRecord {
    pub id: Uuid,
    pub username: String,
    pub full_name: String,
    pub email: String,
    pub global_role: String,
    pub status: String,
    pub two_factor_enabled: bool,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct CopilotLogRecord {
    pub id: Uuid,
    pub actor_name: String,
    pub prompt: String,
    pub response_summary: String,
    pub created_at: DateTime<Utc>,
}

#[derive(Debug, Deserialize)]
pub struct CreateCalendarTaskInput {
    pub title: String,
    pub category: String,
    pub due_date: String,
    pub pic_name: String,
    pub notes: Option<String>,
}

#[derive(Debug, Deserialize)]
pub struct CreateTrainingInput {
    pub badge_id: String,
    pub employee_name: String,
    pub position: Option<String>,
    pub course_name: String,
    pub certificate_no: Option<String>,
    pub issued_date: String,
    pub expires_date: Option<String>,
}

#[derive(Debug, Deserialize)]
pub struct CreateKpiIndicatorInput {
    pub period_ym: String,
    pub indicator_type: String,
    pub parameter_name: String,
    pub target_value: f64,
    pub actual_value: f64,
    pub unit: Option<String>,
    pub notes: Option<String>,
}

#[derive(Debug, Deserialize)]
pub struct CreateNotificationInput {
    pub title: String,
    pub message: String,
    pub severity: String,
}

#[derive(Debug, Deserialize)]
pub struct CreateUserInput {
    pub full_name: String,
    pub email: String,
    pub global_role: String,
    pub initial_password: String,
}

#[derive(Debug, Deserialize)]
pub struct CopilotQueryInput {
    pub prompt: String,
}

/// Evaluate certificate validity status against today's date (30-day renewal window).
pub fn evaluate_training_status(expires_date: Option<NaiveDate>, today: NaiveDate) -> &'static str {
    let Some(exp) = expires_date else {
        return "Valid";
    };
    let days = (exp - today).num_days();
    if days < 0 {
        "Expired"
    } else if days <= 30 {
        "Expiring Soon"
    } else {
        "Valid"
    }
}

pub fn export_training_csv(records: &[TrainingRecord]) -> String {
    let mut out = String::from(
        "badge_id,employee_name,position,course_name,certificate_no,issued_date,expires_date,status\n",
    );
    for r in records {
        out.push_str(&format!(
            "{},{},{},{},{},{},{},{}\n",
            csv_cell(&r.badge_id),
            csv_cell(&r.employee_name),
            csv_cell(&r.position),
            csv_cell(&r.course_name),
            csv_cell(&r.certificate_no),
            csv_cell(&r.issued_date),
            csv_cell(&r.expires_date),
            csv_cell(&r.status),
        ));
    }
    out
}

pub async fn list_calendar_tasks(pool: &PgPool, tenant_id: Uuid) -> Result<Vec<CalendarTaskRecord>> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    let rows = sqlx::query(
        r#"
        SELECT id, title, category, due_date, pic_name, is_done, notes
        FROM ohs_calendar_tasks
        WHERE tenant_id = $1
        ORDER BY due_date ASC, created_at DESC
        LIMIT 200
        "#,
    )
    .bind(tenant_id)
    .fetch_all(&mut *tx)
    .await?;
    tx.commit().await?;

    let mut out = Vec::with_capacity(rows.len());
    for r in rows {
        let d: NaiveDate = r.try_get("due_date")?;
        out.push(CalendarTaskRecord {
            id: r.try_get("id")?,
            title: r.try_get("title")?,
            category: r.try_get("category")?,
            due_date: d.format("%Y-%m-%d").to_string(),
            pic_name: r.try_get("pic_name")?,
            is_done: r.try_get("is_done")?,
            notes: r.try_get("notes")?,
        });
    }
    Ok(out)
}

pub async fn insert_calendar_task(
    pool: &PgPool,
    tenant_id: Uuid,
    input: &CreateCalendarTaskInput,
) -> Result<()> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    let due = NaiveDate::parse_from_str(input.due_date.trim(), "%Y-%m-%d")
        .unwrap_or_else(|_| Utc::now().date_naive());
    sqlx::query(
        r#"
        INSERT INTO ohs_calendar_tasks (tenant_id, title, category, due_date, pic_name, notes)
        VALUES ($1, $2, $3, $4, $5, $6)
        "#,
    )
    .bind(tenant_id)
    .bind(input.title.trim())
    .bind(input.category.trim())
    .bind(due)
    .bind(input.pic_name.trim())
    .bind(input.notes.as_deref().unwrap_or("").trim())
    .execute(&mut *tx)
    .await?;
    tx.commit().await?;
    Ok(())
}

pub async fn toggle_calendar_task(pool: &PgPool, tenant_id: Uuid, id: Uuid) -> Result<()> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    sqlx::query(
        "UPDATE ohs_calendar_tasks SET is_done = NOT is_done WHERE tenant_id = $1 AND id = $2",
    )
    .bind(tenant_id)
    .bind(id)
    .execute(&mut *tx)
    .await?;
    tx.commit().await?;
    Ok(())
}

pub async fn list_training_records(pool: &PgPool, tenant_id: Uuid) -> Result<Vec<TrainingRecord>> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    let rows = sqlx::query(
        r#"
        SELECT id, badge_id, employee_name, position, course_name, certificate_no,
               issued_date, expires_date, status
        FROM ohs_training_records
        WHERE tenant_id = $1
        ORDER BY created_at DESC
        LIMIT 300
        "#,
    )
    .bind(tenant_id)
    .fetch_all(&mut *tx)
    .await?;
    tx.commit().await?;

    let mut out = Vec::with_capacity(rows.len());
    for r in rows {
        let issued: NaiveDate = r.try_get("issued_date")?;
        let expires: Option<NaiveDate> = r.try_get("expires_date")?;
        out.push(TrainingRecord {
            id: r.try_get("id")?,
            badge_id: r.try_get("badge_id")?,
            employee_name: r.try_get("employee_name")?,
            position: r.try_get("position")?,
            course_name: r.try_get("course_name")?,
            certificate_no: r.try_get("certificate_no")?,
            issued_date: issued.format("%Y-%m-%d").to_string(),
            expires_date: expires
                .map(|d| d.format("%Y-%m-%d").to_string())
                .unwrap_or_else(|| "No Expiry".into()),
            status: r.try_get("status")?,
        });
    }
    Ok(out)
}

pub async fn insert_training_record(
    pool: &PgPool,
    tenant_id: Uuid,
    input: &CreateTrainingInput,
) -> Result<()> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    let today = Utc::now().date_naive();
    let issued = NaiveDate::parse_from_str(input.issued_date.trim(), "%Y-%m-%d").unwrap_or(today);
    let expires = input
        .expires_date
        .as_deref()
        .and_then(|s| NaiveDate::parse_from_str(s.trim(), "%Y-%m-%d").ok());
    let status = evaluate_training_status(expires, today);

    sqlx::query(
        r#"
        INSERT INTO ohs_training_records (
            tenant_id, badge_id, employee_name, position, course_name, certificate_no,
            issued_date, expires_date, status
        )
        VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9)
        "#,
    )
    .bind(tenant_id)
    .bind(input.badge_id.trim())
    .bind(input.employee_name.trim())
    .bind(input.position.as_deref().unwrap_or("").trim())
    .bind(input.course_name.trim())
    .bind(input.certificate_no.as_deref().unwrap_or("").trim())
    .bind(issued)
    .bind(expires)
    .bind(status)
    .execute(&mut *tx)
    .await?;
    tx.commit().await?;
    Ok(())
}

pub async fn list_kpi_indicators(pool: &PgPool, tenant_id: Uuid) -> Result<Vec<KpiIndicatorRecord>> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    let rows = sqlx::query(
        r#"
        SELECT id, period_ym, indicator_type, parameter_name, target_value, actual_value, unit, notes
        FROM ohs_kpi_indicators
        WHERE tenant_id = $1
        ORDER BY period_ym DESC, indicator_type ASC, parameter_name ASC
        LIMIT 200
        "#,
    )
    .bind(tenant_id)
    .fetch_all(&mut *tx)
    .await?;
    tx.commit().await?;

    let mut out = Vec::with_capacity(rows.len());
    for r in rows {
        out.push(KpiIndicatorRecord {
            id: r.try_get("id")?,
            period_ym: r.try_get("period_ym")?,
            indicator_type: r.try_get("indicator_type")?,
            parameter_name: r.try_get("parameter_name")?,
            target_value: r.try_get("target_value")?,
            actual_value: r.try_get("actual_value")?,
            unit: r.try_get("unit")?,
            notes: r.try_get("notes")?,
        });
    }
    Ok(out)
}

pub async fn insert_kpi_indicator(
    pool: &PgPool,
    tenant_id: Uuid,
    input: &CreateKpiIndicatorInput,
) -> Result<()> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    sqlx::query(
        r#"
        INSERT INTO ohs_kpi_indicators (
            tenant_id, period_ym, indicator_type, parameter_name, target_value, actual_value, unit, notes
        )
        VALUES ($1, $2, $3, $4, $5, $6, $7, $8)
        "#,
    )
    .bind(tenant_id)
    .bind(input.period_ym.trim())
    .bind(input.indicator_type.trim())
    .bind(input.parameter_name.trim())
    .bind(input.target_value)
    .bind(input.actual_value)
    .bind(input.unit.as_deref().unwrap_or("Count").trim())
    .bind(input.notes.as_deref().unwrap_or("").trim())
    .execute(&mut *tx)
    .await?;
    tx.commit().await?;
    Ok(())
}

pub async fn list_notifications(pool: &PgPool, tenant_id: Uuid) -> Result<Vec<NotificationRecord>> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    let rows = sqlx::query(
        r#"
        SELECT id, title, message, severity, is_read, created_at
        FROM ohs_notifications
        WHERE tenant_id = $1
        ORDER BY is_read ASC, created_at DESC
        LIMIT 100
        "#,
    )
    .bind(tenant_id)
    .fetch_all(&mut *tx)
    .await?;
    tx.commit().await?;

    let mut out = Vec::with_capacity(rows.len());
    for r in rows {
        out.push(NotificationRecord {
            id: r.try_get("id")?,
            title: r.try_get("title")?,
            message: r.try_get("message")?,
            severity: r.try_get("severity")?,
            is_read: r.try_get("is_read")?,
            created_at: r.try_get("created_at")?,
        });
    }
    Ok(out)
}

pub async fn insert_notification(
    pool: &PgPool,
    tenant_id: Uuid,
    input: &CreateNotificationInput,
) -> Result<()> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    sqlx::query(
        r#"
        INSERT INTO ohs_notifications (tenant_id, title, message, severity)
        VALUES ($1, $2, $3, $4)
        "#,
    )
    .bind(tenant_id)
    .bind(input.title.trim())
    .bind(input.message.trim())
    .bind(input.severity.trim())
    .execute(&mut *tx)
    .await?;
    tx.commit().await?;
    Ok(())
}

pub async fn mark_all_notifications_read(pool: &PgPool, tenant_id: Uuid) -> Result<()> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    sqlx::query("UPDATE ohs_notifications SET is_read = TRUE WHERE tenant_id = $1")
        .bind(tenant_id)
        .execute(&mut *tx)
        .await?;
    tx.commit().await?;
    Ok(())
}

pub async fn list_tenant_users(pool: &PgPool, tenant_id: Uuid) -> Result<Vec<UserDirectoryRecord>> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    let rows = sqlx::query(
        r#"
        SELECT id, username, full_name, email, global_role, status, two_factor_enabled
        FROM sso_users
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
        out.push(UserDirectoryRecord {
            id: r.try_get("id")?,
            username: r.try_get("username")?,
            full_name: r.try_get("full_name")?,
            email: r.try_get("email")?,
            global_role: r.try_get("global_role")?,
            status: r.try_get("status")?,
            two_factor_enabled: r.try_get("two_factor_enabled")?,
        });
    }
    Ok(out)
}

pub async fn create_tenant_user(
    pool: &PgPool,
    tenant_id: Uuid,
    full_name: &str,
    email: &str,
    global_role: &str,
    password_hash: &str,
) -> Result<()> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    let email_norm = email.trim().to_ascii_lowercase();
    let username = email_norm.split('@').next().unwrap_or("user");
    sqlx::query(
        r#"
        INSERT INTO sso_users (tenant_id, username, full_name, email, password_hash, global_role, status)
        VALUES ($1, $2, $3, $4, $5, $6, 'active')
        ON CONFLICT (tenant_id, email) DO NOTHING
        "#,
    )
    .bind(tenant_id)
    .bind(username)
    .bind(full_name.trim())
    .bind(&email_norm)
    .bind(password_hash)
    .bind(global_role.trim())
    .execute(&mut *tx)
    .await?;
    tx.commit().await?;
    Ok(())
}

pub async fn list_copilot_logs(pool: &PgPool, tenant_id: Uuid) -> Result<Vec<CopilotLogRecord>> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    let rows = sqlx::query(
        r#"
        SELECT id, actor_name, prompt, response_summary, created_at
        FROM ohs_ai_copilot_logs
        WHERE tenant_id = $1
        ORDER BY created_at DESC
        LIMIT 50
        "#,
    )
    .bind(tenant_id)
    .fetch_all(&mut *tx)
    .await?;
    tx.commit().await?;

    let mut out = Vec::with_capacity(rows.len());
    for r in rows {
        out.push(CopilotLogRecord {
            id: r.try_get("id")?,
            actor_name: r.try_get("actor_name")?,
            prompt: r.try_get("prompt")?,
            response_summary: r.try_get("response_summary")?,
            created_at: r.try_get("created_at")?,
        });
    }
    Ok(out)
}

pub async fn insert_copilot_log(
    pool: &PgPool,
    tenant_id: Uuid,
    actor_name: &str,
    prompt: &str,
    response_summary: &str,
) -> Result<()> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    sqlx::query(
        r#"
        INSERT INTO ohs_ai_copilot_logs (tenant_id, actor_name, prompt, response_summary)
        VALUES ($1, $2, $3, $4)
        "#,
    )
    .bind(tenant_id)
    .bind(actor_name.trim())
    .bind(prompt.trim())
    .bind(response_summary.trim())
    .execute(&mut *tx)
    .await?;
    tx.commit().await?;
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn training_status_evaluates_expiry_windows() {
        let today = NaiveDate::from_ymd_opt(2026, 12, 14).unwrap();
        assert_eq!(evaluate_training_status(None, today), "Valid");
        assert_eq!(
            evaluate_training_status(NaiveDate::from_ymd_opt(2027, 6, 1), today),
            "Valid"
        );
        assert_eq!(
            evaluate_training_status(NaiveDate::from_ymd_opt(2026, 12, 25), today),
            "Expiring Soon"
        );
        assert_eq!(
            evaluate_training_status(NaiveDate::from_ymd_opt(2026, 12, 1), today),
            "Expired"
        );
    }
}
