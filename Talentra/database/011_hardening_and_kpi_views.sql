-- Talentra post-schema hardening and baseline KPI views.
-- Run after database/010_phase4_notifications_shared_analytics.sql.
-- This migration is intentionally additive. Validate existing rows before
-- applying it to a non-empty database.
BEGIN;

-- Complete cross-module referential integrity that could not be declared in
-- the earlier phase files because the referenced tables were created later.
ALTER TABLE candidate_profile
    ADD CONSTRAINT fk_candidate_profile_user
    FOREIGN KEY (user_id) REFERENCES platform_user(user_id)
    ON UPDATE RESTRICT ON DELETE RESTRICT;

ALTER TABLE profile_view_history
    ADD CONSTRAINT fk_profile_view_history_viewer
    FOREIGN KEY (viewer_user_id) REFERENCES platform_user(user_id)
    ON UPDATE RESTRICT ON DELETE RESTRICT;

ALTER TABLE candidate_activity_log
    ADD CONSTRAINT fk_candidate_activity_actor
    FOREIGN KEY (actor_user_id) REFERENCES platform_user(user_id)
    ON UPDATE RESTRICT ON DELETE RESTRICT;

ALTER TABLE job_requirement
    ADD CONSTRAINT fk_job_requirement_organisation
    FOREIGN KEY (organisation_id) REFERENCES organisation(organisation_id)
    ON UPDATE RESTRICT ON DELETE RESTRICT,
    ADD CONSTRAINT fk_job_requirement_creator
    FOREIGN KEY (created_by_user_id) REFERENCES platform_user(user_id)
    ON UPDATE RESTRICT ON DELETE RESTRICT;

ALTER TABLE application_status_history
    ADD CONSTRAINT fk_application_status_history_actor
    FOREIGN KEY (changed_by_user_id) REFERENCES platform_user(user_id)
    ON UPDATE RESTRICT ON DELETE RESTRICT;

ALTER TABLE job_shortlist_history
    ADD CONSTRAINT fk_job_shortlist_history_actor
    FOREIGN KEY (actor_user_id) REFERENCES platform_user(user_id)
    ON UPDATE RESTRICT ON DELETE RESTRICT;

ALTER TABLE job_bookmark_history
    ADD CONSTRAINT fk_job_bookmark_history_organisation
    FOREIGN KEY (organisation_id) REFERENCES organisation(organisation_id)
    ON UPDATE RESTRICT ON DELETE RESTRICT,
    ADD CONSTRAINT fk_job_bookmark_history_actor
    FOREIGN KEY (actor_user_id) REFERENCES platform_user(user_id)
    ON UPDATE RESTRICT ON DELETE RESTRICT;

-- A child has one immediate parent in the organisation hierarchy. The
-- existing cycle trigger remains responsible for transitive cycle prevention.
CREATE UNIQUE INDEX uq_organisation_hierarchy_child_parent
    ON organisation_hierarchy(child_organisation_id);

-- Resume versions are immutable history. Corrections must create a new
-- version rather than altering or deleting an existing file record.
CREATE OR REPLACE FUNCTION reject_resume_version_mutation()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    RAISE EXCEPTION 'candidate_resume_version is immutable history'
        USING ERRCODE = '55000';
END;
$$;

CREATE TRIGGER trg_candidate_resume_version_append_only
    BEFORE UPDATE OR DELETE ON candidate_resume_version
    FOR EACH ROW EXECUTE FUNCTION reject_resume_version_mutation();

-- A questionnaire response can only refer to a questionnaire belonging to
-- the same job as its application, and the candidate must match as well.
CREATE OR REPLACE FUNCTION enforce_questionnaire_response_consistency()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
    response_job_id BIGINT;
    application_job_id BIGINT;
    application_candidate_id BIGINT;
BEGIN
    IF NEW.job_application_id IS NULL THEN
        RETURN NEW;
    END IF;

    SELECT q.job_requirement_id
      INTO response_job_id
    FROM job_questionnaire q
    WHERE q.id = NEW.job_questionnaire_id;

    SELECT a.job_requirement_id, a.candidate_profile_id
      INTO application_job_id, application_candidate_id
    FROM job_application a
    WHERE a.id = NEW.job_application_id;

    IF response_job_id IS DISTINCT FROM application_job_id
       OR NEW.candidate_profile_id IS DISTINCT FROM application_candidate_id THEN
        RAISE EXCEPTION 'questionnaire response does not match its application'
            USING ERRCODE = '23514';
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_questionnaire_response_consistency
    BEFORE INSERT OR UPDATE OF job_questionnaire_id, candidate_profile_id, job_application_id
    ON candidate_questionnaire_response
    FOR EACH ROW EXECUTE FUNCTION enforce_questionnaire_response_consistency();

-- Baseline KPI views. These are deliberately based only on the facts that
-- currently exist; they do not claim to be the missing official KPI catalogue.
CREATE OR REPLACE VIEW mart_kpi_application_volume AS
SELECT
    f.date_key,
    f.job_key,
    f.application_source_code,
    f.application_status_code,
    SUM(f.application_count)::BIGINT AS application_volume
FROM mart_fact_application f
GROUP BY f.date_key, f.job_key, f.application_source_code, f.application_status_code;

CREATE OR REPLACE VIEW mart_kpi_hire_funnel_conversion AS
SELECT
    f.date_key,
    f.job_key,
    MAX(f.candidate_count) FILTER (WHERE f.stage_code = 'APPLIED') AS applied_candidates,
    MAX(f.candidate_count) FILTER (WHERE f.stage_code = 'SHORTLISTED') AS shortlisted_candidates,
    MAX(f.candidate_count) FILTER (WHERE f.stage_code = 'JOINED') AS joined_candidates,
    ROUND(
        100.0 * MAX(f.candidate_count) FILTER (WHERE f.stage_code = 'JOINED')
        / NULLIF(MAX(f.candidate_count) FILTER (WHERE f.stage_code = 'APPLIED'), 0),
        2
    ) AS applied_to_joined_percent,
    ROUND(
        100.0 * MAX(f.candidate_count) FILTER (WHERE f.stage_code = 'JOINED')
        / NULLIF(MAX(f.candidate_count) FILTER (WHERE f.stage_code = 'SHORTLISTED'), 0),
        2
    ) AS shortlisted_to_joined_percent
FROM mart_fact_hire_funnel f
GROUP BY f.date_key, f.job_key;

COMMIT;
