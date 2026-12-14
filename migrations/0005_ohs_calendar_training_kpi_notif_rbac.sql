-- 0005_ohs_calendar_training_kpi_notif_rbac.sql
-- ZeroHarm Occupational Health & Safety (zh-ohs) Remaining Modules:
-- Safety Calendar, Training & Competency Matrix, KPI/Leading-Lagging Indicators,
-- Notifications, and AI Copilot Audit Log.
-- Every table enforces tenant_id + PostgreSQL Row-Level Security (RLS).

CREATE TABLE IF NOT EXISTS ohs_calendar_tasks (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    title VARCHAR(200) NOT NULL,
    category VARCHAR(48) NOT NULL DEFAULT 'Safety Meeting',
    due_date DATE NOT NULL,
    pic_name VARCHAR(120) NOT NULL,
    is_done BOOLEAN NOT NULL DEFAULT FALSE,
    notes TEXT NOT NULL DEFAULT '',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS ohs_training_records (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    badge_id VARCHAR(48) NOT NULL,
    employee_name VARCHAR(150) NOT NULL,
    position VARCHAR(120) NOT NULL DEFAULT '',
    course_name VARCHAR(160) NOT NULL,
    certificate_no VARCHAR(64) NOT NULL DEFAULT '',
    issued_date DATE NOT NULL,
    expires_date DATE NULL,
    status VARCHAR(24) NOT NULL DEFAULT 'Valid', -- Valid | Expiring Soon | Expired
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS ohs_kpi_indicators (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    period_ym VARCHAR(16) NOT NULL, -- e.g. 2026-12
    indicator_type VARCHAR(24) NOT NULL DEFAULT 'Leading', -- Leading | Lagging
    parameter_name VARCHAR(160) NOT NULL,
    target_value DOUBLE PRECISION NOT NULL DEFAULT 0,
    actual_value DOUBLE PRECISION NOT NULL DEFAULT 0,
    unit VARCHAR(32) NOT NULL DEFAULT 'Count',
    notes TEXT NOT NULL DEFAULT '',
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS ohs_notifications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    title VARCHAR(200) NOT NULL,
    message TEXT NOT NULL,
    severity VARCHAR(24) NOT NULL DEFAULT 'Info', -- Info | Warning | Critical
    is_read BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS ohs_ai_copilot_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id UUID NOT NULL REFERENCES tenants(id) ON DELETE CASCADE,
    actor_name VARCHAR(120) NOT NULL,
    prompt TEXT NOT NULL,
    response_summary TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_ohs_calendar_tenant ON ohs_calendar_tasks (tenant_id, due_date ASC);
CREATE INDEX IF NOT EXISTS idx_ohs_training_tenant_badge ON ohs_training_records (tenant_id, badge_id);
CREATE INDEX IF NOT EXISTS idx_ohs_kpi_tenant_period ON ohs_kpi_indicators (tenant_id, period_ym DESC);
CREATE INDEX IF NOT EXISTS idx_ohs_notif_tenant_read ON ohs_notifications (tenant_id, is_read, created_at DESC);

ALTER TABLE ohs_calendar_tasks ENABLE ROW LEVEL SECURITY;
ALTER TABLE ohs_training_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE ohs_kpi_indicators ENABLE ROW LEVEL SECURITY;
ALTER TABLE ohs_notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE ohs_ai_copilot_logs ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS tenant_isolation_ohs_calendar_tasks ON ohs_calendar_tasks;
CREATE POLICY tenant_isolation_ohs_calendar_tasks ON ohs_calendar_tasks
    USING (tenant_id = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

DROP POLICY IF EXISTS tenant_isolation_ohs_training_records ON ohs_training_records;
CREATE POLICY tenant_isolation_ohs_training_records ON ohs_training_records
    USING (tenant_id = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

DROP POLICY IF EXISTS tenant_isolation_ohs_kpi_indicators ON ohs_kpi_indicators;
CREATE POLICY tenant_isolation_ohs_kpi_indicators ON ohs_kpi_indicators
    USING (tenant_id = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

DROP POLICY IF EXISTS tenant_isolation_ohs_notifications ON ohs_notifications;
CREATE POLICY tenant_isolation_ohs_notifications ON ohs_notifications
    USING (tenant_id = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

DROP POLICY IF EXISTS tenant_isolation_ohs_ai_copilot_logs ON ohs_ai_copilot_logs;
CREATE POLICY tenant_isolation_ohs_ai_copilot_logs ON ohs_ai_copilot_logs
    USING (tenant_id = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);
