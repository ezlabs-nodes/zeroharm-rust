-- 0008_ops_suite.sql
-- ZeroHarm Operations & Governance Suite (zh-ops):
-- 1. ISO Audit, 2. ISO Document Center, 3. IT Service Desk,
-- 4. Project Control, 5. Logistic & Fleet, 6. Material & PPE Warehouse, 7. HSE E-Learning LMS
-- Every table enforces tenant_id + PostgreSQL Row-Level Security (RLS).

CREATE TABLE IF NOT EXISTS ops_iso_audits (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    audit_code VARCHAR(32) NOT NULL,
    standard_name VARCHAR(64) NOT NULL DEFAULT 'ISO 45001:2018',
    area_audited VARCHAR(160) NOT NULL,
    lead_auditor VARCHAR(120) NOT NULL,
    finding_type VARCHAR(32) NOT NULL DEFAULT 'Minor NCR', -- Major NCR | Minor NCR | OFI | Conforming
    summary TEXT NOT NULL,
    status VARCHAR(24) NOT NULL DEFAULT 'Open', -- Open | Closed
    audit_date DATE NOT NULL DEFAULT CURRENT_DATE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (tenant_id, audit_code)
);

CREATE TABLE IF NOT EXISTS ops_documents (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    doc_number VARCHAR(48) NOT NULL,
    title VARCHAR(200) NOT NULL,
    doc_type VARCHAR(32) NOT NULL DEFAULT 'SOP', -- Policy | Manual | SOP | Work Instruction | Form
    revision VARCHAR(16) NOT NULL DEFAULT 'Rev 00',
    owner_dept VARCHAR(120) NOT NULL DEFAULT 'HSE',
    status VARCHAR(24) NOT NULL DEFAULT 'Controlled', -- Draft | Under Review | Controlled | Obsolete
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (tenant_id, doc_number)
);

CREATE TABLE IF NOT EXISTS ops_it_tickets (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    ticket_code VARCHAR(32) NOT NULL,
    requester_name VARCHAR(120) NOT NULL,
    category VARCHAR(48) NOT NULL DEFAULT 'Access & Account',
    priority VARCHAR(24) NOT NULL DEFAULT 'Medium', -- Low | Medium | High | Critical
    subject VARCHAR(200) NOT NULL,
    status VARCHAR(24) NOT NULL DEFAULT 'Open', -- Open | In Progress | Resolved
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (tenant_id, ticket_code)
);

CREATE TABLE IF NOT EXISTS ops_projects (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    project_code VARCHAR(32) NOT NULL,
    project_name VARCHAR(180) NOT NULL,
    site_location VARCHAR(160) NOT NULL,
    project_manager VARCHAR(120) NOT NULL,
    progress_pct SMALLINT NOT NULL DEFAULT 0, -- 0..100
    health_status VARCHAR(24) NOT NULL DEFAULT 'On Track', -- On Track | At Risk | Delayed | Completed
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (tenant_id, project_code)
);

CREATE TABLE IF NOT EXISTS ops_fleet_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    unit_code VARCHAR(48) NOT NULL,
    vehicle_type VARCHAR(64) NOT NULL,
    driver_name VARCHAR(120) NOT NULL,
    route_or_site VARCHAR(160) NOT NULL,
    odometer_km INTEGER NOT NULL DEFAULT 0,
    readiness_status VARCHAR(24) NOT NULL DEFAULT 'Ready', -- Ready | Maintenance | Breakdown
    recorded_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS ops_warehouse_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    sku_code VARCHAR(48) NOT NULL,
    item_name VARCHAR(180) NOT NULL,
    category VARCHAR(48) NOT NULL DEFAULT 'PPE', -- PPE | Safety Sign | Consumable | Spare Part
    stock_qty INTEGER NOT NULL DEFAULT 0,
    min_stock_qty INTEGER NOT NULL DEFAULT 10,
    unit VARCHAR(24) NOT NULL DEFAULT 'Pcs',
    warehouse_location VARCHAR(120) NOT NULL DEFAULT 'Main Store',
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (tenant_id, sku_code)
);

CREATE TABLE IF NOT EXISTS ops_lms_courses (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    course_code VARCHAR(32) NOT NULL,
    title VARCHAR(200) NOT NULL,
    category VARCHAR(64) NOT NULL DEFAULT 'Mandatory HSE',
    duration_minutes INTEGER NOT NULL DEFAULT 30,
    pass_score SMALLINT NOT NULL DEFAULT 80,
    enrolled_count INTEGER NOT NULL DEFAULT 0,
    status VARCHAR(24) NOT NULL DEFAULT 'Published', -- Draft | Published
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (tenant_id, course_code)
);

-- Enable PostgreSQL Row-Level Security (RLS) on all 7 tables
ALTER TABLE ops_iso_audits ENABLE ROW LEVEL SECURITY;
ALTER TABLE ops_documents ENABLE ROW LEVEL SECURITY;
ALTER TABLE ops_it_tickets ENABLE ROW LEVEL SECURITY;
ALTER TABLE ops_projects ENABLE ROW LEVEL SECURITY;
ALTER TABLE ops_fleet_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE ops_warehouse_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE ops_lms_courses ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS tenant_isolation_ops_iso_audits ON ops_iso_audits;
CREATE POLICY tenant_isolation_ops_iso_audits ON ops_iso_audits
    USING (tenant_id = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

DROP POLICY IF EXISTS tenant_isolation_ops_documents ON ops_documents;
CREATE POLICY tenant_isolation_ops_documents ON ops_documents
    USING (tenant_id = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

DROP POLICY IF EXISTS tenant_isolation_ops_it_tickets ON ops_it_tickets;
CREATE POLICY tenant_isolation_ops_it_tickets ON ops_it_tickets
    USING (tenant_id = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

DROP POLICY IF EXISTS tenant_isolation_ops_projects ON ops_projects;
CREATE POLICY tenant_isolation_ops_projects ON ops_projects
    USING (tenant_id = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

DROP POLICY IF EXISTS tenant_isolation_ops_fleet_logs ON ops_fleet_logs;
CREATE POLICY tenant_isolation_ops_fleet_logs ON ops_fleet_logs
    USING (tenant_id = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

DROP POLICY IF EXISTS tenant_isolation_ops_warehouse_items ON ops_warehouse_items;
CREATE POLICY tenant_isolation_ops_warehouse_items ON ops_warehouse_items
    USING (tenant_id = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

DROP POLICY IF EXISTS tenant_isolation_ops_lms_courses ON ops_lms_courses;
CREATE POLICY tenant_isolation_ops_lms_courses ON ops_lms_courses
    USING (tenant_id = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);
