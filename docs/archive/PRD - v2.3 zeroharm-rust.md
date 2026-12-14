# Master PRD v2.3: ZeroHarm Enterprise Suite (`zeroharm-rust`) — Architecture, Licensing, Multi-Client VPS Provisioning & Prototype Blueprint

- **Direktori Proyek:** `c:\laragon\www\zeroharm-rust` (tersinkron dengan `PRD.md`, `DESIGN.md`, & `AGENTS.md`)
- **Fokus Ruang Lingkup:** **100% Fokus pada Produk Komersial ZeroHarm (`c:\laragon\www\zeroharm`)** — **TIDAK memigrasi `teras360` dulu** (hemat waktu & token; `teras360` menyusul setelah `zeroharm-rust` matang & live).
- **Website Komersial & License Issuer (Tetap):** `c:\laragon\www\zeroharm-commercil` (`zeroharm.tech` — Next.js 15 + React 19 + Node.js/TS)
- **Target Stack:** **Rust (`Axum 0.8` + `Tokio` + `SQLx 0.8` PostgreSQL 16/17 + `Askama` HTML Templates)**
- **Target Waktu:** **1 Bulan (4 Minggu — Fokus Produk Jualan ZeroHarm)**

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

## 2. Apakah Setiap Klien Baru Harus Beli VPS/Hosting Baru? (Strategi Profit Maksimal)

> [!TIP]
> **Jawaban Tegas: TIDAK HARUS!**  
> Karena binary Rust (`zh-server`) hanya memakai **~20–60 MB RAM**, **1 VPS Linux (4 vCPU, 8 GB RAM, ± Rp 300rb/bulan) dapat menampung 10 hingga 25 klien berbeda sekaligus** — namun tiap klien tetap merasa memiliki sistem dedicated tersendiri!

### 2.1 Dua Model Hosting Klien yang Fleksibel

| Model Deploy | Kapan Dipakai? | Isolasi Klien | Efisiensi Biaya |
| :--- | :--- | :--- | :--- |
| **Model A — Multi-Client VPS (Rekomendasi Utama untuk Starter & Growth)** | Klien sewa SaaS bulanan/tahunan (1–5 site). | **1 VPS menampung 10–25 klien**, TAPI setiap klien tetap punya:<br>• **Domain sendiri** (`ohs.klienA.co.id`, `ohs.klienB.co.id`)<br>• **Database PostgreSQL terpisah** (`db_klien_a`, `db_klien_b`)<br>• **Logo, folder upload, & file lisensi `.zhlic` sendiri**<br>• **SSL HTTPS otomatis sendiri** | **Margin > 90%!** Biaya server tetap ± Rp 300rb/bln meski sudah ada 15 klien aktif. Baru tambah VPS ke-2 setelah VPS ke-1 penuh ~20 klien. |
| **Model B — Dedicated VPS / On-Premise (Khusus Enterprise & BUMN)** | Klien kontrak Enterprise / Perpetual 1× bayar yang mewajibkan server terpisah secara fisik/legal. | **1 VPS khusus** (atau server internal kantor klien) berisi 1 binary Rust + 1 PostgreSQL + `.zhlic` terikat `bound_machine_hash`. | Biaya VPS dibebankan penuh ke kontrak Enterprise / server milik klien sendiri. |

### 2.2 Bagaimana Cara Pembuatan Website Klien Baru? (Otomatis < 30 Detik!)
Tidak perlu lagi buat hosting manual klik satu-satu di cPanel. Di VPS Ubuntu Linux, pembuatan site klien baru dilakukan dengan **1 perintah script otomatis (`scripts/provision-client.sh`)** — dan di Minggu 4 bisa dipicu langsung lewat 1 klik di Admin Console `zeroharm.tech/zh-ops-9x7k/console`:

1. **Klien hanya perlu menambahkan 1 DNS `A-Record`:** `ohs.perusahaan.co.id` → IP VPS ZeroHarm.
2. **Anda jalankan 1 perintah di server Linux:**
   ```bash
   sudo ./provision-client.sh --slug pt_tambang --domain ohs.tambang.co.id --modules ohs,hrms,csms --type SUBSCRIPTION --days 365
   ```
