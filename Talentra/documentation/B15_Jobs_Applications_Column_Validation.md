# B15 — Jobs and Applications Column Validation

**Baseline:** B14 is transcribed from `database/005_jobs_applications_schema_and_constraints.sql`. Official Section 5 requirements cannot be certified because the docket PDF is absent.

| Area | Validation |
|---|---|
| Entity/column fidelity | DDL creates 15 entities. Questionnaire response, answer and selected-option tables are present. |
| Keys and domain checks | Positive vacancy/sort values, nonnegative experience/salary, salary range/currency presence, application window, location presence, nonnegative search results, and response dates are checked. |
| Lookup categories | Reference-code columns have FKs plus category triggers. The trigger raises default SQLSTATE `P0001`; tests should explicitly catch `raise_exception`. |
| Audit/lifecycle | Mutable tables carry common audit fields. Application/status/search/shortlist/bookmark histories are trigger-protected. Database grants are not defined. |
| External identity integrity | `organisation_id`, `created_by_user_id`, `changed_by_user_id`, `actor_user_id` are not physically linked to B33/B34 parent tables in `005`. Do not add FKs without checking populated Phase 1 rows and reviewing a separate additive migration. |
| Salary precision | Salary uses `NUMERIC(14,2)` plus `CHAR(3)` currency code, but the check validates only a three-letter uppercase shape, not that the code is a valid ISO 4217 currency. |
| Questionnaire integrity | Response is linked to questionnaire and candidate; answer to response/question; selected option to answer/option. The DDL does not verify that a response's question belongs to its questionnaire or that a selected option belongs to the answer's question. |
| Access and privacy | Recruiter organisation scope, candidate blocking, questionnaire version/retry policy, and role-based database permissions are not fully enforced by the column schema. |
| Classification | B14 labels are provisional and require security/privacy review. Candidate searches, answers, resumes and employment data are Personal or Sensitive according to policy. |

## Documentation conflicts found

1. Older Profile/Jobs drafts contain proposed columns and names that are not in the physical DDL. This B14 inventory uses the actual SQL.
2. The earlier B18 text says at one point only one active questionnaire per requirement, while B19 and `005` support multiple questionnaires/stages.
3. B19 lists unresolved questionnaire versioning, retries, status-transition and access-policy decisions. The SQL does not settle those product decisions.
4. Phase 2 now has the Administration and Organisation parent tables, but the already-authored Phase 1 `005` does not reference them. Existing data validation and a reviewed migration are required before changing this.

## Test evidence

`B22_jobs_applications_constraint_tests.sql` and `B23_jobs_applications_schema_validation.sql` are present. Previous materials report B22 7/7 and B23 5/5, but no retained original execution output was found in the workspace. This audit did not execute either test.
