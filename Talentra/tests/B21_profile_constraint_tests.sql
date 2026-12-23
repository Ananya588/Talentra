-- B21 test pack. Run only after 004_profile_schema_and_constraints.sql succeeds.
-- All test data is rolled back. A successful run prints B21 PASS notices.
BEGIN;
DO $$
DECLARE profile_id BIGINT; contact_type_id BIGINT; language_id_value BIGINT; validation_user_id BIGINT;
        update_blocked BOOLEAN := FALSE;
BEGIN
 IF (SELECT COUNT(*) FROM information_schema.tables WHERE table_schema=current_schema() AND table_name IN (
   'candidate_profile','candidate_contact','candidate_education','candidate_experience','candidate_skill',
   'candidate_language','candidate_project','candidate_resume','candidate_resume_version','resume_template',
   'candidate_assessment','candidate_course_enrolment','profile_completion','profile_view_history','candidate_activity_log'
 )) <> 15 THEN RAISE EXCEPTION 'FAIL: expected all 15 Profile tables'; END IF;
 RAISE NOTICE 'PASS: all 15 Profile tables exist';
 INSERT INTO platform_user(full_name,email,user_type,account_status)
 VALUES ('B21 Test User','b21-test@example.test','CANDIDATE','ACTIVE')
 RETURNING user_id INTO validation_user_id;
 INSERT INTO candidate_profile(user_id,full_name,created_by,updated_by)
 VALUES (validation_user_id,'B21 Test Candidate','test','test') RETURNING id INTO profile_id;
 RAISE NOTICE 'PASS: valid candidate_profile inserted (id=%)',profile_id;
 INSERT INTO profile_completion(candidate_profile_id,completion_percentage,scoring_version,calculated_at,created_by,updated_by)
 VALUES(profile_id,50,'test-v1',CURRENT_TIMESTAMP,'test','test');

 BEGIN
   INSERT INTO candidate_profile(user_id,full_name,created_by,updated_by)
   VALUES (validation_user_id,'Duplicate Active Candidate','test','test');
   RAISE EXCEPTION 'FAIL: duplicate active user profile was accepted';
 EXCEPTION WHEN unique_violation THEN RAISE NOTICE 'PASS: duplicate active profile rejected';
 END;

 BEGIN
   INSERT INTO profile_completion(candidate_profile_id,completion_percentage,scoring_version,calculated_at,created_by,updated_by)
   VALUES(profile_id,101,'test-v1',CURRENT_TIMESTAMP,'test','test');
   RAISE EXCEPTION 'FAIL: completion percentage > 100 was accepted';
 EXCEPTION WHEN check_violation THEN RAISE NOTICE 'PASS: completion percentage > 100 rejected';
 END;

 BEGIN
   INSERT INTO candidate_language(candidate_profile_id,language_id,can_read,can_write,can_speak,created_by,updated_by)
   SELECT profile_id,id,FALSE,FALSE,FALSE,'test','test' FROM language LIMIT 1;
   RAISE EXCEPTION 'FAIL: language with no ability was accepted';
 EXCEPTION WHEN check_violation THEN RAISE NOTICE 'PASS: language with no ability rejected';
 END;

 BEGIN
   UPDATE profile_completion SET completion_percentage=10 WHERE candidate_profile_id=profile_id;
 EXCEPTION WHEN SQLSTATE 'P0001' THEN
   update_blocked := TRUE;
 END;
 IF NOT update_blocked THEN
   RAISE EXCEPTION 'FAIL: append-only snapshot update was accepted';
 END IF;
 RAISE NOTICE 'PASS: profile_completion update blocked with SQLSTATE P0001';
END $$;
ROLLBACK;
