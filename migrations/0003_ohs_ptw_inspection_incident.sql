-- 0003_ohs_ptw_inspection_incident.sql
-- ZeroHarm Occupational Health & Safety (zh-ohs)
-- Permit-to-Work (PTW) Multi-Level Approval, Inspections (Periodic & Pre-Use), and Incidents + 5-Why RCA
-- Every table enforces tenant_id + PostgreSQL Row-Level Security (RLS).

ALTER TABLE ohs_permits
    ADD COLUMN IF NOT EXISTS working_shift VARCHAR(32) NOT NULL DEFAULT 'Day Shift',
    ADD COLUMN IF NOT EXISTS risk_level VARCHAR(24) NOT NULL DEFAULT 'Medium',
    ADD COLUMN IF NOT EXISTS supervisor_owner VARCHAR(120) NOT NULL DEFAULT '',
    ADD COLUMN IF NOT EXISTS authorized_by VARCHAR(120) NULL,
    ADD COLUMN IF NOT EXISTS current_approval_level SMALLINT NOT NULL DEFAULT 1,
    ADD COLUMN IF NOT EXISTS required_approval_level SMALLINT NOT NULL DEFAULT 2,
    ADD COLUMN IF NOT EXISTS gas_test_required BOOLEAN NOT NULL DEFAULT FALSE,
    ADD COLUMN IF NOT EXISTS loto_required BOOLEAN NOT NULL DEFAULT FALSE,
    ADD COLUMN IF NOT EXISTS work_description TEXT NOT NULL DEFAULT '';

CREATE TABLE IF NOT EXISTS ohs_permit_approvals (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    permit_id UUID NOT NULL REFERENCES ohs_permits(id) ON DELETE CASCADE,
    approval_level SMALLINT NOT NULL,
    decision VARCHAR(24) NOT NULL, -- Approved | Rejected
    approver_name VARCHAR(120) NOT NULL,
    approver_role VARCHAR(64) NOT NULL,
    approver_user_id UUID NULL REFERENCES sso_users(id) ON DELETE SET NULL,
    notes TEXT NOT NULL DEFAULT '',
    decided_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS ohs_inspections (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    inspection_code VARCHAR(32) NOT NULL,
    inspection_kind VARCHAR(24) NOT NULL DEFAULT 'Pre-Use', -- Pre-Use | Periodic
    module_slug VARCHAR(64) NOT NULL DEFAULT 'general',
    equipment_or_area VARCHAR(160) NOT NULL,
    location VARCHAR(160) NOT NULL,
    inspector_name VARCHAR(120) NOT NULL,
    shift VARCHAR(32) NOT NULL DEFAULT 'Day Shift',
    overall_status VARCHAR(24) NOT NULL DEFAULT 'Safe to Operate', -- Safe to Operate | Action Required | Unsafe / Do Not Use
    checklist_json JSONB NOT NULL DEFAULT '[]'::jsonb,
    summary_notes TEXT NOT NULL DEFAULT '',
    inspected_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (tenant_id, inspection_code)
);

CREATE TABLE IF NOT EXISTS ohs_incidents (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    report_code VARCHAR(32) NOT NULL,
    title VARCHAR(200) NOT NULL,
    incident_type VARCHAR(48) NOT NULL DEFAULT 'Near Miss', -- Near Miss | First Aid | Medical Treatment | LTI | Property Damage | Environmental
    severity_level VARCHAR(24) NOT NULL DEFAULT 'Medium', -- Low | Medium | High | Extreme
    is_hipo BOOLEAN NOT NULL DEFAULT FALSE,
    location VARCHAR(160) NOT NULL,
    description TEXT NOT NULL DEFAULT '',
    immediate_action TEXT NOT NULL DEFAULT '',
    reporter_name VARCHAR(120) NOT NULL,
    reported_by UUID NULL REFERENCES sso_users(id) ON DELETE SET NULL,
    status VARCHAR(24) NOT NULL DEFAULT 'Open', -- Open | Under Investigation | Closed
    occurred_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    closed_at TIMESTAMPTZ NULL,
    UNIQUE (tenant_id, report_code)
);

CREATE TABLE IF NOT EXISTS ohs_incident_rca (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    incident_id UUID NOT NULL UNIQUE REFERENCES ohs_incidents(id) ON DELETE CASCADE,
    why_1 TEXT NOT NULL DEFAULT '',
    why_2 TEXT NOT NULL DEFAULT '',
    why_3 TEXT NOT NULL DEFAULT '',
    why_4 TEXT NOT NULL DEFAULT '',
    why_5 TEXT NOT NULL DEFAULT '',
    root_cause_summary TEXT NOT NULL DEFAULT '',
    corrective_action TEXT NOT NULL DEFAULT '',
    pic_name VARCHAR(120) NOT NULL DEFAULT '',
    due_date DATE NULL,
    updated_by VARCHAR(120) NOT NULL DEFAULT '',
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_ohs_permit_approvals_permit ON ohs_permit_approvals (tenant_id, permit_id, approval_level);
CREATE INDEX IF NOT EXISTS idx_ohs_inspections_tenant_date ON ohs_inspections (tenant_id, inspected_at DESC);
CREATE INDEX IF NOT EXISTS idx_ohs_incidents_tenant_status ON ohs_incidents (tenant_id, status, occurred_at DESC);

-- Enable PostgreSQL Row-Level Security (RLS)
ALTER TABLE ohs_permit_approvals ENABLE ROW LEVEL SECURITY;
ALTER TABLE ohs_inspections ENABLE ROW LEVEL SECURITY;
ALTER TABLE ohs_incidents ENABLE ROW LEVEL SECURITY;
ALTER TABLE ohs_incident_rca ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS tenant_isolation_ohs_permit_approvals ON ohs_permit_approvals;
CREATE POLICY tenant_isolation_ohs_permit_approvals ON ohs_permit_approvals
    USING (tenant_id = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

DROP POLICY IF EXISTS tenant_isolation_ohs_inspections ON ohs_inspections;
CREATE POLICY tenant_isolation_ohs_inspections ON ohs_inspections
    USING (tenant_id = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

DROP POLICY IF EXISTS tenant_isolation_ohs_incidents ON ohs_incidents;
CREATE POLICY tenant_isolation_ohs_incidents ON ohs_incidents
    USING (tenant_id = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

DROP POLICY IF EXISTS tenant_isolation_ohs_incident_rca ON ohs_incident_rca;
CREATE POLICY tenant_isolation_ohs_incident_rca ON ohs_incident_rca
    USING (tenant_id = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);
