-- TALENTRA B22 IMPLEMENTATION BASELINE: JOBS & APPLICATIONS TABLES + KEYS/CONSTRAINTS
-- Run after 004_profile_schema_and_constraints.sql.
-- External Administration user and Organisation FKs are intentionally omitted until their real schemas are supplied.
BEGIN;

INSERT INTO reference_category(category_code,category_name,created_by,updated_by)
VALUES
('JOB_PUBLISH_STATUS','Job Publish Status','system:seed','system:seed'),
('APPLICATION_STATUS','Application Status','system:seed','system:seed'),
('APPLICATION_SOURCE','Application Source','system:seed','system:seed'),
('QUESTION_TYPE','Question Type','system:seed','system:seed'),
('QUESTIONNAIRE_STAGE','Questionnaire Stage','system:seed','system:seed'),
('QUESTIONNAIRE_RESPONSE_STATUS','Questionnaire Response Status','system:seed','system:seed'),
('SHORTLIST_ACTION','Shortlist Action','system:seed','system:seed'),
('BOOKMARK_ACTION','Bookmark Action','system:seed','system:seed')
ON CONFLICT(category_code) DO NOTHING;

INSERT INTO reference_code(reference_category_id,reference_code,sort_order,created_by,updated_by)
SELECT c.id,v.code,v.ord,'system:seed','system:seed' FROM (VALUES
('JOB_PUBLISH_STATUS','DRAFT',1),('JOB_PUBLISH_STATUS','PUBLISHED',2),('JOB_PUBLISH_STATUS','PAUSED',3),('JOB_PUBLISH_STATUS','CLOSED',4),('JOB_PUBLISH_STATUS','CANCELLED',5),
('APPLICATION_STATUS','APPLIED',1),('APPLICATION_STATUS','SHORTLISTED',2),('APPLICATION_STATUS','INTERVIEWED',3),('APPLICATION_STATUS','OFFERED',4),('APPLICATION_STATUS','JOINED',5),('APPLICATION_STATUS','REJECTED',6),('APPLICATION_STATUS','WITHDRAWN',7),
('APPLICATION_SOURCE','DIRECT',1),('APPLICATION_SOURCE','JOB_ALERT',2),('APPLICATION_SOURCE','REFERRAL',3),('APPLICATION_SOURCE','SOURCED',4),('APPLICATION_SOURCE','OTHER',5),
('QUESTION_TYPE','TEXT',1),('QUESTION_TYPE','SINGLE_CHOICE',2),('QUESTION_TYPE','MULTIPLE_CHOICE',3),('QUESTION_TYPE','NUMBER',4),('QUESTION_TYPE','DATE',5),('QUESTION_TYPE','YES_NO',6),
('QUESTIONNAIRE_STAGE','TECHNICAL',1),('QUESTIONNAIRE_STAGE','HR',2),('QUESTIONNAIRE_STAGE','FINAL_INTERVIEW',3),('QUESTIONNAIRE_STAGE','SCREENING',4),
('QUESTIONNAIRE_RESPONSE_STATUS','DRAFT',1),('QUESTIONNAIRE_RESPONSE_STATUS','SUBMITTED',2),
('SHORTLIST_ACTION','SHORTLISTED',1),('SHORTLIST_ACTION','REMOVED',2),('BOOKMARK_ACTION','BOOKMARKED',1),('BOOKMARK_ACTION','REMOVED',2)
) v(category,code,ord) JOIN reference_category c ON c.category_code=v.category
ON CONFLICT(reference_category_id,reference_code) DO NOTHING;

