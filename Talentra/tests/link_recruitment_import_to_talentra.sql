-- Assign synthetic Talentra identities to imported recruitment records.
-- This does not claim that the CSV rows are real registered users.
-- Missing source values remain NULL and are recorded in source_missing_fields.
\set ON_ERROR_STOP on
BEGIN;

ALTER TABLE recruitment_decision_tree_import
    ADD COLUMN IF NOT EXISTS talentra_user_id BIGINT,
    ADD COLUMN IF NOT EXISTS candidate_profile_id BIGINT,
    ADD COLUMN IF NOT EXISTS organisation_id BIGINT,
    ADD COLUMN IF NOT EXISTS job_requirement_id BIGINT,
    ADD COLUMN IF NOT EXISTS mapping_type VARCHAR(40),
    ADD COLUMN IF NOT EXISTS source_missing_fields TEXT[] NOT NULL DEFAULT ARRAY[]::TEXT[],
    ADD COLUMN IF NOT EXISTS source_missing_field_count INTEGER NOT NULL DEFAULT 0;

DO $$
DECLARE
    v_user_id BIGINT;
    v_candidate_id BIGINT;
    v_organisation_id BIGINT;
    v_job_id BIGINT;
    v_creator_user_id BIGINT;
    v_email TEXT;
    v_full_name TEXT;
    v_employment_id BIGINT;
    v_work_id BIGINT;
    v_publish_id BIGINT;
BEGIN
    -- Create one clearly labelled synthetic Talentra user/profile per source row.
    FOR v_full_name, v_email IN
        SELECT format('Imported Recruitment Candidate %s', source_serial_no),
               format('recruitment-import-%s@example.test', lpad(source_serial_no::TEXT, 4, '0'))
        FROM recruitment_decision_tree_import
        ORDER BY source_serial_no
    LOOP
        INSERT INTO platform_user(full_name, email, user_type, account_status, email_verified)
        VALUES (v_full_name, v_email, 'CANDIDATE', 'ACTIVE', TRUE)
        ON CONFLICT DO NOTHING;

        SELECT user_id INTO v_user_id FROM platform_user WHERE lower(email) = lower(v_email);

        INSERT INTO candidate_profile(user_id, full_name, professional_headline, professional_summary, created_by, updated_by)
        VALUES (v_user_id, v_full_name, 'Imported recruitment candidate',
                'Synthetic profile linked from recruitment_decision_tree.csv for local testing.',
                'RECRUITMENT_IMPORT', 'RECRUITMENT_IMPORT')
        ON CONFLICT (user_id) WHERE deleted_at IS NULL DO UPDATE
            SET professional_headline = EXCLUDED.professional_headline,
                professional_summary = EXCLUDED.professional_summary,
                updated_at = CURRENT_TIMESTAMP,
                updated_by = 'RECRUITMENT_IMPORT'
        RETURNING id INTO v_candidate_id;

        UPDATE recruitment_decision_tree_import
        SET talentra_user_id = v_user_id,
            candidate_profile_id = v_candidate_id,
            mapping_type = 'SYNTHETIC_IMPORT'
        WHERE source_serial_no = regexp_replace(v_email, '\D', '', 'g')::INTEGER;

        IF v_creator_user_id IS NULL THEN v_creator_user_id := v_user_id; END IF;
    END LOOP;

    SELECT organisation_id INTO v_organisation_id
    FROM organisation WHERE organisation_name = 'Recruitment Import Demo Company';
    IF v_organisation_id IS NULL THEN
        INSERT INTO organisation(organisation_name, organisation_type, organisation_status)
        VALUES ('Recruitment Import Demo Company', 'EMPLOYER', 'ACTIVE')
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
    WHERE organisation_id = v_organisation_id AND job_title = 'Imported Recruitment Decision Review';
    IF v_job_id IS NULL THEN
        INSERT INTO job_requirement(
            organisation_id, created_by_user_id, job_title, job_description,
            employment_type_code_id, work_type_code_id, publish_status_code_id,
            published_at, content_language_id, created_by, updated_by
        )
        VALUES (
            v_organisation_id, v_creator_user_id, 'Imported Recruitment Decision Review',
            'Synthetic job context used to associate imported recruitment decision-tree records.',
            v_employment_id, v_work_id, v_publish_id, CURRENT_TIMESTAMP,
            (SELECT id FROM language ORDER BY id LIMIT 1),
            'RECRUITMENT_IMPORT', 'RECRUITMENT_IMPORT'
        )
        RETURNING id INTO v_job_id;
    END IF;

    UPDATE recruitment_decision_tree_import r
    SET organisation_id = v_organisation_id,
        job_requirement_id = v_job_id,
        source_missing_fields = array_remove(ARRAY[
            CASE WHEN r.gender IS NULL THEN 'gender' END,
            CASE WHEN r.python_exp IS NULL THEN 'python_exp' END,
            CASE WHEN r.experience_years IS NULL THEN 'experience_years' END,
            CASE WHEN r.internship IS NULL THEN 'internship' END,
            CASE WHEN r.salary_10e4 IS NULL THEN 'salary_10e4' END,
            CASE WHEN r.offer_history IS NULL THEN 'offer_history' END
        ]::TEXT[], NULL),
        source_missing_field_count = (
            (r.gender IS NULL)::INTEGER +
            (r.python_exp IS NULL)::INTEGER +
            (r.experience_years IS NULL)::INTEGER +
            (r.internship IS NULL)::INTEGER +
            (r.salary_10e4 IS NULL)::INTEGER +
            (r.offer_history IS NULL)::INTEGER
        );
END $$;

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_recruitment_import_user') THEN
        ALTER TABLE recruitment_decision_tree_import
            ADD CONSTRAINT fk_recruitment_import_user FOREIGN KEY (talentra_user_id) REFERENCES platform_user(user_id);
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_recruitment_import_profile') THEN
        ALTER TABLE recruitment_decision_tree_import
            ADD CONSTRAINT fk_recruitment_import_profile FOREIGN KEY (candidate_profile_id) REFERENCES candidate_profile(id);
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_recruitment_import_organisation') THEN
        ALTER TABLE recruitment_decision_tree_import
            ADD CONSTRAINT fk_recruitment_import_organisation FOREIGN KEY (organisation_id) REFERENCES organisation(organisation_id);
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_recruitment_import_job') THEN
        ALTER TABLE recruitment_decision_tree_import
            ADD CONSTRAINT fk_recruitment_import_job FOREIGN KEY (job_requirement_id) REFERENCES job_requirement(id);
    END IF;
END $$;

COMMIT;
