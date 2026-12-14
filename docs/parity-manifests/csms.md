# Parity Manifest: `zh-csms` (Contractor Safety Management System)

- **Reference Source:** `c:\laragon\www\zeroharm\csms`
- **Target Crate:** `crates/zh-csms` + routes in `crates/zh-server`
- **External Service Bridge:** `ml/csms_ml_service.py` (`CSMS_ML_SERVICE_URL` in `.env`)
- **Database Target:** PostgreSQL 17 (`SQLx` + Row-Level Security `app.current_tenant_id`)

---

## 1. Sub-Module & Route Inventory

| Legacy File (`csms/`) | Key Features | Target Rust Routes (`/csms/...`) |
|---|---|---|
| `index.php`, `api/csms_service.php` | Contractor Pre-Qualification (PQ) scoring (0–100), risk tier (`Low` / `Medium` / `High`), lifecycle status (`Applied`, `PQ Passed`, `Active`, `Suspended`) | `GET/POST /csms`, `POST /csms/contractors/{id}/approve` |
| `certificates/`, `verify.php` | CSMS Certificate issuance (`CERT-CSMS-YYYY-NNNN`) & **Public QR Verification** page (no login required, verifies validity & expiry) | `POST /csms/certificates`, `GET /csms/verify/{code}` (public) |
| Safety Plan & Audit | Contractor HSE Safety Plan submission & review status | `POST /csms/safety-plans` |
| `api/get_risk_data.php`, `api/run_prediction.php`, `ml/` | HTTP bridge to `csms_ml_service.py` + deterministic fallback risk tiering when ML service is offline | `GET /api/v1/csms/contractors`, `GET /api/v1/csms/verify/{code}`, `GET /api/v1/csms/ml/status` |

## 2. PostgreSQL Tables & RLS (`migrations/0007_csms_core.sql`)

- `csms_contractors` (tenant_id, contractor_code, company_name, npwp_or_reg, pic_name, pic_email, work_scope, pq_score, risk_tier, status)
- `csms_certificates` (tenant_id, contractor_id, certificate_no, company_name, work_scope, pq_grade, issued_date, expires_date, status)
- `csms_safety_plans` (tenant_id, contractor_id, company_name, plan_title, review_status, reviewer_name, notes)

## 3. Public QR Verification Security

- `GET /csms/verify/{code}` returns only non-sensitive certificate validation metadata (`certificate_no`, `company_name`, `work_scope`, `pq_grade`, `expires_date`, `valid`) without exposing private tenant/financial data.
