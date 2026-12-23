\set ON_ERROR_STOP on
BEGIN;
DO $$
DECLARE u1 BIGINT; u2 BIGINT; org BIGINT; plan UUID; lic UUID; seat UUID; d1 UUID; d2 UUID;
       us1 UUID; speriod UUID; cat BIGINT; work BIGINT; pub BIGINT; job BIGINT; cand BIGINT; ledger UUID; delivery UUID;
BEGIN
 INSERT INTO platform_user(full_name,email,user_type,account_status) VALUES ('Validation Candidate','phase34-candidate@example.test','CANDIDATE','ACTIVE') RETURNING user_id INTO u1;
 INSERT INTO platform_user(full_name,email,user_type,account_status) VALUES ('Validation Consultant','phase34-consultant@example.test','CONSULTANT','ACTIVE') RETURNING user_id INTO u2;
 INSERT INTO organisation(organisation_name,organisation_type) VALUES ('Phase34 Validation Org','EMPLOYER') RETURNING organisation_id INTO org;
 INSERT INTO subscription_plan(plan_code,plan_name,monthly_price,currency_code,max_users,max_devices_per_user,created_by,updated_by)
 VALUES ('PH34-TEST','Phase 3/4 test',1,'USD',1,1,'validation','validation') RETURNING plan_id INTO plan;
 INSERT INTO subscription_licence(organisation_id,plan_id,licence_status,max_users,max_devices_per_user,created_by,updated_by)
 VALUES(org,plan,'ACTIVE',1,1,'validation','validation') RETURNING licence_id INTO lic;
 INSERT INTO licence_seat(licence_id,user_id,seat_status,created_by,updated_by)
 VALUES(lic,u1,'ACTIVE','validation','validation') RETURNING seat_id INTO seat;
 BEGIN
  INSERT INTO licence_seat(licence_id,user_id,seat_status,created_by,updated_by)
  VALUES(lic,u2,'ACTIVE','validation','validation');
  RAISE EXCEPTION 'FAIL: second seat unexpectedly accepted';
 EXCEPTION WHEN check_violation THEN NULL; END;
 INSERT INTO registered_device(user_id,device_fingerprint_hash,created_by,updated_by) VALUES(u1,'hash-device-one','validation','validation') RETURNING device_id INTO d1;
 INSERT INTO registered_device(user_id,device_fingerprint_hash,created_by,updated_by) VALUES(u1,'hash-device-two','validation','validation') RETURNING device_id INTO d2;
 INSERT INTO user_session(user_id,session_token_hash,expires_at) VALUES(u1,repeat('a',64),now()+interval '1 day') RETURNING session_id INTO us1;
 INSERT INTO licence_session(seat_id,device_id,session_id,session_status,created_by,updated_by)
 VALUES(seat,d1,us1,'ACTIVE','validation','validation');
 BEGIN
  INSERT INTO user_session(user_id,session_token_hash,expires_at) VALUES(u1,repeat('b',64),now()+interval '1 day') RETURNING session_id INTO us1;
  INSERT INTO licence_session(seat_id,device_id,session_id,session_status,created_by,updated_by)
  VALUES(seat,d2,us1,'ACTIVE','validation','validation');
  RAISE EXCEPTION 'FAIL: second active device session unexpectedly accepted';
 EXCEPTION WHEN check_violation THEN NULL; END;
 INSERT INTO subscription_period(licence_id,starts_on,ends_on,period_status,created_by,updated_by)
 VALUES(lic,'2026-01-01','2026-01-31','ACTIVE','validation','validation') RETURNING period_id INTO speriod;
 BEGIN
  INSERT INTO subscription_period(licence_id,starts_on,ends_on,period_status,created_by,updated_by)
  VALUES(lic,'2026-01-15','2026-02-15','SCHEDULED','validation','validation');
  RAISE EXCEPTION 'FAIL: overlapping subscription period unexpectedly accepted';
 EXCEPTION WHEN exclusion_violation THEN NULL; END;
 INSERT INTO wallet(organisation_id,currency_code,created_by,updated_by) VALUES(org,'USD','validation','validation') RETURNING wallet_id INTO plan;
 INSERT INTO wallet_ledger_entry(wallet_id,entry_type,amount,currency_code,idempotency_key,created_by,updated_by)
 VALUES(plan,'RECHARGE',10,'USD','phase34-ledger-test','validation','validation') RETURNING ledger_entry_id INTO ledger;
 BEGIN
  UPDATE wallet_ledger_entry SET amount=11 WHERE ledger_entry_id=ledger;
  RAISE EXCEPTION 'FAIL: wallet ledger update unexpectedly accepted';
 EXCEPTION WHEN SQLSTATE '55000' THEN NULL; END;
 INSERT INTO notification_delivery(user_id,notification_type_code,channel_code,delivery_status,idempotency_key,created_by,updated_by)
 VALUES(u1,'VALIDATION','IN_APP','QUEUED','phase34-delivery-test','validation','validation') RETURNING delivery_id INTO delivery;
 BEGIN
  UPDATE notification_delivery SET delivery_status='SENT' WHERE delivery_id=delivery;
  RAISE EXCEPTION 'FAIL: notification delivery update unexpectedly accepted';
 EXCEPTION WHEN SQLSTATE '55000' THEN NULL; END;
 SELECT id INTO cat FROM reference_code WHERE reference_category_id=(SELECT id FROM reference_category WHERE category_code='EMPLOYMENT_TYPE') AND reference_code='FULL_TIME';
 SELECT id INTO work FROM reference_code WHERE reference_category_id=(SELECT id FROM reference_category WHERE category_code='WORK_TYPE') AND reference_code='REMOTE';
 SELECT id INTO pub FROM reference_code WHERE reference_category_id=(SELECT id FROM reference_category WHERE category_code='JOB_PUBLISH_STATUS') AND reference_code='DRAFT';
 INSERT INTO job_requirement(organisation_id,created_by_user_id,job_title,job_description,employment_type_code_id,work_type_code_id,publish_status_code_id,consultant_open,created_by,updated_by)
 VALUES(org,u1,'Consultant-open test','test',cat,work,pub,FALSE,'validation','validation') RETURNING id INTO job;
 BEGIN
  INSERT INTO sourcing_request(job_requirement_id,consultant_user_id,request_status,created_by,updated_by)
  VALUES(job,u2,'OPEN','validation','validation');
  RAISE EXCEPTION 'FAIL: closed consultant requirement unexpectedly accepted';
 EXCEPTION WHEN check_violation THEN NULL; END;
 UPDATE job_requirement SET consultant_open=TRUE WHERE id=job;
 INSERT INTO sourcing_request(job_requirement_id,consultant_user_id,request_status,created_by,updated_by)
 VALUES(job,u2,'OPEN','validation','validation');
 INSERT INTO candidate_profile(user_id,full_name,created_by,updated_by) VALUES(u1,'Validation Candidate','validation','validation') RETURNING id INTO cand;
 IF candidate_visible_to_requester(u1,u2) IS DISTINCT FROM TRUE THEN RAISE EXCEPTION 'FAIL: unblocked candidate unexpectedly hidden'; END IF;
 INSERT INTO user_block_list(blocker_user_id,blocked_user_id,block_status) VALUES(u1,u2,'ACTIVE');
 IF candidate_visible_to_requester(u1,u2) IS DISTINCT FROM FALSE THEN RAISE EXCEPTION 'FAIL: blocked requester can see candidate'; END IF;
 RAISE NOTICE 'PASS phase 3/4 focused checks: licence seat/device ceilings, period overlap, append-only ledger and delivery, consultant openness, blocking predicate';
END $$;
ROLLBACK;
