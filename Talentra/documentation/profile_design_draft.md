# B16 – Profile Database Design Draft

## 1. Objective

The objective of B16 is to combine the identified Profile entities, validated relationships, and validated columns into one consolidated database design.

The Profile module manages candidate information, education, work experience, skills, languages, projects, resumes, assessments, course enrolments, profile completion, profile views, and candidate activity.

This document serves as the initial Profile database design draft and will be reviewed and validated during B17.

## 2. Database Design Standards

The Profile module follows these standards:

- Database: PostgreSQL 16.
- Primary key convention: `id`.
- Primary key data type: BIGINT with identity generation.
- Foreign key naming: referenced table name followed by `_id`.
- Table and column names use snake_case.
- Table names use singular nouns.
- Timestamps use TIMESTAMPTZ and are stored in UTC.
- Dates use DATE.
- Boolean columns are NOT NULL with appropriate defaults.
- Fixed enumerations use the existing reference-code system.
- Business tables contain common audit columns.
- Soft deletion is used for mutable records where appropriate.
- Historical activity records are append-only.

## 3. Profile Entity List

The Profile module contains the following 15 entities:

| No. | Entity | Purpose |
|---|---|---|
| 1 | candidate_profile | Stores the main candidate profile |
| 2 | candidate_contact | Stores candidate email and phone details |
| 3 | candidate_education | Stores educational qualifications |
| 4 | candidate_experience | Stores employment history |
| 5 | candidate_skill | Stores candidate skills and proficiency |
| 6 | candidate_language | Stores languages known by candidates |
| 7 | candidate_project | Stores candidate projects and outcomes |
| 8 | candidate_resume | Stores resume information |
| 9 | candidate_resume_version | Stores individual resume versions |
| 10 | resume_template | Stores available resume templates |
| 11 | candidate_assessment | Stores assessment results and scores |
| 12 | candidate_course_enrolment | Stores course enrolment information |
| 13 | profile_completion | Stores profile completion snapshots |
| 14 | profile_view_history | Records candidate profile views |
| 15 | candidate_activity_log | Records candidate-related activities |

## 4. Common Audit Columns

All mutable business tables include:

| Column | Data Type | Nullability | Description |
|---|---|---|---|
| created_at | TIMESTAMPTZ | NOT NULL | Record creation timestamp |
| created_by | VARCHAR(150) | NOT NULL | Record creator |
| updated_at | TIMESTAMPTZ | NOT NULL | Last update timestamp |
| updated_by | VARCHAR(150) | NOT NULL | Last updater |
| deleted_at | TIMESTAMPTZ | NULL | Soft deletion timestamp |

Append-only history entities retain the required audit fields but do not contain `deleted_at`. Their update and delete operations are restricted through application permissions.

## 5. Consolidated Entity and Column Design

### 5.1 candidate_profile

Purpose: Stores the primary information associated with a candidate.

| Column | Data Type | Nullability |
|---|---|---|
| id | BIGINT | NOT NULL, PK |
| user_id | BIGINT | NOT NULL, FK |
| full_name | VARCHAR(150) | NOT NULL |
| preferred_name | VARCHAR(150) | NULL |
| professional_headline | VARCHAR(250) | NULL |
| professional_summary | VARCHAR(2000) | NULL |
| city_id | BIGINT | NULL, FK |
| created_at | TIMESTAMPTZ | NOT NULL |
| created_by | VARCHAR(150) | NOT NULL |
| updated_at | TIMESTAMPTZ | NOT NULL |
| updated_by | VARCHAR(150) | NOT NULL |
| deleted_at | TIMESTAMPTZ | NULL |

### 5.2 candidate_contact

Purpose: Stores candidate contact information.

| Column | Data Type | Nullability |
|---|---|---|
| id | BIGINT | NOT NULL, PK |
| candidate_profile_id | BIGINT | NOT NULL, FK |
| contact_type_code_id | BIGINT | NOT NULL, FK |
| contact_value | VARCHAR(254) | NOT NULL |
| country_id | BIGINT | NULL, FK |
| is_primary | BOOLEAN | NOT NULL, DEFAULT FALSE |
| Common audit columns | As defined above | — |

