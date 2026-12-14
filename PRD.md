# Master PRD: ZeroHarm Enterprise Suite (Rust + PostgreSQL + Enterprise Licensing + Server Specs)

- **Project Directory:** `c:\laragon\www\zeroharm-rust`
- **Focused Scope:** 100% Focused on Commercial **ZeroHarm Enterprise Suite** (`c:\laragon\www\zeroharm` reference). Legacy `teras360` is intentionally untouched during this 1-month build.
- **Commercial Hub & License Issuer:** `c:\laragon\www\zeroharm-commercil` (`zeroharm.tech` on Next.js 15 + React 19 + Node.js/TS)
- **Target Stack:** Rust (`Axum 0.8` + `Tokio` + `SQLx 0.8` **PostgreSQL 16/17** + `Askama` HTML Templates)
- **Version:** 2.2 (Authoritative Execution Blueprint)
- **Date:** 14 December 2026

---

## 1. Global Crate & Module Architecture

- `zh-core` - Shared config, error types, `Argon2id`, JWT, **Ed25519 Enterprise License Engine** (Domain Lock, Machine Fingerprint, Module Gating, Grace Period, Read-Only Export Lock, Hot-Reload), PDF/CSV helpers
- `zh-db` - PostgreSQL `SQLx` pool, **Row-Level Security (RLS)** tenant context, shared models
- `zh-sso` - Centralized IAM (Local, Google OAuth, Microsoft Entra ID, OTP Email/WA, TOTP 2FA, Signed SSO from `zeroharm.tech`)
- `zh-ohs` - **Occupational Health & Safety** (Dashboard KPI TRIR/LTIFR, Hazard, PTW, Inspection, Incident, Risk Register, Emergency, Environment, Safety Calendar, Training, Notifications, Users/RBAC)
- `zh-hrms` - **Human Resource Management System** (Employees, 2:1 / 3-Shift Roster, Attendance, `face-service` bridge)
- `zh-csms` - **Contractor Safety Management System** (Pre-qualification, Certificates, QR Verify, Safety Plan, `ml` bridge)
- `zh-ops` - ISO Audit, ISO Document Center (PostgreSQL), HSE E-Learning LMS, Logistic & Fleet, Material & PPE Warehouse, Project Control, IT Service Desk, SUMMIT Launcher
- `zh-server` - Single Axum release binary entrypoint, router assembly, License/CSP/CSRF/Rate-Limit middleware

---

## 2. Enterprise Licensing Specification (Ed25519)

- **Asymmetric Security:** Private key stays strictly on `zeroharm.tech` Admin Console; public key is compiled into `zh-server`. Tampering 1 byte invalidates `.zhlic`.
- **License Tiers:** `TRIAL` (7/14d with remote revoke), `SUBSCRIPTION` (Annual/Monthly with 7-day grace period), `PERPETUAL` (1x On-Premise, offline-tolerant, domain + machine-hash bound, AMC 18%/yr update tracker).
- **Graceful Lifecycle:** Clean white-label while active -> Admin-only reminder at H-30/14/7/1 -> 7-day full-operation Grace Period (never blocks frontline PTW/safety) -> Read-Only Export Lock after H+7 (clients can always export SQL/CSV/PDF and hot-reload a renewed `.zhlic` at `/settings/license`).

---

## 3. Production Server, Docker Strategy & Reverse Proxy Specification

- **Docker Strategy:** **No Docker required** on Windows dev (use native `rustup` + PostgreSQL 16/17 to avoid heavy WSL2 overhead) or on your Multi-Client SaaS VPS (run native Linux `zh-server` binary via `systemd` for minimal RAM usage: 10-25 clients per 8 GB VPS). Provide optional `Dockerfile` (~25 MB multi-stage) + `docker-compose.yml` strictly for Enterprise On-Premise clients whose IT teams mandate container deployment.
- **OS:** Ubuntu 24.04 LTS (64-bit).
- **Reverse Proxy:** **Caddy** (automatic HTTPS for fast multi-client provisioning) or **Nginx** (corporate/on-premise standard with Certbot SSL), proxying HTTPS `443` -> internal `127.0.0.1:8080`.
- **Multi-Client Provisioning:** Automated `<30s` `scripts/provision-client.sh` creates isolated PostgreSQL DB, runs `sqlx` migrations, signs `license.zhlic`, sets up `systemd` service, and enables auto-SSL.
- **DNS Separation:** `zeroharm.tech` Next.js runs on Linux VPS (`A-Record`), while `noreply@zeroharm.tech` & `support@zeroharm.tech` remain untouched on existing mail server (`MX-Record`).
- **Firewall:** UFW allowing only `80/443/SSH (key-only)` + Cloudflare Proxy; PostgreSQL `5432` and Rust `8080` strictly bound to `127.0.0.1`.
- **Hardware Sizing:**
  - **Starter (<= 250 workers, 1 site):** 2 vCPU (AMD EPYC / Intel Xeon), 2 GB RAM, 40-50 GB NVMe SSD.
  - **Growth (250-1,500 workers, 2-5 sites + `face-service`):** 4 vCPU, 4-8 GB RAM, 80-160 GB NVMe SSD (+ Cloudflare R2 / S3 for field photos).
  - **Enterprise (1,500-10,000+ workers):** 8 vCPU, 16-32 GB RAM, 250-500 GB NVMe RAID-10 + off-site daily `pg_dump` backups.
- **Recommended Regions:** Jakarta (Biznet Gio / IDCloudHost / Nevacloud for UU PDP & `<15ms` latency) or Singapore (Vultr / DigitalOcean / Hetzner).

---

## 4. 4-Week Execution Schedule

1. **Week 1 (Days 1-7):** Verify/install Rust & PostgreSQL, initialize Cargo workspace (`zh-core` + Ed25519 License Engine + `/settings/license`, `zh-db`, `zh-sso`), build shared `DESIGN.md` App Shell, and launch initial `zh-ohs` (Dashboard KPI + Hazard + PTW).
2. **Week 2 (Days 8-14):** Complete all remaining `zh-ohs` sub-modules + Flutter REST API + PDF/CSV exports.
3. **Week 3 (Days 15-21):** Build `zh-hrms` & `zh-csms`.
4. **Week 4 (Days 22-30):** Build `zh-ops` (7 modules), add Ed25519 License Issuer in `zeroharm.tech/zh-ops-9x7k/console`, create Nginx/Caddy/systemd/Docker deploy configs, run parity QA, and compile single Linux release binary.
