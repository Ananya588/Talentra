-- Import the supplied jobs/companies dataset into source-preserving staging tables.
-- Run once per source snapshot. No contact-person or phone fields are present in
-- these files; raw source values are retained as text until mapping validation.
\set ON_ERROR_STOP on
BEGIN;

CREATE TABLE IF NOT EXISTS ext_company_staging (
    source_company_id TEXT,
    name TEXT,
    description TEXT,
    company_size TEXT,
    state TEXT,
    country TEXT,
    city TEXT,
    zip_code TEXT,
    address TEXT,
    url TEXT,
    source_file TEXT NOT NULL DEFAULT 'companies.csv',
    talentra_organisation_id BIGINT
);
CREATE TABLE IF NOT EXISTS ext_company_industry_staging (source_company_id TEXT, industry TEXT, source_file TEXT NOT NULL DEFAULT 'company_industries.csv');
CREATE TABLE IF NOT EXISTS ext_company_speciality_staging (source_company_id TEXT, speciality TEXT, source_file TEXT NOT NULL DEFAULT 'company_specialities.csv');
CREATE TABLE IF NOT EXISTS ext_employee_count_staging (source_company_id TEXT, employee_count TEXT, follower_count TEXT, time_recorded TEXT, source_file TEXT NOT NULL DEFAULT 'employee_counts.csv');
CREATE TABLE IF NOT EXISTS ext_benefit_staging (source_job_id TEXT, inferred TEXT, benefit_type TEXT, source_file TEXT NOT NULL DEFAULT 'benefits.csv');
CREATE TABLE IF NOT EXISTS ext_job_industry_staging (source_job_id TEXT, industry_id TEXT, source_file TEXT NOT NULL DEFAULT 'job_industries.csv');
CREATE TABLE IF NOT EXISTS ext_job_skill_staging (source_job_id TEXT, skill_abr TEXT, source_file TEXT NOT NULL DEFAULT 'job_skills.csv');
CREATE TABLE IF NOT EXISTS ext_salary_staging (source_salary_id TEXT, source_job_id TEXT, max_salary TEXT, med_salary TEXT, min_salary TEXT, pay_period TEXT, currency TEXT, compensation_type TEXT, source_file TEXT NOT NULL DEFAULT 'salaries.csv');
CREATE TABLE IF NOT EXISTS ext_industry_staging (industry_id TEXT, industry_name TEXT, source_file TEXT NOT NULL DEFAULT 'industries.csv');
CREATE TABLE IF NOT EXISTS ext_skill_staging (skill_abr TEXT, skill_name TEXT, source_file TEXT NOT NULL DEFAULT 'skills.csv');
CREATE TABLE IF NOT EXISTS ext_posting_staging (
    source_job_id TEXT, company_name TEXT, title TEXT, description TEXT,
    max_salary TEXT, pay_period TEXT, location TEXT, source_company_id TEXT,
    views TEXT, med_salary TEXT, min_salary TEXT, formatted_work_type TEXT,
    applies TEXT, original_listed_time TEXT, remote_allowed TEXT,
    job_posting_url TEXT, application_url TEXT, application_type TEXT,
    expiry TEXT, closed_time TEXT, formatted_experience_level TEXT,
    skills_desc TEXT, listed_time TEXT, posting_domain TEXT, sponsored TEXT,
    work_type TEXT, currency TEXT, compensation_type TEXT, normalized_salary TEXT,
    zip_code TEXT, fips TEXT, source_file TEXT NOT NULL DEFAULT 'postings.csv'
);

\copy ext_company_staging(source_company_id,name,description,company_size,state,country,city,zip_code,address,url) FROM '/Users/Ananya/Downloads/archive/companies/companies.csv' WITH (FORMAT csv, HEADER true, NULL '')
\copy ext_company_industry_staging(source_company_id,industry) FROM '/Users/Ananya/Downloads/archive/companies/company_industries.csv' WITH (FORMAT csv, HEADER true, NULL '')
\copy ext_company_speciality_staging(source_company_id,speciality) FROM '/Users/Ananya/Downloads/archive/companies/company_specialities.csv' WITH (FORMAT csv, HEADER true, NULL '')
\copy ext_employee_count_staging(source_company_id,employee_count,follower_count,time_recorded) FROM '/Users/Ananya/Downloads/archive/companies/employee_counts.csv' WITH (FORMAT csv, HEADER true, NULL '')
\copy ext_benefit_staging(source_job_id,inferred,benefit_type) FROM '/Users/Ananya/Downloads/archive/jobs/benefits.csv' WITH (FORMAT csv, HEADER true, NULL '')
\copy ext_job_industry_staging(source_job_id,industry_id) FROM '/Users/Ananya/Downloads/archive/jobs/job_industries.csv' WITH (FORMAT csv, HEADER true, NULL '')
\copy ext_job_skill_staging(source_job_id,skill_abr) FROM '/Users/Ananya/Downloads/archive/jobs/job_skills.csv' WITH (FORMAT csv, HEADER true, NULL '')
\copy ext_salary_staging(source_salary_id,source_job_id,max_salary,med_salary,min_salary,pay_period,currency,compensation_type) FROM '/Users/Ananya/Downloads/archive/jobs/salaries.csv' WITH (FORMAT csv, HEADER true, NULL '')
\copy ext_industry_staging(industry_id,industry_name) FROM '/Users/Ananya/Downloads/archive/mappings/industries.csv' WITH (FORMAT csv, HEADER true, NULL '')
\copy ext_skill_staging(skill_abr,skill_name) FROM '/Users/Ananya/Downloads/archive/mappings/skills.csv' WITH (FORMAT csv, HEADER true, NULL '')
\copy ext_posting_staging(source_job_id,company_name,title,description,max_salary,pay_period,location,source_company_id,views,med_salary,min_salary,formatted_work_type,applies,original_listed_time,remote_allowed,job_posting_url,application_url,application_type,expiry,closed_time,formatted_experience_level,skills_desc,listed_time,posting_domain,sponsored,work_type,currency,compensation_type,normalized_salary,zip_code,fips) FROM '/Users/Ananya/Downloads/archive/postings.csv' WITH (FORMAT csv, HEADER true, NULL '')

COMMIT;
