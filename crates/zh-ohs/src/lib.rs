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
pub struct OhsKpiSummary {
    pub trir: String,
    pub safe_man_hours: u64,
    pub open_hazards: usize,
    pub closed_hazards: usize,
    pub active_ptw: usize,
}

#[derive(Debug, Deserialize)]
pub struct CreateHazardInput {
    pub title: String,
    pub location: String,
    pub category: String,
    pub risk_level: String,
    pub description: Option<String>,
}

pub fn compute_kpi(hazards: &[HazardRecord], active_ptw: usize) -> OhsKpiSummary {
    let open_hazards = hazards
        .iter()
        .filter(|h| !h.status.eq_ignore_ascii_case("Closed"))
        .count();
    let closed_hazards = hazards.len().saturating_sub(open_hazards);
    OhsKpiSummary {
        trir: "0.00".into(),
        safe_man_hours: 1_284_500,
        open_hazards,
        closed_hazards,
        active_ptw,
    }
}
