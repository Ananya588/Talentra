# Talentra Data Dictionary

**Generated from:** live `talentra_db` PostgreSQL catalog  
**Generated on:** 2026-12-22  
**Coverage:** 106 public base tables and 1,038 columns

## Purpose

This is the consolidated schema dictionary for Talentra. It records every public table column, PostgreSQL type, nullability and primary/foreign-key marker. A column marked `PK` is part of a primary key; `FK` indicates a foreign-key column. `nullable` means the database permits NULL. Business meanings are documented only where the project has an explicit definition; do not infer policy from a column name alone.

## Authoritative sources

- SQL DDL: `database/001_foundation.sql` through `database/011_hardening_and_kpi_views.sql`
- Profile and Jobs/Application column specifications: `documentation/B12_Profile_Column_List.md` and `documentation/B14_Jobs_Applications_Column_List.md`
- Phase 2 columns: `documentation/Phase2_Milestone9_Column_Lists.md`
- Phase 3/4 domain and classification notes: `documentation/Phase3_Milestones11_14.md` and `documentation/Phase4_Milestones15_18.md`

## Conventions

- `created_at`, `updated_at`, `created_by` and `updated_by` are common audit fields where present.
- `deleted_at` indicates soft-delete eligibility; append-only history tables may omit it.
- `*_code_id` columns reference controlled values in `reference_code`; category enforcement is implemented by triggers for the documented domains.
- Exact foreign-key target columns, check constraints, unique indexes, triggers and row-level-security policies are defined in the SQL DDL.

## Complete table and column catalog

### `recruitment_decision_tree_import`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `import_id` | bigint | required | PK |
| `source_serial_no` | integer | required |  |
| `gender` | character varying(20) | nullable |  |
| `python_exp` | character varying(3) | nullable |  |
| `experience_years` | numeric(4,1) | nullable |  |
| `education` | character varying(30) | nullable |  |
| `internship` | character varying(3) | nullable |  |
| `score` | numeric(14,2) | required |  |
| `salary_10e4` | numeric(14,2) | nullable |  |
| `offer_history` | smallint | nullable |  |
| `location` | character varying(30) | required |  |
| `recruitment_status` | character(1) | required |  |
| `source_file` | character varying(255) | required |  |
| `imported_at` | timestamp with time zone | required |  |
| `talentra_user_id` | bigint | nullable | FK |
| `candidate_profile_id` | bigint | nullable | FK |
| `organisation_id` | bigint | nullable | FK |
| `job_requirement_id` | bigint | nullable | FK |
| `mapping_type` | character varying(40) | nullable |  |
| `source_missing_fields` | ARRAY | nullable |  |
| `source_missing_field_count` | integer | required |  |

### `job_description_import`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `import_id` | bigint | required | PK |
| `source_job_id` | bigint | required |  |
| `experience` | character varying(80) | nullable |  |
| `qualifications` | character varying(255) | nullable |  |
| `salary_range` | character varying(80) | nullable |  |
| `location` | character varying(200) | nullable |  |
| `country` | character varying(200) | nullable |  |
| `latitude` | numeric(10,6) | nullable |  |
| `longitude` | numeric(10,6) | nullable |  |
| `work_type` | character varying(50) | nullable |  |
| `company_size` | integer | nullable |  |
| `job_posting_date` | date | nullable |  |
| `preference` | character varying(30) | nullable |  |
| `job_title` | character varying(255) | nullable |  |
| `role` | character varying(255) | nullable |  |
| `job_portal` | character varying(100) | nullable |  |
| `job_description` | text | nullable |  |
| `benefits` | text | nullable |  |
| `skills` | text | nullable |  |
| `responsibilities` | text | nullable |  |
| `company` | character varying(255) | nullable |  |
| `company_profile` | text | nullable |  |
| `source_file` | character varying(255) | required |  |
| `imported_at` | timestamp with time zone | required |  |

### `application_status_history`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `id` | bigint | required | PK |
| `job_application_id` | bigint | required | FK |
| `application_status_code_id` | bigint | required | FK |
| `changed_at` | timestamp with time zone | required |  |
| `changed_by_user_id` | bigint | nullable | FK |
| `changed_by_actor` | character varying(150) | required |  |
| `change_reason` | character varying(1000) | nullable |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |

### `audit_log`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `audit_id` | uuid | required | PK |
| `user_id` | bigint | nullable | FK |
| `action` | character varying(100) | required |  |
| `entity_name` | character varying(100) | required |  |
| `entity_id` | character varying(100) | nullable |  |
| `action_details` | jsonb | nullable |  |
| `ip_address` | inet | nullable |  |
| `created_at` | timestamp with time zone | required |  |

### `candidate_activity_log`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `id` | bigint | required | PK |
| `candidate_profile_id` | bigint | required | FK |
| `actor_user_id` | bigint | nullable | FK |
| `activity_type_code_id` | bigint | required | FK |
| `activity_description` | character varying(1000) | nullable |  |
| `activity_timestamp` | timestamp with time zone | required |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |

### `candidate_assessment`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `id` | bigint | required | PK |
| `candidate_profile_id` | bigint | required | FK |
| `assessment_name` | character varying(200) | required |  |
| `assessment_type_code_id` | bigint | nullable | FK |
| `score` | numeric(7,2) | nullable |  |
| `max_score` | numeric(7,2) | nullable |  |
| `result_status_code_id` | bigint | required | FK |
| `completed_at` | timestamp with time zone | nullable |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |
| `deleted_at` | timestamp with time zone | nullable |  |

