use anyhow::Result;
use chrono::NaiveDate;
use serde::{Deserialize, Serialize};
use sqlx::{PgPool, Row};
use uuid::Uuid;
use zh_db::set_rls_tenant;

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct IsoAuditRecord {
    pub id: Uuid,
    pub audit_code: String,
    pub standard_name: String,
    pub area_audited: String,
    pub lead_auditor: String,
    pub finding_type: String,
    pub summary: String,
    pub status: String,
    pub audit_date: String,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct IsoDocumentRecord {
    pub id: Uuid,
    pub doc_number: String,
    pub title: String,
    pub doc_type: String,
    pub revision: String,
    pub owner_dept: String,
    pub status: String,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct ItTicketRecord {
    pub id: Uuid,
    pub ticket_code: String,
    pub requester_name: String,
    pub category: String,
    pub priority: String,
    pub subject: String,
    pub status: String,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct ProjectRecord {
    pub id: Uuid,
    pub project_code: String,
    pub project_name: String,
    pub site_location: String,
    pub project_manager: String,
    pub progress_pct: u8,
    pub health_status: String,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct FleetLogRecord {
    pub id: Uuid,
    pub unit_code: String,
    pub vehicle_type: String,
    pub driver_name: String,
    pub route_or_site: String,
    pub odometer_km: i32,
    pub readiness_status: String,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct WarehouseItemRecord {
    pub id: Uuid,
    pub sku_code: String,
    pub item_name: String,
    pub category: String,
    pub stock_qty: i32,
    pub min_stock_qty: i32,
    pub unit: String,
    pub warehouse_location: String,
    pub low_stock: bool,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct LmsCourseRecord {
    pub id: Uuid,
    pub course_code: String,
    pub title: String,
    pub category: String,
    pub duration_minutes: i32,
    pub pass_score: u8,
    pub enrolled_count: i32,
    pub status: String,
}

#[derive(Debug, Deserialize)]
pub struct CreateAuditInput {
    pub standard_name: String,
    pub area_audited: String,
    pub finding_type: String,
    pub summary: String,
}

#[derive(Debug, Deserialize)]
pub struct CreateDocumentInput {
    pub doc_number: String,
    pub title: String,
    pub doc_type: String,
    pub revision: String,
    pub owner_dept: String,
    pub status: String,
}

#[derive(Debug, Deserialize)]
pub struct CreateTicketInput {
    pub category: String,
    pub priority: String,
    pub subject: String,
}

#[derive(Debug, Deserialize)]
pub struct CreateProjectInput {
    pub project_code: String,
    pub project_name: String,
    pub site_location: String,
    pub project_manager: String,
    pub progress_pct: u8,
    pub health_status: String,
}

#[derive(Debug, Deserialize)]
pub struct CreateFleetInput {
    pub unit_code: String,
    pub vehicle_type: String,
    pub driver_name: String,
    pub route_or_site: String,
    pub odometer_km: i32,
    pub readiness_status: String,
}

#[derive(Debug, Deserialize)]
pub struct CreateWarehouseItemInput {
    pub sku_code: String,
    pub item_name: String,
    pub category: String,
    pub stock_qty: i32,
    pub min_stock_qty: i32,
    pub unit: String,
    pub warehouse_location: String,
}

#[derive(Debug, Deserialize)]
pub struct CreateLmsCourseInput {
    pub course_code: String,
    pub title: String,
    pub category: String,
    pub duration_minutes: i32,
    pub pass_score: u8,
}

pub fn is_low_stock(stock_qty: i32, min_stock_qty: i32) -> bool {
    stock_qty <= min_stock_qty
}

pub async fn list_audits(pool: &PgPool, tenant_id: Uuid) -> Result<Vec<IsoAuditRecord>> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    let rows = sqlx::query(
        "SELECT id, audit_code, standard_name, area_audited, lead_auditor, finding_type, summary, status, audit_date FROM ops_iso_audits WHERE tenant_id = $1 ORDER BY created_at DESC LIMIT 200",
    )
    .bind(tenant_id)
    .fetch_all(&mut *tx)
    .await?;
    tx.commit().await?;
    let mut out = Vec::with_capacity(rows.len());
    for r in rows {
        let d: NaiveDate = r.try_get("audit_date")?;
        out.push(IsoAuditRecord {
            id: r.try_get("id")?,
            audit_code: r.try_get("audit_code")?,
            standard_name: r.try_get("standard_name")?,
            area_audited: r.try_get("area_audited")?,
            lead_auditor: r.try_get("lead_auditor")?,
            finding_type: r.try_get("finding_type")?,
            summary: r.try_get("summary")?,
            status: r.try_get("status")?,
            audit_date: d.format("%Y-%m-%d").to_string(),
        });
    }
    Ok(out)
}

pub async fn insert_audit(
    pool: &PgPool,
    tenant_id: Uuid,
    auditor: &str,
    input: &CreateAuditInput,
) -> Result<()> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    let count: i64 =
        sqlx::query_scalar("SELECT COUNT(*) FROM ops_iso_audits WHERE tenant_id = $1")
            .bind(tenant_id)
            .fetch_one(&mut *tx)
            .await?;
    let code = format!("AUD-2026-{:04}", count + 1);
    sqlx::query(
        "INSERT INTO ops_iso_audits (tenant_id, audit_code, standard_name, area_audited, lead_auditor, finding_type, summary) VALUES ($1, $2, $3, $4, $5, $6, $7)",
    )
    .bind(tenant_id)
    .bind(&code)
    .bind(input.standard_name.trim())
    .bind(input.area_audited.trim())
    .bind(auditor.trim())
    .bind(input.finding_type.trim())
    .bind(input.summary.trim())
    .execute(&mut *tx)
    .await?;
    tx.commit().await?;
    Ok(())
}

pub async fn list_documents(pool: &PgPool, tenant_id: Uuid) -> Result<Vec<IsoDocumentRecord>> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    let rows = sqlx::query(
        "SELECT id, doc_number, title, doc_type, revision, owner_dept, status FROM ops_documents WHERE tenant_id = $1 ORDER BY updated_at DESC LIMIT 200",
    )
    .bind(tenant_id)
    .fetch_all(&mut *tx)
    .await?;
    tx.commit().await?;
    let mut out = Vec::with_capacity(rows.len());
    for r in rows {
        out.push(IsoDocumentRecord {
            id: r.try_get("id")?,
            doc_number: r.try_get("doc_number")?,
            title: r.try_get("title")?,
            doc_type: r.try_get("doc_type")?,
            revision: r.try_get("revision")?,
            owner_dept: r.try_get("owner_dept")?,
            status: r.try_get("status")?,
        });
    }
    Ok(out)
}

pub async fn insert_document(
    pool: &PgPool,
    tenant_id: Uuid,
    input: &CreateDocumentInput,
) -> Result<()> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    sqlx::query(
        "INSERT INTO ops_documents (tenant_id, doc_number, title, doc_type, revision, owner_dept, status) VALUES ($1, $2, $3, $4, $5, $6, $7) ON CONFLICT (tenant_id, doc_number) DO UPDATE SET title = EXCLUDED.title, revision = EXCLUDED.revision, status = EXCLUDED.status, updated_at = NOW()",
    )
    .bind(tenant_id)
    .bind(input.doc_number.trim())
    .bind(input.title.trim())
    .bind(input.doc_type.trim())
    .bind(input.revision.trim())
    .bind(input.owner_dept.trim())
    .bind(input.status.trim())
    .execute(&mut *tx)
    .await?;
    tx.commit().await?;
    Ok(())
}

pub async fn list_tickets(pool: &PgPool, tenant_id: Uuid) -> Result<Vec<ItTicketRecord>> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    let rows = sqlx::query(
        "SELECT id, ticket_code, requester_name, category, priority, subject, status FROM ops_it_tickets WHERE tenant_id = $1 ORDER BY created_at DESC LIMIT 200",
    )
    .bind(tenant_id)
    .fetch_all(&mut *tx)
    .await?;
    tx.commit().await?;
    let mut out = Vec::with_capacity(rows.len());
    for r in rows {
        out.push(ItTicketRecord {
            id: r.try_get("id")?,
            ticket_code: r.try_get("ticket_code")?,
            requester_name: r.try_get("requester_name")?,
            category: r.try_get("category")?,
            priority: r.try_get("priority")?,
            subject: r.try_get("subject")?,
            status: r.try_get("status")?,
        });
    }
    Ok(out)
}

pub async fn insert_ticket(
    pool: &PgPool,
    tenant_id: Uuid,
    requester: &str,
    input: &CreateTicketInput,
) -> Result<()> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    let count: i64 =
        sqlx::query_scalar("SELECT COUNT(*) FROM ops_it_tickets WHERE tenant_id = $1")
            .bind(tenant_id)
            .fetch_one(&mut *tx)
            .await?;
    let code = format!("ITD-2026-{:04}", count + 1);
    sqlx::query(
        "INSERT INTO ops_it_tickets (tenant_id, ticket_code, requester_name, category, priority, subject) VALUES ($1, $2, $3, $4, $5, $6)",
    )
    .bind(tenant_id)
    .bind(&code)
    .bind(requester.trim())
    .bind(input.category.trim())
    .bind(input.priority.trim())
    .bind(input.subject.trim())
    .execute(&mut *tx)
    .await?;
    tx.commit().await?;
    Ok(())
}

