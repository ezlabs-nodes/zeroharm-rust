-- 0009_legacy_parity_tables.sql
-- Auto-generated 100% Zero-Data-Loss parity DDL from MySQL profile: zeroharm
-- Generated at: 2026-12-14T08:07:42.306019+00:00
-- Every table includes _zh_tenant_id UUID + PostgreSQL Row-Level Security (RLS).

CREATE SCHEMA IF NOT EXISTS "legacy_pdcs_db";
CREATE TABLE IF NOT EXISTS "legacy_pdcs_db"."alerts" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_alert" INTEGER NULL,
    "id_karyawan" INTEGER NULL,
    "alert_type" TEXT NULL,
    "severity" TEXT NULL,
    "title" TEXT NULL,
    "message" TEXT NULL,
    "is_sent" SMALLINT NULL,
    "sent_via" TEXT NULL,
    "sent_at" TIMESTAMPTZ NULL,
    "acknowledged_by" INTEGER NULL,
    "acknowledged_at" TIMESTAMPTZ NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_pdcs_db"."alerts" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_alerts" ON "legacy_pdcs_db"."alerts";
CREATE POLICY "rls_alerts" ON "legacy_pdcs_db"."alerts"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_pdcs_db";
CREATE TABLE IF NOT EXISTS "legacy_pdcs_db"."apriori_rules" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_rule" INTEGER NULL,
    "rule_text" TEXT NULL,
    "support" NUMERIC(5,2) NULL,
    "confidence" NUMERIC(5,2) NULL,
    "lift" NUMERIC(5,2) NULL,
    "is_active" SMALLINT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_pdcs_db"."apriori_rules" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_apriori_rules" ON "legacy_pdcs_db"."apriori_rules";
CREATE POLICY "rls_apriori_rules" ON "legacy_pdcs_db"."apriori_rules"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_pdcs_db";
CREATE TABLE IF NOT EXISTS "legacy_pdcs_db"."cv_settings" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_setting" INTEGER NULL,
    "setting_key" TEXT NULL,
    "setting_value" TEXT NULL,
    "setting_type" TEXT NULL,
    "description" TEXT NULL,
    "updated_by" INTEGER NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_pdcs_db"."cv_settings" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_cv_settings" ON "legacy_pdcs_db"."cv_settings";
CREATE POLICY "rls_cv_settings" ON "legacy_pdcs_db"."cv_settings"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_pdcs_db";
CREATE TABLE IF NOT EXISTS "legacy_pdcs_db"."dashboard_logs" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_log" INTEGER NULL,
    "id_user" INTEGER NULL,
    "action" TEXT NULL,
    "module" TEXT NULL,
    "details" TEXT NULL,
    "ip_address" TEXT NULL,
    "user_agent" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_pdcs_db"."dashboard_logs" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_dashboard_logs" ON "legacy_pdcs_db"."dashboard_logs";
CREATE POLICY "rls_dashboard_logs" ON "legacy_pdcs_db"."dashboard_logs"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_pdcs_db";
CREATE TABLE IF NOT EXISTS "legacy_pdcs_db"."detections" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_detection" INTEGER NULL,
    "id_karyawan" INTEGER NULL,
    "detection_type" TEXT NULL,
    "detection_result" TEXT NULL,
    "confidence" DOUBLE PRECISION NULL,
    "image_path" TEXT NULL,
    "video_frame" INTEGER NULL,
    "risk_score" INTEGER NULL,
    "metadata" JSONB NULL,
    "session_id" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_pdcs_db"."detections" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_detections" ON "legacy_pdcs_db"."detections";
CREATE POLICY "rls_detections" ON "legacy_pdcs_db"."detections"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_pdcs_db";
CREATE TABLE IF NOT EXISTS "legacy_pdcs_db"."fatigue_data" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_fatigue" INTEGER NULL,
    "id_karyawan" INTEGER NULL,
    "session_id" TEXT NULL,
    "fatigue_score" INTEGER NULL,
    "blink_rate" INTEGER NULL,
    "yawn_count" INTEGER NULL,
    "eye_aspect_ratio" NUMERIC(5,3) NULL,
    "mouth_aspect_ratio" NUMERIC(5,3) NULL,
    "head_pose_x" NUMERIC(5,2) NULL,
    "head_pose_y" NUMERIC(5,2) NULL,
    "head_pose_z" NUMERIC(5,2) NULL,
    "duration_seconds" INTEGER NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_pdcs_db"."fatigue_data" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_fatigue_data" ON "legacy_pdcs_db"."fatigue_data";
CREATE POLICY "rls_fatigue_data" ON "legacy_pdcs_db"."fatigue_data"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_pdcs_db";
CREATE TABLE IF NOT EXISTS "legacy_pdcs_db"."forecast_data" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_forecast" INTEGER NULL,
    "forecast_date" DATE NULL,
    "predicted_incidents" NUMERIC(8,2) NULL,
    "predicted_workload_hours" NUMERIC(8,2) NULL,
    "model_version" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_pdcs_db"."forecast_data" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_forecast_data" ON "legacy_pdcs_db"."forecast_data";
CREATE POLICY "rls_forecast_data" ON "legacy_pdcs_db"."forecast_data"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_pdcs_db";
CREATE TABLE IF NOT EXISTS "legacy_pdcs_db"."hazard_reports" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_report" INTEGER NULL,
    "id_karyawan" INTEGER NULL,
    "deskripsi" TEXT NULL,
    "lokasi" TEXT NULL,
    "urgency_score" INTEGER NULL,
    "urgency_class" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_pdcs_db"."hazard_reports" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_hazard_reports" ON "legacy_pdcs_db"."hazard_reports";
CREATE POLICY "rls_hazard_reports" ON "legacy_pdcs_db"."hazard_reports"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_pdcs_db";
CREATE TABLE IF NOT EXISTS "legacy_pdcs_db"."karyawan" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_karyawan" INTEGER NULL,
    "id_pegawai" TEXT NULL,
    "nik" TEXT NULL,
    "nama_lengkap" TEXT NULL,
    "tempat_lahir" TEXT NULL,
    "tanggal_lahir" DATE NULL,
    "jenis_kelamin" TEXT NULL,
    "jabatan" TEXT NULL,
    "divisi" TEXT NULL,
    "department" TEXT NULL,
    "status_aktif" SMALLINT NULL,
    "tanggal_masuk" DATE NULL,
    "tanggal_keluar" DATE NULL,
    "foto" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_pdcs_db"."karyawan" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_karyawan" ON "legacy_pdcs_db"."karyawan";
CREATE POLICY "rls_karyawan" ON "legacy_pdcs_db"."karyawan"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_pdcs_db";
CREATE TABLE IF NOT EXISTS "legacy_pdcs_db"."karyawan_clusters" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_cluster" INTEGER NULL,
    "id_karyawan" INTEGER NULL,
    "cluster_label" TEXT NULL,
    "total_reports" INTEGER NULL,
    "high_risk_reports" INTEGER NULL,
    "last_updated" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_pdcs_db"."karyawan_clusters" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_karyawan_clusters" ON "legacy_pdcs_db"."karyawan_clusters";
CREATE POLICY "rls_karyawan_clusters" ON "legacy_pdcs_db"."karyawan_clusters"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_pdcs_db";
CREATE TABLE IF NOT EXISTS "legacy_pdcs_db"."notification_log" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_notification" INTEGER NULL,
    "id_alert" INTEGER NULL,
    "channel" TEXT NULL,
    "recipient" TEXT NULL,
    "message" TEXT NULL,
    "status" TEXT NULL,
    "response" TEXT NULL,
    "sent_at" TIMESTAMPTZ NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_pdcs_db"."notification_log" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_notification_log" ON "legacy_pdcs_db"."notification_log";
CREATE POLICY "rls_notification_log" ON "legacy_pdcs_db"."notification_log"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_pdcs_db";
CREATE TABLE IF NOT EXISTS "legacy_pdcs_db"."pdcs_sessions" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_session" INTEGER NULL,
    "session_id" TEXT NULL,
    "started_by" INTEGER NULL,
    "camera_id" TEXT NULL,
    "total_detections" INTEGER NULL,
    "total_alerts" INTEGER NULL,
    "avg_risk_score" NUMERIC(5,2) NULL,
    "started_at" TIMESTAMPTZ NULL,
    "ended_at" TIMESTAMPTZ NULL,
    "status" TEXT NULL
);
ALTER TABLE "legacy_pdcs_db"."pdcs_sessions" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_pdcs_sessions" ON "legacy_pdcs_db"."pdcs_sessions";
CREATE POLICY "rls_pdcs_sessions" ON "legacy_pdcs_db"."pdcs_sessions"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_pdcs_db";
CREATE TABLE IF NOT EXISTS "legacy_pdcs_db"."pdcs_users" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_user" INTEGER NULL,
    "username" TEXT NULL,
    "email" TEXT NULL,
    "password" TEXT NULL,
    "full_name" TEXT NULL,
    "role" TEXT NULL,
    "foto_profil" TEXT NULL,
    "phone" TEXT NULL,
    "last_login" TIMESTAMPTZ NULL,
    "is_active" SMALLINT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_pdcs_db"."pdcs_users" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_pdcs_users" ON "legacy_pdcs_db"."pdcs_users";
CREATE POLICY "rls_pdcs_users" ON "legacy_pdcs_db"."pdcs_users"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_pdcs_db";
CREATE TABLE IF NOT EXISTS "legacy_pdcs_db"."personal_risk_scores" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_score" INTEGER NULL,
    "id_karyawan" INTEGER NULL,
    "risk_level" TEXT NULL,
    "probability" NUMERIC(5,2) NULL,
    "fatigue_avg" NUMERIC(5,2) NULL,
    "past_incidents" INTEGER NULL,
    "last_calculated" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_pdcs_db"."personal_risk_scores" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_personal_risk_scores" ON "legacy_pdcs_db"."personal_risk_scores";
CREATE POLICY "rls_personal_risk_scores" ON "legacy_pdcs_db"."personal_risk_scores"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_pdcs_db";
CREATE TABLE IF NOT EXISTS "legacy_pdcs_db"."pinch_data" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_pinch" INTEGER NULL,
    "id_karyawan" INTEGER NULL,
    "session_id" TEXT NULL,
    "object_type" TEXT NULL,
    "object_distance" INTEGER NULL,
    "hand_position_x" INTEGER NULL,
    "hand_position_y" INTEGER NULL,
    "risk_score" INTEGER NULL,
    "is_hazardous" SMALLINT NULL,
    "risk_level" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_pdcs_db"."pinch_data" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_pinch_data" ON "legacy_pdcs_db"."pinch_data";
CREATE POLICY "rls_pinch_data" ON "legacy_pdcs_db"."pinch_data"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_pdcs_db";
CREATE TABLE IF NOT EXISTS "legacy_pdcs_db"."safety_score" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_score" INTEGER NULL,
    "id_karyawan" INTEGER NULL,
    "period" TEXT NULL,
    "score" INTEGER NULL,
    "total_detections" INTEGER NULL,
    "violations" INTEGER NULL,
    "fatigue_incidents" INTEGER NULL,
    "pinch_incidents" INTEGER NULL,
    "apd_violations" INTEGER NULL,
    "risk_score_avg" NUMERIC(5,2) NULL,
    "last_updated" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_pdcs_db"."safety_score" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_safety_score" ON "legacy_pdcs_db"."safety_score";
CREATE POLICY "rls_safety_score" ON "legacy_pdcs_db"."safety_score"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_pdcs_db";
CREATE TABLE IF NOT EXISTS "legacy_pdcs_db"."spatial_hotspots" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_hotspot" INTEGER NULL,
    "zona" TEXT NULL,
    "latitude" NUMERIC(10,8) NULL,
    "longitude" NUMERIC(11,8) NULL,
    "incident_count" INTEGER NULL,
    "risk_weight" NUMERIC(5,2) NULL,
    "recorded_date" DATE NULL
);
ALTER TABLE "legacy_pdcs_db"."spatial_hotspots" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_spatial_hotspots" ON "legacy_pdcs_db"."spatial_hotspots";
CREATE POLICY "rls_spatial_hotspots" ON "legacy_pdcs_db"."spatial_hotspots"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_pdcs_db";
CREATE TABLE IF NOT EXISTS "legacy_pdcs_db"."users" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_user" INTEGER NULL,
    "username" TEXT NULL,
    "email" TEXT NULL,
    "password" TEXT NULL,
    "role" TEXT NULL,
    "foto_profil" TEXT NULL,
    "full_name" TEXT NULL,
    "phone" TEXT NULL,
    "last_login" TIMESTAMPTZ NULL,
    "is_active" SMALLINT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_pdcs_db"."users" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_users" ON "legacy_pdcs_db"."users";
CREATE POLICY "rls_users" ON "legacy_pdcs_db"."users"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_pdcs_db";
CREATE TABLE IF NOT EXISTS "legacy_pdcs_db"."wearable_data" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_wearable" INTEGER NULL,
    "id_karyawan" INTEGER NULL,
    "device_id" TEXT NULL,
    "heart_rate" INTEGER NULL,
    "heart_rate_status" TEXT NULL,
    "spo2" INTEGER NULL,
    "body_temperature" NUMERIC(4,1) NULL,
    "steps" INTEGER NULL,
    "calories" INTEGER NULL,
    "activity_type" TEXT NULL,
    "stress_level" INTEGER NULL,
    "battery_level" INTEGER NULL,
    "recorded_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_pdcs_db"."wearable_data" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_wearable_data" ON "legacy_pdcs_db"."wearable_data";
CREATE POLICY "rls_wearable_data" ON "legacy_pdcs_db"."wearable_data"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_audit";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_audit"."audit_checklists" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "audit_plan_id" INTEGER NULL,
    "clause_id" INTEGER NULL,
    "auditor_notes" TEXT NULL,
    "status" TEXT NULL,
    "evidence_files" TEXT NULL,
    "reviewed_by" INTEGER NULL,
    "reviewed_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_audit"."audit_checklists" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_audit_checklists" ON "legacy_terasmyi_dummy_audit"."audit_checklists";
CREATE POLICY "rls_audit_checklists" ON "legacy_terasmyi_dummy_audit"."audit_checklists"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_audit";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_audit"."audit_plans" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "audit_program_id" INTEGER NULL,
    "audit_type" TEXT NULL,
    "audit_date" DATE NULL,
    "audit_scope" TEXT NULL,
    "lead_auditor" INTEGER NULL,
    "team_members" TEXT NULL,
    "status" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_audit"."audit_plans" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_audit_plans" ON "legacy_terasmyi_dummy_audit"."audit_plans";
CREATE POLICY "rls_audit_plans" ON "legacy_terasmyi_dummy_audit"."audit_plans"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_audit";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_audit"."audit_programs" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "year" SMALLINT NULL,
    "description" TEXT NULL,
    "status" TEXT NULL,
    "created_by" INTEGER NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_audit"."audit_programs" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_audit_programs" ON "legacy_terasmyi_dummy_audit"."audit_programs";
CREATE POLICY "rls_audit_programs" ON "legacy_terasmyi_dummy_audit"."audit_programs"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_audit";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_audit"."audit_reports" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "audit_plan_id" INTEGER NULL,
    "report_number" TEXT NULL,
    "executive_summary" TEXT NULL,
    "total_nc_major" INTEGER NULL,
    "total_nc_minor" INTEGER NULL,
    "total_observations" INTEGER NULL,
    "recommendations" TEXT NULL,
    "file_path" TEXT NULL,
    "generated_by" INTEGER NULL,
    "generated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_audit"."audit_reports" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_audit_reports" ON "legacy_terasmyi_dummy_audit"."audit_reports";
CREATE POLICY "rls_audit_reports" ON "legacy_terasmyi_dummy_audit"."audit_reports"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_audit";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_audit"."evidence_documents" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "clause_id" INTEGER NULL,
    "title" TEXT NULL,
    "description" TEXT NULL,
    "file_path" TEXT NULL,
    "uploaded_by" INTEGER NULL,
    "uploaded_at" TIMESTAMPTZ NULL,
    "status" TEXT NULL
);
ALTER TABLE "legacy_terasmyi_dummy_audit"."evidence_documents" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_evidence_documents" ON "legacy_terasmyi_dummy_audit"."evidence_documents";
CREATE POLICY "rls_evidence_documents" ON "legacy_terasmyi_dummy_audit"."evidence_documents"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_audit";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_audit"."iso_45001_clauses" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "clause_number" TEXT NULL,
    "clause_title" TEXT NULL,
    "parent_id" INTEGER NULL,
    "requirement" TEXT NULL,
    "evidence_required" TEXT NULL
);
ALTER TABLE "legacy_terasmyi_dummy_audit"."iso_45001_clauses" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_iso_45001_clauses" ON "legacy_terasmyi_dummy_audit"."iso_45001_clauses";
CREATE POLICY "rls_iso_45001_clauses" ON "legacy_terasmyi_dummy_audit"."iso_45001_clauses"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_audit";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_audit"."nonconformities" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "audit_checklist_id" INTEGER NULL,
    "nc_number" TEXT NULL,
    "severity" TEXT NULL,
    "clause_reference" TEXT NULL,
    "description" TEXT NULL,
    "root_cause" TEXT NULL,
    "corrective_action" TEXT NULL,
    "responsible_person" INTEGER NULL,
    "due_date" DATE NULL,
    "status" TEXT NULL,
    "verification_evidence" TEXT NULL,
    "verified_by" INTEGER NULL,
    "verified_at" TIMESTAMPTZ NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_audit"."nonconformities" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_nonconformities" ON "legacy_terasmyi_dummy_audit"."nonconformities";
CREATE POLICY "rls_nonconformities" ON "legacy_terasmyi_dummy_audit"."nonconformities"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_audit";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_audit"."users" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "username" TEXT NULL,
    "password" TEXT NULL,
    "full_name" TEXT NULL,
    "email" TEXT NULL,
    "role" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_audit"."users" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_users" ON "legacy_terasmyi_dummy_audit"."users";
CREATE POLICY "rls_users" ON "legacy_terasmyi_dummy_audit"."users"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_csms";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_csms"."csms_alerts" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "contractor_id" INTEGER NULL,
    "alert_level" TEXT NULL,
    "alert_type" TEXT NULL,
    "alert_message" TEXT NULL,
    "risk_probability" NUMERIC(5,4) NULL,
    "top_risk_factors" TEXT NULL,
    "recommended_action" TEXT NULL,
    "acknowledged" SMALLINT NULL,
    "acknowledged_by" INTEGER NULL,
    "acknowledged_at" TIMESTAMPTZ NULL,
    "resolved" SMALLINT NULL,
    "resolved_at" TIMESTAMPTZ NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_csms"."csms_alerts" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_csms_alerts" ON "legacy_terasmyi_dummy_csms"."csms_alerts";
CREATE POLICY "rls_csms_alerts" ON "legacy_terasmyi_dummy_csms"."csms_alerts"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_csms";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_csms"."csms_audit_findings" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "audit_id" INTEGER NULL,
    "contractor_id" INTEGER NULL,
    "finding_text" TEXT NULL,
    "hazard_category" TEXT NULL,
    "nlp_confidence" NUMERIC(4,3) NULL,
    "severity" TEXT NULL,
    "status" TEXT NULL,
    "corrective_action" TEXT NULL,
    "deadline_date" DATE NULL,
    "closed_at" TIMESTAMPTZ NULL,
    "closed_by" INTEGER NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_csms"."csms_audit_findings" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_csms_audit_findings" ON "legacy_terasmyi_dummy_csms"."csms_audit_findings";
CREATE POLICY "rls_csms_audit_findings" ON "legacy_terasmyi_dummy_csms"."csms_audit_findings"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_csms";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_csms"."csms_audit_log" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" BIGINT NULL,
    "user_id" INTEGER NULL,
    "action" TEXT NULL,
    "entity_type" TEXT NULL,
    "entity_id" INTEGER NULL,
    "details" JSONB NULL,
    "ip_address" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_csms"."csms_audit_log" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_csms_audit_log" ON "legacy_terasmyi_dummy_csms"."csms_audit_log";
CREATE POLICY "rls_csms_audit_log" ON "legacy_terasmyi_dummy_csms"."csms_audit_log"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_csms";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_csms"."csms_audit_schedules" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "contractor_id" INTEGER NULL,
    "auditor_id" INTEGER NULL,
    "audit_type" TEXT NULL,
    "cadence" TEXT NULL,
    "scheduled_date" DATE NULL,
    "due_date" DATE NULL,
    "completed_at" TIMESTAMPTZ NULL,
    "score" NUMERIC(5,2) NULL,
    "status" TEXT NULL,
    "is_on_time" SMALLINT NULL,
    "reminder_t7_sent" SMALLINT NULL,
    "alert_overdue_sent" SMALLINT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_csms"."csms_audit_schedules" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_csms_audit_schedules" ON "legacy_terasmyi_dummy_csms"."csms_audit_schedules";
CREATE POLICY "rls_csms_audit_schedules" ON "legacy_terasmyi_dummy_csms"."csms_audit_schedules"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_csms";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_csms"."csms_certificates" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "contractor_id" INTEGER NULL,
    "cert_number" TEXT NULL,
    "risk_tier" TEXT NULL,
    "issue_date" DATE NULL,
    "expiry_date" DATE NULL,
    "validity_months" INTEGER NULL,
    "pdf_path" TEXT NULL,
    "qr_code_url" TEXT NULL,
    "verification_token" TEXT NULL,
    "status" TEXT NULL,
    "generated_by" INTEGER NULL,
    "generated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_csms"."csms_certificates" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_csms_certificates" ON "legacy_terasmyi_dummy_csms"."csms_certificates";
CREATE POLICY "rls_csms_certificates" ON "legacy_terasmyi_dummy_csms"."csms_certificates"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_csms";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_csms"."csms_contractor_documents" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "contractor_id" INTEGER NULL,
    "doc_type" TEXT NULL,
    "doc_name" TEXT NULL,
    "file_path" TEXT NULL,
    "file_size_kb" INTEGER NULL,
    "version" INTEGER NULL,
    "expiry_date" DATE NULL,
    "is_blocking" SMALLINT NULL,
    "status" TEXT NULL,
    "uploaded_by" INTEGER NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_csms"."csms_contractor_documents" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_csms_contractor_documents" ON "legacy_terasmyi_dummy_csms"."csms_contractor_documents";
CREATE POLICY "rls_csms_contractor_documents" ON "legacy_terasmyi_dummy_csms"."csms_contractor_documents"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_csms";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_csms"."csms_contractors" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "company_name" TEXT NULL,
    "npwp" TEXT NULL,
    "business_license" TEXT NULL,
    "contact_person" TEXT NULL,
    "phone" TEXT NULL,
    "email" TEXT NULL,
    "lifecycle_stage" TEXT NULL,
    "contract_status" TEXT NULL,
    "static_score" NUMERIC(5,2) NULL,
    "dynamic_score" NUMERIC(5,4) NULL,
    "risk_tier" TEXT NULL,
    "years_of_experience" INTEGER NULL,
    "company_size" TEXT NULL,
    "total_workers" INTEGER NULL,
    "trir_rate" NUMERIC(6,3) NULL,
    "ltifr_rate" NUMERIC(6,3) NULL,
    "man_hours_last_month" INTEGER NULL,
    "near_miss_count_30d" INTEGER NULL,
    "audit_cadence" TEXT NULL,
    "last_audit_date" DATE NULL,
    "next_audit_due" DATE NULL,
    "under_reporting_flag" SMALLINT NULL,
    "notes" TEXT NULL,
    "created_by" INTEGER NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_csms"."csms_contractors" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_csms_contractors" ON "legacy_terasmyi_dummy_csms"."csms_contractors";
CREATE POLICY "rls_csms_contractors" ON "legacy_terasmyi_dummy_csms"."csms_contractors"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_csms";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_csms"."csms_document_verifications" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "document_id" INTEGER NULL,
    "contractor_id" INTEGER NULL,
    "verification_status" TEXT NULL,
    "rejection_reason" TEXT NULL,
    "comment" TEXT NULL,
    "verified_by" INTEGER NULL,
    "verified_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_csms"."csms_document_verifications" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_csms_document_verifications" ON "legacy_terasmyi_dummy_csms"."csms_document_verifications";
CREATE POLICY "rls_csms_document_verifications" ON "legacy_terasmyi_dummy_csms"."csms_document_verifications"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_csms";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_csms"."csms_ml_prediction_logs" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "contractor_id" INTEGER NULL,
    "prediction_type" TEXT NULL,
    "model_version" TEXT NULL,
    "risk_score" NUMERIC(5,4) NULL,
    "risk_tier" TEXT NULL,
    "shap_values" JSONB NULL,
    "anomaly_score" NUMERIC(5,4) NULL,
    "anomaly_flag" SMALLINT NULL,
    "features_snapshot" JSONB NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_csms"."csms_ml_prediction_logs" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_csms_ml_prediction_logs" ON "legacy_terasmyi_dummy_csms"."csms_ml_prediction_logs";
CREATE POLICY "rls_csms_ml_prediction_logs" ON "legacy_terasmyi_dummy_csms"."csms_ml_prediction_logs"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_csms";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_csms"."csms_risk_snapshots" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "contractor_id" INTEGER NULL,
    "snapshot_type" TEXT NULL,
    "static_score" NUMERIC(5,2) NULL,
    "dynamic_score" NUMERIC(5,4) NULL,
    "risk_tier" TEXT NULL,
    "trigger_event" TEXT NULL,
    "snapshot_data" JSONB NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_csms"."csms_risk_snapshots" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_csms_risk_snapshots" ON "legacy_terasmyi_dummy_csms"."csms_risk_snapshots";
CREATE POLICY "rls_csms_risk_snapshots" ON "legacy_terasmyi_dummy_csms"."csms_risk_snapshots"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_csms";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_csms"."csms_sensor_readings" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" BIGINT NULL,
    "contractor_id" INTEGER NULL,
    "location" TEXT NULL,
    "reading_time" TIMESTAMPTZ NULL,
    "gas_co_ppm" NUMERIC(8,2) NULL,
    "gas_ch4_ppm" NUMERIC(8,2) NULL,
    "gas_h2s_ppm" NUMERIC(8,2) NULL,
    "temperature_c" NUMERIC(5,1) NULL,
    "humidity_pct" NUMERIC(5,1) NULL,
    "dust_mg_m3" NUMERIC(8,3) NULL,
    "noise_db" NUMERIC(5,1) NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_csms"."csms_sensor_readings" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_csms_sensor_readings" ON "legacy_terasmyi_dummy_csms"."csms_sensor_readings";
CREATE POLICY "rls_csms_sensor_readings" ON "legacy_terasmyi_dummy_csms"."csms_sensor_readings"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_e_learning";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_e_learning"."lms_course_assignments" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_karyawan" INTEGER NULL,
    "id_course" INTEGER NULL,
    "assigned_by" TEXT NULL,
    "due_date" DATE NULL,
    "status" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_e_learning"."lms_course_assignments" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_lms_course_assignments" ON "legacy_terasmyi_dummy_e_learning"."lms_course_assignments";
CREATE POLICY "rls_lms_course_assignments" ON "legacy_terasmyi_dummy_e_learning"."lms_course_assignments"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_e_learning";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_e_learning"."lms_site_settings" (
    "_zh_tenant_id" UUID NOT NULL,
    "setting_key" TEXT NULL,
    "setting_value" TEXT NULL,
    "updated_by" TEXT NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_e_learning"."lms_site_settings" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_lms_site_settings" ON "legacy_terasmyi_dummy_e_learning"."lms_site_settings";
CREATE POLICY "rls_lms_site_settings" ON "legacy_terasmyi_dummy_e_learning"."lms_site_settings"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_e_learning";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_e_learning"."participant_password_resets" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_reset" INTEGER NULL,
    "id_participant" INTEGER NULL,
    "token" TEXT NULL,
    "expires_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_e_learning"."participant_password_resets" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_participant_password_resets" ON "legacy_terasmyi_dummy_e_learning"."participant_password_resets";
CREATE POLICY "rls_participant_password_resets" ON "legacy_terasmyi_dummy_e_learning"."participant_password_resets"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_e_learning";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_e_learning"."trainer_users" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_trainer" INTEGER NULL,
    "full_name" TEXT NULL,
    "email" TEXT NULL,
    "password" TEXT NULL,
    "role" TEXT NULL,
    "status" TEXT NULL,
    "last_login" TIMESTAMPTZ NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_e_learning"."trainer_users" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_trainer_users" ON "legacy_terasmyi_dummy_e_learning"."trainer_users";
CREATE POLICY "rls_trainer_users" ON "legacy_terasmyi_dummy_e_learning"."trainer_users"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_e_learning";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_e_learning"."training_certificates" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_certificate" INTEGER NULL,
    "id_participant" INTEGER NULL,
    "id_course" INTEGER NULL,
    "certificate_number" TEXT NULL,
    "issue_date" DATE NULL,
    "expiry_date" DATE NULL,
    "file_path" TEXT NULL,
    "synced_to_k3" SMALLINT NULL
);
ALTER TABLE "legacy_terasmyi_dummy_e_learning"."training_certificates" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_training_certificates" ON "legacy_terasmyi_dummy_e_learning"."training_certificates";
CREATE POLICY "rls_training_certificates" ON "legacy_terasmyi_dummy_e_learning"."training_certificates"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_e_learning";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_e_learning"."training_courses" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_course" INTEGER NULL,
    "course_code" TEXT NULL,
    "title" TEXT NULL,
    "short_description" TEXT NULL,
    "description" TEXT NULL,
    "category" TEXT NULL,
    "k3_training_name" TEXT NULL,
    "level" TEXT NULL,
    "thumbnail" TEXT NULL,
    "duration_hours" NUMERIC(5,2) NULL,
    "validity_months" INTEGER NULL,
    "passing_score" INTEGER NULL,
    "is_mandatory" SMALLINT NULL,
    "is_active" SMALLINT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_e_learning"."training_courses" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_training_courses" ON "legacy_terasmyi_dummy_e_learning"."training_courses";