### `candidate_contact`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `id` | bigint | required | PK |
| `candidate_profile_id` | bigint | required | FK |
| `contact_type_code_id` | bigint | required | FK |
| `contact_value` | character varying(254) | required |  |
| `country_id` | bigint | nullable | FK |
| `is_primary` | boolean | required |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |
| `deleted_at` | timestamp with time zone | nullable |  |

### `candidate_course_enrolment`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `id` | bigint | required | PK |
| `candidate_profile_id` | bigint | required | FK |
| `course_name` | character varying(200) | required |  |
| `provider_name` | character varying(200) | nullable |  |
| `course_enrolment_status_code_id` | bigint | required | FK |
| `enrolled_at` | date | nullable |  |
| `completed_at` | date | nullable |  |
| `certificate_url` | character varying(2048) | nullable |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |
| `deleted_at` | timestamp with time zone | nullable |  |

### `candidate_education`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `id` | bigint | required | PK |
| `candidate_profile_id` | bigint | required | FK |
| `institution_name` | character varying(200) | required |  |
| `qualification_code_id` | bigint | nullable | FK |
| `field_of_study` | character varying(150) | nullable |  |
| `start_date` | date | nullable |  |
| `end_date` | date | nullable |  |
| `grade_value` | character varying(50) | nullable |  |
| `grade_type_code_id` | bigint | nullable | FK |
| `is_current` | boolean | required |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |
| `deleted_at` | timestamp with time zone | nullable |  |

### `candidate_experience`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `id` | bigint | required | PK |
| `candidate_profile_id` | bigint | required | FK |
| `company_name` | character varying(200) | required |  |
| `job_title` | character varying(150) | required |  |
| `employment_type_code_id` | bigint | nullable | FK |
| `work_type_code_id` | bigint | nullable | FK |
| `city_id` | bigint | nullable | FK |
| `start_date` | date | required |  |
| `end_date` | date | nullable |  |
| `is_current` | boolean | required |  |
| `job_description` | character varying(3000) | nullable |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |
| `deleted_at` | timestamp with time zone | nullable |  |

### `candidate_job_search_history`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `id` | bigint | required | PK |
| `candidate_profile_id` | bigint | required | FK |
| `search_text` | character varying(500) | nullable |  |
| `job_role_code_id` | bigint | nullable | FK |
| `city_id` | bigint | nullable | FK |
| `work_type_code_id` | bigint | nullable | FK |
| `searched_at` | timestamp with time zone | required |  |
| `result_count` | integer | nullable |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |

### `candidate_language`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `id` | bigint | required | PK |
| `candidate_profile_id` | bigint | required | FK |
| `language_id` | bigint | required | FK |
| `proficiency_code_id` | bigint | nullable | FK |
| `can_read` | boolean | required |  |
| `can_write` | boolean | required |  |
| `can_speak` | boolean | required |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |
| `deleted_at` | timestamp with time zone | nullable |  |

### `candidate_profile`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `id` | bigint | required | PK |
| `user_id` | bigint | required | FK |
| `full_name` | character varying(150) | required |  |
| `preferred_name` | character varying(150) | nullable |  |
| `professional_headline` | character varying(250) | nullable |  |
| `professional_summary` | character varying(2000) | nullable |  |
| `city_id` | bigint | nullable | FK |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |
| `deleted_at` | timestamp with time zone | nullable |  |

### `candidate_project`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `id` | bigint | required | PK |
| `candidate_profile_id` | bigint | required | FK |
| `project_title` | character varying(200) | required |  |
| `project_description` | character varying(3000) | nullable |  |
| `role` | character varying(150) | nullable |  |
| `outcome` | character varying(1000) | nullable |  |
| `language_id` | bigint | nullable | FK |
| `project_url` | character varying(2048) | nullable |  |
| `repository_url` | character varying(2048) | nullable |  |
| `start_date` | date | nullable |  |
| `end_date` | date | nullable |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |
| `deleted_at` | timestamp with time zone | nullable |  |

### `candidate_questionnaire_answer`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `id` | bigint | required | PK |
| `candidate_questionnaire_response_id` | bigint | required | FK |
| `questionnaire_question_id` | bigint | required | FK |
| `answer_text` | text | nullable |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |

### `candidate_questionnaire_answer_option`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `id` | bigint | required | PK |
| `candidate_questionnaire_answer_id` | bigint | required | FK |
| `questionnaire_option_id` | bigint | required | FK |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |

### `candidate_questionnaire_response`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `id` | bigint | required | PK |
| `job_questionnaire_id` | bigint | required | FK |
| `candidate_profile_id` | bigint | required | FK |
| `job_application_id` | bigint | nullable | FK |
| `response_status_code_id` | bigint | required | FK |
| `started_at` | timestamp with time zone | required |  |
| `submitted_at` | timestamp with time zone | nullable |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |

### `candidate_resume`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `id` | bigint | required | PK |
| `candidate_profile_id` | bigint | required | FK |
| `resume_title` | character varying(200) | required |  |
| `resume_template_id` | bigint | nullable | FK |
| `is_default` | boolean | required |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |
| `deleted_at` | timestamp with time zone | nullable |  |

