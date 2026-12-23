# Talentra Database Design — B1 to B35 Master Audit

**Purpose:** Consolidated repository-grounded audit and submission-readiness record.  
**Database target recorded by project materials:** PostgreSQL 18.3.  
**Audit execution:** Static file review only; no PostgreSQL connection or SQL execution occurred in this audit.

## 1. Project overview

Talentra is a job search and demand-management platform. The repository implements five database modules across Phase 1 and Phase 2:

| Module | Entities | Primary source |
|---|---:|---|
| Profile | 15 | `database/004_profile_schema_and_constraints.sql` |
| Jobs and Applications | 15 | `database/005_jobs_applications_schema_and_constraints.sql` |
| Administration | 10 | `database/006_administration_schema_and_constraints.sql` |
| Organisation and Account | 10 | `database/007_organisation_schema_and_constraints.sql` |
| Gig Marketplace | 11 | `database/008_gig_marketplace_schema_and_constraints.sql` |

Total implemented module tables: **61**. Shared foundation/master-data tables also exist in `001`–`003`.

## 2. PostgreSQL selection and ownership

The SQL is PostgreSQL-specific: it uses `TIMESTAMPTZ`, `JSONB`, identity columns, partial indexes, PL/pgSQL triggers, GiST exclusion constraints, `btree_gist`, and advisory locks. PostgreSQL is therefore the evidenced provider. The official docket PDF and a team decision record were not supplied, so the provider choice is not represented as a documented team vote.

The Phase 2 documents label Administration as Member A, Organisation and Account as Member B, and Gig Marketplace as Member C. These labels are not treated as verified approvals. Phase 3 ownership was not found. See [B01–B03](./B01_to_B03_Foundation_Decisions.md).

## 3. B1–B35 milestone register

`PASS` means a repository deliverable is present and the stated review can be supported from files. `PARTIAL` means an identified deliverable exists but approval, official-source comparison, enforcement, execution evidence, or a known dependency is open. `FAIL` means required work is absent or contradicted.

