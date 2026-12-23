# B13 — Profile Column Validation

**Baseline:** B12 is extracted from `database/004_profile_schema_and_constraints.sql`. The official docket/Section 5 is not available, so standards compliance is provisional.

| Area | Validation |
|---|---|
| Key/data types | Profile PKs are BIGINT identity. Shared user references are BIGINT. Master-data references use BIGINT. |
| Audit fields | Mutable Profile tables generally have `created_at/by`, `updated_at/by`; event/snapshot tables retain update fields and are trigger-protected. |
| Nullability | Optional fields are listed physically in B12. Several nullable date, location, score, proficiency and description fields are reasonable but lack an explicit per-column business approval. |
| Category integrity | Reference-code FKs are supplemented by category-validation triggers. Verify deployment of all triggers and lookup seeds from execution logs. |
| Date/score rules | DDL checks education/experience/project/course date order, current-status end dates, nonnegative scores and `score <= max_score`. |
| Uniqueness | Active profile/user, primary contact, contact value, candidate/skill, candidate/language, default resume, template code and resume/version uniqueness are enforced. The contact-value index normalizes case but does not include contact type. |
| Resume storage | File metadata and storage key are present; file content is external by design. `file_storage_key` is not unique in the DDL. |
| Foreign keys | Profile child/master FKs exist. User identity FKs are absent. |
| Append-only | Completion, view, activity UPDATE/DELETE triggers exist. No application-role grants or resume-version mutation protection are defined in this schema. |
| Classification | B12 labels are provisional. Resume storage keys, view history, activity content and assessment/education details need security-policy review. |

## Corrections and unresolved differences from earlier drafts

1. The physical `candidate_resume` column is `resume_template_id`, not the legacy draft's `template_code_id`.
2. `candidate_project` includes `outcome` and `language_id`.
3. Controlled reference fields in the implementation use code IDs, not free-text values.
4. `candidate_skill.years_of_experience` is `NUMERIC(3,1)` in DDL; one earlier section describes `NUMERIC(4,1)`.
5. B20 says file storage keys must be unique, but no unique constraint/index exists.
6. B20 describes resume versions as protected, but the DDL has no mutation trigger or role grants for that table.
7. `candidate_profile.user_id`, `profile_view_history.viewer_user_id`, and `candidate_activity_log.actor_user_id` have no Administration FK.
8. The category triggers raise default PL/pgSQL `P0001`; tests that exercise them must catch that state, not an unrelated error.

## Test evidence

The repository includes `tests/B21_profile_constraint_tests.sql`. The prior Word document reports six PASS notices for B21, but no original execution log was found. This audit narrowed the append-only test to expect SQLSTATE `P0001`; the modified test was **not run**. All reported results remain historical reports, not validation of the current file.
