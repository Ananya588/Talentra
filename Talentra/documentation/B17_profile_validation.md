
# B17 – Profile Design Validation

## 1. Objective

Validate the B16 Profile Database Design Draft to ensure that all Profile entities, attributes, relationships, business rules, and database constraints are correctly defined.

The validation identifies missing constraints, inconsistencies, and dependencies on other modules before proceeding to the final database design.

## 2. Validation Log

| No. | Area | Finding | Required Action | Status |
|---|---|---|---|---|
| 1 | candidate_profile | The user_id column is NOT NULL and has a Foreign Key reference, but it is not defined as UNIQUE. The business rule specifies one profile per user. | Add a UNIQUE constraint on user_id. | Issue Identified |
| 2 | candidate_contact | The design does not explicitly define database constraints to ensure only one active primary email and one active primary phone per candidate. | Add separate partial UNIQUE constraints for active primary EMAIL and PHONE contacts. | Issue Identified |
| 3 | candidate_education | The design requires the end date to be on or after the start date. Current education records must have a NULL end date. | Add CHECK constraints for date validation and current education records. | Issue Identified |
| 4 | candidate_experience | The design requires the end date to be on or after the start date. Current employment records must have a NULL end date. | Add CHECK constraints for date validation and current employment records. | Issue Identified |
| 5 | candidate_project | The project end date must not be earlier than its start date. | Add a CHECK constraint to validate project dates. | Issue Identified |
| 6 | candidate_skill | The business rules prohibit duplicate active skill entries for the same candidate, but the required database constraint is not explicitly defined. | Add a suitable partial UNIQUE constraint on candidate_profile_id and skill_id. | Issue Identified |
| 7 | candidate_language | The business rules prohibit duplicate active language entries for the same candidate, but the required database constraint is not explicitly defined. | Add a suitable partial UNIQUE constraint on candidate_profile_id and language_id. | Issue Identified |
| 8 | candidate_language | At least one of can_read, can_write, or can_speak must be TRUE. | Add a CHECK constraint requiring at least one language ability flag to be TRUE. | Issue Identified |
| 9 | candidate_resume | The design requires at most one active default resume per candidate, but the corresponding database constraint is not explicitly defined. | Add a partial UNIQUE constraint for the active default resume. | Issue Identified |
| 10 | candidate_resume_version | Resume version numbers must be positive and unique within each resume. | Add CHECK and UNIQUE constraints for version_number and candidate_resume_id. | Issue Identified |
| 11 | candidate_assessment | Assessment scores must be non-negative and must not exceed the maximum score. | Add CHECK constraints for score and max_score validation. | Issue Identified |
| 12 | candidate_course_enrolment | The completion date must not be earlier than the enrolment date. | Add a CHECK constraint for the enrolment and completion dates. | Issue Identified |
| 13 | profile_completion | The completion percentage must remain between 0 and 100. | Add a CHECK constraint on completion_percentage. | Issue Identified |
| 14 | profile_completion, profile_view_history, candidate_activity_log | These entities are described as append-only, but their definitions contain updated_at and updated_by columns. This creates an inconsistency in the audit design. | Review the audit columns. Prefer retaining created_at and created_by for append-only records and removing update fields if the team approves. | Review Required |
| 15 | Profile Reference Data | The Profile design introduces ten reference categories that are not included in the existing Master Data seed categories. | Coordinate with the Master Data module and add the required Profile reference categories and codes. | Dependency Identified |
| 16 | Administration Integration | The user_id, viewer_user_id, and actor_user_id columns depend on the Administration module's user table. Its exact table name, primary key type, and ownership must be confirmed. | Confirm the Administration user table and Foreign Key definitions with the Administration team. | Confirmation Required |
| 17 | Reference Code Relationships | Several Profile columns reference reference_code records. A normal Foreign Key to reference_code.id alone does not guarantee that the selected code belongs to the intended reference category. | Review category validation using composite Foreign Keys or another agreed database enforcement method. | Review Required |

## 3. Detailed Validation Requirements

### 3.1 Candidate Profile
- One user must have only one candidate profile.
- user_id must be UNIQUE.

### 3.2 Candidate Contact
- A candidate can have multiple contact records.
- Only one active primary email is allowed per candidate.
- Only one active primary phone is allowed per candidate.

### 3.3 Education and Experience
- End dates cannot be earlier than start dates.
- Current education and current employment must have NULL end dates.

### 3.4 Skills and Languages
- Duplicate active skills are not allowed for the same candidate.
- Duplicate active languages are not allowed for the same candidate.
- At least one language ability flag must be TRUE.

### 3.5 Projects and Resumes
- Project end dates cannot be earlier than project start dates.
- A candidate can have at most one active default resume.
- Resume version numbers must be positive and unique within each resume.

### 3.6 Assessments and Courses
- Assessment scores cannot be negative.
- Assessment scores cannot exceed maximum scores.
- Course completion dates cannot be earlier than enrolment dates.

### 3.7 Profile Completion and History
- Profile completion percentage must be between 0 and 100.
- Append-only history records must follow a consistent audit policy.

## 4. Reference Data Dependencies

The Profile design requires the following reference categories:

1. CONTACT_TYPE
2. GRADE_TYPE
3. SKILL_PROFICIENCY
4. LANGUAGE_PROFICIENCY
5. RESUME_FILE_FORMAT
6. ASSESSMENT_TYPE
7. ASSESSMENT_RESULT_STATUS
8. COURSE_ENROLMENT_STATUS
9. PROFILE_VIEW_SOURCE
10. CANDIDATE_ACTIVITY_TYPE

These categories must be coordinated with the Master Data module.

## 5. Cross-Module Dependencies

### Administration Module
- User identity and user records.
- Candidate profile ownership.
- Viewer and actor user references.
- User blocking and visibility rules.

### Master Data Module
- Countries, states, cities, and skills.
- Languages and reference codes.
- Profile-specific reference categories.

The Profile module must not duplicate data owned by other modules.

## 6. Validation Summary

The B16 Profile Database Design Draft has been reviewed.

The review identified:
- Missing or unspecified database constraints.
- Business rules requiring database-level enforcement.
- Audit-column consistency concerns.
- Missing Profile reference data dependencies.
- Cross-module integration items requiring confirmation.

These findings must be reviewed and resolved with the relevant team members before finalizing the Profile database design.

## 7. Current Status

B17 – Profile Design Validation is in progress.

All identified findings have been documented for team review. Items requiring confirmation or team decisions remain pending.

No changes have been made to the original B16 design draft or existing SQL scripts.

## 8. Next Step

Review the findings with the team, agree on the required corrections, and update the consolidated database design before proceeding to B20–B23 (Keys and Constraints).