CREATE POLICY "rls_training_courses" ON "legacy_terasmyi_dummy_e_learning"."training_courses"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_e_learning";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_e_learning"."training_enrollments" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_enrollment" INTEGER NULL,
    "id_participant" INTEGER NULL,
    "id_course" INTEGER NULL,
    "enrolled_at" TIMESTAMPTZ NULL,
    "progress_percent" INTEGER NULL,
    "status" TEXT NULL,
    "completed_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_e_learning"."training_enrollments" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_training_enrollments" ON "legacy_terasmyi_dummy_e_learning"."training_enrollments";
CREATE POLICY "rls_training_enrollments" ON "legacy_terasmyi_dummy_e_learning"."training_enrollments"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_e_learning";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_e_learning"."training_lesson_progress" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_progress" INTEGER NULL,
    "id_enrollment" INTEGER NULL,
    "id_lesson" INTEGER NULL,
    "is_completed" SMALLINT NULL,
    "watch_time" INTEGER NULL,
    "completed_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_e_learning"."training_lesson_progress" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_training_lesson_progress" ON "legacy_terasmyi_dummy_e_learning"."training_lesson_progress";
CREATE POLICY "rls_training_lesson_progress" ON "legacy_terasmyi_dummy_e_learning"."training_lesson_progress"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_e_learning";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_e_learning"."training_lessons" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_lesson" INTEGER NULL,
    "id_course" INTEGER NULL,
    "title" TEXT NULL,
    "content" TEXT NULL,
    "video_url" TEXT NULL,
    "lesson_order" INTEGER NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_e_learning"."training_lessons" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_training_lessons" ON "legacy_terasmyi_dummy_e_learning"."training_lessons";
CREATE POLICY "rls_training_lessons" ON "legacy_terasmyi_dummy_e_learning"."training_lessons"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_e_learning";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_e_learning"."training_participants" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_participant" INTEGER NULL,
    "participant_code" TEXT NULL,
    "hris_karyawan_id" INTEGER NULL,
    "full_name" TEXT NULL,
    "email" TEXT NULL,
    "phone" TEXT NULL,
    "company" TEXT NULL,
    "password" TEXT NULL,
    "is_verified" SMALLINT NULL,
    "status" TEXT NULL,
    "last_login" TIMESTAMPTZ NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_e_learning"."training_participants" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_training_participants" ON "legacy_terasmyi_dummy_e_learning"."training_participants";
CREATE POLICY "rls_training_participants" ON "legacy_terasmyi_dummy_e_learning"."training_participants"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_e_learning";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_e_learning"."training_quiz_attempts" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_attempt" INTEGER NULL,
    "id_enrollment" INTEGER NULL,
    "id_participant" INTEGER NULL,
    "id_course" INTEGER NULL,
    "score" INTEGER NULL,
    "total_questions" INTEGER NULL,
    "correct_answers" INTEGER NULL,
    "passed" SMALLINT NULL,
    "attempted_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_e_learning"."training_quiz_attempts" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_training_quiz_attempts" ON "legacy_terasmyi_dummy_e_learning"."training_quiz_attempts";
CREATE POLICY "rls_training_quiz_attempts" ON "legacy_terasmyi_dummy_e_learning"."training_quiz_attempts"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_e_learning";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_e_learning"."training_quiz_questions" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_question" INTEGER NULL,
    "id_course" INTEGER NULL,
    "question_text" TEXT NULL,
    "option_a" TEXT NULL,
    "option_b" TEXT NULL,
    "option_c" TEXT NULL,
    "option_d" TEXT NULL,
    "correct_option" TEXT NULL
);
ALTER TABLE "legacy_terasmyi_dummy_e_learning"."training_quiz_questions" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_training_quiz_questions" ON "legacy_terasmyi_dummy_e_learning"."training_quiz_questions";
CREATE POLICY "rls_training_quiz_questions" ON "legacy_terasmyi_dummy_e_learning"."training_quiz_questions"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_hris";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_hris"."attendance" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_attendance" INTEGER NULL,
    "id_karyawan" INTEGER NULL,
    "tanggal" DATE NULL,
    "check_in" TIME NULL,
    "check_out" TIME NULL,
    "check_in_location" TEXT NULL,
    "check_out_location" TEXT NULL,
    "check_in_lat" NUMERIC(10,8) NULL,
    "check_in_lng" NUMERIC(11,8) NULL,
    "check_out_lat" NUMERIC(10,8) NULL,
    "check_out_lng" NUMERIC(11,8) NULL,
    "status" TEXT NULL,
    "is_late" SMALLINT NULL,
    "late_minutes" INTEGER NULL,
    "keterangan" TEXT NULL,
    "check_in_method" TEXT NULL,
    "check_out_method" TEXT NULL,
    "face_confidence" NUMERIC(5,2) NULL,
    "overtime_hours" NUMERIC(4,1) NULL,
    "overtime_status" TEXT NULL,
    "overtime_reason" TEXT NULL,
    "approved_by" INTEGER NULL,
    "approved_at" TIMESTAMPTZ NULL,
    "created_at" TIMESTAMPTZ NULL,
    "source" TEXT NULL,
    "import_id" INTEGER NULL
);
ALTER TABLE "legacy_terasmyi_dummy_hris"."attendance" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_attendance" ON "legacy_terasmyi_dummy_hris"."attendance";
CREATE POLICY "rls_attendance" ON "legacy_terasmyi_dummy_hris"."attendance"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_hris";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_hris"."attendance_devices" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_device" INTEGER NULL,
    "serial_number" TEXT NULL,
    "device_name" TEXT NULL,
    "device_model" TEXT NULL,
    "id_proyek" INTEGER NULL,
    "ip_address" TEXT NULL,
    "last_heartbeat_at" TIMESTAMPTZ NULL,
    "last_attlog_at" TIMESTAMPTZ NULL,
    "today_logs" INTEGER NULL,
    "is_active" SMALLINT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_hris"."attendance_devices" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_attendance_devices" ON "legacy_terasmyi_dummy_hris"."attendance_devices";
CREATE POLICY "rls_attendance_devices" ON "legacy_terasmyi_dummy_hris"."attendance_devices"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_hris";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_hris"."attendance_security_logs" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_karyawan" INTEGER NULL,
    "event_type" TEXT NULL,
    "lat" NUMERIC(10,7) NULL,
    "lng" NUMERIC(10,7) NULL,
    "accuracy_m" NUMERIC(8,2) NULL,
    "device_info" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_hris"."attendance_security_logs" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_attendance_security_logs" ON "legacy_terasmyi_dummy_hris"."attendance_security_logs";
CREATE POLICY "rls_attendance_security_logs" ON "legacy_terasmyi_dummy_hris"."attendance_security_logs"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_hris";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_hris"."attendance_settings" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "setting_key" TEXT NULL,
    "setting_value" TEXT NULL,
    "description" TEXT NULL,
    "updated_by" INTEGER NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_hris"."attendance_settings" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_attendance_settings" ON "legacy_terasmyi_dummy_hris"."attendance_settings";
CREATE POLICY "rls_attendance_settings" ON "legacy_terasmyi_dummy_hris"."attendance_settings"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_hris";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_hris"."blacklist_karyawan" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "nik" TEXT NULL,
    "nama_lengkap" TEXT NULL,
    "alasan" TEXT NULL,
    "tanggal_blacklist" TIMESTAMPTZ NULL,
    "dibuat_oleh" TEXT NULL
);
ALTER TABLE "legacy_terasmyi_dummy_hris"."blacklist_karyawan" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_blacklist_karyawan" ON "legacy_terasmyi_dummy_hris"."blacklist_karyawan";
CREATE POLICY "rls_blacklist_karyawan" ON "legacy_terasmyi_dummy_hris"."blacklist_karyawan"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_hris";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_hris"."catatan_punishment_sp" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "nomor_surat" TEXT NULL,
    "id_karyawan" INTEGER NULL,
    "nik" TEXT NULL,
    "nama_karyawan" TEXT NULL,
    "jabatan" TEXT NULL,
    "divisi" TEXT NULL,
    "id_proyek" INTEGER NULL,
    "nama_proyek" TEXT NULL,
    "tingkat_hukuman" TEXT NULL,
    "kategori_pelanggaran" TEXT NULL,
    "tanggal_pelanggaran" DATE NULL,
    "tanggal_terbit" DATE NULL,
    "tanggal_berlaku_sampai" DATE NULL,
    "lokasi_kejadian" TEXT NULL,
    "deskripsi_pelanggaran" TEXT NULL,
    "pasal_aturan_dilanggar" TEXT NULL,
    "tindakan_sanksi" TEXT NULL,
    "komitmen_perbaikan" TEXT NULL,
    "diterbitkan_oleh" TEXT NULL,
    "jabatan_penerbit" TEXT NULL,
    "atasan_langsung" TEXT NULL,
    "saksi_hr_hse" TEXT NULL,
    "lampiran_dokumen" TEXT NULL,
    "status" TEXT NULL,
    "catatan_pencabutan" TEXT NULL,
    "rekomendasi_blacklist" SMALLINT NULL,
    "created_by" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_hris"."catatan_punishment_sp" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_catatan_punishment_sp" ON "legacy_terasmyi_dummy_hris"."catatan_punishment_sp";
CREATE POLICY "rls_catatan_punishment_sp" ON "legacy_terasmyi_dummy_hris"."catatan_punishment_sp"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_hris";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_hris"."employee_salary" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_karyawan" INTEGER NULL,
    "gaji_pokok" NUMERIC(15,2) NULL,
    "tunjangan_jabatan" NUMERIC(15,2) NULL,
    "tunjangan_transport" NUMERIC(15,2) NULL,
    "tunjangan_makan" NUMERIC(15,2) NULL,
    "tunjangan_lainnya" NUMERIC(15,2) NULL,
    "bpjs_kes_pct" NUMERIC(5,2) NULL,
    "bpjs_tk_pct" NUMERIC(5,2) NULL,
    "effective_date" DATE NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_hris"."employee_salary" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_employee_salary" ON "legacy_terasmyi_dummy_hris"."employee_salary";
CREATE POLICY "rls_employee_salary" ON "legacy_terasmyi_dummy_hris"."employee_salary"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_hris";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_hris"."face_encodings" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_karyawan" INTEGER NULL,
    "encoding_data" TEXT NULL,
    "image_data" TEXT NULL,
    "version" TEXT NULL,
    "confidence_score" NUMERIC(5,2) NULL,
    "enrolled_by" INTEGER NULL,
    "enrolled_at" TIMESTAMPTZ NULL,
    "last_used_at" TIMESTAMPTZ NULL,
    "is_active" SMALLINT NULL
);
ALTER TABLE "legacy_terasmyi_dummy_hris"."face_encodings" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_face_encodings" ON "legacy_terasmyi_dummy_hris"."face_encodings";
CREATE POLICY "rls_face_encodings" ON "legacy_terasmyi_dummy_hris"."face_encodings"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_hris";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_hris"."face_verification_logs" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" BIGINT NULL,
    "id_karyawan" INTEGER NULL,
    "session_id" TEXT NULL,
    "confidence_score" NUMERIC(5,2) NULL,
    "was_successful" SMALLINT NULL,
    "image_hash" TEXT NULL,
    "error_message" TEXT NULL,
    "ip_address" TEXT NULL,
    "user_agent" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_hris"."face_verification_logs" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_face_verification_logs" ON "legacy_terasmyi_dummy_hris"."face_verification_logs";
CREATE POLICY "rls_face_verification_logs" ON "legacy_terasmyi_dummy_hris"."face_verification_logs"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_hris";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_hris"."fingerprint_imports" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "filename" TEXT NULL,
    "imported_at" TIMESTAMPTZ NULL,
    "imported_by" INTEGER NULL,
    "total_records" INTEGER NULL,
    "status" TEXT NULL
);
ALTER TABLE "legacy_terasmyi_dummy_hris"."fingerprint_imports" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_fingerprint_imports" ON "legacy_terasmyi_dummy_hris"."fingerprint_imports";
CREATE POLICY "rls_fingerprint_imports" ON "legacy_terasmyi_dummy_hris"."fingerprint_imports"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_hris";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_hris"."hris_access_grants" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_user" INTEGER NULL,
    "username" TEXT NULL,
    "email" TEXT NULL,
    "scope_level" TEXT NULL,
    "allowed_project_id" INTEGER NULL,
    "role_label" TEXT NULL,
    "is_approved" SMALLINT NULL,
    "approved_by" TEXT NULL,
    "approved_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_hris"."hris_access_grants" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_hris_access_grants" ON "legacy_terasmyi_dummy_hris"."hris_access_grants";
CREATE POLICY "rls_hris_access_grants" ON "legacy_terasmyi_dummy_hris"."hris_access_grants"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_hris";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_hris"."hris_announcements" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "title" TEXT NULL,
    "content" TEXT NULL,
    "id_proyek" INTEGER NULL,
    "department" TEXT NULL,
    "priority" TEXT NULL,
    "is_pinned" SMALLINT NULL,
    "views_count" INTEGER NULL,
    "likes_count" INTEGER NULL,
    "author_name" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_hris"."hris_announcements" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_hris_announcements" ON "legacy_terasmyi_dummy_hris"."hris_announcements";
CREATE POLICY "rls_hris_announcements" ON "legacy_terasmyi_dummy_hris"."hris_announcements"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_hris";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_hris"."hris_awards" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "certificate_no" TEXT NULL,
    "id_karyawan" INTEGER NULL,
    "category" TEXT NULL,
    "period_label" TEXT NULL,
    "level" TEXT NULL,
    "points" INTEGER NULL,
    "description" TEXT NULL,
    "awarded_by" TEXT NULL,
    "awarded_date" DATE NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_hris"."hris_awards" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_hris_awards" ON "legacy_terasmyi_dummy_hris"."hris_awards";
CREATE POLICY "rls_hris_awards" ON "legacy_terasmyi_dummy_hris"."hris_awards"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_hris";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_hris"."hris_calendar_lists" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_user" INTEGER NULL,
    "id_proyek" INTEGER NULL,
    "name" TEXT NULL,
    "color" TEXT NULL,
    "is_default" SMALLINT NULL,
    "sort_order" INTEGER NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_hris"."hris_calendar_lists" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_hris_calendar_lists" ON "legacy_terasmyi_dummy_hris"."hris_calendar_lists";
CREATE POLICY "rls_hris_calendar_lists" ON "legacy_terasmyi_dummy_hris"."hris_calendar_lists"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_hris";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_hris"."hris_calendar_reminders" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_user" INTEGER NULL,
    "id_proyek" INTEGER NULL,
    "title" TEXT NULL,
    "notes" TEXT NULL,
    "due_date" DATE NULL,
    "reminder_time" TIME NULL,
    "priority" TEXT NULL,
    "status" TEXT NULL,
    "completed_at" TIMESTAMPTZ NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_hris"."hris_calendar_reminders" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_hris_calendar_reminders" ON "legacy_terasmyi_dummy_hris"."hris_calendar_reminders";
CREATE POLICY "rls_hris_calendar_reminders" ON "legacy_terasmyi_dummy_hris"."hris_calendar_reminders"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_hris";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_hris"."hris_calendar_tasks" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "list_id" INTEGER NULL,
    "id_user" INTEGER NULL,
    "id_proyek" INTEGER NULL,
    "title" TEXT NULL,
    "description" TEXT NULL,
    "task_date" DATE NULL,
    "start_time" TIME NULL,
    "end_time" TIME NULL,
    "is_all_day" SMALLINT NULL,
    "color_theme" TEXT NULL,
    "priority" TEXT NULL,
    "status" TEXT NULL,
    "assignees_json" TEXT NULL,
    "notify_channels" TEXT NULL,
    "is_broadcast" SMALLINT NULL,
    "completed_at" TIMESTAMPTZ NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_hris"."hris_calendar_tasks" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_hris_calendar_tasks" ON "legacy_terasmyi_dummy_hris"."hris_calendar_tasks";
CREATE POLICY "rls_hris_calendar_tasks" ON "legacy_terasmyi_dummy_hris"."hris_calendar_tasks"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_hris";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_hris"."hris_classification_promotions" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_karyawan" INTEGER NULL,
    "id_proyek" INTEGER NULL,
    "current_class" TEXT NULL,
    "target_class" TEXT NULL,
    "current_jabatan" TEXT NULL,
    "target_jabatan" TEXT NULL,
    "eval_performance" SMALLINT NULL,
    "eval_hse" SMALLINT NULL,
    "eval_attendance" SMALLINT NULL,
    "justification" TEXT NULL,
    "current_step" TEXT NULL,
    "submitted_by" TEXT NULL,
    "submitted_at" TIMESTAMPTZ NULL,
    "hr_approved_by" TEXT NULL,
    "hr_approved_at" TIMESTAMPTZ NULL,
    "hr_notes" TEXT NULL,
    "sm_approved_by" TEXT NULL,
    "sm_approved_at" TIMESTAMPTZ NULL,
    "sm_notes" TEXT NULL,
    "pm_approved_by" TEXT NULL,
    "pm_approved_at" TIMESTAMPTZ NULL,
    "pm_notes" TEXT NULL,
    "gm_hr_approved_by" TEXT NULL,
    "gm_hr_approved_at" TIMESTAMPTZ NULL,
    "gm_hr_notes" TEXT NULL,
    "rejected_by" TEXT NULL,
    "rejected_at" TIMESTAMPTZ NULL,
    "reject_reason" TEXT NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_hris"."hris_classification_promotions" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_hris_classification_promotions" ON "legacy_terasmyi_dummy_hris"."hris_classification_promotions";
CREATE POLICY "rls_hris_classification_promotions" ON "legacy_terasmyi_dummy_hris"."hris_classification_promotions"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_hris";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_hris"."hris_clients" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "client_name" TEXT NULL,
    "sector" TEXT NULL,
    "pic_name" TEXT NULL,
    "pic_phone" TEXT NULL,
    "pic_email" TEXT NULL,
    "address" TEXT NULL,
    "sla_status" TEXT NULL,
    "notes" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_hris"."hris_clients" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_hris_clients" ON "legacy_terasmyi_dummy_hris"."hris_clients";
CREATE POLICY "rls_hris_clients" ON "legacy_terasmyi_dummy_hris"."hris_clients"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_hris";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_hris"."hris_company_profile" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "company_name" TEXT NULL,
    "short_name" TEXT NULL,
    "ho_address" TEXT NULL,
    "phone" TEXT NULL,
    "email" TEXT NULL,
    "website" TEXT NULL,
    "npwp" TEXT NULL,
    "iso_certifications" TEXT NULL,
    "director_name" TEXT NULL,
    "updated_by" TEXT NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_hris"."hris_company_profile" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_hris_company_profile" ON "legacy_terasmyi_dummy_hris"."hris_company_profile";
CREATE POLICY "rls_hris_company_profile" ON "legacy_terasmyi_dummy_hris"."hris_company_profile"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_hris";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_hris"."hris_credit_score_ledger" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_karyawan" INTEGER NULL,
    "category" TEXT NULL,
    "points_delta" INTEGER NULL,
    "reference_id" INTEGER NULL,
    "description" TEXT NULL,
    "recorded_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_hris"."hris_credit_score_ledger" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_hris_credit_score_ledger" ON "legacy_terasmyi_dummy_hris"."hris_credit_score_ledger";
CREATE POLICY "rls_hris_credit_score_ledger" ON "legacy_terasmyi_dummy_hris"."hris_credit_score_ledger"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_hris";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_hris"."hris_employee_rosters" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_karyawan" INTEGER NULL,
    "id_proyek" INTEGER NULL,
    "roster_code" TEXT NULL,
    "cycle_start_date" DATE NULL,
    "fatigue_day_of_week" SMALLINT NULL,
    "is_active" SMALLINT NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_hris"."hris_employee_rosters" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_hris_employee_rosters" ON "legacy_terasmyi_dummy_hris"."hris_employee_rosters";
CREATE POLICY "rls_hris_employee_rosters" ON "legacy_terasmyi_dummy_hris"."hris_employee_rosters"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_hris";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_hris"."hris_holidays" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "name" TEXT NULL,
    "holiday_date" DATE NULL,
    "type" TEXT NULL,
    "id_proyek" INTEGER NULL,
    "is_optional" SMALLINT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_hris"."hris_holidays" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_hris_holidays" ON "legacy_terasmyi_dummy_hris"."hris_holidays";
CREATE POLICY "rls_hris_holidays" ON "legacy_terasmyi_dummy_hris"."hris_holidays"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_hris";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_hris"."hris_leave_bank_ledger" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_karyawan" INTEGER NULL,
    "source_date" DATE NULL,
    "entry_type" TEXT NULL,
    "days_delta" NUMERIC(5,2) NULL,
    "notes" TEXT NULL,
    "approved_by" INTEGER NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_hris"."hris_leave_bank_ledger" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_hris_leave_bank_ledger" ON "legacy_terasmyi_dummy_hris"."hris_leave_bank_ledger";
CREATE POLICY "rls_hris_leave_bank_ledger" ON "legacy_terasmyi_dummy_hris"."hris_leave_bank_ledger"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_hris";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_hris"."hris_mcu_records" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_mcu" INTEGER NULL,
    "id_karyawan" INTEGER NULL,
    "id_proyek" INTEGER NULL,
    "mcu_date" DATE NULL,
    "mcu_expired_date" DATE NULL,
    "mcu_type" TEXT NULL,
    "provider_clinic" TEXT NULL,
    "doctor_name" TEXT NULL,
    "fit_status" TEXT NULL,
    "blood_pressure" TEXT NULL,
    "bmi" NUMERIC(5,2) NULL,
    "hemoglobin" TEXT NULL,
    "cholesterol" TEXT NULL,
    "blood_sugar" TEXT NULL,
    "audiometry" TEXT NULL,
    "spirometry" TEXT NULL,
    "xray_ekg" TEXT NULL,
    "medical_notes" TEXT NULL,
    "recommendations" TEXT NULL,
    "attachment_file" TEXT NULL,
    "created_by" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_hris"."hris_mcu_records" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_hris_mcu_records" ON "legacy_terasmyi_dummy_hris"."hris_mcu_records";
CREATE POLICY "rls_hris_mcu_records" ON "legacy_terasmyi_dummy_hris"."hris_mcu_records"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_hris";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_hris"."hris_media_files" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "file_name" TEXT NULL,
    "category" TEXT NULL,
    "folder_name" TEXT NULL,
    "file_type" TEXT NULL,
    "file_path" TEXT NULL,
    "size_bytes" BIGINT NULL,
    "uploaded_by" TEXT NULL,
    "is_shared" SMALLINT NULL,
    "download_count" INTEGER NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_hris"."hris_media_files" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_hris_media_files" ON "legacy_terasmyi_dummy_hris"."hris_media_files";
CREATE POLICY "rls_hris_media_files" ON "legacy_terasmyi_dummy_hris"."hris_media_files"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_hris";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_hris"."hris_presales_tenders" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "quote_no" TEXT NULL,
    "title" TEXT NULL,
    "client_id" INTEGER NULL,
    "client_name" TEXT NULL,
    "location" TEXT NULL,
    "latitude" NUMERIC(10,8) NULL,
    "longitude" NUMERIC(11,8) NULL,
    "contract_value" BIGINT NULL,
    "duration_text" TEXT NULL,
    "sdm_est" INTEGER NULL,
    "stage" TEXT NULL,
    "probability_pct" SMALLINT NULL,
    "status" TEXT NULL,
    "converted_proyek_id" INTEGER NULL,
    "created_by" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_hris"."hris_presales_tenders" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_hris_presales_tenders" ON "legacy_terasmyi_dummy_hris"."hris_presales_tenders";
CREATE POLICY "rls_hris_presales_tenders" ON "legacy_terasmyi_dummy_hris"."hris_presales_tenders"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_hris";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_hris"."hris_project_milestones" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_proyek" INTEGER NULL,
    "title" TEXT NULL,
    "target_date" TEXT NULL,
    "is_done" SMALLINT NULL,
    "sort_order" INTEGER NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_hris"."hris_project_milestones" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_hris_project_milestones" ON "legacy_terasmyi_dummy_hris"."hris_project_milestones";
CREATE POLICY "rls_hris_project_milestones" ON "legacy_terasmyi_dummy_hris"."hris_project_milestones"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_hris";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_hris"."hris_roster_patterns" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "code" TEXT NULL,
    "name" TEXT NULL,
    "work_units" INTEGER NULL,
    "off_units" INTEGER NULL,
    "unit_type" TEXT NULL,
    "has_fatigue" SMALLINT NULL,
    "fatigue_work_days" INTEGER NULL,
    "fatigue_off_days" INTEGER NULL,
    "min_leave_months" INTEGER NULL,
    "max_leave_months" INTEGER NULL,
    "allow_leave_banking" SMALLINT NULL,
    "description" TEXT NULL
);
ALTER TABLE "legacy_terasmyi_dummy_hris"."hris_roster_patterns" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_hris_roster_patterns" ON "legacy_terasmyi_dummy_hris"."hris_roster_patterns";
CREATE POLICY "rls_hris_roster_patterns" ON "legacy_terasmyi_dummy_hris"."hris_roster_patterns"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_hris";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_hris"."hris_tasks" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "title" TEXT NULL,
    "description" TEXT NULL,
    "assignee_id" INTEGER NULL,
    "id_proyek" INTEGER NULL,
    "priority" TEXT NULL,
    "status" TEXT NULL,
    "due_date" DATE NULL,
    "progress_pct" INTEGER NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_hris"."hris_tasks" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_hris_tasks" ON "legacy_terasmyi_dummy_hris"."hris_tasks";
CREATE POLICY "rls_hris_tasks" ON "legacy_terasmyi_dummy_hris"."hris_tasks"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_hris";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_hris"."kandidat" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "nama_lengkap" TEXT NULL,
    "first_name" TEXT NULL,
    "last_name" TEXT NULL,
    "email" TEXT NULL,
    "password" TEXT NULL,
    "is_verified" SMALLINT NULL,
    "verification_token" TEXT NULL,
    "no_telp" TEXT NULL,
    "latest_position" TEXT NULL,
    "latest_company" TEXT NULL,
    "linkedin_url" TEXT NULL,
    "kewarganegaraan" TEXT NULL,
    "tempat_lahir" TEXT NULL,
    "tanggal_lahir" DATE NULL,
    "agama" TEXT NULL,
    "jenis_kelamin" TEXT NULL,
    "marital_status" TEXT NULL,
    "dependent_status" TEXT NULL,
    "id_card_type" TEXT NULL,
    "alamat" TEXT NULL,
    "kontak_darurat_nama" TEXT NULL,
    "kontak_darurat_hubungan" TEXT NULL,
    "kontak_darurat_telp" TEXT NULL,
    "nik_ktp" TEXT NULL,
    "pendidikan_terakhir" TEXT NULL,
    "pengalaman_kerja" TEXT NULL,
    "cv_path" TEXT NULL,
    "foto_path" TEXT NULL,
    "foto_ktp_path" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_hris"."kandidat" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_kandidat" ON "legacy_terasmyi_dummy_hris"."kandidat";
CREATE POLICY "rls_kandidat" ON "legacy_terasmyi_dummy_hris"."kandidat"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_hris";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_hris"."kandidat_certification" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_kandidat" INTEGER NULL,
    "cert_name" TEXT NULL,
    "cert_number" TEXT NULL,
    "cert_desc" TEXT NULL,
    "expiry_date" DATE NULL
);
ALTER TABLE "legacy_terasmyi_dummy_hris"."kandidat_certification" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_kandidat_certification" ON "legacy_terasmyi_dummy_hris"."kandidat_certification";
CREATE POLICY "rls_kandidat_certification" ON "legacy_terasmyi_dummy_hris"."kandidat_certification"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_hris";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_hris"."kandidat_documents" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_kandidat" INTEGER NULL,
    "doc_type" TEXT NULL,
    "file_path" TEXT NULL,
    "original_name" TEXT NULL,
    "upload_date" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_hris"."kandidat_documents" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_kandidat_documents" ON "legacy_terasmyi_dummy_hris"."kandidat_documents";
