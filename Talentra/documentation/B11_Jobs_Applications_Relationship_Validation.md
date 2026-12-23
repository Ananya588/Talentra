# B11 — Jobs and Applications Relationship Validation

| Review | Result |
|---|---|
| Job requirement children | Position, location, skill, questionnaire, and application FKs are present. |
| Question and answer graph | Questionnaire → question → option and response → answer → selected-option FKs are present. |
| Candidate/resume links | Candidate/profile and optional resume references are physically enforced. |
| Status/search/shortlist/bookmark histories | FKs to owning rows exist; mutation triggers protect event history. |
| Organisation/user actors | Several BIGINT identifiers are intentionally not FK-constrained in `005`; matching Phase 2 parent tables now exist, but no reviewed additive migration is included. |
| Lookup categories | Category triggers cover the listed reference-code fields. |
| Cardinality constraints | Active application, primary location, response/question and selected-option uniqueness are present. |
| Business access | Recruiter ownership, consultant eligibility, candidate blocking, and RLS/privilege policy are not implemented by these FKs. |
| Evidence | Prior B22/B23 results are reported in project materials, but no retained terminal log was found. This audit did not execute tests. |

**Status:** PARTIAL. Relationship documentation matches the DDL at the implemented boundary; cross-module integrity and access policy need explicit review.
