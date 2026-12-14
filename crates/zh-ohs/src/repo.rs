use anyhow::Result;
use chrono::{DateTime, Duration, Utc};
use sqlx::{PgPool, Row};
use uuid::Uuid;
use zh_db::set_rls_tenant;

use crate::{
    required_approval_level, CreateHazardInput, CreateIncidentInput, CreateInspectionInput,
    CreatePermitInput, FiveWhyRca, HazardRecord, IncidentRecord, InspectionRecord, PermitRecord,
    SaveRcaInput,
};

pub async fn list_hazards(pool: &PgPool, tenant_id: Uuid) -> Result<Vec<HazardRecord>> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    let rows = sqlx::query(
        r#"
        SELECT id, report_code, title, location, category, risk_level, status, reporter_name, created_at
        FROM ohs_hazards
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
        out.push(HazardRecord {
            id: r.try_get("id")?,
            report_code: r.try_get("report_code")?,
            title: r.try_get("title")?,
            location: r.try_get("location")?,
            category: r.try_get("category")?,
            risk_level: r.try_get("risk_level")?,
            status: r.try_get("status")?,
            reporter_name: r.try_get("reporter_name")?,
            created_at: r.try_get("created_at")?,
        });
    }
    Ok(out)
}

pub async fn insert_hazard(
    pool: &PgPool,
    tenant_id: Uuid,
    reporter_name: &str,
    input: &CreateHazardInput,
) -> Result<HazardRecord> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;

    let count: i64 = sqlx::query_scalar("SELECT COUNT(*) FROM ohs_hazards WHERE tenant_id = $1")
        .bind(tenant_id)
        .fetch_one(&mut *tx)
        .await?;
    let code = format!("HZ-2026-{:04}", count + 1);

    let row = sqlx::query(
        r#"
        INSERT INTO ohs_hazards (
            tenant_id, report_code, title, location, category, risk_level, status, description, reporter_name
        )
        VALUES ($1, $2, $3, $4, $5, $6, 'Open', $7, $8)
        RETURNING id, report_code, title, location, category, risk_level, status, reporter_name, created_at
        "#,
    )
    .bind(tenant_id)
    .bind(&code)
    .bind(input.title.trim())
    .bind(input.location.trim())
    .bind(input.category.trim())
    .bind(input.risk_level.trim())
    .bind(input.description.as_deref().unwrap_or("").trim())
    .bind(reporter_name.trim())
    .fetch_one(&mut *tx)
    .await?;
    tx.commit().await?;

    Ok(HazardRecord {
        id: row.try_get("id")?,
        report_code: row.try_get("report_code")?,
        title: row.try_get("title")?,
        location: row.try_get("location")?,
        category: row.try_get("category")?,
        risk_level: row.try_get("risk_level")?,
        status: row.try_get("status")?,
        reporter_name: row.try_get("reporter_name")?,
        created_at: row.try_get("created_at")?,
    })
}

pub async fn close_hazard(pool: &PgPool, tenant_id: Uuid, id: Uuid) -> Result<()> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    sqlx::query(
        r#"
        UPDATE ohs_hazards
        SET status = 'Closed', closed_at = NOW()
        WHERE tenant_id = $1 AND id = $2
        "#,
    )
    .bind(tenant_id)
    .bind(id)
    .execute(&mut *tx)
    .await?;
    tx.commit().await?;
    Ok(())
}

pub async fn list_permits(pool: &PgPool, tenant_id: Uuid) -> Result<Vec<PermitRecord>> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    let rows = sqlx::query(
        r#"
        SELECT id, permit_number, work_type, work_description, location, working_shift,
               COALESCE(contractor_name, '') AS contractor_name,
               supervisor_owner, risk_level, status,
               current_approval_level, required_approval_level,
               gas_test_required, loto_required, valid_from, valid_until, created_at
        FROM ohs_permits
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
        let cur: i16 = r.try_get("current_approval_level")?;
        let req: i16 = r.try_get("required_approval_level")?;
        out.push(PermitRecord {
            id: r.try_get("id")?,
            permit_number: r.try_get("permit_number")?,
            work_type: r.try_get("work_type")?,
            work_description: r.try_get("work_description")?,
            location: r.try_get("location")?,
            working_shift: r.try_get("working_shift")?,
            contractor_name: r.try_get("contractor_name")?,
            supervisor_owner: r.try_get("supervisor_owner")?,
            risk_level: r.try_get("risk_level")?,
            status: r.try_get("status")?,
            current_approval_level: cur.max(1) as u8,
            required_approval_level: req.max(1) as u8,
            gas_test_required: r.try_get("gas_test_required")?,
            loto_required: r.try_get("loto_required")?,
            valid_from: r.try_get("valid_from")?,
            valid_until: r.try_get("valid_until")?,
            created_at: r.try_get("created_at")?,
        });
    }
    Ok(out)
}

