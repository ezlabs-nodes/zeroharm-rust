# Master PRD v2.5: ZeroHarm Enterprise Suite (`zeroharm-rust`) — Architecture, Licensing, VPS Strategy, Prototype & GitHub Project Timeline

- **Direktori Proyek:** `c:\laragon\www\zeroharm-rust` (tersinkron dengan `PRD.md`, `DESIGN.md`, `AGENTS.md`, & `TIMELINE_AND_CHECKLIST.md`)
- **Fokus Ruang Lingkup:** **100% Fokus pada Produk Komersial ZeroHarm (`c:\laragon\www\zeroharm`)** — **TIDAK memigrasi `teras360` dulu** (hemat waktu & token; `teras360` menyusul setelah `zeroharm-rust` matang & live).
- **Website Komersial & License Issuer (Tetap):** `c:\laragon\www\zeroharm-commercil` (`zeroharm.tech` — Next.js 15 + React 19 + Node.js/TS)
- **Target Stack:** **Rust (`Axum 0.8` + `Tokio` + `SQLx 0.8` PostgreSQL 16/17 + `Askama` HTML Templates)**
- **Periode Sprint:** **14 Desember 2026 – 13 Januari 2027 (30 Hari / 4 Minggu)**

---

## 1. Keputusan Arsitektur & Penamaan Global Resmi

1. **`teras360` Tidak Disentuh Dulu:** Tetap berjalan aman apa adanya. Fokus penuh pada **`zeroharm-rust`** yang bersih, modern, dan siap dijual ke klien dedicated B2B.
2. **Penamaan Global Resmi (Siap Go-Global):**
   - **`zh-ohs`** — **Occupational Health & Safety** (flagship modul K3 / ISO 45001 / SMKP).
   - **`zh-hrms`** — **Human Resource Management System** (karyawan, roster 2:1 / 3-shift, face attendance).
   - **`zh-csms`** — **Contractor Safety Management System** (evaluasi & sertifikasi kontraktor).
   - **`zh-ops`** — **Operations & Governance Modules** (ISO Audit, ISO Document Center, HSE E-Learning LMS, Logistic & Fleet, Material & PPE Warehouse, Project Control, IT Service Desk, SUMMIT).
   - **`zh-sso`** — **Centralized IAM** (Local, Google OAuth, Microsoft Entra ID, OTP Email/WA, TOTP 2FA, JWT untuk `zeroharm-mobile`, & Signed SSO dari `zeroharm.tech`).
   - **`zh-core`** — Core Config, `Argon2id`, PDF/CSV, & **Ed25519 Enterprise License Engine**.
3. **Desain 100% Terjaga + Anti-Slop (`DESIGN.md` & `AGENTS.md`):** Token warna ZeroHarm/TERAS360, `Plus Jakarta Sans` + `IBM Plex Mono`, `tabular-nums`, `100dvh`, `44x44px` touch targets, tanpa neon/glow/pulse/emoji/em-dash.

---

## 2. Strategi Docker, Multi-Client VPS, & Posisi `zeroharm.tech`

- **Docker:** **TIDAK WAJIB** di Windows (pakai Native Rust `rustup` + PostgreSQL 16/17 Windows agar ringan) dan **TIDAK WAJIB** di VPS Multi-Client Anda (pakai Native Linux Binary `zh-server` via `systemd` agar super irit RAM). Tetap disediakan `Dockerfile` (~25 MB) + `docker-compose.yml` di `scripts/` khusus jika klien Enterprise On-Premise memintanya.
- **Multi-Client VPS (Tanpa Beli VPS Baru Tiap Klien):** **1 VPS Ubuntu 24.04 (4 vCPU, 8 GB RAM, 160 GB NVMe, ± Rp 250rb–450rb/bln)** menampung **10–25 klien dedicated** sekaligus — masing-masing punya domain sendiri, database PostgreSQL sendiri, logo sendiri, SSL otomatis (Caddy/Nginx), & file `.zhlic` sendiri. Pembuatan klien baru otomatis `< 30 detik` lewat `scripts/provision-client.sh`.
- **Posisi `zeroharm.tech` & Email:** Website `zeroharm.tech` (Next.js) jalan di VPS Linux (`A-Record`), sementara email `noreply@zeroharm.tech` & `support@zeroharm.tech` tetap jalan aman di mail server/cPanel (`MX-Record` terpisah).

---

## 3. Sistem Lisensi Enterprise Profesional (Ed25519 Anti-Palsu)

