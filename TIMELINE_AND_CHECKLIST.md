# ZeroHarm Enterprise Suite (`zeroharm-rust`) - Project Timeline & GitHub Progress Checklist

- **Target Sprint:** 14 December 2026 - 13 January 2027 (30 Days / 4 Weeks)
- **Target Stack:** Rust (`Axum 0.8` + `Tokio` + `SQLx 0.8` PostgreSQL 16/17 + `Askama`)
- **Commercial Hub:** `zeroharm.tech` (Next.js 15 + React 19 + Node.js/TS)
- **Design Standard:** `DESIGN.md` + `AGENTS.md` (100% Anti-Slop & ZeroHarm visual parity)

---

## Milestone Summary

| Milestone                                   | Target Date | Status | Definition of Done                                                                                                                                                                                           |
| :------------------------------------------ | :---------: | :----: | :----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **M0 - Docs & Clean Repo Structure**        | 2026-12-14  |  DONE  | `DESIGN.md`, `PRD.md`, `AGENTS.md`, `TIMELINE_AND_CHECKLIST.md`, and 8-crate directory tree ready for GitHub.                                                                                                |
| **M1 - Prototype v0.1 & License Engine**    | 2026-12-16  |  DONE  | Rust + PostgreSQL active locally, `cargo check` 0 errors, `cargo test` 5/5 passed, Ed25519 `.zhlic` + `/settings/license`, `/login`, `/ohs` KPI & Hazard CRUD live.                                          |
| **M2 - `zh-sso` & `zh-ohs` Core**           | 2026-12-20  |  DONE  | Local DB auth (`bcrypt` -> `Argon2id`) + Google/Microsoft OAuth + RFC 6238 TOTP 2FA + OTP + Signed SSO from `zeroharm.tech` + PTW, Inspection & Incident 5-Why RCA active.                                   |
| **M3 - `zh-ohs` Full + Flutter API**        | 2026-12-27  |  DONE  | All OHS sub-modules migrated with PostgreSQL RLS (`0002`–`0005`), CSV exports, & Flutter REST API `/api/mobile/v1/*` + `/api/v1/ohs/*` verified by unit tests.                                               |
| **M4 - `zh-hrms` & `zh-csms`**              | 2027-01-03  |  DONE  | Employees, Roster 2:1 / 3-Shift, Attendance + `face-service` bridge, CSMS Contractors, Certificates, public `/csms/verify/{code}`, Safety Plans, `ml` bridge, & Flutter `/api/v1/hrms/*` + `/api/v1/csms/*`. |
| **M5 - `zh-ops`, License Issuer & Release** | 2027-01-13  |  DONE  | All 7 ops modules + SUMMIT complete, Ed25519 License Issuer added in `zeroharm.tech`, OWASP/RLS audit 31/31 tables passed, release binary compiled & tagged `v1.0.0`.                                        |

---

## Master Task Checklist (GitHub Tracked)

### Phase 0 - Foundation & Documentation (Target: 2026-12-14)

- [x] Create clean 8-crate directory tree (`zh-core`, `zh-db`, `zh-sso`, `zh-ohs`, `zh-hrms`, `zh-csms`, `zh-ops`, `zh-server`)
- [x] Write `DESIGN.md` (100% ZeroHarm/TERAS360 tokens + Anti-Slop craft rules)
- [x] Write `PRD.md` & `AGENTS.md` (Security, PostgreSQL RLS, & Anti-Slop guardrails)
- [x] Create `TIMELINE_AND_CHECKLIST.md` for GitHub tracking
- [x] Initialize Git repository (`git init`, `.gitignore`) and push initial commit to GitHub

### Week 1 - Prototype v0.1, License Engine & `zh-sso` (Target: 2026-12-14 to 2026-12-20)

