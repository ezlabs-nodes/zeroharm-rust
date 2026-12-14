# ZeroHarm Enterprise Suite (`zeroharm-rust`)

High-assurance, memory-safe **Occupational Health & Safety (OHS)**, **HRMS**, **CSMS**, and **Industrial Operations** platform built in **Rust (`Axum 0.8` + `Tokio` + `SQLx 0.8` PostgreSQL + `Askama`)**.

## Architecture Highlights

- **Single Release Binary (Anti-Copy):** Compiles into a standalone Linux binary (`zh-server`) with zero exposed source code on client VPS or on-premise servers.
- **Enterprise Licensing (Ed25519):** Asymmetric `.zhlic` verification with domain lock, optional machine fingerprint, module feature gating, 7-day grace period, read-only export mode, and instant hot-reload at `/settings/license`.
- **PostgreSQL Security:** Parameterized `SQLx` queries, **Row-Level Security (RLS)** tenant isolation, and `Argon2id` password hashing (with transparent legacy `bcrypt` verification & upgrade).
- **Design Discipline:** Strictly governed by [`DESIGN.md`](./DESIGN.md) and [`AGENTS.md`](./AGENTS.md) (100% ZeroHarm visual tokens + Anti-Slop craft).

## Project Documentation & Live Tracking

- **Master PRD:** [`PRD.md`](./PRD.md)
- **Design System & Anti-Slop Rules:** [`DESIGN.md`](./DESIGN.md) · [`AGENTS.md`](./AGENTS.md)
- **30-Day Timeline & Progress Checklist:** [`TIMELINE_AND_CHECKLIST.md`](./TIMELINE_AND_CHECKLIST.md)

## Cargo Workspace Layout

| Crate | Purpose |
| :--- | :--- |
| `crates/zh-core` | Config, `Argon2id` password engine, JWT, **Ed25519 License Engine** |
| `crates/zh-db` | PostgreSQL `SQLx` pool, RLS tenant helpers, shared models |
| `crates/zh-sso` | Centralized IAM (`/login`, HttpOnly sessions, CSRF, 2FA, SSO handoff) |
| `crates/zh-ohs` | **Occupational Health & Safety** (KPI Dashboard, Hazard, PTW, Inspection, Incident, Risk) |
| `crates/zh-hrms` | **Human Resource Management System** (Employees, Roster, Attendance) |
| `crates/zh-csms` | **Contractor Safety Management System** (Contractors, Certificates, Verify) |
| `crates/zh-ops` | Audit, Document Center, E-Learning LMS, Logistic, Material, Project, IT Desk |
| `crates/zh-server` | Main Axum HTTP binary entrypoint & security middleware |
