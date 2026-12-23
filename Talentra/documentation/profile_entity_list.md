
# Talentra - Profile Module

## 1. Core Profile Entities
- candidate_profile
- candidate_contact
- candidate_education
- candidate_experience
- candidate_skill
- candidate_language

## 2. Portfolio and Development Entities
- candidate_project
- candidate_resume
- candidate_resume_version
- candidate_assessment
- candidate_course_enrolment
- resume_template

## 3. Tracking and Engagement Entities
- profile_completion
- profile_view_history
- candidate_activity_log
- candidate_shortlist_history
- candidate_bookmark_history
- candidate_referral

## 4. Candidate Profile Design

| Column | Type | Nullable |
|---|---|---|
| id | BIGINT IDENTITY | No |
| user_id | BIGINT | No |
| full_name | VARCHAR(150) | No |
| preferred_name | VARCHAR(150) | Yes |
| professional_headline | VARCHAR(250) | Yes |
| professional_summary | VARCHAR(2000) | Yes |
| city_id | BIGINT | Yes |
| created_at | TIMESTAMPTZ | No |
| created_by | VARCHAR(150) | No |
| updated_at | TIMESTAMPTZ | No |
| updated_by | VARCHAR(150) | No |
| deleted_at | TIMESTAMPTZ | Yes |

## 5. Design Decisions
- Candidate account identity is owned by Administration.
- Candidate profile information is owned by Profile.
- Candidate names are stored as full_name to avoid assumptions about name order.
- Contact details are maintained separately.
- city_id references the existing city master table.
- Candidate profiles use soft deletion.
- Nullable fields have documented justifications.
- user_id will receive a foreign key to the Administration user table when that table is created.

## 6. Entity Validation and Ownership

### Profile-owned entities
- candidate_profile
- candidate_contact
- candidate_education
- candidate_experience
- candidate_skill
- candidate_language
- candidate_project
- candidate_resume
- candidate_resume_version
- candidate_assessment
- candidate_course_enrolment
- profile_completion
- profile_view_history
- candidate_activity_log

### Cross-module entities
- Shortlist and bookmark records are owned by Jobs and Applications.
- Referral events are coordinated with Notifications and Community.

### External module dependencies
- candidate_profile.user_id references Administration.user.id.
- candidate_skill.skill_id references master_data.skill.id.
- Candidate location references master_data.city.id.
- Candidate shortlist and bookmark records reference the Jobs and Applications module.
- Referral tracking integrates with Notifications and Community.

### Validation decisions
- No duplicate shortlist or bookmark storage.
- User authentication remains outside the Profile module.
- Profile data and account identity remain separate.
- Candidate activity and profile view history are maintained as distinct records.


## 7. Profile Relationship Model

### One-to-Many Relationships
- candidate_profile -> candidate_contact
- candidate_profile -> candidate_education
- candidate_profile -> candidate_experience
- candidate_profile -> candidate_project
- candidate_profile -> candidate_resume
- candidate_resume -> candidate_resume_version
- candidate_profile -> candidate_assessment
- candidate_profile -> candidate_course_enrolment
- candidate_profile -> profile_view_history
- candidate_profile -> candidate_activity_log
- candidate_profile -> candidate_referral

### Many-to-Many Relationships
- candidate_profile <-> skill through candidate_skill
- candidate_profile <-> language through candidate_language

### Master Data Relationships
- candidate_profile.city_id -> city.id
- candidate_skill.skill_id -> skill.id
- candidate_language.language_id -> language.id

### Cross-Module Relationships
- candidate_profile.user_id -> Administration.user.id
- Shortlist and bookmark records reference candidate_profile
  from the Jobs and Applications module.

### Integrity Rules
- A child record must belong to an existing candidate.
- Duplicate candidate-skill combinations are prohibited.
- Duplicate candidate-language combinations are prohibited.
- Resume versions belong to an existing resume.
- Master data references must use foreign keys.
- Candidate deletion must follow the documented retention
  and privacy policy rather than blindly cascading through history.


## 8. Validated Profile Relationships

### Contact Relationships
- One candidate can have multiple email addresses.
- One candidate can have multiple phone numbers.
- Only one email contact can be primary per candidate.
- Only one phone contact can be primary per candidate.
- Login identity remains owned by Administration.

### Cardinality
- Candidate to education: 1:N
- Candidate to experience: 1:N
- Candidate to skill: M:N through candidate_skill
- Candidate to language: M:N through candidate_language
- Candidate to projects: 1:N
- Candidate to resumes: 1:N
- Resume to resume versions: 1:N
- Candidate to assessments: 1:N
- Candidate to course enrolments: 1:N
- Candidate to profile completion history: 1:N
- Candidate to profile views: 1:N
- Candidate to activity records: 1:N

### Foreign Key Rules
- Foreign keys use ON UPDATE RESTRICT by default.
- Historical records are protected from accidental deletion.
- Master data referenced by candidate records cannot be
  deleted while references exist.
- Candidate profiles use soft deletion.
- City references may use ON DELETE SET NULL.

### Additional Design Decisions
- candidate_contact supports multiple contact methods.
- Primary contact flags identify preferred email and phone.
- language is shared by UI translations and candidate language
  records; supported languages must be populated in master data.
- profile_completion stores historical score snapshots.
- Shortlist and bookmark records remain owned by Jobs and
  Applications.


## 9. Column Identification – Core Profile

### candidate_profile

| Column | Data Type | Nullable | Description |
|---|---|---|---|
| id | BIGINT | No | Primary key |
| user_id | BIGINT | No | Administration account reference |
| full_name | VARCHAR(150) | No | Candidate's full name |
| preferred_name | VARCHAR(150) | Yes | Preferred name |
| professional_headline | VARCHAR(250) | Yes | Professional headline |
| professional_summary | VARCHAR(2000) | Yes | Professional summary |
| city_id | BIGINT | Yes | Reference to city master |
| created_at | TIMESTAMPTZ | No | Creation timestamp |
| created_by | VARCHAR(150) | No | Creator identifier |
| updated_at | TIMESTAMPTZ | No | Last update timestamp |
| updated_by | VARCHAR(150) | No | Last updater identifier |
| deleted_at | TIMESTAMPTZ | Yes | Soft deletion timestamp |

### candidate_contact

