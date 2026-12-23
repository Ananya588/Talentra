-- Import job_descriptions.csv without contact-person or phone fields.
-- This creates source/import records only; it does not create live jobs.
\set ON_ERROR_STOP on
BEGIN;

CREATE TABLE IF NOT EXISTS job_description_import (
    import_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    source_job_id BIGINT NOT NULL UNIQUE,
    experience VARCHAR(80),
    qualifications VARCHAR(255),
    salary_range VARCHAR(80),
    location VARCHAR(200),
    country VARCHAR(200),
    latitude NUMERIC(10,6),
    longitude NUMERIC(10,6),
    work_type VARCHAR(50),
    company_size INTEGER,
    job_posting_date DATE,
    preference VARCHAR(30),
    job_title VARCHAR(255),
    role VARCHAR(255),
    job_portal VARCHAR(100),
    job_description TEXT,
    benefits TEXT,
    skills TEXT,
    responsibilities TEXT,
    company VARCHAR(255),
    company_profile TEXT,
    source_file VARCHAR(255) NOT NULL DEFAULT 'job_descriptions.csv',
    imported_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TEMP TABLE job_descriptions_raw (
    source_job_id TEXT,
    experience TEXT,
    qualifications TEXT,
    salary_range TEXT,
    location TEXT,
    country TEXT,
    latitude TEXT,
    longitude TEXT,
    work_type TEXT,
    company_size TEXT,
    job_posting_date TEXT,
    preference TEXT,
    contact_person TEXT,
    contact TEXT,
    job_title TEXT,
    role TEXT,
    job_portal TEXT,
    job_description TEXT,
    benefits TEXT,
    skills TEXT,
    responsibilities TEXT,
    company TEXT,
    company_profile TEXT
) ON COMMIT DROP;

\copy job_descriptions_raw FROM '/Users/Ananya/Downloads/job_descriptions.csv' WITH (FORMAT csv, HEADER true, NULL '')

INSERT INTO job_description_import (
    source_job_id, experience, qualifications, salary_range, location, country,
    latitude, longitude, work_type, company_size, job_posting_date, preference,
    job_title, role, job_portal, job_description, benefits, skills,
    responsibilities, company, company_profile
)
SELECT
    source_job_id::BIGINT,
    NULLIF(experience, ''),
    NULLIF(qualifications, ''),
    NULLIF(salary_range, ''),
    NULLIF(location, ''),
    NULLIF(country, ''),
    NULLIF(latitude, '')::NUMERIC(10,6),
    NULLIF(longitude, '')::NUMERIC(10,6),
    NULLIF(work_type, ''),
    NULLIF(company_size, '')::INTEGER,
    NULLIF(job_posting_date, '')::DATE,
    NULLIF(preference, ''),
    NULLIF(job_title, ''),
    NULLIF(role, ''),
    NULLIF(job_portal, ''),
    NULLIF(job_description, ''),
    NULLIF(benefits, ''),
    NULLIF(skills, ''),
    NULLIF(responsibilities, ''),
    NULLIF(company, ''),
    NULLIF(company_profile, '')
FROM job_descriptions_raw
ON CONFLICT (source_job_id) DO NOTHING;

COMMIT;
