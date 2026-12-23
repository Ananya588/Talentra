B19 – Validated Jobs and Applications Design
Project: Talentra – Job Search and Demand Management Platform
Milestone: B19 – Validate the Jobs and Applications design
Input: Updated B18 Jobs and Applications design draft and official Talentra project docket
Review type: Logical design validation; no SQL/DDL implementation is claimed.
1. Validation outcome
Status: VALIDATED WITH OPEN IMPLEMENTATION GATES. The logical scope and principal entity relationships are suitable to proceed to B22 key/constraint design, provided the explicit open items in Section 5 are resolved before DDL is finalised. B19 does not create tables, constraints, indexes, triggers, permissions or seed data.

The B18 design is a proposed baseline because the supplied project ZIP did not include the earlier Jobs and Applications deliverables B10–B15. This validation therefore checks the current consolidated design against the docket and recorded decisions; it does not claim to have validated missing earlier artefacts.
2. Confirmed design decisions
Area	B19 decision	Design consequence
Positions	Retain separate job_position; one requirement may have multiple position rows, each with its own title and vacancy count.	Keep job_requirement 1:N job_position.
Questionnaires	Allow multiple questionnaires under one requirement for different hiring stages (for example technical, HR and final interview).	Add a controlled questionnaire-stage reference; remove the previous one-active-questionnaire restriction.
Candidate answers	Add candidate_questionnaire_response and candidate_questionnaire_answer.	Store each candidate's submission separately from questionnaire definition.
Submission editing	Draft responses are editable; after final submission, no editing is allowed.	Submitted response and answer records must be immutable.
Application pipeline	Include APPLIED, SHORTLISTED, INTERVIEWED, OFFERED, JOINED and REJECTED.	Use lookup-backed status codes and append-only status history.
Application history	Remove redundant candidate_application_history.	Derive candidate application timeline from job_application and application_status_history.
3. Docket coverage review
Docket requirement	Validation	Evidence / action
Job requirement lifecycle, posting, status, positions, requirements, publish state and consultant openness	Covered logically	job_requirement, job_position, requirement location/skill and consultant-open flag.
Applications and full pipeline	Covered logically	job_application plus application_status_history; six confirmed stages are lookup values.
Questionnaires attached to job requirements	Covered with B19 additions	Multiple stage-specific questionnaires, questions, options, candidate response and answer entities.
Job search history	Covered logically	candidate_job_search_history.
Application history	Covered without duplicate table	Derived from application and append-only status history.
Shortlist and bookmark history	Covered logically	Separate append-only shortlist and bookmark histories.
Gig marketplace separation	Justified boundary	Gig worker, availability, pricing, fulfilment and earnings remain in separate Gig subsystem.
Recruiter/company access and candidate blocking	Policy identified; integration dependent	Must be enforced through organisation mapping, shared blocking rules and access layer/database policy.
4. Compliance against the ten mandatory data-standard rule groups
Rule group	B19 assessment	Required action before/at implementation
1. Naming conventions	Complies in logical naming	Confirm all final identifiers against PostgreSQL reserved words; use idx_table_column and uq_table_column naming in B22.
2. Keys and constraints	Partially specified; DDL is B22	Define every FK target and ON UPDATE/DELETE behaviour; add CHECKs, unique/partial unique constraints and transactional rules.
3. Standard domains	Partially compliant	Replace every fixed VARCHAR enumeration with lookup-backed codes, including question type, questionnaire stage/response status, shortlist and bookmark actions, publish status, application status and source. Use category-aware reference integrity. Validate money/currency, dates and percentages.
4. Audit and lifecycle	Gap remains	Docket requires created_at, created_by, updated_at, updated_by on every business-data table. Search, status, shortlist and bookmark history currently have insert-only audit fields. Add the common fields consistently, but make update fields immutable for append-only tables; document deletion policy per entity.
5. Nullability and unknown values	Partially compliant	Add a field-by-field nullability register. Clarify nullable location, response, answer, resume, actor and time-window semantics. No sentinel values.
6. Data classification	Partially compliant	Current design labels columns, but mixed values such as public-after-publication need a precise stored classification and visibility rule. Confirm every new response/answer column is Personal or Internal as appropriate.
7. Multilingual data	Partially compliant	UTF-8 and content-language strategy stated; ensure language is captured for user-entered questionnaire text, questions, options and job content when known. Define UI translation fallback.
8. Physical object naming	Policy incomplete	State partition/view/materialized-view naming and analytical prefix. No physical objects are being created in B19.
9. Licensing, devices and sessions	Correctly outside this module	Dependencies belong to the Licences/Administration workstream; no licence/device/session tables should be duplicated here.
10. Money, subscriptions and history	Partially covered / boundary	Job salary uses fixed precision plus currency. Subscription/wallet ledgers belong to Subscriptions. Ensure all module-owned histories are append-only and view/download credit history is owned by the relevant profile-download/subscription design.
5. Open items that must be resolved before B22 DDL
1. Question answer representation: Decide how multi-select answers are stored (recommended: add candidate_questionnaire_answer_option as a child table for selected options, rather than storing a list in one scalar field). Define validation for number/date/yes-no/text answers.
2. Questionnaire versioning: Freeze/version a questionnaire once any candidate has started responding; define how new versions affect existing drafts and submissions.
3. Response attempts: Decide whether a candidate can restart a draft or create a second attempt after submission; define uniqueness accordingly.
4. Common audit columns: Add updated_at and updated_by to append-only history entities to satisfy the docket's literal rule, and enforce no changes after insertion.
5. Lookup categories: Seed and enforce all fixed enumerations using the shared reference-code model.
6. Application transition matrix: Define allowed transitions and actor permissions, including whether rejected/joined are terminal and whether a rejected candidate can be reconsidered.
7. Reapplication: Decide if a candidate can reapply after withdrawal/rejection and how application cycles are represented.
8. Resume requirement: Confirm whether resume is mandatory for every application.
9. Shortlist/bookmark scope: Confirm requirement-specific shortlist and organisation-specific bookmark semantics versus user-specific state.
10. Retention: Define entity-level retention and deletion-on-request/inactivity schedules with Profile and legal/security policy owners.
11. Access enforcement: Confirm exact Organisation/Admin table names and implement recruiter-own-company access, consultant-open gating and candidate-block enforcement.
12. Integration FK targets: Confirm actual table names and key types for organisation, user, candidate_profile, candidate_resume and reference data.
6. B19 acceptance checklist
- [x] B18 design reviewed against docket scope.
- [x] Multiple positions per requirement retained.
- [x] Multiple stage-specific questionnaires supported.
- [x] Candidate response and answer entities added.
- [x] Final questionnaire submissions made immutable by design rule.
- [x] Six application pipeline statuses included.
- [x] Redundant candidate_application_history removed.
- [x] Application history derived from application plus status history.
- [ ] All ten rule groups fully closed with final compliance evidence.
- [ ] Integration table/key names confirmed.
- [ ] Open items in Section 5 resolved before B22.
7. Completion boundary
B19 logical review is complete with documented decisions and explicit implementation gates. The design is ready to move into B22 planning only after the open items are resolved. No SQL has been executed or modified for this milestone; existing foundation/master-data SQL remains unchanged.