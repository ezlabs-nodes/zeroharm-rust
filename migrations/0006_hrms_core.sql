-- 0006_hrms_core.sql
-- ZeroHarm Human Resource Management System (zh-hrms)
-- Employees Master, 2:1 / 3-Shift Roster, Attendance & Face-Service Verification Logs
-- Every table enforces tenant_id + PostgreSQL Row-Level Security (RLS).

CREATE TABLE IF NOT EXISTS hrms_employees (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    badge_id VARCHAR(48) NOT NULL,
    full_name VARCHAR(150) NOT NULL,
    email VARCHAR(180) NOT NULL DEFAULT '',
    phone VARCHAR(40) NOT NULL DEFAULT '',
    position VARCHAR(120) NOT NULL DEFAULT '',
    division VARCHAR(120) NOT NULL DEFAULT '',
    site_name VARCHAR(160) NOT NULL DEFAULT '',
    roster_pattern VARCHAR(32) NOT NULL DEFAULT '2:1 (14/7)', -- 2:1 (14/7) | 3-Shift | Office 5/2
    mcu_status VARCHAR(24) NOT NULL DEFAULT 'Fit to Work', -- Fit to Work | Fit with Note | Unfit
    employment_status VARCHAR(24) NOT NULL DEFAULT 'Active', -- Active | On Leave | Inactive
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (tenant_id, badge_id)
);

CREATE TABLE IF NOT EXISTS hrms_roster_shifts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    badge_id VARCHAR(48) NOT NULL,
    employee_name VARCHAR(150) NOT NULL,
    shift_date DATE NOT NULL,
    shift_code VARCHAR(32) NOT NULL DEFAULT 'Shift 1 (Pagi)', -- Shift 1 (Pagi) | Shift 2 (Siang) | Shift 3 (Malam) | Roster On | Roster Off
    roster_cycle VARCHAR(32) NOT NULL DEFAULT '2:1',
    location VARCHAR(160) NOT NULL DEFAULT '',
    notes TEXT NOT NULL DEFAULT '',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS hrms_attendance_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    badge_id VARCHAR(48) NOT NULL,
    employee_name VARCHAR(150) NOT NULL,
    check_type VARCHAR(16) NOT NULL DEFAULT 'Check-In', -- Check-In | Check-Out
    shift_code VARCHAR(32) NOT NULL DEFAULT 'Shift 1 (Pagi)',
    location VARCHAR(160) NOT NULL DEFAULT '',
    face_verified BOOLEAN NOT NULL DEFAULT FALSE,
    face_confidence DOUBLE PRECISION NOT NULL DEFAULT 0.0,
    recorded_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_hrms_emp_tenant ON hrms_employees (tenant_id, employment_status, full_name);
CREATE INDEX IF NOT EXISTS idx_hrms_roster_tenant_date ON hrms_roster_shifts (tenant_id, shift_date DESC);
CREATE INDEX IF NOT EXISTS idx_hrms_att_tenant_time ON hrms_attendance_logs (tenant_id, recorded_at DESC);

ALTER TABLE hrms_employees ENABLE ROW LEVEL SECURITY;
ALTER TABLE hrms_roster_shifts ENABLE ROW LEVEL SECURITY;
ALTER TABLE hrms_attendance_logs ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS tenant_isolation_hrms_employees ON hrms_employees;
CREATE POLICY tenant_isolation_hrms_employees ON hrms_employees
    USING (tenant_id = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

DROP POLICY IF EXISTS tenant_isolation_hrms_roster_shifts ON hrms_roster_shifts;
CREATE POLICY tenant_isolation_hrms_roster_shifts ON hrms_roster_shifts
    USING (tenant_id = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

DROP POLICY IF EXISTS tenant_isolation_hrms_attendance_logs ON hrms_attendance_logs;
CREATE POLICY tenant_isolation_hrms_attendance_logs ON hrms_attendance_logs
    USING (tenant_id = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);