pub async fn insert_permit(
    pool: &PgPool,
    tenant_id: Uuid,
    input: &CreatePermitInput,
) -> Result<()> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    let count: i64 = sqlx::query_scalar("SELECT COUNT(*) FROM ohs_permits WHERE tenant_id = $1")
        .bind(tenant_id)
        .fetch_one(&mut *tx)
        .await?;
    let code = format!("PTW-2026-{:04}", count + 1);
    let now = Utc::now();
    let hours = input.duration_hours.unwrap_or(12).clamp(1, 168);
    let req_level = required_approval_level(&input.risk_level) as i16;

    sqlx::query(
        r#"
        INSERT INTO ohs_permits (
            tenant_id, permit_number, work_type, work_description, location, working_shift,
            contractor_name, supervisor_owner, risk_level, status,
            current_approval_level, required_approval_level,
            gas_test_required, loto_required, valid_from, valid_until
        )
        VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, 'Waiting Approval', 1, $10, $11, $12, $13, $14)
        "#,
    )
    .bind(tenant_id)
    .bind(&code)
    .bind(input.work_type.trim())
    .bind(input.work_description.trim())
    .bind(input.location.trim())
    .bind(input.working_shift.trim())
    .bind(input.contractor_name.as_deref().unwrap_or("").trim())
    .bind(input.supervisor_owner.trim())
    .bind(input.risk_level.trim())
    .bind(req_level)
    .bind(input.gas_test_required.is_some())
    .bind(input.loto_required.is_some())
    .bind(now)
    .bind(now + Duration::hours(hours))
    .execute(&mut *tx)
    .await?;
    tx.commit().await?;
    Ok(())
}

pub async fn decide_permit(
    pool: &PgPool,
    tenant_id: Uuid,
    permit_id: Uuid,
    decision: &str,
    approver_name: &str,
    approver_role: &str,
    notes: &str,
) -> Result<()> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;

    let row = sqlx::query(
        r#"
        SELECT status, current_approval_level, required_approval_level
        FROM ohs_permits
        WHERE tenant_id = $1 AND id = $2
        FOR UPDATE
        "#,
    )
    .bind(tenant_id)
    .bind(permit_id)
    .fetch_optional(&mut *tx)
    .await?;

    let Some(r) = row else {
        tx.commit().await?;
        return Ok(());
    };

    let status: String = r.try_get("status")?;
    let cur: i16 = r.try_get("current_approval_level")?;
    let req: i16 = r.try_get("required_approval_level")?;
    if !status.eq_ignore_ascii_case("Waiting Approval") {
        tx.commit().await?;
        return Ok(());
    }

    let (next_status, next_level, decision_label) = if decision.eq_ignore_ascii_case("reject") {
        ("Rejected", cur, "Rejected")
    } else if cur >= req {
        ("Active", cur, "Approved")
    } else {
        ("Waiting Approval", cur + 1, "Approved")
    };

    sqlx::query(
        r#"
        INSERT INTO ohs_permit_approvals (
            tenant_id, permit_id, approval_level, decision, approver_name, approver_role, notes
        )
        VALUES ($1, $2, $3, $4, $5, $6, $7)
        "#,
    )
    .bind(tenant_id)
    .bind(permit_id)
    .bind(cur)
    .bind(decision_label)
    .bind(approver_name.trim())
    .bind(approver_role.trim())
    .bind(notes.trim())
    .execute(&mut *tx)
    .await?;

    sqlx::query(
        r#"
        UPDATE ohs_permits
        SET status = $1, current_approval_level = $2
        WHERE tenant_id = $3 AND id = $4
        "#,
    )
    .bind(next_status)
    .bind(next_level)
    .bind(tenant_id)
    .bind(permit_id)
    .execute(&mut *tx)
    .await?;

    tx.commit().await?;
    Ok(())
}

