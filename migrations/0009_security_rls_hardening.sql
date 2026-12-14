-- 0009_security_rls_hardening.sql
-- ZeroHarm Enterprise Suite — Hardened PostgreSQL 17 Security & 100% English Schema Enforcement
-- 1. Lock down PUBLIC schema creation privileges.
-- 2. Enforce ENABLE + FORCE ROW LEVEL SECURITY with both USING and WITH CHECK on all tenant-scoped tables.
-- 3. Enforce strict immutability on audit_logs (no UPDATE / DELETE allowed).

REVOKE CREATE ON SCHEMA public FROM PUBLIC;

-- Apply ENABLE + FORCE RLS and dual USING/WITH CHECK policies to every tenant-scoped table in public
DO $$
DECLARE
    tbl RECORD;
    pol_name TEXT;
BEGIN
    FOR tbl IN
        SELECT c.table_name
        FROM information_schema.columns c
        JOIN information_schema.tables t
          ON t.table_schema = c.table_schema AND t.table_name = c.table_name
        WHERE c.table_schema = 'public'
          AND t.table_type = 'BASE TABLE'
          AND c.column_name = 'tenant_id'
    LOOP
        pol_name := 'rls_tenant_isolation_' || tbl.table_name;
        EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY;', tbl.table_name);
        EXECUTE format('ALTER TABLE public.%I FORCE ROW LEVEL SECURITY;', tbl.table_name);
        EXECUTE format('DROP POLICY IF EXISTS %I ON public.%I;', pol_name, tbl.table_name);
        EXECUTE format(
            'CREATE POLICY %I ON public.%I
             USING (tenant_id = NULLIF(current_setting(''app.current_tenant_id'', true), '''')::uuid)
             WITH CHECK (tenant_id = NULLIF(current_setting(''app.current_tenant_id'', true), '''')::uuid);',
            pol_name, tbl.table_name
        );
    END LOOP;
END $$;

-- Enforce strict immutability on public.security_audit_logs (append-only)
CREATE OR REPLACE FUNCTION public.prevent_audit_log_mutation()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    RAISE EXCEPTION 'security_audit_logs is immutable: % operations are strictly prohibited', TG_OP;
END;
$$;

DROP TRIGGER IF EXISTS trg_security_audit_logs_immutable ON public.security_audit_logs;
CREATE TRIGGER trg_security_audit_logs_immutable
BEFORE UPDATE OR DELETE ON public.security_audit_logs
FOR EACH ROW
EXECUTE FUNCTION public.prevent_audit_log_mutation();