- **Ed25519 Asymmetric:** *Private key* hanya di Admin Console `zeroharm.tech`; *public key* ditanam di binary `zh-server`.
- **3 Tipe Lisensi:** `TRIAL` (7/14 hari + *Remote Revoke*), `SUBSCRIPTION` (SaaS Bulanan/Tahunan), `PERPETUAL` (1× On-Premise, *offline-tolerant*, domain + *machine hash*, AMC 18%/tahun).
- **Module Feature Gating:** Middleware Axum hanya membuka modul di `enabled_modules`.
- **Siklus Hidup Etis:** Bersih *white-label* saat aktif → pengingat halus khusus Admin mulai H-30 → **Grace Period 7 hari** (tidak pernah memblokir PTW/keselamatan pekerja) → **Read-Only Lock** setelah H+7 (data tetap bisa diekspor SQL/CSV/PDF + *hot-reload* `.zhlic` baru di `/settings/license`).

---

## 4. Timeline Proyek 30 Hari (14 Des 2026 – 13 Jan 2027)

```mermaid
flowchart LR
    W0["Hari 1 (14 Des)<br/>Setup Rust, PG &<br/>Prototype v0.1"] --> W1["Minggu 1 (15–20 Des)<br/>zh-core License,<br/>zh-sso & zh-ohs Core"]
    W1 --> W2["Minggu 2 (21–27 Des)<br/>zh-ohs Penuh +<br/>Flutter API & Export"]
    W2 --> W3["Minggu 3 (28 Des–3 Jan)<br/>zh-hrms & zh-csms<br/>+ Face/ML Bridge"]
    W3 --> W4["Minggu 4 (4–13 Jan)<br/>zh-ops (7 Modul),<br/>License Issuer & Binary"]
```

| Milestone | Target Tanggal | Status | Definition of Done (Kriteria Selesai) |
| :--- | :---: | :---: | :--- |
| **M0 — Dokumentasi & Repo Setup** | 14 Des 2026 | **DONE** | `DESIGN.md`, `PRD.md`, `AGENTS.md`, `TIMELINE_AND_CHECKLIST.md`, & folder 8 crate rapi siap push GitHub. |
| **M1 — Prototype v0.1 & License Engine** | 14–16 Des 2026 | `Pending` | Rust + PostgreSQL aktif lokal, `cargo check` 0 error, Ed25519 `.zhlic` + `/settings/license`, `/login`, `/ohs` KPI & Hazard CRUD berjalan live. |
| **M2 — `zh-sso` & `zh-ohs` Core** | 17–20 Des 2026 | `Pending` | Local + Google/Microsoft OAuth + 2FA TOTP + OTP Email/WA + SSO handoff dari `zeroharm.tech` + PTW & Inspection aktif. |
| **M3 — `zh-ohs` Complete + Mobile API** | 21–27 Des 2026 | `Pending` | Seluruh 21 sub-modul OHS lolos Parity Checklist + PDF/CSV Export + REST API 100% kompatibel dengan `zeroharm-mobile` (Flutter). |
| **M4 — `zh-hrms` & `zh-csms`** | 28 Des 2026 – 3 Jan 2027 | `Pending` | Master Karyawan, Roster 2:1 / 3-Shift, Attendance + `face-service` bridge, CSMS Kontraktor, Sertifikat & QR Verify lulus Parity. |
| **M5 — `zh-ops` + License Issuer + Release** | 4–13 Jan 2027 | `Pending` | 7 modul operasional selesai, panel Generate/Revoke `.zhlic` aktif di `zeroharm.tech/zh-ops-9x7k/console`, `provision-client.sh` + Caddy/Nginx/systemd/Docker siap, & `cargo build --release` lulus QA. |

---

## 5. GitHub Progress Checklist (Siap Dipantau Langsung di GitHub)

*(Tersimpan juga sebagai file terpisah di `c:\laragon\www\zeroharm-rust\TIMELINE_AND_CHECKLIST.md` agar progress bar otomatis muncul di GitHub.)*

### Phase 0 — Pondasi & Dokumentasi (14 Des 2026)
- [x] Struktur direktori 8 crate (`zh-core`, `zh-db`, `zh-sso`, `zh-ohs`, `zh-hrms`, `zh-csms`, `zh-ops`, `zh-server`)
- [x] Dokumen `DESIGN.md` (100% token TERAS360 + Anti-Slop)
- [x] Dokumen `PRD.md` & `AGENTS.md` (Guardrail Anti-Slop & Security)
- [x] File tracker `TIMELINE_AND_CHECKLIST.md` siap GitHub
- [ ] Inisialisasi Git repository (`git init`) & push perdana ke GitHub