CREATE TABLE job_requirement (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, organisation_id BIGINT NOT NULL, created_by_user_id BIGINT NOT NULL,
 job_title VARCHAR(200) NOT NULL, job_description TEXT NOT NULL,
 job_role_code_id BIGINT REFERENCES reference_code(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 industry_code_id BIGINT REFERENCES reference_code(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 employment_type_code_id BIGINT NOT NULL REFERENCES reference_code(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 work_type_code_id BIGINT NOT NULL REFERENCES reference_code(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 experience_min_years NUMERIC(4,1), experience_max_years NUMERIC(4,1), salary_min_amount NUMERIC(14,2), salary_max_amount NUMERIC(14,2), salary_currency_code CHAR(3),
 salary_disclosed BOOLEAN NOT NULL DEFAULT FALSE, consultant_open BOOLEAN NOT NULL DEFAULT FALSE,
 publish_status_code_id BIGINT NOT NULL REFERENCES reference_code(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 published_at TIMESTAMPTZ, application_open_at TIMESTAMPTZ, application_close_at TIMESTAMPTZ, timezone_name VARCHAR(64), content_language_id BIGINT REFERENCES language(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, created_by VARCHAR(150) NOT NULL, updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_by VARCHAR(150) NOT NULL, deleted_at TIMESTAMPTZ,
 CONSTRAINT chk_job_experience_range CHECK((experience_min_years IS NULL OR experience_min_years>=0) AND (experience_max_years IS NULL OR experience_max_years>=0) AND (experience_min_years IS NULL OR experience_max_years IS NULL OR experience_max_years>=experience_min_years)),
 CONSTRAINT chk_job_salary_range CHECK((salary_min_amount IS NULL OR salary_min_amount>=0) AND (salary_max_amount IS NULL OR salary_max_amount>=0) AND (salary_min_amount IS NULL OR salary_max_amount IS NULL OR salary_max_amount>=salary_min_amount)),
 CONSTRAINT chk_job_salary_currency CHECK((salary_min_amount IS NULL AND salary_max_amount IS NULL AND salary_currency_code IS NULL) OR (salary_currency_code IS NOT NULL AND salary_currency_code ~ '^[A-Z]{3}$')),
 CONSTRAINT chk_job_application_window CHECK(application_open_at IS NULL OR application_close_at IS NULL OR application_close_at>=application_open_at)
);
CREATE INDEX idx_job_requirement_org ON job_requirement(organisation_id);
CREATE INDEX idx_job_requirement_publish_status ON job_requirement(publish_status_code_id);

CREATE TABLE job_position (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, job_requirement_id BIGINT NOT NULL REFERENCES job_requirement(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 position_title VARCHAR(200) NOT NULL, vacancy_count INTEGER NOT NULL, position_description TEXT, sort_order INTEGER NOT NULL DEFAULT 1,
 created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, created_by VARCHAR(150) NOT NULL, updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_by VARCHAR(150) NOT NULL, deleted_at TIMESTAMPTZ,
 CONSTRAINT chk_position_vacancy_positive CHECK(vacancy_count>0), CONSTRAINT chk_position_sort_positive CHECK(sort_order>0), CONSTRAINT uq_position_requirement_sort UNIQUE(job_requirement_id,sort_order)
);
CREATE TABLE job_requirement_location (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, job_requirement_id BIGINT NOT NULL REFERENCES job_requirement(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 city_id BIGINT REFERENCES city(id) ON UPDATE RESTRICT ON DELETE RESTRICT, state_id BIGINT REFERENCES state(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 country_id BIGINT REFERENCES country(id) ON UPDATE RESTRICT ON DELETE RESTRICT, location_text VARCHAR(250), is_primary BOOLEAN NOT NULL DEFAULT FALSE,
 created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, created_by VARCHAR(150) NOT NULL, updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_by VARCHAR(150) NOT NULL, deleted_at TIMESTAMPTZ,
 CONSTRAINT chk_job_location_present CHECK(city_id IS NOT NULL OR state_id IS NOT NULL OR country_id IS NOT NULL OR NULLIF(TRIM(location_text),'') IS NOT NULL)
);
CREATE UNIQUE INDEX uq_job_requirement_primary_location ON job_requirement_location(job_requirement_id) WHERE is_primary AND deleted_at IS NULL;
CREATE TABLE job_requirement_skill (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, job_requirement_id BIGINT NOT NULL REFERENCES job_requirement(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 skill_id BIGINT NOT NULL REFERENCES skill(id) ON UPDATE RESTRICT ON DELETE RESTRICT, is_required BOOLEAN NOT NULL DEFAULT TRUE, minimum_experience_years NUMERIC(4,1),
 created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, created_by VARCHAR(150) NOT NULL, updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_by VARCHAR(150) NOT NULL, deleted_at TIMESTAMPTZ,
 CONSTRAINT chk_requirement_skill_years CHECK(minimum_experience_years IS NULL OR minimum_experience_years>=0)
);
CREATE UNIQUE INDEX uq_job_requirement_skill_active ON job_requirement_skill(job_requirement_id,skill_id) WHERE deleted_at IS NULL;
CREATE TABLE job_questionnaire (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, job_requirement_id BIGINT NOT NULL REFERENCES job_requirement(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 questionnaire_stage_code_id BIGINT NOT NULL REFERENCES reference_code(id) ON UPDATE RESTRICT ON DELETE RESTRICT, questionnaire_title VARCHAR(200) NOT NULL,
 instructions TEXT, is_mandatory BOOLEAN NOT NULL DEFAULT FALSE, is_active BOOLEAN NOT NULL DEFAULT TRUE,
 created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, created_by VARCHAR(150) NOT NULL, updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_by VARCHAR(150) NOT NULL, deleted_at TIMESTAMPTZ
);
CREATE TABLE questionnaire_question (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, job_questionnaire_id BIGINT NOT NULL REFERENCES job_questionnaire(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 question_text TEXT NOT NULL, question_type_code_id BIGINT NOT NULL REFERENCES reference_code(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 is_required BOOLEAN NOT NULL DEFAULT FALSE, sort_order INTEGER NOT NULL,
 created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, created_by VARCHAR(150) NOT NULL, updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_by VARCHAR(150) NOT NULL, deleted_at TIMESTAMPTZ,
 CONSTRAINT chk_question_sort_positive CHECK(sort_order>0), CONSTRAINT uq_question_sort UNIQUE(job_questionnaire_id,sort_order)
);
CREATE TABLE questionnaire_option (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, questionnaire_question_id BIGINT NOT NULL REFERENCES questionnaire_question(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 option_text VARCHAR(500) NOT NULL, sort_order INTEGER NOT NULL,
 created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, created_by VARCHAR(150) NOT NULL, updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_by VARCHAR(150) NOT NULL, deleted_at TIMESTAMPTZ,
 CONSTRAINT chk_option_sort_positive CHECK(sort_order>0), CONSTRAINT uq_option_sort UNIQUE(questionnaire_question_id,sort_order)
);
CREATE TABLE job_application (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, job_requirement_id BIGINT NOT NULL REFERENCES job_requirement(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 candidate_profile_id BIGINT NOT NULL REFERENCES candidate_profile(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 candidate_resume_id BIGINT REFERENCES candidate_resume(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 application_status_code_id BIGINT NOT NULL REFERENCES reference_code(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 applied_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, cover_letter TEXT, withdrawn_at TIMESTAMPTZ,
 source_code_id BIGINT REFERENCES reference_code(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, created_by VARCHAR(150) NOT NULL, updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_by VARCHAR(150) NOT NULL, deleted_at TIMESTAMPTZ
);
CREATE UNIQUE INDEX uq_job_application_active_candidate_requirement ON job_application(job_requirement_id,candidate_profile_id) WHERE deleted_at IS NULL;
CREATE INDEX idx_job_application_candidate ON job_application(candidate_profile_id);
CREATE INDEX idx_job_application_status ON job_application(application_status_code_id);
CREATE TABLE application_status_history (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, job_application_id BIGINT NOT NULL REFERENCES job_application(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 application_status_code_id BIGINT NOT NULL REFERENCES reference_code(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 changed_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, changed_by_user_id BIGINT, changed_by_actor VARCHAR(150) NOT NULL, change_reason VARCHAR(1000),
 created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, created_by VARCHAR(150) NOT NULL
);
CREATE INDEX idx_application_status_history_app_time ON application_status_history(job_application_id,changed_at);
CREATE TABLE candidate_job_search_history (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, candidate_profile_id BIGINT NOT NULL REFERENCES candidate_profile(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 search_text VARCHAR(500), job_role_code_id BIGINT REFERENCES reference_code(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 city_id BIGINT REFERENCES city(id) ON UPDATE RESTRICT ON DELETE RESTRICT, work_type_code_id BIGINT REFERENCES reference_code(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 searched_at TIMESTAMPTZ NOT NULL, result_count INTEGER, created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, created_by VARCHAR(150) NOT NULL,
 CONSTRAINT chk_search_result_count CHECK(result_count IS NULL OR result_count>=0)
);
CREATE TABLE job_shortlist_history (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, job_requirement_id BIGINT NOT NULL REFERENCES job_requirement(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 candidate_profile_id BIGINT NOT NULL REFERENCES candidate_profile(id) ON UPDATE RESTRICT ON DELETE RESTRICT, actor_user_id BIGINT NOT NULL,
 action_code_id BIGINT NOT NULL REFERENCES reference_code(id) ON UPDATE RESTRICT ON DELETE RESTRICT, action_at TIMESTAMPTZ NOT NULL,
 reason VARCHAR(500), created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, created_by VARCHAR(150) NOT NULL
);
CREATE INDEX idx_shortlist_requirement_candidate_time ON job_shortlist_history(job_requirement_id,candidate_profile_id,action_at);
CREATE TABLE job_bookmark_history (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, organisation_id BIGINT NOT NULL, candidate_profile_id BIGINT NOT NULL REFERENCES candidate_profile(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 actor_user_id BIGINT NOT NULL, action_code_id BIGINT NOT NULL REFERENCES reference_code(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 action_at TIMESTAMPTZ NOT NULL, reason VARCHAR(500), created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, created_by VARCHAR(150) NOT NULL
);
CREATE INDEX idx_bookmark_org_candidate_time ON job_bookmark_history(organisation_id,candidate_profile_id,action_at);
CREATE TABLE candidate_questionnaire_response (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, job_questionnaire_id BIGINT NOT NULL REFERENCES job_questionnaire(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 candidate_profile_id BIGINT NOT NULL REFERENCES candidate_profile(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 job_application_id BIGINT REFERENCES job_application(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 response_status_code_id BIGINT NOT NULL REFERENCES reference_code(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 started_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, submitted_at TIMESTAMPTZ,
 created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, created_by VARCHAR(150) NOT NULL, updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_by VARCHAR(150) NOT NULL,
 CONSTRAINT chk_response_submission_time CHECK((submitted_at IS NULL) OR (submitted_at>=started_at))
);
CREATE UNIQUE INDEX uq_questionnaire_response_candidate_questionnaire_app ON candidate_questionnaire_response(candidate_profile_id,job_questionnaire_id,COALESCE(job_application_id,0));
CREATE TABLE candidate_questionnaire_answer (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, candidate_questionnaire_response_id BIGINT NOT NULL REFERENCES candidate_questionnaire_response(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 questionnaire_question_id BIGINT NOT NULL REFERENCES questionnaire_question(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 answer_text TEXT, created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, created_by VARCHAR(150) NOT NULL,
 updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_by VARCHAR(150) NOT NULL,
 CONSTRAINT uq_response_question UNIQUE(candidate_questionnaire_response_id,questionnaire_question_id)
);
-- Supports MULTIPLE_CHOICE without storing comma-separated values or JSON arrays.
CREATE TABLE candidate_questionnaire_answer_option (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 candidate_questionnaire_answer_id BIGINT NOT NULL REFERENCES candidate_questionnaire_answer(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 questionnaire_option_id BIGINT NOT NULL REFERENCES questionnaire_option(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, created_by VARCHAR(150) NOT NULL,
 CONSTRAINT uq_answer_selected_option UNIQUE(candidate_questionnaire_answer_id,questionnaire_option_id)
);

-- Prevent mutation of event history. Submitted response/answer immutability is enforced by triggers.
CREATE OR REPLACE FUNCTION reject_jobs_history_mutation() RETURNS trigger LANGUAGE plpgsql AS $$ BEGIN RAISE EXCEPTION 'This history table is append-only'; END; $$;
CREATE TRIGGER trg_application_status_history_append_only BEFORE UPDATE OR DELETE ON application_status_history FOR EACH ROW EXECUTE FUNCTION reject_jobs_history_mutation();
CREATE TRIGGER trg_candidate_search_history_append_only BEFORE UPDATE OR DELETE ON candidate_job_search_history FOR EACH ROW EXECUTE FUNCTION reject_jobs_history_mutation();
CREATE TRIGGER trg_job_shortlist_history_append_only BEFORE UPDATE OR DELETE ON job_shortlist_history FOR EACH ROW EXECUTE FUNCTION reject_jobs_history_mutation();
CREATE TRIGGER trg_job_bookmark_history_append_only BEFORE UPDATE OR DELETE ON job_bookmark_history FOR EACH ROW EXECUTE FUNCTION reject_jobs_history_mutation();

CREATE OR REPLACE FUNCTION protect_submitted_questionnaire_response() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE old_status TEXT;
BEGIN
 SELECT rc.reference_code INTO old_status FROM reference_code rc WHERE rc.id=OLD.response_status_code_id;
 IF old_status='SUBMITTED' THEN RAISE EXCEPTION 'Submitted questionnaire responses are immutable'; END IF;
 IF TG_OP='DELETE' THEN RETURN OLD; END IF;
 RETURN NEW;
END; $$;
CREATE TRIGGER trg_questionnaire_response_immutable BEFORE UPDATE OR DELETE ON candidate_questionnaire_response FOR EACH ROW EXECUTE FUNCTION protect_submitted_questionnaire_response();

CREATE OR REPLACE FUNCTION protect_questionnaire_answer() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE response_status TEXT;
BEGIN
 SELECT rc.reference_code INTO response_status FROM candidate_questionnaire_response r JOIN reference_code rc ON rc.id=r.response_status_code_id
 WHERE r.id=CASE WHEN TG_OP='DELETE' THEN OLD.candidate_questionnaire_response_id ELSE NEW.candidate_questionnaire_response_id END;
 IF response_status='SUBMITTED' THEN RAISE EXCEPTION 'Answers for submitted responses are immutable'; END IF;
 IF TG_OP='DELETE' THEN RETURN OLD; END IF;
 RETURN NEW;
END; $$;
CREATE OR REPLACE FUNCTION protect_questionnaire_answer_option() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE response_status TEXT; answer_id BIGINT;
BEGIN
 answer_id := CASE WHEN TG_OP='DELETE' THEN OLD.candidate_questionnaire_answer_id ELSE NEW.candidate_questionnaire_answer_id END;
 SELECT rc.reference_code INTO response_status FROM candidate_questionnaire_answer a JOIN candidate_questionnaire_response r ON r.id=a.candidate_questionnaire_response_id JOIN reference_code rc ON rc.id=r.response_status_code_id WHERE a.id=answer_id;
 IF response_status='SUBMITTED' THEN RAISE EXCEPTION 'Selections for submitted responses are immutable'; END IF;
 IF TG_OP='DELETE' THEN RETURN OLD; END IF; RETURN NEW;
END; $$;
CREATE TRIGGER trg_questionnaire_answer_immutable BEFORE INSERT OR UPDATE OR DELETE ON candidate_questionnaire_answer FOR EACH ROW EXECUTE FUNCTION protect_questionnaire_answer();
CREATE TRIGGER trg_questionnaire_answer_option_immutable BEFORE INSERT OR UPDATE OR DELETE ON candidate_questionnaire_answer_option FOR EACH ROW EXECUTE FUNCTION protect_questionnaire_answer_option();


-- Category-aware validation for all Jobs & Applications reference-code fields.
CREATE OR REPLACE FUNCTION enforce_reference_category() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE code_id BIGINT; actual_category TEXT;
BEGIN
 code_id := (to_jsonb(NEW)->>TG_ARGV[0])::BIGINT;
 IF code_id IS NULL THEN RETURN NEW; END IF;
 SELECT c.category_code INTO actual_category FROM reference_code r JOIN reference_category c ON c.id=r.reference_category_id WHERE r.id=code_id;
 IF actual_category IS DISTINCT FROM TG_ARGV[1] THEN RAISE EXCEPTION 'Reference code % must belong to category %, found %', code_id, TG_ARGV[1], actual_category; END IF;
 RETURN NEW;
END; $$;
CREATE TRIGGER trg_job_role_category BEFORE INSERT OR UPDATE OF job_role_code_id ON job_requirement FOR EACH ROW EXECUTE FUNCTION enforce_reference_category('job_role_code_id','JOB_ROLE');
CREATE TRIGGER trg_job_industry_category BEFORE INSERT OR UPDATE OF industry_code_id ON job_requirement FOR EACH ROW EXECUTE FUNCTION enforce_reference_category('industry_code_id','INDUSTRY');
CREATE TRIGGER trg_job_employment_category BEFORE INSERT OR UPDATE OF employment_type_code_id ON job_requirement FOR EACH ROW EXECUTE FUNCTION enforce_reference_category('employment_type_code_id','EMPLOYMENT_TYPE');
CREATE TRIGGER trg_job_work_category BEFORE INSERT OR UPDATE OF work_type_code_id ON job_requirement FOR EACH ROW EXECUTE FUNCTION enforce_reference_category('work_type_code_id','WORK_TYPE');
CREATE TRIGGER trg_job_publish_category BEFORE INSERT OR UPDATE OF publish_status_code_id ON job_requirement FOR EACH ROW EXECUTE FUNCTION enforce_reference_category('publish_status_code_id','JOB_PUBLISH_STATUS');
CREATE TRIGGER trg_questionnaire_stage_category BEFORE INSERT OR UPDATE OF questionnaire_stage_code_id ON job_questionnaire FOR EACH ROW EXECUTE FUNCTION enforce_reference_category('questionnaire_stage_code_id','QUESTIONNAIRE_STAGE');
CREATE TRIGGER trg_question_type_category BEFORE INSERT OR UPDATE OF question_type_code_id ON questionnaire_question FOR EACH ROW EXECUTE FUNCTION enforce_reference_category('question_type_code_id','QUESTION_TYPE');
CREATE TRIGGER trg_application_status_category BEFORE INSERT OR UPDATE OF application_status_code_id ON job_application FOR EACH ROW EXECUTE FUNCTION enforce_reference_category('application_status_code_id','APPLICATION_STATUS');
CREATE TRIGGER trg_application_source_category BEFORE INSERT OR UPDATE OF source_code_id ON job_application FOR EACH ROW EXECUTE FUNCTION enforce_reference_category('source_code_id','APPLICATION_SOURCE');
CREATE TRIGGER trg_history_status_category BEFORE INSERT OR UPDATE OF application_status_code_id ON application_status_history FOR EACH ROW EXECUTE FUNCTION enforce_reference_category('application_status_code_id','APPLICATION_STATUS');
CREATE TRIGGER trg_search_role_category BEFORE INSERT OR UPDATE OF job_role_code_id ON candidate_job_search_history FOR EACH ROW EXECUTE FUNCTION enforce_reference_category('job_role_code_id','JOB_ROLE');
CREATE TRIGGER trg_search_work_category BEFORE INSERT OR UPDATE OF work_type_code_id ON candidate_job_search_history FOR EACH ROW EXECUTE FUNCTION enforce_reference_category('work_type_code_id','WORK_TYPE');
CREATE TRIGGER trg_shortlist_action_category BEFORE INSERT OR UPDATE OF action_code_id ON job_shortlist_history FOR EACH ROW EXECUTE FUNCTION enforce_reference_category('action_code_id','SHORTLIST_ACTION');
CREATE TRIGGER trg_bookmark_action_category BEFORE INSERT OR UPDATE OF action_code_id ON job_bookmark_history FOR EACH ROW EXECUTE FUNCTION enforce_reference_category('action_code_id','BOOKMARK_ACTION');
CREATE TRIGGER trg_response_status_category BEFORE INSERT OR UPDATE OF response_status_code_id ON candidate_questionnaire_response FOR EACH ROW EXECUTE FUNCTION enforce_reference_category('response_status_code_id','QUESTIONNAIRE_RESPONSE_STATUS');

COMMIT;