| ID | Requirement / deliverable | Existing or updated evidence | Audit result |
|---|---|---|---|
| B1 | Select provider and rationale | B01–B03; PostgreSQL-specific SQL | PARTIAL — team approval and docket missing |
| B2 | Confirm requirement and module list | B01–B03; project inventory | PARTIAL — official docket missing |
| B3 | Assign common modules/owners | B01–B03; module docs | PARTIAL — Phase 3 and approvals absent |
| B4 | Identify Profile entities | B04; `004` | PARTIAL — repository inventory complete; docket check pending |
| B5 | Validate Profile entities | B05; B17 | PARTIAL — open integration/security gaps |
| B6 | Identify Jobs/Application entities | B06; `005` | PARTIAL — docket check pending |
| B7 | Validate Jobs/Application entities | B07; B19 | PARTIAL — cross-module FKs and policy gaps |
| B8 | Identify Profile relationships | B08; `004` | PARTIAL — external user links logical only |
| B9 | Validate Profile relationships | B09; B17/B20 | PARTIAL — resume-version protection and privileges open |
| B10 | Identify Jobs/Application relationships | B10; `005` | PARTIAL — external links logical only |
| B11 | Validate Jobs/Application relationships | B11; B19 | PARTIAL — missing cross-module FKs and access policy |
| B12 | Identify Profile columns | B12; `004` | PARTIAL — SQL-derived inventory complete; official rules missing |
| B13 | Validate Profile columns | B13; B17/B20 | PARTIAL — classification and protection gaps |
| B14 | Identify Jobs/Application columns | B14; `005` | PARTIAL — SQL-derived inventory complete; official rules missing |
| B15 | Validate Jobs/Application columns | B15; B19 | PARTIAL — integration/access decisions open |
| B16 | Consolidate Profile design | `profile_design_draft.md` | PARTIAL — legacy draft has discrepancies from DDL |
| B17 | Validate Profile design | `B17_profile_validation.md`, B05/B13 | PARTIAL — several gates remain |
| B18 | Consolidate Jobs/Application design | `jobs_applications_design_draft.md` | PARTIAL — proposed design with unresolved decisions |
| B19 | Validate Jobs/Application design | `B19_Validated_Jobs_and_Applications_Design.md` | PARTIAL — explicitly retains open implementation gates |
| B20 | Profile keys/constraints | B20 spec and `004` | PARTIAL — file-storage uniqueness and resume-version protection gaps |
| B21 | Test Profile keys/constraints | B21 SQL | PARTIAL — six PASS historically reported, no retained log; test handler corrected but not run |
| B22 | Jobs/Application keys/constraints | `005`, B22 tests | PARTIAL — seven PASS historically reported, no retained log |
| B23 | Validate Jobs/Application schema | B23 SQL | PARTIAL — five PASS historically reported, no retained log |
| B24 | Administration entities | B24; `006` | PARTIAL — 10 match implementation; docket/team approval missing |
| B25 | Organisation entities | B25; `007` | PARTIAL — 10 match Milestone 9/implementation |
| B26 | Gig entities | B26; `008` | PARTIAL — 11 match Milestone 9/implementation |
| B27 | Administration relationships | B27; `006` | PARTIAL — diagram corrected; access policy not implied |
| B28 | Organisation relationships | B28; `007` | PARTIAL — cardinality/source-of-truth documented; single-parent rule absent |
| B29 | Gig relationships | B29; `008` | PARTIAL — keys/trigger behavior documented; rater policy absent |
| B30 | Administration columns | Milestone 9 combined column document; `006` | PARTIAL — repository match; official validation pending |
| B31 | Organisation columns | Milestone 9 combined column document; `007` | PARTIAL — repository match; official validation pending |
| B32 | Gig columns | Milestone 9 combined column document; `008` | PARTIAL — repository match; official validation pending |
| B33 | Administration implementation/tests | `006`, B33 tests | PARTIAL — 12/12 previously reported; current files not proven by retained logs |
| B34 | Organisation implementation/tests | `007`, B34 tests | PARTIAL — 8/8 previously reported; concurrency scenario NOT EXECUTED |
| B35 | Gig implementation/tests | `008`, B35 tests | PARTIAL — 18/18 previously reported; concurrency scenario NOT EXECUTED |

## 4. Entity descriptions and ownership

Full Profile and Jobs/Application inventories are in [B04](./B04_Profile_Entity_List.md) and [B06](./B06_Jobs_Applications_Entity_List.md); Phase 2 inventories are in [B24](./B24_Administration_Entity_List.md), [B25](./B25_Organisation_Entity_List.md), and [B26](./B26_Gig_Marketplace_Entity_List.md).

- **Profile:** candidate_profile (profile identity), candidate_contact (contacts), candidate_education (education), candidate_experience (employment), candidate_skill/candidate_language (junctions), candidate_project (projects), candidate_resume/candidate_resume_version/resume_template (resume metadata), candidate_assessment (assessments), candidate_course_enrolment (courses), profile_completion (score snapshots), profile_view_history (views), candidate_activity_log (events).
- **Jobs and Applications:** job_requirement/job_position (job and openings), job_requirement_location/job_requirement_skill (requirements), job_questionnaire/questionnaire_question/questionnaire_option (screening definition), job_application/application_status_history (applications and lifecycle), candidate_job_search_history, job_shortlist_history, job_bookmark_history, candidate_questionnaire_response/candidate_questionnaire_answer/candidate_questionnaire_answer_option (candidate answers).
- **Administration:** platform_user, user_credential, role, permission, user_role, role_permission, user_session, audit_log, user_consent, user_block_list.
- **Organisation and Account:** organisation, organisation_company_detail, organisation_location, organisation_identifier, organisation_verification, organisation_account, organisation_account_admin, organisation_recruiter_mapping, organisation_hierarchy, organisation_status_history.
- **Gig Marketplace:** gig_request, gig_request_window, gig_pricing, gig_worker_profile, gig_worker_availability, gig_application, gig_assignment, gig_handoff_reference, gig_earnings_reference, gig_worker_block_list, gig_rating.

