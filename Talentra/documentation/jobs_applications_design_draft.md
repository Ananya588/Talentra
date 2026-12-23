B18 – Jobs and Applications Database Design Draft
Project: Talentra – Job Search and Demand Management Platform
Milestone: B18 – Combine entities and columns into the Jobs and Applications design
Database target: PostgreSQL
Status: B18 draft updated following B19 design review decisions; earlier Jobs and Applications milestone files were not included in the supplied project ZIP.
1. Objective and scope
This document consolidates a proposed Jobs and Applications logical design into one draft. It covers the job-requirement lifecycle, candidate applications and pipeline, job questionnaires, candidate search/application history, and employer/recruiter shortlist and bookmark history.

The design is based on the workflows and mandatory/expected data domains in the official Talentra docket. Since the supplied ZIP contains Profile design files and foundation/master-data SQL only, the earlier Jobs and Applications entity, relationship, and column deliverables (B5–B15) were not available. The entities and relationships below are therefore a reasoned B18 baseline, not a claim that those earlier deliverables were previously validated.
In scope for this module
- Job requirement creation, publication, status and closure.
- Positions/vacancies associated with a requirement.
- Requirement details, employment/work type, industry and job role references.
- Questionnaire definitions and questions attached to requirements.
- Candidate applications and their status pipeline.
- Application status history.
- Candidate job-search history. Application history is derived from the application and status-history records.
- Employer/recruiter shortlist and bookmark history.
Explicit module boundaries
- Profile owns candidate identity/profile content, education, experience, skills, languages, projects and resumes. Jobs and Applications references the Profile candidate key; it does not duplicate candidate profile data.
- Administration owns users, credentials, roles and permissions. Actor/user references are integration dependencies.
- Organisation and account owns employer/client organisations, organisation locations and recruiter-to-company mapping. Jobs and Applications references the organisation key; it does not recreate organisation master data.
- Sourcing owns consultant sourcing requests and outreach workflows in a later phase. Those are not modelled as ordinary candidate applications here.
- Gig marketplace is treated as a separate subsystem for this baseline because the docket gives gig work distinct worker profiles, availability, pricing, assignment/handoff, earnings and rating rules. A future integration may link gig requests to a common reporting layer, but gig applications are not silently mixed into the standard job application pipeline.
- Notifications owns delivery and preference data. This module may emit events or references but does not store notification delivery records.
2. Standards and conventions
Standard	B18 design baseline
Database	PostgreSQL
Table naming	Singular nouns, snake_case
Primary key	id BIGINT GENERATED ... AS IDENTITY
Foreign key	Referenced table name plus _id
Timestamps	TIMESTAMPTZ, stored in UTC
Dates	DATE
Boolean	BOOLEAN NOT NULL with explicit default
Money	NUMERIC(p,s) plus companion ISO currency code; never floating point
Percentage/ratio	Fixed-precision NUMERIC with a documented range
Enumerations	Existing reference-code system, with category-aware integrity
Audit	created_at, created_by, updated_at, updated_by on business tables
Lifecycle	Soft deletion for mutable business records where appropriate; histories are append-only
Text	UTF-8; bounded VARCHAR for bounded values and justified TEXT for long descriptions
The supplied foundation SQL uses BIGINT identity identifiers and includes shared master tables such as city, country, state, skill, reference_code, and translation tables. Jobs and Applications should reuse relevant master data rather than create duplicates.
Common audit columns
Unless a table is explicitly identified as append-only, include:
Column	Type	Nullability	Purpose
created_at	TIMESTAMPTZ	NOT NULL	Creation time in UTC
created_by	VARCHAR(150)	NOT NULL	Creating actor identifier or service identity
updated_at	TIMESTAMPTZ	NOT NULL	Last update time in UTC
updated_by	VARCHAR(150)	NOT NULL	Last updating actor or service identity
deleted_at	TIMESTAMPTZ	NULL	Soft-deletion timestamp; null means active
For audit columns, created_by and updated_by are textual actor references in this draft because the Administration user table is not yet present in the supplied ZIP. At integration, use a consistent actor reference strategy and retain service/system actors.

