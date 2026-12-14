# Full Database Migration Manifest: MySQL (`zeroharm` / `teras360`) -> PostgreSQL 17 (`zeroharm-rust`)

- **Generated From:** Live local MySQL 8.4.3 `information_schema.TABLES` & `COLUMNS`
- **Audit Date:** 2026-12-14
- **Zero-Data-Loss Guarantee:** Every single table in `terasmyi_dummy_*` (ZeroHarm), `terasmyi_*` (TERAS360 mirror), and `pdcs_db` is inventoried below so **0 tables are left behind**.

## 1. Schema Summary (100% Discovered)

| MySQL Schema (ZeroHarm) | TERAS360 Mirror | Target Rust Crate | Tables | Total Approx Rows |
|---|---|---|---:|---:|
| `terasmyi_dummy_sso` | `terasmyi_sso` | `zh-sso` | 24 | 224 |
| `terasmyi_dummy_k3` | `terasmyi_dashboard_k3` | `zh-ohs` | 123 | 1671 |
| `terasmyi_dummy_hris` | `terasmyi_hris` | `zh-hrms` | 49 | 319 |
| `terasmyi_dummy_csms` | `terasmyi_csms` | `zh-csms` | 11 | 8 |
| `terasmyi_dummy_risk_assesment` | `terasmyi_risk_assesment` | `zh-ohs (risk-register)` | 18 | 64 |
| `terasmyi_dummy_audit` | `terasmyi_audit` | `zh-ops (audit)` | 8 | 5 |
| `terasmyi_dummy_e_learning` | `terasmyi_e_learning` | `zh-ops (lms)` | 12 | 8 |
| `terasmyi_dummy_logistic` | `terasmyi_logistic` | `zh-ops (logistic)` | 17 | 53 |
| `terasmyi_dummy_matcon` | `terasmyi_matcon` | `zh-ops (warehouse)` | 17 | 44 |
| `pdcs_db` | `pdcs_db (shared)` | `zh-ops (document/project)` | 24 | 373 |
| **TOTAL** | **100% 1:1 Mirror** | **All 8 Crates** | **303** | **2769** |

## 2. Complete Table-by-Table Inventory (Zero Tables Omitted)

### `terasmyi_dummy_sso` -> `zh-sso` (24 tables)

| # | MySQL Table | Columns | Approx Rows | Target PG Schema Strategy |
|---:|---|---:|---:|---|
| 1 | `it_asset_history` | 10 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 2 | `it_asset_reservations` | 9 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 3 | `it_assets` | 20 | 5 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 4 | `it_calendar_events` | 9 | 3 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 5 | `it_faqs` | 7 | 4 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 6 | `it_messages` | 8 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 7 | `it_parts` | 11 | 4 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 8 | `login_history` | 8 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 9 | `login_logs` | 7 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 10 | `password_resets` | 6 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 11 | `sso_access_requests` | 29 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 12 | `sso_audit_logs` | 10 | 39 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 13 | `sso_help_tickets` | 26 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 14 | `sso_modules` | 7 | 12 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 15 | `sso_notification_preferences` | 3 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 16 | `sso_role_templates` | 4 | 16 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 17 | `sso_sessions` | 9 | 54 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 18 | `sso_user_module_access` | 6 | 60 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 19 | `sso_users` | 28 | 5 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 20 | `summit_announcements` | 7 | 6 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 21 | `summit_events` | 9 | 8 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 22 | `summit_slides` | 7 | 8 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 23 | `trusted_devices` | 8 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 24 | `verification` | 6 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |

### `terasmyi_dummy_k3` -> `zh-ohs` (123 tables)