### `candidate_resume_version`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `id` | bigint | required | PK |
| `candidate_resume_id` | bigint | required | FK |
| `version_number` | integer | required |  |
| `file_name` | character varying(255) | required |  |
| `file_storage_key` | character varying(500) | required |  |
| `file_format_code_id` | bigint | required | FK |
| `file_size_bytes` | bigint | nullable |  |
| `file_checksum` | character varying(128) | nullable |  |
| `language_id` | bigint | nullable | FK |
| `uploaded_at` | timestamp with time zone | required |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |

### `candidate_skill`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `id` | bigint | required | PK |
| `candidate_profile_id` | bigint | required | FK |
| `skill_id` | bigint | required | FK |
| `proficiency_code_id` | bigint | nullable | FK |
| `years_of_experience` | numeric(3,1) | nullable |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |
| `deleted_at` | timestamp with time zone | nullable |  |

### `city`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `id` | bigint | required | PK |
| `state_id` | bigint | required | FK |
| `city_name` | character varying(150) | required |  |
| `is_active` | boolean | required |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |
| `deleted_at` | timestamp with time zone | nullable |  |

### `community_post`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `post_id` | uuid | required | PK |
| `author_user_id` | bigint | required | FK |
| `body_text` | character varying(5000) | required |  |
| `content_language_id` | bigint | nullable | FK |
| `post_status` | character varying(20) | required |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |
| `deleted_at` | timestamp with time zone | nullable |  |

### `community_reaction`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `reaction_id` | uuid | required | PK |
| `post_id` | uuid | required | FK |
| `user_id` | bigint | required | FK |
| `reaction_code` | character varying(20) | required |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |

### `country`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `id` | bigint | required | PK |
| `country_code` | character(2) | required |  |
| `country_name` | character varying(150) | required |  |
| `is_active` | boolean | required |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |
| `deleted_at` | timestamp with time zone | nullable |  |

### `faq_entry`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `faq_id` | uuid | required | PK |
| `faq_key` | character varying(100) | required |  |
| `language_id` | bigint | required | FK |
| `question` | character varying(500) | required |  |
| `answer` | character varying(5000) | required |  |
| `sort_order` | integer | required |  |
| `is_active` | boolean | required |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |

### `gig_application`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `application_id` | uuid | required | PK |
| `gig_request_id` | uuid | required | FK |
| `gig_worker_id` | uuid | required | FK |
| `application_status` | character varying(30) | required |  |
| `applied_at` | timestamp with time zone | required |  |
| `reviewed_at` | timestamp with time zone | nullable |  |
| `application_message` | text | nullable |  |
| `updated_at` | timestamp with time zone | required |  |

### `gig_assignment`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `assignment_id` | uuid | required | PK |
| `gig_request_id` | uuid | required | FK |
| `window_id` | uuid | required | FK |
| `application_id` | uuid | nullable | FK |
| `gig_worker_id` | uuid | required | FK |
| `assignment_status` | character varying(30) | required |  |
| `assigned_at` | timestamp with time zone | required |  |
| `started_at` | timestamp with time zone | nullable |  |
| `completed_at` | timestamp with time zone | nullable |  |
| `updated_at` | timestamp with time zone | required |  |

### `gig_earnings_reference`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `earnings_reference_id` | uuid | required | PK |
| `assignment_id` | uuid | required | FK |
| `external_system` | character varying(100) | required |  |
| `external_reference` | character varying(255) | required |  |
| `currency_code` | character(3) | required |  |
| `amount_reference` | numeric(12,2) | nullable |  |
| `created_at` | timestamp with time zone | required |  |

### `gig_handoff_reference`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `handoff_id` | uuid | required | PK |
| `assignment_id` | uuid | required | FK |
| `external_system` | character varying(100) | required |  |
| `external_reference` | character varying(255) | required |  |
| `handoff_status` | character varying(30) | required |  |
| `created_at` | timestamp with time zone | required |  |

### `gig_pricing`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `pricing_id` | uuid | required | PK |
| `gig_request_id` | uuid | required | FK |
| `pricing_type` | character varying(30) | required |  |
| `amount` | numeric(12,2) | required |  |
| `currency_code` | character(3) | required |  |
| `created_at` | timestamp with time zone | required |  |
| `updated_at` | timestamp with time zone | required |  |

### `gig_rating`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `rating_id` | uuid | required | PK |
| `assignment_id` | uuid | required | FK |
| `rated_by_user_id` | bigint | required | FK |
| `rating_score` | smallint | required |  |
| `feedback` | text | nullable |  |
| `created_at` | timestamp with time zone | required |  |

### `gig_request`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `gig_request_id` | uuid | required | PK |
| `organisation_id` | bigint | required | FK |
| `title` | character varying(200) | required |  |
| `description` | text | nullable |  |
| `gig_category` | character varying(100) | required |  |
| `required_workers` | integer | required |  |
| `request_status` | character varying(30) | required |  |
| `created_at` | timestamp with time zone | required |  |
| `updated_at` | timestamp with time zone | required |  |

### `gig_request_window`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `window_id` | uuid | required | PK |
| `gig_request_id` | uuid | required | FK |
| `start_time` | timestamp with time zone | required |  |
| `end_time` | timestamp with time zone | required |  |
| `timezone` | character varying(50) | required |  |
| `created_at` | timestamp with time zone | required |  |
| `updated_at` | timestamp with time zone | required |  |

### `gig_worker_availability`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `availability_id` | uuid | required | PK |
| `gig_worker_id` | uuid | required | FK |
| `available_from` | timestamp with time zone | required |  |
| `available_to` | timestamp with time zone | required |  |
| `availability_status` | character varying(20) | required |  |
| `created_at` | timestamp with time zone | required |  |
| `updated_at` | timestamp with time zone | required |  |

