-- Map the staged jobs/companies snapshot into Talentra core tables.
-- Imported organisations are PENDING and imported jobs are DRAFT until reviewed.
-- Run after tests/import_jobs_companies_staging.sql.
\set ON_ERROR_STOP on
BEGIN;

INSERT INTO platform_user(full_name, email, user_type, account_status, email_verified)
VALUES ('Talentra Import Service', 'talentra-import-service@example.test', 'ADMIN', 'ACTIVE', TRUE)
ON CONFLICT DO NOTHING;

CREATE TABLE IF NOT EXISTS ext_company_map (
    source_company_id BIGINT PRIMARY KEY,
    organisation_id BIGINT NOT NULL UNIQUE REFERENCES organisation(organisation_id),
    source_file VARCHAR(255) NOT NULL DEFAULT 'companies.csv',
    mapped_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

DO $$
DECLARE
    r RECORD;
    new_organisation_id BIGINT;
BEGIN
    FOR r IN
        SELECT DISTINCT ON (NULLIF(source_company_id, '')::NUMERIC::BIGINT)
               NULLIF(source_company_id, '')::NUMERIC::BIGINT AS source_company_id,
               LEFT(COALESCE(NULLIF(name, ''), 'Imported company ' || source_company_id), 200) AS organisation_name
        FROM ext_company_staging
        WHERE NULLIF(source_company_id, '') IS NOT NULL
        ORDER BY NULLIF(source_company_id, '')::NUMERIC::BIGINT, name
    LOOP
        IF NOT EXISTS (
            SELECT 1 FROM ext_company_map m
            WHERE m.source_company_id = r.source_company_id
        ) THEN
            INSERT INTO organisation(organisation_name, organisation_type, organisation_status)
            VALUES (r.organisation_name, 'EMPLOYER', 'PENDING')
            RETURNING organisation_id INTO new_organisation_id;

            INSERT INTO ext_company_map(source_company_id, organisation_id)
            VALUES (r.source_company_id, new_organisation_id);
        END IF;
    END LOOP;
END $$;

UPDATE ext_company_staging s
SET talentra_organisation_id = m.organisation_id
FROM ext_company_map m
WHERE NULLIF(s.source_company_id, '')::NUMERIC::BIGINT = m.source_company_id;

INSERT INTO organisation_company_detail(
    organisation_id, legal_name, website_url, industry, company_description, employee_count
)
SELECT m.organisation_id,
       LEFT(COALESCE(NULLIF(s.name, ''), 'Imported company ' || s.source_company_id), 200),
       NULLIF(s.url, ''),
       LEFT((SELECT string_agg(DISTINCT ci.industry, ', ' ORDER BY ci.industry)
             FROM ext_company_industry_staging ci
             WHERE NULLIF(ci.source_company_id, '')::NUMERIC::BIGINT = m.source_company_id), 100),
       s.description,
       NULLIF(s.company_size, '')::INTEGER
FROM ext_company_map m
JOIN LATERAL (
    SELECT * FROM ext_company_staging x
    WHERE NULLIF(x.source_company_id, '')::NUMERIC::BIGINT = m.source_company_id
    ORDER BY x.source_company_id LIMIT 1
) s ON TRUE
ON CONFLICT (organisation_id) DO UPDATE SET
    legal_name = EXCLUDED.legal_name,
    website_url = EXCLUDED.website_url,
    industry = EXCLUDED.industry,
    company_description = EXCLUDED.company_description,
    employee_count = EXCLUDED.employee_count,
    updated_at = CURRENT_TIMESTAMP;

INSERT INTO organisation_location(
    organisation_id, location_name, address_line1, city, state, country, postal_code, is_head_office
)
SELECT m.organisation_id,
       LEFT(COALESCE(s.city, s.country, 'Imported location'), 150),
       LEFT(COALESCE(NULLIF(s.address, ''), NULLIF(s.city, ''), 'Imported address'), 255),
       LEFT(COALESCE(NULLIF(s.city, ''), 'Unknown'), 100),
       LEFT(COALESCE(NULLIF(s.state, ''), 'Unknown'), 100),
       LEFT(COALESCE(NULLIF(s.country, ''), 'Unknown'), 100),
       LEFT(NULLIF(s.zip_code, ''), 20),
       TRUE
FROM ext_company_map m
JOIN LATERAL (
    SELECT * FROM ext_company_staging x
    WHERE NULLIF(x.source_company_id, '')::NUMERIC::BIGINT = m.source_company_id
    ORDER BY x.source_company_id LIMIT 1
) s ON TRUE
WHERE NOT EXISTS (
    SELECT 1 FROM organisation_location l
    WHERE l.organisation_id = m.organisation_id
      AND l.address_line1 = LEFT(COALESCE(NULLIF(s.address, ''), NULLIF(s.city, ''), 'Imported address'), 255)
);

CREATE TEMP TABLE ext_job_candidates ON COMMIT DROP AS
WITH source_jobs AS (
    SELECT DISTINCT ON (NULLIF(p.source_job_id, '')::NUMERIC::BIGINT)
           NULLIF(p.source_job_id, '')::NUMERIC::BIGINT AS source_job_id,
           NULLIF(p.source_company_id, '')::NUMERIC::BIGINT AS source_company_id,
           m.organisation_id,
           p.title,
           p.description,
           p.max_salary,
           p.min_salary,
           p.currency,
           p.formatted_work_type,
           p.remote_allowed,
           p.location,
           p.zip_code,
           p.listed_time
    FROM ext_posting_staging p
    JOIN ext_company_map m ON m.source_company_id = NULLIF(p.source_company_id, '')::NUMERIC::BIGINT
    WHERE NULLIF(p.source_job_id, '') IS NOT NULL
      AND NULLIF(p.title, '') IS NOT NULL
    ORDER BY NULLIF(p.source_job_id, '')::NUMERIC::BIGINT, p.listed_time DESC NULLS LAST
), lookups AS (
    SELECT
      (SELECT r.id FROM reference_code r JOIN reference_category c ON c.id=r.reference_category_id WHERE c.category_code='EMPLOYMENT_TYPE' AND r.reference_code='CONTRACT') AS contract_id,
      (SELECT r.id FROM reference_code r JOIN reference_category c ON c.id=r.reference_category_id WHERE c.category_code='WORK_TYPE' AND r.reference_code='ON_SITE') AS onsite_id,
      (SELECT r.id FROM reference_code r JOIN reference_category c ON c.id=r.reference_category_id WHERE c.category_code='JOB_PUBLISH_STATUS' AND r.reference_code='DRAFT') AS draft_id,
      (SELECT id FROM language ORDER BY id LIMIT 1) AS language_id,
      (SELECT user_id FROM platform_user WHERE email='talentra-import-service@example.test') AS service_user_id
)
SELECT nextval(pg_get_serial_sequence('public.job_requirement', 'id')) AS job_requirement_id,
       s.source_job_id, s.source_company_id, s.organisation_id, s.title, s.description, s.max_salary,
       s.min_salary, s.currency, s.formatted_work_type, s.remote_allowed, s.location,
       s.zip_code, l.contract_id, l.onsite_id, l.draft_id, l.language_id, l.service_user_id
FROM source_jobs s CROSS JOIN lookups l;

INSERT INTO job_requirement(id, organisation_id, created_by_user_id, job_title, job_description,
    employment_type_code_id, work_type_code_id, salary_min_amount, salary_max_amount,
    salary_currency_code, salary_disclosed, publish_status_code_id, content_language_id,
    created_by, updated_by)
OVERRIDING SYSTEM VALUE
SELECT c.job_requirement_id,
       c.organisation_id,
       c.service_user_id,
       LEFT(c.title, 200),
       COALESCE(c.description, 'Imported job posting'),
       CASE
           WHEN LOWER(COALESCE(c.formatted_work_type, '')) LIKE '%intern%' THEN (SELECT r.id FROM reference_code r JOIN reference_category x ON x.id=r.reference_category_id WHERE x.category_code='EMPLOYMENT_TYPE' AND r.reference_code='INTERNSHIP')
           WHEN LOWER(COALESCE(c.formatted_work_type, '')) LIKE '%part%' THEN (SELECT r.id FROM reference_code r JOIN reference_category x ON x.id=r.reference_category_id WHERE x.category_code='EMPLOYMENT_TYPE' AND r.reference_code='PART_TIME')
           WHEN LOWER(COALESCE(c.formatted_work_type, '')) LIKE '%full%' THEN (SELECT r.id FROM reference_code r JOIN reference_category x ON x.id=r.reference_category_id WHERE x.category_code='EMPLOYMENT_TYPE' AND r.reference_code='FULL_TIME')
           WHEN LOWER(COALESCE(c.formatted_work_type, '')) LIKE '%temporary%' THEN (SELECT r.id FROM reference_code r JOIN reference_category x ON x.id=r.reference_category_id WHERE x.category_code='EMPLOYMENT_TYPE' AND r.reference_code='TEMPORARY')
           ELSE c.contract_id
       END,
       CASE WHEN LOWER(COALESCE(c.remote_allowed, '')) IN ('true','1','yes') THEN (SELECT r.id FROM reference_code r JOIN reference_category x ON x.id=r.reference_category_id WHERE x.category_code='WORK_TYPE' AND r.reference_code='REMOTE') ELSE c.onsite_id END,
       NULLIF(c.min_salary, '')::NUMERIC(14,2),
       NULLIF(c.max_salary, '')::NUMERIC(14,2),
       CASE WHEN NULLIF(c.min_salary, '') IS NOT NULL OR NULLIF(c.max_salary, '') IS NOT NULL THEN UPPER(LEFT(NULLIF(c.currency, ''), 3)) ELSE NULL END,
       NULLIF(c.min_salary, '') IS NOT NULL OR NULLIF(c.max_salary, '') IS NOT NULL,
       c.draft_id, c.language_id, 'EXTERNAL_JOB_IMPORT', 'EXTERNAL_JOB_IMPORT'
FROM ext_job_candidates c;

CREATE TABLE IF NOT EXISTS ext_job_map (
    source_job_id BIGINT PRIMARY KEY,
    job_requirement_id BIGINT NOT NULL UNIQUE REFERENCES job_requirement(id),
    source_company_id BIGINT,
    mapped_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO ext_job_map(source_job_id, job_requirement_id, source_company_id)
SELECT source_job_id, job_requirement_id,
       source_company_id
FROM ext_job_candidates c
ON CONFLICT (source_job_id) DO NOTHING;

INSERT INTO job_requirement_location(job_requirement_id, location_text, is_primary, created_by, updated_by)
SELECT m.job_requirement_id, LEFT(NULLIF(p.location, ''), 250), TRUE, 'EXTERNAL_JOB_IMPORT', 'EXTERNAL_JOB_IMPORT'
FROM ext_job_map m
JOIN ext_job_candidates p ON p.source_job_id = m.source_job_id
WHERE NULLIF(p.location, '') IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM job_requirement_location l WHERE l.job_requirement_id=m.job_requirement_id AND l.is_primary AND l.deleted_at IS NULL);

INSERT INTO skill(skill_code, skill_name, is_active, created_by, updated_by)
SELECT DISTINCT LEFT('SRC_' || skill_abr, 50), LEFT(skill_name, 150), TRUE, 'EXTERNAL_JOB_IMPORT', 'EXTERNAL_JOB_IMPORT'
FROM ext_skill_staging
WHERE NULLIF(skill_abr, '') IS NOT NULL AND NULLIF(skill_name, '') IS NOT NULL
ON CONFLICT (skill_code) DO NOTHING;

INSERT INTO job_requirement_skill(job_requirement_id, skill_id, is_required, created_by, updated_by)
SELECT DISTINCT m.job_requirement_id, s.id, TRUE, 'EXTERNAL_JOB_IMPORT', 'EXTERNAL_JOB_IMPORT'
FROM ext_job_skill_staging js
JOIN ext_job_map m ON m.source_job_id=NULLIF(js.source_job_id, '')::NUMERIC::BIGINT
JOIN skill s ON s.skill_code=LEFT('SRC_' || js.skill_abr, 50)
WHERE NOT EXISTS (
    SELECT 1 FROM job_requirement_skill x
    WHERE x.job_requirement_id=m.job_requirement_id AND x.skill_id=s.id AND x.deleted_at IS NULL
);

CREATE TABLE IF NOT EXISTS job_requirement_salary (
    source_salary_id BIGINT PRIMARY KEY,
    job_requirement_id BIGINT NOT NULL REFERENCES job_requirement(id),
    min_salary NUMERIC(14,2),
    median_salary NUMERIC(14,2),
    max_salary NUMERIC(14,2),
    pay_period VARCHAR(30),
    currency_code CHAR(3),
    compensation_type VARCHAR(50),
    source_file VARCHAR(255) NOT NULL DEFAULT 'salaries.csv',
    imported_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO job_requirement_salary(source_salary_id, job_requirement_id, min_salary, median_salary, max_salary, pay_period, currency_code, compensation_type)
SELECT DISTINCT ON (NULLIF(s.source_salary_id, '')::NUMERIC::BIGINT)
       NULLIF(s.source_salary_id, '')::NUMERIC::BIGINT, m.job_requirement_id,
       NULLIF(s.min_salary, '')::NUMERIC(14,2), NULLIF(s.med_salary, '')::NUMERIC(14,2), NULLIF(s.max_salary, '')::NUMERIC(14,2),
       NULLIF(s.pay_period, ''), UPPER(LEFT(NULLIF(s.currency, ''), 3)), NULLIF(s.compensation_type, '')
FROM ext_salary_staging s JOIN ext_job_map m ON m.source_job_id=NULLIF(s.source_job_id, '')::NUMERIC::BIGINT
WHERE NULLIF(s.source_salary_id, '') IS NOT NULL
ORDER BY NULLIF(s.source_salary_id, '')::NUMERIC::BIGINT
ON CONFLICT (source_salary_id) DO NOTHING;

CREATE TABLE IF NOT EXISTS job_requirement_benefit (
    benefit_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    job_requirement_id BIGINT NOT NULL REFERENCES job_requirement(id),
    benefit_type VARCHAR(255) NOT NULL,
    inferred BOOLEAN NOT NULL DEFAULT FALSE,
    source_job_id BIGINT NOT NULL,
    source_file VARCHAR(255) NOT NULL DEFAULT 'benefits.csv',
    UNIQUE(job_requirement_id, benefit_type)
);

INSERT INTO job_requirement_benefit(job_requirement_id, benefit_type, inferred, source_job_id)
SELECT DISTINCT m.job_requirement_id, LEFT(b.benefit_type, 255), LOWER(COALESCE(b.inferred, '0')) IN ('1','true','yes'), m.source_job_id
FROM ext_benefit_staging b JOIN ext_job_map m ON m.source_job_id=NULLIF(b.source_job_id, '')::NUMERIC::BIGINT
WHERE NULLIF(b.benefit_type, '') IS NOT NULL
ON CONFLICT (job_requirement_id, benefit_type) DO NOTHING;

COMMIT;