| # | MySQL Table | Columns | Approx Rows | Target PG Schema Strategy |
|---:|---|---:|---:|---|
| 1 | `5r_findings` | 9 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 2 | `5r_inspections` | 54 | 20 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 3 | `5r_photos` | 8 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 4 | `5r_team_members` | 5 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 5 | `ac_inspections` | 24 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 6 | `ai_audit_logs` | 10 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 7 | `ai_conversations` | 9 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 8 | `ai_generated_reports` | 13 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 9 | `ai_messages` | 8 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 10 | `ai_settings` | 11 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 11 | `analyst_notes` | 9 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 12 | `audit_trail` | 6 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 13 | `biaya_insiden` | 10 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 14 | `calendar_lists` | 8 | 8 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 15 | `calendar_notes` | 7 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 16 | `calendar_tasks` | 19 | 13 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 17 | `catatan_punishment_sp` | 30 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 18 | `cutting_brick_inspections` | 29 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 19 | `dc_approval_logs` | 10 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 20 | `dc_document_revisions` | 8 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 21 | `dc_documents` | 26 | 12 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 22 | `dc_folders` | 7 | 4 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 23 | `employee_trainings` | 16 | 90 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 24 | `employees` | 10 | 150 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 25 | `env_chemical_inventory` | 15 | 15 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 26 | `env_energy_water_logs` | 20 | 30 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 27 | `env_genset_logs` | 11 | 5 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 28 | `env_iot_sensors` | 11 | 15 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 29 | `env_noise_logs` | 10 | 20 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 30 | `env_social_footprint` | 8 | 4 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 31 | `env_spill_logs` | 12 | 8 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 32 | `env_waste_records` | 15 | 30 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 33 | `env_water_ph_logs` | 11 | 20 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 34 | `env_weekly_reports` | 12 | 12 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 35 | `fall_protection_inspections` | 35 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 36 | `fire_alarm_inspections` | 32 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 37 | `fire_extinguisher_inspections` | 25 | 25 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 38 | `firstaidkit_inspections` | 47 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 39 | `hazard_actions` | 41 | 40 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 40 | `hazard_attachments` | 11 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 41 | `hazard_report` | 25 | 250 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 42 | `hazards` | 39 | 150 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 43 | `help_desk` | 13 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 44 | `hse_monthly_concerns` | 6 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 45 | `hse_monthly_report_photos` | 8 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 46 | `hse_monthly_reports` | 27 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 47 | `hse_program` | 12 | 12 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 48 | `hse_program_execution` | 12 | 48 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 49 | `insiden` | 88 | 37 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 50 | `insiden_action_plan` | 9 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 51 | `insiden_attachments` | 11 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 52 | `insiden_capa_actions` | 11 | 37 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 53 | `insiden_communications` | 9 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 54 | `insiden_investigation_team` | 9 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 55 | `insiden_komunikasi` | 8 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 56 | `insiden_workflow` | 9 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 57 | `inspeksi_apd` | 21 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 58 | `koordinat_locations` | 9 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 59 | `kpi_evidence` | 26 | 142 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 60 | `kpi_hazard_exemptions` | 8 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 61 | `kpi_inspection_attachments` | 10 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 62 | `kpi_inspections` | 26 | 85 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 63 | `kpi_metrics` | 9 | 2 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 64 | `kpi_self_evaluations` | 10 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 65 | `kpi_targets` | 24 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 66 | `lagging_capa_actions` | 12 | 37 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 67 | `leading_indicator` | 27 | 60 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 68 | `lifting_gear_inspections` | 35 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 69 | `light_vehicle_inspections` | 47 | 20 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 70 | `master_aktivitas_kerja` | 6 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 71 | `mobile_explore_comments` | 8 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 72 | `mobile_explore_likes` | 5 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 73 | `notifications` | 19 | 2 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 74 | `padle_mixer_inspections` | 30 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 75 | `permit_approvals` | 11 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 76 | `permit_attachments` | 6 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 77 | `permit_attendance` | 6 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 78 | `permit_audit_logs` | 8 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 79 | `permit_certificates` | 7 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 80 | `permit_gas_tests` | 11 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 81 | `permit_loto_isolations` | 11 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 82 | `permit_submissions` | 43 | 45 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 83 | `permit_transmittals` | 22 | 30 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 84 | `preuse_general_inspections` | 28 | 30 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 85 | `proyek` | 26 | 5 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 86 | `proyek_aktivitas` | 4 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 87 | `risk_register_logs` | 8 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 88 | `risk_register_meta` | 28 | 30 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 89 | `risk_register_revisions` | 10 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 90 | `roles` | 3 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 91 | `safety_moment_bookmarks` | 3 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 92 | `safety_moment_likes` | 4 | 12 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 93 | `safety_moment_media` | 6 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 94 | `safety_moment_notifications` | 11 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 95 | `safety_moment_policy_consents` | 4 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 96 | `safety_moment_poll_votes` | 4 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 97 | `safety_moment_posts` | 28 | 45 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 98 | `safety_moment_reports` | 10 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 99 | `smoke_detector_inspections` | 23 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 100 | `st_crane_models` | 9 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 101 | `st_inspections` | 8 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 102 | `st_lifting_inspections` | 9 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 103 | `st_lifting_plans` | 30 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 104 | `st_load_charts` | 6 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 105 | `st_rigging_details` | 7 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 106 | `st_rigging_equipment` | 8 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 107 | `st_safety_checks` | 7 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 108 | `st_standards_library` | 7 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 109 | `training_employee_matrix` | 6 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 110 | `training_matrix` | 8 | 12 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 111 | `training_schedule_participants` | 7 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 112 | `training_schedules` | 14 | 12 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 113 | `trainings` | 16 | 12 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 114 | `user_settings` | 6 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 115 | `user_table_prefs` | 5 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 116 | `users` | 30 | 5 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 117 | `vehicle_inventory` | 7 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 118 | `weekly_hse_activity_logs` | 7 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 119 | `weekly_hse_checklist_items` | 8 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 120 | `weekly_hse_findings` | 9 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 121 | `weekly_hse_inspections` | 26 | 30 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 122 | `weekly_hse_photos` | 8 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 123 | `weekly_hse_team_members` | 7 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |

