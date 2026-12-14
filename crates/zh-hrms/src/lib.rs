use anyhow::Result;
use chrono::{DateTime, NaiveDate, Utc};
use serde::{Deserialize, Serialize};
use sqlx::{PgPool, Row};
use std::env;
use uuid::Uuid;
use zh_db::set_rls_tenant;

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct EmployeeRecord {
    pub id: Uuid,
    pub badge_id: String,
    pub full_name: String,
    pub email: String,
    pub phone: String,
    pub position: String,
    pub division: String,
    pub site_name: String,
    pub roster_pattern: String,
    pub mcu_status: String,
    pub employment_status: String,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct RosterShiftRecord {
    pub id: Uuid,
    pub badge_id: String,
    pub employee_name: String,
    pub shift_date: String,
    pub shift_code: String,
    pub roster_cycle: String,
    pub location: String,
    pub notes: String,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct AttendanceLogRecord {
    pub id: Uuid,
    pub badge_id: String,
    pub employee_name: String,
    pub check_type: String,
    pub shift_code: String,
    pub location: String,
    pub face_verified: bool,
    pub face_confidence: f64,
    pub recorded_at: DateTime<Utc>,
}

#[derive(Debug, Deserialize)]
pub struct CreateEmployeeInput {
    pub badge_id: String,
    pub full_name: String,
    pub email: Option<String>,
    pub phone: Option<String>,
    pub position: String,
    pub division: String,
    pub site_name: String,
    pub roster_pattern: String,
    pub mcu_status: String,
}

#[derive(Debug, Deserialize)]
pub struct CreateRosterInput {
    pub badge_id: String,
    pub employee_name: String,
    pub shift_date: String,
    pub shift_code: String,
    pub roster_cycle: String,
    pub location: String,
    pub notes: Option<String>,
}

#[derive(Debug, Deserialize)]
pub struct CreateAttendanceInput {
    pub badge_id: String,
    pub employee_name: String,
    pub check_type: String,
    pub shift_code: String,
    pub location: String,
    pub face_verified: Option<String>,
    pub face_confidence: Option<f64>,
}

#[derive(Debug, Clone, Serialize)]
pub struct FaceBridgeStatus {
    pub configured: bool,
    pub service_url: String,
    pub mode: &'static str,
}

/// Inspect `FACE_SERVICE_URL` from `.env` (Python `face-service` HTTP bridge).
pub fn face_bridge_status() -> FaceBridgeStatus {
    let url = env::var("FACE_SERVICE_URL").unwrap_or_default();
    let configured = !url.trim().is_empty();
    FaceBridgeStatus {
        configured,
        service_url: if configured {
            url
        } else {
            "Not configured (set FACE_SERVICE_URL in .env)".into()
        },
        mode: if configured { "http-bridge" } else { "manual-fallback" },
    }
}

/// Compute 2:1 mining roster state (14 days ON / 7 days OFF) for a 0-based cycle day.
pub fn roster_2_1_status(day_index: u32) -> &'static str {
    if (day_index % 21) < 14 {
        "Roster On"
    } else {
        "Roster Off"
    }
}

pub async fn list_employees(pool: &PgPool, tenant_id: Uuid) -> Result<Vec<EmployeeRecord>> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    let rows = sqlx::query(
        r#"
        SELECT id, badge_id, full_name, email, phone, position, division, site_name,
               roster_pattern, mcu_status, employment_status
        FROM hrms_employees
        WHERE tenant_id = $1
        ORDER BY full_name ASC
        LIMIT 300
        "#,
    )
    .bind(tenant_id)
    .fetch_all(&mut *tx)
    .await?;
    tx.commit().await?;

    let mut out = Vec::with_capacity(rows.len());
    for r in rows {
        out.push(EmployeeRecord {
            id: r.try_get("id")?,
            badge_id: r.try_get("badge_id")?,
            full_name: r.try_get("full_name")?,
            email: r.try_get("email")?,
            phone: r.try_get("phone")?,
            position: r.try_get("position")?,
            division: r.try_get("division")?,
            site_name: r.try_get("site_name")?,
            roster_pattern: r.try_get("roster_pattern")?,
            mcu_status: r.try_get("mcu_status")?,
            employment_status: r.try_get("employment_status")?,
        });
    }
    Ok(out)
}

pub async fn insert_employee(
    pool: &PgPool,
    tenant_id: Uuid,
    input: &CreateEmployeeInput,
) -> Result<()> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    sqlx::query(
        r#"
        INSERT INTO hrms_employees (
            tenant_id, badge_id, full_name, email, phone, position, division,
            site_name, roster_pattern, mcu_status
        )
        VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10)
        ON CONFLICT (tenant_id, badge_id) DO UPDATE SET
            full_name = EXCLUDED.full_name,
            position = EXCLUDED.position,
            division = EXCLUDED.division,
            site_name = EXCLUDED.site_name,
            roster_pattern = EXCLUDED.roster_pattern,
            mcu_status = EXCLUDED.mcu_status
        "#,
    )
    .bind(tenant_id)
    .bind(input.badge_id.trim())
    .bind(input.full_name.trim())
    .bind(input.email.as_deref().unwrap_or("").trim())
    .bind(input.phone.as_deref().unwrap_or("").trim())
    .bind(input.position.trim())
    .bind(input.division.trim())
    .bind(input.site_name.trim())
    .bind(input.roster_pattern.trim())
    .bind(input.mcu_status.trim())
    .execute(&mut *tx)
    .await?;
    tx.commit().await?;
    Ok(())
}