- [x] Install native Rust toolchain (`rustc 1.100.1` + WinLibs MinGW-w64) and PostgreSQL 17 on Windows
- [x] Initialize root `Cargo.toml` workspace + `.env.example` (`cargo check --workspace` 0 errors, `cargo test --workspace` 5/5 passed)
- [x] Build `zh-core`: Config loader, `Argon2id` + legacy `bcrypt` verifier, HMAC session, and **Ed25519 Enterprise License Engine**
- [x] Build Ed25519 CLI keygen & `.zhlic` signer tool (`crates/zh-server/src/bin/zh_keygen.rs`)
- [x] Build `zh-db`: PostgreSQL `SQLx` pool + migrations `0001_sso_and_license.sql` & `0002_ohs_core.sql` with **Row-Level Security (RLS)**
- [x] Build `zh-sso`: `/login` (PostgreSQL RLS + `bcrypt`->`Argon2id`), `/logout`, `/auth/google`, `/auth/microsoft`, `/auth/sso/handoff`, `/settings/security` (RFC 6238 TOTP 2FA), & 6-digit OTP helper
- [x] Build `/settings/license` page (license metadata, domain lock, instant hot-reload upload `.zhlic`)
- [x] Build `DESIGN.md` App Shell (Light/Dark, Anti-Slop) + Prototype `/ohs` (KPI `TRIR`, `Safe Man-Hours`, `Open Hazards`, `Active PTW`, and Hazard CRUD)

### Week 2 - Complete `zh-ohs` & Mobile REST API (Target: 2026-12-21 to 2026-12-27)

- [x] Generate `docs/parity-manifests/ohs.md` covering all 21 sub-modules from `zeroharm/dashboard-k3`
- [x] Migrate Permit-to-Work (`permit`), Inspection (`inspection`), and Incident + 5-Why RCA (`insiden`) with PostgreSQL RLS (`0003_ohs_ptw_inspection_incident.sql`) & CSV exports
- [x] Migrate Risk Register (`risk-register`), Emergency, Environment, and Safety Moment with PostgreSQL RLS (`0004_ohs_risk_emergency_env_moment.sql`)
- [x] Migrate Safety Calendar (`calendar`), Training, KPI/Indicator, Notifications, Threads, and AI Copilot (`0005_ohs_calendar_training_kpi_notif_rbac.sql`)
- [x] Migrate Users/RBAC & Settings + CSV report exports (`/ohs/users`, `/ohs/hazards/export.csv`, `/ohs/permits/export.csv`, `/ohs/training/export.csv`)
- [x] Verify `/api/v1/ohs/*` & `/api/mobile/v1/*` JSON contracts match `zeroharm-mobile` (Flutter) (`crates/zh-server/src/mobile_api.rs` + contract unit test)

### Week 3 - `zh-hrms` & `zh-csms` (Target: 2026-12-28 to 2027-01-03)

- [x] Generate `docs/parity-manifests/hrms.md` and PostgreSQL HRMS migrations (`0006_hrms_core.sql` with RLS)
- [x] Build `zh-hrms`: Employee master, 2:1 / 3-Shift Roster, Attendance, and `face-service` HTTP bridge
- [x] Generate `docs/parity-manifests/csms.md` and PostgreSQL CSMS migrations (`0007_csms_core.sql` with RLS)
- [x] Build `zh-csms`: Contractor pre-qualification, Certificates & public `/csms/verify/{code}`, Safety Plan, and `ml` HTTP bridge
- [x] Verify `/api/v1/hrms/*` and `/api/v1/csms/*` JSON contracts for Flutter

### Week 4 - `zh-ops`, License Issuer, Linux Provisioning & Release (Target: 2027-01-04 to 2027-01-13)

- [x] Migrate `zh-ops` Part 1: ISO Audit (`audit`), ISO Document Center (`document_center` on PostgreSQL), and IT Service Desk (`it_desk`) (`0008_ops_suite.sql` with RLS)
- [x] Migrate `zh-ops` Part 2: Project Control (`project_control`), Logistic & Fleet (`logistic`), Material & PPE (`material_control`), HSE E-Learning LMS (`e-learning`), & SUMMIT Launcher (`/summit`)
- [x] Add **Ed25519 License Generator & Revoke** panel in `zeroharm.tech/zh-ops-9x7k/console/licenses` + client license tracker API in `/api/portal/licenses`
- [x] Create Linux deployment kit templates: `scripts/provision-client.sh`, `Caddyfile.template`, `nginx-client.conf.template`, `zh-client.service` (`systemd`), plus optional `Dockerfile` & `docker-compose.yml`
- [x] Run Feature Parity QA + OWASP / PostgreSQL RLS security audit (0 SQL `format!()`, 31/31 tenant tables RLS enabled, 0 Anti-Slop violations, 14/14 tests passed)
- [x] Compile optimized release binary (`cargo build --release`) and publish GitHub release tag `v1.0.0`