## 5. Relationships and diagrams

Detailed module relationship explanations and Mermaid ER diagrams:

- Profile: [B08](./B08_Profile_Relationship_Model.md)
- Jobs and Applications: [B10](./B10_Jobs_Applications_Relationship_Model.md)
- Administration: [B27](./B27_Administration_Relationship_Model.md)
- Organisation and Account: [B28](./B28_Organisation_Relationship_Model.md)
- Gig Marketplace: [B29](./B29_Gig_Marketplace_Relationship_Model.md)

### High-level Talentra ER diagram

```mermaid
erDiagram
    platform_user ||--o| candidate_profile : owns
    platform_user ||--o{ user_role : assigned
    role ||--o{ user_role : maps
    role ||--o{ role_permission : grants
    permission ||--o{ role_permission : maps
    organisation ||--o{ job_requirement : owns
    organisation ||--o{ gig_request : publishes
    candidate_profile ||--o{ job_application : submits
    job_requirement ||--o{ job_application : receives
    candidate_profile ||--o{ candidate_skill : links
    skill ||--o{ candidate_skill : referenced_by
    candidate_profile ||--o{ candidate_language : links
    language ||--o{ candidate_language : referenced_by
    organisation ||--o{ organisation_hierarchy : parent_or_child
    gig_request ||--o{ gig_request_window : schedules
    gig_request ||--o{ gig_application : receives
    gig_worker_profile ||--o{ gig_application : submits
    gig_application ||--o| gig_assignment : may_create
    gig_assignment ||--o{ gig_rating : receives
```

### Conceptual UML class diagram