pub async fn list_projects(pool: &PgPool, tenant_id: Uuid) -> Result<Vec<ProjectRecord>> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    let rows = sqlx::query(
        "SELECT id, project_code, project_name, site_location, project_manager, progress_pct, health_status FROM ops_projects WHERE tenant_id = $1 ORDER BY created_at DESC LIMIT 200",
    )
    .bind(tenant_id)
    .fetch_all(&mut *tx)
    .await?;
    tx.commit().await?;
    let mut out = Vec::with_capacity(rows.len());
    for r in rows {
        out.push(ProjectRecord {
            id: r.try_get("id")?,
            project_code: r.try_get("project_code")?,
            project_name: r.try_get("project_name")?,
            site_location: r.try_get("site_location")?,
            project_manager: r.try_get("project_manager")?,
            progress_pct: r.try_get::<i16, _>("progress_pct")?.clamp(0, 100) as u8,
            health_status: r.try_get("health_status")?,
        });
    }
    Ok(out)
}

pub async fn insert_project(
    pool: &PgPool,
    tenant_id: Uuid,
    input: &CreateProjectInput,
) -> Result<()> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    sqlx::query(
        "INSERT INTO ops_projects (tenant_id, project_code, project_name, site_location, project_manager, progress_pct, health_status) VALUES ($1, $2, $3, $4, $5, $6, $7) ON CONFLICT (tenant_id, project_code) DO UPDATE SET progress_pct = EXCLUDED.progress_pct, health_status = EXCLUDED.health_status",
    )
    .bind(tenant_id)
    .bind(input.project_code.trim())
    .bind(input.project_name.trim())
    .bind(input.site_location.trim())
    .bind(input.project_manager.trim())
    .bind(input.progress_pct.min(100) as i16)
    .bind(input.health_status.trim())
    .execute(&mut *tx)
    .await?;
    tx.commit().await?;
    Ok(())
}

