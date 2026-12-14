-- 0004_ohs_risk_emergency_env_moment.sql
-- ZeroHarm Occupational Health & Safety (zh-ohs) Extended Modules:
-- Risk Register (HIRADC/JSA/JHA/IBAPR/BowTie/HAZOP), Emergency Drills, Environment Logs, Safety Moment
-- Every table enforces tenant_id + PostgreSQL Row-Level Security (RLS).

CREATE TABLE IF NOT EXISTS ohs_risk_registers (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    risk_code VARCHAR(32) NOT NULL,
    methodology VARCHAR(24) NOT NULL DEFAULT 'HIRADC', -- HIRADC | JSA | JHA | IBAPR | BowTie | HAZOP
    activity_or_job VARCHAR(200) NOT NULL,
    hazard_description TEXT NOT NULL,
    location VARCHAR(160) NOT NULL,
    likelihood SMALLINT NOT NULL DEFAULT 3, -- 1..5
    severity SMALLINT NOT NULL DEFAULT 3,   -- 1..5
    risk_score SMALLINT NOT NULL DEFAULT 9,
    risk_rating VARCHAR(24) NOT NULL DEFAULT 'Medium', -- Low | Medium | High | Extreme
    existing_controls TEXT NOT NULL DEFAULT '',
    owner_name VARCHAR(120) NOT NULL,
    status VARCHAR(24) NOT NULL DEFAULT 'Active',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (tenant_id, risk_code)
);

CREATE TABLE IF NOT EXISTS ohs_emergency_drills (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    drill_code VARCHAR(32) NOT NULL,
    scenario_type VARCHAR(64) NOT NULL, -- Fire | Chemical Spill | Earthquake | Confined Space Rescue | Medical Evac
    location VARCHAR(160) NOT NULL,
    coordinator_name VARCHAR(120) NOT NULL,
    participants_count INTEGER NOT NULL DEFAULT 0,
    evacuation_minutes INTEGER NULL,
    status VARCHAR(24) NOT NULL DEFAULT 'Planned', -- Planned | Completed
    evaluation_notes TEXT NOT NULL DEFAULT '',
    scheduled_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (tenant_id, drill_code)
);

CREATE TABLE IF NOT EXISTS ohs_env_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    log_code VARCHAR(32) NOT NULL,
    category VARCHAR(48) NOT NULL, -- B3 Waste | Non-B3 Waste | Water pH | Noise dB | Energy/Genset | Spill
    location VARCHAR(160) NOT NULL,
    metric_value VARCHAR(64) NOT NULL,
    unit VARCHAR(32) NOT NULL DEFAULT '',
    compliance_status VARCHAR(24) NOT NULL DEFAULT 'Compliant', -- Compliant | Exceeds Threshold
    recorded_by VARCHAR(120) NOT NULL,
    notes TEXT NOT NULL DEFAULT '',
    recorded_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (tenant_id, log_code)
);

CREATE TABLE IF NOT EXISTS ohs_safety_moments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    title VARCHAR(200) NOT NULL,
    category VARCHAR(48) NOT NULL DEFAULT 'Safety Share',
    body TEXT NOT NULL,
    author_name VARCHAR(120) NOT NULL,
    likes_count INTEGER NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_ohs_risk_tenant ON ohs_risk_registers (tenant_id, risk_score DESC, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_ohs_emergency_tenant ON ohs_emergency_drills (tenant_id, scheduled_at DESC);
CREATE INDEX IF NOT EXISTS idx_ohs_env_tenant ON ohs_env_logs (tenant_id, recorded_at DESC);
CREATE INDEX IF NOT EXISTS idx_ohs_moments_tenant ON ohs_safety_moments (tenant_id, created_at DESC);

ALTER TABLE ohs_risk_registers ENABLE ROW LEVEL SECURITY;
ALTER TABLE ohs_emergency_drills ENABLE ROW LEVEL SECURITY;
ALTER TABLE ohs_env_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE ohs_safety_moments ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS tenant_isolation_ohs_risk_registers ON ohs_risk_registers;
CREATE POLICY tenant_isolation_ohs_risk_registers ON ohs_risk_registers
    USING (tenant_id = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

DROP POLICY IF EXISTS tenant_isolation_ohs_emergency_drills ON ohs_emergency_drills;
CREATE POLICY tenant_isolation_ohs_emergency_drills ON ohs_emergency_drills
    USING (tenant_id = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

DROP POLICY IF EXISTS tenant_isolation_ohs_env_logs ON ohs_env_logs;
CREATE POLICY tenant_isolation_ohs_env_logs ON ohs_env_logs
    USING (tenant_id = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

DROP POLICY IF EXISTS tenant_isolation_ohs_safety_moments ON ohs_safety_moments;
CREATE POLICY tenant_isolation_ohs_safety_moments ON ohs_safety_moments
    USING (tenant_id = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);
