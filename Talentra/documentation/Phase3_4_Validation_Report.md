# Phase 3 and 4 Validation Report

**Run date:** 2026-12-20  
**Engine:** PostgreSQL 16.16 (Apple Silicon Homebrew)  
**Database:** `talentra_phase34_validation_20261220` (disposable database)

## Schema application

Applied `001_foundation.sql` through `010_phase4_notifications_shared_analytics.sql` in dependency order with `ON_ERROR_STOP=1`. All ten scripts completed, including both phase 3 and phase 4 schema files. Catalogue check found 104 public base tables, all five target enforcement triggers, and row-level security enabled on `candidate_profile`.

## Regression and focused checks

- B33 administration tests: 12 PASS notices; transaction rolled back.
- B34 organisation tests: 8 PASS notices; transaction rolled back.
- B35 gig marketplace tests: 18 PASS notices; transaction rolled back.
- Phase 2 catalogue validation: passed, all 31 documented tables and required primary keys/indexes/triggers found.
- Phase 3/4 focused test: passed checks for active seat ceiling, active device-session ceiling, overlapping subscription rejection, append-only wallet ledger and notification delivery, and consultant-open enforcement. The test is retained as [`phase3_phase4_constraint_tests.sql`](../tests/phase3_phase4_constraint_tests.sql); fixture transaction rolled back.
- Candidate visibility RLS probe using a non-owner role: blocked requester saw zero candidate rows; candidate owner saw their own row. Probe role and data were removed/rolled back.

## Limits

This confirms schema installation and the listed single-session behaviors on PostgreSQL 16.16. It does not test simultaneous competing logins/seat allocation in multiple sessions, and does not validate production grants, owner separation, backups, performance, full data-volume behavior, or database access through the final application role. The Phase 4 docket's Section 8 KPI definitions were not available in the provided docket text, so analytics coverage remains the documented baseline rather than a complete KPI acceptance check.
