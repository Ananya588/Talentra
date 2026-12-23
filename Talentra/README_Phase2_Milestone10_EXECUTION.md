# Talentra Phase 2 — Milestone 10 Execution Guide

## Scope and compatibility

This package implements B33 Administration, B34 Organisation and Account, and B35 Gig Marketplace on PostgreSQL 18.3. It does not alter the Phase 1 SQL files or add foreign keys to existing Phase 1 tables. Shared `platform_user.user_id` and `organisation.organisation_id` values are `BIGINT` identity keys; their public identifiers are UUIDs.

The final Milestone 9 document lists **10** Organisation entities. The task request says 11 but enumerates only 10, so implementation follows the final document and does not invent an entity.

## Column and constraint review

The columns in the 31 implemented entities were compared with the final Milestone 9 column lists; no documented columns were omitted and no new table columns were added. The B35 composite foreign keys are backed by `UNIQUE (gig_request_id, window_id)` and `UNIQUE (application_id, gig_request_id, gig_worker_id)`. The overlap trigger compares half-open actual window ranges and considers only `ASSIGNED` and `IN_PROGRESS` assignments.

The constraint tests catch the relevant SQLSTATE conditions: B34 cycle rejection uses `23514` (`check_violation`); B35 overlap rejection uses `23P01` (`exclusion_violation`); custom B35 policy rejections use `P0001` (`raise_exception`); and the audit trigger uses `55000`, caught explicitly by SQLSTATE. The ordinary `unique_violation`, `foreign_key_violation`, and `check_violation` handlers in the suites match PostgreSQL's corresponding constraint SQLSTATEs.

## Execution order

Run each schema script once, in this order, after the Phase 1 scripts `001`–`005` are already installed:

1. `database/006_administration_schema_and_constraints.sql`
2. `database/007_organisation_schema_and_constraints.sql`
3. `database/008_gig_marketplace_schema_and_constraints.sql`
4. `database/009_phase3_licences_sourcing_subscriptions.sql`
5. `database/010_phase4_notifications_shared_analytics.sql`
6. `database/011_hardening_and_kpi_views.sql`

Then run the tests:

1. `tests/B33_administration_constraint_tests.sql`
2. `tests/B34_organisation_constraint_tests.sql`
3. `tests/B35_gig_marketplace_constraint_tests.sql`
4. `tests/phase2_milestone10_schema_validation.sql`
5. `tests/phase3_phase4_constraint_tests.sql`
6. `tests/kpi_analytics_validation.sql`

The first three test scripts wrap their test records in transactions and roll them back. The last script is a read-only catalogue validation.

## Execution status and evidence

The commands below are the planned execution sequence, not evidence that the current on-disk files have run. Prior work reported PostgreSQL MCP responses for direct schema statements and B33/B34/B35 test blocks (12/12, 8/8, and 18/18 notices, plus catalogue validation). The original logs are not retained in this workspace, and those direct statements do not prove that the current file contents were executed verbatim. Do not present them as a fresh run or as evidence for the two-session scenarios.

The hierarchy-cycle and assignment-overlap concurrency procedures below are **NOT EXECUTED**. The current audit did not connect to PostgreSQL or execute any SQL.

## PowerShell commands

From the `Talentra` project directory, set `$PgRole` to the PostgreSQL role that can create tables and install `btree_gist`, then run:

```powershell
$PgRole = "replace-with-your-postgres-role"
psql -h 127.0.0.1 -p 5432 -U $PgRole -d talentra_db -v ON_ERROR_STOP=1 -f ".\database\006_administration_schema_and_constraints.sql"
psql -h 127.0.0.1 -p 5432 -U $PgRole -d talentra_db -v ON_ERROR_STOP=1 -f ".\database\007_organisation_schema_and_constraints.sql"
psql -h 127.0.0.1 -p 5432 -U $PgRole -d talentra_db -v ON_ERROR_STOP=1 -f ".\database\008_gig_marketplace_schema_and_constraints.sql"

psql -h 127.0.0.1 -p 5432 -U $PgRole -d talentra_db -v ON_ERROR_STOP=1 -f ".\tests\B33_administration_constraint_tests.sql"
psql -h 127.0.0.1 -p 5432 -U $PgRole -d talentra_db -v ON_ERROR_STOP=1 -f ".\tests\B34_organisation_constraint_tests.sql"
psql -h 127.0.0.1 -p 5432 -U $PgRole -d talentra_db -v ON_ERROR_STOP=1 -f ".\tests\B35_gig_marketplace_constraint_tests.sql"
psql -h 127.0.0.1 -p 5432 -U $PgRole -d talentra_db -v ON_ERROR_STOP=1 -f ".\tests\phase2_milestone10_schema_validation.sql"
```

Do not rerun schema scripts against a database where these tables already exist. The schema scripts intentionally fail on duplicate objects rather than silently skipping partial installations.

