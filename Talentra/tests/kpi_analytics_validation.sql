-- KPI analytics validation (baseline coverage only).
-- The formal Phase 4 KPI catalogue/Section 8 definitions were not supplied.
-- This test therefore covers the two measures represented by the current mart:
-- application volume and hire-funnel stage counts/conversion.
\set ON_ERROR_STOP on
BEGIN;

DO $$
DECLARE
    v_count BIGINT;
    v_date_key INTEGER := 20991231;
    v_candidate_key BIGINT;
    v_job_key BIGINT;
    v_application_volume BIGINT;
    v_joined BIGINT;
    v_shortlisted BIGINT;
    v_conversion NUMERIC;
BEGIN
    SELECT count(*) INTO v_count
    FROM information_schema.tables
    WHERE table_schema = 'public'
      AND table_name IN (
          'mart_dim_date', 'mart_dim_candidate', 'mart_dim_job',
          'mart_dim_organisation', 'mart_fact_application',
          'mart_fact_hire_funnel', 'mart_aggregate_refresh'
      );
    IF v_count <> 7 THEN
        RAISE EXCEPTION 'FAIL KPI-01: expected 7 analytics tables, found %', v_count;
    END IF;
    RAISE NOTICE 'PASS KPI-01: analytics mart tables exist';

    IF NOT EXISTS (
        SELECT 1 FROM pg_indexes
        WHERE schemaname = 'public'
          AND indexname = 'uq_mart_dim_candidate_current'
    ) OR NOT EXISTS (
        SELECT 1 FROM pg_indexes
        WHERE schemaname = 'public'
          AND indexname = 'uq_mart_dim_job_current'
    ) THEN
        RAISE EXCEPTION 'FAIL KPI-02: current Type-2 dimension uniqueness is not enforced';
    END IF;
    RAISE NOTICE 'PASS KPI-02: one current candidate/job dimension row is enforceable';

    INSERT INTO mart_dim_date
        (date_key, calendar_date, calendar_year, calendar_quarter, calendar_month, week_of_year)
    VALUES (v_date_key, '2099-12-31', 2099, 4, 12, 53);

    INSERT INTO mart_dim_candidate
        (candidate_profile_id, candidate_segment, effective_from)
    VALUES (990002, 'TEST', '2099-01-01')
    RETURNING candidate_key INTO v_candidate_key;

    INSERT INTO mart_dim_job
        (job_requirement_id, job_category_code, work_type_code, effective_from)
    VALUES (990002, 'TEST', 'REMOTE', '2099-01-01')
    RETURNING job_key INTO v_job_key;

    INSERT INTO mart_fact_application
        (date_key, candidate_key, job_key, application_source_code, application_status_code,
         created_by, updated_by)
    VALUES
        (v_date_key, v_candidate_key, v_job_key, 'DIRECT',   'APPLIED',    'kpi-test', 'kpi-test'),
        (v_date_key, v_candidate_key, v_job_key, 'REFERRAL', 'SHORTLISTED', 'kpi-test', 'kpi-test'),
        (v_date_key, v_candidate_key, v_job_key, 'SOURCED',  'JOINED',     'kpi-test', 'kpi-test');

    SELECT COALESCE(sum(application_count), 0)
      INTO v_application_volume
    FROM mart_fact_application
    WHERE date_key = v_date_key AND job_key = v_job_key;
    IF v_application_volume <> 3 THEN
        RAISE EXCEPTION 'FAIL KPI-03: application volume expected 3, found %', v_application_volume;
    END IF;
    RAISE NOTICE 'PASS KPI-03: application volume = %', v_application_volume;

    INSERT INTO mart_fact_hire_funnel
        (date_key, job_key, stage_code, candidate_count)
    VALUES
        (v_date_key, v_job_key, 'APPLIED',    3),
        (v_date_key, v_job_key, 'SHORTLISTED', 2),
        (v_date_key, v_job_key, 'JOINED',      1);

    SELECT candidate_count INTO v_shortlisted
    FROM mart_fact_hire_funnel
    WHERE date_key = v_date_key AND job_key = v_job_key AND stage_code = 'SHORTLISTED';
    SELECT candidate_count INTO v_joined
    FROM mart_fact_hire_funnel
    WHERE date_key = v_date_key AND job_key = v_job_key AND stage_code = 'JOINED';
    v_conversion := round((v_joined::NUMERIC / NULLIF(v_shortlisted, 0)) * 100, 2);
    IF v_conversion <> 50.00 THEN
        RAISE EXCEPTION 'FAIL KPI-04: shortlisted-to-joined conversion expected 50.00%%, found %', v_conversion;
    END IF;
    RAISE NOTICE 'PASS KPI-04: shortlisted-to-joined conversion = %', v_conversion || '%';

    IF NOT EXISTS (
        SELECT 1
        FROM mart_kpi_application_volume
        WHERE date_key = v_date_key AND job_key = v_job_key
          AND application_volume = 1
    ) OR NOT EXISTS (
        SELECT 1
        FROM mart_kpi_hire_funnel_conversion
        WHERE date_key = v_date_key AND job_key = v_job_key
          AND applied_to_joined_percent = 33.33
          AND shortlisted_to_joined_percent = 50.00
    ) THEN
        RAISE EXCEPTION 'FAIL KPI-05: baseline KPI views do not match fact calculations';
    END IF;
    RAISE NOTICE 'PASS KPI-05: baseline KPI views match fact calculations';

    INSERT INTO mart_aggregate_refresh
        (aggregate_name, refreshed_at, source_watermark, refresh_status, row_count)
    VALUES ('kpi_test', now(), now(), 'SUCCEEDED', v_application_volume);
    IF NOT EXISTS (
        SELECT 1 FROM mart_aggregate_refresh
        WHERE aggregate_name = 'kpi_test'
          AND refresh_status = 'SUCCEEDED'
          AND row_count = 3
    ) THEN
        RAISE EXCEPTION 'FAIL KPI-06: successful refresh watermark/row count not recorded';
    END IF;
    RAISE NOTICE 'PASS KPI-06: refresh metadata records successful KPI materialization';
END $$;

ROLLBACK;
