-- Load recruitment_decision_tree.csv into a dedicated Talentra import table.
-- This is source/staging data, not user, job or application data.
-- The source file contains anonymized classification records without Talentra IDs.
\set ON_ERROR_STOP on
BEGIN;

CREATE TABLE IF NOT EXISTS recruitment_decision_tree_import (
    import_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    source_serial_no INTEGER NOT NULL UNIQUE,
    gender VARCHAR(20),
    python_exp VARCHAR(3) CHECK (python_exp IN ('Yes', 'No') OR python_exp IS NULL),
    experience_years NUMERIC(4,1) CHECK (experience_years >= 0 OR experience_years IS NULL),
    education VARCHAR(30) CHECK (education IN ('Graduate', 'Not Graduate') OR education IS NULL),
    internship VARCHAR(3) CHECK (internship IN ('Yes', 'No') OR internship IS NULL),
    score NUMERIC(14,2) NOT NULL,
    salary_10e4 NUMERIC(14,2) CHECK (salary_10e4 >= 0 OR salary_10e4 IS NULL),
    offer_history SMALLINT CHECK (offer_history IN (0, 1) OR offer_history IS NULL),
    location VARCHAR(30) NOT NULL,
    recruitment_status CHAR(1) NOT NULL CHECK (recruitment_status IN ('Y', 'N')),
    source_file VARCHAR(255) NOT NULL DEFAULT 'recruitment_decision_tree.csv',
    imported_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TEMP TABLE recruitment_decision_tree_raw (
    serial_no TEXT,
    gender TEXT,
    python_exp TEXT,
    experience_years TEXT,
    education TEXT,
    internship TEXT,
    score TEXT,
    salary_10e4 TEXT,
    offer_history TEXT,
    location TEXT,
    recruitment_status TEXT
) ON COMMIT DROP;

\copy recruitment_decision_tree_raw FROM '/Users/Ananya/Downloads/recruitment_decision_tree.csv' WITH (FORMAT csv, HEADER true, NULL '')

INSERT INTO recruitment_decision_tree_import (
    source_serial_no, gender, python_exp, experience_years, education,
    internship, score, salary_10e4, offer_history, location, recruitment_status
)
SELECT
    serial_no::INTEGER,
    NULLIF(gender, ''),
    NULLIF(python_exp, ''),
    NULLIF(experience_years, '')::NUMERIC(4,1),
    NULLIF(education, ''),
    NULLIF(internship, ''),
    score::NUMERIC(14,2),
    NULLIF(salary_10e4, '')::NUMERIC(14,2),
    NULLIF(offer_history, '')::SMALLINT,
    location,
    recruitment_status
FROM recruitment_decision_tree_raw
ON CONFLICT (source_serial_no) DO UPDATE SET
    gender = EXCLUDED.gender,
    python_exp = EXCLUDED.python_exp,
    experience_years = EXCLUDED.experience_years,
    education = EXCLUDED.education,
    internship = EXCLUDED.internship,
    score = EXCLUDED.score,
    salary_10e4 = EXCLUDED.salary_10e4,
    offer_history = EXCLUDED.offer_history,
    location = EXCLUDED.location,
    recruitment_status = EXCLUDED.recruitment_status,
    source_file = EXCLUDED.source_file,
    imported_at = CURRENT_TIMESTAMP;

COMMIT;
