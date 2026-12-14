-- 0001_sso_and_license.sql
-- ZeroHarm Enterprise Suite (PostgreSQL 16/17)
-- Core Tenants, Centralized IAM (SSO), Sessions, Audit Trail, & License State

CREATE EXTENSION IF NOT EXISTS "pgcrypto";

CREATE TABLE IF NOT EXISTS tenants (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    slug VARCHAR(64) NOT NULL UNIQUE,
    company_name VARCHAR(180) NOT NULL,
    primary_domain VARCHAR(180) NOT NULL UNIQUE,
    logo_url TEXT NULL,
    status VARCHAR(32) NOT NULL DEFAULT 'active',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS sso_users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    username VARCHAR(64) NOT NULL,
    full_name VARCHAR(150) NOT NULL,
    email VARCHAR(180) NOT NULL,
    whatsapp_number VARCHAR(32) NULL,
    password_hash TEXT NOT NULL,
    global_role VARCHAR(48) NOT NULL DEFAULT 'worker',
    status VARCHAR(24) NOT NULL DEFAULT 'active',
    two_factor_enabled BOOLEAN NOT NULL DEFAULT FALSE,
    totp_secret TEXT NULL,
    google_sub VARCHAR(128) NULL,
    microsoft_oid VARCHAR(128) NULL,
    last_login_at TIMESTAMPTZ NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (tenant_id, email),
    UNIQUE (tenant_id, username)
);

CREATE TABLE IF NOT EXISTS license_records (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    license_id VARCHAR(64) NOT NULL UNIQUE,
    license_type VARCHAR(32) NOT NULL,
    raw_envelope JSONB NOT NULL,
    installed_by UUID NULL REFERENCES sso_users(id) ON DELETE SET NULL,
    installed_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS security_audit_logs (
    id BIGSERIAL PRIMARY KEY,
    tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    actor_user_id UUID NULL REFERENCES sso_users(id) ON DELETE SET NULL,
    event_type VARCHAR(64) NOT NULL,
    ip_address VARCHAR(64) NULL,
    metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Enable PostgreSQL Row-Level Security (RLS)
ALTER TABLE sso_users ENABLE ROW LEVEL SECURITY;
ALTER TABLE license_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE security_audit_logs ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS tenant_isolation_sso_users ON sso_users;
CREATE POLICY tenant_isolation_sso_users ON sso_users
    USING (tenant_id = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

DROP POLICY IF EXISTS tenant_isolation_license_records ON license_records;
CREATE POLICY tenant_isolation_license_records ON license_records
    USING (tenant_id = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

DROP POLICY IF EXISTS tenant_isolation_audit_logs ON security_audit_logs;
CREATE POLICY tenant_isolation_audit_logs ON security_audit_logs
    USING (tenant_id = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);