3. **Dalam < 30 detik, script otomatis mengerjakan 5 hal:**
   - Membuat database PostgreSQL baru (`zh_pt_tambang`) + user DB khusus berpassword acak,
   - Menjalankan seluruh migrasi tabel PostgreSQL (`sqlx migrate run`),
   - Menerbitkan file lisensi bertanda tangan Ed25519 (`license.zhlic`),
   - Menyiapkan folder upload & `.env` terisolasi untuk klien tersebut,
   - Mendaftarkan domain ke **Caddy / Nginx** sehingga **SSL HTTPS langsung aktif otomatis**!

### 2.3 Di Mana `zeroharm.tech` Berjalan? Bagaimana dengan Email `noreply@zeroharm.tech`?
Banyak yang khawatir pindah ke VPS Linux akan mematikan email cPanel. **Jawabannya: TIDAK, karena di DNS, Website (`A-Record`) dan Email (`MX-Record`) terpisah 100%!**

```mermaid
flowchart TD
    DNS["DNS zeroharm.tech (Cloudflare / Registrar)"]
    DNS -->|"A-Record: zeroharm.tech & www"| VPSMain["VPS Linux Ubuntu Pusat (Next.js + Admin Console + License Issuer)"]
    DNS -->|"MX-Record: Email (TIDAK DIUBAH)"| Mail["Mail Server cPanel Eksisting (noreply@ & support@zeroharm.tech tetap 100% aktif)"]
    ClientDNS["DNS Klien: ohs.klienA.co.id (A-Record)"] --> VPSClient["VPS Linux Multi-Client (Caddy/Nginx Auto-SSL -> Rust zh-server -> PostgreSQL)"]
```

- **`zeroharm.tech` (Next.js/React/Node.js):** Berjalan di **VPS Linux Ubuntu** (dikelola `systemd`/PM2 + Caddy/Nginx) atau Vercel. **Jangan taruh Next.js di cPanel shared hosting PHP biasa.**
- **Email `noreply@zeroharm.tech` & `support@zeroharm.tech`:** Tetap berjalan mulus di server mail Anda yang sekarang karena `MX-Record` tidak diubah sama sekali.

---

## 3. Sistem Lisensi Enterprise Profesional (Ed25519 Anti-Palsu)

- **Kriptografi Ed25519:** *Private key* hanya ada di Admin Console pusat `zeroharm.tech`; *public key* ditanam di dalam binary Rust `zh-server`. Mengubah 1 huruf pada `license.zhlic` langsung menggagalkan verifikasi.
- **3 Tipe Lisensi:** `TRIAL` (7/14 hari + bisa di-*Revoke* jarak jauh), `SUBSCRIPTION` (SaaS Bulanan/Tahunan), dan `PERPETUAL` (1× On-Premise, *offline-tolerant*, terikat domain + *machine hash*, + pelacak AMC 18%/tahun).
- **Module Feature Gating:** Middleware Axum hanya membuka modul yang tercantum di `enabled_modules` (`ohs`, `hrms`, `csms`, `audit`, dll.).
- **Siklus Hidup Profesional & Etis:**
  - `> H-30`: Bersih 100% *white-label* logo klien.
  - `H-30` s/d `H-1`: Pengingat halus khusus Admin (pekerja lapangan tidak pernah terganggu).
  - `H+1` s/d `H+7` (**Grace Period**): Tetap berfungsi penuh agar PTW & keselamatan pekerja tidak terhenti.
  - `> H+7` (**Read-Only Lock**): Data tetap bisa dilihat & diekspor penuh (SQL/CSV/PDF), dan Admin bisa langsung mengunggah `.zhlic` baru di `/settings/license` (*instant hot-reload* tanpa restart server).

---

## 4. Spesifikasi Hardware Server & Reverse Proxy

| Tier & Skenario | CPU | RAM | Disk NVMe | Kapasitas | Estimasi Biaya VPS/Bln |
| :--- | :--- | :---: | :--- | :--- | :---: |
| **VPS Multi-Client (Model A — Mulai di Sini)** | **4 vCPU** (AMD EPYC / Intel Xeon) | **8 GB RAM** | **160 GB NVMe SSD** (+ Cloudflare R2 untuk foto) | **10–25 klien dedicated** (total ~1.500–3.000 pekerja) | **Rp 250rb – 450rb** |
| **VPS Dedicated Starter (1 Klien)** | **2 vCPU** | **2 GB RAM** | **40–50 GB NVMe SSD** | Hingga **250 pekerja**, 1 site | Rp 100rb – 150rb |
| **Enterprise / On-Premise Besar** | **8 vCPU** | **16–32 GB RAM** | **250–500 GB NVMe RAID-10** | **1.500 – 10.000+ pekerja** | Rp 800rb – 1,5jt |
| **VPS Pusat `zeroharm.tech` (Next.js)** | **2–4 vCPU** | **4 GB RAM** | **80 GB NVMe SSD** | Website utama, 8 Studios, Portal, License Issuer | Rp 200rb – 350rb |

