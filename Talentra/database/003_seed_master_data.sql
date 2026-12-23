
-- =====================================================
-- TALENTRA: MASTER DATA SEED
-- Sample data for development and testing
-- =====================================================

BEGIN;

-- -----------------------------------------------------
-- 1. COUNTRIES
-- -----------------------------------------------------

INSERT INTO country (
    country_code, country_name, created_by, updated_by
)
VALUES
    ('IN', 'India', 'system:seed', 'system:seed'),
    ('US', 'United States', 'system:seed', 'system:seed'),
    ('GB', 'United Kingdom', 'system:seed', 'system:seed')
ON CONFLICT (country_code) DO NOTHING;


-- -----------------------------------------------------
-- 2. STATES
-- -----------------------------------------------------

INSERT INTO state (
    country_id, state_name, created_by, updated_by
)
SELECT c.id, v.state_name, 'system:seed', 'system:seed'
FROM country c
JOIN (
    VALUES
        ('IN', 'Maharashtra'),
        ('IN', 'Tamil Nadu'),
        ('IN', 'Karnataka'),
        ('IN', 'Delhi'),
        ('IN', 'Gujarat'),
        ('US', 'California'),
        ('GB', 'England')
) AS v(country_code, state_name)
    ON c.country_code = v.country_code
ON CONFLICT (country_id, state_name) DO NOTHING;


-- -----------------------------------------------------
-- 3. CITIES
-- -----------------------------------------------------

INSERT INTO city (
    state_id, city_name, created_by, updated_by
)
SELECT s.id, v.city_name, 'system:seed', 'system:seed'
FROM state s
JOIN country c ON c.id = s.country_id
JOIN (
    VALUES
        ('IN', 'Maharashtra', 'Mumbai'),
        ('IN', 'Maharashtra', 'Pune'),
        ('IN', 'Maharashtra', 'Nagpur'),
        ('IN', 'Maharashtra', 'Nashik'),
        ('IN', 'Tamil Nadu', 'Chennai'),
        ('IN', 'Tamil Nadu', 'Coimbatore'),
        ('IN', 'Karnataka', 'Bengaluru'),
        ('IN', 'Delhi', 'New Delhi'),
        ('IN', 'Gujarat', 'Ahmedabad'),
        ('US', 'California', 'San Francisco'),
        ('GB', 'England', 'London')
) AS v(country_code, state_name, city_name)
    ON c.country_code = v.country_code
   AND s.state_name = v.state_name
ON CONFLICT (state_id, city_name) DO NOTHING;


-- -----------------------------------------------------
-- 4. SKILLS
-- -----------------------------------------------------

INSERT INTO skill (
    skill_code, skill_name, created_by, updated_by
)
VALUES
    ('PYTHON', 'Python', 'system:seed', 'system:seed'),
    ('JAVA', 'Java', 'system:seed', 'system:seed'),
    ('C_PLUS_PLUS', 'C++', 'system:seed', 'system:seed'),
    ('SQL', 'SQL', 'system:seed', 'system:seed'),
    ('POSTGRESQL', 'PostgreSQL', 'system:seed', 'system:seed'),
    ('HTML', 'HTML', 'system:seed', 'system:seed'),
    ('CSS', 'CSS', 'system:seed', 'system:seed'),
    ('JAVASCRIPT', 'JavaScript', 'system:seed', 'system:seed'),
    ('REACT', 'React', 'system:seed', 'system:seed'),
    ('MACHINE_LEARNING', 'Machine Learning', 'system:seed', 'system:seed'),
    ('DATA_ANALYSIS', 'Data Analysis', 'system:seed', 'system:seed'),
    ('AWS', 'Amazon Web Services', 'system:seed', 'system:seed'),
    ('GIT', 'Git', 'system:seed', 'system:seed'),
    ('DOCKER', 'Docker', 'system:seed', 'system:seed'),
    ('CYBERSECURITY', 'Cybersecurity', 'system:seed', 'system:seed')
ON CONFLICT (skill_code) DO NOTHING;


-- -----------------------------------------------------
-- 5. SKILL TRANSLATIONS
-- English is the initial language.
-- -----------------------------------------------------

INSERT INTO skill_translation (
    skill_id, language_id, translated_name,
    created_by, updated_by
)
SELECT
    s.id,
    l.id,
    s.skill_name,
    'system:seed',
    'system:seed'
FROM skill s
CROSS JOIN language l
WHERE l.language_code = 'en'
ON CONFLICT (skill_id, language_id) DO NOTHING;


-- -----------------------------------------------------
-- 6. REFERENCE CODES
-- -----------------------------------------------------

INSERT INTO reference_code (
    reference_category_id,
    reference_code,
    sort_order,
    created_by,
    updated_by
)
SELECT
    rc.id,
    v.reference_code,
    v.sort_order,
    'system:seed',
    'system:seed'