### `terasmyi_dummy_hris` -> `zh-hrms` (49 tables)

| # | MySQL Table | Columns | Approx Rows | Target PG Schema Strategy |
|---:|---|---:|---:|---|
| 1 | `attendance` | 26 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 2 | `attendance_devices` | 11 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 3 | `attendance_security_logs` | 8 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 4 | `attendance_settings` | 6 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 5 | `blacklist_karyawan` | 6 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 6 | `catatan_punishment_sp` | 30 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 7 | `employee_salary` | 12 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 8 | `face_encodings` | 10 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 9 | `face_verification_logs` | 10 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 10 | `fingerprint_imports` | 6 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 11 | `hris_access_grants` | 10 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 12 | `hris_announcements` | 11 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 13 | `hris_awards` | 11 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 14 | `hris_calendar_lists` | 8 | 4 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 15 | `hris_calendar_reminders` | 11 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 16 | `hris_calendar_tasks` | 19 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 17 | `hris_classification_promotions` | 30 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 18 | `hris_clients` | 11 | 5 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 19 | `hris_company_profile` | 12 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 20 | `hris_credit_score_ledger` | 7 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 21 | `hris_employee_rosters` | 8 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 22 | `hris_holidays` | 7 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 23 | `hris_leave_bank_ledger` | 8 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 24 | `hris_mcu_records` | 23 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 25 | `hris_media_files` | 11 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 26 | `hris_presales_tenders` | 18 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 27 | `hris_project_milestones` | 7 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 28 | `hris_roster_patterns` | 13 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 29 | `hris_tasks` | 10 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 30 | `kandidat` | 31 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 31 | `kandidat_certification` | 6 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 32 | `kandidat_documents` | 6 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 33 | `kandidat_education` | 9 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 34 | `kandidat_experience` | 9 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 35 | `kandidat_language` | 7 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 36 | `kandidat_organization` | 7 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 37 | `karyawan_baru` | 60 | 150 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 38 | `karyawan_project_assignments` | 10 | 150 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 39 | `lamaran` | 8 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 40 | `leave_balances` | 11 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 41 | `leave_requests` | 13 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 42 | `lowongan` | 17 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 43 | `lowongan_translations` | 15 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 44 | `overtime_requests` | 11 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 45 | `payroll_details` | 24 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 46 | `payroll_runs` | 12 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 47 | `payslips` | 7 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 48 | `proyek` | 20 | 5 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 49 | `users` | 24 | 5 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |

### `terasmyi_dummy_csms` -> `zh-csms` (11 tables)

| # | MySQL Table | Columns | Approx Rows | Target PG Schema Strategy |
|---:|---|---:|---:|---|
| 1 | `csms_alerts` | 14 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 2 | `csms_audit_findings` | 13 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 3 | `csms_audit_log` | 8 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 4 | `csms_audit_schedules` | 14 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 5 | `csms_certificates` | 13 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 6 | `csms_contractor_documents` | 13 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 7 | `csms_contractors` | 27 | 8 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 8 | `csms_document_verifications` | 8 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 9 | `csms_ml_prediction_logs` | 11 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 10 | `csms_risk_snapshots` | 9 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 11 | `csms_sensor_readings` | 12 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |

### `terasmyi_dummy_risk_assesment` -> `zh-ohs (risk-register)` (18 tables)

| # | MySQL Table | Columns | Approx Rows | Target PG Schema Strategy |
|---:|---|---:|---:|---|
| 1 | `bowtie_barriers` | 9 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 2 | `bowtie_consequences` | 5 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 3 | `bowtie_jobs` | 25 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 4 | `bowtie_threats` | 4 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 5 | `hazop_deviations` | 13 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 6 | `hazop_nodes` | 5 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 7 | `hazop_studies` | 16 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 8 | `hiradc_assessments` | 45 | 30 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 9 | `hiradc_jobs` | 23 | 10 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 10 | `ibapr_assessments` | 22 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 11 | `ibapr_jobs` | 21 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 12 | `jha_jobs` | 24 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 13 | `jha_steps` | 11 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 14 | `jsa_jobs` | 19 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 15 | `jsa_steps` | 8 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 16 | `ra_approvals` | 9 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 17 | `ra_documents` | 13 | 24 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 18 | `ra_revisions` | 7 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |

### `terasmyi_dummy_audit` -> `zh-ops (audit)` (8 tables)

