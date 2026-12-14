# Master PRD v3.1: ZeroHarm Enterprise Suite (`zeroharm-rust`) — Current Phase, Zero-Data-Loss DB Migration & Post-Release Roadmap

- **Project Directory:** `c:\laragon\www\zeroharm-rust`
- **GitHub Repository:** `https://github.com/ezlabs-nodes/zeroharm-rust.git` (branch `main`, tag `v1.0.0`)
- **Commercial Hub & License Issuer:** `c:\laragon\www\zeroharm-commercil` (`zeroharm.tech`)
- **Target Stack:** Rust (`Axum 0.8` + `Tokio` + `SQLx 0.8` PostgreSQL 17 + `Askama`)
- **Version:** 3.1 (Post-v1.0.0 Authoritative Execution Blueprint + Zero-Data-Loss Migration Plan)
- **Date:** 14 December 2026

---

## 1. Posisi Fase Saat Ini (Current Phase Status)

Saat ini proyek berada di **akhir Fase Build v1.0.0 (100% — 30/30 Checklist M0–M5 Selesai)** dan memasuki **Fase 6 (v1.1 — Live Local QA, Production Hardening, & VPS Go-Live)**.

```mermaid
flowchart LR
    P0["Fase 0–5 (M0–M5)<br/>Build Core v1.0.0<br/>DONE (100%)"] --> P6["Fase 6 (v1.1)<br/>Live PG17 QA &<br/>Flutter E2E (NEXT)"]
    P6 --> P7["Fase 7 (v1.2)<br/>R2 Storage, PDF,<br/>SMTP/WA & VPS Live"]
    P7 --> P8["Fase 8 (v2.0)<br/>Multi-Client Scale &<br/>teras360 Parity"]
```

| Fase / Milestone | Status | Ringkasan Pencapaian / Target |
| :--- | :---: | :--- |
| **M0 — Docs & Repo Structure** | **DONE** | 8 crate workspace, `DESIGN.md`, `AGENTS.md`, `TIMELINE_AND_CHECKLIST.md`. |
| **M1 — Prototype v0.1 & Ed25519 License** | **DONE** | Rust `1.100.1` (`rustup`), MinGW, PostgreSQL `17.12`, Ed25519 `.zhlic`, `zh-keygen`, `/settings/license`. |
| **M2 — `zh-sso` & OHS Core** | **DONE** | DB Auth RLS (`bcrypt` -> `Argon2id`), RFC 6238 TOTP 2FA, Signed SSO handoff, Google/Microsoft OAuth, OTP, PTW 1–4 level, Inspection, Incident 5-Why RCA. |
| **M3 — `zh-ohs` Full + Flutter API** | **DONE** | Risk Register, Emergency, Environment, Safety Moment, Calendar, Training Matrix, KPI/Indicators, Notifications, Users/RBAC, AI Copilot, `/api/mobile/v1/*`. |
| **M4 — `zh-hrms` & `zh-csms`** | **DONE** | Employees, Roster 2:1 / 3-Shift, Attendance + `face-service` bridge, CSMS PQ, Certificates + public `/csms/verify/{code}`, Safety Plans, `ml` bridge, Flutter APIs. |
| **M5 — `zh-ops`, License Issuer & v1.0.0** | **DONE** | 7 modul `zh-ops` + SUMMIT Launcher (`/summit`), Ed25519 License Issuer di `zeroharm.tech`, OWASP/RLS audit (31/31 tabel RLS), release binary `zh-server.exe` & tag `v1.0.0`. |
| **Fase 6 (v1.1) — Live Local E2E QA** | **NEXT** | Setup `.env` + DB `zeroharm_dev` lokal, uji live migrasi `0001`–`0008`, uji browser & Flutter `zeroharm-mobile` secara end-to-end. |
| **Fase 7 (v1.2) — Production Hardening & VPS** | **PLANNED** | Upload foto R2/S3, pengiriman SMTP/WA OTP live, cetak PDF formal, migrator MySQL -> PostgreSQL, deploy live ke VPS Ubuntu 24.04. |
| **Fase 8 (v2.0) — Scale & `teras360` Parity** | **PLANNED** | Onboarding klien multi-tenant `<30s`, backup `pg_dump` otomatis harian, dan migrasi opsional `teras360`. |

---

## 2. Baseline Sistem yang Sudah Terbangun (`v1.0.0`)

