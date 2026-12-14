# Parity Manifest: `zh-hrms` (Human Resource Management System)

- **Reference Source:** `c:\laragon\www\zeroharm\hris`
- **Target Crate:** `crates/zh-hrms` + routes in `crates/zh-server`
- **External Service Bridge:** `face-service` (`FACE_SERVICE_URL` in `.env`, Python `face_service.py`)
- **Database Target:** PostgreSQL 17 (`SQLx` + Row-Level Security `app.current_tenant_id`)

---

## 1. Sub-Module & Route Inventory

| Legacy Folder (`hris/`) | Key Features | Target Rust Routes (`/hrms/...`) |
|---|---|---|
| `modules/employees`, `pages/personalia` | Master karyawan (`badge_id`, NIK, jabatan, divisi, site/proyek, status kerja, MCU) | `GET/POST /hrms`, `GET/POST /hrms/employees`, `GET /hrms/employees/export.csv` |
| `modules/attendance`, `pages/absensi` | Roster 2:1 (14 hari kerja / 7 hari off) & 3-Shift (Pagi/Siang/Malam), Check-in/Check-out, Face Verification | `GET/POST /hrms/roster`, `GET/POST /hrms/attendance` |
| `face-service/` | HTTP bridge ke `face_service.py` (`/verify`, `/health`) | `zh_hrms::face_bridge::FaceServiceConfig` + `/api/v1/hrms/face/status` |
| `api/*` (Flutter Mobile) | Employee directory, roster schedule, attendance clock-in/out | `GET /api/v1/hrms/employees`, `GET/POST /api/v1/hrms/attendance`, `GET /api/v1/hrms/roster` |

## 2. PostgreSQL Tables & RLS (`migrations/0006_hrms_core.sql`)

- `hrms_employees` (tenant_id, badge_id, full_name, email, phone, position, division, site_name, roster_pattern, employment_status, mcu_status)
- `hrms_roster_shifts` (tenant_id, employee_id, shift_date, shift_code, roster_cycle, location, notes)
- `hrms_attendance_logs` (tenant_id, employee_id, badge_id, employee_name, check_type, shift_code, location, face_verified, face_confidence, recorded_at)

## 3. Roles & Permissions

- `Superadmin`, `Admin`, `HR & GA`, `HSE Manager`: full read/write employees, roster, attendance, and CSV export.
- `Worker` / general authenticated users: self attendance & roster view.