pub async fn list_fleet_logs(pool: &PgPool, tenant_id: Uuid) -> Result<Vec<FleetLogRecord>> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    let rows = sqlx::query(
        "SELECT id, unit_code, vehicle_type, driver_name, route_or_site, odometer_km, readiness_status FROM ops_fleet_logs WHERE tenant_id = $1 ORDER BY recorded_at DESC LIMIT 200",
    )
    .bind(tenant_id)
    .fetch_all(&mut *tx)
    .await?;
    tx.commit().await?;
    let mut out = Vec::with_capacity(rows.len());
    for r in rows {
        out.push(FleetLogRecord {
            id: r.try_get("id")?,
            unit_code: r.try_get("unit_code")?,
            vehicle_type: r.try_get("vehicle_type")?,
            driver_name: r.try_get("driver_name")?,
            route_or_site: r.try_get("route_or_site")?,
            odometer_km: r.try_get("odometer_km")?,
            readiness_status: r.try_get("readiness_status")?,
        });
    }
    Ok(out)
}

pub async fn insert_fleet_log(
    pool: &PgPool,
    tenant_id: Uuid,
    input: &CreateFleetInput,
) -> Result<()> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    sqlx::query(
        "INSERT INTO ops_fleet_logs (tenant_id, unit_code, vehicle_type, driver_name, route_or_site, odometer_km, readiness_status) VALUES ($1, $2, $3, $4, $5, $6, $7)",
    )
    .bind(tenant_id)
    .bind(input.unit_code.trim())
    .bind(input.vehicle_type.trim())
    .bind(input.driver_name.trim())
    .bind(input.route_or_site.trim())
    .bind(input.odometer_km.max(0))
    .bind(input.readiness_status.trim())
    .execute(&mut *tx)
    .await?;
    tx.commit().await?;
    Ok(())
}

