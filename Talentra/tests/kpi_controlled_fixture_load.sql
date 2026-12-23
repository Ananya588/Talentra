-- Controlled KPI fixture for talentra_db.
-- This script intentionally COMMITs analytics-only test data.
-- It does not create platform users, candidates, jobs or applications.
\set ON_ERROR_STOP on
BEGIN;

DO $$
DECLARE
    v_candidate_key BIGINT;
    v_job_key BIGINT;
    v_date_key INTEGER := 20990115;
    v_run_actor VARCHAR(150) := 'KPI_CONTROLLED_TEST_2026_12_22';
BEGIN
    INSERT INTO mart_dim_date
        (date_key, calendar_date, calendar_year, calendar_quarter, calendar_month, week_of_year)
    VALUES (v_date_key, '2099-01-15', 2099, 1, 1, 3)
    ON CONFLICT (date_key) DO UPDATE
        SET calendar_date = EXCLUDED.calendar_date,
            calendar_year = EXCLUDED.calendar_year,
            calendar_quarter = EXCLUDED.calendar_quarter,
            calendar_month = EXCLUDED.calendar_month,
            week_of_year = EXCLUDED.week_of_year;

    INSERT INTO mart_dim_candidate
        (candidate_profile_id, candidate_segment, effective_from, is_current)
    VALUES (990001, 'KPI_CONTROLLED_TEST', '2099-01-01T00:00:00Z', TRUE)
    ON CONFLICT (candidate_profile_id, effective_from) DO UPDATE
        SET candidate_segment = EXCLUDED.candidate_segment,
            is_current = TRUE
    RETURNING candidate_key INTO v_candidate_key;

    INSERT INTO mart_dim_job
        (job_requirement_id, job_category_code, work_type_code, effective_from, is_current)
    VALUES (990001, 'KPI_CONTROLLED_TEST', 'REMOTE', '2099-01-01T00:00:00Z', TRUE)
    ON CONFLICT (job_requirement_id, effective_from) DO UPDATE
        SET job_category_code = EXCLUDED.job_category_code,
            work_type_code = EXCLUDED.work_type_code,
            is_current = TRUE
    RETURNING job_key INTO v_job_key;

    INSERT INTO mart_fact_application
        (date_key, candidate_key, job_key, application_source_code, application_status_code,
         application_count, created_by, updated_by)
    VALUES
        (v_date_key, v_candidate_key, v_job_key, 'KPI_TEST_DIRECT',   'APPLIED',    1, v_run_actor, v_run_actor),
        (v_date_key, v_candidate_key, v_job_key, 'KPI_TEST_REFERRAL', 'SHORTLISTED', 1, v_run_actor, v_run_actor),
        (v_date_key, v_candidate_key, v_job_key, 'KPI_TEST_SOURCED',  'JOINED',     1, v_run_actor, v_run_actor)
    ON CONFLICT (date_key, candidate_key, job_key, application_source_code) DO UPDATE
        SET application_status_code = EXCLUDED.application_status_code,
            application_count = 1,
            updated_at = CURRENT_TIMESTAMP,
            updated_by = v_run_actor;

    INSERT INTO mart_fact_hire_funnel
        (date_key, job_key, stage_code, candidate_count)
    VALUES
        (v_date_key, v_job_key, 'APPLIED', 3),
        (v_date_key, v_job_key, 'SHORTLISTED', 2),
        (v_date_key, v_job_key, 'JOINED', 1)
    ON CONFLICT (date_key, job_key, stage_code) DO UPDATE
        SET candidate_count = EXCLUDED.candidate_count,
            refreshed_at = CURRENT_TIMESTAMP;

    INSERT INTO mart_aggregate_refresh
        (aggregate_name, refreshed_at, source_watermark, refresh_status, row_count)
    VALUES ('KPI_CONTROLLED_TEST', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'SUCCEEDED', 3)
    ON CONFLICT (aggregate_name) DO UPDATE
        SET refreshed_at = CURRENT_TIMESTAMP,
            source_watermark = CURRENT_TIMESTAMP,
            refresh_status = 'SUCCEEDED',
            row_count = 3,
            error_summary = NULL;
END $$;

COMMIT;
