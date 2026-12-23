-- TALENTRA B21 IMPLEMENTATION BASELINE: PROFILE TABLES + KEYS/CONSTRAINTS
-- Run after 001_foundation.sql, 002_master_data.sql, 003_seed_master_data.sql.
-- Administration user FKs are intentionally omitted: supplied project has no Administration schema.
-- QUALIFICATION, EMPLOYMENT_TYPE and WORK_TYPE are supplied by 003_seed_master_data.sql.
BEGIN;

-- Category-aware lookup integrity: reference_code carries category FK; category-specific
-- checks are enforced by trigger because existing child design stores only code_id.
ALTER TABLE reference_code ADD CONSTRAINT uq_reference_code_id_category UNIQUE (id, reference_category_id);

INSERT INTO reference_category(category_code, category_name, created_by, updated_by)
VALUES
('CONTACT_TYPE','Contact Type','system:seed','system:seed'),
('GRADE_TYPE','Grade Type','system:seed','system:seed'),
('SKILL_PROFICIENCY','Skill Proficiency','system:seed','system:seed'),
('LANGUAGE_PROFICIENCY','Language Proficiency','system:seed','system:seed'),
('RESUME_FILE_FORMAT','Resume File Format','system:seed','system:seed'),
('ASSESSMENT_TYPE','Assessment Type','system:seed','system:seed'),
('ASSESSMENT_RESULT_STATUS','Assessment Result Status','system:seed','system:seed'),
('COURSE_ENROLMENT_STATUS','Course Enrolment Status','system:seed','system:seed'),
('PROFILE_VIEW_SOURCE','Profile View Source','system:seed','system:seed'),
('CANDIDATE_ACTIVITY_TYPE','Candidate Activity Type','system:seed','system:seed')
ON CONFLICT(category_code) DO NOTHING;

INSERT INTO reference_code(reference_category_id, reference_code, sort_order, created_by, updated_by)
SELECT c.id, v.code, v.sort_order, 'system:seed','system:seed'
FROM (VALUES
('CONTACT_TYPE','EMAIL',1),('CONTACT_TYPE','PHONE',2),
('GRADE_TYPE','PERCENTAGE',1),('GRADE_TYPE','CGPA',2),('GRADE_TYPE','GPA',3),('GRADE_TYPE','LETTER',4),
('SKILL_PROFICIENCY','BEGINNER',1),('SKILL_PROFICIENCY','INTERMEDIATE',2),('SKILL_PROFICIENCY','ADVANCED',3),('SKILL_PROFICIENCY','EXPERT',4),
('LANGUAGE_PROFICIENCY','BASIC',1),('LANGUAGE_PROFICIENCY','INTERMEDIATE',2),('LANGUAGE_PROFICIENCY','FLUENT',3),('LANGUAGE_PROFICIENCY','NATIVE',4),
('RESUME_FILE_FORMAT','PDF',1),('RESUME_FILE_FORMAT','DOCX',2),('RESUME_FILE_FORMAT','DOC',3),
('ASSESSMENT_TYPE','TECHNICAL',1),('ASSESSMENT_TYPE','APTITUDE',2),('ASSESSMENT_TYPE','LANGUAGE',3),('ASSESSMENT_TYPE','OTHER',4),
('ASSESSMENT_RESULT_STATUS','PENDING',1),('ASSESSMENT_RESULT_STATUS','PASSED',2),('ASSESSMENT_RESULT_STATUS','FAILED',3),('ASSESSMENT_RESULT_STATUS','IN_PROGRESS',4),
('COURSE_ENROLMENT_STATUS','ENROLLED',1),('COURSE_ENROLMENT_STATUS','IN_PROGRESS',2),('COURSE_ENROLMENT_STATUS','COMPLETED',3),('COURSE_ENROLMENT_STATUS','DROPPED',4),
('PROFILE_VIEW_SOURCE','SEARCH',1),('PROFILE_VIEW_SOURCE','SHORTLIST',2),('PROFILE_VIEW_SOURCE','APPLICATION',3),('PROFILE_VIEW_SOURCE','DIRECT',4),
('CANDIDATE_ACTIVITY_TYPE','PROFILE_CREATED',1),('CANDIDATE_ACTIVITY_TYPE','PROFILE_UPDATED',2),('CANDIDATE_ACTIVITY_TYPE','RESUME_UPLOADED',3),('CANDIDATE_ACTIVITY_TYPE','COURSE_ENROLLED',4)
) AS v(category,code,sort_order) JOIN reference_category c ON c.category_code=v.category
ON CONFLICT(reference_category_id,reference_code) DO NOTHING;

