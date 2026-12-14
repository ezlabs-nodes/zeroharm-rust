-- 0002_ohs_core.sql
-- ZeroHarm Occupational Health & Safety (zh-ohs)
-- 100% English schema with strict CHECK constraints, FORCE RLS, and WITH CHECK isolation.

CREATE TABLE IF NOT EXISTS ohs_hazards (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    report_code VARCHAR(32) NOT NULL,
    title VARCHAR(200) NOT NULL,
    location VARCHAR(160) NOT NULL,
    category VARCHAR(64) NOT NULL DEFAULT 'Unsafe Condition',
    risk_level VARCHAR(16) NOT NULL DEFAULT 'Medium'
        CHECK (risk_level IN ('Low', 'Medium', 'High', 'Critical')),
    status VARCHAR(24) NOT NULL DEFAULT 'Open'
        CHECK (status IN ('Open', 'In Progress', 'Closed', 'Rejected')),
    description TEXT NOT NULL DEFAULT '',
    corrective_action TEXT NULL,
    reporter_name VARCHAR(120) NOT NULL,
    reported_by UUID NULL REFERENCES users(id) ON DELETE SET NULL,
    assigned_to UUID NULL REFERENCES users(id) ON DELETE SET NULL,
    due_date DATE NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    closed_at TIMESTAMPTZ NULL,
    UNIQUE (tenant_id, report_code)
);

DROP TRIGGER IF EXISTS trg_ohs_hazards_updated_at ON ohs_hazards;
CREATE TRIGGER trg_ohs_hazards_updated_at
    BEFORE UPDATE ON ohs_hazards
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TABLE IF NOT EXISTS ohs_permits (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    permit_number VARCHAR(32) NOT NULL,
    work_type VARCHAR(64) NOT NULL,
    location VARCHAR(160) NOT NULL,
    contractor_name VARCHAR(160) NULL,
    status VARCHAR(24) NOT NULL DEFAULT 'Active'
        CHECK (status IN ('Draft', 'Pending Approval', 'Active', 'Suspended', 'Closed', 'Expired')),
    valid_from TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    valid_until TIMESTAMPTZ NOT NULL,
    issued_by UUID NULL REFERENCES users(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CHECK (valid_until > valid_from),
    UNIQUE (tenant_id, permit_number)
);

DROP TRIGGER IF EXISTS trg_ohs_permits_updated_at ON ohs_permits;
CREATE TRIGGER trg_ohs_permits_updated_at
    BEFORE UPDATE ON ohs_permits
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE INDEX IF NOT EXISTS idx_ohs_hazards_tenant_status
    ON ohs_hazards (tenant_id, status, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_ohs_permits_tenant_status
    ON ohs_permits (tenant_id, status, valid_until);

-- Strict Row-Level Security (ENABLE + FORCE + USING + WITH CHECK)
ALTER TABLE ohs_hazards ENABLE ROW LEVEL SECURITY;
ALTER TABLE ohs_hazards FORCE ROW LEVEL SECURITY;

ALTER TABLE ohs_permits ENABLE ROW LEVEL SECURITY;
ALTER TABLE ohs_permits FORCE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS rls_ohs_hazards_tenant ON ohs_hazards;
CREATE POLICY rls_ohs_hazards_tenant ON ohs_hazards
    USING (tenant_id = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid)
    WITH CHECK (tenant_id = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

DROP POLICY IF EXISTS rls_ohs_permits_tenant ON ohs_permits;
CREATE POLICY rls_ohs_permits_tenant ON ohs_permits
    USING (tenant_id = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid)
    WITH CHECK (tenant_id = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);