```mermaid
classDiagram
    class PlatformUser
    class UserCredential
    class Role
    class Permission
    class UserRole
    class RolePermission
    class UserSession
    class AuditLog
    class UserConsent
    class UserBlockList
    class Organisation
    class OrganisationCompanyDetail
    class OrganisationLocation
    class OrganisationIdentifier
    class OrganisationVerification
    class OrganisationAccount
    class OrganisationAccountAdmin
    class OrganisationRecruiterMapping
    class OrganisationHierarchy
    class OrganisationStatusHistory
    class CandidateProfile
    class ResumeTemplate
    class CandidateContact
    class CandidateEducation
    class CandidateExperience
    class CandidateSkill
    class CandidateLanguage
    class CandidateProject
    class CandidateResume
    class CandidateResumeVersion
    class CandidateAssessment
    class CandidateCourseEnrolment
    class ProfileCompletion
    class ProfileViewHistory
    class CandidateActivityLog
    class JobRequirement
    class JobPosition
    class JobRequirementLocation
    class JobRequirementSkill
    class JobQuestionnaire
    class QuestionnaireQuestion
    class QuestionnaireOption
    class JobApplication
    class ApplicationStatusHistory
    class CandidateJobSearchHistory
    class JobShortlistHistory
    class JobBookmarkHistory
    class CandidateQuestionnaireResponse
    class CandidateQuestionnaireAnswer
    class CandidateQuestionnaireAnswerOption
    class GigRequest
    class GigRequestWindow
    class GigPricing
    class GigWorkerProfile
    class GigWorkerAvailability
    class GigApplication
    class GigAssignment
    class GigHandoffReference
    class GigEarningsReference
    class GigWorkerBlockList
    class GigRating
    class City
    class Country
    class State
    class Skill
    class Language
    class ReferenceCode
    PlatformUser "1" --> "0..*" UserCredential
    PlatformUser "1" --> "0..*" UserRole
    Role "1" --> "0..*" UserRole
    Role "1" --> "0..*" RolePermission
    Permission "1" --> "0..*" RolePermission
    PlatformUser "1" --> "0..*" UserSession
    PlatformUser "0..1" --> "0..*" AuditLog
    PlatformUser "1" --> "0..*" UserConsent
    PlatformUser "1" --> "0..*" UserBlockList : blocker
    PlatformUser "1" --> "0..*" UserBlockList : blocked target
    Organisation "1" --> "0..1" OrganisationCompanyDetail
    Organisation "1" --> "0..*" OrganisationLocation
    Organisation "1" --> "0..*" OrganisationIdentifier
    Organisation "1" --> "0..*" OrganisationVerification
    Organisation "1" --> "0..*" OrganisationAccount
    OrganisationAccount "1" --> "0..*" OrganisationAccountAdmin
    PlatformUser "1" --> "0..*" OrganisationAccountAdmin
    Organisation "1" --> "0..*" OrganisationRecruiterMapping
    PlatformUser "1" --> "0..*" OrganisationRecruiterMapping
    Organisation "1" --> "0..*" OrganisationHierarchy : parent
    Organisation "1" --> "0..*" OrganisationHierarchy : child
    Organisation "1" --> "0..*" OrganisationStatusHistory
    PlatformUser "1" ..> "0..*" CandidateProfile : user_id logical reference
    CandidateProfile "1" --> "0..*" CandidateContact
    CandidateProfile "1" --> "0..*" CandidateEducation
    CandidateProfile "1" --> "0..*" CandidateExperience
    CandidateProfile "1" --> "0..*" CandidateSkill
    Skill "1" --> "0..*" CandidateSkill
    CandidateProfile "1" --> "0..*" CandidateLanguage
    Language "1" --> "0..*" CandidateLanguage
    CandidateProfile "1" --> "0..*" CandidateProject
    CandidateProfile "1" --> "0..*" CandidateResume
    ResumeTemplate "0..1" --> "0..*" CandidateResume
    CandidateResume "1" --> "0..*" CandidateResumeVersion
    CandidateProfile "1" --> "0..*" CandidateAssessment
    CandidateProfile "1" --> "0..*" CandidateCourseEnrolment
    CandidateProfile "1" --> "0..*" ProfileCompletion
    CandidateProfile "1" --> "0..*" ProfileViewHistory
    CandidateProfile "1" --> "0..*" CandidateActivityLog
    City "0..1" --> "0..*" CandidateProfile
    Organisation "1" ..> "0..*" JobRequirement : organisation_id logical reference
    PlatformUser "1" ..> "0..*" JobRequirement : creator logical reference
    JobRequirement "1" --> "0..*" JobPosition
    JobRequirement "1" --> "0..*" JobRequirementLocation
    JobRequirement "1" --> "0..*" JobRequirementSkill
    Skill "1" --> "0..*" JobRequirementSkill
    JobRequirement "1" --> "0..*" JobQuestionnaire
    JobQuestionnaire "1" --> "0..*" QuestionnaireQuestion
    QuestionnaireQuestion "1" --> "0..*" QuestionnaireOption
    JobRequirement "1" --> "0..*" JobApplication
    CandidateProfile "1" --> "0..*" JobApplication
    CandidateResume "0..1" --> "0..*" JobApplication
    JobApplication "1" --> "0..*" ApplicationStatusHistory
    CandidateProfile "1" --> "0..*" CandidateJobSearchHistory
    JobRequirement "1" --> "0..*" JobShortlistHistory
    CandidateProfile "1" --> "0..*" JobShortlistHistory
    CandidateProfile "1" --> "0..*" JobBookmarkHistory
    JobQuestionnaire "1" --> "0..*" CandidateQuestionnaireResponse
    CandidateProfile "1" --> "0..*" CandidateQuestionnaireResponse
    CandidateQuestionnaireResponse "1" --> "0..*" CandidateQuestionnaireAnswer
    QuestionnaireQuestion "1" --> "0..*" CandidateQuestionnaireAnswer
    CandidateQuestionnaireAnswer "1" --> "0..*" CandidateQuestionnaireAnswerOption
    QuestionnaireOption "1" --> "0..*" CandidateQuestionnaireAnswerOption
    Organisation "1" --> "0..*" GigRequest
    GigRequest "1" --> "0..*" GigRequestWindow
    GigRequest "1" --> "0..*" GigPricing
    PlatformUser "1" --> "0..1" GigWorkerProfile
    GigWorkerProfile "1" --> "0..*" GigWorkerAvailability
    GigRequest "1" --> "0..*" GigApplication
    GigWorkerProfile "1" --> "0..*" GigApplication
    GigApplication "1" --> "0..1" GigAssignment : accepted link
    GigRequestWindow "1" --> "0..*" GigAssignment
    GigWorkerProfile "1" --> "0..*" GigAssignment
    GigAssignment "1" --> "0..*" GigHandoffReference
    GigAssignment "1" --> "0..*" GigEarningsReference
    GigWorkerProfile "1" --> "0..*" GigWorkerBlockList
    GigAssignment "1" --> "0..*" GigRating
    PlatformUser "1" --> "0..*" GigRating
    ReferenceCode "1" --> "0..*" JobRequirement : lookup references
```