| Column | Data Type | Nullable | Description |
|---|---|---|---|
| id | BIGINT | No | Primary key |
| candidate_profile_id | BIGINT | No | Candidate profile reference |
| contact_type | VARCHAR(30) | No | EMAIL or PHONE |
| contact_value | VARCHAR(254) | No | Email address or phone number |
| country_id | BIGINT | Yes | Country reference for phone contacts |
| is_primary | BOOLEAN | No | Identifies preferred contact |
| created_at | TIMESTAMPTZ | No | Creation timestamp |
| created_by | VARCHAR(150) | No | Creator identifier |
| updated_at | TIMESTAMPTZ | No | Last update timestamp |
| updated_by | VARCHAR(150) | No | Last updater identifier |
| deleted_at | TIMESTAMPTZ | Yes | Soft deletion timestamp |

### Nullable Column Justifications

- preferred_name: Candidate may not provide a different preferred name.
- professional_headline: Optional professional information.
- professional_summary: Optional professional information.
- city_id: Candidate may choose not to provide a location.
- deleted_at: NULL indicates the record is not soft-deleted.
- country_id: Only applicable to phone contacts.


## 10. Column Identification – Education, Experience and Skills

### candidate_education

| Column | Data Type | Nullable | Description |
|---|---|---|---|
| id | BIGINT | No | Primary key |
| candidate_profile_id | BIGINT | No | Candidate reference |
| institution_name | VARCHAR(200) | No | Institution name |
| qualification_code_id | BIGINT | Yes | Qualification reference |
| field_of_study | VARCHAR(150) | Yes | Field of study |
| start_date | DATE | Yes | Education start date |
| end_date | DATE | Yes | Education end date |
| grade_value | VARCHAR(50) | Yes | Academic grade |
| grade_type | VARCHAR(30) | Yes | Grade format |
| is_current | BOOLEAN | No | Currently studying |
| created_at | TIMESTAMPTZ | No | Creation timestamp |
| created_by | VARCHAR(150) | No | Creator identifier |
| updated_at | TIMESTAMPTZ | No | Update timestamp |
| updated_by | VARCHAR(150) | No | Updater identifier |
| deleted_at | TIMESTAMPTZ | Yes | Soft deletion timestamp |

### candidate_experience

| Column | Data Type | Nullable | Description |
|---|---|---|---|
| id | BIGINT | No | Primary key |
| candidate_profile_id | BIGINT | No | Candidate reference |
| company_name | VARCHAR(200) | No | Employer name |
| job_title | VARCHAR(150) | No | Job designation |
| employment_type_code_id | BIGINT | Yes | Employment type reference |
| work_type_code_id | BIGINT | Yes | Work type reference |
| city_id | BIGINT | Yes | Job location |
| start_date | DATE | No | Employment start date |
| end_date | DATE | Yes | Employment end date |
| is_current | BOOLEAN | No | Current employment status |
| job_description | VARCHAR(3000) | Yes | Job responsibilities |
| created_at | TIMESTAMPTZ | No | Creation timestamp |
| created_by | VARCHAR(150) | No | Creator identifier |
| updated_at | TIMESTAMPTZ | No | Update timestamp |
| updated_by | VARCHAR(150) | No | Updater identifier |
| deleted_at | TIMESTAMPTZ | Yes | Soft deletion timestamp |

### candidate_skill

| Column | Data Type | Nullable | Description |
|---|---|---|---|
| id | BIGINT | No | Primary key |
| candidate_profile_id | BIGINT | No | Candidate reference |
| skill_id | BIGINT | No | Skill master reference |
| proficiency_level | VARCHAR(30) | Yes | Skill proficiency |
| years_of_experience | NUMERIC(4,1) | Yes | Years using skill |
| created_at | TIMESTAMPTZ | No | Creation timestamp |
| created_by | VARCHAR(150) | No | Creator identifier |
| updated_at | TIMESTAMPTZ | No | Update timestamp |
| updated_by | VARCHAR(150) | No | Updater identifier |
| deleted_at | TIMESTAMPTZ | Yes | Soft deletion timestamp |

### candidate_language

| Column | Data Type | Nullable | Description |
|---|---|---|---|
| id | BIGINT | No | Primary key |
| candidate_profile_id | BIGINT | No | Candidate reference |
| language_id | BIGINT | No | Language master reference |
| proficiency_level | VARCHAR(30) | Yes | Language proficiency |
| can_read | BOOLEAN | No | Reading ability |
| can_write | BOOLEAN | No | Writing ability |
| can_speak | BOOLEAN | No | Speaking ability |
| created_at | TIMESTAMPTZ | No | Creation timestamp |
| created_by | VARCHAR(150) | No | Creator identifier |
| updated_at | TIMESTAMPTZ | No | Update timestamp |
| updated_by | VARCHAR(150) | No | Updater identifier |
| deleted_at | TIMESTAMPTZ | Yes | Soft deletion timestamp |

### Nullable Column Justifications

- qualification_code_id: Qualification may be unspecified.
- field_of_study: Not applicable to every qualification.
- start_date and end_date: Exact education dates may be unknown; end_date is also NULL for ongoing education.
- grade_value and grade_type: Candidates may not disclose academic grades.
- employment_type_code_id and work_type_code_id: Candidates may not know or disclose these details.
- city_id: Work location may be unavailable.
- end_date: NULL for current employment.
- job_description: Optional employment details.
- proficiency_level: Candidate may not assess their own proficiency.
- years_of_experience: Candidate may not provide an estimate.
- deleted_at: NULL indicates the record is not soft-deleted.


## 11. Column Identification – Projects and Resume Management

### candidate_project

| Column | Data Type | Nullable | Description |
|---|---|---|---|
| id | BIGINT | No | Primary key |
| candidate_profile_id | BIGINT | No | Candidate reference |
| project_title | VARCHAR(200) | No | Project title |
| project_description | VARCHAR(3000) | Yes | Project description |
| role | VARCHAR(150) | Yes | Candidate's role |
| project_url | VARCHAR(2048) | Yes | Project website |
| repository_url | VARCHAR(2048) | Yes | Source repository |
| start_date | DATE | Yes | Project start date |
| end_date | DATE | Yes | Project end date |
| created_at | TIMESTAMPTZ | No | Creation timestamp |
| created_by | VARCHAR(150) | No | Creator identifier |
| updated_at | TIMESTAMPTZ | No | Update timestamp |
| updated_by | VARCHAR(150) | No | Updater identifier |
| deleted_at | TIMESTAMPTZ | Yes | Soft deletion timestamp |

### candidate_resume