### Minggu 1 — Prototype v0.1, License Engine, & `zh-sso` (14–20 Des 2026)
- [ ] Install Rust (`rustup` / `cargo`) & PostgreSQL 16/17 Native Windows
- [ ] Setup `Cargo.toml` workspace + `.env.example` + verifikasi `cargo check --workspace`
- [ ] Bangun `zh-core`: Config loader, `Argon2id` + legacy `bcrypt` verifier, JWT, & **Ed25519 License Engine**
- [ ] Bangun CLI Keygen (`scripts/`) untuk generate keypair Ed25519 & file `license.zhlic`
- [ ] Bangun `zh-db`: PostgreSQL `SQLx` pool + migrasi `0001_sso_and_license.sql` & `0002_ohs_core.sql` + **Row-Level Security (RLS)**
- [ ] Bangun `zh-sso`: `/login`, HttpOnly signed session, CSRF, rate-limit, TOTP 2FA, & Signed SSO handoff dari `zeroharm.tech`
- [ ] Bangun halaman `/settings/license` (info lisensi, domain lock, machine hash, & *hot-reload* upload `.zhlic`)
- [ ] Bangun App Shell `DESIGN.md` (Light/Dark mode, Anti-Slop) + Prototype `/ohs` (KPI `TRIR`, `Safe Man-Hours`, `Open Hazards`, `Active PTW`, & Hazard CRUD live PostgreSQL)

### Minggu 2 — `zh-ohs` Lengkap & Mobile API (21–27 Des 2026)
- [ ] Buat `docs/parity-manifests/ohs.md` (daftar lengkap 21 sub-modul dari `zeroharm/dashboard-k3`)
- [ ] Migrasi Permit-to-Work (`permit`), Inspection (`inspection`), & Incident + 5-Why RCA (`insiden`)
- [ ] Migrasi Risk Register (`risk-register`), Emergency, Environment, & Safety Moment
- [ ] Migrasi Safety Calendar (`calendar`), Training, KPI/Indicator, Notifications, Threads, & AI Copilot
- [ ] Migrasi Users/RBAC & Settings + Export PDF & Excel/CSV
- [ ] Verifikasi endpoint REST API `/api/v1/ohs/*` kompatibel 100% dengan `zeroharm-mobile` (Flutter)

### Minggu 3 — `zh-hrms` & `zh-csms` (28 Des 2026 – 3 Jan 2027)
- [ ] Buat `docs/parity-manifests/hrms.md` & migrasi PostgreSQL skema HRMS
- [ ] Bangun `zh-hrms`: Master Karyawan, Roster 2:1 / 3-Shift, Attendance, & bridge ke `face-service`
- [ ] Buat `docs/parity-manifests/csms.md` & migrasi PostgreSQL skema CSMS
- [ ] Bangun `zh-csms`: Pra-kualifikasi Kontraktor, Sertifikat & publik `/csms/verify`, Safety Plan, & bridge ke `ml`
- [ ] Verifikasi endpoint REST API `/api/v1/hrms/*` & `/api/v1/csms/*` untuk Flutter

### Minggu 4 — `zh-ops`, License Issuer Pusat, Deploy Otomatis & Release (4–13 Jan 2027)
- [ ] Migrasi `zh-ops` Bagian 1: ISO Audit (`audit`), ISO Document Center (`document_center` → PostgreSQL), & IT Service Desk (`it_desk`)
- [ ] Migrasi `zh-ops` Bagian 2: Project Control (`project_control`), Logistic & Fleet (`logistic`), Material & PPE (`material_control`), & HSE E-Learning LMS (`e-learning`)
- [ ] Tambahkan panel **Ed25519 License Generator & Revoke** di `zeroharm.tech/zh-ops-9x7k/console` + status lisensi di `/portal`
- [ ] Buat & uji paket deploy Linux: `scripts/provision-client.sh`, `Caddyfile.template`, `nginx-client.conf.template`, `zh-client.service` (`systemd`), & `Dockerfile` + `docker-compose.yml` (opsional Enterprise)
- [ ] Jalankan QA *side-by-side* 100% Feature Parity + audit keamanan OWASP/RLS
- [ ] Compile **Single Release Binary** (`cargo build --release`) & tag rilis `v1.0.0` di GitHub

---

> [!IMPORTANT]
> **Siap Eksekusi Prototype v0.1 & Minggu 1?**
> Klik **Proceed / Approve** pada PRD v2.5 ini agar saya langsung memulai eksekusi (cek/install Rust & PostgreSQL lokal, inisialisasi Git + `Cargo.toml` workspace, Ed25519 License Engine, dan Prototype `/login` + `/ohs` + `/settings/license`)!
