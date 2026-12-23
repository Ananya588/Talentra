# B14 — Jobs and Applications Column List

**Source of truth:** `database/005_jobs_applications_schema_and_constraints.sql`. `NN` = NOT NULL; `NULL` = nullable. All `id` columns are `BIGINT GENERATED ALWAYS AS IDENTITY`; timestamp fields are `TIMESTAMPTZ`. The listed classifications are provisional; the official docket is absent.

## Physical column inventory

### `job_requirement`

`id BIGINT NN PK identity` (Internal); `organisation_id BIGINT NN, no FK` (Internal); `created_by_user_id BIGINT NN, no FK` (Personal); `job_title VARCHAR(200) NN`, `job_description TEXT NN` (Public after publication, otherwise Internal); `job_role_code_id BIGINT NULL FK reference_code`, `industry_code_id BIGINT NULL FK reference_code` (Internal); `employment_type_code_id BIGINT NN FK`, `work_type_code_id BIGINT NN FK` (Public after publication); `experience_min_years NUMERIC(4,1) NULL`, `experience_max_years NUMERIC(4,1) NULL` (Public after publication); `salary_min_amount NUMERIC(14,2) NULL`, `salary_max_amount NUMERIC(14,2) NULL`, `salary_currency_code CHAR(3) NULL`, `salary_disclosed BOOLEAN NN DEFAULT FALSE` (Public after publication; salary visibility needs policy); `consultant_open BOOLEAN NN DEFAULT FALSE` (Internal); `publish_status_code_id BIGINT NN FK` (Internal); `published_at TIMESTAMPTZ NULL`, `application_open_at TIMESTAMPTZ NULL`, `application_close_at TIMESTAMPTZ NULL` (Internal/publication data); `timezone_name VARCHAR(64) NULL` (Internal); `content_language_id BIGINT NULL FK language(id)` (Internal); `created_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`, `created_by VARCHAR(150) NN`, `updated_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`, `updated_by VARCHAR(150) NN`, `deleted_at TIMESTAMPTZ NULL` (Internal).

### `job_position`

`id BIGINT NN PK identity`; `job_requirement_id BIGINT NN FK`; `position_title VARCHAR(200) NN`; `vacancy_count INTEGER NN`; `position_description TEXT NULL`; `sort_order INTEGER NN DEFAULT 1`; `created_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`; `created_by VARCHAR(150) NN`; `updated_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`; `updated_by VARCHAR(150) NN`; `deleted_at TIMESTAMPTZ NULL`. Titles/descriptions are public after publication; identifiers, ordering, and audit data are Internal. Checks require positive vacancy/sort order; `(job_requirement_id, sort_order)` is unique.

### `job_requirement_location`

`id BIGINT NN PK identity`; `job_requirement_id BIGINT NN FK`; `city_id BIGINT NULL FK city(id)`; `state_id BIGINT NULL FK state(id)`; `country_id BIGINT NULL FK country(id)`; `location_text VARCHAR(250) NULL`; `is_primary BOOLEAN NN DEFAULT FALSE`; `created_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`; `created_by VARCHAR(150) NN`; `updated_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`; `updated_by VARCHAR(150) NN`; `deleted_at TIMESTAMPTZ NULL`. Location is public after publication; audit fields are Internal. At least one location field is required; one active primary location is enforced.

### `job_requirement_skill`

`id BIGINT NN PK identity`; `job_requirement_id BIGINT NN FK`; `skill_id BIGINT NN FK skill(id)`; `is_required BOOLEAN NN DEFAULT TRUE`; `minimum_experience_years NUMERIC(4,1) NULL`; `created_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`; `created_by VARCHAR(150) NN`; `updated_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`; `updated_by VARCHAR(150) NN`; `deleted_at TIMESTAMPTZ NULL`. Skill requirements are public after publication; audit is Internal. Nonnegative experience and active-pair uniqueness are enforced.

### `job_questionnaire`

`id BIGINT NN PK identity`; `job_requirement_id BIGINT NN FK`; `questionnaire_stage_code_id BIGINT NN FK reference_code`; `questionnaire_title VARCHAR(200) NN`; `instructions TEXT NULL`; `is_mandatory BOOLEAN NN DEFAULT FALSE`; `is_active BOOLEAN NN DEFAULT TRUE`; `created_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`; `created_by VARCHAR(150) NN`; `updated_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`; `updated_by VARCHAR(150) NN`; `deleted_at TIMESTAMPTZ NULL`. Questionnaire content is Internal until used; instructions may be candidate-facing.

### `questionnaire_question`

`id BIGINT NN PK identity`; `job_questionnaire_id BIGINT NN FK`; `question_text TEXT NN`; `question_type_code_id BIGINT NN FK reference_code`; `is_required BOOLEAN NN DEFAULT FALSE`; `sort_order INTEGER NN`; `created_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`; `created_by VARCHAR(150) NN`; `updated_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`; `updated_by VARCHAR(150) NN`; `deleted_at TIMESTAMPTZ NULL`. Question text is candidate-facing; definition/audit fields are Internal. Sort order is positive and unique per questionnaire.