### `gig_worker_block_list`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `block_id` | uuid | required | PK |
| `gig_worker_id` | uuid | required | FK |
| `reason` | text | nullable |  |
| `block_status` | character varying(20) | required |  |
| `created_at` | timestamp with time zone | required |  |
| `removed_at` | timestamp with time zone | nullable |  |

### `gig_worker_profile`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `gig_worker_id` | uuid | required | PK |
| `user_id` | bigint | required | FK |
| `worker_bio` | text | nullable |  |
| `experience_years` | numeric(4,1) | nullable |  |
| `worker_status` | character varying(30) | required |  |
| `created_at` | timestamp with time zone | required |  |
| `updated_at` | timestamp with time zone | required |  |

### `invoice`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `invoice_id` | uuid | required | PK |
| `payment_order_id` | uuid | required | FK |
| `invoice_number` | character varying(80) | required |  |
| `issued_at` | timestamp with time zone | required |  |
| `amount` | numeric(12,2) | required |  |
| `currency_code` | character(3) | required |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |

### `job_alert_preference`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `alert_preference_id` | uuid | required | PK |
| `user_id` | bigint | required | FK |
| `search_criteria` | jsonb | required |  |
| `frequency_code` | character varying(20) | required |  |
| `is_enabled` | boolean | required |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |

### `job_application`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `id` | bigint | required | PK |
| `job_requirement_id` | bigint | required | FK |
| `candidate_profile_id` | bigint | required | FK |
| `candidate_resume_id` | bigint | nullable | FK |
| `application_status_code_id` | bigint | required | FK |
| `applied_at` | timestamp with time zone | required |  |
| `cover_letter` | text | nullable |  |
| `withdrawn_at` | timestamp with time zone | nullable |  |
| `source_code_id` | bigint | nullable | FK |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |
| `deleted_at` | timestamp with time zone | nullable |  |

### `job_bookmark_history`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `id` | bigint | required | PK |
| `organisation_id` | bigint | required | FK |
| `candidate_profile_id` | bigint | required | FK |
| `actor_user_id` | bigint | required | FK |
| `action_code_id` | bigint | required | FK |
| `action_at` | timestamp with time zone | required |  |
| `reason` | character varying(500) | nullable |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |

### `job_position`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `id` | bigint | required | PK |
| `job_requirement_id` | bigint | required | FK |
| `position_title` | character varying(200) | required |  |
| `vacancy_count` | integer | required |  |
| `position_description` | text | nullable |  |
| `sort_order` | integer | required |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |
| `deleted_at` | timestamp with time zone | nullable |  |

### `job_questionnaire`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `id` | bigint | required | PK |
| `job_requirement_id` | bigint | required | FK |
| `questionnaire_stage_code_id` | bigint | required | FK |
| `questionnaire_title` | character varying(200) | required |  |
| `instructions` | text | nullable |  |
| `is_mandatory` | boolean | required |  |
| `is_active` | boolean | required |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |
| `deleted_at` | timestamp with time zone | nullable |  |

### `job_requirement`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `id` | bigint | required | PK |
| `organisation_id` | bigint | required | FK |
| `created_by_user_id` | bigint | required | FK |
| `job_title` | character varying(200) | required |  |
| `job_description` | text | required |  |
| `job_role_code_id` | bigint | nullable | FK |
| `industry_code_id` | bigint | nullable | FK |
| `employment_type_code_id` | bigint | required | FK |
| `work_type_code_id` | bigint | required | FK |
| `experience_min_years` | numeric(4,1) | nullable |  |
| `experience_max_years` | numeric(4,1) | nullable |  |
| `salary_min_amount` | numeric(14,2) | nullable |  |
| `salary_max_amount` | numeric(14,2) | nullable |  |
| `salary_currency_code` | character(3) | nullable |  |
| `salary_disclosed` | boolean | required |  |
| `consultant_open` | boolean | required |  |
| `publish_status_code_id` | bigint | required | FK |
| `published_at` | timestamp with time zone | nullable |  |
| `application_open_at` | timestamp with time zone | nullable |  |
| `application_close_at` | timestamp with time zone | nullable |  |
| `timezone_name` | character varying(64) | nullable |  |
| `content_language_id` | bigint | nullable | FK |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |
| `deleted_at` | timestamp with time zone | nullable |  |

### `job_requirement_location`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `id` | bigint | required | PK |
| `job_requirement_id` | bigint | required | FK |
| `city_id` | bigint | nullable | FK |
| `state_id` | bigint | nullable | FK |
| `country_id` | bigint | nullable | FK |
| `location_text` | character varying(250) | nullable |  |
| `is_primary` | boolean | required |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |
| `deleted_at` | timestamp with time zone | nullable |  |

### `job_requirement_skill`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `id` | bigint | required | PK |
| `job_requirement_id` | bigint | required | FK |
| `skill_id` | bigint | required | FK |
| `is_required` | boolean | required |  |
| `minimum_experience_years` | numeric(4,1) | nullable |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |
| `deleted_at` | timestamp with time zone | nullable |  |

### `job_shortlist_history`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `id` | bigint | required | PK |
| `job_requirement_id` | bigint | required | FK |
| `candidate_profile_id` | bigint | required | FK |
| `actor_user_id` | bigint | required | FK |
| `action_code_id` | bigint | required | FK |
| `action_at` | timestamp with time zone | required |  |
| `reason` | character varying(500) | nullable |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |

### `language`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `id` | bigint | required | PK |
| `language_code` | character varying(10) | required |  |
| `language_name` | character varying(150) | required |  |
| `is_active` | boolean | required |  |
| `is_default` | boolean | required |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |
| `deleted_at` | timestamp with time zone | nullable |  |

### `licence_login_attempt`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `attempt_id` | uuid | required | PK |
| `user_id` | bigint | required | FK |
| `device_id` | uuid | nullable | FK |
| `attempted_at` | timestamp with time zone | required |  |
| `outcome` | character varying(20) | required |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |

### `licence_revocation_event`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `revocation_id` | uuid | required | PK |
| `device_id` | uuid | nullable | FK |
| `licence_session_id` | uuid | nullable | FK |
| `revoked_by` | bigint | required | FK |
| `reason` | character varying(500) | required |  |
| `revoked_at` | timestamp with time zone | required |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |

### `licence_seat`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `seat_id` | uuid | required | PK |
| `licence_id` | uuid | required | FK |
| `user_id` | bigint | required | FK |
| `seat_status` | character varying(20) | required |  |
| `assigned_at` | timestamp with time zone | required |  |
| `released_at` | timestamp with time zone | nullable |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |
| `deleted_at` | timestamp with time zone | nullable |  |

### `licence_session`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `licence_session_id` | uuid | required | PK |
| `seat_id` | uuid | required | FK |
| `device_id` | uuid | required | FK |
| `session_id` | uuid | required | FK |
| `started_at` | timestamp with time zone | required |  |
| `last_activity_at` | timestamp with time zone | required |  |
| `ended_at` | timestamp with time zone | nullable |  |
| `session_status` | character varying(20) | required |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |

### `mart_aggregate_refresh`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `aggregate_name` | character varying(100) | required | PK |
| `refreshed_at` | timestamp with time zone | required |  |
| `source_watermark` | timestamp with time zone | required |  |
| `refresh_status` | character varying(20) | required |  |
| `row_count` | bigint | required |  |
| `error_summary` | character varying(1000) | nullable |  |

### `mart_dim_candidate`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `candidate_key` | bigint | required | PK |
| `candidate_profile_id` | bigint | required |  |
| `candidate_segment` | character varying(40) | nullable |  |
| `city_id` | bigint | nullable |  |
| `effective_from` | timestamp with time zone | required |  |
| `effective_to` | timestamp with time zone | nullable |  |
| `is_current` | boolean | required |  |

### `mart_dim_date`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `date_key` | integer | required | PK |
| `calendar_date` | date | required |  |
| `calendar_year` | smallint | required |  |
| `calendar_quarter` | smallint | required |  |
| `calendar_month` | smallint | required |  |
| `week_of_year` | smallint | required |  |

### `mart_dim_job`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `job_key` | bigint | required | PK |
| `job_requirement_id` | bigint | required |  |
| `job_category_code` | character varying(40) | nullable |  |
| `work_type_code` | character varying(40) | nullable |  |
| `city_id` | bigint | nullable |  |
| `effective_from` | timestamp with time zone | required |  |
| `effective_to` | timestamp with time zone | nullable |  |
| `is_current` | boolean | required |  |

### `mart_dim_organisation`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `organisation_key` | bigint | required | PK |
| `organisation_id` | bigint | required |  |
| `organisation_type` | character varying(30) | nullable |  |
| `industry_code` | character varying(60) | nullable |  |
| `effective_from` | timestamp with time zone | required |  |
| `effective_to` | timestamp with time zone | nullable |  |
| `is_current` | boolean | required |  |

### `mart_fact_application`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `application_fact_id` | bigint | required | PK |
| `date_key` | integer | required | FK |
| `candidate_key` | bigint | required | FK |
| `job_key` | bigint | required | FK |
| `application_source_code` | character varying(40) | required |  |
| `application_status_code` | character varying(40) | required |  |
| `application_count` | integer | required |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |

### `mart_fact_hire_funnel`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `funnel_fact_id` | bigint | required | PK |
| `date_key` | integer | required | FK |
| `job_key` | bigint | required | FK |
| `stage_code` | character varying(40) | required |  |
| `candidate_count` | bigint | required |  |
| `refreshed_at` | timestamp with time zone | required |  |

### `notification_delivery`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `delivery_id` | uuid | required | PK |
| `user_id` | bigint | required | FK |
| `notification_type_code` | character varying(60) | required |  |
| `channel_code` | character varying(20) | required |  |
| `provider_code` | character varying(40) | nullable |  |
| `provider_reference` | character varying(200) | nullable |  |
| `delivery_status` | character varying(20) | required |  |
| `idempotency_key` | character varying(150) | required |  |
| `queued_at` | timestamp with time zone | required |  |
| `completed_at` | timestamp with time zone | nullable |  |
| `failure_code` | character varying(80) | nullable |  |
| `message_audit_excerpt` | character varying(500) | nullable |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |

### `notification_preference`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `preference_id` | uuid | required | PK |
| `user_id` | bigint | required | FK |
| `channel_code` | character varying(20) | required |  |
| `notification_type_code` | character varying(60) | required |  |
| `is_enabled` | boolean | required |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |

### `organisation`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `organisation_id` | bigint | required | PK |
| `public_organisation_id` | uuid | required |  |
| `organisation_name` | character varying(200) | required |  |
| `organisation_type` | character varying(30) | required |  |
| `organisation_status` | character varying(30) | required |  |
| `created_at` | timestamp with time zone | required |  |
| `updated_at` | timestamp with time zone | required |  |

### `organisation_account`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `account_id` | uuid | required | PK |
| `organisation_id` | bigint | required | FK |
| `account_name` | character varying(150) | required |  |
| `account_status` | character varying(30) | required |  |
| `created_at` | timestamp with time zone | required |  |
| `updated_at` | timestamp with time zone | required |  |

### `organisation_account_admin`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `account_admin_id` | uuid | required | PK |
| `account_id` | uuid | required | FK |
| `user_id` | bigint | required | FK |
| `assigned_at` | timestamp with time zone | required |  |
| `assigned_by` | bigint | nullable | FK |
| `is_active` | boolean | required |  |
| `updated_at` | timestamp with time zone | required |  |

### `organisation_company_detail`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `company_detail_id` | uuid | required | PK |
| `organisation_id` | bigint | required | FK |
| `legal_name` | character varying(200) | required |  |
| `website_url` | character varying(255) | nullable |  |
| `industry` | character varying(100) | nullable |  |
| `company_description` | text | nullable |  |
| `employee_count` | integer | nullable |  |
| `founded_year` | smallint | nullable |  |
| `created_at` | timestamp with time zone | required |  |
| `updated_at` | timestamp with time zone | required |  |

### `organisation_hierarchy`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `hierarchy_id` | uuid | required | PK |
| `parent_organisation_id` | bigint | required | FK |
| `child_organisation_id` | bigint | required | FK |
| `relationship_type` | character varying(50) | required |  |
| `created_at` | timestamp with time zone | required |  |
| `updated_at` | timestamp with time zone | required |  |

### `organisation_identifier`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `identifier_id` | uuid | required | PK |
| `organisation_id` | bigint | required | FK |
| `identifier_type` | character varying(50) | required |  |
| `identifier_value` | character varying(100) | required |  |
| `issuing_country` | character varying(100) | required |  |
| `created_at` | timestamp with time zone | required |  |
| `updated_at` | timestamp with time zone | required |  |

### `organisation_location`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `location_id` | uuid | required | PK |
| `organisation_id` | bigint | required | FK |
| `location_name` | character varying(150) | nullable |  |
| `address_line1` | character varying(255) | required |  |
| `address_line2` | character varying(255) | nullable |  |
| `city` | character varying(100) | required |  |
| `state` | character varying(100) | required |  |
| `country` | character varying(100) | required |  |
| `postal_code` | character varying(20) | nullable |  |
| `is_head_office` | boolean | required |  |
| `created_at` | timestamp with time zone | required |  |
| `updated_at` | timestamp with time zone | required |  |

### `organisation_recruiter_mapping`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `recruiter_mapping_id` | uuid | required | PK |
| `organisation_id` | bigint | required | FK |
| `recruiter_user_id` | bigint | required | FK |
| `mapped_by` | bigint | nullable | FK |
| `effective_from` | timestamp with time zone | required |  |
| `effective_to` | timestamp with time zone | nullable |  |
| `mapping_status` | character varying(20) | required |  |
| `created_at` | timestamp with time zone | required |  |
| `updated_at` | timestamp with time zone | required |  |

### `organisation_status_history`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `status_history_id` | uuid | required | PK |
| `organisation_id` | bigint | required | FK |
| `previous_status` | character varying(30) | nullable |  |
| `new_status` | character varying(30) | required |  |
| `changed_by` | bigint | nullable | FK |
| `change_reason` | text | nullable |  |
| `changed_at` | timestamp with time zone | required |  |

### `organisation_verification`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `verification_id` | uuid | required | PK |
| `organisation_id` | bigint | required | FK |
| `verification_type` | character varying(50) | required |  |
| `verification_status` | character varying(30) | required |  |
| `verified_by` | bigint | nullable | FK |
| `verified_at` | timestamp with time zone | nullable |  |
| `rejection_reason` | text | nullable |  |
| `created_at` | timestamp with time zone | required |  |
| `updated_at` | timestamp with time zone | required |  |

### `outreach_batch`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `outreach_batch_id` | uuid | required | PK |
| `sender_user_id` | bigint | required | FK |
| `job_requirement_id` | bigint | nullable | FK |
| `batch_status` | character varying(20) | required |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |

### `outreach_recipient`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `recipient_id` | uuid | required | PK |
| `outreach_batch_id` | uuid | required | FK |
| `candidate_profile_id` | bigint | required | FK |
| `delivery_status` | character varying(20) | required |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |

### `payment_order`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `payment_order_id` | uuid | required | PK |
| `organisation_id` | bigint | required | FK |
| `period_id` | uuid | nullable | FK |
| `provider_code` | character varying(40) | required |  |
| `provider_reference` | character varying(200) | required |  |
| `amount` | numeric(12,2) | required |  |
| `currency_code` | character(3) | required |  |
| `payment_status` | character varying(20) | required |  |
| `idempotency_key` | character varying(150) | required |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |

### `payment_refund`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `refund_id` | uuid | required | PK |
| `payment_order_id` | uuid | required | FK |
| `provider_reference` | character varying(200) | required |  |
| `amount` | numeric(12,2) | required |  |
| `currency_code` | character(3) | required |  |
| `refund_status` | character varying(20) | required |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |

### `permission`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `permission_id` | uuid | required | PK |
| `permission_code` | character varying(100) | required |  |
| `permission_name` | character varying(150) | required |  |
| `permission_description` | text | nullable |  |
| `module_name` | character varying(100) | required |  |
| `created_at` | timestamp with time zone | required |  |

### `platform_user`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `user_id` | bigint | required | PK |
| `public_user_id` | uuid | required |  |
| `full_name` | character varying(150) | required |  |
| `email` | character varying(255) | required |  |
| `phone_number` | character varying(20) | nullable |  |
| `user_type` | character varying(30) | required |  |
| `account_status` | character varying(20) | required |  |
| `email_verified` | boolean | required |  |
| `phone_verified` | boolean | required |  |
| `created_at` | timestamp with time zone | required |  |
| `updated_at` | timestamp with time zone | required |  |

### `profile_completion`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `id` | bigint | required | PK |
| `candidate_profile_id` | bigint | required | FK |
| `completion_percentage` | numeric(5,2) | required |  |
| `scoring_version` | character varying(30) | required |  |
| `calculated_at` | timestamp with time zone | required |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |

### `profile_download_event`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `download_event_id` | uuid | required | PK |
| `actor_user_id` | bigint | required | FK |
| `candidate_profile_id` | bigint | required | FK |
| `ledger_entry_id` | uuid | nullable | FK |
| `credit_deduction` | numeric(12,2) | required |  |
| `occurred_at` | timestamp with time zone | required |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |

### `profile_view_history`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `id` | bigint | required | PK |
| `candidate_profile_id` | bigint | required | FK |
| `viewer_user_id` | bigint | required | FK |
| `viewed_at` | timestamp with time zone | required |  |
| `view_source_code_id` | bigint | nullable | FK |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |

### `questionnaire_option`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `id` | bigint | required | PK |
| `questionnaire_question_id` | bigint | required | FK |
| `option_text` | character varying(500) | required |  |
| `sort_order` | integer | required |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |
| `deleted_at` | timestamp with time zone | nullable |  |

### `questionnaire_question`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `id` | bigint | required | PK |
| `job_questionnaire_id` | bigint | required | FK |
| `question_text` | text | required |  |
| `question_type_code_id` | bigint | required | FK |
| `is_required` | boolean | required |  |
| `sort_order` | integer | required |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |
| `deleted_at` | timestamp with time zone | nullable |  |

### `reference_category`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `id` | bigint | required | PK |
| `category_code` | character varying(50) | required |  |
| `category_name` | character varying(150) | required |  |
| `is_active` | boolean | required |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |
| `deleted_at` | timestamp with time zone | nullable |  |

### `reference_code`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `id` | bigint | required | PK |
| `reference_category_id` | bigint | required | FK |
| `reference_code` | character varying(50) | required |  |
| `sort_order` | integer | required |  |
| `is_active` | boolean | required |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |
| `deleted_at` | timestamp with time zone | nullable |  |

### `reference_code_translation`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `id` | bigint | required | PK |
| `reference_code_id` | bigint | required | FK |
| `language_id` | bigint | required | FK |
| `display_name` | character varying(150) | required |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |
| `deleted_at` | timestamp with time zone | nullable |  |

### `referral_event`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `referral_event_id` | uuid | required | PK |
| `referrer_user_id` | bigint | required | FK |
| `referred_user_id` | bigint | nullable | FK |
| `referral_token_hash` | character varying(255) | required |  |
| `referral_status` | character varying(20) | required |  |
| `occurred_at` | timestamp with time zone | required |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |

### `registered_device`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `device_id` | uuid | required | PK |
| `user_id` | bigint | required | FK |
| `device_fingerprint_hash` | character varying(255) | required |  |
| `device_label` | character varying(150) | nullable |  |
| `is_revoked` | boolean | required |  |
| `registered_at` | timestamp with time zone | required |  |
| `revoked_at` | timestamp with time zone | nullable |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |
| `deleted_at` | timestamp with time zone | nullable |  |

### `resume_template`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `id` | bigint | required | PK |
| `template_code` | character varying(50) | required |  |
| `template_name` | character varying(150) | required |  |
| `template_description` | character varying(500) | nullable |  |
| `is_active` | boolean | required |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |
| `deleted_at` | timestamp with time zone | nullable |  |

### `role`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `role_id` | uuid | required | PK |
| `role_name` | character varying(100) | required |  |
| `role_description` | text | nullable |  |
| `is_system_role` | boolean | required |  |
| `created_at` | timestamp with time zone | required |  |
| `updated_at` | timestamp with time zone | required |  |

### `role_permission`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `role_permission_id` | uuid | required | PK |
| `role_id` | uuid | required | FK |
| `permission_id` | uuid | required | FK |
| `assigned_at` | timestamp with time zone | required |  |
| `assigned_by` | bigint | nullable | FK |

### `skill`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `id` | bigint | required | PK |
| `skill_code` | character varying(50) | required |  |
| `skill_name` | character varying(150) | required |  |
| `is_active` | boolean | required |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |
| `deleted_at` | timestamp with time zone | nullable |  |

### `skill_translation`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `id` | bigint | required | PK |
| `skill_id` | bigint | required | FK |
| `language_id` | bigint | required | FK |
| `translated_name` | character varying(150) | required |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |
| `deleted_at` | timestamp with time zone | nullable |  |