The diagram includes all 61 module entities plus shared lookup/master-data classes. Dotted relations label logical cross-module references without physical FKs in Phase 1. Reference-code FKs are summarized rather than drawing each category edge individually.

## 6. Column design summaries

- Shared user and organisation internal keys are BIGINT identity PKs; public IDs are UUID.
- Standalone Phase 2 entities use UUID identifiers as specified in Milestone 9.
- Phase 1 Profile/Jobs tables use BIGINT identity PKs.
- Date-time data uses `TIMESTAMPTZ`; date-only values use `DATE`.
- Money uses fixed precision `NUMERIC` and a currency field; current checks do not prove the currency code is ISO-valid.
- Reference-code columns use BIGINT FKs plus category-validation triggers.
- The final Milestone 9 column lists were statically compared with the 31 Phase 2 tables in `006`–`008`: the prior review found no documented columns omitted and no table columns invented. This verifies file-level alignment only; it is not database-catalogue evidence or official-docket certification.
- Column-by-column inventories: [B12 Profile](./B12_Profile_Column_List.md), [B14 Jobs/Applications](./B14_Jobs_Applications_Column_List.md), and `documentation/Phase2_Milestone9_Column_Lists.md` for B30–B32.
- Validation findings: [B13](./B13_Profile_Column_Validation.md), [B15](./B15_Jobs_Applications_Column_Validation.md), and `documentation/Phase2_Milestone10_Keys_and_Constraints.md`.

## 7. Keys, constraints, security, and concurrency

- B33 shared `platform_user.user_id` and B34 shared `organisation.organisation_id` are BIGINT identity PKs; both expose unique UUID public identifiers.
- B33 case-insensitive email uniqueness uses a unique expression index; user-role and role-permission pairs are unique.
- B33 audit_log rejects UPDATE/DELETE/TRUNCATE with SQLSTATE `55000`. Role privilege restrictions are recommendations only; no grants are present.
- B34 active recruiter mappings use `btree_gist` and a GiST exclusion over half-open `[effective_from, effective_to)` ranges. Adjacent ranges do not overlap.
- B34 hierarchy writes take one transaction advisory lock, then perform recursive cycle validation; self-parent and duplicate parent-child rows are rejected. The hierarchy table is the only parent-child source. A single-parent rule is not enforced.
- B35 assignment has composite FKs to its exact request window and matching application/request/worker; supporting UNIQUE keys exist. A single application has at most one assignment.
- B35 accepts only linked ACCEPTED applications, checks worker eligibility/blocks/availability, and checks active overlap on actual half-open request-window timestamps under a worker-keyed advisory lock. CANCELLED assignments do not block later assignments.
- B35 nullable `application_id` matches Milestone 9 shape, but direct assignments are rejected pending explicit workflow approval.
- Custom trigger errors in B34/B35 and lookup category triggers default to `P0001`; B34 cycle rejection uses `23514`; B35 overlap uses `23P01`; audit mutation uses `55000`.