pub async fn list_warehouse_items(
    pool: &PgPool,
    tenant_id: Uuid,
) -> Result<Vec<WarehouseItemRecord>> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    let rows = sqlx::query(
        "SELECT id, sku_code, item_name, category, stock_qty, min_stock_qty, unit, warehouse_location FROM ops_warehouse_items WHERE tenant_id = $1 ORDER BY item_name ASC LIMIT 300",
    )
    .bind(tenant_id)
    .fetch_all(&mut *tx)
    .await?;
    tx.commit().await?;
    let mut out = Vec::with_capacity(rows.len());
    for r in rows {
        let stock: i32 = r.try_get("stock_qty")?;
        let min_stock: i32 = r.try_get("min_stock_qty")?;
        out.push(WarehouseItemRecord {
            id: r.try_get("id")?,
            sku_code: r.try_get("sku_code")?,
            item_name: r.try_get("item_name")?,
            category: r.try_get("category")?,
            stock_qty: stock,
            min_stock_qty: min_stock,
            unit: r.try_get("unit")?,
            warehouse_location: r.try_get("warehouse_location")?,
            low_stock: is_low_stock(stock, min_stock),
        });
    }
    Ok(out)
}

pub async fn insert_warehouse_item(
    pool: &PgPool,
    tenant_id: Uuid,
    input: &CreateWarehouseItemInput,
) -> Result<()> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    sqlx::query(
        "INSERT INTO ops_warehouse_items (tenant_id, sku_code, item_name, category, stock_qty, min_stock_qty, unit, warehouse_location) VALUES ($1, $2, $3, $4, $5, $6, $7, $8) ON CONFLICT (tenant_id, sku_code) DO UPDATE SET stock_qty = EXCLUDED.stock_qty, min_stock_qty = EXCLUDED.min_stock_qty, updated_at = NOW()",
    )
    .bind(tenant_id)
    .bind(input.sku_code.trim())
    .bind(input.item_name.trim())
    .bind(input.category.trim())
    .bind(input.stock_qty.max(0))
    .bind(input.min_stock_qty.max(0))
    .bind(input.unit.trim())
    .bind(input.warehouse_location.trim())
    .execute(&mut *tx)
    .await?;
    tx.commit().await?;
    Ok(())
}

pub async fn list_lms_courses(pool: &PgPool, tenant_id: Uuid) -> Result<Vec<LmsCourseRecord>> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    let rows = sqlx::query(
        "SELECT id, course_code, title, category, duration_minutes, pass_score, enrolled_count, status FROM ops_lms_courses WHERE tenant_id = $1 ORDER BY created_at DESC LIMIT 200",
    )
    .bind(tenant_id)
    .fetch_all(&mut *tx)
    .await?;
    tx.commit().await?;
    let mut out = Vec::with_capacity(rows.len());
    for r in rows {
        out.push(LmsCourseRecord {
            id: r.try_get("id")?,
            course_code: r.try_get("course_code")?,
            title: r.try_get("title")?,
            category: r.try_get("category")?,
            duration_minutes: r.try_get("duration_minutes")?,
            pass_score: r.try_get::<i16, _>("pass_score")?.clamp(0, 100) as u8,
            enrolled_count: r.try_get("enrolled_count")?,
            status: r.try_get("status")?,
        });
    }
    Ok(out)
}

pub async fn insert_lms_course(
    pool: &PgPool,
    tenant_id: Uuid,
    input: &CreateLmsCourseInput,
) -> Result<()> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    sqlx::query(
        "INSERT INTO ops_lms_courses (tenant_id, course_code, title, category, duration_minutes, pass_score) VALUES ($1, $2, $3, $4, $5, $6) ON CONFLICT (tenant_id, course_code) DO UPDATE SET title = EXCLUDED.title, duration_minutes = EXCLUDED.duration_minutes, pass_score = EXCLUDED.pass_score",
    )
    .bind(tenant_id)
    .bind(input.course_code.trim())
    .bind(input.title.trim())
    .bind(input.category.trim())
    .bind(input.duration_minutes.max(5))
    .bind(input.pass_score.min(100) as i16)
    .execute(&mut *tx)
    .await?;
    tx.commit().await?;
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn warehouse_low_stock_threshold_works() {
        assert!(is_low_stock(5, 10));
        assert!(is_low_stock(10, 10));
        assert!(!is_low_stock(11, 10));
    }
}