### `questionnaire_option`

`id BIGINT NN PK identity`; `questionnaire_question_id BIGINT NN FK`; `option_text VARCHAR(500) NN`; `sort_order INTEGER NN`; `created_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`; `created_by VARCHAR(150) NN`; `updated_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`; `updated_by VARCHAR(150) NN`; `deleted_at TIMESTAMPTZ NULL`. Text is candidate-facing; audit is Internal. Sort order is positive and unique per question.

### `job_application`

`id BIGINT NN PK identity`; `job_requirement_id BIGINT NN FK`; `candidate_profile_id BIGINT NN FK`; `candidate_resume_id BIGINT NULL FK`; `application_status_code_id BIGINT NN FK reference_code`; `applied_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`; `cover_letter TEXT NULL`; `withdrawn_at TIMESTAMPTZ NULL`; `source_code_id BIGINT NULL FK reference_code`; `created_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`; `created_by VARCHAR(150) NN`; `updated_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`; `updated_by VARCHAR(150) NN`; `deleted_at TIMESTAMPTZ NULL`. Application/cover letter is Personal; status/source/audit is Internal. One active application per candidate/requirement is enforced.

### `application_status_history`

`id BIGINT NN PK identity`; `job_application_id BIGINT NN FK`; `application_status_code_id BIGINT NN FK reference_code`; `changed_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`; `changed_by_user_id BIGINT NULL, no FK`; `changed_by_actor VARCHAR(150) NN`; `change_reason VARCHAR(1000) NULL`; `created_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`; `created_by VARCHAR(150) NN`. History/reason may be Personal; actor/status/audit are Internal. Append-only trigger.

### `candidate_job_search_history`

`id BIGINT NN PK identity`; `candidate_profile_id BIGINT NN FK`; `search_text VARCHAR(500) NULL`; `job_role_code_id BIGINT NULL FK reference_code`; `city_id BIGINT NULL FK city(id)`; `work_type_code_id BIGINT NULL FK reference_code`; `searched_at TIMESTAMPTZ NN`; `result_count INTEGER NULL`; `created_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`; `created_by VARCHAR(150) NN`. Search details are Personal; result count/audit Internal. Result count must be nonnegative; append-only trigger.

### `job_shortlist_history`

`id BIGINT NN PK identity`; `job_requirement_id BIGINT NN FK`; `candidate_profile_id BIGINT NN FK`; `actor_user_id BIGINT NN, no FK`; `action_code_id BIGINT NN FK reference_code`; `action_at TIMESTAMPTZ NN`; `reason VARCHAR(500) NULL`; `created_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`; `created_by VARCHAR(150) NN`. Candidate/actor/reason are Personal; action/audit Internal. Append-only trigger.

### `job_bookmark_history`

`id BIGINT NN PK identity`; `organisation_id BIGINT NN, no FK`; `candidate_profile_id BIGINT NN FK`; `actor_user_id BIGINT NN, no FK`; `action_code_id BIGINT NN FK reference_code`; `action_at TIMESTAMPTZ NN`; `reason VARCHAR(500) NULL`; `created_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`; `created_by VARCHAR(150) NN`. Candidate/actor/reason are Personal; action/audit Internal. Append-only trigger.

### `candidate_questionnaire_response`

`id BIGINT NN PK identity`; `job_questionnaire_id BIGINT NN FK`; `candidate_profile_id BIGINT NN FK`; `job_application_id BIGINT NULL FK`; `response_status_code_id BIGINT NN FK reference_code`; `started_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`; `submitted_at TIMESTAMPTZ NULL`; `created_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`; `created_by VARCHAR(150) NN`; `updated_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`; `updated_by VARCHAR(150) NN`. Responses are Personal; workflow/audit data Internal. Submission time cannot precede start; one response per candidate/questionnaire/application context is indexed.

### `candidate_questionnaire_answer`

`id BIGINT NN PK identity`; `candidate_questionnaire_response_id BIGINT NN FK`; `questionnaire_question_id BIGINT NN FK`; `answer_text TEXT NULL`; `created_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`; `created_by VARCHAR(150) NN`; `updated_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`; `updated_by VARCHAR(150) NN`. Answer content is Personal; audit is Internal. Response/question pair is unique; submitted-response mutation is trigger-protected.

### `candidate_questionnaire_answer_option`

`id BIGINT NN PK identity`; `candidate_questionnaire_answer_id BIGINT NN FK`; `questionnaire_option_id BIGINT NN FK`; `created_at TIMESTAMPTZ NN DEFAULT CURRENT_TIMESTAMP`; `created_by VARCHAR(150) NN`. Selected answer is Personal; audit is Internal. Answer/option pair is unique; mutation is trigger-protected for submitted responses.

## Physical conventions

Phase 1 PKs are BIGINT identities. Reference/master FKs are BIGINT. External Administration and Organisation identifiers are BIGINT but are not FK-constrained in `005`. Defaults, checks, indexes, and category triggers are further catalogued in B15.