| Column | Data Type | Nullable | Description |
|---|---|---|---|
| id | BIGINT | No | Primary key |
| candidate_profile_id | BIGINT | No | Candidate reference |
| resume_title | VARCHAR(200) | No | Resume title |
| template_code_id | BIGINT | Yes | Resume template reference |
| is_default | BOOLEAN | No | Default resume indicator |
| created_at | TIMESTAMPTZ | No | Creation timestamp |
| created_by | VARCHAR(150) | No | Creator identifier |
| updated_at | TIMESTAMPTZ | No | Update timestamp |
| updated_by | VARCHAR(150) | No | Updater identifier |
| deleted_at | TIMESTAMPTZ | Yes | Soft deletion timestamp |

### candidate_resume_version

| Column | Data Type | Nullable | Description |
|---|---|---|---|
| id | BIGINT | No | Primary key |
| candidate_resume_id | BIGINT | No | Resume reference |
| version_number | INTEGER | No | Version sequence |
| file_name | VARCHAR(255) | No | Original filename |
| file_storage_key | VARCHAR(500) | No | Object storage key |
| file_format | VARCHAR(20) | No | File format |
| file_size_bytes | BIGINT | Yes | File size |
| file_checksum | VARCHAR(128) | Yes | File integrity checksum |
| language_id | BIGINT | Yes | Resume language |
| uploaded_at | TIMESTAMPTZ | No | Upload timestamp |
| created_at | TIMESTAMPTZ | No | Creation timestamp |
| created_by | VARCHAR(150) | No | Creator identifier |
| updated_at | TIMESTAMPTZ | No | Update timestamp |
| updated_by | VARCHAR(150) | No | Updater identifier |

### resume_template

| Column | Data Type | Nullable | Description |
|---|---|---|---|
| id | BIGINT | No | Primary key |
| template_code | VARCHAR(50) | No | Unique template identifier |
| template_name | VARCHAR(150) | No | Template name |
| template_description | VARCHAR(500) | Yes | Template description |
| is_active | BOOLEAN | No | Availability status |
| created_at | TIMESTAMPTZ | No | Creation timestamp |
| created_by | VARCHAR(150) | No | Creator identifier |
| updated_at | TIMESTAMPTZ | No | Update timestamp |
| updated_by | VARCHAR(150) | No | Updater identifier |

### Nullable Column Justifications

- project_description: Candidate may choose not to provide details.
- role: Candidate's contribution may not be specified.
- project_url and repository_url: Projects may not have public links.
- start_date and end_date: Project dates may be unknown or ongoing.
- template_code_id: A resume may not use a predefined template.
- file_size_bytes: File size metadata may not be available at initial record creation.
- file_checksum: Checksum may be generated after upload.
- language_id: Resume language may not be identified.
- template_description: Optional descriptive information.
- deleted_at: NULL indicates the record is not soft-deleted.


## 12. Column Identification – Assessments and Tracking

### candidate_assessment

| Column | Data Type | Nullable | Description |
|---|---|---|---|
| id | BIGINT | No | Primary key |
| candidate_profile_id | BIGINT | No | Candidate reference |
| assessment_name | VARCHAR(200) | No | Assessment name |
| assessment_type | VARCHAR(50) | Yes | Assessment category |
| score | NUMERIC(7,2) | Yes | Assessment score |
| max_score | NUMERIC(7,2) | Yes | Maximum score |
| result_status | VARCHAR(30) | No | Assessment result status |
| completed_at | TIMESTAMPTZ | Yes | Completion timestamp |
| created_at | TIMESTAMPTZ | No | Creation timestamp |
| created_by | VARCHAR(150) | No | Creator identifier |
| updated_at | TIMESTAMPTZ | No | Update timestamp |
| updated_by | VARCHAR(150) | No | Updater identifier |

### candidate_course_enrolment

| Column | Data Type | Nullable | Description |
|---|---|---|---|
| id | BIGINT | No | Primary key |
| candidate_profile_id | BIGINT | No | Candidate reference |
| course_name | VARCHAR(200) | No | Course title |
| provider_name | VARCHAR(200) | Yes | Course provider |
| enrolment_status | VARCHAR(30) | No | Enrolment status |
| enrolled_at | DATE | Yes | Enrolment date |
| completed_at | DATE | Yes | Completion date |
| certificate_url | VARCHAR(2048) | Yes | Certificate link |
| created_at | TIMESTAMPTZ | No | Creation timestamp |
| created_by | VARCHAR(150) | No | Creator identifier |
| updated_at | TIMESTAMPTZ | No | Update timestamp |
| updated_by | VARCHAR(150) | No | Updater identifier |

### profile_completion

| Column | Data Type | Nullable | Description |
|---|---|---|---|
| id | BIGINT | No | Primary key |
| candidate_profile_id | BIGINT | No | Candidate reference |
| completion_percentage | NUMERIC(5,2) | No | Completion percentage |
| scoring_version | VARCHAR(30) | No | Scoring algorithm version |
| calculated_at | TIMESTAMPTZ | No | Calculation timestamp |
| created_at | TIMESTAMPTZ | No | Creation timestamp |
| created_by | VARCHAR(150) | No | Creator identifier |
| updated_at | TIMESTAMPTZ | No | Update timestamp |
| updated_by | VARCHAR(150) | No | Updater identifier |

### profile_view_history

| Column | Data Type | Nullable | Description |
|---|---|---|---|
| id | BIGINT | No | Primary key |
| candidate_profile_id | BIGINT | No | Candidate being viewed |
| viewer_user_id | BIGINT | No | Viewer account reference |
| viewed_at | TIMESTAMPTZ | No | View timestamp |
| view_source | VARCHAR(50) | Yes | Source of profile view |
| created_at | TIMESTAMPTZ | No | Creation timestamp |
| created_by | VARCHAR(150) | No | Creator identifier |
| updated_at | TIMESTAMPTZ | No | Update timestamp |
| updated_by | VARCHAR(150) | No | Updater identifier |

### candidate_activity_log

| Column | Data Type | Nullable | Description |
|---|---|---|---|
| id | BIGINT | No | Primary key |
| candidate_profile_id | BIGINT | No | Candidate reference |
| activity_type | VARCHAR(50) | No | Activity category |
| activity_description | VARCHAR(1000) | Yes | Activity details |
| activity_timestamp | TIMESTAMPTZ | No | Activity timestamp |
| created_at | TIMESTAMPTZ | No | Creation timestamp |
| created_by | VARCHAR(150) | No | Creator identifier |
| updated_at | TIMESTAMPTZ | No | Update timestamp |
| updated_by | VARCHAR(150) | No | Updater identifier |