FROM reference_category rc
JOIN (
    VALUES
        -- Employment types
        ('EMPLOYMENT_TYPE', 'FULL_TIME', 1),
        ('EMPLOYMENT_TYPE', 'PART_TIME', 2),
        ('EMPLOYMENT_TYPE', 'CONTRACT', 3),
        ('EMPLOYMENT_TYPE', 'INTERNSHIP', 4),
        ('EMPLOYMENT_TYPE', 'TEMPORARY', 5),

        -- Work types
        ('WORK_TYPE', 'ON_SITE', 1),
        ('WORK_TYPE', 'REMOTE', 2),
        ('WORK_TYPE', 'HYBRID', 3),

        -- Industries
        ('INDUSTRY', 'INFORMATION_TECHNOLOGY', 1),
        ('INDUSTRY', 'FINANCE', 2),
        ('INDUSTRY', 'HEALTHCARE', 3),
        ('INDUSTRY', 'EDUCATION', 4),
        ('INDUSTRY', 'MANUFACTURING', 5),

        -- Job roles
        ('JOB_ROLE', 'SOFTWARE_DEVELOPER', 1),
        ('JOB_ROLE', 'DATA_ANALYST', 2),
        ('JOB_ROLE', 'DATABASE_ADMINISTRATOR', 3),
        ('JOB_ROLE', 'WEB_DEVELOPER', 4),
        ('JOB_ROLE', 'CYBERSECURITY_ANALYST', 5),

        -- Qualifications
        ('QUALIFICATION', 'HIGHER_SECONDARY', 1),
        ('QUALIFICATION', 'DIPLOMA', 2),
        ('QUALIFICATION', 'BACHELORS', 3),
        ('QUALIFICATION', 'MASTERS', 4),
        ('QUALIFICATION', 'DOCTORATE', 5)
) AS v(category_code, reference_code, sort_order)
    ON rc.category_code = v.category_code
ON CONFLICT (reference_category_id, reference_code) DO NOTHING;


-- -----------------------------------------------------
-- 7. REFERENCE CODE TRANSLATIONS
-- English display names
-- -----------------------------------------------------

INSERT INTO reference_code_translation (
    reference_code_id,
    language_id,
    display_name,
    created_by,
    updated_by
)
SELECT
    r.id,
    l.id,
    v.display_name,
    'system:seed',
    'system:seed'
FROM reference_code r
JOIN reference_category rc
    ON rc.id = r.reference_category_id
JOIN language l
    ON l.language_code = 'en'
JOIN (
    VALUES
        ('EMPLOYMENT_TYPE', 'FULL_TIME', 'Full Time'),
        ('EMPLOYMENT_TYPE', 'PART_TIME', 'Part Time'),
        ('EMPLOYMENT_TYPE', 'CONTRACT', 'Contract'),
        ('EMPLOYMENT_TYPE', 'INTERNSHIP', 'Internship'),
        ('EMPLOYMENT_TYPE', 'TEMPORARY', 'Temporary'),

        ('WORK_TYPE', 'ON_SITE', 'On-site'),
        ('WORK_TYPE', 'REMOTE', 'Remote'),
        ('WORK_TYPE', 'HYBRID', 'Hybrid'),

        ('INDUSTRY', 'INFORMATION_TECHNOLOGY', 'Information Technology'),
        ('INDUSTRY', 'FINANCE', 'Finance'),
        ('INDUSTRY', 'HEALTHCARE', 'Healthcare'),
        ('INDUSTRY', 'EDUCATION', 'Education'),
        ('INDUSTRY', 'MANUFACTURING', 'Manufacturing'),

        ('JOB_ROLE', 'SOFTWARE_DEVELOPER', 'Software Developer'),
        ('JOB_ROLE', 'DATA_ANALYST', 'Data Analyst'),
        ('JOB_ROLE', 'DATABASE_ADMINISTRATOR', 'Database Administrator'),
        ('JOB_ROLE', 'WEB_DEVELOPER', 'Web Developer'),
        ('JOB_ROLE', 'CYBERSECURITY_ANALYST', 'Cybersecurity Analyst'),

        ('QUALIFICATION', 'HIGHER_SECONDARY', 'Higher Secondary'),
        ('QUALIFICATION', 'DIPLOMA', 'Diploma'),
        ('QUALIFICATION', 'BACHELORS', 'Bachelor''s Degree'),
        ('QUALIFICATION', 'MASTERS', 'Master''s Degree'),
        ('QUALIFICATION', 'DOCTORATE', 'Doctorate')
) AS v(category_code, reference_code, display_name)
    ON rc.category_code = v.category_code
   AND r.reference_code = v.reference_code
ON CONFLICT (reference_code_id, language_id) DO NOTHING;

COMMIT;