CREATE POLICY "rls_kandidat_documents" ON "legacy_terasmyi_dummy_hris"."kandidat_documents"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_hris";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_hris"."kandidat_education" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_kandidat" INTEGER NULL,
    "degree" TEXT NULL,
    "school_name" TEXT NULL,
    "major" TEXT NULL,
    "gpa" NUMERIC(3,2) NULL,
    "status" TEXT NULL,
    "start_year" INTEGER NULL,
    "end_year" INTEGER NULL
);
ALTER TABLE "legacy_terasmyi_dummy_hris"."kandidat_education" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_kandidat_education" ON "legacy_terasmyi_dummy_hris"."kandidat_education";
CREATE POLICY "rls_kandidat_education" ON "legacy_terasmyi_dummy_hris"."kandidat_education"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_hris";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_hris"."kandidat_experience" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_kandidat" INTEGER NULL,
    "company_name" TEXT NULL,
    "company_location" TEXT NULL,
    "position" TEXT NULL,
    "start_date" DATE NULL,
    "end_date" DATE NULL,
    "currency" TEXT NULL,
    "last_salary" TEXT NULL
);
ALTER TABLE "legacy_terasmyi_dummy_hris"."kandidat_experience" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_kandidat_experience" ON "legacy_terasmyi_dummy_hris"."kandidat_experience";
CREATE POLICY "rls_kandidat_experience" ON "legacy_terasmyi_dummy_hris"."kandidat_experience"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_hris";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_hris"."kandidat_language" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_kandidat" INTEGER NULL,
    "language_name" TEXT NULL,
    "reading_prof" TEXT NULL,
    "writing_prof" TEXT NULL,
    "listening_prof" TEXT NULL,
    "speaking_prof" TEXT NULL
);
ALTER TABLE "legacy_terasmyi_dummy_hris"."kandidat_language" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_kandidat_language" ON "legacy_terasmyi_dummy_hris"."kandidat_language";
CREATE POLICY "rls_kandidat_language" ON "legacy_terasmyi_dummy_hris"."kandidat_language"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_hris";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_hris"."kandidat_organization" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_kandidat" INTEGER NULL,
    "org_name" TEXT NULL,
    "role" TEXT NULL,
    "start_year" INTEGER NULL,
    "end_year" INTEGER NULL,
    "description" TEXT NULL
);
ALTER TABLE "legacy_terasmyi_dummy_hris"."kandidat_organization" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_kandidat_organization" ON "legacy_terasmyi_dummy_hris"."kandidat_organization";
CREATE POLICY "rls_kandidat_organization" ON "legacy_terasmyi_dummy_hris"."kandidat_organization"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_hris";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_hris"."karyawan_baru" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_karyawan" INTEGER NULL,
    "id_pegawai" TEXT NULL,
    "fingerprint_pin" TEXT NULL,
    "nik" TEXT NULL,
    "ktp" TEXT NULL,
    "nama_lengkap" TEXT NULL,
    "tempat_lahir" TEXT NULL,
    "tanggal_lahir" DATE NULL,
    "umur" INTEGER NULL,
    "usia" INTEGER NULL,
    "jenis_kelamin" TEXT NULL,
    "agama" TEXT NULL,
    "golongan_darah" TEXT NULL,
    "kewarganegaraan" TEXT NULL,
    "alamat" TEXT NULL,
    "domisili" TEXT NULL,
    "handphone" TEXT NULL,
    "emergency_number" TEXT NULL,
    "emergency_name" TEXT NULL,
    "email" TEXT NULL,
    "employee_status" TEXT NULL,
    "employee_active" TEXT NULL,
    "contract_signed" DATE NULL,
    "contract_expired" DATE NULL,
    "status_aktif" SMALLINT NULL,
    "tanggal_masuk" DATE NULL,
    "tanggal_keluar" DATE NULL,
    "keterangan_demob" TEXT NULL,
    "language_spoken" TEXT NULL,
    "highest_education" TEXT NULL,
    "pendidikan" TEXT NULL,
    "scope" TEXT NULL,
    "present_position" TEXT NULL,
    "jabatan" TEXT NULL,
    "divisi" TEXT NULL,
    "category" TEXT NULL,
    "id_proyek" INTEGER NULL,
    "project_location" TEXT NULL,
    "sio_validity" TEXT NULL,
    "mcu_date" DATE NULL,
    "mcu_expired_date" DATE NULL,
    "medical_information" TEXT NULL,
    "no_kk" TEXT NULL,
    "npwp" TEXT NULL,
    "bpjs_kes" TEXT NULL,
    "bpjs_tk" TEXT NULL,
    "marital_status" TEXT NULL,
    "ibu_kandung" TEXT NULL,
    "ayah_kandung" TEXT NULL,
    "nama_pasangan" TEXT NULL,
    "jumlah_anak" INTEGER NULL,
    "identity_card_number" TEXT NULL,
    "previous_work_company" TEXT NULL,
    "training_certificates" TEXT NULL,
    "photo_url" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL,
    "created_by" TEXT NULL,
    "updated_by" TEXT NULL,
    "pengalaman_kerja" INTEGER NULL
);
ALTER TABLE "legacy_terasmyi_dummy_hris"."karyawan_baru" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_karyawan_baru" ON "legacy_terasmyi_dummy_hris"."karyawan_baru";
CREATE POLICY "rls_karyawan_baru" ON "legacy_terasmyi_dummy_hris"."karyawan_baru"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_hris";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_hris"."karyawan_project_assignments" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_karyawan" INTEGER NULL,
    "nik" TEXT NULL,
    "id_proyek" INTEGER NULL,
    "project_badge_id" TEXT NULL,
    "position_at_site" TEXT NULL,
    "homebase_type" TEXT NULL,
    "is_primary" SMALLINT NULL,
    "status" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_hris"."karyawan_project_assignments" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_karyawan_project_assignments" ON "legacy_terasmyi_dummy_hris"."karyawan_project_assignments";
CREATE POLICY "rls_karyawan_project_assignments" ON "legacy_terasmyi_dummy_hris"."karyawan_project_assignments"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_hris";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_hris"."lamaran" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_kandidat" INTEGER NULL,
    "id_lowongan" INTEGER NULL,
    "status" TEXT NULL,
    "catatan_hrd" TEXT NULL,
    "jadwal_interview" TIMESTAMPTZ NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_hris"."lamaran" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_lamaran" ON "legacy_terasmyi_dummy_hris"."lamaran";
CREATE POLICY "rls_lamaran" ON "legacy_terasmyi_dummy_hris"."lamaran"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_hris";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_hris"."leave_balances" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_balance" INTEGER NULL,
    "id_karyawan" INTEGER NULL,
    "tahun" INTEGER NULL,
    "quota_tahunan" INTEGER NULL,
    "used_tahunan" INTEGER NULL,
    "quota_sakit" INTEGER NULL,
    "used_sakit" INTEGER NULL,
    "quota_melahirkan" INTEGER NULL,
    "used_melahirkan" INTEGER NULL,
    "remaining_tahunan" INTEGER NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_hris"."leave_balances" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_leave_balances" ON "legacy_terasmyi_dummy_hris"."leave_balances";
CREATE POLICY "rls_leave_balances" ON "legacy_terasmyi_dummy_hris"."leave_balances"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_hris";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_hris"."leave_requests" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_leave" INTEGER NULL,
    "id_karyawan" INTEGER NULL,
    "leave_type" TEXT NULL,
    "start_date" DATE NULL,
    "end_date" DATE NULL,
    "total_days" INTEGER NULL,
    "reason" TEXT NULL,
    "attachment" TEXT NULL,
    "status" TEXT NULL,
    "approved_by" INTEGER NULL,
    "approved_at" TIMESTAMPTZ NULL,
    "rejection_reason" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_hris"."leave_requests" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_leave_requests" ON "legacy_terasmyi_dummy_hris"."leave_requests";
CREATE POLICY "rls_leave_requests" ON "legacy_terasmyi_dummy_hris"."leave_requests"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_hris";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_hris"."lowongan" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "posisi" TEXT NULL,
    "departemen" TEXT NULL,
    "lokasi" TEXT NULL,
    "tipe_pekerjaan" TEXT NULL,
    "deskripsi" TEXT NULL,
    "job_responsibilities" TEXT NULL,
    "education_req" TEXT NULL,
    "experience_req" TEXT NULL,
    "certification_req" TEXT NULL,
    "other_req" TEXT NULL,
    "kualifikasi" TEXT NULL,
    "batas_lamaran" DATE NULL,
    "status" TEXT NULL,
    "created_by" INTEGER NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_hris"."lowongan" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_lowongan" ON "legacy_terasmyi_dummy_hris"."lowongan";
CREATE POLICY "rls_lowongan" ON "legacy_terasmyi_dummy_hris"."lowongan"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_hris";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_hris"."lowongan_translations" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_lowongan" INTEGER NULL,
    "lang" TEXT NULL,
    "source_hash" TEXT NULL,
    "posisi" TEXT NULL,
    "departemen" TEXT NULL,
    "lokasi" TEXT NULL,
    "deskripsi" TEXT NULL,
    "job_responsibilities" TEXT NULL,
    "education_req" TEXT NULL,
    "experience_req" TEXT NULL,
    "certification_req" TEXT NULL,
    "other_req" TEXT NULL,
    "is_manual" SMALLINT NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_hris"."lowongan_translations" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_lowongan_translations" ON "legacy_terasmyi_dummy_hris"."lowongan_translations";
CREATE POLICY "rls_lowongan_translations" ON "legacy_terasmyi_dummy_hris"."lowongan_translations"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_hris";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_hris"."overtime_requests" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_karyawan" INTEGER NULL,
    "tanggal" DATE NULL,
    "jam_mulai" TIME NULL,
    "jam_selesai" TIME NULL,
    "total_jam" NUMERIC(4,2) NULL,
    "alasan" TEXT NULL,
    "status" TEXT NULL,
    "approved_by" INTEGER NULL,
    "approved_at" TIMESTAMPTZ NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_hris"."overtime_requests" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_overtime_requests" ON "legacy_terasmyi_dummy_hris"."overtime_requests";
CREATE POLICY "rls_overtime_requests" ON "legacy_terasmyi_dummy_hris"."overtime_requests"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_hris";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_hris"."payroll_details" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_payroll_run" INTEGER NULL,
    "id_karyawan" INTEGER NULL,
    "nama_karyawan" TEXT NULL,
    "jabatan" TEXT NULL,
    "gaji_pokok" NUMERIC(15,2) NULL,
    "tunjangan_jabatan" NUMERIC(15,2) NULL,
    "tunjangan_transport" NUMERIC(15,2) NULL,
    "tunjangan_makan" NUMERIC(15,2) NULL,
    "tunjangan_lainnya" NUMERIC(15,2) NULL,
    "total_lembur" NUMERIC(15,2) NULL,
    "gaji_bruto" NUMERIC(15,2) NULL,
    "potongan_bpjs_kes" NUMERIC(15,2) NULL,
    "potongan_bpjs_tk" NUMERIC(15,2) NULL,
    "potongan_pph21" NUMERIC(15,2) NULL,
    "potongan_absensi" NUMERIC(15,2) NULL,
    "potongan_lain" NUMERIC(15,2) NULL,
    "total_potongan" NUMERIC(15,2) NULL,
    "gaji_neto" NUMERIC(15,2) NULL,
    "hari_kerja" INTEGER NULL,
    "hari_hadir" INTEGER NULL,
    "hari_absen" INTEGER NULL,
    "jam_lembur" NUMERIC(6,2) NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_hris"."payroll_details" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_payroll_details" ON "legacy_terasmyi_dummy_hris"."payroll_details";
CREATE POLICY "rls_payroll_details" ON "legacy_terasmyi_dummy_hris"."payroll_details"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_hris";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_hris"."payroll_runs" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "periode" TEXT NULL,
    "status" TEXT NULL,
    "total_karyawan" INTEGER NULL,
    "total_gaji_bruto" NUMERIC(15,2) NULL,
    "total_potongan" NUMERIC(15,2) NULL,
    "total_gaji_neto" NUMERIC(15,2) NULL,
    "processed_by" INTEGER NULL,
    "approved_by" INTEGER NULL,
    "notes" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_hris"."payroll_runs" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_payroll_runs" ON "legacy_terasmyi_dummy_hris"."payroll_runs";
CREATE POLICY "rls_payroll_runs" ON "legacy_terasmyi_dummy_hris"."payroll_runs"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_hris";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_hris"."payslips" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_payroll_detail" INTEGER NULL,
    "id_karyawan" INTEGER NULL,
    "periode" TEXT NULL,
    "is_published" SMALLINT NULL,
    "downloaded_at" TIMESTAMPTZ NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_hris"."payslips" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_payslips" ON "legacy_terasmyi_dummy_hris"."payslips";
CREATE POLICY "rls_payslips" ON "legacy_terasmyi_dummy_hris"."payslips"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_hris";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_hris"."proyek" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_proyek" INTEGER NULL,
    "nama_proyek" TEXT NULL,
    "no_proyek" TEXT NULL,
    "lokasi_deskripsi" TEXT NULL,
    "latitude" NUMERIC(10,8) NULL,
    "longitude" NUMERIC(11,8) NULL,
    "lokasi" TEXT NULL,
    "tanggal_mulai" DATE NULL,
    "tanggal_selesai" DATE NULL,
    "status" TEXT NULL,
    "progress_pct" INTEGER NULL,
    "dependency_hours" TEXT NULL,
    "kategori_proyek" TEXT NULL,
    "spesialisasi" TEXT NULL,
    "jenis_proyek" TEXT NULL,
    "budget_proyek" BIGINT NULL,
    "is_active" SMALLINT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL,
    "durasi_proyek" INTEGER NULL
);
ALTER TABLE "legacy_terasmyi_dummy_hris"."proyek" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_proyek" ON "legacy_terasmyi_dummy_hris"."proyek";
CREATE POLICY "rls_proyek" ON "legacy_terasmyi_dummy_hris"."proyek"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_hris";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_hris"."users" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_user" INTEGER NULL,
    "id_karyawan" INTEGER NULL,
    "username" TEXT NULL,
    "email" TEXT NULL,
    "email_verified" SMALLINT NULL,
    "verification_code" TEXT NULL,
    "verification_expires" TIMESTAMPTZ NULL,
    "last_verification_sent" TIMESTAMPTZ NULL,
    "password" TEXT NULL,
    "pin_hash" TEXT NULL,
    "salt" TEXT NULL,
    "foto_profil" TEXT NULL,
    "role" TEXT NULL,
    "is_active" SMALLINT NULL,
    "last_login" TIMESTAMPTZ NULL,
    "login_attempts" INTEGER NULL,
    "last_attempt" TIMESTAMPTZ NULL,
    "locked_until" TIMESTAMPTZ NULL,
    "password_changed_at" TIMESTAMPTZ NULL,
    "ip_address" TEXT NULL,
    "user_agent" TEXT NULL,
    "last_activity" TIMESTAMPTZ NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_hris"."users" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_users" ON "legacy_terasmyi_dummy_hris"."users";
CREATE POLICY "rls_users" ON "legacy_terasmyi_dummy_hris"."users"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."5r_findings" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "inspection_id" INTEGER NULL,
    "deskripsi_temuan" TEXT NULL,
    "tingkat_risiko" TEXT NULL,
    "tindakan_korektif" TEXT NULL,
    "penanggung_jawab" TEXT NULL,
    "target_penyelesaian" DATE NULL,
    "status_tindakan" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."5r_findings" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_5r_findings" ON "legacy_terasmyi_dummy_k3"."5r_findings";
CREATE POLICY "rls_5r_findings" ON "legacy_terasmyi_dummy_k3"."5r_findings"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."5r_inspections" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "inspection_code" TEXT NULL,
    "project_location" TEXT NULL,
    "lokasi_inspeksi" TEXT NULL,
    "inspector_name" TEXT NULL,
    "inspector_id" INTEGER NULL,
    "inspection_date" DATE NULL,
    "shift" TEXT NULL,
    "ringkas_1" INTEGER NULL,
    "ringkas_2" INTEGER NULL,
    "ringkas_3" INTEGER NULL,
    "ringkas_4" INTEGER NULL,
    "ringkas_total" INTEGER NULL,
    "ringkas_note" TEXT NULL,
    "rapi_1" INTEGER NULL,
    "rapi_2" INTEGER NULL,
    "rapi_3" INTEGER NULL,
    "rapi_4" INTEGER NULL,
    "rapi_total" INTEGER NULL,
    "rapi_note" TEXT NULL,
    "resik_1" INTEGER NULL,
    "resik_2" INTEGER NULL,
    "resik_3" INTEGER NULL,
    "resik_4" INTEGER NULL,
    "resik_total" INTEGER NULL,
    "resik_note" TEXT NULL,
    "rawat_1" INTEGER NULL,
    "rawat_2" INTEGER NULL,
    "rawat_3" INTEGER NULL,
    "rawat_4" INTEGER NULL,
    "rawat_total" INTEGER NULL,
    "rawat_note" TEXT NULL,
    "rajin_1" INTEGER NULL,
    "rajin_2" INTEGER NULL,
    "rajin_3" INTEGER NULL,
    "rajin_4" INTEGER NULL,
    "rajin_total" INTEGER NULL,
    "rajin_note" TEXT NULL,
    "total_score" INTEGER NULL,
    "max_score" INTEGER NULL,
    "percentage" NUMERIC(5,2) NULL,
    "grade" TEXT NULL,
    "recommendation" TEXT NULL,
    "status" TEXT NULL,
    "rejection_reason" TEXT NULL,
    "approval_comment" TEXT NULL,
    "approved_by" TEXT NULL,
    "approved_at" TIMESTAMPTZ NULL,
    "rejected_by" TEXT NULL,
    "rejected_at" TIMESTAMPTZ NULL,
    "photo_path" TEXT NULL,
    "created_by" INTEGER NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."5r_inspections" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_5r_inspections" ON "legacy_terasmyi_dummy_k3"."5r_inspections";
CREATE POLICY "rls_5r_inspections" ON "legacy_terasmyi_dummy_k3"."5r_inspections"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."5r_photos" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "inspection_id" INTEGER NULL,
    "file_path" TEXT NULL,
    "file_name" TEXT NULL,
    "file_size" INTEGER NULL,
    "caption" TEXT NULL,
    "uploaded_by" INTEGER NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."5r_photos" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_5r_photos" ON "legacy_terasmyi_dummy_k3"."5r_photos";
CREATE POLICY "rls_5r_photos" ON "legacy_terasmyi_dummy_k3"."5r_photos"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."5r_team_members" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "inspection_id" INTEGER NULL,
    "karyawan_id" INTEGER NULL,
    "nama" TEXT NULL,
    "peran" TEXT NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."5r_team_members" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_5r_team_members" ON "legacy_terasmyi_dummy_k3"."5r_team_members";
CREATE POLICY "rls_5r_team_members" ON "legacy_terasmyi_dummy_k3"."5r_team_members"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."ac_inspections" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "inspection_code" TEXT NULL,
    "inspection_date" DATE NULL,
    "project_location" TEXT NULL,
    "area_zone" TEXT NULL,
    "inspector_id" INTEGER NULL,
    "inspector_name" TEXT NULL,
    "unit_id" TEXT NULL,
    "kapasitas_pk" TEXT NULL,
    "filter_udara" INTEGER NULL,
    "suhu_hembusan" INTEGER NULL,
    "suara_getaran" INTEGER NULL,
    "kebocoran_freon" INTEGER NULL,
    "kelancaran_drainase" INTEGER NULL,
    "kondisi_outdoor" INTEGER NULL,
    "catatan" TEXT NULL,
    "foto_path" TEXT NULL,
    "total_score" INTEGER NULL,
    "max_score" INTEGER NULL,
    "percentage" NUMERIC(5,2) NULL,
    "grade" TEXT NULL,
    "status" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."ac_inspections" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_ac_inspections" ON "legacy_terasmyi_dummy_k3"."ac_inspections";
CREATE POLICY "rls_ac_inspections" ON "legacy_terasmyi_dummy_k3"."ac_inspections"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."ai_audit_logs" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "user_id" INTEGER NULL,
    "mode_used" TEXT NULL,
    "action" TEXT NULL,
    "tools_invoked" TEXT NULL,
    "model" TEXT NULL,
    "tokens_total" INTEGER NULL,
    "latency_ms" INTEGER NULL,
    "status" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."ai_audit_logs" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_ai_audit_logs" ON "legacy_terasmyi_dummy_k3"."ai_audit_logs";
CREATE POLICY "rls_ai_audit_logs" ON "legacy_terasmyi_dummy_k3"."ai_audit_logs"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."ai_conversations" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "user_id" INTEGER NULL,
    "id_proyek" INTEGER NULL,
    "mode_used" TEXT NULL,
    "title" TEXT NULL,
    "context_module" TEXT NULL,
    "model_used" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."ai_conversations" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_ai_conversations" ON "legacy_terasmyi_dummy_k3"."ai_conversations";
CREATE POLICY "rls_ai_conversations" ON "legacy_terasmyi_dummy_k3"."ai_conversations"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."ai_generated_reports" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "user_id" INTEGER NULL,
    "id_proyek" INTEGER NULL,
    "scope_label" TEXT NULL,
    "source_mode" TEXT NULL,
    "report_type" TEXT NULL,
    "periode" TEXT NULL,
    "title" TEXT NULL,
    "content_md" TEXT NULL,
    "snapshot_metrics_json" TEXT NULL,
    "status" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."ai_generated_reports" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_ai_generated_reports" ON "legacy_terasmyi_dummy_k3"."ai_generated_reports";
CREATE POLICY "rls_ai_generated_reports" ON "legacy_terasmyi_dummy_k3"."ai_generated_reports"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."ai_messages" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "conversation_id" INTEGER NULL,
    "role" TEXT NULL,
    "content_md" TEXT NULL,
    "tool_calls_json" TEXT NULL,
    "input_tokens" INTEGER NULL,
    "output_tokens" INTEGER NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."ai_messages" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_ai_messages" ON "legacy_terasmyi_dummy_k3"."ai_messages";
CREATE POLICY "rls_ai_messages" ON "legacy_terasmyi_dummy_k3"."ai_messages"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."ai_settings" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "active_mode" TEXT NULL,
    "provider" TEXT NULL,
    "api_key_enc" TEXT NULL,
    "custom_gem_url" TEXT NULL,
    "model_fast" TEXT NULL,
    "model_pro" TEXT NULL,
    "daily_limit_default" INTEGER NULL,
    "system_instruction" TEXT NULL,
    "updated_by" INTEGER NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."ai_settings" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_ai_settings" ON "legacy_terasmyi_dummy_k3"."ai_settings";
CREATE POLICY "rls_ai_settings" ON "legacy_terasmyi_dummy_k3"."ai_settings"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."analyst_notes" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "proyek_id" INTEGER NULL,
    "tahun" INTEGER NULL,
    "bulan" TEXT NULL,
    "note" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL,
    "created_by" INTEGER NULL,
    "updated_by" INTEGER NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."analyst_notes" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_analyst_notes" ON "legacy_terasmyi_dummy_k3"."analyst_notes";
CREATE POLICY "rls_analyst_notes" ON "legacy_terasmyi_dummy_k3"."analyst_notes"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."audit_trail" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "timestamp" TIMESTAMPTZ NULL,
    "user_id" INTEGER NULL,
    "permit_id" INTEGER NULL,
    "action" TEXT NULL,
    "digital_signature_hash" TEXT NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."audit_trail" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_audit_trail" ON "legacy_terasmyi_dummy_k3"."audit_trail";
CREATE POLICY "rls_audit_trail" ON "legacy_terasmyi_dummy_k3"."audit_trail"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."biaya_insiden" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "jenis_insiden" TEXT NULL,
    "biaya_langsung" BIGINT NULL,
    "biaya_tak_langsung" BIGINT NULL,
    "biaya_hukum" BIGINT NULL,
    "biaya_lainnya" BIGINT NULL,
    "keterangan" TEXT NULL,
    "updated_by" TEXT NULL,
    "updated_at" TIMESTAMPTZ NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."biaya_insiden" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_biaya_insiden" ON "legacy_terasmyi_dummy_k3"."biaya_insiden";
CREATE POLICY "rls_biaya_insiden" ON "legacy_terasmyi_dummy_k3"."biaya_insiden"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."calendar_lists" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_user" INTEGER NULL,
    "id_proyek" INTEGER NULL,
    "name" TEXT NULL,
    "color" TEXT NULL,
    "is_default" SMALLINT NULL,
    "sort_order" INTEGER NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."calendar_lists" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_calendar_lists" ON "legacy_terasmyi_dummy_k3"."calendar_lists";
CREATE POLICY "rls_calendar_lists" ON "legacy_terasmyi_dummy_k3"."calendar_lists"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."calendar_notes" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_user" INTEGER NULL,
    "tanggal" DATE NULL,
    "catatan" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "id_proyek" INTEGER NULL,
    "is_broadcast" SMALLINT NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."calendar_notes" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_calendar_notes" ON "legacy_terasmyi_dummy_k3"."calendar_notes";
CREATE POLICY "rls_calendar_notes" ON "legacy_terasmyi_dummy_k3"."calendar_notes"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."calendar_tasks" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "list_id" INTEGER NULL,
    "id_user" INTEGER NULL,
    "id_proyek" INTEGER NULL,
    "title" TEXT NULL,
    "description" TEXT NULL,
    "task_date" DATE NULL,
    "start_time" TIME NULL,
    "end_time" TIME NULL,
    "is_all_day" SMALLINT NULL,
    "color_theme" TEXT NULL,
    "priority" TEXT NULL,
    "status" TEXT NULL,
    "assignees_json" TEXT NULL,
    "notify_channels" TEXT NULL,
    "is_broadcast" SMALLINT NULL,
    "completed_at" TIMESTAMPTZ NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."calendar_tasks" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_calendar_tasks" ON "legacy_terasmyi_dummy_k3"."calendar_tasks";
CREATE POLICY "rls_calendar_tasks" ON "legacy_terasmyi_dummy_k3"."calendar_tasks"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."catatan_punishment_sp" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "nomor_surat" TEXT NULL,
    "id_karyawan" INTEGER NULL,
    "nik" TEXT NULL,
    "nama_karyawan" TEXT NULL,
    "jabatan" TEXT NULL,
    "divisi" TEXT NULL,
    "id_proyek" INTEGER NULL,
    "nama_proyek" TEXT NULL,
    "tingkat_hukuman" TEXT NULL,
    "kategori_pelanggaran" TEXT NULL,
    "tanggal_pelanggaran" DATE NULL,
    "tanggal_terbit" DATE NULL,
    "tanggal_berlaku_sampai" DATE NULL,
    "lokasi_kejadian" TEXT NULL,
    "deskripsi_pelanggaran" TEXT NULL,
    "pasal_aturan_dilanggar" TEXT NULL,
    "tindakan_sanksi" TEXT NULL,
    "komitmen_perbaikan" TEXT NULL,
    "diterbitkan_oleh" TEXT NULL,
    "jabatan_penerbit" TEXT NULL,
    "atasan_langsung" TEXT NULL,
    "saksi_hr_hse" TEXT NULL,
    "lampiran_dokumen" TEXT NULL,
    "status" TEXT NULL,
    "catatan_pencabutan" TEXT NULL,
    "rekomendasi_blacklist" SMALLINT NULL,
    "created_by" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."catatan_punishment_sp" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_catatan_punishment_sp" ON "legacy_terasmyi_dummy_k3"."catatan_punishment_sp";
CREATE POLICY "rls_catatan_punishment_sp" ON "legacy_terasmyi_dummy_k3"."catatan_punishment_sp"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."cutting_brick_inspections" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "inspection_code" TEXT NULL,
    "inspection_date" DATE NULL,
    "inspector_name" TEXT NULL,
    "project_location" TEXT NULL,
    "area_zona" TEXT NULL,
    "shift" TEXT NULL,
    "equipment_id" TEXT NULL,
    "merk_kapasitas" TEXT NULL,
    "pisau_cakram" INTEGER NULL,
    "pelindung_pisau" INTEGER NULL,
    "sistem_pendingin" INTEGER NULL,
    "penjepit_bata" INTEGER NULL,
    "kabel_listrik" INTEGER NULL,
    "rangka_mesin" INTEGER NULL,
    "tombol_darurat" INTEGER NULL,
    "saklar_on_off" INTEGER NULL,
    "uji_tanpa_beban" INTEGER NULL,
    "safety_sign" INTEGER NULL,
    "total_score" INTEGER NULL,
    "max_score" INTEGER NULL,
    "percentage" NUMERIC(5,2) NULL,
    "status_alat" TEXT NULL,
    "catatan" TEXT NULL,
    "foto_path" TEXT NULL,
    "status" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL,
    "created_by" INTEGER NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."cutting_brick_inspections" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_cutting_brick_inspections" ON "legacy_terasmyi_dummy_k3"."cutting_brick_inspections";
CREATE POLICY "rls_cutting_brick_inspections" ON "legacy_terasmyi_dummy_k3"."cutting_brick_inspections"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."dc_approval_logs" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "document_id" INTEGER NULL,
    "revision" TEXT NULL,
    "stage" TEXT NULL,
    "action" TEXT NULL,
    "actor_id" INTEGER NULL,
    "actor_name" TEXT NULL,
    "actor_role" TEXT NULL,
    "notes" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."dc_approval_logs" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_dc_approval_logs" ON "legacy_terasmyi_dummy_k3"."dc_approval_logs";
CREATE POLICY "rls_dc_approval_logs" ON "legacy_terasmyi_dummy_k3"."dc_approval_logs"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."dc_document_revisions" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "document_id" INTEGER NULL,
    "revision" TEXT NULL,
    "change_summary" TEXT NULL,
    "author_name" TEXT NULL,
    "snapshot_json" TEXT NULL,
    "file_path" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."dc_document_revisions" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_dc_document_revisions" ON "legacy_terasmyi_dummy_k3"."dc_document_revisions";
