# B07 — Jobs and Applications Entity Validation

**Compared:** B18/B19 design documents, `database/005_jobs_applications_schema_and_constraints.sql`, and available Profile/Milestone 10 DDL.

| Finding | Evidence / impact | Disposition |
|---|---|---|
| The implemented inventory is 15 tables. | The DDL includes questionnaire responses, answers, and selected-answer options in addition to the core job/application entities. | B06 lists the actual inventory. |
| `job_requirement.organisation_id` has no FK. | Organisation was unavailable when the Phase 1 schema was written; B34 now defines `organisation.organisation_id BIGINT`. Existing Phase 1 data must be checked before adding an FK. | Open for a separately reviewed additive migration; do not rewrite or rerun `005`. |
| User actor references have no Administration FKs. | `created_by_user_id`, `changed_by_user_id`, `actor_user_id` and related values are not all physically linked to `platform_user`. | Integration gap; preserve the tested Phase 1 SQL until reviewed. |
| Profile-owned candidate/resume references are enforced. | Application and questionnaire relations reference Profile tables where present. | Static DDL review only. |
| History and submitted questionnaire protections exist. | Triggers reject mutation of status/search/shortlist/bookmark histories and submitted response data. | Application-role grants and execution evidence remain separate deployment gates. |
| Logical requirements exceed current enforcement. | The schema does not by itself enforce recruiter-company authorization, candidate blocking, questionnaire version freezing, or a full status-transition matrix. | Requires policy/access-layer work or separately approved database enforcement. |
| B22/B23 coverage is limited. | Tests check selected positive/negative rules and catalogue objects; they are not exhaustive tests of all FKs/checks/triggers. | Expand only after official docket and open workflow decisions are supplied. |

**Status:** PARTIAL. Entity identification is reconciled to SQL, but external referential integrity and several business/access rules remain open.