Append-only history tables include creation metadata and do not permit application users to update or delete rows. If the project applies the docket's common audit requirement literally to every business table, update-audit columns may be retained but must remain unchanged after insert; the enforcement policy must be documented.
3. Consolidated entity list
No.	Entity	Purpose	Ownership
1	job_requirement	Main job vacancy/request and its lifecycle	Jobs and Applications
2	job_position	Number of openings and position-specific details under a requirement	Jobs and Applications
3	job_requirement_location	One or more work locations for a requirement	Jobs and Applications
4	job_requirement_skill	Skills required or preferred for a requirement	Jobs and Applications
5	job_questionnaire	Questionnaire attached to a requirement	Jobs and Applications
6	questionnaire_question	Individual questions in a questionnaire	Jobs and Applications
7	questionnaire_option	Options for single/multiple-choice questions	Jobs and Applications
8	job_application	Candidate's application to a requirement	Jobs and Applications
9	application_status_history	Append-only history of application status changes	Jobs and Applications
10	candidate_job_search_history	Candidate's recorded job searches	Jobs and Applications
11	job_shortlist_history	Employer/recruiter shortlist and removal events for candidates	Jobs and Applications
12	job_bookmark_history	Employer/recruiter bookmark and removal events for candidates	Jobs and Applications
Entity count: 12 proposed entities after the B19 review decision to remove the redundant candidate_application_history entity. Candidate application history will be derived from job_application and application_status_history.
4. Entity and column design
4.1 job_requirement
Purpose: Stores the main job requirement posted by an employer/client organisation, including description, employment details, publication state and lifecycle.
Column	Type	Nullability	Key / rule	Classification
id	BIGINT identity	NOT NULL	PK	Internal
organisation_id	BIGINT	NOT NULL	FK to Organisation module	Internal
created_by_user_id	BIGINT	NOT NULL	FK to Administration user; integration dependency	Personal
job_title	VARCHAR(200)	NOT NULL	—	Public after publication; otherwise Internal
job_description	TEXT	NOT NULL	Bounded by application validation; content language recorded if available	Public after publication; otherwise Internal
job_role_code_id	BIGINT	NULL	FK to reference_code, category JOB_ROLE	Internal
industry_code_id	BIGINT	NULL	FK to reference_code, category INDUSTRY	Internal
employment_type_code_id	BIGINT	NOT NULL	FK category EMPLOYMENT_TYPE	Public after publication
work_type_code_id	BIGINT	NOT NULL	FK category WORK_TYPE	Public after publication
experience_min_years	NUMERIC(4,1)	NULL	CHECK >= 0	Public after publication
experience_max_years	NUMERIC(4,1)	NULL	CHECK >= 0 and >= minimum when both supplied	Public after publication
salary_min_amount	NUMERIC(14,2)	NULL	CHECK >= 0; currency required when amount supplied	Public/Personal depending on visibility
salary_max_amount	NUMERIC(14,2)	NULL	CHECK >= 0 and >= minimum when both supplied	Public/Personal depending on visibility
salary_currency_code	CHAR(3)	NULL	Required when either salary amount is supplied; ISO 4217	Public/Personal
salary_disclosed	BOOLEAN	NOT NULL	DEFAULT FALSE	Public after publication
consultant_open	BOOLEAN	NOT NULL	DEFAULT FALSE; controls consultant eligibility, not candidate application	Internal
publish_status_code_id	BIGINT	NOT NULL	FK to reference code; proposed category JOB_PUBLISH_STATUS	Internal
published_at	TIMESTAMPTZ	NULL	Required when published	Internal
application_open_at	TIMESTAMPTZ	NULL	Must be <= close time if both supplied	Public after publication
application_close_at	TIMESTAMPTZ	NULL	Must be >= open time	Public after publication
timezone_name	VARCHAR(64)	NULL	IANA timezone for local display when a local schedule matters	Internal
content_language_id	BIGINT	NULL	FK to language.id when known	Internal
created_at	TIMESTAMPTZ	NOT NULL	Common audit	Internal
created_by	VARCHAR(150)	NOT NULL	Common audit	Internal
updated_at	TIMESTAMPTZ	NOT NULL	Common audit	Internal
updated_by	VARCHAR(150)	NOT NULL	Common audit	Internal
deleted_at	TIMESTAMPTZ	NULL	Soft delete; normally use lifecycle status for closure	Internal
Nullability notes: Role and industry may be unknown or not applicable for some requirements. Experience and salary may be undisclosed. Salary amounts remain NULL when not disclosed; zero and text sentinels are not used. salary_currency_code is NULL only when no salary amount is supplied. published_at is NULL before publication. application_open_at and application_close_at may be NULL when the employer has not set a bounded application window; the business default must then be stated by the application/service layer.
4.2 job_position
Purpose: Represents a position/opening line under a requirement. This allows one requirement to advertise multiple role lines or vacancy counts without duplicating the main requirement.
Column	Type	Nullability	Key / rule	Classification
id	BIGINT identity	NOT NULL	PK	Internal
job_requirement_id	BIGINT	NOT NULL	FK to job_requirement.id	Internal
position_title	VARCHAR(200)	NOT NULL	—	Public after publication
vacancy_count	INTEGER	NOT NULL	CHECK > 0	Public after publication
position_description	TEXT	NULL	Optional position-specific details	Public after publication
sort_order	INTEGER	NOT NULL	DEFAULT 1; CHECK > 0	Internal
created_at	TIMESTAMPTZ	NOT NULL	Common audit	Internal
created_by	VARCHAR(150)	NOT NULL	Common audit	Internal
updated_at	TIMESTAMPTZ	NOT NULL	Common audit	Internal
updated_by	VARCHAR(150)	NOT NULL	Common audit	Internal
deleted_at	TIMESTAMPTZ	NULL	Soft delete	Internal
A requirement may have one or more positions. If the business decides that each requirement always has exactly one position, the separate table can be reconsidered during B19; this draft retains it to support vacancy/role-line detail.
4.3 job_requirement_location
Purpose: Stores the location(s) where a requirement can be performed, including remote/hybrid/on-site location detail.
Column	Type	Nullability	Key / rule	Classification
id	BIGINT identity	NOT NULL	PK	Internal
job_requirement_id	BIGINT	NOT NULL	FK to job_requirement.id	Internal
city_id	BIGINT	NULL	FK to city.id	Public after publication
state_id	BIGINT	NULL	FK to state.id	Public after publication
country_id	BIGINT	NULL	FK to country.id	Public after publication
location_text	VARCHAR(250)	NULL	Free-text location detail where master mapping is unavailable	Public after publication
is_primary	BOOLEAN	NOT NULL	DEFAULT FALSE	Internal
created_at	TIMESTAMPTZ	NOT NULL	Common audit	Internal
created_by	VARCHAR(150)	NOT NULL	Common audit	Internal
updated_at	TIMESTAMPTZ	NOT NULL	Common audit	Internal
updated_by	VARCHAR(150)	NOT NULL	Common audit	Internal
deleted_at	TIMESTAMPTZ	NULL	Soft delete	Internal
A location row must identify at least one of city, state, country or location_text. Remote-only requirements may have no physical location row; remote eligibility is represented by the work type and clarified in the job description. Location coordinates are not included in this baseline because the docket treats geolocation as optional.
4.4 job_requirement_skill
Purpose: Associates a requirement with skills and marks each as required or preferred.
Column	Type	Nullability	Key / rule	Classification
id	BIGINT identity	NOT NULL	PK	Internal
job_requirement_id	BIGINT	NOT NULL	FK to job_requirement.id	Internal
skill_id	BIGINT	NOT NULL	FK to skill.id	Public after publication
is_required	BOOLEAN	NOT NULL	DEFAULT TRUE	Public after publication
minimum_experience_years	NUMERIC(4,1)	NULL	CHECK >= 0	Public after publication
created_at	TIMESTAMPTZ	NOT NULL	Common audit	Internal
created_by	VARCHAR(150)	NOT NULL	Common audit	Internal
updated_at	TIMESTAMPTZ	NOT NULL	Common audit	Internal
updated_by	VARCHAR(150)	NOT NULL	Common audit	Internal
deleted_at	TIMESTAMPTZ	NULL	Soft delete	Internal
Prevent duplicate active (job_requirement_id, skill_id) pairs with a partial unique index.
4.5 job_questionnaire
Purpose: Stores a questionnaire attached to a job requirement for screening or application-stage questions.
Column	Type	Nullability	Key / rule	Classification
id	BIGINT identity	NOT NULL	PK	Internal
job_requirement_id	BIGINT	NOT NULL	FK to job_requirement.id	Internal
questionnaire_title	VARCHAR(200)	NOT NULL	—	Internal
instructions	TEXT	NULL	Optional candidate-facing instructions	Public when used
is_mandatory	BOOLEAN	NOT NULL	DEFAULT FALSE	Internal
is_active	BOOLEAN	NOT NULL	DEFAULT TRUE	Internal
created_at	TIMESTAMPTZ	NOT NULL	Common audit	Internal
created_by	VARCHAR(150)	NOT NULL	Common audit	Internal
updated_at	TIMESTAMPTZ	NOT NULL	Common audit	Internal
updated_by	VARCHAR(150)	NOT NULL	Common audit	Internal
deleted_at	TIMESTAMPTZ	NULL	Soft delete	Internal
This baseline permits multiple questionnaire records over the life of a requirement, but only one active questionnaire should be attached unless a later requirement explicitly supports multiple stages.
4.6 questionnaire_question
Purpose: Stores each question in a questionnaire.
Column	Type	Nullability	Key / rule	Classification
id	BIGINT identity	NOT NULL	PK	Internal
job_questionnaire_id	BIGINT	NOT NULL	FK to job_questionnaire.id	Internal
question_text	TEXT	NOT NULL	Candidate-facing content	Public when used
question_type_code	VARCHAR(30)	NOT NULL	Proposed controlled values: TEXT, SINGLE_CHOICE, MULTIPLE_CHOICE, NUMBER, DATE, YES_NO	Internal
is_required	BOOLEAN	NOT NULL	DEFAULT FALSE	Internal
sort_order	INTEGER	NOT NULL	CHECK > 0	Internal
created_at	TIMESTAMPTZ	NOT NULL	Common audit	Internal
created_by	VARCHAR(150)	NOT NULL	Common audit	Internal
updated_at	TIMESTAMPTZ	NOT NULL	Common audit	Internal
updated_by	VARCHAR(150)	NOT NULL	Common audit	Internal
deleted_at	TIMESTAMPTZ	NULL	Soft delete	Internal
Design note: The question type is shown as a proposed controlled code, not an unrestricted free-text enumeration. Before implementation, add a reference category such as QUESTION_TYPE and enforce category-aware FK integrity. This category is an additional Master Data seed task.
4.7 questionnaire_option
Purpose: Stores selectable answer options for choice-based questions.
Column	Type	Nullability	Key / rule	Classification
id	BIGINT identity	NOT NULL	PK	Internal
questionnaire_question_id	BIGINT	NOT NULL	FK to questionnaire_question.id	Internal
option_text	VARCHAR(500)	NOT NULL	—	Public when used
sort_order	INTEGER	NOT NULL	CHECK > 0	Internal
created_at	TIMESTAMPTZ	NOT NULL	Common audit	Internal
created_by	VARCHAR(150)	NOT NULL	Common audit	Internal
updated_at	TIMESTAMPTZ	NOT NULL	Common audit	Internal
updated_by	VARCHAR(150)	NOT NULL	Common audit	Internal
deleted_at	TIMESTAMPTZ	NULL	Soft delete	Internal
Only choice-based question types should have options. Enforce this through application validation or a trigger because a simple row-level CHECK cannot inspect the parent question type.
4.8 job_application
Purpose: Records a candidate's application to a job requirement and its current pipeline status.
Column	Type	Nullability	Key / rule	Classification
id	BIGINT identity	NOT NULL	PK	Internal
job_requirement_id	BIGINT	NOT NULL	FK to job_requirement.id	Internal
candidate_profile_id	BIGINT	NOT NULL	FK to Profile candidate_profile.id	Personal
candidate_resume_id	BIGINT	NULL	FK to Profile candidate_resume.id, if a resume is submitted	Personal
application_status_code_id	BIGINT	NOT NULL	FK category APPLICATION_STATUS	Internal
applied_at	TIMESTAMPTZ	NOT NULL	Defaults to transaction timestamp	Personal
cover_letter	TEXT	NULL	Candidate-provided content	Personal
withdrawn_at	TIMESTAMPTZ	NULL	Set when candidate withdraws	Personal
source_code_id	BIGINT	NULL	Proposed FK category APPLICATION_SOURCE	Internal
created_at	TIMESTAMPTZ	NOT NULL	Common audit	Internal
created_by	VARCHAR(150)	NOT NULL	Common audit	Internal
updated_at	TIMESTAMPTZ	NOT NULL	Common audit	Internal
updated_by	VARCHAR(150)	NOT NULL	Common audit	Internal
deleted_at	TIMESTAMPTZ	NULL	Soft deletion only for permitted privacy/lifecycle cases; do not erase required history	Internal
The same candidate should not have more than one active application to the same requirement. Enforce with a partial unique index on (job_requirement_id, candidate_profile_id) where deleted_at IS NULL. A withdrawn application remains a historical application; whether re-application is allowed should be a business rule. If re-application is allowed, use an explicit application cycle/revision model rather than deleting the old row.