CREATE TABLE candidate_profile (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 user_id BIGINT NOT NULL,
 full_name VARCHAR(150) NOT NULL,
 preferred_name VARCHAR(150), professional_headline VARCHAR(250), professional_summary VARCHAR(2000),
 city_id BIGINT REFERENCES city(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, created_by VARCHAR(150) NOT NULL,
 updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_by VARCHAR(150) NOT NULL, deleted_at TIMESTAMPTZ,
 CONSTRAINT chk_candidate_profile_full_name CHECK(length(trim(full_name))>0)
);
CREATE UNIQUE INDEX uq_candidate_profile_active_user ON candidate_profile(user_id) WHERE deleted_at IS NULL;

CREATE TABLE resume_template (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, template_code VARCHAR(50) NOT NULL UNIQUE,
 template_name VARCHAR(150) NOT NULL, template_description VARCHAR(500), is_active BOOLEAN NOT NULL DEFAULT TRUE,
 created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, created_by VARCHAR(150) NOT NULL,
 updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_by VARCHAR(150) NOT NULL, deleted_at TIMESTAMPTZ
);
CREATE TABLE candidate_contact (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, candidate_profile_id BIGINT NOT NULL REFERENCES candidate_profile(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 contact_type_code_id BIGINT NOT NULL REFERENCES reference_code(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 contact_value VARCHAR(254) NOT NULL, country_id BIGINT REFERENCES country(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 is_primary BOOLEAN NOT NULL DEFAULT FALSE,
 created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, created_by VARCHAR(150) NOT NULL,
 updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_by VARCHAR(150) NOT NULL, deleted_at TIMESTAMPTZ,
 CONSTRAINT chk_candidate_contact_value CHECK(length(trim(contact_value))>0)
);
CREATE UNIQUE INDEX uq_candidate_contact_primary_active ON candidate_contact(candidate_profile_id,contact_type_code_id) WHERE is_primary AND deleted_at IS NULL;
CREATE UNIQUE INDEX uq_candidate_contact_value_active ON candidate_contact(candidate_profile_id,lower(contact_value)) WHERE deleted_at IS NULL;
CREATE TABLE candidate_education (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, candidate_profile_id BIGINT NOT NULL REFERENCES candidate_profile(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 institution_name VARCHAR(200) NOT NULL, qualification_code_id BIGINT REFERENCES reference_code(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 field_of_study VARCHAR(150), start_date DATE, end_date DATE, grade_value VARCHAR(50), grade_type_code_id BIGINT REFERENCES reference_code(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 is_current BOOLEAN NOT NULL DEFAULT FALSE,
 created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, created_by VARCHAR(150) NOT NULL, updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_by VARCHAR(150) NOT NULL, deleted_at TIMESTAMPTZ,
 CONSTRAINT chk_education_dates CHECK(end_date IS NULL OR start_date IS NULL OR end_date>=start_date),
 CONSTRAINT chk_education_current_end CHECK(NOT is_current OR end_date IS NULL)
);
CREATE TABLE candidate_experience (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, candidate_profile_id BIGINT NOT NULL REFERENCES candidate_profile(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 company_name VARCHAR(200) NOT NULL, job_title VARCHAR(150) NOT NULL,
 employment_type_code_id BIGINT REFERENCES reference_code(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 work_type_code_id BIGINT REFERENCES reference_code(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 city_id BIGINT REFERENCES city(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 start_date DATE NOT NULL, end_date DATE, is_current BOOLEAN NOT NULL DEFAULT FALSE, job_description VARCHAR(3000),
 created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, created_by VARCHAR(150) NOT NULL, updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_by VARCHAR(150) NOT NULL, deleted_at TIMESTAMPTZ,
 CONSTRAINT chk_experience_dates CHECK(end_date IS NULL OR end_date>=start_date), CONSTRAINT chk_experience_current_end CHECK(NOT is_current OR end_date IS NULL)
);
CREATE TABLE candidate_skill (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, candidate_profile_id BIGINT NOT NULL REFERENCES candidate_profile(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 skill_id BIGINT NOT NULL REFERENCES skill(id) ON UPDATE RESTRICT ON DELETE RESTRICT, proficiency_code_id BIGINT REFERENCES reference_code(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 years_of_experience NUMERIC(3,1), created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, created_by VARCHAR(150) NOT NULL,
 updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_by VARCHAR(150) NOT NULL, deleted_at TIMESTAMPTZ,
 CONSTRAINT chk_candidate_skill_years CHECK(years_of_experience IS NULL OR years_of_experience>=0)
);
CREATE UNIQUE INDEX uq_candidate_skill_active_pair ON candidate_skill(candidate_profile_id,skill_id) WHERE deleted_at IS NULL;
CREATE TABLE candidate_language (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, candidate_profile_id BIGINT NOT NULL REFERENCES candidate_profile(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 language_id BIGINT NOT NULL REFERENCES language(id) ON UPDATE RESTRICT ON DELETE RESTRICT, proficiency_code_id BIGINT REFERENCES reference_code(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 can_read BOOLEAN NOT NULL DEFAULT FALSE, can_write BOOLEAN NOT NULL DEFAULT FALSE, can_speak BOOLEAN NOT NULL DEFAULT FALSE,
 created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, created_by VARCHAR(150) NOT NULL, updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_by VARCHAR(150) NOT NULL, deleted_at TIMESTAMPTZ,
 CONSTRAINT chk_candidate_language_ability CHECK(can_read OR can_write OR can_speak)
);
CREATE UNIQUE INDEX uq_candidate_language_active_pair ON candidate_language(candidate_profile_id,language_id) WHERE deleted_at IS NULL;
CREATE TABLE candidate_project (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, candidate_profile_id BIGINT NOT NULL REFERENCES candidate_profile(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 project_title VARCHAR(200) NOT NULL, project_description VARCHAR(3000), role VARCHAR(150), outcome VARCHAR(1000),
 language_id BIGINT REFERENCES language(id) ON UPDATE RESTRICT ON DELETE RESTRICT, project_url VARCHAR(2048), repository_url VARCHAR(2048), start_date DATE, end_date DATE,
 created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, created_by VARCHAR(150) NOT NULL, updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_by VARCHAR(150) NOT NULL, deleted_at TIMESTAMPTZ,
 CONSTRAINT chk_candidate_project_dates CHECK(end_date IS NULL OR start_date IS NULL OR end_date>=start_date)
);
CREATE TABLE candidate_resume (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, candidate_profile_id BIGINT NOT NULL REFERENCES candidate_profile(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 resume_title VARCHAR(200) NOT NULL, resume_template_id BIGINT REFERENCES resume_template(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 is_default BOOLEAN NOT NULL DEFAULT FALSE, created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, created_by VARCHAR(150) NOT NULL,
 updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_by VARCHAR(150) NOT NULL, deleted_at TIMESTAMPTZ
);
CREATE UNIQUE INDEX uq_candidate_resume_active_default ON candidate_resume(candidate_profile_id) WHERE is_default AND deleted_at IS NULL;
CREATE TABLE candidate_resume_version (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, candidate_resume_id BIGINT NOT NULL REFERENCES candidate_resume(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 version_number INTEGER NOT NULL, file_name VARCHAR(255) NOT NULL, file_storage_key VARCHAR(500) NOT NULL,
 file_format_code_id BIGINT NOT NULL REFERENCES reference_code(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 file_size_bytes BIGINT, file_checksum VARCHAR(128), language_id BIGINT REFERENCES language(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 uploaded_at TIMESTAMPTZ NOT NULL, created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, created_by VARCHAR(150) NOT NULL,
 updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_by VARCHAR(150) NOT NULL,
 CONSTRAINT uq_resume_version_number UNIQUE(candidate_resume_id,version_number), CONSTRAINT chk_resume_version_positive CHECK(version_number>0),
 CONSTRAINT chk_resume_file_size CHECK(file_size_bytes IS NULL OR file_size_bytes>=0)
);
CREATE TABLE candidate_assessment (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, candidate_profile_id BIGINT NOT NULL REFERENCES candidate_profile(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 assessment_name VARCHAR(200) NOT NULL, assessment_type_code_id BIGINT REFERENCES reference_code(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 score NUMERIC(7,2), max_score NUMERIC(7,2), result_status_code_id BIGINT NOT NULL REFERENCES reference_code(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 completed_at TIMESTAMPTZ, created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, created_by VARCHAR(150) NOT NULL,
 updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_by VARCHAR(150) NOT NULL, deleted_at TIMESTAMPTZ,
 CONSTRAINT chk_assessment_score_nonnegative CHECK((score IS NULL OR score>=0) AND (max_score IS NULL OR max_score>=0)),
 CONSTRAINT chk_assessment_score_max CHECK(score IS NULL OR max_score IS NULL OR score<=max_score)
);
CREATE TABLE candidate_course_enrolment (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, candidate_profile_id BIGINT NOT NULL REFERENCES candidate_profile(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 course_name VARCHAR(200) NOT NULL, provider_name VARCHAR(200), course_enrolment_status_code_id BIGINT NOT NULL REFERENCES reference_code(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 enrolled_at DATE, completed_at DATE, certificate_url VARCHAR(2048), created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, created_by VARCHAR(150) NOT NULL,
 updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_by VARCHAR(150) NOT NULL, deleted_at TIMESTAMPTZ,
 CONSTRAINT chk_course_dates CHECK(completed_at IS NULL OR enrolled_at IS NULL OR completed_at>=enrolled_at)
);
CREATE TABLE profile_completion (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, candidate_profile_id BIGINT NOT NULL REFERENCES candidate_profile(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 completion_percentage NUMERIC(5,2) NOT NULL, scoring_version VARCHAR(30) NOT NULL, calculated_at TIMESTAMPTZ NOT NULL,
 created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, created_by VARCHAR(150) NOT NULL, updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_by VARCHAR(150) NOT NULL,
 CONSTRAINT chk_profile_completion_range CHECK(completion_percentage BETWEEN 0 AND 100)
);
CREATE TABLE profile_view_history (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, candidate_profile_id BIGINT NOT NULL REFERENCES candidate_profile(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 viewer_user_id BIGINT NOT NULL, viewed_at TIMESTAMPTZ NOT NULL, view_source_code_id BIGINT REFERENCES reference_code(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, created_by VARCHAR(150) NOT NULL, updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_by VARCHAR(150) NOT NULL
);
CREATE TABLE candidate_activity_log (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, candidate_profile_id BIGINT NOT NULL REFERENCES candidate_profile(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 actor_user_id BIGINT, activity_type_code_id BIGINT NOT NULL REFERENCES reference_code(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 activity_description VARCHAR(1000), activity_timestamp TIMESTAMPTZ NOT NULL, created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, created_by VARCHAR(150) NOT NULL,
 updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_by VARCHAR(150) NOT NULL
);

-- Append-only protections (owner can still administer; revoke DML from application role after role is defined).
CREATE OR REPLACE FUNCTION reject_profile_history_mutation() RETURNS trigger LANGUAGE plpgsql AS $$ BEGIN RAISE EXCEPTION 'This profile history/snapshot table is append-only'; END; $$;
CREATE TRIGGER trg_profile_completion_append_only BEFORE UPDATE OR DELETE ON profile_completion FOR EACH ROW EXECUTE FUNCTION reject_profile_history_mutation();
CREATE TRIGGER trg_profile_view_history_append_only BEFORE UPDATE OR DELETE ON profile_view_history FOR EACH ROW EXECUTE FUNCTION reject_profile_history_mutation();
CREATE TRIGGER trg_candidate_activity_log_append_only BEFORE UPDATE OR DELETE ON candidate_activity_log FOR EACH ROW EXECUTE FUNCTION reject_profile_history_mutation();


-- Enforce lookup category for every Profile reference-code column.
CREATE OR REPLACE FUNCTION enforce_reference_category() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE code_id BIGINT; actual_category TEXT;
BEGIN
 code_id := (to_jsonb(NEW)->>TG_ARGV[0])::BIGINT;
 IF code_id IS NULL THEN RETURN NEW; END IF;
 SELECT c.category_code INTO actual_category FROM reference_code r JOIN reference_category c ON c.id=r.reference_category_id WHERE r.id=code_id;
 IF actual_category IS DISTINCT FROM TG_ARGV[1] THEN RAISE EXCEPTION 'Reference code % must belong to category %, found %', code_id, TG_ARGV[1], actual_category; END IF;
 RETURN NEW;
END; $$;
CREATE TRIGGER trg_contact_type_category BEFORE INSERT OR UPDATE OF contact_type_code_id ON candidate_contact FOR EACH ROW EXECUTE FUNCTION enforce_reference_category('contact_type_code_id','CONTACT_TYPE');
CREATE TRIGGER trg_education_qualification_category BEFORE INSERT OR UPDATE OF qualification_code_id ON candidate_education FOR EACH ROW EXECUTE FUNCTION enforce_reference_category('qualification_code_id','QUALIFICATION');
CREATE TRIGGER trg_education_grade_category BEFORE INSERT OR UPDATE OF grade_type_code_id ON candidate_education FOR EACH ROW EXECUTE FUNCTION enforce_reference_category('grade_type_code_id','GRADE_TYPE');
CREATE TRIGGER trg_experience_employment_category BEFORE INSERT OR UPDATE OF employment_type_code_id ON candidate_experience FOR EACH ROW EXECUTE FUNCTION enforce_reference_category('employment_type_code_id','EMPLOYMENT_TYPE');
CREATE TRIGGER trg_experience_work_category BEFORE INSERT OR UPDATE OF work_type_code_id ON candidate_experience FOR EACH ROW EXECUTE FUNCTION enforce_reference_category('work_type_code_id','WORK_TYPE');
CREATE TRIGGER trg_skill_proficiency_category BEFORE INSERT OR UPDATE OF proficiency_code_id ON candidate_skill FOR EACH ROW EXECUTE FUNCTION enforce_reference_category('proficiency_code_id','SKILL_PROFICIENCY');
CREATE TRIGGER trg_language_proficiency_category BEFORE INSERT OR UPDATE OF proficiency_code_id ON candidate_language FOR EACH ROW EXECUTE FUNCTION enforce_reference_category('proficiency_code_id','LANGUAGE_PROFICIENCY');
CREATE TRIGGER trg_resume_format_category BEFORE INSERT OR UPDATE OF file_format_code_id ON candidate_resume_version FOR EACH ROW EXECUTE FUNCTION enforce_reference_category('file_format_code_id','RESUME_FILE_FORMAT');
CREATE TRIGGER trg_assessment_type_category BEFORE INSERT OR UPDATE OF assessment_type_code_id ON candidate_assessment FOR EACH ROW EXECUTE FUNCTION enforce_reference_category('assessment_type_code_id','ASSESSMENT_TYPE');
CREATE TRIGGER trg_assessment_status_category BEFORE INSERT OR UPDATE OF result_status_code_id ON candidate_assessment FOR EACH ROW EXECUTE FUNCTION enforce_reference_category('result_status_code_id','ASSESSMENT_RESULT_STATUS');
CREATE TRIGGER trg_course_status_category BEFORE INSERT OR UPDATE OF course_enrolment_status_code_id ON candidate_course_enrolment FOR EACH ROW EXECUTE FUNCTION enforce_reference_category('course_enrolment_status_code_id','COURSE_ENROLMENT_STATUS');
CREATE TRIGGER trg_profile_view_source_category BEFORE INSERT OR UPDATE OF view_source_code_id ON profile_view_history FOR EACH ROW EXECUTE FUNCTION enforce_reference_category('view_source_code_id','PROFILE_VIEW_SOURCE');
CREATE TRIGGER trg_candidate_activity_category BEFORE INSERT OR UPDATE OF activity_type_code_id ON candidate_activity_log FOR EACH ROW EXECUTE FUNCTION enforce_reference_category('activity_type_code_id','CANDIDATE_ACTIVITY_TYPE');

COMMIT;
