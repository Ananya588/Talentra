-- B22: Jobs & Applications positive/negative constraint tests.
-- Prerequisites: 001-003 already executed; 004 Profile and 005 Jobs SQL executed successfully.
-- Test rows are rolled back. Run once per validation attempt.
BEGIN;
DO $$
DECLARE
  v_profile_id BIGINT;
  v_requirement_id BIGINT;
  v_status_id BIGINT;
  v_publish_id BIGINT;
  v_employment_id BIGINT;
  v_work_id BIGINT;
  v_wrong_category_id BIGINT;
  v_user_id BIGINT;
  v_organisation_id BIGINT;
  v_count INTEGER;
BEGIN
  SELECT COUNT(*) INTO v_count FROM information_schema.tables
   WHERE table_schema='public' AND table_name = ANY(ARRAY[
    'job_requirement','job_position','job_requirement_location','job_requirement_skill',
    'job_questionnaire','questionnaire_question','questionnaire_option','job_application',
    'application_status_history','candidate_job_search_history','job_shortlist_history',
    'job_bookmark_history','candidate_questionnaire_response','candidate_questionnaire_answer',
    'candidate_questionnaire_answer_option']);
  IF v_count <> 15 THEN RAISE EXCEPTION 'FAIL: expected 15 Jobs & Applications tables, found %',v_count; END IF;
  RAISE NOTICE 'PASS: all 15 Jobs & Applications tables exist';

  INSERT INTO platform_user(full_name,email,user_type,account_status)
  VALUES ('B22 Test User','b22-test@example.test','CANDIDATE','ACTIVE')
  RETURNING user_id INTO v_user_id;
  INSERT INTO organisation(organisation_name,organisation_type)
  VALUES ('B22 Test Organisation','EMPLOYER')
  RETURNING organisation_id INTO v_organisation_id;

  INSERT INTO candidate_profile(user_id,full_name,created_by,updated_by)
  VALUES(v_user_id,'B22 Test Candidate','B22 test','B22 test') RETURNING id INTO v_profile_id;

  SELECT r.id INTO v_status_id FROM reference_code r JOIN reference_category c ON c.id=r.reference_category_id
   WHERE c.category_code='APPLICATION_STATUS' AND r.reference_code='APPLIED';
  SELECT r.id INTO v_publish_id FROM reference_code r JOIN reference_category c ON c.id=r.reference_category_id
   WHERE c.category_code='JOB_PUBLISH_STATUS' AND r.reference_code='DRAFT';
  SELECT r.id INTO v_employment_id FROM reference_code r JOIN reference_category c ON c.id=r.reference_category_id
   WHERE c.category_code='EMPLOYMENT_TYPE' AND r.reference_code='FULL_TIME';
  SELECT r.id INTO v_work_id FROM reference_code r JOIN reference_category c ON c.id=r.reference_category_id
   WHERE c.category_code='WORK_TYPE' AND r.reference_code='REMOTE';
  SELECT r.id INTO v_wrong_category_id FROM reference_code r JOIN reference_category c ON c.id=r.reference_category_id
   WHERE c.category_code='APPLICATION_STATUS' AND r.reference_code='APPLIED';
  IF v_status_id IS NULL OR v_publish_id IS NULL OR v_employment_id IS NULL OR v_work_id IS NULL THEN
    RAISE EXCEPTION 'FAIL: required lookup codes are missing; check seed scripts and 005';
  END IF;

  INSERT INTO job_requirement(organisation_id,created_by_user_id,job_title,job_description,
    employment_type_code_id,work_type_code_id,publish_status_code_id,created_by,updated_by)
  VALUES(v_organisation_id,v_user_id,'B22 Test Role','Temporary validation requirement',v_employment_id,v_work_id,v_publish_id,'B22 test','B22 test')
  RETURNING id INTO v_requirement_id;
  RAISE NOTICE 'PASS: valid job requirement inserted (id=%)',v_requirement_id;

  INSERT INTO job_application(job_requirement_id,candidate_profile_id,application_status_code_id,created_by,updated_by)
  VALUES(v_requirement_id,v_profile_id,v_status_id,'B22 test','B22 test');
  RAISE NOTICE 'PASS: valid job application inserted';

  BEGIN
    INSERT INTO job_position(job_requirement_id,position_title,vacancy_count,sort_order,created_by,updated_by)
    VALUES(v_requirement_id,'Invalid zero vacancy',0,1,'B22 test','B22 test');
    RAISE EXCEPTION 'FAIL: zero vacancy count was accepted';
  EXCEPTION WHEN check_violation THEN RAISE NOTICE 'PASS: zero vacancy count rejected';
  END;

  BEGIN
    INSERT INTO job_application(job_requirement_id,candidate_profile_id,application_status_code_id,created_by,updated_by)
    VALUES(v_requirement_id,v_profile_id,v_status_id,'B22 test','B22 test');
    RAISE EXCEPTION 'FAIL: duplicate active application was accepted';
  EXCEPTION WHEN unique_violation THEN RAISE NOTICE 'PASS: duplicate active application rejected';
  END;

  BEGIN
    INSERT INTO job_requirement(organisation_id,created_by_user_id,job_title,job_description,
      employment_type_code_id,work_type_code_id,publish_status_code_id,created_by,updated_by)
    VALUES(v_organisation_id,v_user_id,'Wrong lookup category','Must fail',v_status_id,v_work_id,v_publish_id,'B22 test','B22 test');
    RAISE EXCEPTION 'FAIL: reference code from wrong category was accepted';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM LIKE 'FAIL:%' THEN RAISE; END IF;
    RAISE NOTICE 'PASS: wrong reference category rejected';
  END;

  BEGIN
    INSERT INTO job_requirement(organisation_id,created_by_user_id,job_title,job_description,
      employment_type_code_id,work_type_code_id,publish_status_code_id,salary_min_amount,salary_currency_code,created_by,updated_by)
    VALUES(v_organisation_id,v_user_id,'Invalid salary','Must fail',v_employment_id,v_work_id,v_publish_id,-1,'INR','B22 test','B22 test');
    RAISE EXCEPTION 'FAIL: negative salary was accepted';
  EXCEPTION WHEN check_violation THEN RAISE NOTICE 'PASS: negative salary rejected';
  END;
END $$;
ROLLBACK;