### Nullable Column Justifications

- assessment_type: Assessment category may not be classified.
- score and max_score: Assessment may not provide numerical scoring.
- completed_at: Assessment may be incomplete.
- provider_name: Provider may be unspecified.
- enrolled_at: Exact enrolment date may be unknown.
- completed_at: Course may still be in progress.
- certificate_url: Certificate may not be issued or uploaded.
- view_source: Profile viewing source may be unavailable.
- activity_description: Activity type may be sufficient to describe an event.


## 13. Column Validation – Core Profile and Contact

### candidate_profile – Validation Decisions

1. id uses BIGINT identity as the surrogate primary key.
2. user_id must be unique because one account can own only one candidate profile.
3. user_id will reference Administration.user.id when that entity is available.
4. full_name and preferred_name follow the 150-character person-name standard.
5. professional_headline and professional_summary use bounded UTF-8 text.
6. city_id references city.id.
7. All timestamps use TIMESTAMPTZ and are stored in UTC.
8. deleted_at supports soft deletion.
9. Candidate profile records are classified as soft-deleted.
10. Retention and erasure must follow the candidate data retention policy.

### candidate_contact – Validation Decisions

1. id uses BIGINT identity as the surrogate primary key.
2. candidate_profile_id references candidate_profile.id.
3. contact_type must use controlled lookup values: EMAIL and PHONE.
4. contact_value uses VARCHAR(254).
5. Email values must be stored in lowercase.
6. Phone values must follow E.164 format.
7. country_id is required for PHONE contacts and NULL for EMAIL contacts.
8. is_primary must have DEFAULT FALSE.
9. Only one active primary email and one active primary phone are permitted per candidate.
10. Contact records use soft deletion.

### Database Constraints to Implement

- UNIQUE constraint on candidate_profile.user_id.
- Foreign key from candidate_contact.candidate_profile_id to candidate_profile.id.
- Foreign key from candidate_profile.city_id to city.id.
- Foreign key from candidate_contact.country_id to country.id.
- CHECK constraint to validate contact_type.
- CHECK constraint to validate the relationship between contact_type and country_id.
- Partial unique index for the active primary email per candidate.
- Partial unique index for the active primary phone per candidate.

### Data Classification

| Column Group | Classification |
|---|---|
| Candidate name | Personal |
| Preferred name | Personal |
| Professional headline | Personal |
| Professional summary | Personal |
| City reference | Personal |
| Email address | Personal |
| Phone number | Personal |
| Country reference | Personal |
| Record identifiers | Internal |
| Audit metadata | Internal |

### Outstanding Decisions

- Add the Administration user foreign key when that module is designed.
- Define the candidate data retention and erasure policy.
- Define contact verification ownership and workflow.
- Document the exact email and phone validation rules.


## 14. Column Validation – Education and Experience

### candidate_education – Validation Decisions

1. id uses BIGINT identity as the surrogate primary key.
2. candidate_profile_id references candidate_profile.id.
3. institution_name is required and limited to 200 characters.
4. qualification_code_id references the QUALIFICATION category in reference_code.
5. grade_type must use controlled lookup values rather than free text.
6. is_current must be NOT NULL with DEFAULT FALSE.
7. start_date and end_date use DATE.
8. If both dates are supplied, end_date cannot be earlier than start_date.
9. If is_current is TRUE, end_date must be NULL.
10. grade_value remains VARCHAR(50) to support different grading formats.
11. Candidate education records use soft deletion.

### candidate_experience – Validation Decisions

1. id uses BIGINT identity as the surrogate primary key.
2. candidate_profile_id references candidate_profile.id.
3. company_name is required and limited to 200 characters.
4. job_title is required and limited to 150 characters.
5. employment_type_code_id references EMPLOYMENT_TYPE.
6. work_type_code_id references WORK_TYPE.
7. city_id references city.id.
8. start_date is required.
9. end_date is nullable for current or unknown employment end dates.
10. is_current must be NOT NULL with DEFAULT FALSE.
11. If both dates are supplied, end_date cannot be earlier than start_date.
12. If is_current is TRUE, end_date must be NULL.
13. Multiple simultaneous current employment records are allowed.
14. Candidate experience records use soft deletion.

### Database Constraints to Implement

- Foreign key from candidate_education.candidate_profile_id to candidate_profile.id.
- Foreign key from candidate_education.qualification_code_id to reference_code.id.
- Foreign key from candidate_experience.candidate_profile_id to candidate_profile.id.
- Foreign key from candidate_experience.employment_type_code_id to reference_code.id.
- Foreign key from candidate_experience.work_type_code_id to reference_code.id.
- Foreign key from candidate_experience.city_id to city.id.
- CHECK constraint for education date range.
- CHECK constraint for education current status and end date.
- CHECK constraint for employment date range.
- CHECK constraint for employment current status and end date.
- Lookup category validation for all reference_code foreign keys.

### Additional Lookup Requirement

Create a GRADE_TYPE reference category with controlled values:

- CGPA
- PERCENTAGE
- LETTER_GRADE
- GPA
- OTHER

### Nullable Column Justifications

- qualification_code_id: Qualification may be unspecified.
- field_of_study: Not applicable to every qualification.
- start_date: Exact education start date may be unknown.
- end_date: Education may be ongoing or the exact date may be unknown.
- grade_value: Candidate may not disclose grades.
- grade_type: Grade format may be unknown.
- city_id: Employment location may be unavailable.
- employment_type_code_id: Employment arrangement may be unknown.
- work_type_code_id: Work arrangement may be unknown.
- end_date: Employment may be ongoing or the exact end date may be unknown.
- job_description: Candidate may choose not to provide details.
- deleted_at: NULL indicates the record is not soft-deleted.


## 15. Column Validation – Skills and Languages

### 15.1 Candidate Skill Validation

**Table: candidate_skill**

| Column | Validation decision |
|---|---|
| id | BIGINT primary key; generated identity value. |
| candidate_profile_id | NOT NULL foreign key referencing candidate_profile(id). |
| skill_id | NOT NULL foreign key referencing skill(id). |
| proficiency_level | Nullable foreign key to a SKILL_PROFICIENCY reference code. |
| years_of_experience | Nullable NUMERIC(3,1); must be between 0 and 99.9. |
| created_at | NOT NULL; stored as a UTC timestamp. |
| created_by | NOT NULL; records the creating user or system process. |
| updated_at | NOT NULL; stored as a UTC timestamp. |
| updated_by | NOT NULL; records the updating user or system process. |
| deleted_at | Nullable; supports soft deletion. |