- **OS:** Ubuntu 24.04 LTS (64-bit).
- **Reverse Proxy:** **Caddy** *(auto-SSL HTTPS 100% otomatis, paling cepat untuk multi-client)* atau **Nginx** *(standar korporasi/On-Premise)*.
- **Keamanan Port:** UFW hanya membuka `80/443/SSH (key-only)` + Cloudflare Proxy; port PostgreSQL (`5432`) & Rust (`8080`) terkunci di `127.0.0.1`.
- **Region VPS Terbaik:** Jakarta (Biznet Gio / IDCloudHost / Nevacloud — UU PDP & latensi `<15ms`) atau Singapore (Vultr / DigitalOcean / Hetzner).

---

## 5. Spesifikasi Lengkap Prototype v0.1 (`zeroharm-rust`) yang Akan Kita Bangun Setelah Disetujui

> [!NOTE]
> **Hasil Cek Lingkungan Lokal PC Anda:** Saat ini `rustc`/`cargo` dan `PostgreSQL` belum terpasang di Windows Anda (Laragon baru berisi MySQL/Nginx/Node/PHP). Oleh karena itu, langkah pertama saat eksekusi nanti adalah instalasi bersih **Rust Toolchain (`rustup`)** dan **PostgreSQL 16/17**.

**Isi Lengkap Prototype v0.1 (Langsung Bisa Dijalankan & Diuji di Browser):**
1. **Cargo Workspace Rapi (`c:\laragon\www\zeroharm-rust\Cargo.toml`):** Seluruh 8 crate (`zh-core`, `zh-db`, `zh-sso`, `zh-ohs`, `zh-hrms`, `zh-csms`, `zh-ops`, `zh-server`) tersusun bersih dan terkompilasi tanpa error.
2. **Ed25519 License Engine + CLI Keygen (`zh-core` + `scripts/`):**
   - Generator pasangan kunci Ed25519 + generator file `license.zhlic` (Trial/Subscription/Perpetual),
   - Middleware verifikasi tanda tangan, domain lock, module gate, Grace Period, & Read-Only mode,
   - Halaman **`/settings/license`** untuk melihat status lisensi & *hot-reload* upload kunci baru tanpa restart server.
3. **PostgreSQL Migrations + RLS (`migrations/`):**
   - `0001_sso_and_license.sql` (tabel `sso_users`, `sessions`, `audit_logs`, `license_state`),
   - `0002_ohs_core.sql` (tabel `ohs_hazards`, `ohs_permits`, `ohs_kpi_snapshots` dengan kebijakan **Row-Level Security**).
4. **Halaman UI Prototype 100% Sesuai `DESIGN.md` & Anti-Slop (`templates/` + `static/`):**
   - `/login` — Login bersih (`Argon2id` + HttpOnly signed cookie + CSRF),
   - `/ohs` — **Dashboard Occupational Health & Safety** (KPI real-time dari PostgreSQL: `TRIR`, `Safe Man-Hours`, `Open Hazards`, `Active PTW`, daftar laporan bahaya & form tambah Hazard baru yang langsung tersimpan ke PostgreSQL),
   - `/settings/license` — Panel Lisensi Enterprise.
5. **Paket Otomatisasi Deploy Linux (`scripts/`):**
   - `scripts/provision-client.sh` (script otomatis bikin site + DB PostgreSQL + `.zhlic` + SSL <30 detik),
   - `scripts/Caddyfile.template`, `scripts/nginx-client.conf.template`, dan `scripts/zh-client.service` (`systemd`).

---

> [!IMPORTANT]
> **Menunggu Persetujuan Anda (PRD v2.3):**
> Silakan tinjau seluruh detail di atas, beri komentar jika ada yang ingin diubah, atau klik **Proceed / Approve** agar saya langsung memulai eksekusi **Prototype v0.1 `zeroharm-rust`** (termasuk panduan/instalasi Rust & PostgreSQL lokal)!
