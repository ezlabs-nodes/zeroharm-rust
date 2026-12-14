# Parity Manifest: `zh-ohs` (Occupational Health & Safety)

- **Reference Source:** `c:\laragon\www\zeroharm\dashboard-k3`
- **Target Crate:** `crates/zh-ohs` + routes in `crates/zh-server`
- **Mobile Contract Reference:** `c:\laragon\www\zeroharm\dashboard-k3\api\mobile\v1\` (`zeroharm-mobile` / `teras360-mobile`)
- **Database Target:** PostgreSQL 16/17 (`SQLx` + Row-Level Security `app.current_tenant_id`)
- **Generated:** 2026-12-14

---

## 1. Sub-Module Inventory (All Modules under `dashboard-k3/modules/`)

| # | Legacy Module | Legacy Entrypoints & Key Sub-APIs | Target Rust Routes (`/ohs/...`) | Status |
|---|---|---|---|---|
| 1 | `dashboard` | `index.php` (Executive OHS KPI, TRIR, Safe Man-Hours, Recent Activity) | `GET /ohs` | Prototype v0.1 |
| 2 | `hazard` | `index.php`, `hazardreport.php`, `tambah_hazard.php`, `input.php` (public QR), `edit.php`, `delete.php`, `chart_korelasi.php`, `kordinat.php`, `generate_qr.php`, `export.php`, `print_pdf.php`, `api/*` | `GET /ohs/hazards`, `POST /ohs/hazards`, `POST /ohs/hazards/:id/close`, `GET /ohs/hazards/export.csv`, `GET /ohs/hazards/qr` | Prototype v0.1 (CRUD) |
| 3 | `permit` | `index.php`, `list.php`, `create.php`, `edit.php`, `review.php`, `verify.php`, `transmittal.php`, `print.php`, `api/*` (multi-level approval, gas test, LOTO, certificates, attendance) | `GET /ohs/permits`, `POST /ohs/permits`, `GET /ohs/permits/:id`, `POST /ohs/permits/:id/approve`, `POST /ohs/permits/:id/cancel`, `GET /ohs/permits/export.csv` | Pending (M2) |
| 4 | `inspection` | `index.php`, `preuse_forms.php`, `input_preuse.php`, `public_preuse.php` (QR), `preuse_detail.php`, `preuse_pdf.php`, `export_preuse.php` (30 equipment slugs) | `GET /ohs/inspections`, `POST /ohs/inspections`, `GET /ohs/inspections/preuse`, `POST /ohs/inspections/preuse`, `GET /ohs/inspections/export.csv` | Pending (M2) |
| 5 | `event-notification` & `insiden` | `index.php`, `list.php`, `input.php`, `edit.php`, `detail.php`, `public_report.php` (QR), `sop_procedure.php`, `api/save_incident.php`, `workflow.php`, `approval_api.php`, `action_plan_api.php`, `export_bulletin.php`, `export_excel.php`, `export_pdf.php` | `GET /ohs/incidents`, `POST /ohs/incidents`, `GET /ohs/incidents/:id`, `POST /ohs/incidents/:id/rca`, `POST /ohs/incidents/:id/actions`, `GET /ohs/incidents/export.csv` | Pending (M2) |
| 6 | `risk-register` | `index.php`, `input.php`, `edit.php`, `config.php`, `cow_setup.php`, `export_pdf.php` + 6 methodologies (`hiradc`, `jsa`, `jha`, `ibapr`, `bowtie`, `hazop`) | `GET /ohs/risk-register`, `POST /ohs/risk-register`, `GET /ohs/risk-register/:methodology` | Pending (M3) |
| 7 | `emergency` | `index.php`, `erp_form.php`, `api.php` (Emergency drills & ERP forms) | `GET /ohs/emergency`, `POST /ohs/emergency/drills`, `POST /ohs/emergency/erp` | Pending (M3) |
| 8 | `environment` | `index.php`, `api.php` (waste, energy/water/genset, chemical/SDS, noise/pH/spill, weekly report), `api_iot.php` | `GET /ohs/environment`, `POST /ohs/environment/logs` | Pending (M3) |
| 9 | `safety-moment` & `threads` | `index.php`, `threads/api.php` (Safety Moment feed, polls, bookmarks, likes, comments, reports) | `GET /ohs/safety-moment`, `POST /ohs/safety-moment`, `POST /ohs/safety-moment/:id/like` | Pending (M3) |
| 10 | `calendar` | `index.php`, `api/get_events.php`, `save_list.php`, `save_note.php`, `save_task.php`, `toggle_task.php` | `GET /ohs/calendar`, `POST /ohs/calendar/tasks` | Pending (M3) |
| 11 | `training` | `index.php`, `compliance.php`, `matrix.php`, `manage_trainings.php`, `verify_card.php` (CR80 QR), `export_excel.php`, `export_pdf.php` | `GET /ohs/training`, `POST /ohs/training`, `GET /ohs/training/verify/:badge` | Pending (M3) |
| 12 | `indicator` & `kpi` | `leading.php`, `lagging.php`, `monthly_report.php`, `wisdom.php`, `kpi/inspectionreport.php`, `activityreport.php`, `my_actions.php`, `export_ppt.php` | `GET /ohs/indicators`, `GET /ohs/kpi` | Pending (M3) |
| 13 | `notifications` | `index.php`, `api/create_notification.php`, `mark_read.php`, `mark_all_read.php` | `GET /ohs/notifications`, `POST /ohs/notifications/read-all` | Pending (M3) |
| 14 | `ai-agent` | `index.php`, `print_report_pdf.php`, `api/action.php` (Superadmin-gated AI Copilot) | `GET /ohs/ai-copilot`, `POST /ohs/ai-copilot/query` | Pending (M3) |
| 15 | `user`, `users`, `settings`, `help`, `ecosystem`, `api` | Profile, 2FA, devices, SSO module access, SMTP settings, Help Desk, Global Search, Ecosystem Launcher | `/settings/*`, `/profile`, `/ohs/users`, `/api/v1/search` | Partial (`/settings/license` done) |

---

## 2. PostgreSQL Tables & RLS Strategy (`zh-ohs`)

Every table enforces `tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE` and PostgreSQL Row-Level Security (`tenant_id = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid`).

| Domain | Legacy MySQL Tables | Target PostgreSQL Tables | Migration |
|---|---|---|---|
| Core Tenants & IAM | `sso_users`, `roles`, `user_roles`, `login_history` | `tenants`, `sso_users`, `license_records`, `security_audit_logs` | `0001_sso_and_license.sql` |
| Hazard | `hazard_report`, `hazard_actions`, `hazard_attachments` | `ohs_hazards` | `0002_ohs_core.sql` |
| Permit to Work | `permit_submissions`, `permit_approvals`, `permit_gas_tests`, `permit_loto_isolations`, `permit_attachments`, `permit_transmittals` | `ohs_permits`, `ohs_permit_approvals` | `0002_ohs_core.sql` + `0003_ohs_ptw_inspection_incident.sql` |
| Inspection & Pre-Use | `preuse_general_inspections`, `weekly_hse_inspections`, `inspeksi_apd`, `5r_inspections`, `kpi_inspections` | `ohs_inspections`, `ohs_preuse_inspections` | `0003_ohs_ptw_inspection_incident.sql` |
| Incident & 5-Why RCA | `insiden`, `insiden_action_plan`, `insiden_workflow`, `investigasi`, `biaya_insiden` | `ohs_incidents`, `ohs_incident_rca`, `ohs_incident_actions` | `0003_ohs_ptw_inspection_incident.sql` |
| Risk Register | `risk_register_meta`, `hiradc_*`, `jsa_*`, `jha_*`, `ibapr_*`, `bowtie_*`, `hazop_*` | `ohs_risk_registers` | `0004_ohs_extended.sql` (planned) |
| Emergency, Environment, Safety Moment, Calendar, Training, Notifications | `emergency_*`, `env_*`, `safety_moment_*`, `calendar_*`, `training_*`, `notifications` | `ohs_emergency_drills`, `ohs_env_logs`, `ohs_safety_moments`, `ohs_calendar_tasks`, `ohs_training_records`, `ohs_notifications` | `0004_ohs_extended.sql` (planned) |

---

## 3. Roles, Permissions & Approval Matrix

| Capability | Allowed Roles |
|---|---|
| `isSuperadmin` | `Superadmin`, `admin` |
| `isAdmin` | `Superadmin`, `Admin`, `HSE Manager`, `admin` |
| `isHSE` | `Superadmin`, `HSE Manager`, `HSE Officer`, `HSE Engineer`, `Safetyman` |
| `canManageHazard` | `Superadmin`, `HSE Manager`, `HSE Officer`, `HSE Engineer`, `Safetyman` |
| `canDeleteHazard` | `Superadmin` |
| `canExport` | `Superadmin`, `HSE Manager`, `HSE Officer`, `HSE Engineer` |
| `canSeeAllProjects` | `Superadmin`, `Direktur`, `Manager Area`, `HSE Corporate Manager`, `HSE Manager` |
| **PTW Multi-Level Approval** | `Low => Level 1`, `Medium => Level 2`, `High => Level 3`, `Extreme => Level 4` |

---

## 4. Export Endpoints (CSV / Excel / Printable PDF)

All export endpoints remain accessible even during **License Read-Only Lock** so clients never lose access to their compliance records:
- `GET /ohs/hazards/export.csv`
- `GET /ohs/permits/export.csv`
- `GET /ohs/inspections/export.csv`
- `GET /ohs/incidents/export.csv`
- Printable HTML/PDF views (`?print=1`) for Hazard, Permit-to-Work, Pre-Use Inspection, and Incident Bulletin.

---

## 5. Flutter Mobile REST API Contract (`/api/v1/ohs/*` & `/api/mobile/v1/*`)

Must remain 100% JSON field-compatible with `zeroharm-mobile` / `teras360-mobile`:

1. **Auth (`auth.php`)**:
   - `POST /api/mobile/v1/auth/login` -> `{ ok, access_token, refresh_token, expires_in, auth_source, user: { id, username, full_name, email, role, position, division, badge_id, id_proyek, site_name, phone, avatar_url, two_factor_enabled } }`
   - `POST /api/mobile/v1/auth/refresh`, `POST /api/mobile/v1/auth/logout`, `POST /api/mobile/v1/auth/register_request`
2. **Dashboard (`dashboard.php`)**:
   - `GET /api/mobile/v1/dashboard` -> `{ ok, site, period, range, kpis, my_kpi, sidebar_counts, preventive_counts, series_6m, top3_energy, recent_events, recent_activities, recent_hazards }`
3. **Hazards (`hazards.php`)**:
   - `GET /api/mobile/v1/hazards` -> `{ ok, period, total, open_count, closed_count, closure_rate, risk_dist, top3_energy, open, closed, my_hazards, locations }`
   - `POST /api/mobile/v1/hazards` -> `{ ok, id_hazard, nomor_hazard, photo_file, message }`
   - `POST /api/mobile/v1/hazards/close` -> `{ ok, id_hazard, status, closure_photo, message }`
4. **Control of Work (`cow.php`)**:
   - `GET/POST /api/mobile/v1/cow?type=permits` -> `{ ok, total, breakdown: { cold, wah, hot }, heatmap, permits: [{ id, number, shift, work, location, type, owner, start, status }] }`
   - `GET/POST /api/mobile/v1/cow?type=incidents` -> `{ ok, zero_lti_days, ltif, trir, nm_fac_count, open_icam, incidents: [{ id, number, date, type, title, location, status }] }`
5. **Pre-Use & Periodic Inspection (`preuse.php`)**:
   - `GET/POST /api/mobile/v1/preuse` -> `{ ok, modules, periodic }`
6. **Explore Feed (`explore.php`)**, **Training Wallet (`wallet.php`)**, **Profile & 2FA (`profile.php`)**.
