# B12 — Profile Column List

**Source of truth:** `database/004_profile_schema_and_constraints.sql`. This inventory describes the physical DDL, not the conflicting legacy design draft. `NN` = NOT NULL; `NULL` = nullable. All timestamps are `TIMESTAMPTZ`. Identifiers are `BIGINT` except where noted. Classification is a project-level provisional label and still requires confirmation against the official docket/security policy, which is not in this workspace.

## Column inventory

### `candidate_profile`

| Column | Type | Null/key/default | Meaning / classification |
|---|---|---|---|
| id | BIGINT | NN, PK, identity | Internal profile identifier. |
| user_id | BIGINT | NN, no FK | Administration identity reference; Internal. |
| full_name | VARCHAR(150) | NN | Candidate name; Personal. |
| preferred_name | VARCHAR(150) | NULL | Preferred form of address; Personal. |
| professional_headline | VARCHAR(250) | NULL | Candidate headline; Personal. |
| professional_summary | VARCHAR(2000) | NULL | Candidate summary; Personal. |
| city_id | BIGINT | NULL, FK city(id) | Location reference; Personal. |
| created_at | TIMESTAMPTZ | NN, DEFAULT CURRENT_TIMESTAMP | Creation time; Internal. |
| created_by | VARCHAR(150) | NN | Creating actor label; Internal. |
| updated_at | TIMESTAMPTZ | NN, DEFAULT CURRENT_TIMESTAMP | Last-update time; Internal. |
| updated_by | VARCHAR(150) | NN | Updating actor label; Internal. |
| deleted_at | TIMESTAMPTZ | NULL | Soft-delete time; Internal. |

### `resume_template`

`id BIGINT NN PK identity` (Internal); `template_code VARCHAR(50) NN UNIQUE` (Internal); `template_name VARCHAR(150) NN` (Internal); `template_description VARCHAR(500) NULL` (Internal); `is_active BOOLEAN NN DEFAULT TRUE` (Internal); `created_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`, `created_by VARCHAR(150) NN`, `updated_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`, `updated_by VARCHAR(150) NN`, `deleted_at TIMESTAMPTZ NULL` (all Internal).

### `candidate_contact`

`id BIGINT NN PK identity` (Internal); `candidate_profile_id BIGINT NN FK` (Internal); `contact_type_code_id BIGINT NN FK reference_code(id)` (Internal); `contact_value VARCHAR(254) NN` (Personal); `country_id BIGINT NULL FK country(id)` (Personal); `is_primary BOOLEAN NN DEFAULT FALSE` (Internal); `created_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`, `created_by VARCHAR(150) NN`, `updated_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`, `updated_by VARCHAR(150) NN`, `deleted_at TIMESTAMPTZ NULL` (audit/lifecycle fields: Internal).

### `candidate_education`

`id BIGINT NN PK identity` (Internal); `candidate_profile_id BIGINT NN FK` (Internal); `institution_name VARCHAR(200) NN` (Personal); `qualification_code_id BIGINT NULL FK reference_code(id)` (Personal); `field_of_study VARCHAR(150) NULL` (Personal); `start_date DATE NULL`, `end_date DATE NULL` (Personal); `grade_value VARCHAR(50) NULL`, `grade_type_code_id BIGINT NULL FK reference_code(id)` (Personal); `is_current BOOLEAN NN DEFAULT FALSE` (Internal); `created_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`, `created_by VARCHAR(150) NN`, `updated_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`, `updated_by VARCHAR(150) NN`, `deleted_at TIMESTAMPTZ NULL` (audit/lifecycle fields: Internal).

### `candidate_experience`

`id BIGINT NN PK identity` (Internal); `candidate_profile_id BIGINT NN FK` (Internal); `company_name VARCHAR(200) NN`, `job_title VARCHAR(150) NN` (Personal); `employment_type_code_id BIGINT NULL FK`, `work_type_code_id BIGINT NULL FK`, `city_id BIGINT NULL FK city(id)` (Personal); `start_date DATE NN`, `end_date DATE NULL`, `is_current BOOLEAN NN DEFAULT FALSE`, `job_description VARCHAR(3000) NULL` (Personal); `created_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`, `created_by VARCHAR(150) NN`, `updated_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`, `updated_by VARCHAR(150) NN`, `deleted_at TIMESTAMPTZ NULL` (audit/lifecycle fields: Internal).

### `candidate_skill`

`id BIGINT NN PK identity` (Internal); `candidate_profile_id BIGINT NN FK` (Internal); `skill_id BIGINT NN FK skill(id)` (Internal); `proficiency_code_id BIGINT NULL FK reference_code(id)` (Personal); `years_of_experience NUMERIC(3,1) NULL` (Personal); `created_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`, `created_by VARCHAR(150) NN`, `updated_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`, `updated_by VARCHAR(150) NN`, `deleted_at TIMESTAMPTZ NULL` (audit/lifecycle fields: Internal).

### `candidate_language`

`id BIGINT NN PK identity` (Internal); `candidate_profile_id BIGINT NN FK` (Internal); `language_id BIGINT NN FK language(id)` (Personal); `proficiency_code_id BIGINT NULL FK reference_code(id)` (Personal); `can_read BOOLEAN NN DEFAULT FALSE`, `can_write BOOLEAN NN DEFAULT FALSE`, `can_speak BOOLEAN NN DEFAULT FALSE` (Personal); `created_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`, `created_by VARCHAR(150) NN`, `updated_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`, `updated_by VARCHAR(150) NN`, `deleted_at TIMESTAMPTZ NULL` (audit/lifecycle fields: Internal).

