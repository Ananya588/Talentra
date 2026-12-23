B20 – Profile Keys and Constraints
Project: Talentra – Job Search and Demand Management Platform
Phase: Phase 1 – Foundation
Backlog: B20 – Add Keys and Constraints to Profile
Database engine: PostgreSQL
Source baseline: B17 – Validated Profile Design
Status: B20 physical key-and-constraint specification prepared; deployment is pending Profile table DDL and Administration integration.
1. Objective
B20 converts the key and integrity decisions recorded in B17 into an implementation specification for the 15 Profile-owned entities. It defines primary keys, foreign keys, unique rules, check constraints, indexes, referential actions, and append-only protections.

B20 does not claim that Profile tables or constraints have already been created in PostgreSQL. The supplied project SQL currently creates foundation and master-data tables only. Profile table DDL must be created before an additive constraints-only script can be executed.
2. Profile entities in scope
1. candidate_profile
2. candidate_contact
3. candidate_education
4. candidate_experience
5. candidate_skill
6. candidate_language
7. candidate_project
8. candidate_resume
9. candidate_resume_version
10. resume_template
11. candidate_assessment
12. candidate_course_enrolment
13. profile_completion
14. profile_view_history
15. candidate_activity_log
Cross-module entities such as user, shortlist history, bookmark history, profile-download history, blocking lists, and the central security audit trail are not created by Profile.
3. Primary-key standard
Every Profile entity uses:
- Column name: id
- PostgreSQL type: BIGINT
- Generation: GENERATED ALWAYS AS IDENTITY
- Constraint: primary key on id
Constraint naming pattern: pk_<table_name>.
4. Foreign-key specification
All Profile foreign keys use ON UPDATE RESTRICT and ON DELETE RESTRICT by default. This prevents physical deletion of referenced business and historical records. Normal record removal follows the B17 soft-delete lifecycle.
Child table	Foreign-key column	Referenced table/column	Delete/update rule
candidate_profile	city_id	city(id)	RESTRICT / RESTRICT
candidate_contact	candidate_profile_id	candidate_profile(id)	RESTRICT / RESTRICT
candidate_contact	contact_type_code_id	reference_code(id)	RESTRICT / RESTRICT
candidate_contact	country_id	country(id)	RESTRICT / RESTRICT
candidate_education	candidate_profile_id	candidate_profile(id)	RESTRICT / RESTRICT
candidate_education	qualification_code_id	reference_code(id)	RESTRICT / RESTRICT
candidate_education	grade_type_code_id	reference_code(id)	RESTRICT / RESTRICT
candidate_experience	candidate_profile_id	candidate_profile(id)	RESTRICT / RESTRICT
candidate_experience	employment_type_code_id	reference_code(id)	RESTRICT / RESTRICT
candidate_experience	work_type_code_id	reference_code(id)	RESTRICT / RESTRICT
candidate_experience	city_id	city(id)	RESTRICT / RESTRICT
candidate_skill	candidate_profile_id	candidate_profile(id)	RESTRICT / RESTRICT
candidate_skill	skill_id	skill(id)	RESTRICT / RESTRICT
candidate_skill	proficiency_code_id	reference_code(id)	RESTRICT / RESTRICT
candidate_language	candidate_profile_id	candidate_profile(id)	RESTRICT / RESTRICT
candidate_language	language_id	language(id)	RESTRICT / RESTRICT
candidate_language	proficiency_code_id	reference_code(id)	RESTRICT / RESTRICT
candidate_project	candidate_profile_id	candidate_profile(id)	RESTRICT / RESTRICT
candidate_project	language_id	language(id)	RESTRICT / RESTRICT
candidate_resume	candidate_profile_id	candidate_profile(id)	RESTRICT / RESTRICT
candidate_resume	resume_template_id	resume_template(id)	RESTRICT / RESTRICT
candidate_resume_version	candidate_resume_id	candidate_resume(id)	RESTRICT / RESTRICT
candidate_resume_version	file_format_code_id	reference_code(id)	RESTRICT / RESTRICT
candidate_resume_version	language_id	language(id)	RESTRICT / RESTRICT
candidate_assessment	candidate_profile_id	candidate_profile(id)	RESTRICT / RESTRICT
candidate_assessment	assessment_type_code_id	reference_code(id)	RESTRICT / RESTRICT
candidate_assessment	result_status_code_id	reference_code(id)	RESTRICT / RESTRICT
candidate_course_enrolment	candidate_profile_id	candidate_profile(id)	RESTRICT / RESTRICT
candidate_course_enrolment	course_enrolment_status_code_id	reference_code(id)	RESTRICT / RESTRICT
profile_completion	candidate_profile_id	candidate_profile(id)	RESTRICT / RESTRICT
profile_view_history	candidate_profile_id	candidate_profile(id)	RESTRICT / RESTRICT
profile_view_history	viewer_user_id	Administration user (external)	Pending Administration schema
profile_view_history	view_source_code_id	reference_code(id)	RESTRICT / RESTRICT
candidate_activity_log	candidate_profile_id	candidate_profile(id)	RESTRICT / RESTRICT
candidate_activity_log	actor_user_id	Administration user (external)	Pending Administration schema
candidate_activity_log	activity_type_code_id	reference_code(id)	RESTRICT / RESTRICT
4.1 Administration dependency
B17 specifies that candidate_profile.user_id, profile_view_history.viewer_user_id, and candidate_activity_log.actor_user_id reference the central Administration user identity. The provided SQL files do not create an Administration user table. Therefore:
- candidate_profile.user_id must be NOT NULL and unique for active profiles.
- The physical FK to the Administration user table must be added only after its exact table name, primary-key name, and key type are confirmed.
- viewer_user_id is required for a recorded profile view.
- actor_user_id may be NULL for system-generated activity; when the actor is a user, the FK must point to the confirmed Administration identity.
- Do not invent an app_user or user table inside Profile to satisfy this dependency.
5. Unique constraints and indexes
Table	Unique rule	Implementation
candidate_profile	One active Profile per Administration user	Partial unique index on user_id where deleted_at IS NULL
candidate_contact	At most one active primary contact per contact type and profile	Partial unique index on (candidate_profile_id, contact_type_code_id) where is_primary = TRUE AND deleted_at IS NULL
candidate_contact	Avoid duplicate active contact values for the same candidate	Unique index on (candidate_profile_id, contact_type_code_id, contact_value) where deleted_at IS NULL
candidate_skill	No duplicate active skill for a candidate	Partial unique index on (candidate_profile_id, skill_id) where deleted_at IS NULL
candidate_language	No duplicate active language for a candidate	Partial unique index on (candidate_profile_id, language_id) where deleted_at IS NULL
candidate_resume	At most one active default resume per candidate	Partial unique index on candidate_profile_id where is_default = TRUE AND deleted_at IS NULL
candidate_resume_version	Version number unique within a resume	Unique constraint on (candidate_resume_id, version_number)
resume_template	Template code unique	Unique constraint on template_code
Unique constraint names follow uq_<table>_<column(s)>. Partial unique indexes use the uq_ prefix and descriptive names.
6. Check constraints
The following rules must be enforced by PostgreSQL CHECK constraints where possible.
Table	Constraint rule
candidate_education	If both dates are present, end_date >= start_date.
candidate_education	If is_current = TRUE, end_date IS NULL.
candidate_experience	end_date IS NULL OR end_date >= start_date.
candidate_experience	If is_current = TRUE, end_date IS NULL.
candidate_skill	years_of_experience IS NULL OR years_of_experience >= 0.
candidate_language	At least one of can_read, can_write, or can_speak must be TRUE.
candidate_project	If both dates are present, end_date >= start_date.
candidate_resume_version	version_number > 0.
candidate_resume_version	file_size_bytes IS NULL OR file_size_bytes >= 0.
candidate_assessment	score IS NULL OR score >= 0.
candidate_assessment	max_score IS NULL OR max_score >= 0.
candidate_assessment	If both score and maximum are present, score <= max_score.
candidate_course_enrolment	If both dates are present, completed_at >= enrolled_at.
profile_completion	completion_percentage BETWEEN 0 AND 100.
Boolean fields retain NOT NULL and their B17 defaults. No sentinel values are used for missing information.
7. Reference-code category integrity
A foreign key to reference_code(id) proves that a code exists but does not prove that it belongs to the correct category.

