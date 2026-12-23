# B05 — Profile Entity Validation

**Compared:** Profile design drafts, B17/B20 documents, and `database/004_profile_schema_and_constraints.sql`.

| Finding | Evidence / impact | Disposition |
|---|---|---|
| Implemented inventory is 15 tables. | DDL creates 15 Profile tables. The broader `profile_entity_list.md` also names shortlist/bookmark/referral items that are not Profile tables. | B04 distinguishes Profile-owned tables from cross-module concepts. |
| Resume-template column naming differs across drafts. | DDL and B20 use `candidate_resume.resume_template_id`; older `profile_entity_list.md` contains `template_code_id`. | DDL is authoritative; legacy draft is not schema evidence. |
| Profile-to-user references are not physically enforced. | `candidate_profile.user_id`, `profile_view_history.viewer_user_id`, and `candidate_activity_log.actor_user_id` have no FK to `platform_user`. | Preserve the Phase 1 schema; assess any additive FK migration separately against existing data and explicit approval. |
| Category-aware reference integrity uses triggers. | Profile reference-code columns have ordinary FKs plus category-check triggers; a composite unique key was added on `reference_code(id, reference_category_id)`, but the child tables do not carry the category ID. | Category correctness depends on trigger coverage. |
| Append-only triggers are present, but database grants are not. | Completion, view, and activity rows reject UPDATE/DELETE through triggers. No application role/privilege grants are defined in this project. | Permission enforcement and owner-role separation remain deployment work. |
| Resume-version immutability is not enforced by the shown DDL. | The table has no mutation trigger or demonstrated application-role privilege restriction, although B20 describes historical versions as protected. | Add and test protection only through a separately reviewed change. |
| Some older design material is inconsistent with DDL. | For example, project fields and controlled lookup columns differ across the draft and implementation. | See B12/B13 and use the schema-derived inventory as the physical baseline. |
| Several B17 findings are implemented. | DDL has date-range, current-record, score, language-ability, completion-range, duplicate-skill/language, primary-contact and default-resume constraints. | Verify with executed test output; this audit did not execute SQL. |

**Status:** PARTIAL. The physical entity inventory is reconciled, but docket comparison, integration FKs, resume-version protection, permissions, and retained test evidence remain open.