CREATE POLICY "rls_dc_document_revisions" ON "legacy_terasmyi_dummy_k3"."dc_document_revisions"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."dc_documents" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "doc_number" TEXT NULL,
    "doc_level" SMALLINT NULL,
    "doc_sublevel" TEXT NULL,
    "folder_id" INTEGER NULL,
    "doc_code" TEXT NULL,
    "department" TEXT NULL,
    "title" TEXT NULL,
    "subtitle" TEXT NULL,
    "tags" TEXT NULL,
    "current_revision" TEXT NULL,
    "status" TEXT NULL,
    "source_mode" TEXT NULL,
    "content_json" TEXT NULL,
    "file_path" TEXT NULL,
    "effective_date" DATE NULL,
    "next_review_date" DATE NULL,
    "show_on_dashboard" SMALLINT NULL,
    "module_tag" TEXT NULL,
    "prepared_by_name" TEXT NULL,
    "reviewed_by_name" TEXT NULL,
    "approved_by_name" TEXT NULL,
    "created_by" INTEGER NULL,
    "published_at" TIMESTAMPTZ NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."dc_documents" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_dc_documents" ON "legacy_terasmyi_dummy_k3"."dc_documents";
CREATE POLICY "rls_dc_documents" ON "legacy_terasmyi_dummy_k3"."dc_documents"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."dc_folders" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "parent_id" INTEGER NULL,
    "folder_name" TEXT NULL,
    "division" TEXT NULL,
    "doc_sublevel" TEXT NULL,
    "created_by" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."dc_folders" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_dc_folders" ON "legacy_terasmyi_dummy_k3"."dc_folders";
CREATE POLICY "rls_dc_folders" ON "legacy_terasmyi_dummy_k3"."dc_folders"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."employee_trainings" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "employee_id" TEXT NULL,
    "training_name" TEXT NULL,
    "completion_date" DATE NULL,
    "expiry_date" DATE NULL,
    "certificate_no" TEXT NULL,
    "license_no" TEXT NULL,
    "license_expiry_date" DATE NULL,
    "provider_name" TEXT NULL,
    "evidence_file" TEXT NULL,
    "duration_hours" NUMERIC(5,1) NULL,
    "notes" TEXT NULL,
    "status" TEXT NULL,
    "verification_status" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."employee_trainings" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_employee_trainings" ON "legacy_terasmyi_dummy_k3"."employee_trainings";