## Operational notes

- `007` installs the PostgreSQL `btree_gist` extension for the recruiter-mapping exclusion constraint.
- Hierarchy changes acquire one transaction-scoped advisory lock before recursive cycle validation. The validator is `VOLATILE`, so its internal query obtains a fresh snapshot after lock acquisition under `READ COMMITTED`. The two-session procedure below can validate this ordering.
- Gig assignment writes and worker block-list changes use worker-keyed transaction advisory locks. The assignment validator is `VOLATILE` and checks actual gig-window timestamps after lock acquisition under `READ COMMITTED`; only `ASSIGNED` and `IN_PROGRESS` assignments block overlaps. Cancelled assignments are excluded. Availability records may overlap; an overlapping `UNAVAILABLE` period blocks assignment.
- The Milestone 9 `application_id` column remains nullable, but assignments with a NULL application are rejected until a direct-assignment workflow is explicitly approved.
- Audit-log application roles should receive only the required privileges (normally `SELECT` and `INSERT`), not `UPDATE`, `DELETE` or `TRUNCATE`. The trigger is an additional safeguard; table ownership and superuser privileges must remain restricted.

## Two-session concurrency validation

These are manual validation procedures, not recorded test results. Run them only in a dedicated test database or with dedicated test fixtures. Use two committed organisations with no existing hierarchy path between them for B34. For B35, prepare one active worker, two accepted applications for different requests, overlapping request windows, covering availability, and no active assignments or worker block. Retain the identifiers of these committed fixtures. Both sessions must use `READ COMMITTED`. Do not use production records.

PostgreSQL transaction-level advisory locks are held until transaction end. The B34 trigger takes one global lock before evaluating reachability; the B35 trigger takes a lock keyed by worker before checking availability and existing assignment windows. When Session A holds the relevant lock, Session B waits. After A commits, the `VOLATILE` trigger function's internal query under `READ COMMITTED` obtains a fresh snapshot and sees A's committed edge/assignment; B must then reject. The procedures only demonstrate this if Session B's output includes the expected SQLSTATE and Session A's commit is recorded.

### B34: concurrent hierarchy changes

In Session A, replace `:parent_id` and `:child_id` with the two fixture IDs. Leave the transaction open after the insert:

```sql
\set parent_id 1001
\set child_id 1002
BEGIN ISOLATION LEVEL READ COMMITTED;
INSERT INTO organisation_hierarchy (
    parent_organisation_id, child_organisation_id, relationship_type
)
VALUES (:parent_id, :child_id, 'PARENT');
```

Set the same two psql variables in Session B. Before Session A commits, run the reverse edge:

```sql
BEGIN ISOLATION LEVEL READ COMMITTED;
INSERT INTO organisation_hierarchy (
    parent_organisation_id, child_organisation_id, relationship_type
)
VALUES (:child_id, :parent_id, 'PARENT');
```

Session B should wait on the trigger's transaction-level advisory lock. Commit Session A. Session B must then fail with SQLSTATE `23514` (`check_violation`) because the committed first edge makes the reverse edge circular. Roll back Session B. If both inserts succeed, the concurrency check failed. The committed Session A edge remains test data; choose disposable fixtures and clean them up only through an explicitly approved test-data cleanup process.

### B35: concurrent overlapping assignments

Use the prepared request-window and accepted-application IDs for the same worker. In Session A, insert the first assignment and leave its transaction open:

```sql
\set request_a 11111111-1111-1111-1111-111111111111
\set window_a 22222222-2222-2222-2222-222222222222
\set accepted_application_a 33333333-3333-3333-3333-333333333333
\set worker_id 44444444-4444-4444-4444-444444444444
BEGIN ISOLATION LEVEL READ COMMITTED;
INSERT INTO gig_assignment (
    gig_request_id, window_id, application_id, gig_worker_id
)
VALUES (:'request_a'::uuid, :'window_a'::uuid, :'accepted_application_a'::uuid, :'worker_id'::uuid);
```

In Session B, set `request_b`, `window_b`, and `accepted_application_b` to the fixture UUIDs, and set `worker_id` to the same worker UUID. Before Session A commits, run the overlapping assignment:

```sql
BEGIN ISOLATION LEVEL READ COMMITTED;
INSERT INTO gig_assignment (
    gig_request_id, window_id, application_id, gig_worker_id
)
VALUES (:'request_b'::uuid, :'window_b'::uuid, :'accepted_application_b'::uuid, :'worker_id'::uuid);
```

Session B should wait on the worker-keyed transaction advisory lock. Commit Session A. Session B must then fail with SQLSTATE `23P01` (`exclusion_violation`) after its overlap check sees the active assignment. Roll back Session B. If both inserts succeed, the concurrency check failed. Session A's committed assignment is test data, so use disposable fixtures and perform any cleanup only through an explicitly approved process.