pub async fn list_inspections(pool: &PgPool, tenant_id: Uuid) -> Result<Vec<InspectionRecord>> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    let rows = sqlx::query(
        r#"
        SELECT id, inspection_code, inspection_kind, module_slug, equipment_or_area,
               location, inspector_name, shift, overall_status, summary_notes, inspected_at
        FROM ohs_inspections
        WHERE tenant_id = $1
        ORDER BY inspected_at DESC
        LIMIT 200
        "#,
    )
    .bind(tenant_id)
    .fetch_all(&mut *tx)
    .await?;
    tx.commit().await?;

    let mut out = Vec::with_capacity(rows.len());
    for r in rows {
        out.push(InspectionRecord {
            id: r.try_get("id")?,
            inspection_code: r.try_get("inspection_code")?,
            inspection_kind: r.try_get("inspection_kind")?,
            module_slug: r.try_get("module_slug")?,
            equipment_or_area: r.try_get("equipment_or_area")?,
            location: r.try_get("location")?,
            inspector_name: r.try_get("inspector_name")?,
            shift: r.try_get("shift")?,
            overall_status: r.try_get("overall_status")?,
            summary_notes: r.try_get("summary_notes")?,
            inspected_at: r.try_get("inspected_at")?,
        });
    }
    Ok(out)
}

pub async fn insert_inspection(
    pool: &PgPool,
    tenant_id: Uuid,
    inspector_name: &str,
    input: &CreateInspectionInput,
) -> Result<()> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    let count: i64 =
        sqlx::query_scalar("SELECT COUNT(*) FROM ohs_inspections WHERE tenant_id = $1")
            .bind(tenant_id)
            .fetch_one(&mut *tx)
            .await?;
    let code = format!("INS-2026-{:04}", count + 1);

    sqlx::query(
        r#"
        INSERT INTO ohs_inspections (
            tenant_id, inspection_code, inspection_kind, module_slug, equipment_or_area,
            location, inspector_name, shift, overall_status, summary_notes
        )
        VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10)
        "#,
    )
    .bind(tenant_id)
    .bind(&code)
    .bind(input.inspection_kind.trim())
    .bind(input.module_slug.trim())
    .bind(input.equipment_or_area.trim())
    .bind(input.location.trim())
    .bind(inspector_name.trim())
    .bind(input.shift.trim())
    .bind(input.overall_status.trim())
    .bind(input.summary_notes.as_deref().unwrap_or("").trim())
    .execute(&mut *tx)
    .await?;
    tx.commit().await?;
    Ok(())
}

pub async fn list_incidents(pool: &PgPool, tenant_id: Uuid) -> Result<Vec<IncidentRecord>> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    let rows = sqlx::query(
        r#"
        SELECT i.id, i.report_code, i.title, i.incident_type, i.severity_level, i.is_hipo,
               i.location, i.description, i.immediate_action, i.reporter_name, i.status, i.occurred_at,
               r.why_1, r.why_2, r.why_3, r.why_4, r.why_5,
               r.root_cause_summary, r.corrective_action, r.pic_name
        FROM ohs_incidents i
        LEFT JOIN ohs_incident_rca r ON r.incident_id = i.id AND r.tenant_id = i.tenant_id
        WHERE i.tenant_id = $1
        ORDER BY i.occurred_at DESC
        LIMIT 200
        "#,
    )
    .bind(tenant_id)
    .fetch_all(&mut *tx)
    .await?;
    tx.commit().await?;

    let mut out = Vec::with_capacity(rows.len());
    for row in rows {
        let why_1: Option<String> = row.try_get("why_1")?;
        let rca = why_1.map(|w1| FiveWhyRca {
            why_1: w1,
            why_2: row.try_get::<Option<String>, _>("why_2").ok().flatten().unwrap_or_default(),
            why_3: row.try_get::<Option<String>, _>("why_3").ok().flatten().unwrap_or_default(),
            why_4: row.try_get::<Option<String>, _>("why_4").ok().flatten().unwrap_or_default(),
            why_5: row.try_get::<Option<String>, _>("why_5").ok().flatten().unwrap_or_default(),
            root_cause_summary: row
                .try_get::<Option<String>, _>("root_cause_summary")
                .ok()
                .flatten()
                .unwrap_or_default(),
            corrective_action: row
                .try_get::<Option<String>, _>("corrective_action")
                .ok()
                .flatten()
                .unwrap_or_default(),
            pic_name: row
                .try_get::<Option<String>, _>("pic_name")
                .ok()
                .flatten()
                .unwrap_or_default(),
        });

        out.push(IncidentRecord {
            id: row.try_get("id")?,
            report_code: row.try_get("report_code")?,
            title: row.try_get("title")?,
            incident_type: row.try_get("incident_type")?,
            severity_level: row.try_get("severity_level")?,
            is_hipo: row.try_get("is_hipo")?,
            location: row.try_get("location")?,
            description: row.try_get("description")?,
            immediate_action: row.try_get("immediate_action")?,
            reporter_name: row.try_get("reporter_name")?,
            status: row.try_get("status")?,
            occurred_at: row.try_get::<DateTime<Utc>, _>("occurred_at")?,
            rca,
        });
    }
    Ok(out)
}