The Profile reference columns must resolve to the appropriate category:
- contact_type_code_id → CONTACT_TYPE
- qualification_code_id → the approved qualification category
- grade_type_code_id → GRADE_TYPE
- employment_type_code_id → EMPLOYMENT_TYPE
- work_type_code_id → WORK_TYPE
- candidate_skill.proficiency_code_id → SKILL_PROFICIENCY
- candidate_language.proficiency_code_id → LANGUAGE_PROFICIENCY
- file_format_code_id → RESUME_FILE_FORMAT
- assessment_type_code_id → ASSESSMENT_TYPE
- result_status_code_id → ASSESSMENT_RESULT_STATUS
- course_enrolment_status_code_id → COURSE_ENROLMENT_STATUS
- view_source_code_id → PROFILE_VIEW_SOURCE
- activity_type_code_id → CANDIDATE_ACTIVITY_TYPE
B20 must use a database-enforced category-integrity implementation. The preferred implementation is a composite FK using (reference_code.id, reference_code.reference_category_id) plus the matching category identifier on each referencing row, or an equivalent database-enforced trigger. Application-only validation is insufficient.

The exact implementation must be selected when Profile DDL is authored, and all required reference categories/codes must be seeded before dependent records are inserted.
8. Append-only history and snapshot rules
The following entities are immutable after insertion through ordinary application roles:
- profile_view_history
- candidate_activity_log
- profile_completion (each recalculation inserts a new snapshot)
Application roles must not receive UPDATE or DELETE privileges on these tables. If correction is needed, record a compensating/new event rather than rewriting the original event. Database permissions and, where required, defensive triggers must enforce this rule.
9. Referential actions and deletion policy
- Use ON DELETE RESTRICT for Profile-owned parent/child relationships and master-data references.
- Do not use cascading physical deletion for candidate profile children or historical events.
- Use soft deletion for mutable records as specified in B17.
- Master/reference rows are deactivated rather than physically deleted while referenced.
- Optional actor references may use ON DELETE SET NULL only after the Administration identity-erasure policy is agreed and the event record remains meaningful.
- Cross-module user FKs remain pending until the Administration schema is available.
10. Indexing baseline
Create indexes on frequently used foreign-key columns, including:
- candidate_contact(candidate_profile_id)
- candidate_education(candidate_profile_id)
- candidate_experience(candidate_profile_id)
- candidate_skill(candidate_profile_id, skill_id)
- candidate_language(candidate_profile_id, language_id)
- candidate_project(candidate_profile_id)
- candidate_resume(candidate_profile_id)
- candidate_resume_version(candidate_resume_id)
- candidate_assessment(candidate_profile_id)
- candidate_course_enrolment(candidate_profile_id)
- profile_completion(candidate_profile_id, calculated_at)
- profile_view_history(candidate_profile_id, viewed_at)
- candidate_activity_log(candidate_profile_id, activity_timestamp)
Index names follow idx_<table>_<column(s)>. Avoid duplicating indexes already created by primary-key and unique constraints.
11. Concurrency considerations
Partial unique indexes enforce single-active-profile, single-primary-contact, and single-default-resume rules even when two concurrent transactions attempt conflicting inserts/updates. The application must handle unique-violation errors and retry or report a conflict safely.

