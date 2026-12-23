# B01–B35 Official Docket Compliance Matrix

## Evidence limitation

The official `Talentra-Database-Design-Hackathon-Docket.pdf` was not found in the workspace or supplied project inventory. Therefore, the entries below are **provisional repository checks**, based on the rules summarized in the task and the available SQL/design files. They are not a verified comparison with the official Section 5 text. Re-run this matrix against the official docket before submission.

Statuses use the requested vocabulary. `PARTIALLY COMPLIANT` means observable implementation exists but a requirement, evidence, approval, or enforcement boundary remains open. `NOT APPLICABLE` means the feature is outside the evidenced B1–B35 scope, not that it is unnecessary to the larger product.

| Docket rule group | Status | Evidence and reason |
|---|---|---|
| 1. Naming conventions | PARTIALLY COMPLIANT | DDL uses singular snake_case table/column names and named constraints/indexes (`database/001_foundation.sql`–`008_gig_marketplace_schema_and_constraints.sql`). Full docket naming requirements cannot be checked without the docket. Older drafts contain inconsistent names. |
| 2. Keys and constraints | PARTIALLY COMPLIANT | PK/FK/unique/check constraints and B34/B35 concurrency triggers exist. Phase 1 user/organisation FKs remain absent; Profile resume-version protection and broad constraint-test coverage remain gaps (`004`, `005`, B12–B15). |
| 3. Standard data domains | PARTIALLY COMPLIANT | Controlled reference categories, fixed precision money, UUID/BIGINT identities and timestamp types are used. Some currency checks validate only three uppercase letters; official domain definitions are unavailable. |
| 4. Audit and lifecycle | PARTIALLY COMPLIANT | Audit fields, soft-delete columns, append-only triggers and an audit-log trigger exist. No application-role grants/ownership policy is implemented; not every history table is permission-protected. |
| 5. Nullability and unknown values | PARTIALLY COMPLIANT | SQL uses nullable values rather than sentinel strings in the inspected schemas; B12/B14 list nullability. Business justifications and meanings are not complete or docket-verified for every nullable field. |
| 6. Sensitive data classification | PARTIALLY COMPLIANT | Existing drafts and the new column lists classify data provisionally. No approved classification policy or full per-column review was supplied; resume keys, answers, search history and audit details need security review. |
| 7. Multilingual data | PARTIALLY COMPLIANT | Shared `language` master and some content-language FKs exist in Profile/Jobs. Organisation and other user-generated content has no consistent language strategy; official requirements are unavailable. |
| 8. Physical object naming | PARTIALLY COMPLIANT | Current SQL object names follow consistent table/index/constraint patterns. The project does not define a complete policy for views, partitions, materialized views, or analytics objects. |
| 9. Licensing, devices and sessions | NOT APPLICABLE | `user_session` is in B33, but distinct licensing/device management is not in the B1–B35 SQL inventory. Treat those domains as future scope unless the docket says otherwise. |
| 10. Money, subscriptions and history | PARTIALLY COMPLIANT | Job and gig amounts use `NUMERIC` and currency columns; external earnings references exist. Subscription/wallet ledgers are not implemented in B1–B35, and money-domain requirements cannot be checked without the docket. |
| Database access control | PARTIALLY COMPLIANT | B33 models roles/permissions and mapping tables. There are no database grants, RLS policies, or demonstrated application roles. RBAC tables alone do not prove access enforcement. |
Append-only audit behavior | PARTIALLY COMPLIANT | B33 audit_log trigger rejects UPDATE/DELETE/TRUNCATE with SQLSTATE `55000`; other histories have mutation triggers. Effective privilege restrictions and owner separation are only recommended, not implemented. |
Credential protection | PARTIALLY COMPLIANT | Credential and session-token hash columns are present and checked for minimum length. DDL cannot establish that a suitable password KDF is used or that raw tokens never enter logs. |
External integration boundaries | PARTIALLY COMPLIANT | External handoff/earnings references are stored; several cross-module identifiers are documented. Phase 1 user/organisation identifiers lack FKs to the later B33/B34 entities. |
Referential integrity | PARTIALLY COMPLIANT | Most within-module relationships are enforced. Missing external Phase 1 FKs and some cross-row questionnaire consistency checks remain. |
Transactional consistency | PARTIALLY COMPLIANT | B34 hierarchy and B35 worker assignment checks use transaction advisory locks; current tests do not exercise two-session concurrency. Other multi-row workflow atomicity depends on application transactions. |

## High-priority follow-up

1. Supply the official docket and repeat the comparison against exact Section 5 language.
2. Obtain retained PostgreSQL output for each claimed schema/test run and confirm the PostgreSQL server version.
3. Keep B34 and B35 two-session scenarios marked **NOT EXECUTED** until both session outputs and SQLSTATEs are recorded.
4. Review additive Phase 1 FK migrations only after checking existing rows and receiving explicit approval.
5. Define deployment roles/privileges for `audit_log` and other append-only tables; verify owners cannot be application roles.