## 8. Official docket compliance

The detailed provisional matrix is [B01–B35 Official Docket Compliance Matrix](./B01_B35_Official_Docket_Compliance_Matrix.md). The source docket was not present, so no official rule can be certified as compliant. Major gaps include privileges/RLS, incomplete external FKs, and uncertain lifecycle/data-classification requirements.

## 9. Test and execution evidence

### Previously reported results (not rerun in this audit)

| Tests | Previously reported result | Current audit treatment |
|---|---:|---|
| B21 Profile | 6/6 PASS | Historical report; no original log found. Current test changed and is unexecuted. |
| B22 Jobs/Applications | 7/7 PASS | Historical report; no original log found. |
| B23 Jobs schema validation | 5/5 PASS | Historical report; no original log found. |
| B33 Administration | 12/12 PASS | Prior direct PostgreSQL/MCP test-block report; current on-disk files not proven verbatim. |
| B34 Organisation | 8/8 PASS | Prior direct PostgreSQL/MCP test-block report; current on-disk files not proven verbatim. |
| B35 Gig | 18/18 PASS | Prior direct PostgreSQL/MCP test-block report; current on-disk files not proven verbatim. |
| Milestone 10 catalogue validation | PASS; 31 tables/triggers/extension reported | Prior report only; no retained output in workspace. |
| B34/B35 two-session concurrency | NOT EXECUTED | Procedures are in the Phase 2 execution guide; no session outputs. |

The current audit did not execute SQL, inspect live catalogue state, or connect to a database. Do not mark the reported results as newly executed.

## 10. Known limitations and pending work

1. Official Hackathon Docket PDF is missing; exact requirements and full module inventory remain unverified.
2. No team approvals, signatures, or Phase 3 ownership are evidenced.
3. Phase 1 user/organisation references are not physically linked to B33/B34. Any additive FK migration requires data checks and approval.
4. B20 specifies unique resume storage keys and immutable resume versions; `004` does not enforce either.
5. Append-only triggers exist, but least-privilege application grants/owners are not configured.
6. Role/permission mappings model RBAC but do not alone enforce database authorization.
7. Phase 1 questionnaire consistency, full application transitions, recruiter scope, blocking policies, and privacy/retention decisions remain open.
8. Organisation single-parent policy and gig-rating authorization are not enforced.
9. Two-session concurrency procedures are unexecuted.
10. Existing Phase 1 Word master documents contain earlier milestone status and are historical, not authoritative for current implementation.

## 11. Submission-readiness verdict

**Not ready for final submission as complete B1–B35.** Repository-derived deliverables are now indexed and substantial schema work exists, but official docket comparison, human/team approvals, retained execution logs, the two concurrency demonstrations, access-control deployment, and listed cross-module/design gaps are unresolved. Do not claim all B1–B35 passed.

## 12. Exact next steps

1. Add the official docket PDF to the project and reconcile each compliance row against exact text.
2. Confirm module list, ownership, database version, and unresolved business decisions with the team; record actual approvals only.
3. Use a disposable PostgreSQL database to execute the exact on-disk test scripts and save complete output. Do not rerun non-idempotent schema scripts on the populated database.
4. Run B34 and B35 concurrency procedures in two sessions with disposable fixtures; retain both session transcripts and expected SQLSTATEs.
5. Review and separately approve additive Phase 1 FK and resume-version-protection migrations after checking existing data.
6. Define actual database roles/privileges for audit and other append-only tables; test using the application role.
7. Update the compliance matrix and verdict only after the missing source and evidence are available.
