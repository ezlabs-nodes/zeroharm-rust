# Parity Manifest: `zh-ops` (Enterprise Operations & Governance Suite)

- **Reference Source:** `c:\laragon\www\zeroharm\` (`audit`, `document_center`, `it_desk`, `project_control`, `logistic`, `material_control`, `e-learning`, `summit`)
- **Target Crate:** `crates/zh-ops` + routes in `crates/zh-server/src/ops_routes.rs`
- **Database Target:** PostgreSQL 17 (`SQLx` + Row-Level Security `app.current_tenant_id`)

---

## 1. Module & Route Inventory (7 Ops Modules + SUMMIT Launcher)

| # | Legacy Folder | Domain Scope | Target Rust Routes (`/ops/...`) |
|---|---|---|---|
| 1 | `audit/` | ISO 45001 / 14001 / 9001 Internal Audits & NCR Findings | `GET/POST /ops/audit` |
| 2 | `document_center/` | Controlled ISO Documents (SOP, WI, Policy, Form) with Revision & Approval Status | `GET/POST /ops/documents` |
| 3 | `it_desk/` | IT Service Desk Tickets (Category, Priority, SLA Status) | `GET/POST /ops/it-desk` |
| 4 | `project_control/` | Site Project Progress, Schedule Health & Budget Tracking | `GET/POST /ops/projects` |
| 5 | `logistic/` | Fleet & Logistic Dispatch, Vehicle Readiness & Trip Logs | `GET/POST /ops/logistic` |
| 6 | `material_control/` | Material & PPE Warehouse Stock with Low-Stock Reorder Alert | `GET/POST /ops/warehouse` |
| 7 | `e-learning/` | HSE E-Learning LMS Courses, Passing Score & Enrollment Status | `GET/POST /ops/lms` |
| 8 | `summit/` | Unified ZeroHarm Enterprise Suite Module Launcher | `GET /summit` |

## 2. PostgreSQL Tables & RLS (`migrations/0008_ops_suite.sql`)

All 7 tables enforce `tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE` and Row-Level Security (`app.current_tenant_id`):
- `ops_iso_audits`
- `ops_documents`
- `ops_it_tickets`
- `ops_projects`
- `ops_fleet_logs`
- `ops_warehouse_items`
- `ops_lms_courses`
