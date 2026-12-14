-- 0007_csms_core.sql
-- ZeroHarm Contractor Safety Management System (zh-csms)
-- Contractor Pre-Qualification, Certificates (Public QR Verify), Safety Plans
-- Every table enforces tenant_id + PostgreSQL Row-Level Security (RLS).

CREATE TABLE IF NOT EXISTS csms_contractors (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    contractor_code VARCHAR(32) NOT NULL,
    company_name VARCHAR(180) NOT NULL,
    pic_name VARCHAR(120) NOT NULL,
    pic_email VARCHAR(180) NOT NULL DEFAULT '',
    work_scope VARCHAR(160) NOT NULL,
    pq_score SMALLINT NOT NULL DEFAULT 0, -- 0..100
    risk_tier VARCHAR(24) NOT NULL DEFAULT 'Medium', -- Low | Medium | High
    status VARCHAR(32) NOT NULL DEFAULT 'Under Review', -- Under Review | Qualified | Conditional | Rejected
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (tenant_id, contractor_code)
);

CREATE TABLE IF NOT EXISTS csms_certificates (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    certificate_no VARCHAR(48) NOT NULL UNIQUE,
    company_name VARCHAR(180) NOT NULL,
    work_scope VARCHAR(160) NOT NULL,
    pq_grade VARCHAR(16) NOT NULL DEFAULT 'A', -- A | B | C
    issued_date DATE NOT NULL,
    expires_date DATE NOT NULL,
    status VARCHAR(24) NOT NULL DEFAULT 'Valid', -- Valid | Revoked | Expired
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS csms_safety_plans (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    company_name VARCHAR(180) NOT NULL,
    plan_title VARCHAR(200) NOT NULL,
    review_status VARCHAR(24) NOT NULL DEFAULT 'Submitted', -- Submitted | Approved | Revision Required
    reviewer_name VARCHAR(120) NOT NULL DEFAULT '',
    notes TEXT NOT NULL DEFAULT '',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_csms_contractors_tenant ON csms_contractors (tenant_id, pq_score DESC);
CREATE INDEX IF NOT EXISTS idx_csms_certs_tenant ON csms_certificates (tenant_id, expires_date DESC);
CREATE INDEX IF NOT EXISTS idx_csms_plans_tenant ON csms_safety_plans (tenant_id, created_at DESC);

ALTER TABLE csms_contractors ENABLE ROW LEVEL SECURITY;
ALTER TABLE csms_certificates ENABLE ROW LEVEL SECURITY;
ALTER TABLE csms_safety_plans ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS tenant_isolation_csms_contractors ON csms_contractors;
CREATE POLICY tenant_isolation_csms_contractors ON csms_contractors
    USING (tenant_id = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

DROP POLICY IF EXISTS tenant_isolation_csms_certificates ON csms_certificates;
CREATE POLICY tenant_isolation_csms_certificates ON csms_certificates
    USING (tenant_id = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

DROP POLICY IF EXISTS tenant_isolation_csms_safety_plans ON csms_safety_plans;
CREATE POLICY tenant_isolation_csms_safety_plans ON csms_safety_plans
    USING (tenant_id = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);