Contact types use the CONTACT_TYPE reference category, with EMAIL and PHONE codes.

### 5.3 candidate_education

Purpose: Stores academic qualifications and educational history.

| Column | Data Type | Nullability |
|---|---|---|
| id | BIGINT | NOT NULL, PK |
| candidate_profile_id | BIGINT | NOT NULL, FK |
| institution_name | VARCHAR(200) | NOT NULL |
| qualification_code_id | BIGINT | NULL, FK |
| field_of_study | VARCHAR(150) | NULL |
| start_date | DATE | NULL |
| end_date | DATE | NULL |
| grade_value | VARCHAR(50) | NULL |
| grade_type_code_id | BIGINT | NULL, FK |
| is_current | BOOLEAN | NOT NULL, DEFAULT FALSE |
| Common audit columns | As defined above | — |

### 5.4 candidate_experience

Purpose: Stores previous and current employment details.

| Column | Data Type | Nullability |
|---|---|---|
| id | BIGINT | NOT NULL, PK |
| candidate_profile_id | BIGINT | NOT NULL, FK |
| company_name | VARCHAR(200) | NOT NULL |
| job_title | VARCHAR(150) | NOT NULL |
| employment_type_code_id | BIGINT | NULL, FK |
| work_type_code_id | BIGINT | NULL, FK |
| city_id | BIGINT | NULL, FK |
| start_date | DATE | NOT NULL |
| end_date | DATE | NULL |
| is_current | BOOLEAN | NOT NULL, DEFAULT FALSE |
| job_description | VARCHAR(3000) | NULL |
| Common audit columns | As defined above | — |

### 5.5 candidate_skill

Purpose: Connects candidates with skills and their proficiency levels.

| Column | Data Type | Nullability |
|---|---|---|
| id | BIGINT | NOT NULL, PK |
| candidate_profile_id | BIGINT | NOT NULL, FK |
| skill_id | BIGINT | NOT NULL, FK |
| proficiency_code_id | BIGINT | NULL, FK |
| years_of_experience | NUMERIC(3,1) | NULL |
| Common audit columns | As defined above | — |

### 5.6 candidate_language

Purpose: Stores languages known by candidates and their abilities.

| Column | Data Type | Nullability |
|---|---|---|
| id | BIGINT | NOT NULL, PK |
| candidate_profile_id | BIGINT | NOT NULL, FK |
| language_id | BIGINT | NOT NULL, FK |
| proficiency_code_id | BIGINT | NULL, FK |
| can_read | BOOLEAN | NOT NULL, DEFAULT FALSE |
| can_write | BOOLEAN | NOT NULL, DEFAULT FALSE |
| can_speak | BOOLEAN | NOT NULL, DEFAULT FALSE |
| Common audit columns | As defined above | — |

### 5.7 candidate_project

Purpose: Stores candidate projects, responsibilities, duration, and outcomes.

| Column | Data Type | Nullability |
|---|---|---|
| id | BIGINT | NOT NULL, PK |
| candidate_profile_id | BIGINT | NOT NULL, FK |
| project_title | VARCHAR(200) | NOT NULL |
| project_description | VARCHAR(3000) | NULL |
| role | VARCHAR(150) | NULL |
| outcome | VARCHAR(1000) | NULL |
| language_id | BIGINT | NULL, FK |
| project_url | VARCHAR(2048) | NULL |
| repository_url | VARCHAR(2048) | NULL |
| start_date | DATE | NULL |
| end_date | DATE | NULL |
| Common audit columns | As defined above | — |

### 5.8 candidate_resume

Purpose: Stores candidate resume records and their default status.