candidate_resume_id is nullable because a candidate may apply without attaching a resume where the workflow permits it. If the platform requires a resume for every application, change it to NOT NULL in B19 with that requirement documented.
4.9 application_status_history
Purpose: Records every status transition for an application. This table is append-only.
Column	Type	Nullability	Key / rule	Classification
id	BIGINT identity	NOT NULL	PK	Internal
job_application_id	BIGINT	NOT NULL	FK to job_application.id	Internal
application_status_code_id	BIGINT	NOT NULL	FK category APPLICATION_STATUS	Internal
changed_at	TIMESTAMPTZ	NOT NULL	UTC timestamp	Internal
changed_by_user_id	BIGINT	NULL	FK to Administration user; NULL for system actor only if actor identity is separately recorded	Personal
changed_by_actor	VARCHAR(150)	NOT NULL	User/service actor label	Internal
change_reason	VARCHAR(1000)	NULL	Optional reason; may contain personal data, restrict access	Personal
created_at	TIMESTAMPTZ	NOT NULL	Insert timestamp	Internal
created_by	VARCHAR(150)	NOT NULL	Insert actor	Internal
The initial status is recorded as the first history row in the same transaction as application creation. Every subsequent status change updates job_application.application_status_code_id and inserts a history row atomically. Application users must not update or delete history rows.
4.10 candidate_job_search_history
Purpose: Stores candidate job-search events for history and product analytics. This is an expected-domain entity in the docket.
Column	Type	Nullability	Key / rule	Classification
id	BIGINT identity	NOT NULL	PK	Internal
candidate_profile_id	BIGINT	NOT NULL	FK to Profile candidate_profile.id	Personal
search_text	VARCHAR(500)	NULL	Search terms; may contain personal data	Personal
job_role_code_id	BIGINT	NULL	FK category JOB_ROLE	Personal
city_id	BIGINT	NULL	FK to city.id	Personal
work_type_code_id	BIGINT	NULL	FK category WORK_TYPE	Personal
searched_at	TIMESTAMPTZ	NOT NULL	UTC	Personal
result_count	INTEGER	NULL	CHECK >= 0	Internal
created_at	TIMESTAMPTZ	NOT NULL	Insert timestamp	Internal
created_by	VARCHAR(150)	NOT NULL	Insert actor/service	Internal
Search history is append-only for the application. Access and retention must follow candidate privacy settings and the platform retention policy. Do not store IP address or device fingerprint here unless separately justified in the security design.
4.11 job_shortlist_history
Purpose: Records when an employer/recruiter shortlists or removes a candidate for a requirement. This is an expected-domain history record and is owned by Jobs and Applications, not Profile.
Column	Type	Nullability	Key / rule	Classification
id	BIGINT identity	NOT NULL	PK	Internal
job_requirement_id	BIGINT	NOT NULL	FK to job_requirement.id	Internal
candidate_profile_id	BIGINT	NOT NULL	FK to Profile candidate_profile.id	Personal
actor_user_id	BIGINT	NOT NULL	FK to Administration user	Personal
action_code	VARCHAR(20)	NOT NULL	Proposed controlled values SHORTLISTED, REMOVED	Internal
action_at	TIMESTAMPTZ	NOT NULL	UTC	Internal
reason	VARCHAR(500)	NULL	Optional reason	Personal
created_at	TIMESTAMPTZ	NOT NULL	Insert timestamp	Internal
created_by	VARCHAR(150)	NOT NULL	Insert actor	Internal
This history is append-only. Current shortlist state is derived from the latest event per (job_requirement_id, candidate_profile_id). Access must be restricted to authorised users of the owning organisation and must respect candidate blocking rules. If shortlist state needs high-volume current-state queries, a separate current-state table may be proposed in a later optimisation, with history remaining authoritative.
4.12 job_bookmark_history
Purpose: Records when an employer/recruiter bookmarks or removes a candidate for later review. This is distinct from a shortlist decision.
Column	Type	Nullability	Key / rule	Classification
id	BIGINT identity	NOT NULL	PK	Internal
organisation_id	BIGINT	NOT NULL	FK to Organisation module	Internal
candidate_profile_id	BIGINT	NOT NULL	FK to Profile candidate_profile.id	Personal
actor_user_id	BIGINT	NOT NULL	FK to Administration user	Personal
action_code	VARCHAR(20)	NOT NULL	Proposed controlled values BOOKMARKED, REMOVED	Internal
action_at	TIMESTAMPTZ	NOT NULL	UTC	Internal
reason	VARCHAR(500)	NULL	Optional reason	Personal
created_at	TIMESTAMPTZ	NOT NULL	Insert timestamp	Internal
created_by	VARCHAR(150)	NOT NULL	Insert actor	Internal
Current bookmark state is derived from the latest event per (organisation_id, candidate_profile_id). This organisation-level scope avoids duplicate bookmarks for multiple users in the same organisation; confirm during B19 whether the desired scope is per user or per organisation. History is append-only.
5. Relationships and cardinality
Parent	Child	Cardinality	Relationship
Organisation	job_requirement	1:N	One organisation may create many requirements
Administration user	job_requirement	1:N	One user may create many requirements
job_requirement	job_position	1:N	One requirement may contain multiple position lines
job_requirement	job_requirement_location	1:N	A requirement may have multiple locations
job_requirement	job_requirement_skill	1:N	A requirement may specify multiple skills
Skill master	job_requirement_skill	1:N	A skill may be used by many requirements
job_requirement	job_questionnaire	1:N	A requirement may have questionnaire versions/stages
job_questionnaire	questionnaire_question	1:N	A questionnaire contains ordered questions
questionnaire_question	questionnaire_option	1:N	Choice questions may have multiple options
job_requirement	job_application	1:N	A requirement receives many applications
Profile candidate_profile	job_application	1:N	A candidate may apply to many requirements
Profile candidate_resume	job_application	1:N	A resume may be referenced by multiple applications, if allowed
job_application	application_status_history	1:N	Each application has status history
Profile candidate_profile	candidate_job_search_history	1:N	A candidate may perform many searches
job_requirement	job_shortlist_history	1:N	A requirement may have shortlist events
Profile candidate_profile	job_shortlist_history	1:N	A candidate may be shortlisted for multiple requirements
Organisation	job_bookmark_history	1:N	An organisation may create many bookmark events
Profile candidate_profile	job_bookmark_history	1:N	A candidate may be bookmarked by multiple organisations
Relationship diagram (logical)
```mermaid
erDiagram
    ORGANISATION ||--o{ JOB_REQUIREMENT : owns
    ADMIN_USER ||--o{ JOB_REQUIREMENT : creates
    JOB_REQUIREMENT ||--o{ JOB_POSITION : has
    JOB_REQUIREMENT ||--o{ JOB_REQUIREMENT_LOCATION : has
    JOB_REQUIREMENT ||--o{ JOB_REQUIREMENT_SKILL : requires
    SKILL ||--o{ JOB_REQUIREMENT_SKILL : referenced_by
    JOB_REQUIREMENT ||--o{ JOB_QUESTIONNAIRE : has
    JOB_QUESTIONNAIRE ||--o{ QUESTIONNAIRE_QUESTION : contains
    QUESTIONNAIRE_QUESTION ||--o{ QUESTIONNAIRE_OPTION : offers
    JOB_REQUIREMENT ||--o{ JOB_APPLICATION : receives
    CANDIDATE_PROFILE ||--o{ JOB_APPLICATION : submits
    CANDIDATE_RESUME ||--o{ JOB_APPLICATION : attached_to
    JOB_APPLICATION ||--o{ APPLICATION_STATUS_HISTORY : records
    CANDIDATE_PROFILE ||--o{ CANDIDATE_JOB_SEARCH_HISTORY : searches
    JOB_REQUIREMENT ||--o{ JOB_SHORTLIST_HISTORY : has
    CANDIDATE_PROFILE ||--o{ JOB_SHORTLIST_HISTORY : shortlisted
    ORGANISATION ||--o{ JOB_BOOKMARK_HISTORY : creates
    CANDIDATE_PROFILE ||--o{ JOB_BOOKMARK_HISTORY : bookmarked
```
The diagram uses logical external entities ORGANISATION, ADMIN_USER, CANDIDATE_PROFILE, CANDIDATE_RESUME, and SKILL. These are not all created by this module.
6. Proposed reference-code categories
The existing database has a reference_code / translation-based lookup design. The following categories are required or proposed for Jobs and Applications. Codes must be seeded before physical implementation.
Category	Example codes	Purpose	Status
EMPLOYMENT_TYPE	Existing master category	Employment type	Already present in supplied seed script
WORK_TYPE	Existing master category	On-site, hybrid, remote, as defined by project	Already present in supplied seed script
INDUSTRY	Existing master category	Industry classification	Already present in supplied seed script
JOB_ROLE	Existing master category	Job role classification	Already present in supplied seed script
JOB_PUBLISH_STATUS	DRAFT, PUBLISHED, PAUSED, CLOSED, CANCELLED	Requirement publication lifecycle	New seed task
APPLICATION_STATUS	APPLIED, SHORTLISTED, INTERVIEW, OFFERED, JOINED, REJECTED, WITHDRAWN	Application pipeline	New seed task
APPLICATION_SOURCE	DIRECT, JOB_ALERT, REFERRAL, SOURCED, OTHER	Application origin	New seed task
QUESTION_TYPE	TEXT, SINGLE_CHOICE, MULTIPLE_CHOICE, NUMBER, DATE, YES_NO	Questionnaire question type	New seed task
APPLICATION_EVENT_TYPE	SUBMITTED, WITHDRAWN, STATUS_VIEWED	Candidate application event	New seed task if table retained
SHORTLIST_ACTION	SHORTLISTED, REMOVED	Shortlist event action	New seed task
BOOKMARK_ACTION	BOOKMARKED, REMOVED	Bookmark event action	New seed task
The example application statuses reflect the docket's stated pipeline (applied, shortlisted, interviewed, offered, joined, rejected). WITHDRAWN is added because candidate withdrawal is a common lifecycle action and is represented in this draft. Status transitions must be explicitly validated in B19 and later enforced in implementation.