**Validation rules:**

1. A candidate must reference an existing candidate profile.
2. A skill must reference an existing skill in the master data table.
3. A candidate cannot have duplicate active assignments for the same skill.
4. A partial unique index must enforce uniqueness on (candidate_profile_id, skill_id) where deleted_at IS NULL.
5. Years of experience must be non-negative and cannot exceed 99.9.
6. Proficiency levels must use reference codes instead of unrestricted text.

**Reference data:**

Create a reference category named SKILL_PROFICIENCY.

Suggested reference codes:
- BEGINNER
- INTERMEDIATE
- ADVANCED
- EXPERT

**Nullable-column justification:**

- proficiency_level: A candidate may add a skill without specifying proficiency.
- years_of_experience: Candidates may not know or wish to disclose their exact experience with a skill.
- deleted_at: NULL indicates that the skill assignment is active.

### 15.2 Candidate Language Validation

**Table: candidate_language**

| Column | Validation decision |
|---|---|
| id | BIGINT primary key; generated identity value. |
| candidate_profile_id | NOT NULL foreign key referencing candidate_profile(id). |
| language_id | NOT NULL foreign key referencing language(id). |
| proficiency_level | Nullable foreign key to a LANGUAGE_PROFICIENCY reference code. |
| can_read | NOT NULL BOOLEAN DEFAULT FALSE. |
| can_write | NOT NULL BOOLEAN DEFAULT FALSE. |
| can_speak | NOT NULL BOOLEAN DEFAULT FALSE. |
| created_at | NOT NULL; stored as a UTC timestamp. |
| created_by | NOT NULL; records the creating user or system process. |
| updated_at | NOT NULL; stored as a UTC timestamp. |
| updated_by | NOT NULL; records the updating user or system process. |
| deleted_at | Nullable; supports soft deletion. |

**Validation rules:**

1. A candidate must reference an existing candidate profile.
2. A language must reference an existing language in the language master table.
3. A candidate cannot have duplicate active assignments for the same language.
4. A partial unique index must enforce uniqueness on (candidate_profile_id, language_id) where deleted_at IS NULL.
5. At least one of can_read, can_write, or can_speak must be TRUE.
6. Proficiency levels must use reference codes rather than unrestricted text.

**Reference data:**

Create a reference category named LANGUAGE_PROFICIENCY.

Suggested reference codes:
- BASIC
- CONVERSATIONAL
- PROFESSIONAL
- FLUENT
- NATIVE

**Nullable-column justification:**

- proficiency_level: A candidate may describe individual language abilities through the read, write, and speak flags without selecting an overall proficiency level.
- deleted_at: NULL indicates that the language assignment is active.

### 15.3 Shared Language Master Data Decision

The language table is shared by UI translations and candidate language profiles.

The language master must support languages candidates may know, not only languages for which the application interface has been translated.

Therefore:

1. The language master may contain many languages.
2. UI translation availability is determined by the presence of corresponding records in ui_translation.
3. Candidate language records may reference any active language in the language master.
4. The application must not assume that every candidate language has a corresponding UI translation.

English is currently seeded. Additional language records must be populated as required.

### 15.4 Foreign Key and Deletion Rules

- candidate_skill.candidate_profile_id references candidate_profile.id.
- candidate_skill.skill_id references skill.id.
- candidate_language.candidate_profile_id references candidate_profile.id.
- candidate_language.language_id references language.id.
- Master records must not be physically deleted while referenced by candidate records.
- Foreign keys use ON UPDATE RESTRICT and ON DELETE RESTRICT unless an explicitly documented exception is approved.
- Soft-deleted assignments must be excluded from default profile queries.

### 15.5 Final Validation Decisions

- Fixed proficiency values are maintained through reference data.
- Duplicate active candidate-skill and candidate-language assignments are prohibited.
- Skill experience cannot be negative.
- At least one language capability must be selected.
- Candidate language records and UI translation records share the language master but serve different purposes.


## 16. Column Validation – Projects and Resume Management

### 16.1 Candidate Project Validation

**Table: candidate_project**

| Column | Validation decision |
|---|---|
| id | BIGINT primary key; generated identity value. |
| candidate_profile_id | NOT NULL foreign key referencing candidate_profile(id). |
| project_title | NOT NULL VARCHAR(200). |
| project_description | Nullable VARCHAR(3000); UTF-8 text. |
| language_id | Nullable BIGINT foreign key referencing language(id). |
| role | Nullable VARCHAR(150); describes the candidate's role. |
| outcome | Nullable VARCHAR(1000); describes the project's result or impact. |
| project_url | Nullable VARCHAR(2048). |
| repository_url | Nullable VARCHAR(2048). |
| start_date | Nullable DATE. |
| end_date | Nullable DATE. |
| created_at | NOT NULL TIMESTAMPTZ. |
| created_by | NOT NULL VARCHAR(150). |
| updated_at | NOT NULL TIMESTAMPTZ. |
| updated_by | NOT NULL VARCHAR(150). |
| deleted_at | Nullable TIMESTAMPTZ; supports soft deletion. |

**Validation rules:**

1. Every project must belong to an existing candidate profile.
2. Project title is mandatory.
3. Project descriptions are stored in UTF-8.
4. language_id references the shared language master and records the description's language when known.
5. If both dates are provided, end_date must not be earlier than start_date.
6. Project role, duration and outcome must be represented in the design.
7. A project may omit its dates if the candidate does not know or provide them.
8. Soft-deleted projects must be excluded from default queries.

**Nullable-column justification:**

- project_description: A candidate may provide a title and other project details without a description.
- language_id: The description's language may not be known or explicitly provided.
- role: A candidate may not specify their exact project role.
- outcome: A project may be ongoing or have no measurable outcome.
- project_url: A project may not have a public webpage.
- repository_url: Not every project has a source-code repository.
- start_date and end_date: Candidates may not remember or disclose exact project dates.
- deleted_at: NULL indicates an active project.

### 16.2 Candidate Resume Validation

**Table: candidate_resume**