| Column | Data Type | Nullability |
|---|---|---|
| id | BIGINT | NOT NULL, PK |
| candidate_profile_id | BIGINT | NOT NULL, FK |
| resume_title | VARCHAR(200) | NOT NULL |
| resume_template_id | BIGINT | NULL, FK |
| is_default | BOOLEAN | NOT NULL, DEFAULT FALSE |
| Common audit columns | As defined above | — |

### 5.9 candidate_resume_version

Purpose: Maintains individual uploaded or revised versions of a candidate's resume.

| Column | Data Type | Nullability |
|---|---|---|
| id | BIGINT | NOT NULL, PK |
| candidate_resume_id | BIGINT | NOT NULL, FK |
| version_number | INTEGER | NOT NULL |
| file_name | VARCHAR(255) | NOT NULL |
| file_storage_key | VARCHAR(500) | NOT NULL |
| file_format_code_id | BIGINT | NOT NULL, FK |
| file_size_bytes | BIGINT | NULL |
| file_checksum | VARCHAR(128) | NULL |
| language_id | BIGINT | NULL, FK |
| uploaded_at | TIMESTAMPTZ | NOT NULL |
| Common audit columns | As defined above | — |

Resume files are stored in external object storage such as Amazon S3. The database stores their metadata and storage references.

### 5.10 resume_template

Purpose: Stores available resume templates.

| Column | Data Type | Nullability |
|---|---|---|
| id | BIGINT | NOT NULL, PK |
| template_code | VARCHAR(50) | NOT NULL |
| template_name | VARCHAR(150) | NOT NULL |
| template_description | VARCHAR(500) | NULL |
| is_active | BOOLEAN | NOT NULL, DEFAULT TRUE |
| Common audit columns | As defined above | — |

### 5.11 candidate_assessment

Purpose: Stores candidate assessment information and scores.

| Column | Data Type | Nullability |
|---|---|---|
| id | BIGINT | NOT NULL, PK |
| candidate_profile_id | BIGINT | NOT NULL, FK |
| assessment_name | VARCHAR(200) | NOT NULL |
| assessment_type_code_id | BIGINT | NULL, FK |
| score | NUMERIC(7,2) | NULL |
| max_score | NUMERIC(7,2) | NULL |
| result_status_code_id | BIGINT | NOT NULL, FK |
| completed_at | TIMESTAMPTZ | NULL |
| Common audit columns | As defined above | — |

### 5.12 candidate_course_enrolment

Purpose: Stores candidate course enrolment and completion details.

| Column | Data Type | Nullability |
|---|---|---|
| id | BIGINT | NOT NULL, PK |
| candidate_profile_id | BIGINT | NOT NULL, FK |
| course_name | VARCHAR(200) | NOT NULL |
| provider_name | VARCHAR(200) | NULL |
| course_enrolment_status_code_id | BIGINT | NOT NULL, FK |
| enrolled_at | DATE | NULL |
| completed_at | DATE | NULL |
| certificate_url | VARCHAR(2048) | NULL |
| Common audit columns | As defined above | — |

### 5.13 profile_completion

Purpose: Maintains historical snapshots of candidate profile completion scores.

| Column | Data Type | Nullability |
|---|---|---|
| id | BIGINT | NOT NULL, PK |
| candidate_profile_id | BIGINT | NOT NULL, FK |
| completion_percentage | NUMERIC(5,2) | NOT NULL |
| scoring_version | VARCHAR(30) | NOT NULL |
| calculated_at | TIMESTAMPTZ | NOT NULL |
| created_at | TIMESTAMPTZ | NOT NULL |
| created_by | VARCHAR(150) | NOT NULL |
| updated_at | TIMESTAMPTZ | NOT NULL |
| updated_by | VARCHAR(150) | NOT NULL |

This entity is append-only.

### 5.14 profile_view_history

Purpose: Records which employer, recruiter, or other authorised user viewed a candidate profile and when.