Important: The existing reference_code design must enforce category-aware references. A foreign key to reference_code.id alone does not prove that a referenced code belongs to the intended category. Use a composite unique key/FK or an equivalent database-enforced mechanism during B20–B23.
7. Business rules and integrity requirements for B19 / later key work
1. Every requirement belongs to exactly one organisation.
2. A requirement must not be visible to candidates until its publication status is PUBLISHED and its application window is open.
3. A requirement cannot accept applications after its closing time or after it is closed, paused or cancelled.
4. application_close_at must be later than or equal to application_open_at when both are supplied.
5. Minimum experience and salary values cannot be negative; maximum values cannot be lower than minimum values.
6. Money values use fixed-precision decimals and require a currency code whenever an amount is present.
7. Vacancy count and sort order must be positive integers.
8. A requirement-skill pair must not be duplicated while active.
9. A candidate cannot have duplicate active applications to the same requirement.
10. Application creation and initial status-history insertion must occur in one transaction.
11. Every status change must update the current status and append a history row in one transaction.
12. Status history, search history, shortlist history and bookmark history are append-only.
13. A questionnaire question's options are valid only for choice-based question types.
14. A mandatory questionnaire must be completed before application submission if the requirement is configured to require it.
15. Shortlist/bookmark access must be restricted to authorised organisation users and must respect candidate blocking rules.
16. Recruiters may only see and act on requirements assigned to their own company. The assignment/mapping is owned by the Organisation/Administration integration, not duplicated here.
17. Consultant actions must be limited to requirements where consultant_open = TRUE; consultant sourcing request/decision records belong to the Sourcing module.
18. A candidate may block employers, recruiters or consultants; a blocked party must not see that candidate. Blocking data is owned by shared/Administration design, and access enforcement must apply to queries and database/access layer.
19. Soft deletion must not cascade-delete application or history records.
20. A job requirement must not be hard-deleted once it has applications or history; use status closure/soft deletion and preserve referential integrity.
8. Nullability and unknown-value policy
- Nullable fields have a documented reason in their entity section.
- Unknown or undisclosed salary is represented by NULL, not zero, NA or an empty string.
- A missing location is distinct from a remote work arrangement; remote is represented by work type.
- Optional questionnaire instructions, question options, cover letter, resume attachment and change reasons may be NULL because the workflow may not require them.
- Optional role/industry references may be NULL when not yet classified.
- For nullable date windows, NULL means the boundary has not been specified; it must not be interpreted as a fabricated date.
- If a field needs to distinguish “unknown” from “not applicable”, add an explicit status/reason field or reference code rather than overloading NULL.
9. Data classification and privacy
Class	Examples in this module	Required handling
Public	Published job title, public description, published work type/location and disclosed salary	Public read access only after publication and subject to moderation
Internal	Draft requirements, recruiter notes, internal status, unpublished questionnaire configuration	Restrict to authorised organisation users and staff
Personal	Candidate application, cover letter, search history, shortlist/bookmark references, actor identity	Role-based access, audit access, purpose limitation and retention
Sensitive	No raw national ID, credential, bank or payment data should be stored in this module	Keep sensitive identity/payment data in the owning module/system; reference tokens only where needed
Candidate application and search data must be protected as Personal data. Candidate blocking and privacy preferences must be applied consistently to search results, profile views, shortlists, bookmarks and application workflows.
10. Audit, deletion and retention
- Mutable business tables use soft deletion where appropriate and are excluded from normal active queries.
- Application status, search, shortlist and bookmark histories are append-only.
- Sensitive actions (publishing/closing a requirement, changing application status, viewing or shortlisting a candidate, exporting candidate information) must be auditable.
- Application users must not update/delete append-only history rows.
- Retention and deletion-on-request/inactivity rules must be defined per entity with the privacy/security design. This draft does not invent statutory retention durations.
- Candidate deletion requests must be coordinated with Profile, Administration, Organisation and audit-retention policies. Do not cascade-delete records required to demonstrate hiring decisions or security events; apply the approved anonymisation/retention policy.
11. Integration assumptions and open decisions
Because the supplied ZIP does not include the Administration or Organisation modules, the following are explicit integration assumptions, not confirmed physical schemas:
Dependency	Assumption for this draft	Required integration confirmation
Organisation	organisation.id BIGINT exists	Confirm exact table/key name and organisation status rules
Administration user	user.id BIGINT exists	Confirm exact table/key name and actor identity strategy
Profile	candidate_profile.id BIGINT and candidate_resume.id BIGINT exist	Align exact names/types and candidate visibility rules
Master data	skill, city, state, country, language, reference_code use BIGINT identifiers	Confirm exact FK targets from shared schema
Recruiter mapping	Organisation/Administration owns recruiter-to-company assignment	Define enforcement for recruiter access to own-company requirements
Blocking	Shared/Administration layer owns block relationships	Define query and access-layer enforcement
Consultant openness	consultant_open flag controls eligibility	Sourcing module must enforce consultant access and record decisions
Gig model	Separate Gig marketplace subsystem	Define cross-module reporting keys if required
Open decisions to validate in B19
1. Whether one requirement may contain multiple job_position rows or should hold one vacancy count directly.
2. Whether multiple questionnaires/stages per requirement are required.
3. Whether a resume is mandatory for every application.
4. Whether candidates may reapply after withdrawing or being rejected, and how reapplication cycles are represented.
5. Whether shortlist state is requirement-specific (as drafted) and bookmark state is organisation-specific (as drafted) or user-specific.
6. Whether job location needs coordinates or only city/state/country references.
7. Whether salary ranges are mandatory for any job category and how confidential salary visibility is handled.
8. Exact permitted application status transitions and who may perform each transition.
9. Questionnaire response and answer entities are a B19 addition: candidate_questionnaire_response and candidate_questionnaire_answer.
12. Docket coverage check (B18 draft)
Docket domain / requirement	B18 coverage	Status at B18
Job requirement lifecycle, posting, status, positions, requirements, publish state, consultant openness	job_requirement, job_position	Covered in draft
Applications and pipeline	job_application, application_status_history	Covered in draft
Questionnaire creation attached to job requirements	job_questionnaire, questionnaire_question, questionnaire_option	Covered in draft
Candidate job search and application history (expected)	candidate_job_search_history; application history derived from job_application and application_status_history	Covered without a duplicate history table
Shortlist and bookmark history (expected)	job_shortlist_history, job_bookmark_history	Covered in draft
Master data references	Existing master tables and reference-code categories	Partially covered; new codes must be seeded
Candidate profile integration	References Profile candidate and resume keys	Assumed pending integration
Organisation and recruiter access	Organisation/user references and access rules	Assumed pending integration
Consultant sourcing	consultant_open integration flag only	Sourcing records deferred to Sourcing module
Gig requests/applications/assignments	Separate subsystem decision	Deferred to Gig marketplace module
Audit and lifecycle	Common audit fields and append-only histories	Logical policy drafted; enforcement pending
Privacy, blocking and retention	Access rules and integration assumptions	Policy drafted; enforcement pending
13. B18 completion boundary
This document is the B18 Jobs and Applications design draft. It combines a proposed entity set, column definitions, logical relationships, business rules, reference-code needs, data classification and integration assumptions into one document.

It does not mean that:
- the Jobs and Applications tables have been created in PostgreSQL;
- foreign keys, indexes, checks or triggers have been implemented;
- new reference codes have been seeded;
- access control, blocking or retention enforcement has been tested;
- the design has passed B19 validation.
Those tasks belong to later validation and implementation milestones. B19 must review this draft, resolve the open decisions, and record accepted changes before the design is treated as validated.

B18 deliverable status: DRAFT PREPARED — READY FOR B19 VALIDATION.