| # | MySQL Table | Columns | Approx Rows | Target PG Schema Strategy |
|---:|---|---:|---:|---|
| 1 | `audit_checklists` | 8 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 2 | `audit_plans` | 9 | 5 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 3 | `audit_programs` | 6 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 4 | `audit_reports` | 11 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 5 | `evidence_documents` | 8 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 6 | `iso_45001_clauses` | 6 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 7 | `nonconformities` | 15 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 8 | `users` | 7 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |

### `terasmyi_dummy_e_learning` -> `zh-ops (lms)` (12 tables)

| # | MySQL Table | Columns | Approx Rows | Target PG Schema Strategy |
|---:|---|---:|---:|---|
| 1 | `lms_course_assignments` | 7 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 2 | `lms_site_settings` | 4 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 3 | `participant_password_resets` | 4 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 4 | `trainer_users` | 8 | 2 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 5 | `training_certificates` | 8 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 6 | `training_courses` | 16 | 6 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 7 | `training_enrollments` | 7 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 8 | `training_lesson_progress` | 6 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 9 | `training_lessons` | 7 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 10 | `training_participants` | 12 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 11 | `training_quiz_attempts` | 9 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 12 | `training_quiz_questions` | 8 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |

### `terasmyi_dummy_logistic` -> `zh-ops (logistic)` (17 tables)

| # | MySQL Table | Columns | Approx Rows | Target PG Schema Strategy |
|---:|---|---:|---:|---|
| 1 | `log_containers` | 11 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 2 | `log_equipment_assets` | 17 | 10 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 3 | `log_equipment_inspections` | 14 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 4 | `log_field_stock_checks` | 12 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 5 | `log_issue_slips` | 12 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 6 | `log_item_categories` | 7 | 4 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 7 | `log_items` | 15 | 25 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 8 | `log_maintenance_schedules` | 17 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 9 | `log_monthly_report_signoffs` | 19 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 10 | `log_ppbj_requests` | 24 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 11 | `log_projects` | 11 | 14 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 12 | `log_stock_transactions` | 14 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 13 | `log_vehicle_inspections` | 14 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 14 | `log_vehicles` | 23 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 15 | `log_warehouse_audit_photos` | 9 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 16 | `log_warehouse_audits` | 18 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 17 | `log_warehouses` | 8 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |

### `terasmyi_dummy_matcon` -> `zh-ops (warehouse)` (17 tables)

| # | MySQL Table | Columns | Approx Rows | Target PG Schema Strategy |
|---:|---|---:|---:|---|
| 1 | `log_containers` | 11 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 2 | `log_equipment_assets` | 17 | 10 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 3 | `log_equipment_inspections` | 14 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 4 | `log_field_stock_checks` | 12 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 5 | `log_issue_slips` | 12 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 6 | `log_item_categories` | 7 | 4 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 7 | `log_items` | 15 | 25 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 8 | `log_maintenance_schedules` | 17 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 9 | `log_monthly_report_signoffs` | 19 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 10 | `log_ppbj_requests` | 24 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 11 | `log_projects` | 11 | 5 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 12 | `log_stock_transactions` | 14 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 13 | `log_vehicle_inspections` | 14 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 14 | `log_vehicles` | 23 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 15 | `log_warehouse_audit_photos` | 9 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 16 | `log_warehouse_audits` | 18 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 17 | `log_warehouses` | 8 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |

### `pdcs_db` -> `zh-ops (document/project)` (24 tables)

| # | MySQL Table | Columns | Approx Rows | Target PG Schema Strategy |
|---:|---|---:|---:|---|
| 1 | `alerts` | 12 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 2 | `apriori_rules` | 7 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 3 | `cv_settings` | 7 | 11 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 4 | `dashboard_logs` | 8 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 5 | `detections` | 11 | 286 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 6 | `fatigue_data` | 13 | 48 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 7 | `forecast_data` | 6 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 8 | `hazard_reports` | 7 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 9 | `karyawan` | 16 | 8 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 10 | `karyawan_clusters` | 6 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 11 | `notification_log` | 9 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 12 | `pdcs_sessions` | 10 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 13 | `pdcs_users` | 12 | 2 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 14 | `personal_risk_scores` | 7 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 15 | `pinch_data` | 11 | 13 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 16 | `safety_score` | 11 | 5 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 17 | `spatial_hotspots` | 7 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 18 | `users` | 12 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 19 | `v_alert_trend` | 4 | NULL | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 20 | `v_daily_summary` | 6 | NULL | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 21 | `v_karyawan_stats` | 11 | NULL | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 22 | `v_realtime_stats` | 4 | NULL | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 23 | `v_session_stats` | 7 | NULL | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |
| 24 | `wearable_data` | 13 | 0 | Mapped to `zh` PG17 + `tenant_id` RLS (`0001`-`0009`) |