| Column | Data Type | Nullability |
|---|---|---|
| id | BIGINT | NOT NULL, PK |
| candidate_profile_id | BIGINT | NOT NULL, FK |
| viewer_user_id | BIGINT | NOT NULL, FK |
| viewed_at | TIMESTAMPTZ | NOT NULL |
| view_source_code_id | BIGINT | NULL, FK |
| created_at | TIMESTAMPTZ | NOT NULL |
| created_by | VARCHAR(150) | NOT NULL |
| updated_at | TIMESTAMPTZ | NOT NULL |
| updated_by | VARCHAR(150) | NOT NULL |

This entity is append-only.

### 5.15 candidate_activity_log

Purpose: Records candidate-related activities such as profile creation, profile updates, resume uploads, and course enrolments.

| Column | Data Type | Nullability |
|---|---|---|
| id | BIGINT | NOT NULL, PK |
| candidate_profile_id | BIGINT | NOT NULL, FK |
| actor_user_id | BIGINT | NULL, FK |
| activity_type_code_id | BIGINT | NOT NULL, FK |
| activity_description | VARCHAR(1000) | NULL |
| activity_timestamp | TIMESTAMPTZ | NOT NULL |
| created_at | TIMESTAMPTZ | NOT NULL |
| created_by | VARCHAR(150) | NOT NULL |
| updated_at | TIMESTAMPTZ | NOT NULL |
| updated_by | VARCHAR(150) | NOT NULL |

This entity is append-only and remains separate from the security audit trail owned by Administration.

## 6. Relationship Design

The Profile module follows these relationships:

| Parent Entity | Child Entity | Relationship |
|---|---|---|
| candidate_profile | candidate_contact | One-to-many |
| candidate_profile | candidate_education | One-to-many |
| candidate_profile | candidate_experience | One-to-many |
| candidate_profile | candidate_skill | One-to-many |
| candidate_profile | candidate_language | One-to-many |
| candidate_profile | candidate_project | One-to-many |
| candidate_profile | candidate_resume | One-to-many |
| candidate_resume | candidate_resume_version | One-to-many |
| resume_template | candidate_resume | One-to-many |
| candidate_profile | candidate_assessment | One-to-many |
| candidate_profile | candidate_course_enrolment | One-to-many |
| candidate_profile | profile_completion | One-to-many |
| candidate_profile | profile_view_history | One-to-many |
| candidate_profile | candidate_activity_log | One-to-many |
| skill | candidate_skill | One-to-many |
| language | candidate_language | One-to-many |
| city | candidate_profile | One-to-many |
| city | candidate_experience | One-to-many |
| country | candidate_contact | One-to-many |

Candidate-to-skill and candidate-to-language associations are many-to-many relationships implemented using junction entities.

Cross-module references:

- candidate_profile.user_id references Administration.user.id.
- profile_view_history.viewer_user_id references Administration.user.id.
- candidate_activity_log.actor_user_id references Administration.user.id.

## 7. Cross-Module Ownership

Some functionalities are related to Profile but are owned by other modules.

| Functionality | Owning Module | Profile Module Responsibility |
|---|---|---|
| User accounts and identity | Administration | References candidate user |
| Blocking lists | Administration | Respects blocking restrictions |
| Shortlists and bookmarks | Jobs and Applications | Provides candidate profile reference |
| Profile download history | Subscriptions, Wallet, Payments and Download History | Provides candidate profile reference |
| Referral events | Notifications, Preferences and Community | Maintains candidate-side referral attribution |
| Security audit trail | Administration | Provides auditable activity where required |

Profile download history, shortlist history, and blocking lists will not be duplicated inside the Profile module.

Referral tracking will be coordinated with Notifications and Community to prevent duplicate referral-event records.

## 8. Business Rules

The following rules must be enforced during the keys-and-constraints stage:

1. Each user account can have at most one candidate profile.
2. A candidate can have multiple contact records.
3. Each candidate can have at most one active primary email and one active primary phone.
4. Education end dates cannot precede start dates.
5. Current education records cannot have an end date.
6. Experience end dates cannot precede start dates.
7. Current experience records cannot have an end date.
8. A candidate cannot have duplicate active skill entries.
9. A candidate cannot have duplicate active language entries.
10. At least one language ability flag must be true.
11. Project end dates cannot precede start dates.
12. A candidate can have at most one active default resume.
13. Resume version numbers must be positive and unique within a resume.
14. Assessment scores cannot be negative.
15. Assessment scores cannot exceed their maximum scores.
16. Course completion dates cannot precede enrolment dates.
17. Profile completion percentages must be between 0 and 100.
18. Profile view history and candidate activity logs are append-only.
19. Foreign key relationships must prevent accidental deletion of referenced historical records.
20. Candidate profile visibility must respect Administration-owned blocking rules.

## 9. Reference Data Categories

The following reference categories are required:

| Category | Example Codes |
|---|---|
| CONTACT_TYPE | EMAIL, PHONE |
| GRADE_TYPE | CGPA, PERCENTAGE, LETTER_GRADE, GPA, OTHER |
| SKILL_PROFICIENCY | BEGINNER, INTERMEDIATE, ADVANCED, EXPERT |
| LANGUAGE_PROFICIENCY | BASIC, CONVERSATIONAL, PROFESSIONAL, FLUENT, NATIVE |
| RESUME_FILE_FORMAT | PDF, DOC, DOCX |
| ASSESSMENT_TYPE | TECHNICAL, APTITUDE, LANGUAGE, PERSONALITY, OTHER |
| ASSESSMENT_RESULT_STATUS | NOT_STARTED, IN_PROGRESS, COMPLETED, PASSED, FAILED, CANCELLED |
| COURSE_ENROLMENT_STATUS | ENROLLED, IN_PROGRESS, COMPLETED, ON_HOLD, DROPPED, CANCELLED |
| PROFILE_VIEW_SOURCE | SEARCH_RESULTS, SHORTLIST, APPLICATION, SOURCING, DIRECT_ACCESS, OTHER |
| CANDIDATE_ACTIVITY_TYPE | LOGIN, PROFILE_CREATED, PROFILE_UPDATED, EDUCATION_ADDED, EXPERIENCE_ADDED, SKILL_ADDED, RESUME_UPLOADED, RESUME_DOWNLOADED, COURSE_ENROLLED, ASSESSMENT_COMPLETED |

These categories will use the existing reference_category, reference_code, and reference_code_translation master-data structure.

## 10. Data Classification and Security

| Data | Classification | Protection |
|---|---|---|
| Candidate name | Personal | Role-based access |
| Contact information | Personal | Restricted access and masking |
| Education details | Personal | Role-based access |
| Employment history | Personal | Role-based access |
| Skills and languages | Internal / Personal | Controlled access |
| Resume files | Sensitive | Private object storage and encryption |
| Resume storage keys | Sensitive | Restricted access |
| Profile view history | Sensitive | Restricted access and auditing |
| Candidate activity logs | Sensitive | Append-only access controls |

Sensitive data must be protected using appropriate encryption, masking, and access-control mechanisms.

Resume files must be stored in private external object storage, with authorised access provided through controlled downloads.

## 11. Data Retention and Deletion

- Mutable Profile records use soft deletion where appropriate.
- Soft-deleted records are excluded from normal application queries.
- Historical activity and profile-view records are append-only.
- Candidate data retention and erasure requests must follow the documented privacy and retention policy.
- Foreign key deletion behaviour must prevent accidental removal of historical records.
- Any permanent erasure or anonymisation must preserve applicable legal and audit requirements.

## 12. Design Deliverable Status

This document combines the Profile entities, their columns, relationships, ownership boundaries, business rules, and data protection requirements.

**B16 Deliverable:** Profile Design Draft.

**Next Backlog:** B17 – Validate the Profile Design.

The design is a draft and will be reviewed for completeness, consistency, missing relationships, column correctness, data ownership, and compliance with the hackathon requirements before SQL implementation.