| Column | Validation decision |
|---|---|
| id | BIGINT primary key; generated identity value. |
| candidate_profile_id | NOT NULL foreign key referencing candidate_profile(id). |
| resume_title | NOT NULL VARCHAR(200). |
| resume_template_id | Nullable BIGINT foreign key referencing resume_template(id). |
| is_default | NOT NULL BOOLEAN DEFAULT FALSE. |
| created_at | NOT NULL TIMESTAMPTZ. |
| created_by | NOT NULL VARCHAR(150). |
| updated_at | NOT NULL TIMESTAMPTZ. |
| updated_by | NOT NULL VARCHAR(150). |
| deleted_at | Nullable TIMESTAMPTZ; supports soft deletion. |

**Validation rules:**

1. Every resume must belong to an existing candidate profile.
2. A resume title is mandatory.
3. resume_template_id references resume_template(id).
4. A resume may exist without a template when it was uploaded or created independently.
5. is_default must be FALSE by default.
6. Only one active resume per candidate may be marked as the default.
7. A partial unique index must enforce uniqueness on candidate_profile_id where is_default = TRUE and deleted_at IS NULL.
8. Deleting a resume must not silently delete its historical version records.

**Nullable-column justification:**

- resume_template_id: A resume may be uploaded without using a platform-provided template.
- deleted_at: NULL indicates an active resume.

### 16.3 Candidate Resume Version Validation

**Table: candidate_resume_version**

| Column | Validation decision |
|---|---|
| id | BIGINT primary key; generated identity value. |
| candidate_resume_id | NOT NULL foreign key referencing candidate_resume(id). |
| version_number | NOT NULL INTEGER; must be greater than zero. |
| file_name | NOT NULL VARCHAR(255). |
| file_storage_key | NOT NULL VARCHAR(500); identifies the stored file. |
| file_format | NOT NULL; references a RESUME_FILE_FORMAT lookup code. |
| file_size_bytes | Nullable BIGINT; must be greater than zero when provided. |
| file_checksum | Nullable VARCHAR(128). |
| language_id | Nullable BIGINT foreign key referencing language(id). |
| uploaded_at | NOT NULL TIMESTAMPTZ. |
| created_at | NOT NULL TIMESTAMPTZ. |
| created_by | NOT NULL VARCHAR(150). |
| updated_at | NOT NULL TIMESTAMPTZ. |
| updated_by | NOT NULL VARCHAR(150). |

**Validation rules:**

1. Every version must belong to an existing resume.
2. Version numbers must be positive integers.
3. Version numbers must be unique within a resume.
4. A unique constraint must enforce (candidate_resume_id, version_number).
5. File storage keys must be unique.
6. File size must be positive when provided.
7. File format must use a controlled lookup value rather than unrestricted text.
8. A new upload creates a new version instead of overwriting an existing version.
9. Historical versions must be protected from modification by application users.
10. The actual file must be stored in object storage or another file-storage service, not directly inside the database.
11. The database stores the file's metadata and storage reference.

**Reference data:**

Create a reference category named RESUME_FILE_FORMAT.

Suggested codes:
- PDF
- DOC
- DOCX
- RTF
- TXT

**Nullable-column justification:**

- file_size_bytes: File size metadata may not be available during initial record creation.
- file_checksum: A checksum may not be generated by every upload workflow.
- language_id: The resume language may not be identified or supplied by the candidate.

### 16.4 Resume Template Validation

**Table: resume_template**

| Column | Validation decision |
|---|---|
| id | BIGINT primary key; generated identity value. |
| template_code | NOT NULL VARCHAR(50); unique. |
| template_name | NOT NULL VARCHAR(150). |
| template_description | Nullable VARCHAR(500). |
| is_active | NOT NULL BOOLEAN DEFAULT TRUE. |
| created_at | NOT NULL TIMESTAMPTZ. |
| created_by | NOT NULL VARCHAR(150). |
| updated_at | NOT NULL TIMESTAMPTZ. |
| updated_by | NOT NULL VARCHAR(150). |

**Validation rules:**

1. Every template must have a unique template_code.
2. Template name is mandatory.
3. New templates are active by default.
4. Inactive templates cannot be selected for new resume creation.
5. Existing resumes may continue referencing an inactive template.
6. Templates referenced by resumes must not be physically deleted.

**Nullable-column justification:**

- template_description: A template may not require a detailed description.

### 16.5 Resume Storage and Versioning Decisions

1. Resume files are stored outside PostgreSQL in object storage.
2. file_storage_key identifies the stored object.
3. PostgreSQL stores file metadata and relationships.
4. Every upload creates a new candidate_resume_version record.
5. Previous versions are retained according to the candidate-data retention policy.
6. Application users cannot modify or delete historical version records.
7. File access must be controlled through the application or authorised, time-limited download links.
8. Resume files must be protected at rest and during transmission.
9. Deletion requests must trigger the appropriate database and object-storage retention or erasure process.

### 16.6 Foreign Key and Deletion Rules

- candidate_project.candidate_profile_id references candidate_profile.id.
- candidate_project.language_id references language.id.
- candidate_resume.candidate_profile_id references candidate_profile.id.
- candidate_resume.resume_template_id references resume_template.id.
- candidate_resume_version.candidate_resume_id references candidate_resume.id.
- candidate_resume_version.language_id references language.id.

Foreign keys use ON UPDATE RESTRICT and ON DELETE RESTRICT unless a documented exception is approved.

Soft-deleted projects and resumes are excluded from normal application queries. Resume versions are treated as historical records and are protected against accidental deletion.

### 16.7 Final Validation Decisions

- Project role, duration and outcome are represented.
- Project date ranges are validated.
- Project descriptions can record their language.
- Resume template references use resume_template_id.
- Only one active default resume is allowed per candidate.
- Resume versions have unique, positive version numbers.
- Resume files are stored outside PostgreSQL.
- File formats are maintained through reference data.
- Historical resume versions are protected from application-level modification and deletion.


## 17. Column Validation – Assessments and Course Enrolments

### 17.1 Candidate Assessment Validation

**Table: candidate_assessment**

| Column | Validation decision |
|---|---|
| id | BIGINT primary key; generated identity value. |
| candidate_profile_id | NOT NULL foreign key referencing candidate_profile(id). |
| assessment_name | NOT NULL VARCHAR(200). |
| assessment_type_code_id | Nullable BIGINT foreign key referencing reference_code(id). |
| score | Nullable NUMERIC(7,2); must be non-negative. |
| max_score | Nullable NUMERIC(7,2); must be greater than zero when provided. |
| result_status_code_id | NOT NULL BIGINT foreign key referencing reference_code(id). |
| completed_at | Nullable TIMESTAMPTZ. |
| created_at | NOT NULL TIMESTAMPTZ. |
| created_by | NOT NULL VARCHAR(150). |
| updated_at | NOT NULL TIMESTAMPTZ. |
| updated_by | NOT NULL VARCHAR(150). |
| deleted_at | Nullable TIMESTAMPTZ; supports soft deletion. |

