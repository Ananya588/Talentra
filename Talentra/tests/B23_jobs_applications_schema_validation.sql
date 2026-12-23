-- B23: Jobs & Applications keys/constraints validation and Phase 1 schema checks.
-- Run after database/005...sql and tests/B22...sql succeed. This script is read-only.
DO $$
DECLARE v_count INTEGER; v_missing TEXT;
BEGIN
  SELECT COUNT(*) INTO v_count FROM information_schema.tables
   WHERE table_schema='public' AND table_name = ANY(ARRAY[
    'job_requirement','job_position','job_requirement_location','job_requirement_skill',
    'job_questionnaire','questionnaire_question','questionnaire_option','job_application',
    'application_status_history','candidate_job_search_history','job_shortlist_history',
    'job_bookmark_history','candidate_questionnaire_response','candidate_questionnaire_answer',
    'candidate_questionnaire_answer_option']);
  IF v_count<>15 THEN RAISE EXCEPTION 'FAIL B23: expected 15 Jobs & Applications tables; found %',v_count; END IF;
  RAISE NOTICE 'PASS B23: all 15 Jobs & Applications tables exist';

  SELECT string_agg(t.table_name, ', ') INTO v_missing
  FROM unnest(ARRAY['job_requirement','job_position','job_requirement_location','job_requirement_skill',
    'job_questionnaire','questionnaire_question','questionnaire_option','job_application',
    'application_status_history','candidate_job_search_history','job_shortlist_history',
    'job_bookmark_history','candidate_questionnaire_response','candidate_questionnaire_answer',
    'candidate_questionnaire_answer_option']) AS t(table_name)
  WHERE NOT EXISTS (SELECT 1 FROM information_schema.table_constraints c
    WHERE c.table_schema='public' AND c.table_name=t.table_name AND c.constraint_type='PRIMARY KEY');
  IF v_missing IS NOT NULL THEN RAISE EXCEPTION 'FAIL B23: missing primary keys on %',v_missing; END IF;
  RAISE NOTICE 'PASS B23: every Jobs & Applications table has a primary key';

  IF NOT EXISTS (SELECT 1 FROM pg_indexes WHERE schemaname='public' AND indexname='uq_job_application_active_candidate_requirement')
    THEN RAISE EXCEPTION 'FAIL B23: active application uniqueness index missing'; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_indexes WHERE schemaname='public' AND indexname='uq_job_requirement_primary_location')
    THEN RAISE EXCEPTION 'FAIL B23: primary location uniqueness index missing'; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_indexes WHERE schemaname='public' AND indexname='uq_questionnaire_response_candidate_questionnaire_app')
    THEN RAISE EXCEPTION 'FAIL B23: questionnaire response uniqueness index missing'; END IF;
  RAISE NOTICE 'PASS B23: required partial/functional uniqueness indexes exist';

  IF (SELECT COUNT(*) FROM pg_trigger WHERE NOT tgisinternal AND tgname IN (
    'trg_application_status_history_append_only','trg_candidate_search_history_append_only',
    'trg_job_shortlist_history_append_only','trg_job_bookmark_history_append_only',
    'trg_questionnaire_response_immutable','trg_questionnaire_answer_immutable',
    'trg_questionnaire_answer_option_immutable')) <> 7
    THEN RAISE EXCEPTION 'FAIL B23: one or more append-only/immutability triggers are missing'; END IF;
  RAISE NOTICE 'PASS B23: append-only and submitted-response immutability triggers exist';

  IF (SELECT COUNT(*) FROM reference_category WHERE category_code IN (
    'JOB_PUBLISH_STATUS','APPLICATION_STATUS','APPLICATION_SOURCE','QUESTION_TYPE',
    'QUESTIONNAIRE_STAGE','QUESTIONNAIRE_RESPONSE_STATUS','SHORTLIST_ACTION','BOOKMARK_ACTION')) <> 8
    THEN RAISE EXCEPTION 'FAIL B23: required Jobs & Applications lookup categories missing'; END IF;
  RAISE NOTICE 'PASS B23: Jobs & Applications lookup categories exist';
  RAISE NOTICE 'B23 CATALOGUE VALIDATION PASSED. Save this output as evidence; complete the sign-off checklist in the master document.';
END $$;
