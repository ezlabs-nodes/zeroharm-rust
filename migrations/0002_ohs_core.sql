-- 0002_ohs_core.sql
-- ZeroHarm Occupational Health & Safety (zh-ohs) Core Tables with PostgreSQL RLS

CREATE TABLE IF NOT EXISTS ohs_hazards (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    report_code VARCHAR(32) NOT NULL,
    title VARCHAR(200) NOT NULL,
    location VARCHAR(160) NOT NULL,
    category VARCHAR(64) NOT NULL DEFAULT 'Unsafe Condition',
    risk_level VARCHAR(24) NOT NULL DEFAULT 'Medium',
    status VARCHAR(24) NOT NULL DEFAULT 'Open',
    description TEXT NOT NULL DEFAULT '',
    corrective_action TEXT NULL,
    reporter_name VARCHAR(120) NOT NULL,
    reported_by UUID NULL REFERENCES sso_users(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    closed_at TIMESTAMPTZ NULL,
    UNIQUE (tenant_id, report_code)
);

CREATE TABLE IF NOT EXISTS ohs_permits (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    permit_number VARCHAR(32) NOT NULL,
    work_type VARCHAR(64) NOT NULL,
    location VARCHAR(160) NOT NULL,
    contractor_name VARCHAR(160) NULL,
    status VARCHAR(24) NOT NULL DEFAULT 'Active',
    valid_from TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    valid_until TIMESTAMPTZ NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (tenant_id, permit_number)
);

CREATE INDEX IF NOT EXISTS idx_ohs_hazards_tenant_status ON ohs_hazards (tenant_id, status, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_ohs_permits_tenant_status ON ohs_permits (tenant_id, status);

ALTER TABLE ohs_hazards ENABLE ROW LEVEL SECURITY;
ALTER TABLE ohs_permits ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS tenant_isolation_ohs_hazards ON ohs_hazards;
CREATE POLICY tenant_isolation_ohs_hazards ON ohs_hazards
    USING (tenant_id = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

DROP POLICY IF EXISTS tenant_isolation_ohs_permits ON ohs_permits;
CREATE POLICY tenant_isolation_ohs_permits ON ohs_permits
    USING (tenant_id = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);