**Validation rules:**

1. Every assessment must belong to an existing candidate profile.
2. Assessment name is mandatory.
3. Assessment type must reference a valid ASSESSMENT_TYPE reference code when provided.
4. Result status must reference a valid ASSESSMENT_RESULT_STATUS reference code.
5. Score cannot be negative.
6. Maximum score must be greater than zero when provided.
7. If both score and maximum score are available, score must not exceed maximum score.
8. An assessment may have no score when it is pass/fail-based or when scoring information is unavailable.
9. completed_at records the completion timestamp when known.
10. Assessment records must follow the candidate-data retention policy.

**Reference data:**

Create a reference category named ASSESSMENT_TYPE.

Suggested codes:
- TECHNICAL
- APTITUDE
- COMMUNICATION
- COGNITIVE
- PERSONALITY
- CERTIFICATION
- OTHER

Create a reference category named ASSESSMENT_RESULT_STATUS.

Suggested codes:
- NOT_STARTED
- IN_PROGRESS
- COMPLETED
- PASSED
- FAILED
- CANCELLED

**Nullable-column justification:**

- assessment_type_code_id: The assessment category may not be known or supplied.
- score: Some assessments use pass/fail results instead of numerical scores.
- max_score: Some assessment providers do not disclose a maximum score or use a non-numerical scoring system.
- completed_at: An assessment may still be in progress, or the exact completion timestamp may be unavailable.
- deleted_at: NULL indicates an active assessment record.

### 17.2 Candidate Course Enrolment Validation

**Table: candidate_course_enrolment**

| Column | Validation decision |
|---|---|
| id | BIGINT primary key; generated identity value. |
| candidate_profile_id | NOT NULL foreign key referencing candidate_profile(id). |
| course_name | NOT NULL VARCHAR(200). |
| provider_name | Nullable VARCHAR(200). |
| enrolment_status_code_id | NOT NULL BIGINT foreign key referencing reference_code(id). |
| enrolled_at | Nullable DATE. |
| completed_at | Nullable DATE. |
| certificate_url | Nullable VARCHAR(2048). |
| created_at | NOT NULL TIMESTAMPTZ. |
| created_by | NOT NULL VARCHAR(150). |
| updated_at | NOT NULL TIMESTAMPTZ. |
| updated_by | NOT NULL VARCHAR(150). |
| deleted_at | Nullable TIMESTAMPTZ; supports soft deletion. |

**Validation rules:**

1. Every course enrolment must belong to an existing candidate profile.
2. Course name is mandatory.
3. Provider name may be omitted when the course provider is unknown or not applicable.
4. Enrolment status must reference a valid COURSE_ENROLMENT_STATUS reference code.
5. If both enrolled_at and completed_at are provided, completed_at must not be earlier than enrolled_at.
6. A course may be recorded without an enrolment date if the candidate does not know or provide it.
7. A certificate URL may be provided when a certificate is available.
8. Course enrolment records must follow the candidate-data retention policy.

**Reference data:**

Create a reference category named COURSE_ENROLMENT_STATUS.

Suggested codes:
- ENROLLED
- IN_PROGRESS
- COMPLETED
- ON_HOLD
- DROPPED
- CANCELLED

**Nullable-column justification:**

- provider_name: The course provider may be unknown or not applicable.
- enrolled_at: The candidate may not remember or provide the exact enrolment date.
- completed_at: The course may still be in progress or the completion date may be unavailable.
- certificate_url: Not every course provides a certificate, and the candidate may not upload one.
- deleted_at: NULL indicates an active course enrolment record.

### 17.3 Foreign Key and Deletion Rules

- candidate_assessment.candidate_profile_id references candidate_profile.id.
- candidate_assessment.assessment_type_code_id references reference_code.id.
- candidate_assessment.result_status_code_id references reference_code.id.
- candidate_course_enrolment.candidate_profile_id references candidate_profile.id.
- candidate_course_enrolment.enrolment_status_code_id references reference_code.id.

All foreign keys use ON UPDATE RESTRICT and ON DELETE RESTRICT unless an explicitly documented exception is approved.

Soft-deleted records must be excluded from default application queries. Candidate assessment and course records must follow the defined retention and erasure policy.

### 17.4 Final Validation Decisions

- Assessment types, assessment results and course statuses use lookup tables.
- Assessment scores cannot be negative.
- Maximum scores must be positive when supplied.
- Scores cannot exceed their supplied maximum score.
- Assessment completion timestamps remain optional.
- Course completion dates cannot precede enrolment dates.
- Certificate URLs remain optional.
- Both entities include the required audit fields and soft-deletion support.


## 18. Column Validation – Profile Completion, View History and Candidate Activity

### 18.1 Profile Completion Validation

**Table: profile_completion**

| Column | Validation decision |
|---|---|
| id | BIGINT primary key; generated identity value. |
| candidate_profile_id | NOT NULL foreign key referencing candidate_profile(id). |
| completion_percentage | NOT NULL NUMERIC(5,2); must be between 0 and 100. |
| scoring_version | NOT NULL VARCHAR(30); identifies the scoring formula version. |
| calculated_at | NOT NULL TIMESTAMPTZ; records when the score was calculated. |
| created_at | NOT NULL TIMESTAMPTZ. |
| created_by | NOT NULL VARCHAR(150). |
| updated_at | NOT NULL TIMESTAMPTZ. |
| updated_by | NOT NULL VARCHAR(150). |

**Validation rules:**

1. Every completion record must belong to an existing candidate profile.
2. Completion percentage must be between 0 and 100, inclusive.
3. The percentage must be stored using fixed precision.
4. scoring_version is mandatory so that historical scores can be interpreted using the formula that produced them.
5. calculated_at records the actual calculation timestamp.
6. Every recalculation creates a new record instead of overwriting the previous snapshot.
7. Multiple completion records are permitted for the same candidate.
8. Historical completion records are append-only.
9. Application users cannot update or delete historical completion records.
10. The scoring process must use a consistent, documented formula for each scoring version.

**Nullable-column justification:**

