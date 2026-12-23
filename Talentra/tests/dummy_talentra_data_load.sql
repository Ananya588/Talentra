-- Idempotent dummy Talentra data for local dashboard/KPI testing.
-- All rows are explicitly marked as DEMO data and are safe to rerun.
-- This script intentionally COMMITs the dummy records.
\set ON_ERROR_STOP on
BEGIN;

DO $$
DECLARE
    v_user_id BIGINT;
    v_candidate_id BIGINT;
    v_organisation_id BIGINT;
    v_job_id BIGINT;
    v_status_id BIGINT;
    v_source_id BIGINT;
    v_publish_id BIGINT;
    v_employment_id BIGINT;
    v_work_id BIGINT;
    v_date_key INTEGER := 20261222;
    v_candidate_key BIGINT;
    v_job_key BIGINT;
    v_actor VARCHAR(150) := 'TALENTRA_DUMMY_DATA';
    v_email TEXT;
    v_source TEXT;
    v_status TEXT;
    v_candidate_id_loop BIGINT;
    v_index INTEGER;
BEGIN
    INSERT INTO mart_dim_date(date_key, calendar_date, calendar_year, calendar_quarter, calendar_month, week_of_year)
    VALUES (v_date_key, '2026-12-22', 2026, 4, 12, 52)
    ON CONFLICT (date_key) DO NOTHING;

    FOR v_index IN 1..3 LOOP
        v_email := format('talentra-demo-candidate-%s@example.test', v_index);

        INSERT INTO platform_user(full_name, email, user_type, account_status, email_verified)
        VALUES (format('Talentra Demo Candidate %s', v_index), v_email, 'CANDIDATE', 'ACTIVE', TRUE)
        ON CONFLICT DO NOTHING;

        SELECT user_id INTO v_user_id FROM platform_user WHERE lower(email) = lower(v_email);

        INSERT INTO candidate_profile(user_id, full_name, professional_headline, professional_summary, created_by, updated_by)
        VALUES (
            v_user_id,
            format('Talentra Demo Candidate %s', v_index),
            CASE WHEN v_index = 1 THEN 'Product designer looking for a new challenge' ELSE 'Experienced Talentra demo candidate' END,
            'Local-only demonstration profile for dashboard and KPI testing.',
            v_actor,
            v_actor
        )
        ON CONFLICT (user_id) WHERE deleted_at IS NULL DO UPDATE
            SET full_name = EXCLUDED.full_name,
                professional_headline = EXCLUDED.professional_headline,
                professional_summary = EXCLUDED.professional_summary,
                updated_at = CURRENT_TIMESTAMP,
                updated_by = v_actor
        RETURNING id INTO v_candidate_id;

        IF v_index = 1 THEN
            v_candidate_id_loop := v_candidate_id;
        END IF;
    END LOOP;

    SELECT organisation_id INTO v_organisation_id
    FROM organisation
    WHERE organisation_name = 'Talentra Demo Company';

    IF v_organisation_id IS NULL THEN
        INSERT INTO organisation(organisation_name, organisation_type, organisation_status)
        VALUES ('Talentra Demo Company', 'EMPLOYER', 'ACTIVE')
        RETURNING organisation_id INTO v_organisation_id;
    ELSE
        UPDATE organisation SET organisation_status = 'ACTIVE', updated_at = CURRENT_TIMESTAMP
        WHERE organisation_id = v_organisation_id;
    END IF;

    SELECT r.id INTO v_employment_id FROM reference_code r JOIN reference_category c ON c.id = r.reference_category_id
    WHERE c.category_code = 'EMPLOYMENT_TYPE' AND r.reference_code = 'FULL_TIME';
    SELECT r.id INTO v_work_id FROM reference_code r JOIN reference_category c ON c.id = r.reference_category_id
    WHERE c.category_code = 'WORK_TYPE' AND r.reference_code = 'REMOTE';
    SELECT r.id INTO v_publish_id FROM reference_code r JOIN reference_category c ON c.id = r.reference_category_id
    WHERE c.category_code = 'JOB_PUBLISH_STATUS' AND r.reference_code = 'PUBLISHED';

    SELECT id INTO v_job_id FROM job_requirement
    WHERE organisation_id = v_organisation_id AND job_title = 'Talentra Demo Product Designer';

    IF v_job_id IS NULL THEN
        SELECT user_id INTO v_user_id FROM platform_user WHERE email = 'talentra-demo-candidate-1@example.test';
        INSERT INTO job_requirement(
            organisation_id, created_by_user_id, job_title, job_description,
            employment_type_code_id, work_type_code_id, publish_status_code_id,
            published_at, content_language_id, created_by, updated_by
        )
        VALUES (
            v_organisation_id, v_user_id, 'Talentra Demo Product Designer',
            'A local demonstration role used to verify Talentra jobs, applications and KPI dashboards.',
            v_employment_id, v_work_id, v_publish_id, CURRENT_TIMESTAMP,
            (SELECT id FROM language ORDER BY id LIMIT 1), v_actor, v_actor
        )
        RETURNING id INTO v_job_id;
    END IF;

    FOR v_index IN 1..3 LOOP
        SELECT cp.id INTO v_candidate_id
        FROM candidate_profile cp
        JOIN platform_user pu ON pu.user_id = cp.user_id
        WHERE pu.email = format('talentra-demo-candidate-%s@example.test', v_index);

        SELECT r.id INTO v_status_id FROM reference_code r JOIN reference_category c ON c.id = r.reference_category_id
        WHERE c.category_code = 'APPLICATION_STATUS'
          AND r.reference_code = CASE v_index WHEN 1 THEN 'APPLIED' WHEN 2 THEN 'SHORTLISTED' ELSE 'JOINED' END;
        SELECT r.id INTO v_source_id FROM reference_code r JOIN reference_category c ON c.id = r.reference_category_id
        WHERE c.category_code = 'APPLICATION_SOURCE'
          AND r.reference_code = CASE v_index WHEN 1 THEN 'DIRECT' WHEN 2 THEN 'REFERRAL' ELSE 'SOURCED' END;

        SELECT user_id INTO v_user_id FROM platform_user
        WHERE email = format('talentra-demo-candidate-%s@example.test', v_index);

        INSERT INTO job_application(
            job_requirement_id, candidate_profile_id, application_status_code_id,
            source_code_id, applied_at, created_by, updated_by
        )
        VALUES (v_job_id, v_candidate_id, v_status_id, v_source_id, CURRENT_TIMESTAMP, v_actor, v_actor)
        ON CONFLICT (job_requirement_id, candidate_profile_id) WHERE deleted_at IS NULL DO UPDATE
            SET application_status_code_id = EXCLUDED.application_status_code_id,
                source_code_id = EXCLUDED.source_code_id,
                updated_at = CURRENT_TIMESTAMP,
                updated_by = v_actor;

        INSERT INTO mart_dim_candidate(candidate_profile_id, candidate_segment, effective_from, is_current)
        VALUES (v_candidate_id, 'DEMO', '2026-12-22T00:00:00+05:30', TRUE)
        ON CONFLICT (candidate_profile_id, effective_from) DO NOTHING;
        SELECT candidate_key INTO v_candidate_key FROM mart_dim_candidate
        WHERE candidate_profile_id = v_candidate_id AND is_current;

        INSERT INTO mart_dim_job(job_requirement_id, job_category_code, work_type_code, effective_from, is_current)
        VALUES (v_job_id, 'DEMO_PRODUCT', 'REMOTE', '2026-12-22T00:00:00+05:30', TRUE)
        ON CONFLICT (job_requirement_id, effective_from) DO NOTHING;
        SELECT job_key INTO v_job_key FROM mart_dim_job
        WHERE job_requirement_id = v_job_id AND is_current;

        v_source := CASE v_index WHEN 1 THEN 'DIRECT' WHEN 2 THEN 'REFERRAL' ELSE 'SOURCED' END;
        v_status := CASE v_index WHEN 1 THEN 'APPLIED' WHEN 2 THEN 'SHORTLISTED' ELSE 'JOINED' END;
        INSERT INTO mart_fact_application(
            date_key, candidate_key, job_key, application_source_code,
            application_status_code, application_count, created_by, updated_by
        )
        VALUES (v_date_key, v_candidate_key, v_job_key, v_source, v_status, 1, v_actor, v_actor)
        ON CONFLICT (date_key, candidate_key, job_key, application_source_code) DO UPDATE
            SET application_status_code = EXCLUDED.application_status_code,
                updated_at = CURRENT_TIMESTAMP,
                updated_by = v_actor;
    END LOOP;

    SELECT job_key INTO v_job_key FROM mart_dim_job WHERE job_requirement_id = v_job_id AND is_current;
    INSERT INTO mart_fact_hire_funnel(date_key, job_key, stage_code, candidate_count)
    VALUES (v_date_key, v_job_key, 'APPLIED', 3),
           (v_date_key, v_job_key, 'SHORTLISTED', 2),
           (v_date_key, v_job_key, 'JOINED', 1)
    ON CONFLICT (date_key, job_key, stage_code) DO UPDATE
        SET candidate_count = EXCLUDED.candidate_count, refreshed_at = CURRENT_TIMESTAMP;

    INSERT INTO mart_aggregate_refresh(aggregate_name, refreshed_at, source_watermark, refresh_status, row_count)
    VALUES ('TALENTRA_DUMMY_KPI', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'SUCCEEDED', 3)
    ON CONFLICT (aggregate_name) DO UPDATE
        SET refreshed_at = CURRENT_TIMESTAMP, source_watermark = CURRENT_TIMESTAMP,
            refresh_status = 'SUCCEEDED', row_count = 3, error_summary = NULL;
END $$;

COMMIT;