CREATE POLICY "rls_employee_trainings" ON "legacy_terasmyi_dummy_k3"."employee_trainings"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."employees" (
    "_zh_tenant_id" UUID NOT NULL,
    "employee_id" TEXT NULL,
    "name" TEXT NULL,
    "position" TEXT NULL,
    "department" TEXT NULL,
    "email" TEXT NULL,
    "phone" TEXT NULL,
    "join_date" DATE NULL,
    "status" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."employees" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_employees" ON "legacy_terasmyi_dummy_k3"."employees";
CREATE POLICY "rls_employees" ON "legacy_terasmyi_dummy_k3"."employees"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."env_chemical_inventory" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_proyek" INTEGER NULL,
    "item_name" TEXT NULL,
    "chem_type" TEXT NULL,
    "supplier" TEXT NULL,
    "stock_qty" NUMERIC(12,2) NULL,
    "unit" TEXT NULL,
    "storage_location" TEXT NULL,
    "hazard_class" TEXT NULL,
    "sds_status" TEXT NULL,
    "sds_file_url" TEXT NULL,
    "sds_updated_date" DATE NULL,
    "notes" TEXT NULL,
    "updated_by" TEXT NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."env_chemical_inventory" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_env_chemical_inventory" ON "legacy_terasmyi_dummy_k3"."env_chemical_inventory";
CREATE POLICY "rls_env_chemical_inventory" ON "legacy_terasmyi_dummy_k3"."env_chemical_inventory"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."env_energy_water_logs" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_proyek" INTEGER NULL,
    "periode" TEXT NULL,
    "energy_scope1" NUMERIC(14,2) NULL,
    "energy_scope2" NUMERIC(14,2) NULL,
    "energy_scope3" NUMERIC(14,2) NULL,
    "electricity_kwh" NUMERIC(14,2) NULL,
    "diesel_liters" NUMERIC(14,2) NULL,
    "water_domestic_m3" NUMERIC(14,2) NULL,
    "water_withdrawals" NUMERIC(14,2) NULL,
    "water_recycling" NUMERIC(14,2) NULL,
    "water_discharges" NUMERIC(14,2) NULL,
    "water_refuses" NUMERIC(14,2) NULL,
    "material_inflow_pct" NUMERIC(5,2) NULL,
    "material_outflow_pct" NUMERIC(5,2) NULL,
    "esg_env_pct" NUMERIC(5,2) NULL,
    "esg_labour_pct" NUMERIC(5,2) NULL,
    "esg_social_pct" NUMERIC(5,2) NULL,
    "updated_by" TEXT NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."env_energy_water_logs" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_env_energy_water_logs" ON "legacy_terasmyi_dummy_k3"."env_energy_water_logs";
CREATE POLICY "rls_env_energy_water_logs" ON "legacy_terasmyi_dummy_k3"."env_energy_water_logs"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."env_genset_logs" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_proyek" INTEGER NULL,
    "unit_code" TEXT NULL,
    "area_name" TEXT NULL,
    "semester" TEXT NULL,
    "log_date" DATE NULL,
    "operating_hours" NUMERIC(10,2) NULL,
    "fuel_liters" NUMERIC(10,2) NULL,
    "operator_name" TEXT NULL,
    "notes" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."env_genset_logs" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_env_genset_logs" ON "legacy_terasmyi_dummy_k3"."env_genset_logs";
CREATE POLICY "rls_env_genset_logs" ON "legacy_terasmyi_dummy_k3"."env_genset_logs"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."env_iot_sensors" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_proyek" INTEGER NULL,
    "node_code" TEXT NULL,
    "zone_name" TEXT NULL,
    "rh_pct" NUMERIC(5,2) NULL,
    "temp_c" NUMERIC(5,2) NULL,
    "dew_point_c" NUMERIC(5,2) NULL,
    "rh_threshold" NUMERIC(5,2) NULL,
    "protocol" TEXT NULL,
    "status" TEXT NULL,
    "last_seen" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."env_iot_sensors" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_env_iot_sensors" ON "legacy_terasmyi_dummy_k3"."env_iot_sensors";
CREATE POLICY "rls_env_iot_sensors" ON "legacy_terasmyi_dummy_k3"."env_iot_sensors"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."env_noise_logs" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_proyek" INTEGER NULL,
    "log_date" DATE NULL,
    "location" TEXT NULL,
    "db_level" NUMERIC(5,1) NULL,
    "nab_limit" NUMERIC(5,1) NULL,
    "ppe_recommendation" TEXT NULL,
    "inspector" TEXT NULL,
    "notes" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."env_noise_logs" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_env_noise_logs" ON "legacy_terasmyi_dummy_k3"."env_noise_logs";
CREATE POLICY "rls_env_noise_logs" ON "legacy_terasmyi_dummy_k3"."env_noise_logs"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."env_social_footprint" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_proyek" INTEGER NULL,
    "periode" TEXT NULL,
    "program_type" TEXT NULL,
    "description" TEXT NULL,
    "initiative_cost" BIGINT NULL,
    "created_by" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."env_social_footprint" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_env_social_footprint" ON "legacy_terasmyi_dummy_k3"."env_social_footprint";
CREATE POLICY "rls_env_social_footprint" ON "legacy_terasmyi_dummy_k3"."env_social_footprint"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."env_spill_logs" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_proyek" INTEGER NULL,
    "log_date" DATE NULL,
    "location" TEXT NULL,
    "spill_type" TEXT NULL,
    "material_name" TEXT NULL,
    "volume_liters" NUMERIC(8,2) NULL,
    "area_m2" NUMERIC(8,2) NULL,
    "action_taken" TEXT NULL,
    "status" TEXT NULL,
    "reported_by" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."env_spill_logs" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_env_spill_logs" ON "legacy_terasmyi_dummy_k3"."env_spill_logs";
CREATE POLICY "rls_env_spill_logs" ON "legacy_terasmyi_dummy_k3"."env_spill_logs"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."env_waste_records" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_proyek" INTEGER NULL,
    "user_id" INTEGER NULL,
    "reported_by" TEXT NULL,
    "record_date" DATE NULL,
    "periode" TEXT NULL,
    "waste_category" TEXT NULL,
    "waste_stream" TEXT NULL,
    "weight_kg" NUMERIC(12,2) NULL,
    "is_domestic_segregated" SMALLINT NULL,
    "segregation_pct" NUMERIC(5,2) NULL,
    "festronik_no" TEXT NULL,
    "tps_entry_date" DATE NULL,
    "notes" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."env_waste_records" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_env_waste_records" ON "legacy_terasmyi_dummy_k3"."env_waste_records";
CREATE POLICY "rls_env_waste_records" ON "legacy_terasmyi_dummy_k3"."env_waste_records"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."env_water_ph_logs" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_proyek" INTEGER NULL,
    "log_date" DATE NULL,
    "sampling_point" TEXT NULL,
    "ph_value" NUMERIC(4,2) NULL,
    "temp_c" NUMERIC(5,2) NULL,
    "tds_ppm" NUMERIC(8,1) NULL,
    "status_compliance" TEXT NULL,
    "inspector" TEXT NULL,
    "notes" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."env_water_ph_logs" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_env_water_ph_logs" ON "legacy_terasmyi_dummy_k3"."env_water_ph_logs";
CREATE POLICY "rls_env_water_ph_logs" ON "legacy_terasmyi_dummy_k3"."env_water_ph_logs"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."env_weekly_reports" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_proyek" INTEGER NULL,
    "period_type" TEXT NULL,
    "period_start" DATE NULL,
    "period_end" DATE NULL,
    "voc_emission_kg" NUMERIC(10,2) NULL,
    "prepared_by" TEXT NULL,
    "approved_by" TEXT NULL,
    "approval_status" TEXT NULL,
    "approved_at" TIMESTAMPTZ NULL,
    "notes" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."env_weekly_reports" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_env_weekly_reports" ON "legacy_terasmyi_dummy_k3"."env_weekly_reports";
CREATE POLICY "rls_env_weekly_reports" ON "legacy_terasmyi_dummy_k3"."env_weekly_reports"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."fall_protection_inspections" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "inspection_code" TEXT NULL,
    "project_location" TEXT NULL,
    "inspector_name" TEXT NULL,
    "inspector_id" INTEGER NULL,
    "inspection_date" DATE NULL,
    "equipment_type" TEXT NULL,
    "equipment_id" TEXT NULL,
    "manufacturer" TEXT NULL,
    "manufacture_date" DATE NULL,
    "last_inspection_date" DATE NULL,
    "webbing_condition" SMALLINT NULL,
    "stitching_condition" SMALLINT NULL,
    "hardware_dring" SMALLINT NULL,
    "buckles_adjusters" SMALLINT NULL,
    "labels_legible" SMALLINT NULL,
    "fall_indicator" SMALLINT NULL,
    "lanyard_webbing" SMALLINT NULL,
    "energy_absorber" SMALLINT NULL,
    "snap_hooks" SMALLINT NULL,
    "carabiner_condition" SMALLINT NULL,
    "total_score" INTEGER NULL,
    "max_score" INTEGER NULL,
    "percentage" NUMERIC(5,2) NULL,
    "status_result" TEXT NULL,
    "overall_condition" TEXT NULL,
    "catatan" TEXT NULL,
    "foto_path" TEXT NULL,
    "status" TEXT NULL,
    "approved_by" TEXT NULL,
    "approved_at" TIMESTAMPTZ NULL,
    "rejection_reason" TEXT NULL,
    "created_by" INTEGER NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."fall_protection_inspections" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_fall_protection_inspections" ON "legacy_terasmyi_dummy_k3"."fall_protection_inspections";
CREATE POLICY "rls_fall_protection_inspections" ON "legacy_terasmyi_dummy_k3"."fall_protection_inspections"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."fire_alarm_inspections" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "inspection_code" TEXT NULL,
    "project_location" TEXT NULL,
    "inspector_name" TEXT NULL,
    "inspector_id" INTEGER NULL,
    "inspection_date" DATE NULL,
    "area_zone" TEXT NULL,
    "panel_status" SMALLINT NULL,
    "panel_indicators" SMALLINT NULL,
    "power_supply_primary" SMALLINT NULL,
    "power_supply_backup" SMALLINT NULL,
    "panel_enclosure" SMALLINT NULL,
    "pull_stations" SMALLINT NULL,
    "smoke_detectors" SMALLINT NULL,
    "heat_detectors" SMALLINT NULL,
    "visual_strobes" SMALLINT NULL,
    "audible_horns" SMALLINT NULL,
    "monitoring_connection" SMALLINT NULL,
    "door_holdopen" SMALLINT NULL,
    "total_score" INTEGER NULL,
    "max_score" INTEGER NULL,
    "percentage" NUMERIC(5,2) NULL,
    "grade" TEXT NULL,
    "catatan" TEXT NULL,
    "foto_path" TEXT NULL,
    "status" TEXT NULL,
    "approved_by" TEXT NULL,
    "approved_at" TIMESTAMPTZ NULL,
    "rejection_reason" TEXT NULL,
    "created_by" INTEGER NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."fire_alarm_inspections" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_fire_alarm_inspections" ON "legacy_terasmyi_dummy_k3"."fire_alarm_inspections";
CREATE POLICY "rls_fire_alarm_inspections" ON "legacy_terasmyi_dummy_k3"."fire_alarm_inspections"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."fire_extinguisher_inspections" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "inspection_code" TEXT NULL,
    "inspection_date" DATE NULL,
    "project_location" TEXT NULL,
    "area_zone" TEXT NULL,
    "inspector_id" INTEGER NULL,
    "inspector_name" TEXT NULL,
    "equipment_id" TEXT NULL,
    "jenis_apar" TEXT NULL,
    "kapasitas" TEXT NULL,
    "posisi_mudah_dijangkau" INTEGER NULL,
    "tanda_pemasangan" INTEGER NULL,
    "kondisi_tabung" INTEGER NULL,
    "segel_pin_pengaman" INTEGER NULL,
    "tekanan_pressure_gauge" INTEGER NULL,
    "selang_dan_nozzle" INTEGER NULL,
    "catatan" TEXT NULL,
    "foto_path" TEXT NULL,
    "total_score" INTEGER NULL,
    "max_score" INTEGER NULL,
    "percentage" NUMERIC(5,2) NULL,
    "grade" TEXT NULL,
    "status" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."fire_extinguisher_inspections" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_fire_extinguisher_inspections" ON "legacy_terasmyi_dummy_k3"."fire_extinguisher_inspections";
CREATE POLICY "rls_fire_extinguisher_inspections" ON "legacy_terasmyi_dummy_k3"."fire_extinguisher_inspections"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."firstaidkit_inspections" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "inspection_code" TEXT NULL,
    "project_location" TEXT NULL,
    "inspector_name" TEXT NULL,
    "inspector_id" INTEGER NULL,
    "inspection_date" DATE NULL,
    "kit_location" TEXT NULL,
    "kit_type" TEXT NULL,
    "jumlah_pekerja" INTEGER NULL,
    "kondisi_kotak" SMALLINT NULL,
    "aksesibilitas" SMALLINT NULL,
    "label_tanda" SMALLINT NULL,
    "daftar_isi_kotak" SMALLINT NULL,
    "kasa_steril" SMALLINT NULL,
    "perban_5cm" SMALLINT NULL,
    "perban_10cm" SMALLINT NULL,
    "plester_125cm" SMALLINT NULL,
    "plester_cepat" SMALLINT NULL,
    "kapas" SMALLINT NULL,
    "kain_segitiga" SMALLINT NULL,
    "gunting" SMALLINT NULL,
    "peniti" SMALLINT NULL,
    "sarung_tangan" SMALLINT NULL,
    "masker" SMALLINT NULL,
    "pinset" SMALLINT NULL,
    "lampu_senter" SMALLINT NULL,
    "gelas_cuci_mata" SMALLINT NULL,
    "kantong_plastik" SMALLINT NULL,
    "aquades" SMALLINT NULL,
    "povidon_iodin" SMALLINT NULL,
    "alkohol_70" SMALLINT NULL,
    "buku_panduan" SMALLINT NULL,
    "buku_catatan" SMALLINT NULL,
    "cek_kadaluarsa" SMALLINT NULL,
    "total_score" INTEGER NULL,
    "max_score" INTEGER NULL,
    "percentage" NUMERIC(5,2) NULL,
    "grade" TEXT NULL,
    "catatan" TEXT NULL,
    "foto_path" TEXT NULL,
    "status" TEXT NULL,
    "approved_by" TEXT NULL,
    "approved_at" TIMESTAMPTZ NULL,
    "rejection_reason" TEXT NULL,
    "created_by" INTEGER NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."firstaidkit_inspections" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_firstaidkit_inspections" ON "legacy_terasmyi_dummy_k3"."firstaidkit_inspections";
CREATE POLICY "rls_firstaidkit_inspections" ON "legacy_terasmyi_dummy_k3"."firstaidkit_inspections"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."hazard_actions" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "action_number" TEXT NULL,
    "hazard_id" INTEGER NULL,
    "batu_action_number" TEXT NULL,
    "action_source" TEXT NULL,
    "work_order_number" TEXT NULL,
    "assigned_by" TEXT NULL,
    "date_raised" DATE NULL,
    "action_type" TEXT NULL,
    "solution_type" TEXT NULL,
    "currently_assigned_to" TEXT NULL,
    "due_date" DATE NULL,
    "secondary_assigned_to" TEXT NULL,
    "priority_code" TEXT NULL,
    "action_relate_to" TEXT NULL,
    "action_title" TEXT NULL,
    "action_description" TEXT NULL,
    "reason_for_action" TEXT NULL,
    "unsafe_finding" TEXT NULL,
    "hierarchy_control" TEXT NULL,
    "finding_type" TEXT NULL,
    "original_due_date" DATE NULL,
    "system_due_date" DATE NULL,
    "secondary_contact" TEXT NULL,
    "revised_due_date" DATE NULL,
    "action_management_comments" TEXT NULL,
    "action_progress" TEXT NULL,
    "completion_status" TEXT NULL,
    "completed_by" TEXT NULL,
    "completion_date" DATE NULL,
    "completion_comments" TEXT NULL,
    "actions_evident" TEXT NULL,
    "re_open_action" SMALLINT NULL,
    "reviewed_by" TEXT NULL,
    "date_reviewed" DATE NULL,
    "review_comments" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL,
    "source_record_id" INTEGER NULL,
    "assigned_to_user_id" INTEGER NULL,
    "assigned_to_karyawan_id" INTEGER NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."hazard_actions" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_hazard_actions" ON "legacy_terasmyi_dummy_k3"."hazard_actions";
CREATE POLICY "rls_hazard_actions" ON "legacy_terasmyi_dummy_k3"."hazard_actions"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."hazard_attachments" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "hazard_report_id" INTEGER NULL,
    "file_name" TEXT NULL,
    "system_name" TEXT NULL,
    "file_path" TEXT NULL,
    "file_type" TEXT NULL,
    "file_size" INTEGER NULL,
    "category" TEXT NULL,
    "description" TEXT NULL,
    "uploaded_by" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."hazard_attachments" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_hazard_attachments" ON "legacy_terasmyi_dummy_k3"."hazard_attachments";
CREATE POLICY "rls_hazard_attachments" ON "legacy_terasmyi_dummy_k3"."hazard_attachments"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."hazard_report" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_hazard" INTEGER NULL,
    "nomor_laporan" TEXT NULL,
    "tanggal_laporan" DATE NULL,
    "waktu_laporan" TIME NULL,
    "nama_proyek" TEXT NULL,
    "nama_pelapor" TEXT NULL,
    "id_karyawan" INTEGER NULL,
    "lokasi_hazard" TEXT NULL,
    "lat_coord" NUMERIC(10,7) NULL,
    "lng_coord" NUMERIC(10,7) NULL,
    "spesifikasi_lokasi" TEXT NULL,
    "jenis_hazard" TEXT NULL,
    "deskripsi_hazard" TEXT NULL,
    "jenis_kejadian" TEXT NULL,
    "tingkat_risiko" TEXT NULL,
    "tindakan_pengendalian" TEXT NULL,
    "status_hazard" TEXT NULL,
    "tanggal_penanganan" DATE NULL,
    "penanganan_oleh" TEXT NULL,
    "info_tambahan" TEXT NULL,
    "catatan_penanganan" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "created_by" INTEGER NULL,
    "updated_at" TIMESTAMPTZ NULL,
    "id_proyek" INTEGER NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."hazard_report" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_hazard_report" ON "legacy_terasmyi_dummy_k3"."hazard_report";
CREATE POLICY "rls_hazard_report" ON "legacy_terasmyi_dummy_k3"."hazard_report"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."hazards" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "hazard_report_id" INTEGER NULL,
    "hazard_number" TEXT NULL,
    "reported_date" DATE NULL,
    "reported_by_name" TEXT NULL,
    "reported_by_dept" TEXT NULL,
    "reported_by_id" TEXT NULL,
    "reported_by_formatted" TEXT NULL,
    "third_party_person" TEXT NULL,
    "hazard_date" DATE NULL,
    "hazard_time" TIME NULL,
    "type_of_hazard" TEXT NULL,
    "category_of_hazard" TEXT NULL,
    "energy_source" TEXT NULL,
    "type_of_energy_source" TEXT NULL,
    "source_of_identification" TEXT NULL,
    "area_facility" TEXT NULL,
    "location" TEXT NULL,
    "specific_location" TEXT NULL,
    "lat_coord" NUMERIC(10,7) NULL,
    "lng_coord" NUMERIC(10,7) NULL,
    "responsible_department" TEXT NULL,
    "description" TEXT NULL,
    "immediate_actions_taken" TEXT NULL,
    "hazard_assessment_score" TEXT NULL,
    "responsible_supervisor_name" TEXT NULL,
    "responsible_supervisor_dept" TEXT NULL,
    "responsible_supervisor_id" TEXT NULL,
    "responsible_area_supervisor" TEXT NULL,
    "additional_persons_to_notify" TEXT NULL,
    "additional_notify_ids" TEXT NULL,
    "completed_by" TEXT NULL,
    "completed_date" DATE NULL,
    "completion_comments" TEXT NULL,
    "close_record" SMALLINT NULL,
    "attachment_path" TEXT NULL,
    "created_by" INTEGER NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."hazards" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_hazards" ON "legacy_terasmyi_dummy_k3"."hazards";
CREATE POLICY "rls_hazards" ON "legacy_terasmyi_dummy_k3"."hazards"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."help_desk" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "user_id" INTEGER NULL,
    "ticket_number" TEXT NULL,
    "subject" TEXT NULL,
    "category" TEXT NULL,
    "description" TEXT NULL,
    "attachment" TEXT NULL,
    "priority" TEXT NULL,
    "status" TEXT NULL,
    "assigned_to" INTEGER NULL,
    "resolved_at" TIMESTAMPTZ NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."help_desk" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_help_desk" ON "legacy_terasmyi_dummy_k3"."help_desk";
CREATE POLICY "rls_help_desk" ON "legacy_terasmyi_dummy_k3"."help_desk"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."hse_monthly_concerns" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "report_id" INTEGER NULL,
    "concern_text" TEXT NULL,
    "action_plan" TEXT NULL,
    "target_pic" TEXT NULL,
    "sort_order" INTEGER NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."hse_monthly_concerns" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_hse_monthly_concerns" ON "legacy_terasmyi_dummy_k3"."hse_monthly_concerns";
CREATE POLICY "rls_hse_monthly_concerns" ON "legacy_terasmyi_dummy_k3"."hse_monthly_concerns"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."hse_monthly_report_photos" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "report_id" INTEGER NULL,
    "category_key" TEXT NULL,
    "source_type" TEXT NULL,
    "file_path" TEXT NULL,
    "caption" TEXT NULL,
    "sort_order" INTEGER NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."hse_monthly_report_photos" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_hse_monthly_report_photos" ON "legacy_terasmyi_dummy_k3"."hse_monthly_report_photos";
CREATE POLICY "rls_hse_monthly_report_photos" ON "legacy_terasmyi_dummy_k3"."hse_monthly_report_photos"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."hse_monthly_reports" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_proyek" INTEGER NULL,
    "project_title" TEXT NULL,
    "client_name" TEXT NULL,
    "period_year" SMALLINT NULL,
    "period_month" SMALLINT NULL,
    "doc_number" TEXT NULL,
    "revision" TEXT NULL,
    "doc_status_label" TEXT NULL,
    "issue_date" DATE NULL,
    "status" TEXT NULL,
    "cover_photo_path" TEXT NULL,
    "prepared_by_name" TEXT NULL,
    "prepared_by_title" TEXT NULL,
    "prepared_by_sig" TEXT NULL,
    "approved_by_name" TEXT NULL,
    "approved_by_title" TEXT NULL,
    "approved_by_sig" TEXT NULL,
    "included_sections_json" TEXT NULL,
    "overrides_json" TEXT NULL,
    "matrix_schedule_json" TEXT NULL,
    "frozen_snapshot_json" TEXT NULL,
    "created_by" INTEGER NULL,
    "finalized_by" INTEGER NULL,
    "finalized_at" TIMESTAMPTZ NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."hse_monthly_reports" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_hse_monthly_reports" ON "legacy_terasmyi_dummy_k3"."hse_monthly_reports";
CREATE POLICY "rls_hse_monthly_reports" ON "legacy_terasmyi_dummy_k3"."hse_monthly_reports"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."hse_program" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "program_no" TEXT NULL,
    "program_name" TEXT NULL,
    "sub_program" TEXT NULL,
    "pic" TEXT NULL,
    "attendees" TEXT NULL,
    "frequency" TEXT NULL,
    "target_weekly" TEXT NULL,
    "target_month" INTEGER NULL,
    "category" TEXT NULL,
    "is_active" SMALLINT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."hse_program" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_hse_program" ON "legacy_terasmyi_dummy_k3"."hse_program";
CREATE POLICY "rls_hse_program" ON "legacy_terasmyi_dummy_k3"."hse_program"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."hse_program_execution" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "program_id" INTEGER NULL,
    "execution_date" DATE NULL,
    "week_period" TEXT NULL,
    "month" INTEGER NULL,
    "year" INTEGER NULL,
    "status" TEXT NULL,
    "attendance_count" INTEGER NULL,
    "evidence_path" TEXT NULL,
    "notes" TEXT NULL,
    "executed_by" INTEGER NULL,
    "executed_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."hse_program_execution" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_hse_program_execution" ON "legacy_terasmyi_dummy_k3"."hse_program_execution";
CREATE POLICY "rls_hse_program_execution" ON "legacy_terasmyi_dummy_k3"."hse_program_execution"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."insiden" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_insiden" INTEGER NULL,
    "nomor_laporan" TEXT NULL,
    "tanggal_insiden" DATE NULL,
    "waktu_insiden" TIME NULL,
    "id_proyek" INTEGER NULL,
    "id_karyawan_manual" TEXT NULL,
    "nama_karyawan" TEXT NULL,
    "id_karyawan" INTEGER NULL,
    "umur" INTEGER NULL,
    "pengalaman" TEXT NULL,
    "jenis_insiden" TEXT NULL,
    "kategori" TEXT NULL,
    "sub_kategori" TEXT NULL,
    "bagian_tubuh" TEXT NULL,
    "potensi_cedera" TEXT NULL,
    "deskripsi_kejadian" TEXT NULL,
    "judul_insiden" TEXT NULL,
    "investigasi" TEXT NULL,
    "penyebab_awal" TEXT NULL,
    "tindakan_perbaikan" TEXT NULL,
    "foto_insiden" TEXT NULL,
    "metode_investigasi" TEXT NULL,
    "hari_hilang" INTEGER NULL,
    "jumlah_meninggal" INTEGER NULL,
    "lokasi_kejadian" TEXT NULL,
    "lokasi_detail" TEXT NULL,
    "departemen" TEXT NULL,
    "witness" TEXT NULL,
    "shift" TEXT NULL,
    "cuaca" TEXT NULL,
    "dilaporkan_kepada" TEXT NULL,
    "level_risiko_awal" TEXT NULL,
    "actual_consequence" TEXT NULL,
    "actual_likelihood" TEXT NULL,
    "risk_rating" TEXT NULL,
    "level_risiko_saat_ini" TEXT NULL,
    "down_time" TEXT NULL,
    "biaya_estimasi" NUMERIC(15,2) NULL,
    "status_investigasi" TEXT NULL,
    "approval_hse_manager" TEXT NULL,
    "approval_hse_date" TIMESTAMPTZ NULL,
    "approval_site_manager" TEXT NULL,
    "approval_sm_date" TIMESTAMPTZ NULL,
    "tanggal_investigasi" DATE NULL,
    "created_by" INTEGER NULL,
    "created_at" TIMESTAMPTZ NULL,
    "investigasi_start" TIMESTAMPTZ NULL,
    "investigasi_selesai" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL,
    "predicted_noi" INTEGER NULL,
    "predicted_noi_confidence" NUMERIC(5,2) NULL,
    "predicted_soi" INTEGER NULL,
    "predicted_soi_confidence" NUMERIC(5,2) NULL,
    "prediction_date" TIMESTAMPTZ NULL,
    "worker_type" TEXT NULL,
    "is_hipo" SMALLINT NULL,
    "is_pse" SMALLINT NULL,
    "energy_source" TEXT NULL,
    "restricted_days" INTEGER NULL,
    "cost_medical" NUMERIC(15,2) NULL,
    "cost_asset_repair" NUMERIC(15,2) NULL,
    "cost_downtime" NUMERIC(15,2) NULL,
    "cost_compensation" NUMERIC(15,2) NULL,
    "cost_investigation" NUMERIC(15,2) NULL,
    "victim_secured_status" TEXT NULL,
    "victim_secured_notes" TEXT NULL,
    "scene_secured_status" TEXT NULL,
    "scene_secured_checklist" TEXT NULL,
    "incident_level" SMALLINT NULL,
    "is_vital_behavior" SMALLINT NULL,
    "is_demr_category" SMALLINT NULL,
    "reported_by_name" TEXT NULL,
    "reported_by_contact" TEXT NULL,
    "source_channel" TEXT NULL,
    "domino_json" TEXT NULL,
    "structured_analysis_json" TEXT NULL,
    "external_handling_json" TEXT NULL,
    "event_type" TEXT NULL,
    "client_event_number" TEXT NULL,
    "reported_date" DATE NULL,
    "reported_time" TIME NULL,
    "immediate_actions" TEXT NULL,
    "consequences_impacts" TEXT NULL,
    "current_risk_json" TEXT NULL,
    "persons_to_notify_json" TEXT NULL,
    "is_fatality" SMALLINT NULL,
    "specific_location" TEXT NULL,
    "notify_channels_json" TEXT NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."insiden" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_insiden" ON "legacy_terasmyi_dummy_k3"."insiden";
CREATE POLICY "rls_insiden" ON "legacy_terasmyi_dummy_k3"."insiden"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."insiden_action_plan" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_insiden" INTEGER NULL,
    "action_desc" TEXT NULL,
    "pic" TEXT NULL,
    "due_date" DATE NULL,
    "status" TEXT NULL,
    "evidence_file" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."insiden_action_plan" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_insiden_action_plan" ON "legacy_terasmyi_dummy_k3"."insiden_action_plan";
CREATE POLICY "rls_insiden_action_plan" ON "legacy_terasmyi_dummy_k3"."insiden_action_plan"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."insiden_attachments" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_insiden" INTEGER NULL,
    "file_name" TEXT NULL,
    "original_name" TEXT NULL,
    "file_path" TEXT NULL,
    "file_size" INTEGER NULL,
    "mime_type" TEXT NULL,
    "category" TEXT NULL,
    "description" TEXT NULL,
    "uploaded_by" TEXT NULL,
    "uploaded_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."insiden_attachments" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_insiden_attachments" ON "legacy_terasmyi_dummy_k3"."insiden_attachments";
CREATE POLICY "rls_insiden_attachments" ON "legacy_terasmyi_dummy_k3"."insiden_attachments"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."insiden_capa_actions" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_insiden" INTEGER NULL,
    "action_type" TEXT NULL,
    "domino_link" TEXT NULL,
    "description" TEXT NULL,
    "pic_name" TEXT NULL,
    "due_date" DATE NULL,
    "status" TEXT NULL,
    "evidence_note" TEXT NULL,
    "completed_at" TIMESTAMPTZ NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."insiden_capa_actions" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_insiden_capa_actions" ON "legacy_terasmyi_dummy_k3"."insiden_capa_actions";
CREATE POLICY "rls_insiden_capa_actions" ON "legacy_terasmyi_dummy_k3"."insiden_capa_actions"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."insiden_communications" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_insiden" INTEGER NULL,
    "user_id" INTEGER NULL,
    "sender_name" TEXT NULL,
    "sender_role" TEXT NULL,
    "channel_type" TEXT NULL,
    "message" TEXT NULL,
    "attachment_path" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."insiden_communications" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_insiden_communications" ON "legacy_terasmyi_dummy_k3"."insiden_communications";
CREATE POLICY "rls_insiden_communications" ON "legacy_terasmyi_dummy_k3"."insiden_communications"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."insiden_investigation_team" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_insiden" INTEGER NULL,
    "role_type" TEXT NULL,
    "member_name" TEXT NULL,
    "badge_no" TEXT NULL,
    "position_title" TEXT NULL,
    "department" TEXT NULL,
    "notes" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."insiden_investigation_team" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_insiden_investigation_team" ON "legacy_terasmyi_dummy_k3"."insiden_investigation_team";
CREATE POLICY "rls_insiden_investigation_team" ON "legacy_terasmyi_dummy_k3"."insiden_investigation_team"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."insiden_komunikasi" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_insiden" INTEGER NULL,
    "sender" TEXT NULL,
    "recipient" TEXT NULL,
    "message" TEXT NULL,
    "comm_type" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "created_by" INTEGER NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."insiden_komunikasi" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_insiden_komunikasi" ON "legacy_terasmyi_dummy_k3"."insiden_komunikasi";
CREATE POLICY "rls_insiden_komunikasi" ON "legacy_terasmyi_dummy_k3"."insiden_komunikasi"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."insiden_workflow" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_insiden" INTEGER NULL,
    "step_name" TEXT NULL,
    "step_order" INTEGER NULL,
    "status" TEXT NULL,
    "completed_at" TIMESTAMPTZ NULL,
    "completed_by" INTEGER NULL,
    "notes" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."insiden_workflow" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_insiden_workflow" ON "legacy_terasmyi_dummy_k3"."insiden_workflow";
CREATE POLICY "rls_insiden_workflow" ON "legacy_terasmyi_dummy_k3"."insiden_workflow"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."inspeksi_apd" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_inspeksi" INTEGER NULL,
    "nomor_form" TEXT NULL,
    "id_karyawan" TEXT NULL,
    "id_proyek" INTEGER NULL,
    "id_aktivitas" INTEGER NULL,
    "id_inspektur" INTEGER NULL,
    "tanggal_inspeksi" TIMESTAMPTZ NULL,
    "area_kerja" TEXT NULL,
    "apd_status" TEXT NULL,
    "catatan" TEXT NULL,
    "foto_temuan" TEXT NULL,
    "status_keseluruhan" TEXT NULL,
    "status_approval" TEXT NULL,
    "approved_by_supervisor" INTEGER NULL,
    "approved_at_supervisor" TIMESTAMPTZ NULL,
    "supervisor_notes" TEXT NULL,
    "approved_by_hse" INTEGER NULL,
    "approved_at_hse" TIMESTAMPTZ NULL,
    "hse_notes" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."inspeksi_apd" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_inspeksi_apd" ON "legacy_terasmyi_dummy_k3"."inspeksi_apd";
CREATE POLICY "rls_inspeksi_apd" ON "legacy_terasmyi_dummy_k3"."inspeksi_apd"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."koordinat_locations" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_proyek" INTEGER NULL,
    "location_name" TEXT NULL,
    "lat_coord" NUMERIC(10,7) NULL,
    "lng_coord" NUMERIC(10,7) NULL,
    "area_category" TEXT NULL,
    "aliases" TEXT NULL,
    "is_active" SMALLINT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."koordinat_locations" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_koordinat_locations" ON "legacy_terasmyi_dummy_k3"."koordinat_locations";
CREATE POLICY "rls_koordinat_locations" ON "legacy_terasmyi_dummy_k3"."koordinat_locations"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."kpi_evidence" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "user_id" INTEGER NULL,
    "metric_id" INTEGER NULL,
    "meeting_category" TEXT NULL,
    "report_date" DATE NULL,
    "description" TEXT NULL,
    "file_path" TEXT NULL,
    "status" TEXT NULL,
    "approved_by" INTEGER NULL,
    "reject_reason" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "activity_number" TEXT NULL,
    "area_facility" TEXT NULL,
    "title" TEXT NULL,
    "conducted_by" TEXT NULL,
    "activity_time" TIME NULL,
    "location" TEXT NULL,
    "specific_location" TEXT NULL,
    "participants_json" TEXT NULL,
    "attendee_count" INTEGER NULL,
    "follow_up_action" TEXT NULL,
    "date_entered" TIMESTAMPTZ NULL,
    "less_safe_behaviors" TEXT NULL,
    "more_safe_behaviors" TEXT NULL,
    "people_to_notify_json" TEXT NULL,
    "notify_channel" TEXT NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."kpi_evidence" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_kpi_evidence" ON "legacy_terasmyi_dummy_k3"."kpi_evidence";
CREATE POLICY "rls_kpi_evidence" ON "legacy_terasmyi_dummy_k3"."kpi_evidence"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."kpi_hazard_exemptions" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_karyawan" INTEGER NULL,
    "tahun" INTEGER NULL,
    "bulan" SMALLINT NULL,
    "reason" TEXT NULL,
    "note" TEXT NULL,
    "created_by" INTEGER NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."kpi_hazard_exemptions" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_kpi_hazard_exemptions" ON "legacy_terasmyi_dummy_k3"."kpi_hazard_exemptions";
CREATE POLICY "rls_kpi_hazard_exemptions" ON "legacy_terasmyi_dummy_k3"."kpi_hazard_exemptions"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."kpi_inspection_attachments" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "inspection_id" INTEGER NULL,
    "file_name" TEXT NULL,
    "file_path" TEXT NULL,
    "file_size" INTEGER NULL,
    "mime_type" TEXT NULL,
    "file_category" TEXT NULL,
    "file_description" TEXT NULL,
    "uploaded_by" INTEGER NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."kpi_inspection_attachments" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_kpi_inspection_attachments" ON "legacy_terasmyi_dummy_k3"."kpi_inspection_attachments";
CREATE POLICY "rls_kpi_inspection_attachments" ON "legacy_terasmyi_dummy_k3"."kpi_inspection_attachments"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."kpi_inspections" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "inspection_number" TEXT NULL,
    "date_entered" TIMESTAMPTZ NULL,
    "created_by" INTEGER NULL,
    "entered_by_formatted" TEXT NULL,
    "type_of_inspection" TEXT NULL,
    "category_of_inspection" TEXT NULL,
    "actual_inspection_date" DATE NULL,
    "actual_inspection_time" TIME NULL,
    "inspection_completion_date" DATE NULL,
    "area_facility" TEXT NULL,
    "department_responsible" TEXT NULL,
    "location" TEXT NULL,
    "specific_location" TEXT NULL,
    "title" TEXT NULL,
    "team_members_json" TEXT NULL,
    "notify_persons_json" TEXT NULL,
    "notify_channel" TEXT NULL,
    "finding_result" TEXT NULL,
    "positive_findings" TEXT NULL,
    "checklist_json" TEXT NULL,
    "negative_actions_json" TEXT NULL,
    "close_record" SMALLINT NULL,
    "status" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."kpi_inspections" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_kpi_inspections" ON "legacy_terasmyi_dummy_k3"."kpi_inspections";
CREATE POLICY "rls_kpi_inspections" ON "legacy_terasmyi_dummy_k3"."kpi_inspections"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."kpi_metrics" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "metric_name" TEXT NULL,
    "type" TEXT NULL,
    "auto_query_table" TEXT NULL,
    "auto_query_column" TEXT NULL,
    "target_monthly" INTEGER NULL,
    "weight_percent" NUMERIC(5,2) NULL,
    "is_active" SMALLINT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."kpi_metrics" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_kpi_metrics" ON "legacy_terasmyi_dummy_k3"."kpi_metrics";
CREATE POLICY "rls_kpi_metrics" ON "legacy_terasmyi_dummy_k3"."kpi_metrics"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."kpi_self_evaluations" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "user_id" INTEGER NULL,
    "id_proyek" INTEGER NULL,
    "periode" TEXT NULL,
    "self_rating" SMALLINT NULL,
    "highlights" TEXT NULL,
    "challenges" TEXT NULL,
    "next_plan" TEXT NULL,
    "supervisor_note" TEXT NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."kpi_self_evaluations" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_kpi_self_evaluations" ON "legacy_terasmyi_dummy_k3"."kpi_self_evaluations";
CREATE POLICY "rls_kpi_self_evaluations" ON "legacy_terasmyi_dummy_k3"."kpi_self_evaluations"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."kpi_targets" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "proyek_id" INTEGER NULL,
    "tahun" INTEGER NULL,
    "target_safe_manhours" BIGINT NULL,
    "target_hse_audit" INTEGER NULL,
    "target_toolbox_meeting" INTEGER NULL,
    "target_hse_meeting" INTEGER NULL,
    "target_emergency_drills" INTEGER NULL,
    "target_safety_induction" INTEGER NULL,
    "target_safety_training" INTEGER NULL,
    "target_walkthrough_inspection" INTEGER NULL,
    "target_safety_inspection" INTEGER NULL,
    "target_atw_system" INTEGER NULL,
    "target_mcu" INTEGER NULL,
    "target_hazard_report" INTEGER NULL,
    "target_waste_domestic" INTEGER NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL,
    "created_by" INTEGER NULL,
    "working_days_per_year" INTEGER NULL,
    "shift_count" SMALLINT NULL,
    "hazard_quota_per_person" SMALLINT NULL,
    "target_management_inspection" INTEGER NULL,
    "target_continuous_inspection" INTEGER NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."kpi_targets" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_kpi_targets" ON "legacy_terasmyi_dummy_k3"."kpi_targets";
CREATE POLICY "rls_kpi_targets" ON "legacy_terasmyi_dummy_k3"."kpi_targets"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."lagging_capa_actions" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_insiden" INTEGER NULL,
    "id_proyek" INTEGER NULL,
    "action_code" TEXT NULL,
    "action_title" TEXT NULL,
    "root_cause_method" TEXT NULL,
    "pic_name" TEXT NULL,
    "pic_user_id" INTEGER NULL,
    "due_date" DATE NULL,
    "completed_date" DATE NULL,
    "status" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."lagging_capa_actions" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_lagging_capa_actions" ON "legacy_terasmyi_dummy_k3"."lagging_capa_actions";
CREATE POLICY "rls_lagging_capa_actions" ON "legacy_terasmyi_dummy_k3"."lagging_capa_actions"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."leading_indicator" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_leading" INTEGER NULL,
    "bulan" TEXT NULL,
    "tahun" INTEGER NULL,
    "id_proyek" INTEGER NULL,
    "is_locked" SMALLINT NULL,
    "project_name" TEXT NULL,
    "project_location" TEXT NULL,
    "manpower_main_cont" INTEGER NULL,
    "man_hours_sub_cont" INTEGER NULL,
    "man_hours" INTEGER NULL,
    "safe_working_hours" INTEGER NULL,
    "hse_observation" INTEGER NULL,
    "hse_audit" INTEGER NULL,
    "toolbox_meeting" INTEGER NULL,
    "hse_meeting" INTEGER NULL,
    "emergency_drills" INTEGER NULL,
    "safety_induction" INTEGER NULL,
    "safety_training" INTEGER NULL,
    "walktrought_inspection" INTEGER NULL,
    "safety_inspection" INTEGER NULL,
    "atw_system" INTEGER NULL,
    "mcu" INTEGER NULL,
    "hazard_report" INTEGER NULL,
    "waste_domestic" INTEGER NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL,
    "created_by" INTEGER NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."leading_indicator" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_leading_indicator" ON "legacy_terasmyi_dummy_k3"."leading_indicator";
CREATE POLICY "rls_leading_indicator" ON "legacy_terasmyi_dummy_k3"."leading_indicator"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."lifting_gear_inspections" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "inspection_code" TEXT NULL,
    "project_location" TEXT NULL,
    "inspector_name" TEXT NULL,
    "inspector_id" INTEGER NULL,
    "inspection_date" DATE NULL,
    "equipment_type" TEXT NULL,
    "equipment_id" TEXT NULL,
    "swl_rating" TEXT NULL,
    "manufacturer" TEXT NULL,
    "identification_tag" SMALLINT NULL,
    "chain_links" SMALLINT NULL,
    "chain_wear" SMALLINT NULL,
    "heat_damage" SMALLINT NULL,
    "wire_breaks" SMALLINT NULL,
    "rope_abrasion" SMALLINT NULL,
    "kinking_crushing" SMALLINT NULL,
    "corrosion_condition" SMALLINT NULL,
    "hooks_condition" SMALLINT NULL,
    "safety_latch" SMALLINT NULL,
    "shackle_pins" SMALLINT NULL,
    "end_fittings" SMALLINT NULL,
    "total_score" INTEGER NULL,
    "max_score" INTEGER NULL,
    "percentage" NUMERIC(5,2) NULL,
    "status_result" TEXT NULL,
    "catatan" TEXT NULL,
    "foto_path" TEXT NULL,
    "status" TEXT NULL,
    "approved_by" TEXT NULL,
    "approved_at" TIMESTAMPTZ NULL,
    "rejection_reason" TEXT NULL,
    "created_by" INTEGER NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."lifting_gear_inspections" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_lifting_gear_inspections" ON "legacy_terasmyi_dummy_k3"."lifting_gear_inspections";
CREATE POLICY "rls_lifting_gear_inspections" ON "legacy_terasmyi_dummy_k3"."lifting_gear_inspections"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."light_vehicle_inspections" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "inspection_code" TEXT NULL,
    "inspection_date" DATE NULL,
    "inspector_name" TEXT NULL,
    "plat_nomor" TEXT NULL,
    "jenis_kendaraan" TEXT NULL,
    "hari" TEXT NULL,
    "km_reading" TEXT NULL,
    "c1" INTEGER NULL,
    "c2" INTEGER NULL,
    "c3" INTEGER NULL,
    "c4" INTEGER NULL,
    "c5" INTEGER NULL,
    "c6" INTEGER NULL,
    "c7" INTEGER NULL,
    "c8" INTEGER NULL,
    "c9" INTEGER NULL,
    "c10" INTEGER NULL,
    "c11" INTEGER NULL,
    "c12" INTEGER NULL,
    "c13" INTEGER NULL,
    "c14" INTEGER NULL,
    "c15" INTEGER NULL,
    "c16" INTEGER NULL,
    "c17" INTEGER NULL,
    "c18" INTEGER NULL,
    "c19" INTEGER NULL,
    "c20" INTEGER NULL,
    "c21" INTEGER NULL,
    "c22" INTEGER NULL,
    "c23" INTEGER NULL,
    "c24" INTEGER NULL,
    "c25" INTEGER NULL,
    "c26" INTEGER NULL,
    "c27" INTEGER NULL,
    "c28" INTEGER NULL,
    "c29" INTEGER NULL,
    "c30" INTEGER NULL,
    "total_score" INTEGER NULL,
    "max_score" INTEGER NULL,
    "percentage" NUMERIC(5,2) NULL,
    "status_alat" TEXT NULL,
    "catatan" TEXT NULL,
    "foto_path" TEXT NULL,
    "status" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."light_vehicle_inspections" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_light_vehicle_inspections" ON "legacy_terasmyi_dummy_k3"."light_vehicle_inspections";
CREATE POLICY "rls_light_vehicle_inspections" ON "legacy_terasmyi_dummy_k3"."light_vehicle_inspections"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."master_aktivitas_kerja" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_aktivitas" INTEGER NULL,
    "nama_aktivitas" TEXT NULL,
    "kategori" TEXT NULL,
    "default_apd" TEXT NULL,
    "is_active" SMALLINT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."master_aktivitas_kerja" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_master_aktivitas_kerja" ON "legacy_terasmyi_dummy_k3"."master_aktivitas_kerja";
CREATE POLICY "rls_master_aktivitas_kerja" ON "legacy_terasmyi_dummy_k3"."master_aktivitas_kerja"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."mobile_explore_comments" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" BIGINT NULL,
    "post_uid" TEXT NULL,
    "user_id" INTEGER NULL,
    "user_name" TEXT NULL,
    "user_role" TEXT NULL,
    "avatar_url" TEXT NULL,
    "comment_text" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."mobile_explore_comments" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_mobile_explore_comments" ON "legacy_terasmyi_dummy_k3"."mobile_explore_comments";
CREATE POLICY "rls_mobile_explore_comments" ON "legacy_terasmyi_dummy_k3"."mobile_explore_comments"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."mobile_explore_likes" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" BIGINT NULL,
    "post_uid" TEXT NULL,
    "user_id" INTEGER NULL,
    "user_name" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."mobile_explore_likes" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_mobile_explore_likes" ON "legacy_terasmyi_dummy_k3"."mobile_explore_likes";
CREATE POLICY "rls_mobile_explore_likes" ON "legacy_terasmyi_dummy_k3"."mobile_explore_likes"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."notifications" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "user_id" INTEGER NULL,
    "type" TEXT NULL,
    "priority" TEXT NULL,
    "title" TEXT NULL,
    "message" TEXT NULL,
    "link" TEXT NULL,
    "action_required" SMALLINT NULL,
    "action_text" TEXT NULL,
    "icon" TEXT NULL,
    "icon_color" TEXT NULL,
    "is_read" SMALLINT NULL,
    "is_aggregated" SMALLINT NULL,
    "aggregated_count" INTEGER NULL,
    "aggregated_users" TEXT NULL,
    "metadata" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "expires_at" TIMESTAMPTZ NULL,
    "deleted_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."notifications" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_notifications" ON "legacy_terasmyi_dummy_k3"."notifications";
CREATE POLICY "rls_notifications" ON "legacy_terasmyi_dummy_k3"."notifications"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."padle_mixer_inspections" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "inspection_code" TEXT NULL,
    "inspection_date" DATE NULL,
    "shift" TEXT NULL,
    "project_location" TEXT NULL,
    "area_zone" TEXT NULL,
    "equipment_id" TEXT NULL,
    "kapasitas" TEXT NULL,
    "inspector_id" INTEGER NULL,
    "inspector_name" TEXT NULL,
    "kondisi_body_frame" INTEGER NULL,
    "kondisi_pisau_pengaduk" INTEGER NULL,
    "motor_penggerak" INTEGER NULL,
    "kabel_dan_kelistrikan" INTEGER NULL,
    "tombol_on_off" INTEGER NULL,
    "cover_vbelt" INTEGER NULL,
    "suara_dan_getaran" INTEGER NULL,
    "roda_dan_dudukan" INTEGER NULL,
    "kebersihan_alat" INTEGER NULL,
    "label_peringatan" INTEGER NULL,
    "status_alat" TEXT NULL,
    "catatan" TEXT NULL,
    "foto_path" TEXT NULL,
    "total_score" INTEGER NULL,
    "max_score" INTEGER NULL,
    "percentage" NUMERIC(5,2) NULL,
    "status" TEXT NULL,
    "rejection_reason" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."padle_mixer_inspections" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_padle_mixer_inspections" ON "legacy_terasmyi_dummy_k3"."padle_mixer_inspections";
CREATE POLICY "rls_padle_mixer_inspections" ON "legacy_terasmyi_dummy_k3"."padle_mixer_inspections"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."permit_approvals" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_approval" INTEGER NULL,
    "id_permit" INTEGER NULL,
    "role_approver" TEXT NULL,
    "id_karyawan_approver" INTEGER NULL,
    "status_approval" TEXT NULL,
    "tanggal_approval" TIMESTAMPTZ NULL,
    "komentar" TEXT NULL,
    "signature_path" TEXT NULL,
    "approval_checklist" TEXT NULL,
    "ip_address" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."permit_approvals" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_permit_approvals" ON "legacy_terasmyi_dummy_k3"."permit_approvals";
CREATE POLICY "rls_permit_approvals" ON "legacy_terasmyi_dummy_k3"."permit_approvals"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."permit_attachments" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_attachment" INTEGER NULL,
    "id_permit" INTEGER NULL,
    "nama_file" TEXT NULL,
    "path_file" TEXT NULL,
    "jenis_dokumen" TEXT NULL,
    "uploaded_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."permit_attachments" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_permit_attachments" ON "legacy_terasmyi_dummy_k3"."permit_attachments";
CREATE POLICY "rls_permit_attachments" ON "legacy_terasmyi_dummy_k3"."permit_attachments"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."permit_attendance" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_attendance" INTEGER NULL,
    "id_permit" INTEGER NULL,
    "id_cert" INTEGER NULL,
    "nama_pekerja" TEXT NULL,
    "jabatan" TEXT NULL,
    "perusahaan" TEXT NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."permit_attendance" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_permit_attendance" ON "legacy_terasmyi_dummy_k3"."permit_attendance";
CREATE POLICY "rls_permit_attendance" ON "legacy_terasmyi_dummy_k3"."permit_attendance"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."permit_audit_logs" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_permit" INTEGER NULL,
    "action_type" TEXT NULL,
    "actor_user_id" INTEGER NULL,
    "actor_name" TEXT NULL,
    "notes" TEXT NULL,
    "ip_address" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."permit_audit_logs" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_permit_audit_logs" ON "legacy_terasmyi_dummy_k3"."permit_audit_logs";
CREATE POLICY "rls_permit_audit_logs" ON "legacy_terasmyi_dummy_k3"."permit_audit_logs"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."permit_certificates" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_cert" INTEGER NULL,
    "id_permit" INTEGER NULL,
    "jenis_sertifikat" TEXT NULL,
    "checklist_json" TEXT NULL,
    "catatan" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "created_by" INTEGER NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."permit_certificates" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_permit_certificates" ON "legacy_terasmyi_dummy_k3"."permit_certificates";
CREATE POLICY "rls_permit_certificates" ON "legacy_terasmyi_dummy_k3"."permit_certificates"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."permit_gas_tests" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_permit" INTEGER NULL,
    "tested_at" TIMESTAMPTZ NULL,
    "tester_name" TEXT NULL,
    "o2_pct" NUMERIC(5,2) NULL,
    "lel_pct" NUMERIC(5,2) NULL,
    "h2s_ppm" NUMERIC(6,2) NULL,
    "co_ppm" NUMERIC(6,2) NULL,
    "is_safe" SMALLINT NULL,
    "notes" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."permit_gas_tests" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_permit_gas_tests" ON "legacy_terasmyi_dummy_k3"."permit_gas_tests";
CREATE POLICY "rls_permit_gas_tests" ON "legacy_terasmyi_dummy_k3"."permit_gas_tests"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."permit_loto_isolations" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_permit" INTEGER NULL,
    "energy_type" TEXT NULL,
    "isolation_point" TEXT NULL,
    "lock_tag_no" TEXT NULL,
    "isolated_by" TEXT NULL,
    "isolated_at" TIMESTAMPTZ NULL,
    "deisolated_by" TEXT NULL,
    "deisolated_at" TIMESTAMPTZ NULL,
    "status" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."permit_loto_isolations" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_permit_loto_isolations" ON "legacy_terasmyi_dummy_k3"."permit_loto_isolations";
CREATE POLICY "rls_permit_loto_isolations" ON "legacy_terasmyi_dummy_k3"."permit_loto_isolations"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."permit_submissions" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_permit" INTEGER NULL,
    "id_karyawan" INTEGER NULL,
    "applicant_user_id" INTEGER NULL,
    "applicant_name" TEXT NULL,
    "id_proyek" INTEGER NULL,
    "id_location" INTEGER NULL,
    "nomor_registrasi" TEXT NULL,
    "jenis_permit_kode" TEXT NULL,
    "core_type" TEXT NULL,
    "supplementary_certs_json" TEXT NULL,
    "nomor_dokumen_baku" TEXT NULL,
    "risk_level" TEXT NULL,
    "id_risk_assessment" INTEGER NULL,
    "jenis_risk_assessment" TEXT NULL,
    "ra_doc_no" TEXT NULL,
    "ra_title" TEXT NULL,
    "tanggal_pengajuan" DATE NULL,
    "waktu_mulai" TIMESTAMPTZ NULL,
    "waktu_selesai" TIMESTAMPTZ NULL,
    "shift_kerja" TEXT NULL,
    "lokasi_pekerjaan" TEXT NULL,
    "equipment_id" TEXT NULL,
    "judul_pekerjaan" TEXT NULL,
    "metode_kerja" TEXT NULL,
    "jumlah_pekerja" INTEGER NULL,
    "contractor_name" TEXT NULL,
    "supervisor_pj" TEXT NULL,
    "no_handphone" TEXT NULL,
    "hse_officer" TEXT NULL,
    "safety_checklist" TEXT NULL,
    "status" TEXT NULL,
    "current_waiting_level" INTEGER NULL,
    "approval_required_level" SMALLINT NULL,
    "qr_token" TEXT NULL,
    "suspended_reason" TEXT NULL,
    "suspended_by" TEXT NULL,
    "suspended_at" TIMESTAMPTZ NULL,
    "closure_checklist_json" TEXT NULL,
    "closure_photo" TEXT NULL,
    "closed_by" TEXT NULL,
    "closed_at" TIMESTAMPTZ NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."permit_submissions" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_permit_submissions" ON "legacy_terasmyi_dummy_k3"."permit_submissions";
CREATE POLICY "rls_permit_submissions" ON "legacy_terasmyi_dummy_k3"."permit_submissions"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."permit_transmittals" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "period_label" TEXT NULL,
    "period_ym" TEXT NULL,
    "reporting_date" DATE NULL,
    "permit_number" TEXT NULL,
    "working_shift" TEXT NULL,
    "work_description" TEXT NULL,
    "location_area" TEXT NULL,
    "id_proyek" INTEGER NULL,
    "permit_type" TEXT NULL,
    "safe_work_certs" TEXT NULL,
    "supervisor_owner" TEXT NULL,
    "authorized_by" TEXT NULL,
    "supervisor_work" TEXT NULL,
    "dept_requestor" TEXT NULL,
    "start_date" DATE NULL,
    "end_date" DATE NULL,
    "status" TEXT NULL,
    "remarks" TEXT NULL,
    "created_by" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."permit_transmittals" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_permit_transmittals" ON "legacy_terasmyi_dummy_k3"."permit_transmittals";
CREATE POLICY "rls_permit_transmittals" ON "legacy_terasmyi_dummy_k3"."permit_transmittals"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."preuse_general_inspections" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "inspection_code" TEXT NULL,
    "module_key" TEXT NULL,
    "scope_category" TEXT NULL,
    "inspection_date" DATE NULL,
    "inspection_time" TEXT NULL,
    "shift" TEXT NULL,
    "project_location" TEXT NULL,
    "inspection_location" TEXT NULL,
    "gps_lat" NUMERIC(10,7) NULL,
    "gps_lng" NUMERIC(10,7) NULL,
    "equipment_id" TEXT NULL,
    "km_reading" INTEGER NULL,
    "inspector_name" TEXT NULL,
    "checklist_json" TEXT NULL,
    "fit_sleep" TEXT NULL,
    "fit_drugs" TEXT NULL,
    "total_ok" INTEGER NULL,
    "total_not_ok" INTEGER NULL,
    "total_na" INTEGER NULL,
    "percentage" NUMERIC(5,2) NULL,
    "status_alat" TEXT NULL,
    "catatan" TEXT NULL,
    "foto_path" TEXT NULL,
    "odometer_photo" TEXT NULL,
    "status" TEXT NULL,
    "created_by" INTEGER NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."preuse_general_inspections" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_preuse_general_inspections" ON "legacy_terasmyi_dummy_k3"."preuse_general_inspections";
CREATE POLICY "rls_preuse_general_inspections" ON "legacy_terasmyi_dummy_k3"."preuse_general_inspections"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."proyek" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_proyek" INTEGER NULL,
    "client_id" INTEGER NULL,
    "nama_proyek" TEXT NULL,
    "no_proyek" TEXT NULL,
    "lokasi_deskripsi" TEXT NULL,
    "latitude" NUMERIC(10,8) NULL,
    "longitude" NUMERIC(11,8) NULL,
    "default_zoom" SMALLINT NULL,
    "lokasi" TEXT NULL,
    "facility_path" TEXT NULL,
    "tanggal_mulai" DATE NULL,
    "tanggal_selesai" DATE NULL,
    "status" TEXT NULL,
    "health_status" TEXT NULL,
    "progress_pct" INTEGER NULL,
    "plan_pct" SMALLINT NULL,
    "dependency_hours" TEXT NULL,
    "kategori_proyek" TEXT NULL,
    "spesialisasi" TEXT NULL,
    "cert_required" TEXT NULL,
    "jenis_proyek" TEXT NULL,
    "budget_proyek" BIGINT NULL,
    "is_active" SMALLINT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL,
    "durasi_proyek" INTEGER NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."proyek" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_proyek" ON "legacy_terasmyi_dummy_k3"."proyek";
CREATE POLICY "rls_proyek" ON "legacy_terasmyi_dummy_k3"."proyek"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."proyek_aktivitas" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_proyek" INTEGER NULL,
    "id_aktivitas" INTEGER NULL,
    "is_active" SMALLINT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."proyek_aktivitas" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_proyek_aktivitas" ON "legacy_terasmyi_dummy_k3"."proyek_aktivitas";
CREATE POLICY "rls_proyek_aktivitas" ON "legacy_terasmyi_dummy_k3"."proyek_aktivitas"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."risk_register_logs" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "source_method" TEXT NULL,
    "source_id" INTEGER NULL,
    "rr_number" TEXT NULL,
    "channel" TEXT NULL,
    "actor_name" TEXT NULL,
    "message" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."risk_register_logs" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_risk_register_logs" ON "legacy_terasmyi_dummy_k3"."risk_register_logs";
CREATE POLICY "rls_risk_register_logs" ON "legacy_terasmyi_dummy_k3"."risk_register_logs"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."risk_register_meta" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "rr_number" TEXT NULL,
    "source_method" TEXT NULL,
    "source_id" INTEGER NULL,
    "legacy_doc_no" TEXT NULL,
    "id_proyek" INTEGER NULL,
    "id_location" INTEGER NULL,
    "specific_location" TEXT NULL,
    "responsible_dept" TEXT NULL,
    "ppe_required" TEXT NULL,
    "team_json" TEXT NULL,
    "hazard_checklist_json" TEXT NULL,
    "external_handling_json" TEXT NULL,
    "matrix_extra_json" TEXT NULL,
    "approval_sm_status" TEXT NULL,
    "approval_sm_by" TEXT NULL,
    "approval_sm_date" TIMESTAMPTZ NULL,
    "approval_sm_target" TEXT NULL,
    "approval_hse_status" TEXT NULL,
    "approval_hse_by" TEXT NULL,
    "approval_hse_date" TIMESTAMPTZ NULL,
    "approval_hse_target" TEXT NULL,
    "current_revision" INTEGER NULL,
    "notify_persons_json" TEXT NULL,
    "notify_log_json" TEXT NULL,
    "attachments_json" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."risk_register_meta" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_risk_register_meta" ON "legacy_terasmyi_dummy_k3"."risk_register_meta";
CREATE POLICY "rls_risk_register_meta" ON "legacy_terasmyi_dummy_k3"."risk_register_meta"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."risk_register_revisions" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "source_method" TEXT NULL,
    "source_id" INTEGER NULL,
    "rr_number" TEXT NULL,
    "revision_no" INTEGER NULL,
    "change_summary" TEXT NULL,
    "revised_by" TEXT NULL,
    "status_at_rev" TEXT NULL,
    "snapshot_json" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."risk_register_revisions" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_risk_register_revisions" ON "legacy_terasmyi_dummy_k3"."risk_register_revisions";
CREATE POLICY "rls_risk_register_revisions" ON "legacy_terasmyi_dummy_k3"."risk_register_revisions"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."roles" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_role" INTEGER NULL,
    "role_name" TEXT NULL,
    "approval_level" INTEGER NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."roles" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_roles" ON "legacy_terasmyi_dummy_k3"."roles";
CREATE POLICY "rls_roles" ON "legacy_terasmyi_dummy_k3"."roles"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."safety_moment_bookmarks" (
    "_zh_tenant_id" UUID NOT NULL,
    "post_id" INTEGER NULL,
    "user_id" INTEGER NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."safety_moment_bookmarks" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_safety_moment_bookmarks" ON "legacy_terasmyi_dummy_k3"."safety_moment_bookmarks";
CREATE POLICY "rls_safety_moment_bookmarks" ON "legacy_terasmyi_dummy_k3"."safety_moment_bookmarks"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."safety_moment_likes" (
    "_zh_tenant_id" UUID NOT NULL,
    "post_id" INTEGER NULL,
    "user_id" INTEGER NULL,
    "reaction_type" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."safety_moment_likes" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_safety_moment_likes" ON "legacy_terasmyi_dummy_k3"."safety_moment_likes";
CREATE POLICY "rls_safety_moment_likes" ON "legacy_terasmyi_dummy_k3"."safety_moment_likes"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."safety_moment_media" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "post_id" INTEGER NULL,
    "file_path" TEXT NULL,
    "original_name" TEXT NULL,
    "mime_type" TEXT NULL,
    "sort_order" SMALLINT NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."safety_moment_media" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_safety_moment_media" ON "legacy_terasmyi_dummy_k3"."safety_moment_media";
CREATE POLICY "rls_safety_moment_media" ON "legacy_terasmyi_dummy_k3"."safety_moment_media"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."safety_moment_notifications" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "recipient_user_id" INTEGER NULL,
    "recipient_name" TEXT NULL,
    "actor_user_id" INTEGER NULL,
    "actor_name" TEXT NULL,
    "actor_photo" TEXT NULL,
    "notif_type" TEXT NULL,
    "post_id" INTEGER NULL,
    "snippet" TEXT NULL,
    "is_read" SMALLINT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."safety_moment_notifications" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_safety_moment_notifications" ON "legacy_terasmyi_dummy_k3"."safety_moment_notifications";
CREATE POLICY "rls_safety_moment_notifications" ON "legacy_terasmyi_dummy_k3"."safety_moment_notifications"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."safety_moment_policy_consents" (
    "_zh_tenant_id" UUID NOT NULL,
    "user_id" INTEGER NULL,
    "policy_version" TEXT NULL,
    "agreed_at" TIMESTAMPTZ NULL,
    "ip_address" TEXT NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."safety_moment_policy_consents" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_safety_moment_policy_consents" ON "legacy_terasmyi_dummy_k3"."safety_moment_policy_consents";
CREATE POLICY "rls_safety_moment_policy_consents" ON "legacy_terasmyi_dummy_k3"."safety_moment_policy_consents"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."safety_moment_poll_votes" (
    "_zh_tenant_id" UUID NOT NULL,
    "post_id" INTEGER NULL,
    "user_id" INTEGER NULL,
    "option_idx" SMALLINT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."safety_moment_poll_votes" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_safety_moment_poll_votes" ON "legacy_terasmyi_dummy_k3"."safety_moment_poll_votes";
CREATE POLICY "rls_safety_moment_poll_votes" ON "legacy_terasmyi_dummy_k3"."safety_moment_poll_votes"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."safety_moment_posts" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "parent_id" INTEGER NULL,
    "root_id" INTEGER NULL,
    "repost_of_id" INTEGER NULL,
    "user_id" INTEGER NULL,
    "author_name" TEXT NULL,
    "author_role" TEXT NULL,
    "author_photo" TEXT NULL,
    "id_proyek" INTEGER NULL,
    "project_name" TEXT NULL,
    "location_text" TEXT NULL,
    "lat_coord" NUMERIC(10,7) NULL,
    "lng_coord" NUMERIC(10,7) NULL,
    "category" TEXT NULL,
    "content" TEXT NULL,
    "hashtags" TEXT NULL,
    "visibility" TEXT NULL,
    "comments_mode" TEXT NULL,
    "collaborators_json" TEXT NULL,
    "tagged_users_json" TEXT NULL,
    "rich_card_json" TEXT NULL,
    "is_pinned" SMALLINT NULL,
    "is_edited" SMALLINT NULL,
    "likes_count" INTEGER NULL,
    "replies_count" INTEGER NULL,
    "reposts_count" INTEGER NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."safety_moment_posts" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_safety_moment_posts" ON "legacy_terasmyi_dummy_k3"."safety_moment_posts";
CREATE POLICY "rls_safety_moment_posts" ON "legacy_terasmyi_dummy_k3"."safety_moment_posts"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."safety_moment_reports" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "post_id" INTEGER NULL,
    "reporter_user_id" INTEGER NULL,
    "reporter_name" TEXT NULL,
    "reason" TEXT NULL,
    "details" TEXT NULL,
    "status" TEXT NULL,
    "reviewed_by" TEXT NULL,
    "reviewed_at" TIMESTAMPTZ NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."safety_moment_reports" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_safety_moment_reports" ON "legacy_terasmyi_dummy_k3"."safety_moment_reports";
CREATE POLICY "rls_safety_moment_reports" ON "legacy_terasmyi_dummy_k3"."safety_moment_reports"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."smoke_detector_inspections" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "inspection_code" TEXT NULL,
    "inspection_date" DATE NULL,
    "project_location" TEXT NULL,
    "area_zone" TEXT NULL,
    "inspector_id" INTEGER NULL,
    "inspector_name" TEXT NULL,
    "detector_id" TEXT NULL,
    "fisik_cover" INTEGER NULL,
    "kebersihan_sensor" INTEGER NULL,
    "lampu_indikator" INTEGER NULL,
    "tes_suara_alarm" INTEGER NULL,
    "koneksi_panel" INTEGER NULL,
    "baterai_cadangan" INTEGER NULL,
    "catatan" TEXT NULL,
    "foto_path" TEXT NULL,
    "total_score" INTEGER NULL,
    "max_score" INTEGER NULL,
    "percentage" NUMERIC(5,2) NULL,
    "grade" TEXT NULL,
    "status" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."smoke_detector_inspections" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_smoke_detector_inspections" ON "legacy_terasmyi_dummy_k3"."smoke_detector_inspections";
CREATE POLICY "rls_smoke_detector_inspections" ON "legacy_terasmyi_dummy_k3"."smoke_detector_inspections"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."st_crane_models" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "type" TEXT NULL,
    "manufacturer" TEXT NULL,
    "model" TEXT NULL,
    "max_capacity_ton" NUMERIC(8,2) NULL,
    "boom_length_max_m" NUMERIC(6,2) NULL,
    "counterweight_kg" NUMERIC(10,2) NULL,
    "year" INTEGER NULL,
    "standard" TEXT NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."st_crane_models" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_st_crane_models" ON "legacy_terasmyi_dummy_k3"."st_crane_models";
CREATE POLICY "rls_st_crane_models" ON "legacy_terasmyi_dummy_k3"."st_crane_models"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."st_inspections" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "lifting_plan_id" INTEGER NULL,
    "equipment_id" INTEGER NULL,
    "inspection_date" DATE NULL,
    "inspector_name" TEXT NULL,
    "result" TEXT NULL,
    "notes" TEXT NULL,
    "next_inspection_date" DATE NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."st_inspections" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_st_inspections" ON "legacy_terasmyi_dummy_k3"."st_inspections";
CREATE POLICY "rls_st_inspections" ON "legacy_terasmyi_dummy_k3"."st_inspections"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."st_lifting_inspections" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "lifting_plan_id" INTEGER NULL,
    "equipment_type" TEXT NULL,
    "size" TEXT NULL,
    "capacity" NUMERIC(10,2) NULL,
    "nomor" TEXT NULL,
    "hasil_inspeksi" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "safety_factor" TEXT NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."st_lifting_inspections" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_st_lifting_inspections" ON "legacy_terasmyi_dummy_k3"."st_lifting_inspections";
CREATE POLICY "rls_st_lifting_inspections" ON "legacy_terasmyi_dummy_k3"."st_lifting_inspections"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."st_lifting_plans" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "project_name" TEXT NULL,
    "location" TEXT NULL,
    "date" DATE NULL,
    "crane_id" INTEGER NULL,
    "radius_m" NUMERIC(6,2) NULL,
    "boom_length_m" NUMERIC(6,2) NULL,
    "load_weight_kg" NUMERIC(12,2) NULL,
    "rigging_weight_kg" NUMERIC(12,2) NULL,
    "total_weight_kg" NUMERIC(12,2) NULL,
    "capacity_kg" NUMERIC(12,2) NULL,
    "percentage_capacity" NUMERIC(5,2) NULL,
    "load_test_duration_min" INTEGER NULL,
    "weather_condition" TEXT NULL,
    "status" TEXT NULL,
    "created_by" INTEGER NULL,
    "approved_by" INTEGER NULL,
    "created_at" TIMESTAMPTZ NULL,
    "status_approval" TEXT NULL,
    "approved_by_hse" INTEGER NULL,
    "hse_notes" TEXT NULL,
    "approved_at_hse" TIMESTAMPTZ NULL,
    "approved_by_pengawas" INTEGER NULL,
    "pengawas_notes" TEXT NULL,
    "approved_at_pengawas" TIMESTAMPTZ NULL,
    "approved_by_manager" INTEGER NULL,
    "manager_notes" TEXT NULL,
    "approved_at_manager" TIMESTAMPTZ NULL,
    "id_proyek" INTEGER NULL,
    "area_pengangkatan" TEXT NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."st_lifting_plans" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_st_lifting_plans" ON "legacy_terasmyi_dummy_k3"."st_lifting_plans";
CREATE POLICY "rls_st_lifting_plans" ON "legacy_terasmyi_dummy_k3"."st_lifting_plans"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."st_load_charts" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "crane_id" INTEGER NULL,
    "radius_m" NUMERIC(6,2) NULL,
    "capacity_ton" NUMERIC(8,2) NULL,
    "boom_length_m" NUMERIC(6,2) NULL,
    "angle_deg" NUMERIC(5,2) NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."st_load_charts" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_st_load_charts" ON "legacy_terasmyi_dummy_k3"."st_load_charts";
CREATE POLICY "rls_st_load_charts" ON "legacy_terasmyi_dummy_k3"."st_load_charts"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."st_rigging_details" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "lifting_plan_id" INTEGER NULL,
    "equipment_id" INTEGER NULL,
    "quantity" INTEGER NULL,
    "angle_deg" NUMERIC(5,2) NULL,
    "tension_kg" NUMERIC(10,2) NULL,
    "position" TEXT NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."st_rigging_details" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_st_rigging_details" ON "legacy_terasmyi_dummy_k3"."st_rigging_details";
CREATE POLICY "rls_st_rigging_details" ON "legacy_terasmyi_dummy_k3"."st_rigging_details"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."st_rigging_equipment" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "type" TEXT NULL,
    "size" TEXT NULL,
    "capacity_ton" NUMERIC(8,2) NULL,
    "weight_kg" NUMERIC(8,2) NULL,
    "length_m" NUMERIC(6,2) NULL,
    "safety_factor" NUMERIC(4,2) NULL,
    "standard" TEXT NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."st_rigging_equipment" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_st_rigging_equipment" ON "legacy_terasmyi_dummy_k3"."st_rigging_equipment";
CREATE POLICY "rls_st_rigging_equipment" ON "legacy_terasmyi_dummy_k3"."st_rigging_equipment"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."st_safety_checks" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "lifting_plan_id" INTEGER NULL,
    "check_item" TEXT NULL,
    "is_compliant" SMALLINT NULL,
    "comments" TEXT NULL,
    "checked_by" INTEGER NULL,
    "checked_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."st_safety_checks" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_st_safety_checks" ON "legacy_terasmyi_dummy_k3"."st_safety_checks";
CREATE POLICY "rls_st_safety_checks" ON "legacy_terasmyi_dummy_k3"."st_safety_checks"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."st_standards_library" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "standard_code" TEXT NULL,
    "title" TEXT NULL,
    "organization" TEXT NULL,
    "year" SMALLINT NULL,
    "description" TEXT NULL,
    "reference_url" TEXT NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."st_standards_library" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_st_standards_library" ON "legacy_terasmyi_dummy_k3"."st_standards_library";
CREATE POLICY "rls_st_standards_library" ON "legacy_terasmyi_dummy_k3"."st_standards_library"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."training_employee_matrix" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_proyek" INTEGER NULL,
    "id_karyawan" INTEGER NULL,
    "training_name" TEXT NULL,
    "is_required" SMALLINT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."training_employee_matrix" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_training_employee_matrix" ON "legacy_terasmyi_dummy_k3"."training_employee_matrix";
CREATE POLICY "rls_training_employee_matrix" ON "legacy_terasmyi_dummy_k3"."training_employee_matrix"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."training_matrix" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_proyek" INTEGER NULL,
    "position" TEXT NULL,
    "training_name" TEXT NULL,
    "is_required" SMALLINT NULL,
    "notes" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."training_matrix" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_training_matrix" ON "legacy_terasmyi_dummy_k3"."training_matrix";
CREATE POLICY "rls_training_matrix" ON "legacy_terasmyi_dummy_k3"."training_matrix"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."training_schedule_participants" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "schedule_id" INTEGER NULL,
    "id_karyawan" INTEGER NULL,
    "employee_id" TEXT NULL,
    "attendance_status" TEXT NULL,
    "certificate_no" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."training_schedule_participants" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_training_schedule_participants" ON "legacy_terasmyi_dummy_k3"."training_schedule_participants";
CREATE POLICY "rls_training_schedule_participants" ON "legacy_terasmyi_dummy_k3"."training_schedule_participants"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."training_schedules" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "training_name" TEXT NULL,
    "id_proyek" INTEGER NULL,
    "schedule_date" DATE NULL,
    "location" TEXT NULL,
    "provider_name" TEXT NULL,
    "trainer_name" TEXT NULL,
    "duration_hours" NUMERIC(5,1) NULL,
    "max_participants" INTEGER NULL,
    "status" TEXT NULL,
    "notes" TEXT NULL,
    "created_by" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."training_schedules" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_training_schedules" ON "legacy_terasmyi_dummy_k3"."training_schedules";
CREATE POLICY "rls_training_schedules" ON "legacy_terasmyi_dummy_k3"."training_schedules"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."trainings" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_proyek" INTEGER NULL,
    "training_code" TEXT NULL,
    "training_name" TEXT NULL,
    "category" TEXT NULL,
    "industry_sector" TEXT NULL,
    "provider_type" TEXT NULL,
    "description" TEXT NULL,
    "validity_period" INTEGER NULL,
    "duration_hours" NUMERIC(5,1) NULL,
    "requires_license" SMALLINT NULL,
    "license_type" TEXT NULL,
    "ptw_work_type" TEXT NULL,
    "is_mandatory" SMALLINT NULL,
    "is_active" SMALLINT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."trainings" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_trainings" ON "legacy_terasmyi_dummy_k3"."trainings";
CREATE POLICY "rls_trainings" ON "legacy_terasmyi_dummy_k3"."trainings"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."user_settings" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_user" INTEGER NULL,
    "theme" TEXT NULL,
    "language" TEXT NULL,
    "notifications_enabled" SMALLINT NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."user_settings" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_user_settings" ON "legacy_terasmyi_dummy_k3"."user_settings";
CREATE POLICY "rls_user_settings" ON "legacy_terasmyi_dummy_k3"."user_settings"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."user_table_prefs" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "user_id" INTEGER NULL,
    "pref_key" TEXT NULL,
    "pref_value" TEXT NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."user_table_prefs" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_user_table_prefs" ON "legacy_terasmyi_dummy_k3"."user_table_prefs";
CREATE POLICY "rls_user_table_prefs" ON "legacy_terasmyi_dummy_k3"."user_table_prefs"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."users" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_user" INTEGER NULL,
    "id_karyawan" INTEGER NULL,
    "id_proyek" INTEGER NULL,
    "username" TEXT NULL,
    "email" TEXT NULL,
    "email_verified" SMALLINT NULL,
    "verification_code" TEXT NULL,
    "verification_expires" TIMESTAMPTZ NULL,
    "last_verification_sent" TIMESTAMPTZ NULL,
    "password" TEXT NULL,
    "pin_hash" TEXT NULL,
    "salt" TEXT NULL,
    "foto_profil" TEXT NULL,
    "role" TEXT NULL,
    "status" TEXT NULL,
    "last_login" TIMESTAMPTZ NULL,
    "reset_token" TEXT NULL,
    "reset_expires" TIMESTAMPTZ NULL,
    "login_attempts" INTEGER NULL,
    "last_attempt" TIMESTAMPTZ NULL,
    "locked_until" TIMESTAMPTZ NULL,
    "password_changed_at" TIMESTAMPTZ NULL,
    "two_factor_secret" TEXT NULL,
    "two_factor_enabled" SMALLINT NULL,
    "ip_address" TEXT NULL,
    "user_agent" TEXT NULL,
    "last_activity" TIMESTAMPTZ NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL,
    "remember_token" TEXT NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."users" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_users" ON "legacy_terasmyi_dummy_k3"."users";
CREATE POLICY "rls_users" ON "legacy_terasmyi_dummy_k3"."users"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."vehicle_inventory" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "unit_code" TEXT NULL,
    "plat_nomor" TEXT NULL,
    "vehicle_type" TEXT NULL,
    "project_location" TEXT NULL,
    "status" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."vehicle_inventory" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_vehicle_inventory" ON "legacy_terasmyi_dummy_k3"."vehicle_inventory";
CREATE POLICY "rls_vehicle_inventory" ON "legacy_terasmyi_dummy_k3"."vehicle_inventory"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."weekly_hse_activity_logs" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "inspection_id" INTEGER NULL,
    "user_id" INTEGER NULL,
    "user_name" TEXT NULL,
    "action" TEXT NULL,
    "description" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."weekly_hse_activity_logs" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_weekly_hse_activity_logs" ON "legacy_terasmyi_dummy_k3"."weekly_hse_activity_logs";
CREATE POLICY "rls_weekly_hse_activity_logs" ON "legacy_terasmyi_dummy_k3"."weekly_hse_activity_logs"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."weekly_hse_checklist_items" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "inspection_id" INTEGER NULL,
    "kategori" TEXT NULL,
    "nomor" INTEGER NULL,
    "item_text" TEXT NULL,
    "hasil" TEXT NULL,
    "catatan" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."weekly_hse_checklist_items" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_weekly_hse_checklist_items" ON "legacy_terasmyi_dummy_k3"."weekly_hse_checklist_items";
CREATE POLICY "rls_weekly_hse_checklist_items" ON "legacy_terasmyi_dummy_k3"."weekly_hse_checklist_items"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."weekly_hse_findings" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "inspection_id" INTEGER NULL,
    "deskripsi_temuan" TEXT NULL,
    "tingkat_risiko" TEXT NULL,
    "tindakan_korektif" TEXT NULL,
    "penanggung_jawab" TEXT NULL,
    "target_penyelesaian" DATE NULL,
    "status_tindakan" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."weekly_hse_findings" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_weekly_hse_findings" ON "legacy_terasmyi_dummy_k3"."weekly_hse_findings";
CREATE POLICY "rls_weekly_hse_findings" ON "legacy_terasmyi_dummy_k3"."weekly_hse_findings"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."weekly_hse_inspections" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "no_inspeksi" TEXT NULL,
    "id_proyek" TEXT NULL,
    "nama_proyek" TEXT NULL,
    "tipe_inspeksi" TEXT NULL,
    "tanggal_inspeksi" TIMESTAMPTZ NULL,
    "inspektor_id" INTEGER NULL,
    "inspektor_nama" TEXT NULL,
    "lokasi_area" TEXT NULL,
    "lokasi_spesifik" TEXT NULL,
    "shift" TEXT NULL,
    "cuaca" TEXT NULL,
    "tujuan_inspeksi" TEXT NULL,
    "total_items" INTEGER NULL,
    "total_sesuai" INTEGER NULL,
    "total_tidak_sesuai" INTEGER NULL,
    "total_na" INTEGER NULL,
    "compliance_rate" NUMERIC(5,2) NULL,
    "status" TEXT NULL,
    "approved_by" TEXT NULL,
    "approved_at" TIMESTAMPTZ NULL,
    "rejection_reason" TEXT NULL,
    "closed_at" TIMESTAMPTZ NULL,
    "created_by" INTEGER NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."weekly_hse_inspections" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_weekly_hse_inspections" ON "legacy_terasmyi_dummy_k3"."weekly_hse_inspections";
CREATE POLICY "rls_weekly_hse_inspections" ON "legacy_terasmyi_dummy_k3"."weekly_hse_inspections"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."weekly_hse_photos" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "inspection_id" INTEGER NULL,
    "file_path" TEXT NULL,
    "file_name" TEXT NULL,
    "file_size" INTEGER NULL,
    "caption" TEXT NULL,
    "uploaded_by" INTEGER NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."weekly_hse_photos" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_weekly_hse_photos" ON "legacy_terasmyi_dummy_k3"."weekly_hse_photos";
CREATE POLICY "rls_weekly_hse_photos" ON "legacy_terasmyi_dummy_k3"."weekly_hse_photos"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_k3";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_k3"."weekly_hse_team_members" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "inspection_id" INTEGER NULL,
    "karyawan_id" INTEGER NULL,
    "nama" TEXT NULL,
    "jabatan" TEXT NULL,
    "peran" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_k3"."weekly_hse_team_members" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_weekly_hse_team_members" ON "legacy_terasmyi_dummy_k3"."weekly_hse_team_members";
CREATE POLICY "rls_weekly_hse_team_members" ON "legacy_terasmyi_dummy_k3"."weekly_hse_team_members"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_logistic";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_logistic"."log_containers" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "project_id" INTEGER NULL,
    "owner" TEXT NULL,
    "location" TEXT NULL,
    "scope" TEXT NULL,
    "cntr_id" TEXT NULL,
    "cntr_number" TEXT NULL,
    "size" TEXT NULL,
    "status" TEXT NULL,
    "remarks" TEXT NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_logistic"."log_containers" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_log_containers" ON "legacy_terasmyi_dummy_logistic"."log_containers";
CREATE POLICY "rls_log_containers" ON "legacy_terasmyi_dummy_logistic"."log_containers"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_logistic";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_logistic"."log_equipment_assets" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "project_id" INTEGER NULL,
    "asset_code" TEXT NULL,
    "qr_token" TEXT NULL,
    "description" TEXT NULL,
    "serial_number" TEXT NULL,
    "unit" TEXT NULL,
    "qty" INTEGER NULL,
    "condition_status" TEXT NULL,
    "origin_status" TEXT NULL,
    "current_location" TEXT NULL,
    "last_service_date" DATE NULL,
    "photo_path" TEXT NULL,
    "remarks" TEXT NULL,
    "is_active" SMALLINT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_logistic"."log_equipment_assets" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_log_equipment_assets" ON "legacy_terasmyi_dummy_logistic"."log_equipment_assets";
CREATE POLICY "rls_log_equipment_assets" ON "legacy_terasmyi_dummy_logistic"."log_equipment_assets"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_logistic";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_logistic"."log_equipment_inspections" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" BIGINT NULL,
    "equipment_id" INTEGER NULL,
    "inspect_date" DATE NULL,
    "check_fan_belt" TEXT NULL,
    "check_electro_motor" TEXT NULL,
    "check_hose" TEXT NULL,
    "check_rubber_plate" TEXT NULL,
    "check_joint_coupling" TEXT NULL,
    "check_seal_coupling" TEXT NULL,
    "check_lubrication" TEXT NULL,
    "check_rubber_nozzle" TEXT NULL,
    "notes" TEXT NULL,
    "inspector_name" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_logistic"."log_equipment_inspections" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_log_equipment_inspections" ON "legacy_terasmyi_dummy_logistic"."log_equipment_inspections";
CREATE POLICY "rls_log_equipment_inspections" ON "legacy_terasmyi_dummy_logistic"."log_equipment_inspections"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_logistic";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_logistic"."log_field_stock_checks" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" BIGINT NULL,
    "project_id" INTEGER NULL,
    "zone_type" TEXT NULL,
    "check_date" DATE NULL,
    "item_id" INTEGER NULL,
    "system_qty" NUMERIC(12,2) NULL,
    "actual_qty" NUMERIC(12,2) NULL,
    "variance_qty" NUMERIC(12,2) NULL,
    "sync_tx_id" BIGINT NULL,
    "checked_by" TEXT NULL,
    "notes" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_logistic"."log_field_stock_checks" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_log_field_stock_checks" ON "legacy_terasmyi_dummy_logistic"."log_field_stock_checks";
CREATE POLICY "rls_log_field_stock_checks" ON "legacy_terasmyi_dummy_logistic"."log_field_stock_checks"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_logistic";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_logistic"."log_issue_slips" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" BIGINT NULL,
    "project_id" INTEGER NULL,
    "slip_no" TEXT NULL,
    "issue_date" DATE NULL,
    "receiver_badge" TEXT NULL,
    "receiver_name" TEXT NULL,
    "area_usage" TEXT NULL,
    "item_count" INTEGER NULL,
    "signature_data" TEXT NULL,
    "issued_by" TEXT NULL,
    "notes" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_logistic"."log_issue_slips" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_log_issue_slips" ON "legacy_terasmyi_dummy_logistic"."log_issue_slips";
CREATE POLICY "rls_log_issue_slips" ON "legacy_terasmyi_dummy_logistic"."log_issue_slips"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_logistic";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_logistic"."log_item_categories" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "code" TEXT NULL,
    "name" TEXT NULL,
    "description" TEXT NULL,
    "is_ppe" SMALLINT NULL,
    "is_client_material" SMALLINT NULL,
    "sort_order" INTEGER NULL
);
ALTER TABLE "legacy_terasmyi_dummy_logistic"."log_item_categories" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_log_item_categories" ON "legacy_terasmyi_dummy_logistic"."log_item_categories";
CREATE POLICY "rls_log_item_categories" ON "legacy_terasmyi_dummy_logistic"."log_item_categories"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_logistic";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_logistic"."log_items" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "project_id" INTEGER NULL,
    "category_id" INTEGER NULL,
    "item_code" TEXT NULL,
    "description" TEXT NULL,
    "unit" TEXT NULL,
    "ownership_type" TEXT NULL,
    "default_zone" TEXT NULL,
    "opening_stock" NUMERIC(12,2) NULL,
    "min_stock" NUMERIC(12,2) NULL,
    "reorder_status" TEXT NULL,
    "notes" TEXT NULL,
    "is_active" SMALLINT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_logistic"."log_items" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_log_items" ON "legacy_terasmyi_dummy_logistic"."log_items";
CREATE POLICY "rls_log_items" ON "legacy_terasmyi_dummy_logistic"."log_items"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_logistic";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_logistic"."log_maintenance_schedules" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "project_id" INTEGER NULL,
    "asset_type" TEXT NULL,
    "target_ref_id" INTEGER NULL,
    "target_label" TEXT NULL,
    "component_name" TEXT NULL,
    "check_daily" SMALLINT NULL,
    "check_weekly" SMALLINT NULL,
    "check_monthly" SMALLINT NULL,
    "replace_interval_km" INTEGER NULL,
    "replace_interval_days" INTEGER NULL,
    "last_done_date" DATE NULL,
    "last_done_km" INTEGER NULL,
    "next_due_date" DATE NULL,
    "next_due_km" INTEGER NULL,
    "notes" TEXT NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_logistic"."log_maintenance_schedules" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_log_maintenance_schedules" ON "legacy_terasmyi_dummy_logistic"."log_maintenance_schedules";
CREATE POLICY "rls_log_maintenance_schedules" ON "legacy_terasmyi_dummy_logistic"."log_maintenance_schedules"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_logistic";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_logistic"."log_monthly_report_signoffs" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "project_id" INTEGER NULL,
    "period_month" TEXT NULL,
    "section_key" TEXT NULL,
    "prepared_by" TEXT NULL,
    "prepared_at" TIMESTAMPTZ NULL,
    "checked_by_matcon" TEXT NULL,
    "checked_matcon_at" TIMESTAMPTZ NULL,
    "checked_by_hse" TEXT NULL,
    "checked_hse_at" TIMESTAMPTZ NULL,
    "checked_by_mech" TEXT NULL,
    "checked_mech_at" TIMESTAMPTZ NULL,
    "approved_by_sm" TEXT NULL,
    "approved_sm_at" TIMESTAMPTZ NULL,
    "approved_by_client" TEXT NULL,
    "approved_client_at" TIMESTAMPTZ NULL,
    "status" TEXT NULL,
    "notes" TEXT NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_logistic"."log_monthly_report_signoffs" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_log_monthly_report_signoffs" ON "legacy_terasmyi_dummy_logistic"."log_monthly_report_signoffs";
CREATE POLICY "rls_log_monthly_report_signoffs" ON "legacy_terasmyi_dummy_logistic"."log_monthly_report_signoffs"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_logistic";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_logistic"."log_ppbj_requests" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" BIGINT NULL,
    "project_id" INTEGER NULL,
    "ppbj_no" TEXT NULL,
    "request_date" DATE NULL,
    "needed_date" DATE NULL,
    "division_code" TEXT NULL,
    "item_id" INTEGER NULL,
    "item_description" TEXT NULL,
    "unit" TEXT NULL,
    "qty_requested" NUMERIC(12,2) NULL,
    "qty_received" NUMERIC(12,2) NULL,
    "priority" TEXT NULL,
    "work_area" TEXT NULL,
    "requester_name" TEXT NULL,
    "requester_badge" TEXT NULL,
    "vendor_name" TEXT NULL,
    "po_number" TEXT NULL,
    "status" TEXT NULL,
    "approved_by" TEXT NULL,
    "approved_at" TIMESTAMPTZ NULL,
    "remarks" TEXT NULL,
    "created_by" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_logistic"."log_ppbj_requests" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_log_ppbj_requests" ON "legacy_terasmyi_dummy_logistic"."log_ppbj_requests";
CREATE POLICY "rls_log_ppbj_requests" ON "legacy_terasmyi_dummy_logistic"."log_ppbj_requests"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_logistic";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_logistic"."log_projects" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "hris_proyek_id" INTEGER NULL,
    "project_code" TEXT NULL,
    "project_name" TEXT NULL,
    "client_name" TEXT NULL,
    "contract_no" TEXT NULL,
    "location" TEXT NULL,
    "cut_off_day" SMALLINT NULL,
    "is_active" SMALLINT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_logistic"."log_projects" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_log_projects" ON "legacy_terasmyi_dummy_logistic"."log_projects";
CREATE POLICY "rls_log_projects" ON "legacy_terasmyi_dummy_logistic"."log_projects"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_logistic";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_logistic"."log_stock_transactions" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" BIGINT NULL,
    "project_id" INTEGER NULL,
    "warehouse_id" INTEGER NULL,
    "item_id" INTEGER NULL,
    "tx_date" DATE NULL,
    "tx_type" TEXT NULL,
    "qty" NUMERIC(12,2) NULL,
    "reference_no" TEXT NULL,
    "issued_to_badge" TEXT NULL,
    "issued_to_name" TEXT NULL,
    "area_usage" TEXT NULL,
    "remarks" TEXT NULL,
    "created_by" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_logistic"."log_stock_transactions" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_log_stock_transactions" ON "legacy_terasmyi_dummy_logistic"."log_stock_transactions";
CREATE POLICY "rls_log_stock_transactions" ON "legacy_terasmyi_dummy_logistic"."log_stock_transactions"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_logistic";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_logistic"."log_vehicle_inspections" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" BIGINT NULL,
    "vehicle_id" INTEGER NULL,
    "inspect_date" DATE NULL,
    "check_oli_mesin" TEXT NULL,
    "check_oli_hidrolik" TEXT NULL,
    "check_rem" TEXT NULL,
    "check_ban" TEXT NULL,
    "check_radiator" TEXT NULL,
    "check_battery" TEXT NULL,
    "km_reading" INTEGER NULL,
    "hour_reading" INTEGER NULL,
    "notes" TEXT NULL,
    "inspector_name" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_logistic"."log_vehicle_inspections" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_log_vehicle_inspections" ON "legacy_terasmyi_dummy_logistic"."log_vehicle_inspections";
CREATE POLICY "rls_log_vehicle_inspections" ON "legacy_terasmyi_dummy_logistic"."log_vehicle_inspections"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_logistic";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_logistic"."log_vehicles" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "project_id" INTEGER NULL,
    "jenis" TEXT NULL,
    "model" TEXT NULL,
    "merk" TEXT NULL,
    "type" TEXT NULL,
    "tahun" SMALLINT NULL,
    "no_pol" TEXT NULL,
    "no_rangka" TEXT NULL,
    "no_mesin" TEXT NULL,
    "warna" TEXT NULL,
    "atas_nama" TEXT NULL,
    "stnk_expiry" DATE NULL,
    "kir_expiry" DATE NULL,
    "cond_body" TEXT NULL,
    "cond_engine" TEXT NULL,
    "cond_chassis" TEXT NULL,
    "last_km" INTEGER NULL,
    "last_hours" INTEGER NULL,
    "keterangan" TEXT NULL,
    "is_active" SMALLINT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_logistic"."log_vehicles" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_log_vehicles" ON "legacy_terasmyi_dummy_logistic"."log_vehicles";
CREATE POLICY "rls_log_vehicles" ON "legacy_terasmyi_dummy_logistic"."log_vehicles"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_logistic";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_logistic"."log_warehouse_audit_photos" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "audit_id" INTEGER NULL,
    "project_id" INTEGER NULL,
    "period_month" TEXT NULL,
    "caption" TEXT NULL,
    "photo_path" TEXT NULL,
    "sort_order" SMALLINT NULL,
    "uploaded_by" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_logistic"."log_warehouse_audit_photos" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_log_warehouse_audit_photos" ON "legacy_terasmyi_dummy_logistic"."log_warehouse_audit_photos";
CREATE POLICY "rls_log_warehouse_audit_photos" ON "legacy_terasmyi_dummy_logistic"."log_warehouse_audit_photos"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_logistic";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_logistic"."log_warehouse_audits" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "project_id" INTEGER NULL,
    "warehouse_id" INTEGER NULL,
    "period_month" TEXT NULL,
    "week_no" SMALLINT NULL,
    "audit_date" DATE NULL,
    "chk_atap" TEXT NULL,
    "chk_dinding" TEXT NULL,
    "chk_lantai" TEXT NULL,
    "chk_penerangan" TEXT NULL,
    "chk_kondisi" TEXT NULL,
    "chk_kebersihan" TEXT NULL,
    "chk_rambu_k3l" TEXT NULL,
    "chk_fifo" TEXT NULL,
    "narrative_report" TEXT NULL,
    "auditor_name" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_logistic"."log_warehouse_audits" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_log_warehouse_audits" ON "legacy_terasmyi_dummy_logistic"."log_warehouse_audits";
CREATE POLICY "rls_log_warehouse_audits" ON "legacy_terasmyi_dummy_logistic"."log_warehouse_audits"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_logistic";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_logistic"."log_warehouses" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "project_id" INTEGER NULL,
    "code" TEXT NULL,
    "name" TEXT NULL,
    "zone_type" TEXT NULL,
    "pic_name" TEXT NULL,
    "is_active" SMALLINT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_logistic"."log_warehouses" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_log_warehouses" ON "legacy_terasmyi_dummy_logistic"."log_warehouses";
CREATE POLICY "rls_log_warehouses" ON "legacy_terasmyi_dummy_logistic"."log_warehouses"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_matcon";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_matcon"."log_containers" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "project_id" INTEGER NULL,
    "owner" TEXT NULL,
    "location" TEXT NULL,
    "scope" TEXT NULL,
    "cntr_id" TEXT NULL,
    "cntr_number" TEXT NULL,
    "size" TEXT NULL,
    "status" TEXT NULL,
    "remarks" TEXT NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_matcon"."log_containers" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_log_containers" ON "legacy_terasmyi_dummy_matcon"."log_containers";
CREATE POLICY "rls_log_containers" ON "legacy_terasmyi_dummy_matcon"."log_containers"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_matcon";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_matcon"."log_equipment_assets" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "project_id" INTEGER NULL,
    "asset_code" TEXT NULL,
    "qr_token" TEXT NULL,
    "description" TEXT NULL,
    "serial_number" TEXT NULL,
    "unit" TEXT NULL,
    "qty" INTEGER NULL,
    "condition_status" TEXT NULL,
    "origin_status" TEXT NULL,
    "current_location" TEXT NULL,
    "last_service_date" DATE NULL,
    "photo_path" TEXT NULL,
    "remarks" TEXT NULL,
    "is_active" SMALLINT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_matcon"."log_equipment_assets" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_log_equipment_assets" ON "legacy_terasmyi_dummy_matcon"."log_equipment_assets";
CREATE POLICY "rls_log_equipment_assets" ON "legacy_terasmyi_dummy_matcon"."log_equipment_assets"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_matcon";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_matcon"."log_equipment_inspections" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" BIGINT NULL,
    "equipment_id" INTEGER NULL,
    "inspect_date" DATE NULL,
    "check_fan_belt" TEXT NULL,
    "check_electro_motor" TEXT NULL,
    "check_hose" TEXT NULL,
    "check_rubber_plate" TEXT NULL,
    "check_joint_coupling" TEXT NULL,
    "check_seal_coupling" TEXT NULL,
    "check_lubrication" TEXT NULL,
    "check_rubber_nozzle" TEXT NULL,
    "notes" TEXT NULL,
    "inspector_name" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_matcon"."log_equipment_inspections" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_log_equipment_inspections" ON "legacy_terasmyi_dummy_matcon"."log_equipment_inspections";
CREATE POLICY "rls_log_equipment_inspections" ON "legacy_terasmyi_dummy_matcon"."log_equipment_inspections"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_matcon";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_matcon"."log_field_stock_checks" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" BIGINT NULL,
    "project_id" INTEGER NULL,
    "zone_type" TEXT NULL,
    "check_date" DATE NULL,
    "item_id" INTEGER NULL,
    "system_qty" NUMERIC(12,2) NULL,
    "actual_qty" NUMERIC(12,2) NULL,
    "variance_qty" NUMERIC(12,2) NULL,
    "sync_tx_id" BIGINT NULL,
    "checked_by" TEXT NULL,
    "notes" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_matcon"."log_field_stock_checks" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_log_field_stock_checks" ON "legacy_terasmyi_dummy_matcon"."log_field_stock_checks";
CREATE POLICY "rls_log_field_stock_checks" ON "legacy_terasmyi_dummy_matcon"."log_field_stock_checks"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_matcon";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_matcon"."log_issue_slips" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" BIGINT NULL,
    "project_id" INTEGER NULL,
    "slip_no" TEXT NULL,
    "issue_date" DATE NULL,
    "receiver_badge" TEXT NULL,
    "receiver_name" TEXT NULL,
    "area_usage" TEXT NULL,
    "item_count" INTEGER NULL,
    "signature_data" TEXT NULL,
    "issued_by" TEXT NULL,
    "notes" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_matcon"."log_issue_slips" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_log_issue_slips" ON "legacy_terasmyi_dummy_matcon"."log_issue_slips";
CREATE POLICY "rls_log_issue_slips" ON "legacy_terasmyi_dummy_matcon"."log_issue_slips"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_matcon";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_matcon"."log_item_categories" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "code" TEXT NULL,
    "name" TEXT NULL,
    "description" TEXT NULL,
    "is_ppe" SMALLINT NULL,
    "is_client_material" SMALLINT NULL,
    "sort_order" INTEGER NULL
);
ALTER TABLE "legacy_terasmyi_dummy_matcon"."log_item_categories" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_log_item_categories" ON "legacy_terasmyi_dummy_matcon"."log_item_categories";
CREATE POLICY "rls_log_item_categories" ON "legacy_terasmyi_dummy_matcon"."log_item_categories"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_matcon";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_matcon"."log_items" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "project_id" INTEGER NULL,
    "category_id" INTEGER NULL,
    "item_code" TEXT NULL,
    "description" TEXT NULL,
    "unit" TEXT NULL,
    "ownership_type" TEXT NULL,
    "default_zone" TEXT NULL,
    "opening_stock" NUMERIC(12,2) NULL,
    "min_stock" NUMERIC(12,2) NULL,
    "reorder_status" TEXT NULL,
    "notes" TEXT NULL,
    "is_active" SMALLINT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_matcon"."log_items" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_log_items" ON "legacy_terasmyi_dummy_matcon"."log_items";
CREATE POLICY "rls_log_items" ON "legacy_terasmyi_dummy_matcon"."log_items"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_matcon";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_matcon"."log_maintenance_schedules" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "project_id" INTEGER NULL,
    "asset_type" TEXT NULL,
    "target_ref_id" INTEGER NULL,
    "target_label" TEXT NULL,
    "component_name" TEXT NULL,
    "check_daily" SMALLINT NULL,
    "check_weekly" SMALLINT NULL,
    "check_monthly" SMALLINT NULL,
    "replace_interval_km" INTEGER NULL,
    "replace_interval_days" INTEGER NULL,
    "last_done_date" DATE NULL,
    "last_done_km" INTEGER NULL,
    "next_due_date" DATE NULL,
    "next_due_km" INTEGER NULL,
    "notes" TEXT NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_matcon"."log_maintenance_schedules" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_log_maintenance_schedules" ON "legacy_terasmyi_dummy_matcon"."log_maintenance_schedules";
CREATE POLICY "rls_log_maintenance_schedules" ON "legacy_terasmyi_dummy_matcon"."log_maintenance_schedules"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_matcon";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_matcon"."log_monthly_report_signoffs" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "project_id" INTEGER NULL,
    "period_month" TEXT NULL,
    "section_key" TEXT NULL,
    "prepared_by" TEXT NULL,
    "prepared_at" TIMESTAMPTZ NULL,
    "checked_by_matcon" TEXT NULL,
    "checked_matcon_at" TIMESTAMPTZ NULL,
    "checked_by_hse" TEXT NULL,
    "checked_hse_at" TIMESTAMPTZ NULL,
    "checked_by_mech" TEXT NULL,
    "checked_mech_at" TIMESTAMPTZ NULL,
    "approved_by_sm" TEXT NULL,
    "approved_sm_at" TIMESTAMPTZ NULL,
    "approved_by_client" TEXT NULL,
    "approved_client_at" TIMESTAMPTZ NULL,
    "status" TEXT NULL,
    "notes" TEXT NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_matcon"."log_monthly_report_signoffs" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_log_monthly_report_signoffs" ON "legacy_terasmyi_dummy_matcon"."log_monthly_report_signoffs";
CREATE POLICY "rls_log_monthly_report_signoffs" ON "legacy_terasmyi_dummy_matcon"."log_monthly_report_signoffs"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_matcon";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_matcon"."log_ppbj_requests" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" BIGINT NULL,
    "project_id" INTEGER NULL,
    "ppbj_no" TEXT NULL,
    "request_date" DATE NULL,
    "needed_date" DATE NULL,
    "division_code" TEXT NULL,
    "item_id" INTEGER NULL,
    "item_description" TEXT NULL,
    "unit" TEXT NULL,
    "qty_requested" NUMERIC(12,2) NULL,
    "qty_received" NUMERIC(12,2) NULL,
    "priority" TEXT NULL,
    "work_area" TEXT NULL,
    "requester_name" TEXT NULL,
    "requester_badge" TEXT NULL,
    "vendor_name" TEXT NULL,
    "po_number" TEXT NULL,
    "status" TEXT NULL,
    "approved_by" TEXT NULL,
    "approved_at" TIMESTAMPTZ NULL,
    "remarks" TEXT NULL,
    "created_by" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_matcon"."log_ppbj_requests" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_log_ppbj_requests" ON "legacy_terasmyi_dummy_matcon"."log_ppbj_requests";
CREATE POLICY "rls_log_ppbj_requests" ON "legacy_terasmyi_dummy_matcon"."log_ppbj_requests"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_matcon";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_matcon"."log_projects" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "hris_proyek_id" INTEGER NULL,
    "project_code" TEXT NULL,
    "project_name" TEXT NULL,
    "client_name" TEXT NULL,
    "contract_no" TEXT NULL,
    "location" TEXT NULL,
    "cut_off_day" SMALLINT NULL,
    "is_active" SMALLINT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_matcon"."log_projects" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_log_projects" ON "legacy_terasmyi_dummy_matcon"."log_projects";
CREATE POLICY "rls_log_projects" ON "legacy_terasmyi_dummy_matcon"."log_projects"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_matcon";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_matcon"."log_stock_transactions" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" BIGINT NULL,
    "project_id" INTEGER NULL,
    "warehouse_id" INTEGER NULL,
    "item_id" INTEGER NULL,
    "tx_date" DATE NULL,
    "tx_type" TEXT NULL,
    "qty" NUMERIC(12,2) NULL,
    "reference_no" TEXT NULL,
    "issued_to_badge" TEXT NULL,
    "issued_to_name" TEXT NULL,
    "area_usage" TEXT NULL,
    "remarks" TEXT NULL,
    "created_by" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_matcon"."log_stock_transactions" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_log_stock_transactions" ON "legacy_terasmyi_dummy_matcon"."log_stock_transactions";
CREATE POLICY "rls_log_stock_transactions" ON "legacy_terasmyi_dummy_matcon"."log_stock_transactions"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_matcon";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_matcon"."log_vehicle_inspections" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" BIGINT NULL,
    "vehicle_id" INTEGER NULL,
    "inspect_date" DATE NULL,
    "check_oli_mesin" TEXT NULL,
    "check_oli_hidrolik" TEXT NULL,
    "check_rem" TEXT NULL,
    "check_ban" TEXT NULL,
    "check_radiator" TEXT NULL,
    "check_battery" TEXT NULL,
    "km_reading" INTEGER NULL,
    "hour_reading" INTEGER NULL,
    "notes" TEXT NULL,
    "inspector_name" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_matcon"."log_vehicle_inspections" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_log_vehicle_inspections" ON "legacy_terasmyi_dummy_matcon"."log_vehicle_inspections";
CREATE POLICY "rls_log_vehicle_inspections" ON "legacy_terasmyi_dummy_matcon"."log_vehicle_inspections"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_matcon";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_matcon"."log_vehicles" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "project_id" INTEGER NULL,
    "jenis" TEXT NULL,
    "model" TEXT NULL,
    "merk" TEXT NULL,
    "type" TEXT NULL,
    "tahun" SMALLINT NULL,
    "no_pol" TEXT NULL,
    "no_rangka" TEXT NULL,
    "no_mesin" TEXT NULL,
    "warna" TEXT NULL,
    "atas_nama" TEXT NULL,
    "stnk_expiry" DATE NULL,
    "kir_expiry" DATE NULL,
    "cond_body" TEXT NULL,
    "cond_engine" TEXT NULL,
    "cond_chassis" TEXT NULL,
    "last_km" INTEGER NULL,
    "last_hours" INTEGER NULL,
    "keterangan" TEXT NULL,
    "is_active" SMALLINT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_matcon"."log_vehicles" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_log_vehicles" ON "legacy_terasmyi_dummy_matcon"."log_vehicles";
CREATE POLICY "rls_log_vehicles" ON "legacy_terasmyi_dummy_matcon"."log_vehicles"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_matcon";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_matcon"."log_warehouse_audit_photos" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "audit_id" INTEGER NULL,
    "project_id" INTEGER NULL,
    "period_month" TEXT NULL,
    "caption" TEXT NULL,
    "photo_path" TEXT NULL,
    "sort_order" SMALLINT NULL,
    "uploaded_by" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_matcon"."log_warehouse_audit_photos" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_log_warehouse_audit_photos" ON "legacy_terasmyi_dummy_matcon"."log_warehouse_audit_photos";
CREATE POLICY "rls_log_warehouse_audit_photos" ON "legacy_terasmyi_dummy_matcon"."log_warehouse_audit_photos"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_matcon";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_matcon"."log_warehouse_audits" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "project_id" INTEGER NULL,
    "warehouse_id" INTEGER NULL,
    "period_month" TEXT NULL,
    "week_no" SMALLINT NULL,
    "audit_date" DATE NULL,
    "chk_atap" TEXT NULL,
    "chk_dinding" TEXT NULL,
    "chk_lantai" TEXT NULL,
    "chk_penerangan" TEXT NULL,
    "chk_kondisi" TEXT NULL,
    "chk_kebersihan" TEXT NULL,
    "chk_rambu_k3l" TEXT NULL,
    "chk_fifo" TEXT NULL,
    "narrative_report" TEXT NULL,
    "auditor_name" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_matcon"."log_warehouse_audits" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_log_warehouse_audits" ON "legacy_terasmyi_dummy_matcon"."log_warehouse_audits";
CREATE POLICY "rls_log_warehouse_audits" ON "legacy_terasmyi_dummy_matcon"."log_warehouse_audits"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_matcon";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_matcon"."log_warehouses" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "project_id" INTEGER NULL,
    "code" TEXT NULL,
    "name" TEXT NULL,
    "zone_type" TEXT NULL,
    "pic_name" TEXT NULL,
    "is_active" SMALLINT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_matcon"."log_warehouses" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_log_warehouses" ON "legacy_terasmyi_dummy_matcon"."log_warehouses";
CREATE POLICY "rls_log_warehouses" ON "legacy_terasmyi_dummy_matcon"."log_warehouses"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_risk_assesment";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_risk_assesment"."bowtie_barriers" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "job_id" INTEGER NULL,
    "tipe" TEXT NULL,
    "no" INTEGER NULL,
    "deskripsi" TEXT NULL,
    "jenis" TEXT NULL,
    "efektivitas" TEXT NULL,
    "degradation_factors" TEXT NULL,
    "safeguards" TEXT NULL
);
ALTER TABLE "legacy_terasmyi_dummy_risk_assesment"."bowtie_barriers" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_bowtie_barriers" ON "legacy_terasmyi_dummy_risk_assesment"."bowtie_barriers";
CREATE POLICY "rls_bowtie_barriers" ON "legacy_terasmyi_dummy_risk_assesment"."bowtie_barriers"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_risk_assesment";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_risk_assesment"."bowtie_consequences" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "job_id" INTEGER NULL,
    "no" INTEGER NULL,
    "deskripsi" TEXT NULL,
    "severity" TEXT NULL
);
ALTER TABLE "legacy_terasmyi_dummy_risk_assesment"."bowtie_consequences" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_bowtie_consequences" ON "legacy_terasmyi_dummy_risk_assesment"."bowtie_consequences";
CREATE POLICY "rls_bowtie_consequences" ON "legacy_terasmyi_dummy_risk_assesment"."bowtie_consequences"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_risk_assesment";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_risk_assesment"."bowtie_jobs" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "doc_no" TEXT NULL,
    "kode_pekerjaan" TEXT NULL,
    "kategori" TEXT NULL,
    "judul_pekerjaan" TEXT NULL,
    "deskripsi_pekerjaan" TEXT NULL,
    "hazard" TEXT NULL,
    "top_event" TEXT NULL,
    "residual_risk" TEXT NULL,
    "lokasi" TEXT NULL,
    "departemen" TEXT NULL,
    "ketua_team" TEXT NULL,
    "anggota_team" TEXT NULL,
    "status" TEXT NULL,
    "approval1_status" TEXT NULL,
    "approval1_by" TEXT NULL,
    "approval2_status" TEXT NULL,
    "approval2_by" TEXT NULL,
    "approval3_status" TEXT NULL,
    "approval3_by" TEXT NULL,
    "tanggal_mulai" DATE NULL,
    "tanggal_selesai" DATE NULL,
    "created_by" INTEGER NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_risk_assesment"."bowtie_jobs" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_bowtie_jobs" ON "legacy_terasmyi_dummy_risk_assesment"."bowtie_jobs";
CREATE POLICY "rls_bowtie_jobs" ON "legacy_terasmyi_dummy_risk_assesment"."bowtie_jobs"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_risk_assesment";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_risk_assesment"."bowtie_threats" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "job_id" INTEGER NULL,
    "no" INTEGER NULL,
    "deskripsi" TEXT NULL
);
ALTER TABLE "legacy_terasmyi_dummy_risk_assesment"."bowtie_threats" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_bowtie_threats" ON "legacy_terasmyi_dummy_risk_assesment"."bowtie_threats";
CREATE POLICY "rls_bowtie_threats" ON "legacy_terasmyi_dummy_risk_assesment"."bowtie_threats"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_risk_assesment";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_risk_assesment"."hazop_deviations" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "node_id" INTEGER NULL,
    "no" TEXT NULL,
    "parameter" TEXT NULL,
    "guide_word" TEXT NULL,
    "deviasi" TEXT NULL,
    "penyebab" TEXT NULL,
    "konsekuensi" TEXT NULL,
    "existing_safeguards" TEXT NULL,
    "rekomendasi" TEXT NULL,
    "severity" INTEGER NULL,
    "probability" INTEGER NULL,
    "risk_level" TEXT NULL
);
ALTER TABLE "legacy_terasmyi_dummy_risk_assesment"."hazop_deviations" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_hazop_deviations" ON "legacy_terasmyi_dummy_risk_assesment"."hazop_deviations";
CREATE POLICY "rls_hazop_deviations" ON "legacy_terasmyi_dummy_risk_assesment"."hazop_deviations"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_risk_assesment";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_risk_assesment"."hazop_nodes" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "study_id" INTEGER NULL,
    "node_no" TEXT NULL,
    "nama_unit" TEXT NULL,
    "parameter_kritis" TEXT NULL
);
ALTER TABLE "legacy_terasmyi_dummy_risk_assesment"."hazop_nodes" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_hazop_nodes" ON "legacy_terasmyi_dummy_risk_assesment"."hazop_nodes";
CREATE POLICY "rls_hazop_nodes" ON "legacy_terasmyi_dummy_risk_assesment"."hazop_nodes"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_risk_assesment";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_risk_assesment"."hazop_studies" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "doc_no" TEXT NULL,
    "judul" TEXT NULL,
    "fasilitas" TEXT NULL,
    "deskripsi" TEXT NULL,
    "tanggal" DATE NULL,
    "team_leader" TEXT NULL,
    "anggota_tim" TEXT NULL,
    "status" TEXT NULL,
    "approval1_by" TEXT NULL,
    "approval1_status" TEXT NULL,
    "approval2_by" TEXT NULL,
    "approval2_status" TEXT NULL,
    "approval3_by" TEXT NULL,
    "approval3_status" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_risk_assesment"."hazop_studies" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_hazop_studies" ON "legacy_terasmyi_dummy_risk_assesment"."hazop_studies";