There are no nullable business columns in this table. All records must identify the candidate, percentage, scoring version and calculation timestamp.

**Lifecycle decision:**

- Profile completion records are append-only historical snapshots.
- No deleted_at column is included because historical snapshots must not be soft-deleted through ordinary application operations.
- Retention and erasure requests must follow the candidate-data retention policy.
- created_at and updated_at are initially populated with the same timestamp.
- updated_at and updated_by are retained to satisfy the common audit-field requirement, but application users cannot modify these records.

### 18.2 Profile View History Validation

**Table: profile_view_history**

| Column | Validation decision |
|---|---|
| id | BIGINT primary key; generated identity value. |
| candidate_profile_id | NOT NULL foreign key referencing candidate_profile(id). |
| viewer_user_id | NOT NULL foreign key referencing the future Administration.user(id). |
| viewed_at | NOT NULL TIMESTAMPTZ; stored in UTC. |
| view_source | Nullable foreign key to a PROFILE_VIEW_SOURCE reference code. |
| created_at | NOT NULL TIMESTAMPTZ. |
| created_by | NOT NULL VARCHAR(150). |
| updated_at | NOT NULL TIMESTAMPTZ. |
| updated_by | NOT NULL VARCHAR(150). |

**Validation rules:**

1. Every view record must identify the candidate whose profile was viewed.
2. Every view record must identify the user who viewed the profile.
3. viewer_user_id must reference an existing user in Administration.
4. viewed_at is mandatory and records when the view occurred.
5. view_source must reference a valid PROFILE_VIEW_SOURCE code when supplied.
6. Every valid profile view creates a separate history record.
7. Repeated views by the same user must be recorded separately.
8. Historical view records are append-only.
9. Application users cannot update or delete historical view records.
10. Profile visibility and blocking restrictions must be checked before allowing a profile view.
11. View records must follow the applicable retention policy.

**Reference data:**

Create a reference category named PROFILE_VIEW_SOURCE.

Suggested codes:
- SEARCH_RESULTS
- SHORTLIST
- APPLICATION
- SOURCING
- DIRECT_ACCESS
- OTHER

**Nullable-column justification:**

- view_source: The source of a profile view may not be available in every access workflow.

**Lifecycle decision:**

- Profile view history is append-only.
- No deleted_at column is included.
- created_at and updated_at are initially populated with the same timestamp.
- Application users cannot modify or delete historical view records.
- Retention and deletion requests are handled through the defined candidate-data retention process.

### 18.3 Candidate Activity Log Validation

**Table: candidate_activity_log**

| Column | Validation decision |
|---|---|
| id | BIGINT primary key; generated identity value. |
| candidate_profile_id | NOT NULL foreign key referencing candidate_profile(id). |
| actor_user_id | Nullable BIGINT foreign key referencing the future Administration.user(id). |
| activity_type_code_id | NOT NULL BIGINT foreign key referencing reference_code(id). |
| activity_description | Nullable VARCHAR(1000); UTF-8 text. |
| activity_timestamp | NOT NULL TIMESTAMPTZ; stored in UTC. |
| created_at | NOT NULL TIMESTAMPTZ. |
| created_by | NOT NULL VARCHAR(150). |
| updated_at | NOT NULL TIMESTAMPTZ. |
| updated_by | NOT NULL VARCHAR(150). |

**Validation rules:**

1. Every activity record must identify the candidate whose activity is being recorded.
2. actor_user_id references the user who performed the activity when identifiable.
3. System-generated activities may have a NULL actor_user_id.
4. activity_type_code_id must reference a valid CANDIDATE_ACTIVITY_TYPE code.
5. activity_timestamp is mandatory.
6. Activity records are append-only.
7. Application users cannot update or delete activity records.
8. Activity descriptions must not contain passwords, authentication tokens or unnecessary sensitive personal information.
9. Candidate activity records must not replace the Administration security audit trail.
10. Activity records must follow the candidate-data retention policy.

**Reference data:**

Create a reference category named CANDIDATE_ACTIVITY_TYPE.

Suggested codes:
- LOGIN
- PROFILE_CREATED
- PROFILE_UPDATED
- EDUCATION_ADDED
- EXPERIENCE_ADDED
- SKILL_ADDED
- RESUME_UPLOADED
- RESUME_DOWNLOADED
- RESUME_UPDATED
- COURSE_ENROLLED
- ASSESSMENT_COMPLETED

**Nullable-column justification:**

- actor_user_id: Some activities are generated automatically by background processes rather than directly by an identifiable user.
- activity_description: The activity type and timestamp may be sufficient to describe an event without additional text.

**Lifecycle decision:**

- Candidate activity logs are append-only.
- No deleted_at column is included.
- created_at and updated_at are initially populated with the same timestamp.
- Application users cannot modify or delete activity records.
- Retention and deletion requests are handled through the defined candidate-data retention process.

### 18.4 Foreign Key and Deletion Rules

- profile_completion.candidate_profile_id references candidate_profile.id.
- profile_view_history.candidate_profile_id references candidate_profile.id.
- profile_view_history.viewer_user_id references Administration.user.id.
- profile_view_history.view_source references reference_code.id.
- candidate_activity_log.candidate_profile_id references candidate_profile.id.
- candidate_activity_log.actor_user_id references Administration.user.id.
- candidate_activity_log.activity_type_code_id references reference_code.id.

All foreign keys use ON UPDATE RESTRICT and ON DELETE RESTRICT unless a documented exception is approved.

Historical records must not be deleted through ordinary application operations. Candidate-data retention and erasure must be handled through a controlled process that considers legal obligations and dependent records.

### 18.5 Append-Only Enforcement

The following entities are append-only:

- profile_completion
- profile_view_history
- candidate_activity_log

Application roles must not receive UPDATE or DELETE privileges on these tables.

The required updated_at and updated_by columns are populated during insertion. Corrections must use an explicitly authorised, audited administrative procedure rather than ordinary application updates.

The Administration audit trail remains a separate entity and is responsible for recording sensitive security and administrative actions.

### 18.6 Final Validation Decisions

- Profile completion percentages are restricted to 0–100.
- Completion records preserve historical scoring versions.
- Every profile view records the candidate, viewer and timestamp.
- Profile view sources use reference data.
- Candidate activity types use reference data.
- Candidate activities can record an identifiable actor or a system-generated event.
- All three entities are append-only.
- The common audit fields are retained.
- Retention and erasure rules apply to all three entities.