### `candidate_project`

`id BIGINT NN PK identity` (Internal); `candidate_profile_id BIGINT NN FK` (Internal); `project_title VARCHAR(200) NN`, `project_description VARCHAR(3000) NULL`, `role VARCHAR(150) NULL`, `outcome VARCHAR(1000) NULL` (Personal); `language_id BIGINT NULL FK language(id)` (Internal); `project_url VARCHAR(2048) NULL`, `repository_url VARCHAR(2048) NULL` (Public when supplied); `start_date DATE NULL`, `end_date DATE NULL` (Personal); `created_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`, `created_by VARCHAR(150) NN`, `updated_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`, `updated_by VARCHAR(150) NN`, `deleted_at TIMESTAMPTZ NULL` (audit/lifecycle fields: Internal).

### `candidate_resume`

`id BIGINT NN PK identity` (Internal); `candidate_profile_id BIGINT NN FK` (Internal); `resume_title VARCHAR(200) NN` (Personal); `resume_template_id BIGINT NULL FK resume_template(id)` (Internal); `is_default BOOLEAN NN DEFAULT FALSE` (Internal); `created_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`, `created_by VARCHAR(150) NN`, `updated_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`, `updated_by VARCHAR(150) NN`, `deleted_at TIMESTAMPTZ NULL` (audit/lifecycle fields: Internal).

### `candidate_resume_version`

`id BIGINT NN PK identity` (Internal); `candidate_resume_id BIGINT NN FK` (Internal); `version_number INTEGER NN` (Internal); `file_name VARCHAR(255) NN` (Personal); `file_storage_key VARCHAR(500) NN` (Sensitive); `file_format_code_id BIGINT NN FK reference_code(id)` (Internal); `file_size_bytes BIGINT NULL`, `file_checksum VARCHAR(128) NULL` (Internal); `language_id BIGINT NULL FK language(id)` (Internal); `uploaded_at TIMESTAMPTZ NN`; `created_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`, `created_by VARCHAR(150) NN`, `updated_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`, `updated_by VARCHAR(150) NN` (audit: Internal).

### `candidate_assessment`

`id BIGINT NN PK identity` (Internal); `candidate_profile_id BIGINT NN FK` (Internal); `assessment_name VARCHAR(200) NN`, `assessment_type_code_id BIGINT NULL FK reference_code(id)` (Personal); `score NUMERIC(7,2) NULL`, `max_score NUMERIC(7,2) NULL` (Personal); `result_status_code_id BIGINT NN FK reference_code(id)` (Internal); `completed_at TIMESTAMPTZ NULL` (Personal); `created_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`, `created_by VARCHAR(150) NN`, `updated_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`, `updated_by VARCHAR(150) NN`, `deleted_at TIMESTAMPTZ NULL` (audit/lifecycle: Internal).

### `candidate_course_enrolment`

`id BIGINT NN PK identity` (Internal); `candidate_profile_id BIGINT NN FK` (Internal); `course_name VARCHAR(200) NN`, `provider_name VARCHAR(200) NULL` (Personal); `course_enrolment_status_code_id BIGINT NN FK reference_code(id)` (Internal); `enrolled_at DATE NULL`, `completed_at DATE NULL`, `certificate_url VARCHAR(2048) NULL` (Personal); `created_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`, `created_by VARCHAR(150) NN`, `updated_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`, `updated_by VARCHAR(150) NN`, `deleted_at TIMESTAMPTZ NULL` (audit/lifecycle: Internal).

### `profile_completion`

`id BIGINT NN PK identity` (Internal); `candidate_profile_id BIGINT NN FK` (Internal); `completion_percentage NUMERIC(5,2) NN` (Internal); `scoring_version VARCHAR(30) NN` (Internal); `calculated_at TIMESTAMPTZ NN` (Internal); `created_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`, `created_by VARCHAR(150) NN`, `updated_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`, `updated_by VARCHAR(150) NN` (audit: Internal).

### `profile_view_history`

`id BIGINT NN PK identity` (Internal); `candidate_profile_id BIGINT NN FK` (Personal); `viewer_user_id BIGINT NN, no FK` (Personal); `viewed_at TIMESTAMPTZ NN` (Internal); `view_source_code_id BIGINT NULL FK reference_code(id)` (Internal); `created_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`, `created_by VARCHAR(150) NN`, `updated_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`, `updated_by VARCHAR(150) NN` (audit: Internal).

### `candidate_activity_log`

`id BIGINT NN PK identity` (Internal); `candidate_profile_id BIGINT NN FK` (Personal); `actor_user_id BIGINT NULL, no FK` (Personal); `activity_type_code_id BIGINT NN FK reference_code(id)` (Internal); `activity_description VARCHAR(1000) NULL` (Personal); `activity_timestamp TIMESTAMPTZ NN` (Internal); `created_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`, `created_by VARCHAR(150) NN`, `updated_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`, `updated_by VARCHAR(150) NN` (audit: Internal).

## Defaults and constraint index

Identity PKs use `GENERATED ALWAYS AS IDENTITY`; audit timestamps shown with a default use `CURRENT_TIMESTAMP`. Other notable defaults are booleans listed above. Checks and uniqueness rules are enumerated in `B13_Profile_Column_Validation.md`; all referenced source columns, lengths, and nullability above are transcribed from the DDL.