pub async fn insert_incident(
    pool: &PgPool,
    tenant_id: Uuid,
    reporter_name: &str,
    input: &CreateIncidentInput,
) -> Result<()> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;
    let count: i64 =
        sqlx::query_scalar("SELECT COUNT(*) FROM ohs_incidents WHERE tenant_id = $1")
            .bind(tenant_id)
            .fetch_one(&mut *tx)
            .await?;
    let code = format!("INC-2026-{:04}", count + 1);

    sqlx::query(
        r#"
        INSERT INTO ohs_incidents (
            tenant_id, report_code, title, incident_type, severity_level, is_hipo,
            location, description, immediate_action, reporter_name, status
        )
        VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, 'Open')
        "#,
    )
    .bind(tenant_id)
    .bind(&code)
    .bind(input.title.trim())
    .bind(input.incident_type.trim())
    .bind(input.severity_level.trim())
    .bind(input.is_hipo.is_some())
    .bind(input.location.trim())
    .bind(input.description.trim())
    .bind(input.immediate_action.as_deref().unwrap_or("").trim())
    .bind(reporter_name.trim())
    .execute(&mut *tx)
    .await?;
    tx.commit().await?;
    Ok(())
}

pub async fn upsert_incident_rca(
    pool: &PgPool,
    tenant_id: Uuid,
    incident_id: Uuid,
    updated_by: &str,
    input: &SaveRcaInput,
) -> Result<()> {
    let mut tx = pool.begin().await?;
    set_rls_tenant(&mut tx, tenant_id).await?;

    sqlx::query(
        r#"
        INSERT INTO ohs_incident_rca (
            tenant_id, incident_id, why_1, why_2, why_3, why_4, why_5,
            root_cause_summary, corrective_action, pic_name, updated_by, updated_at
        )
        VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, NOW())
        ON CONFLICT (incident_id) DO UPDATE SET
            why_1 = EXCLUDED.why_1,
            why_2 = EXCLUDED.why_2,
            why_3 = EXCLUDED.why_3,
            why_4 = EXCLUDED.why_4,
            why_5 = EXCLUDED.why_5,
            root_cause_summary = EXCLUDED.root_cause_summary,
            corrective_action = EXCLUDED.corrective_action,
            pic_name = EXCLUDED.pic_name,
            updated_by = EXCLUDED.updated_by,
            updated_at = NOW()
        "#,
    )
    .bind(tenant_id)
    .bind(incident_id)
    .bind(input.why_1.trim())
    .bind(input.why_2.trim())
    .bind(input.why_3.trim())
    .bind(input.why_4.trim())
    .bind(input.why_5.trim())
    .bind(input.root_cause_summary.trim())
    .bind(input.corrective_action.trim())
    .bind(input.pic_name.trim())
    .bind(updated_by.trim())
    .execute(&mut *tx)
    .await?;

    let next_status = if input.mark_closed.is_some() {
        "Closed"
    } else {
        "Under Investigation"
    };

    sqlx::query(
        r#"
        UPDATE ohs_incidents
        SET status = $1,
            closed_at = CASE WHEN $1 = 'Closed' THEN NOW() ELSE NULL END
        WHERE tenant_id = $2 AND id = $3
        "#,
    )
    .bind(next_status)
    .bind(tenant_id)
    .bind(incident_id)
    .execute(&mut *tx)
    .await?;

    tx.commit().await?;
    Ok(())
}