CREATE POLICY "rls_hazop_studies" ON "legacy_terasmyi_dummy_risk_assesment"."hazop_studies"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_risk_assesment";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_risk_assesment"."hiradc_assessments" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "job_id" INTEGER NULL,
    "step_no" INTEGER NULL,
    "aktivitas" TEXT NULL,
    "work_type" TEXT NULL,
    "kondisi" TEXT NULL,
    "risk_description" TEXT NULL,
    "energy_type" TEXT NULL,
    "energy_sub_type" TEXT NULL,
    "penyebab_potensial" TEXT NULL,
    "konsekuensi_potensial" TEXT NULL,
    "regulasi_prosedur" TEXT NULL,
    "current_controls" TEXT NULL,
    "hierarchy_current" TEXT NULL,
    "impact_hs" INTEGER NULL,
    "impact_env" INTEGER NULL,
    "impact_comm" INTEGER NULL,
    "impact_fin" INTEGER NULL,
    "impact_prod" INTEGER NULL,
    "likelihood" INTEGER NULL,
    "consequence" INTEGER NULL,
    "risk_rating" INTEGER NULL,
    "risk_level" TEXT NULL,
    "treatment_actions" TEXT NULL,
    "hierarchy_treatment" TEXT NULL,
    "treatment_owner" TEXT NULL,
    "res_impact_hs" INTEGER NULL,
    "res_impact_env" INTEGER NULL,
    "res_impact_comm" INTEGER NULL,
    "res_impact_fin" INTEGER NULL,
    "res_impact_prod" INTEGER NULL,
    "res_likelihood" INTEGER NULL,
    "res_consequence" INTEGER NULL,
    "res_risk_rating" INTEGER NULL,
    "res_risk_level" TEXT NULL,
    "risk_status" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL,
    "impact_sec" INTEGER NULL,
    "impact_leg" INTEGER NULL,
    "res_impact_sec" INTEGER NULL,
    "res_impact_leg" INTEGER NULL,
    "opportunity" TEXT NULL,
    "due_date" DATE NULL,
    "risk_owner" TEXT NULL
);
ALTER TABLE "legacy_terasmyi_dummy_risk_assesment"."hiradc_assessments" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_hiradc_assessments" ON "legacy_terasmyi_dummy_risk_assesment"."hiradc_assessments";
CREATE POLICY "rls_hiradc_assessments" ON "legacy_terasmyi_dummy_risk_assesment"."hiradc_assessments"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_risk_assesment";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_risk_assesment"."hiradc_jobs" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "doc_no" TEXT NULL,
    "judul_pekerjaan" TEXT NULL,
    "deskripsi_pekerjaan" TEXT NULL,
    "lokasi" TEXT NULL,
    "departemen" TEXT NULL,
    "ketua_team" TEXT NULL,
    "anggota_team" TEXT NULL,
    "status" TEXT NULL,
    "approval1_status" TEXT NULL,
    "approval1_by" TEXT NULL,
    "approval2_status" TEXT NULL,
    "approval2_by" TEXT NULL,
    "approval3_status" TEXT NULL,
    "approval3_by" TEXT NULL,
    "tanggal_mulai" DATE NULL,
    "tanggal_selesai" DATE NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL,
    "risk_owner_dept" TEXT NULL,
    "dept_manager" TEXT NULL,
    "review_date" DATE NULL,
    "fasilitator_json" TEXT NULL
);
ALTER TABLE "legacy_terasmyi_dummy_risk_assesment"."hiradc_jobs" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_hiradc_jobs" ON "legacy_terasmyi_dummy_risk_assesment"."hiradc_jobs";
CREATE POLICY "rls_hiradc_jobs" ON "legacy_terasmyi_dummy_risk_assesment"."hiradc_jobs"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_risk_assesment";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_risk_assesment"."ibapr_assessments" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "job_id" INTEGER NULL,
    "step_no" INTEGER NULL,
    "kegiatan" TEXT NULL,
    "mk3l" TEXT NULL,
    "sasaran" TEXT NULL,
    "target_sasaran" TEXT NULL,
    "peristiwa_beresiko" TEXT NULL,
    "penyebab" TEXT NULL,
    "dampak" TEXT NULL,
    "peraturan" TEXT NULL,
    "peluang_awal" TEXT NULL,
    "keparahan_awal" INTEGER NULL,
    "kategori_risiko_awal" TEXT NULL,
    "pengendalian" TEXT NULL,
    "peluang_sisa" TEXT NULL,
    "keparahan_sisa" INTEGER NULL,
    "kategori_risiko_sisa" TEXT NULL,
    "target_evaluasi" TEXT NULL,
    "remarks" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_risk_assesment"."ibapr_assessments" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_ibapr_assessments" ON "legacy_terasmyi_dummy_risk_assesment"."ibapr_assessments";