pub async fn list_roster_shifts(pool: &PgPool, tenant_id: Uuid) -> Result<Vec<RosterShiftRecord>> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    let rows = sqlx::query(
        r#"
        SELECT id, badge_id, employee_name, shift_date, shift_code, roster_cycle, location, notes
        FROM hrms_roster_shifts
        WHERE tenant_id = $1
        ORDER BY shift_date DESC, created_at DESC
        LIMIT 200
        "#,
    )
    .bind(tenant_id)
    .fetch_all(&mut *tx)
    .await?;
    tx.commit().await?;

    let mut out = Vec::with_capacity(rows.len());
    for r in rows {
        let d: NaiveDate = r.try_get("shift_date")?;
        out.push(RosterShiftRecord {
            id: r.try_get("id")?,
            badge_id: r.try_get("badge_id")?,
            employee_name: r.try_get("employee_name")?,
            shift_date: d.format("%Y-%m-%d").to_string(),
            shift_code: r.try_get("shift_code")?,
            roster_cycle: r.try_get("roster_cycle")?,
            location: r.try_get("location")?,
            notes: r.try_get("notes")?,
        });
    }
    Ok(out)
}

pub async fn insert_roster_shift(
    pool: &PgPool,
    tenant_id: Uuid,
    input: &CreateRosterInput,
) -> Result<()> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    let d = NaiveDate::parse_from_str(input.shift_date.trim(), "%Y-%m-%d")
        .unwrap_or_else(|_| Utc::now().date_naive());
    sqlx::query(
        r#"
        INSERT INTO hrms_roster_shifts (
            tenant_id, badge_id, employee_name, shift_date, shift_code, roster_cycle, location, notes
        )
        VALUES ($1, $2, $3, $4, $5, $6, $7, $8)
        "#,
    )
    .bind(tenant_id)
    .bind(input.badge_id.trim())
    .bind(input.employee_name.trim())
    .bind(d)
    .bind(input.shift_code.trim())
    .bind(input.roster_cycle.trim())
    .bind(input.location.trim())
    .bind(input.notes.as_deref().unwrap_or("").trim())
    .execute(&mut *tx)
    .await?;
    tx.commit().await?;
    Ok(())
}

pub async fn list_attendance_logs(
    pool: &PgPool,
    tenant_id: Uuid,
) -> Result<Vec<AttendanceLogRecord>> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    let rows = sqlx::query(
        r#"
        SELECT id, badge_id, employee_name, check_type, shift_code, location,
               face_verified, face_confidence, recorded_at
        FROM hrms_attendance_logs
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
        out.push(AttendanceLogRecord {
            id: r.try_get("id")?,
            badge_id: r.try_get("badge_id")?,
            employee_name: r.try_get("employee_name")?,
            check_type: r.try_get("check_type")?,
            shift_code: r.try_get("shift_code")?,
            location: r.try_get("location")?,
            face_verified: r.try_get("face_verified")?,
            face_confidence: r.try_get("face_confidence")?,
            recorded_at: r.try_get("recorded_at")?,
        });
    }
    Ok(out)
}

pub async fn insert_attendance_log(
    pool: &PgPool,
    tenant_id: Uuid,
    input: &CreateAttendanceInput,
) -> Result<()> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    let verified = input.face_verified.is_some();
    let confidence = input.face_confidence.unwrap_or(if verified { 0.96 } else { 0.0 });
    sqlx::query(
        r#"
        INSERT INTO hrms_attendance_logs (
            tenant_id, badge_id, employee_name, check_type, shift_code, location,
            face_verified, face_confidence
        )
        VALUES ($1, $2, $3, $4, $5, $6, $7, $8)
        "#,
    )
    .bind(tenant_id)
    .bind(input.badge_id.trim())
    .bind(input.employee_name.trim())
    .bind(input.check_type.trim())
    .bind(input.shift_code.trim())
    .bind(input.location.trim())
    .bind(verified)
    .bind(confidence)
    .execute(&mut *tx)
    .await?;
    tx.commit().await?;
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn roster_2_1_cycle_follows_14_on_7_off() {
        assert_eq!(roster_2_1_status(0), "Roster On");
        assert_eq!(roster_2_1_status(13), "Roster On");
        assert_eq!(roster_2_1_status(14), "Roster Off");
        assert_eq!(roster_2_1_status(20), "Roster Off");
        assert_eq!(roster_2_1_status(21), "Roster On");
    }
}