Append-only event insertion should use normal transactional writes. No application-side “check then insert” logic may replace database uniqueness enforcement.
12. B20 implementation dependencies and limitations
The supplied project SQL currently contains only:
- 001_foundation.sql
- 002_master_data.sql
- 003_seed_master_data.sql
These create language/translation and master-data objects, but do not create the 15 Profile tables or the Administration user table. Consequently, this specification is ready for Profile DDL implementation, but the FK statements cannot be executed until the Profile tables exist and the Administration identity contract is confirmed.

Before running any new SQL:
1. Confirm the actual Administration user table and PK name/type.
2. Decide and implement the database-enforced reference-code category integrity approach.
3. Seed the Profile reference categories and codes.
4. Create Profile tables and constraints in dependency order.
5. Run positive and negative integrity tests.
6. Verify append-only permissions using the actual application database role.
Do not edit the existing foundation/master-data SQL scripts as part of this B20 deliverable.
13. B20 validation test checklist
- [ ] Every Profile table has a BIGINT identity primary key named id.
- [ ] Every Profile-owned FK references an existing parent key.
- [ ] Cross-module Administration FKs are added only after the Administration schema is confirmed.
- [ ] One active Profile per user is enforced under concurrent inserts.
- [ ] Only one active primary contact per profile/contact type is allowed.
- [ ] Duplicate active skills and languages are rejected.
- [ ] Only one active default resume per candidate is allowed.
- [ ] Resume version numbers are positive and unique per resume.
- [ ] Invalid date ranges are rejected.
- [ ] Negative experience, file sizes and assessment scores are rejected.
- [ ] Assessment score cannot exceed maximum score when both are present.
- [ ] Profile completion percentage is limited to 0–100.
- [ ] Reference-code category mismatches are rejected by the database.
- [ ] Physical deletion of referenced master/profile records is restricted.
- [ ] Ordinary application roles cannot update or delete append-only event/snapshot records.
14. Deliverable status
B20 specification: Prepared from the B17 validated Profile baseline.

Physical deployment: Not yet completed. The source project has no Profile table DDL, and the Administration user table is not present in the supplied SQL. This document does not claim that constraints have been run or tested in PostgreSQL.

Next backlog: B21 – Validate Profile Keys and Constraints.