CREATE POLICY "rls_ibapr_assessments" ON "legacy_terasmyi_dummy_risk_assesment"."ibapr_assessments"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_risk_assesment";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_risk_assesment"."ibapr_jobs" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "doc_no" TEXT NULL,
    "judul_pekerjaan" TEXT NULL,
    "deskripsi_pekerjaan" TEXT NULL,
    "lokasi" TEXT NULL,
    "departemen" TEXT NULL,
    "ketua_team" TEXT NULL,
    "direview_oleh" TEXT NULL,
    "anggota_team" TEXT NULL,
    "disetujui_oleh" TEXT NULL,
    "approval1_status" TEXT NULL,
    "approval1_by" TEXT NULL,
    "approval2_status" TEXT NULL,
    "approval2_by" TEXT NULL,
    "approval3_status" TEXT NULL,
    "approval3_by" TEXT NULL,
    "status" TEXT NULL,
    "tanggal_mulai" DATE NULL,
    "tanggal_selesai" DATE NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_risk_assesment"."ibapr_jobs" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_ibapr_jobs" ON "legacy_terasmyi_dummy_risk_assesment"."ibapr_jobs";
CREATE POLICY "rls_ibapr_jobs" ON "legacy_terasmyi_dummy_risk_assesment"."ibapr_jobs"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_risk_assesment";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_risk_assesment"."jha_jobs" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "doc_no" TEXT NULL,
    "judul_pekerjaan" TEXT NULL,
    "deskripsi_pekerjaan" TEXT NULL,
    "lokasi" TEXT NULL,
    "departemen" TEXT NULL,
    "ketua_team" TEXT NULL,
    "anggota_team" TEXT NULL,
    "disetujui_oleh" TEXT NULL,
    "checklist" JSONB NULL,
    "tanggal_mulai" DATE NULL,
    "tanggal_selesai" DATE NULL,
    "status" TEXT NULL,
    "created_by_role" TEXT NULL,
    "approval1_status" TEXT NULL,
    "approval1_by" TEXT NULL,
    "approval1_date" TIMESTAMPTZ NULL,
    "approval1_comment" TEXT NULL,
    "approval2_status" TEXT NULL,
    "approval2_by" TEXT NULL,
    "approval2_date" TIMESTAMPTZ NULL,
    "approval2_comment" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_risk_assesment"."jha_jobs" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_jha_jobs" ON "legacy_terasmyi_dummy_risk_assesment"."jha_jobs";
