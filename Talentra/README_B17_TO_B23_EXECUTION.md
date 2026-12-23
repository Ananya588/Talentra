# Talentra Phase 1 — B17 to B23 Execution Guide

## Status and evidence

This guide documents the Phase 1 SQL/test files and safe execution order. It does **not** certify that they ran in the current database.

- Prior project notes report B21 6/6, B22 7/7, and B23 5/5 PASS. Those are historical reports, not results newly obtained in this audit.
- No complete original PostgreSQL terminal log for those Phase 1 runs was found in the workspace.
- The current audit did not connect to PostgreSQL or execute SQL.
- The B21 test was corrected to expect the append-only trigger's actual `P0001` SQLSTATE. That edited test has not been executed.
- The old Word master document contains earlier status statements and is not authoritative for current execution status. See [`documentation/Talentra_B1_to_B35_Master_Document.md`](./documentation/Talentra_B1_to_B35_Master_Document.md).

## Safe order

The intended dependency order is:

1. `database/001_foundation.sql`
2. `database/002_master_data.sql`
3. `database/003_seed_master_data.sql`
4. `database/004_profile_schema_and_constraints.sql`
5. `tests/B21_profile_constraint_tests.sql`
6. `database/005_jobs_applications_schema_and_constraints.sql`
7. `tests/B22_jobs_applications_constraint_tests.sql`
8. `tests/B23_jobs_applications_schema_validation.sql`

Scripts `004` and `005` create non-idempotent schema objects. **Do not run either against a database where the relevant tables already exist.** This is an execution-order reference, not authorization to apply DDL. Inspect the target database first and use a disposable database for revalidation.

## Commands

From the `Talentra` project directory, after confirming the intended target and role:

```powershell
psql -h 127.0.0.1 -p 5432 -U $PgRole -d talentra_db -v ON_ERROR_STOP=1 -f ".\tests\B21_profile_constraint_tests.sql"
psql -h 127.0.0.1 -p 5432 -U $PgRole -d talentra_db -v ON_ERROR_STOP=1 -f ".\tests\B22_jobs_applications_constraint_tests.sql"
psql -h 127.0.0.1 -p 5432 -U $PgRole -d talentra_db -v ON_ERROR_STOP=1 -f ".\tests\B23_jobs_applications_schema_validation.sql"
```

Only run tests after confirming their schema prerequisites exist. The first two test scripts use transactions and roll back their test rows; the B23 catalogue script is read-only. Save complete stdout/stderr and the connection/server version as execution evidence.

## Known integration boundary

The Phase 1 DDL does not add foreign keys from its legacy user/organisation identifiers to the later B33/B34 parent tables. Do not edit or rerun `004`/`005` to add them. A separate additive migration requires data checks and explicit review.

## Documentation

See [`README.md`](./README.md) for the B01–B35 document index and [`README_Phase2_Milestone10_EXECUTION.md`](./README_Phase2_Milestone10_EXECUTION.md) for B33–B35 details.