### `sourcing_request`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `sourcing_request_id` | uuid | required | PK |
| `job_requirement_id` | bigint | required | FK |
| `consultant_user_id` | bigint | required | FK |
| `request_status` | character varying(20) | required |  |
| `decision_at` | timestamp with time zone | nullable |  |
| `decision_note` | character varying(1000) | nullable |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |

### `state`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `id` | bigint | required | PK |
| `country_id` | bigint | required | FK |
| `state_code` | character varying(20) | nullable |  |
| `state_name` | character varying(150) | required |  |
| `is_active` | boolean | required |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |
| `deleted_at` | timestamp with time zone | nullable |  |

### `subscription_licence`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `licence_id` | uuid | required | PK |
| `organisation_id` | bigint | required | FK |
| `plan_id` | uuid | required | FK |
| `licence_status` | character varying(20) | required |  |
| `max_users` | integer | required |  |
| `max_devices_per_user` | integer | required |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |
| `deleted_at` | timestamp with time zone | nullable |  |

### `subscription_period`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `period_id` | uuid | required | PK |
| `licence_id` | uuid | required | FK |
| `starts_on` | date | required |  |
| `ends_on` | date | nullable |  |
| `period_status` | character varying(20) | required |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |
| `deleted_at` | timestamp with time zone | nullable |  |

### `subscription_plan`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `plan_id` | uuid | required | PK |
| `plan_code` | character varying(40) | required |  |
| `plan_name` | character varying(150) | required |  |
| `monthly_price` | numeric(12,2) | required |  |
| `currency_code` | character(3) | required |  |
| `credit_entitlement` | integer | required |  |
| `max_users` | integer | required |  |
| `max_devices_per_user` | integer | required |  |
| `is_active` | boolean | required |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |
| `deleted_at` | timestamp with time zone | nullable |  |

### `support_ticket`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `ticket_id` | uuid | required | PK |
| `requester_user_id` | bigint | required | FK |
| `subject` | character varying(200) | required |  |
| `description` | character varying(5000) | required |  |
| `ticket_status` | character varying(20) | required |  |
| `assigned_user_id` | bigint | nullable | FK |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |
| `deleted_at` | timestamp with time zone | nullable |  |

### `ui_translation`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `id` | bigint | required | PK |
| `translation_key` | character varying(150) | required |  |
| `language_id` | bigint | required | FK |
| `translated_text` | character varying(1000) | required |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |
| `deleted_at` | timestamp with time zone | nullable |  |

### `user_block_list`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `block_id` | uuid | required | PK |
| `blocker_user_id` | bigint | required | FK |
| `blocked_user_id` | bigint | required | FK |
| `reason` | text | nullable |  |
| `block_status` | character varying(20) | required |  |
| `created_at` | timestamp with time zone | required |  |
| `removed_at` | timestamp with time zone | nullable |  |
| `updated_at` | timestamp with time zone | required |  |

### `user_consent`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `consent_id` | uuid | required | PK |
| `user_id` | bigint | required | FK |
| `consent_type` | character varying(100) | required |  |
| `consent_status` | character varying(20) | required |  |
| `policy_version` | character varying(50) | required |  |
| `consented_at` | timestamp with time zone | nullable |  |
| `withdrawn_at` | timestamp with time zone | nullable |  |
| `created_at` | timestamp with time zone | required |  |
| `updated_at` | timestamp with time zone | required |  |

### `user_credential`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `credential_id` | uuid | required | PK |
| `user_id` | bigint | required | FK |
| `password_hash` | character varying(255) | required |  |
| `password_updated_at` | timestamp with time zone | nullable |  |
| `failed_attempts` | integer | required |  |
| `locked_until` | timestamp with time zone | nullable |  |
| `created_at` | timestamp with time zone | required |  |
| `updated_at` | timestamp with time zone | required |  |

### `user_preference`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `user_preference_id` | uuid | required | PK |
| `user_id` | bigint | required | FK |
| `language_id` | bigint | nullable | FK |
| `privacy_setting` | jsonb | required |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |

### `user_role`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `user_role_id` | uuid | required | PK |
| `user_id` | bigint | required | FK |
| `role_id` | uuid | required | FK |
| `assigned_at` | timestamp with time zone | required |  |
| `assigned_by` | bigint | nullable | FK |
| `expires_at` | timestamp with time zone | nullable |  |

### `user_session`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `session_id` | uuid | required | PK |
| `user_id` | bigint | required | FK |
| `session_token_hash` | character varying(255) | required |  |
| `created_at` | timestamp with time zone | required |  |
| `expires_at` | timestamp with time zone | required |  |
| `revoked_at` | timestamp with time zone | nullable |  |
| `session_status` | character varying(20) | required |  |

### `wallet`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `wallet_id` | uuid | required | PK |
| `organisation_id` | bigint | required | FK |
| `currency_code` | character(3) | required |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |

### `wallet_ledger_entry`

| Column | Type | Nullability | Key |
|---|---|---|---|
| `ledger_entry_id` | uuid | required | PK |
| `wallet_id` | uuid | required | FK |
| `payment_order_id` | uuid | nullable | FK |
| `original_entry_id` | uuid | nullable | FK |
| `entry_type` | character varying(30) | required |  |
| `amount` | numeric(12,2) | required |  |
| `currency_code` | character(3) | required |  |
| `idempotency_key` | character varying(150) | required |  |
| `created_at` | timestamp with time zone | required |  |
| `created_by` | character varying(150) | required |  |
| `updated_at` | timestamp with time zone | required |  |
| `updated_by` | character varying(150) | required |  |