CREATE POLICY "rls_jha_jobs" ON "legacy_terasmyi_dummy_risk_assesment"."jha_jobs"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_risk_assesment";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_risk_assesment"."jha_steps" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "job_id" INTEGER NULL,
    "step_no" INTEGER NULL,
    "langkah_kerja" TEXT NULL,
    "sub_no" TEXT NULL,
    "bahaya" TEXT NULL,
    "tingkat_risiko_awal" TEXT NULL,
    "kode_kontrol" TEXT NULL,
    "kontrol_rekomendasi" TEXT NULL,
    "target_risiko" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_risk_assesment"."jha_steps" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_jha_steps" ON "legacy_terasmyi_dummy_risk_assesment"."jha_steps";
CREATE POLICY "rls_jha_steps" ON "legacy_terasmyi_dummy_risk_assesment"."jha_steps"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_risk_assesment";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_risk_assesment"."jsa_jobs" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "doc_no" TEXT NULL,
    "judul_pekerjaan" TEXT NULL,
    "kategori" TEXT NULL,
    "deskripsi_pekerjaan" TEXT NULL,
    "lokasi" TEXT NULL,
    "departemen" TEXT NULL,
    "ketua_team" TEXT NULL,
    "anggota_team" TEXT NULL,
    "disetujui_oleh" TEXT NULL,
    "apd_wajib" TEXT NULL,
    "perizinan" TEXT NULL,
    "risiko_sisa" TEXT NULL,
    "catatan_khusus" TEXT NULL,
    "tanggal_mulai" DATE NULL,
    "tanggal_selesai" DATE NULL,
    "status" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_risk_assesment"."jsa_jobs" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_jsa_jobs" ON "legacy_terasmyi_dummy_risk_assesment"."jsa_jobs";
CREATE POLICY "rls_jsa_jobs" ON "legacy_terasmyi_dummy_risk_assesment"."jsa_jobs"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_risk_assesment";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_risk_assesment"."jsa_steps" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "job_id" INTEGER NULL,
    "step_no" INTEGER NULL,
    "langkah_kerja" TEXT NULL,
    "potensi_bahaya" TEXT NULL,
    "risiko_dampak" TEXT NULL,
    "pengendalian" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_risk_assesment"."jsa_steps" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_jsa_steps" ON "legacy_terasmyi_dummy_risk_assesment"."jsa_steps";
CREATE POLICY "rls_jsa_steps" ON "legacy_terasmyi_dummy_risk_assesment"."jsa_steps"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_risk_assesment";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_risk_assesment"."ra_approvals" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" BIGINT NULL,
    "document_id" BIGINT NULL,
    "approver_role" TEXT NULL,
    "approver_id" INTEGER NULL,
    "approver_name" TEXT NULL,
    "status" TEXT NULL,
    "comment" TEXT NULL,
    "action_date" TIMESTAMPTZ NULL,
    "step_order" INTEGER NULL
);
ALTER TABLE "legacy_terasmyi_dummy_risk_assesment"."ra_approvals" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_ra_approvals" ON "legacy_terasmyi_dummy_risk_assesment"."ra_approvals";
CREATE POLICY "rls_ra_approvals" ON "legacy_terasmyi_dummy_risk_assesment"."ra_approvals"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_risk_assesment";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_risk_assesment"."ra_documents" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" BIGINT NULL,
    "document_no" TEXT NULL,
    "methodology" TEXT NULL,
    "project_area" TEXT NULL,
    "title" TEXT NULL,
    "description" TEXT NULL,
    "prepared_by_id" INTEGER NULL,
    "prepared_by_name" TEXT NULL,
    "prepared_by_role" TEXT NULL,
    "current_revision" INTEGER NULL,
    "status" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_risk_assesment"."ra_documents" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_ra_documents" ON "legacy_terasmyi_dummy_risk_assesment"."ra_documents";
CREATE POLICY "rls_ra_documents" ON "legacy_terasmyi_dummy_risk_assesment"."ra_documents"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_risk_assesment";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_risk_assesment"."ra_revisions" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" BIGINT NULL,
    "document_id" BIGINT NULL,
    "revision_no" INTEGER NULL,
    "changes_description" TEXT NULL,
    "revised_by_id" INTEGER NULL,
    "revised_by_name" TEXT NULL,
    "revised_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_risk_assesment"."ra_revisions" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_ra_revisions" ON "legacy_terasmyi_dummy_risk_assesment"."ra_revisions";
CREATE POLICY "rls_ra_revisions" ON "legacy_terasmyi_dummy_risk_assesment"."ra_revisions"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_sso";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_sso"."it_asset_history" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_asset" INTEGER NULL,
    "action_type" TEXT NULL,
    "from_holder" TEXT NULL,
    "to_holder" TEXT NULL,
    "from_location" TEXT NULL,
    "to_location" TEXT NULL,
    "notes" TEXT NULL,
    "actor_name" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_sso"."it_asset_history" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_it_asset_history" ON "legacy_terasmyi_dummy_sso"."it_asset_history";
CREATE POLICY "rls_it_asset_history" ON "legacy_terasmyi_dummy_sso"."it_asset_history"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_sso";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_sso"."it_asset_reservations" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_reservation" INTEGER NULL,
    "id_asset" INTEGER NULL,
    "borrower_name" TEXT NULL,
    "borrower_dept" TEXT NULL,
    "purpose" TEXT NULL,
    "start_date" DATE NULL,
    "end_date" DATE NULL,
    "status" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_sso"."it_asset_reservations" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_it_asset_reservations" ON "legacy_terasmyi_dummy_sso"."it_asset_reservations";
CREATE POLICY "rls_it_asset_reservations" ON "legacy_terasmyi_dummy_sso"."it_asset_reservations"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_sso";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_sso"."it_assets" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_asset" INTEGER NULL,
    "asset_no" TEXT NULL,
    "asset_type" TEXT NULL,
    "model" TEXT NULL,
    "serial_no" TEXT NULL,
    "location_proyek_id" INTEGER NULL,
    "location_label" TEXT NULL,
    "department" TEXT NULL,
    "assigned_id_karyawan" INTEGER NULL,
    "assigned_name" TEXT NULL,
    "status" TEXT NULL,
    "service_contract" TEXT NULL,
    "contract_expiration" DATE NULL,
    "purchase_order_no" TEXT NULL,
    "purchase_date" DATE NULL,
    "reservable" TEXT NULL,
    "specs" TEXT NULL,
    "notes" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_sso"."it_assets" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_it_assets" ON "legacy_terasmyi_dummy_sso"."it_assets";
CREATE POLICY "rls_it_assets" ON "legacy_terasmyi_dummy_sso"."it_assets"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_sso";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_sso"."it_calendar_events" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_event" INTEGER NULL,
    "title" TEXT NULL,
    "event_type" TEXT NULL,
    "location_label" TEXT NULL,
    "event_date" DATE NULL,
    "assigned_to" TEXT NULL,
    "status" TEXT NULL,
    "notes" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_sso"."it_calendar_events" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_it_calendar_events" ON "legacy_terasmyi_dummy_sso"."it_calendar_events";
CREATE POLICY "rls_it_calendar_events" ON "legacy_terasmyi_dummy_sso"."it_calendar_events"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_sso";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_sso"."it_faqs" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_faq" INTEGER NULL,
    "category" TEXT NULL,
    "question" TEXT NULL,
    "answer" TEXT NULL,
    "is_published" SMALLINT NULL,
    "views_count" INTEGER NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_sso"."it_faqs" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_it_faqs" ON "legacy_terasmyi_dummy_sso"."it_faqs";
CREATE POLICY "rls_it_faqs" ON "legacy_terasmyi_dummy_sso"."it_faqs"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_sso";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_sso"."it_messages" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_msg" INTEGER NULL,
    "sender_user_id" INTEGER NULL,
    "sender_name" TEXT NULL,
    "target_scope" TEXT NULL,
    "title" TEXT NULL,
    "body" TEXT NULL,
    "is_pinned" SMALLINT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_sso"."it_messages" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_it_messages" ON "legacy_terasmyi_dummy_sso"."it_messages";
CREATE POLICY "rls_it_messages" ON "legacy_terasmyi_dummy_sso"."it_messages"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_sso";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_sso"."it_parts" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_part" INTEGER NULL,
    "part_code" TEXT NULL,
    "part_name" TEXT NULL,
    "category" TEXT NULL,
    "location_label" TEXT NULL,
    "stock_qty" INTEGER NULL,
    "min_stock" INTEGER NULL,
    "unit" TEXT NULL,
    "unit_price" NUMERIC(14,2) NULL,
    "supplier" TEXT NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_sso"."it_parts" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_it_parts" ON "legacy_terasmyi_dummy_sso"."it_parts";
CREATE POLICY "rls_it_parts" ON "legacy_terasmyi_dummy_sso"."it_parts"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_sso";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_sso"."login_history" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_login" INTEGER NULL,
    "id_user" INTEGER NULL,
    "ip_address" TEXT NULL,
    "user_agent" TEXT NULL,
    "device_info" TEXT NULL,
    "login_status" TEXT NULL,
    "verification_code" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_sso"."login_history" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_login_history" ON "legacy_terasmyi_dummy_sso"."login_history";
CREATE POLICY "rls_login_history" ON "legacy_terasmyi_dummy_sso"."login_history"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_sso";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_sso"."login_logs" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_user" INTEGER NULL,
    "status" TEXT NULL,
    "code_used" TEXT NULL,
    "ip_address" TEXT NULL,
    "user_agent" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_sso"."login_logs" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_login_logs" ON "legacy_terasmyi_dummy_sso"."login_logs";
CREATE POLICY "rls_login_logs" ON "legacy_terasmyi_dummy_sso"."login_logs"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_sso";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_sso"."password_resets" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_user" INTEGER NULL,
    "token" TEXT NULL,
    "expires_at" TIMESTAMPTZ NULL,
    "used" SMALLINT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_sso"."password_resets" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_password_resets" ON "legacy_terasmyi_dummy_sso"."password_resets";
CREATE POLICY "rls_password_resets" ON "legacy_terasmyi_dummy_sso"."password_resets"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_sso";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_sso"."sso_access_requests" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_request" INTEGER NULL,
    "request_code" TEXT NULL,
    "id_karyawan" INTEGER NULL,
    "applicant_name" TEXT NULL,
    "applicant_email" TEXT NULL,
    "applicant_phone" TEXT NULL,
    "applicant_jabatan" TEXT NULL,
    "applicant_project" TEXT NULL,
    "requested_by_user_id" INTEGER NULL,
    "requested_by_name" TEXT NULL,
    "requested_role" TEXT NULL,
    "requested_modules" TEXT NULL,
    "preferred_auth" TEXT NULL,
    "justification" TEXT NULL,
    "approver_id_karyawan" INTEGER NULL,
    "approver_name" TEXT NULL,
    "approver_jabatan" TEXT NULL,
    "approver_email" TEXT NULL,
    "approver_phone" TEXT NULL,
    "approved_by_user_id" INTEGER NULL,
    "approved_at" TIMESTAMPTZ NULL,
    "approval_notes" TEXT NULL,
    "provisioned_by_user_id" INTEGER NULL,
    "provisioned_at" TIMESTAMPTZ NULL,
    "provisioned_user_id" INTEGER NULL,
    "it_desk_notes" TEXT NULL,
    "status" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_sso"."sso_access_requests" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_sso_access_requests" ON "legacy_terasmyi_dummy_sso"."sso_access_requests";
CREATE POLICY "rls_sso_access_requests" ON "legacy_terasmyi_dummy_sso"."sso_access_requests"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_sso";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_sso"."sso_audit_logs" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" BIGINT NULL,
    "id_user" INTEGER NULL,
    "provider" TEXT NULL,
    "email_attempted" TEXT NULL,
    "status" TEXT NULL,
    "module_key" TEXT NULL,
    "ip_address" TEXT NULL,
    "user_agent" TEXT NULL,
    "detail" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_sso"."sso_audit_logs" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_sso_audit_logs" ON "legacy_terasmyi_dummy_sso"."sso_audit_logs";
CREATE POLICY "rls_sso_audit_logs" ON "legacy_terasmyi_dummy_sso"."sso_audit_logs"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_sso";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_sso"."sso_help_tickets" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_ticket" INTEGER NULL,
    "ticket_code" TEXT NULL,
    "id_user" INTEGER NULL,
    "reporter_name" TEXT NULL,
    "reporter_email" TEXT NULL,
    "reporter_phone" TEXT NULL,
    "reporter_badge" TEXT NULL,
    "reporter_department" TEXT NULL,
    "reporter_project" TEXT NULL,
    "source_module" TEXT NULL,
    "category" TEXT NULL,
    "priority" TEXT NULL,
    "desired_completion_date" DATE NULL,
    "subject" TEXT NULL,
    "description" TEXT NULL,
    "status" TEXT NULL,
    "support_tier" TEXT NULL,
    "id_asset" INTEGER NULL,
    "location_proyek_id" INTEGER NULL,
    "assigned_to_user_id" INTEGER NULL,
    "resolution_notes" TEXT NULL,
    "resolved_at" TIMESTAMPTZ NULL,
    "feedback_rating" SMALLINT NULL,
    "feedback_comment" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_sso"."sso_help_tickets" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_sso_help_tickets" ON "legacy_terasmyi_dummy_sso"."sso_help_tickets";
CREATE POLICY "rls_sso_help_tickets" ON "legacy_terasmyi_dummy_sso"."sso_help_tickets"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_sso";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_sso"."sso_modules" (
    "_zh_tenant_id" UUID NOT NULL,
    "module_key" TEXT NULL,
    "module_name" TEXT NULL,
    "category" TEXT NULL,
    "base_url_local" TEXT NULL,
    "base_url_prod" TEXT NULL,
    "is_active" SMALLINT NULL,
    "sort_order" INTEGER NULL
);
ALTER TABLE "legacy_terasmyi_dummy_sso"."sso_modules" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_sso_modules" ON "legacy_terasmyi_dummy_sso"."sso_modules";
CREATE POLICY "rls_sso_modules" ON "legacy_terasmyi_dummy_sso"."sso_modules"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_sso";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_sso"."sso_notification_preferences" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_user" INTEGER NULL,
    "prefs_json" TEXT NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_sso"."sso_notification_preferences" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_sso_notification_preferences" ON "legacy_terasmyi_dummy_sso"."sso_notification_preferences";
CREATE POLICY "rls_sso_notification_preferences" ON "legacy_terasmyi_dummy_sso"."sso_notification_preferences"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_sso";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_sso"."sso_role_templates" (
    "_zh_tenant_id" UUID NOT NULL,
    "role_name" TEXT NULL,
    "allowed_modules" TEXT NULL,
    "description" TEXT NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_sso"."sso_role_templates" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_sso_role_templates" ON "legacy_terasmyi_dummy_sso"."sso_role_templates";
CREATE POLICY "rls_sso_role_templates" ON "legacy_terasmyi_dummy_sso"."sso_role_templates"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_sso";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_sso"."sso_sessions" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_session" BIGINT NULL,
    "id_user" INTEGER NULL,
    "session_token_hash" TEXT NULL,
    "auth_provider" TEXT NULL,
    "ip_address" TEXT NULL,
    "user_agent" TEXT NULL,
    "expires_at" TIMESTAMPTZ NULL,
    "revoked_at" TIMESTAMPTZ NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_sso"."sso_sessions" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_sso_sessions" ON "legacy_terasmyi_dummy_sso"."sso_sessions";
CREATE POLICY "rls_sso_sessions" ON "legacy_terasmyi_dummy_sso"."sso_sessions"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_sso";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_sso"."sso_user_module_access" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_user" INTEGER NULL,
    "module_key" TEXT NULL,
    "can_access" SMALLINT NULL,
    "module_role" TEXT NULL,
    "granted_by" INTEGER NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_sso"."sso_user_module_access" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_sso_user_module_access" ON "legacy_terasmyi_dummy_sso"."sso_user_module_access";
CREATE POLICY "rls_sso_user_module_access" ON "legacy_terasmyi_dummy_sso"."sso_user_module_access"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_sso";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_sso"."sso_users" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_user" INTEGER NULL,
    "id_karyawan" INTEGER NULL,
    "id_proyek" INTEGER NULL,
    "hris_data_scope" TEXT NULL,
    "username" TEXT NULL,
    "nama_lengkap" TEXT NULL,
    "email" TEXT NULL,
    "outlook_email" TEXT NULL,
    "gmail_email" TEXT NULL,
    "whatsapp_number" TEXT NULL,
    "otp_channel" TEXT NULL,
    "allow_username_login" SMALLINT NULL,
    "microsoft_oid" TEXT NULL,
    "google_sub" TEXT NULL,
    "password" TEXT NULL,
    "global_role" TEXT NULL,
    "status" TEXT NULL,
    "foto_profil" TEXT NULL,
    "auth_provider_last" TEXT NULL,
    "two_factor_enabled" SMALLINT NULL,
    "totp_secret" TEXT NULL,
    "totp_enabled" SMALLINT NULL,
    "totp_recovery_codes" TEXT NULL,
    "sso_linked_at" TIMESTAMPTZ NULL,
    "last_login" TIMESTAMPTZ NULL,
    "source_db" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL,
    "updated_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_sso"."sso_users" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_sso_users" ON "legacy_terasmyi_dummy_sso"."sso_users";
CREATE POLICY "rls_sso_users" ON "legacy_terasmyi_dummy_sso"."sso_users"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_sso";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_sso"."summit_announcements" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_ann" INTEGER NULL,
    "title" TEXT NULL,
    "body" TEXT NULL,
    "image_url" TEXT NULL,
    "author_name" TEXT NULL,
    "is_pinned" SMALLINT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_sso"."summit_announcements" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_summit_announcements" ON "legacy_terasmyi_dummy_sso"."summit_announcements";
CREATE POLICY "rls_summit_announcements" ON "legacy_terasmyi_dummy_sso"."summit_announcements"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_sso";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_sso"."summit_events" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_event" INTEGER NULL,
    "title" TEXT NULL,
    "category" TEXT NULL,
    "location" TEXT NULL,
    "event_date" DATE NULL,
    "event_time" TEXT NULL,
    "description" TEXT NULL,
    "created_by" TEXT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_sso"."summit_events" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_summit_events" ON "legacy_terasmyi_dummy_sso"."summit_events";
CREATE POLICY "rls_summit_events" ON "legacy_terasmyi_dummy_sso"."summit_events"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_sso";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_sso"."summit_slides" (
    "_zh_tenant_id" UUID NOT NULL,
    "id_slide" INTEGER NULL,
    "title" TEXT NULL,
    "caption" TEXT NULL,
    "image_url" TEXT NULL,
    "sort_order" INTEGER NULL,
    "is_active" SMALLINT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_sso"."summit_slides" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_summit_slides" ON "legacy_terasmyi_dummy_sso"."summit_slides";
CREATE POLICY "rls_summit_slides" ON "legacy_terasmyi_dummy_sso"."summit_slides"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_sso";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_sso"."trusted_devices" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_user" INTEGER NULL,
    "fingerprint_hash" TEXT NULL,
    "user_agent" TEXT NULL,
    "ip_address" TEXT NULL,
    "device_name" TEXT NULL,
    "last_used" TIMESTAMPTZ NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_sso"."trusted_devices" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_trusted_devices" ON "legacy_terasmyi_dummy_sso"."trusted_devices";
CREATE POLICY "rls_trusted_devices" ON "legacy_terasmyi_dummy_sso"."trusted_devices"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);

CREATE SCHEMA IF NOT EXISTS "legacy_terasmyi_dummy_sso";
CREATE TABLE IF NOT EXISTS "legacy_terasmyi_dummy_sso"."verification" (
    "_zh_tenant_id" UUID NOT NULL,
    "id" INTEGER NULL,
    "id_user" INTEGER NULL,
    "code" TEXT NULL,
    "expires_at" TIMESTAMPTZ NULL,
    "used" SMALLINT NULL,
    "created_at" TIMESTAMPTZ NULL
);
ALTER TABLE "legacy_terasmyi_dummy_sso"."verification" ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "rls_verification" ON "legacy_terasmyi_dummy_sso"."verification";
CREATE POLICY "rls_verification" ON "legacy_terasmyi_dummy_sso"."verification"
    USING ("_zh_tenant_id" = NULLIF(current_setting('app.current_tenant_id', true), '')::uuid);