### A. Arsitektur 8 Crate Rust (`cargo test` 14/14 passed, `cargo build --release` 0 error)
- `zh-core`: Config loader, `Argon2id` + legacy PHP `bcrypt` verifier, HMAC session, Ed25519 License Engine (Domain Lock, Machine Hash, Trial/Subscription/Perpetual, 7-day Grace Period, Read-Only Export Lock).
- `zh-db`: SQLx PostgreSQL pool, embedded migration runner (`0001`–`0008`), `ensure_tenant`, `set_rls_tenant`.
- `zh-sso`: Local DB auth + transparent `bcrypt` -> `Argon2id` upgrade, RFC 6238 TOTP 2FA, Signed SSO handoff dari `zeroharm.tech`, Google OAuth, Microsoft Entra ID, 6-digit OTP helper.
- `zh-ohs`: Dashboard KPI jujur, Hazard CRUD + CSV, PTW multi-level approval (1–4) + CSV, Inspections, Incidents + 5-Why RCA, Risk Register (HIRADC/JSA/JHA/IBAPR/BowTie/HAZOP), Emergency, Environment, Safety Moment, Calendar, Training Matrix + CSV, KPI Indicators, Notifications, Users/RBAC, AI Copilot.
- `zh-hrms`: Master Karyawan, Roster 2:1 (14/7) & 3-Shift, Attendance, `face-service` HTTP bridge.
- `zh-csms`: Contractor Pre-Qualification (A/B/C), Certificates + public QR verify (`/csms/verify/{code}`), Safety Plans, `ml` HTTP bridge.
- `zh-ops`: ISO Audit, ISO Document Center, IT Service Desk, Project Control, Logistic & Fleet, Material & PPE Warehouse, HSE E-Learning LMS, & SUMMIT Launcher (`/summit`).
- `zh-server`: Single release binary (`zh-server.exe` + `zh-keygen.exe`), Flutter REST API (`/api/mobile/v1/*`, `/api/v1/ohs/*`, `/api/v1/hrms/*`, `/api/v1/csms/*`, `/api/v1/ops/*`).

### B. Keamanan & Kepatuhan Terverifikasi
- **PostgreSQL Row-Level Security (RLS):** 31/31 tabel tenant aktif RLS (`app.current_tenant_id`).
- **Zero SQL Injection (`format!()`):** 0 temuan di seluruh crate Rust.
- **Anti-Slop (`DESIGN.md`):** 0 pelanggaran CSS/HTML, Light/Dark mode tokens TERAS360/ZeroHarm terjaga.

---

## 3. Protokol Migrasi Database 100% Zero-Data-Loss (`teras360` / `zeroharm` MySQL -> PostgreSQL 17)

1. **Full Schema Discovery (`docs/db-migration-manifest.md`):** Scan `INFORMATION_SCHEMA.TABLES` & `COLUMNS` seluruh DB MySQL (`k3`, `hris`, `sso`, `csms`, `risk_assesment`, `audit`, `ops`, `teras360`) agar 0 tabel tertinggal.
2. **Complete Parity Schema (`migrations/0009_legacy_parity_tables.sql`):** Tambahkan seluruh sub-tabel detail lama (attachments, gas test, LOTO, 6 metodologi Risk Register, biaya insiden, MCU/payroll/leave HRMS, login history SSO) dengan `tenant_id` + RLS.
3. **Idempotent ETL Migrator (`scripts/migrate_mysql_to_pg.py`):** Migrasi 100% data historis MySQL -> PostgreSQL 17 secara idempotent + pertahankan `bcrypt` PHP untuk upgrade transparan ke `Argon2id`.
4. **Automated Parity Verification Gate:** Validasi otomatis `mysql_count == pg_count` di setiap tabel sebelum cutover; DB MySQL lama tetap disimpan sebagai backup *read-only*.

---

## 4. Rencana Eksekusi Berikutnya (Fase 6 & Fase 7)

### Fase 6 — v1.1 Live Local QA & Schema Audit (Target: 2–3 Hari)
- [ ] Push final commit `c82ec41` + tag `v1.0.0` ke GitHub (`git push origin main v1.0.0`) & push License Issuer di `zeroharm-commercil`
- [ ] Setup `.env` lokal + buat database `zeroharm_dev` di PostgreSQL 17
- [ ] Generate keypair Ed25519 + `license.zhlic` lokal menggunakan `zh-keygen.exe`
- [ ] Jalankan `zh-server.exe` live di `http://127.0.0.1:8080`, verifikasi migrasi `0001`–`0008` & seluruh alur UI (Login, SUMMIT, OHS, HRMS, CSMS, Ops, 2FA, License hot-reload)
- [ ] Jalankan audit 100% skema MySQL `zeroharm` & `teras360` -> hasilkan `docs/db-migration-manifest.md`
- [ ] Uji aplikasi Flutter `zeroharm-mobile` terhadap `/api/mobile/v1/*`

### Fase 7 — v1.2 Zero-Data-Loss Migration, Hardening & VPS Go-Live (Target: 5–7 Hari)
- [ ] Tambah `migrations/0009_legacy_parity_tables.sql` untuk 100% sub-tabel detail MySQL lama
- [ ] Bangun & uji *dry-run* `scripts/migrate_mysql_to_pg.py` + verifikasi otomatis `mysql_count == pg_count` untuk 100% tabel
- [ ] Implementasi upload foto bukti lapangan (Hazard, Inspection, Incident, Avatar) ke Cloudflare R2 / S3
- [ ] Aktivasi pengiriman Email SMTP & WhatsApp Gateway untuk OTP dan notifikasi approval PTW
- [ ] Template cetak PDF formal untuk Hazard Report, Permit-to-Work, & Incident Bulletin
- [ ] Deploy produksi ke VPS Ubuntu 24.04 menggunakan `scripts/provision-client.sh` + Caddy/Nginx Auto-SSL + `systemd`
- [ ] Aktifkan `ZH_LICENSE_PRIVATE_KEY_B64` di server `zeroharm.tech` dan uji penerbitan `.zhlic` klien pertama dari `/zh-ops-9x7k/console/licenses`
