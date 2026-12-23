# Current validation report

**Run date:** 2026-12-22  
**Database:** disposable PostgreSQL 16.16 instance  
**Scope:** schema `001`–`011` and all available SQL regression suites

## Changes completed

- Added `database/011_hardening_and_kpi_views.sql`.
- Added cross-module foreign keys for users, organisations and job/application actors.
- Enforced one immediate parent per organisation child.
- Made `candidate_resume_version` immutable history.
- Added questionnaire response/application consistency enforcement.
- Added baseline KPI views for application volume and funnel conversion.
- Added the baseline KPI definition contract in `KPI_Catalogue_and_Test_Contract.md`.
- Updated B21/B22 fixtures to comply with the newly enforced cross-module foreign keys.

## Executed results

| Suite | Result |
|---|---:|
| B21 Profile constraints | PASS — 6 checks |
| B22 Jobs and Applications constraints | PASS — 7 checks |
| B23 Jobs and Applications catalogue | PASS — 5 checks |
| B33 Administration constraints | PASS — 12 checks |
| B34 Organisation constraints | PASS — 8 checks |
| B35 Gig Marketplace constraints | PASS — 18 checks |
| Phase 2 catalogue validation | PASS |
| Phase 3/4 focused constraints | PASS |
| KPI analytics validation | PASS — 6 checks |

All fixture-based tests used rollback transactions. No production database was accessed.

## Remaining blockers

- The official docket PDF and approved KPI catalogue were not supplied; compliance and KPI targets remain provisional.
- Production roles, grants, owner separation, final RLS deployment and application authentication still require deployment-specific values and approval.
- Load, backup/restore, retention/erasure and application/API integration testing require a target environment and operational data volumes.
