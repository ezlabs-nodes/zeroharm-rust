pub mod extended;
pub mod modules_extra;
pub mod repo;

use chrono::{DateTime, Utc};
use serde::{Deserialize, Serialize};
use uuid::Uuid;

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct HazardRecord {
    pub id: Uuid,
    pub report_code: String,
    pub title: String,
    pub location: String,
    pub category: String,
    pub risk_level: String,
    pub status: String,
    pub reporter_name: String,
    pub created_at: DateTime<Utc>,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct PermitRecord {
    pub id: Uuid,
    pub permit_number: String,
    pub work_type: String,
    pub work_description: String,
    pub location: String,
    pub working_shift: String,
    pub contractor_name: String,
    pub supervisor_owner: String,
    pub risk_level: String,
    pub status: String, // Waiting Approval | Active | Rejected | Cancelled | Closed
    pub current_approval_level: u8,
    pub required_approval_level: u8,
    pub gas_test_required: bool,
    pub loto_required: bool,
    pub valid_from: DateTime<Utc>,
    pub valid_until: DateTime<Utc>,
    pub created_at: DateTime<Utc>,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct InspectionRecord {
    pub id: Uuid,
    pub inspection_code: String,
    pub inspection_kind: String, // Pre-Use | Periodic
    pub module_slug: String,
    pub equipment_or_area: String,
    pub location: String,
    pub inspector_name: String,
    pub shift: String,
    pub overall_status: String, // Safe to Operate | Action Required | Unsafe / Do Not Use
    pub summary_notes: String,
    pub inspected_at: DateTime<Utc>,
}

#[derive(Debug, Clone, Serialize, Deserialize, Default)]
pub struct FiveWhyRca {
    pub why_1: String,
    pub why_2: String,
    pub why_3: String,
    pub why_4: String,
    pub why_5: String,
    pub root_cause_summary: String,
    pub corrective_action: String,
    pub pic_name: String,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct IncidentRecord {
    pub id: Uuid,
    pub report_code: String,
    pub title: String,
    pub incident_type: String, // Near Miss | First Aid | Medical Treatment | LTI | Property Damage | Environmental
    pub severity_level: String, // Low | Medium | High | Extreme
    pub is_hipo: bool,
    pub location: String,
    pub description: String,
    pub immediate_action: String,
    pub reporter_name: String,
    pub status: String, // Open | Under Investigation | Closed
    pub occurred_at: DateTime<Utc>,
    pub rca: Option<FiveWhyRca>,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct OhsKpiSummary {
    pub trir: String,
    pub safe_man_hours: u64,
    pub open_hazards: usize,
    pub closed_hazards: usize,
    pub active_ptw: usize,
    pub pending_ptw: usize,
    pub total_inspections: usize,
    pub open_incidents: usize,
}

#[derive(Debug, Deserialize)]
pub struct CreateHazardInput {
    pub title: String,
    pub location: String,
    pub category: String,
    pub risk_level: String,
    pub description: Option<String>,
}

#[derive(Debug, Deserialize)]
pub struct CreatePermitInput {
    pub work_type: String,
    pub work_description: String,
    pub location: String,
    pub working_shift: String,
    pub contractor_name: Option<String>,
    pub supervisor_owner: String,
    pub risk_level: String,
    pub duration_hours: Option<i64>,
    pub gas_test_required: Option<String>,
    pub loto_required: Option<String>,
}

#[derive(Debug, Deserialize)]
pub struct ApprovePermitInput {
    pub decision: String, // approve | reject
    pub notes: Option<String>,
}

#[derive(Debug, Deserialize)]
pub struct CreateInspectionInput {
    pub inspection_kind: String,
    pub module_slug: String,
    pub equipment_or_area: String,
    pub location: String,
    pub shift: String,
    pub overall_status: String,
    pub summary_notes: Option<String>,
}

#[derive(Debug, Deserialize)]
pub struct CreateIncidentInput {
    pub title: String,
    pub incident_type: String,
    pub severity_level: String,
    pub is_hipo: Option<String>,
    pub location: String,
    pub description: String,
    pub immediate_action: Option<String>,
}

#[derive(Debug, Deserialize)]
pub struct SaveRcaInput {
    pub why_1: String,
    pub why_2: String,
    pub why_3: String,
    pub why_4: String,
    pub why_5: String,
    pub root_cause_summary: String,
    pub corrective_action: String,
    pub pic_name: String,
    pub mark_closed: Option<String>,
}

/// Multi-level PTW approval matrix matching legacy `ApprovalLogic::getMaxRequiredLevel`.
pub fn required_approval_level(risk_level: &str) -> u8 {
    match risk_level.trim().to_ascii_lowercase().as_str() {
        "low" => 1,
        "medium" => 2,
        "high" => 3,
        "extreme" => 4,
        _ => 4,
    }
}

/// Advance a permit through multi-level approval (1..=4).
pub fn apply_permit_decision(permit: &mut PermitRecord, decision: &str) {
    if !permit.status.eq_ignore_ascii_case("Waiting Approval") {
        return;
    }
    if decision.eq_ignore_ascii_case("reject") {
        permit.status = "Rejected".into();
        return;
    }
    if permit.current_approval_level >= permit.required_approval_level {
        permit.status = "Active".into();
    } else {
        permit.current_approval_level += 1;
    }
}

/// Compute honest KPI metrics directly from live records without fabricated fallback figures.
pub fn compute_kpi(
    hazards: &[HazardRecord],
    permits: &[PermitRecord],
    inspections: &[InspectionRecord],
    incidents: &[IncidentRecord],
    safe_man_hours: u64,
) -> OhsKpiSummary {
    let open_hazards = hazards
        .iter()
        .filter(|h| !h.status.eq_ignore_ascii_case("Closed"))
        .count();
    let closed_hazards = hazards.len().saturating_sub(open_hazards);
    let active_ptw = permits
        .iter()
        .filter(|p| p.status.eq_ignore_ascii_case("Active"))
        .count();
    let pending_ptw = permits
        .iter()
        .filter(|p| p.status.eq_ignore_ascii_case("Waiting Approval"))
        .count();
    let open_incidents = incidents
        .iter()
        .filter(|i| !i.status.eq_ignore_ascii_case("Closed"))
        .count();

    let recordable_incidents = incidents
        .iter()
        .filter(|i| {
            matches!(
                i.incident_type.trim().to_ascii_lowercase().as_str(),
                "lti" | "medical treatment" | "restricted work" | "fatality"
            )
        })
        .count();

    let trir = if safe_man_hours == 0 {
        "0.00".into()
    } else {
        let rate = (recordable_incidents as f64 * 200_000.0) / (safe_man_hours as f64);
        format!("{rate:.2}")
    };

    OhsKpiSummary {
        trir,
        safe_man_hours,
        open_hazards,
        closed_hazards,
        active_ptw,
        pending_ptw,
        total_inspections: inspections.len(),
        open_incidents,
    }
}

/// Escape a single CSV cell safely (RFC 4180 + formula-injection guard).
pub fn csv_cell(raw: &str) -> String {
    let trimmed = raw.replace(['\r', '\n'], " ");
    let guarded = if trimmed.starts_with(['=', '+', '-', '@']) {
        format!("'{trimmed}")
    } else {
        trimmed
    };
    if guarded.contains([',', '"']) {
        format!("\"{}\"", guarded.replace('"', "\"\""))
    } else {
        guarded
    }
}

pub fn export_hazards_csv(hazards: &[HazardRecord]) -> String {
    let mut out = String::from("report_code,title,location,category,risk_level,status,reporter_name,created_at\n");
    for h in hazards {
        out.push_str(&format!(
            "{},{},{},{},{},{},{},{}\n",
            csv_cell(&h.report_code),
            csv_cell(&h.title),
            csv_cell(&h.location),
            csv_cell(&h.category),
            csv_cell(&h.risk_level),
            csv_cell(&h.status),
            csv_cell(&h.reporter_name),
            h.created_at.to_rfc3339()
        ));
    }
    out
}

pub fn export_permits_csv(permits: &[PermitRecord]) -> String {
    let mut out = String::from("permit_number,work_type,location,working_shift,contractor_name,supervisor_owner,risk_level,status,approval_progress,valid_until\n");
    for p in permits {
        out.push_str(&format!(
            "{},{},{},{},{},{},{},{},{}/{},{}\n",
            csv_cell(&p.permit_number),
            csv_cell(&p.work_type),
            csv_cell(&p.location),
            csv_cell(&p.working_shift),
            csv_cell(&p.contractor_name),
            csv_cell(&p.supervisor_owner),
            csv_cell(&p.risk_level),
            csv_cell(&p.status),
            p.current_approval_level,
            p.required_approval_level,
            p.valid_until.to_rfc3339()
        ));
    }
    out
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn ptw_approval_levels_match_legacy_matrix() {
        assert_eq!(required_approval_level("Low"), 1);
        assert_eq!(required_approval_level("Medium"), 2);
        assert_eq!(required_approval_level("High"), 3);
        assert_eq!(required_approval_level("Extreme"), 4);
        assert_eq!(required_approval_level("Unknown"), 4);
    }

    #[test]
    fn ptw_multi_level_approval_transitions_to_active() {
        let now = Utc::now();
        let mut p = PermitRecord {
            id: Uuid::new_v4(),
            permit_number: "PTW-2026-0001".into(),
            work_type: "Hot Work".into(),
            work_description: "Welding".into(),
            location: "Bay 1".into(),
            working_shift: "Day Shift".into(),
            contractor_name: "PT Karya".into(),
            supervisor_owner: "Budi".into(),
            risk_level: "Medium".into(),
            status: "Waiting Approval".into(),
            current_approval_level: 1,
            required_approval_level: required_approval_level("Medium"),
            gas_test_required: true,
            loto_required: false,
            valid_from: now,
            valid_until: now,
            created_at: now,
        };
        apply_permit_decision(&mut p, "approve");
        assert_eq!(p.status, "Waiting Approval");
        assert_eq!(p.current_approval_level, 2);

        apply_permit_decision(&mut p, "approve");
        assert_eq!(p.status, "Active");
    }

    #[test]
    fn csv_cell_guards_formula_injection() {
        assert_eq!(csv_cell("=CMD()"), "'=CMD()");
        assert_eq!(csv_cell("Area, 1"), "\"Area, 1\"");
    }
}
