-- Read-only catalogue validation for B33-B35.
-- Run after database/006, 007 and 008 have committed.
DO $$
DECLARE
    v_expected_tables TEXT[] := ARRAY[
        'platform_user', 'user_credential', 'role', 'permission', 'user_role',
        'role_permission', 'user_session', 'audit_log', 'user_consent',
        'user_block_list',
        'organisation', 'organisation_company_detail', 'organisation_location',
        'organisation_identifier', 'organisation_verification',
        'organisation_account', 'organisation_account_admin',
        'organisation_recruiter_mapping', 'organisation_hierarchy',
        'organisation_status_history',
        'gig_request', 'gig_request_window', 'gig_pricing',
        'gig_worker_profile', 'gig_worker_availability', 'gig_application',
        'gig_assignment', 'gig_handoff_reference', 'gig_earnings_reference',
        'gig_worker_block_list', 'gig_rating'
    ];
    v_missing TEXT;
    v_missing_pks TEXT;
BEGIN
    SELECT string_agg(t.table_name, ', ' ORDER BY t.table_name)
      INTO v_missing
    FROM unnest(v_expected_tables) AS t(table_name)
    WHERE to_regclass(format('%I.%I', current_schema(), t.table_name)) IS NULL;

    IF v_missing IS NOT NULL THEN
        RAISE EXCEPTION 'FAIL Milestone 10: missing tables: %', v_missing;
    END IF;
    RAISE NOTICE 'PASS Milestone 10: all 31 documented module tables exist';

    SELECT string_agg(t.table_name, ', ' ORDER BY t.table_name)
      INTO v_missing_pks
    FROM unnest(v_expected_tables) AS t(table_name)
    WHERE NOT EXISTS (
        SELECT 1
        FROM information_schema.table_constraints AS tc
        WHERE tc.table_schema = current_schema()
          AND tc.table_name = t.table_name
          AND tc.constraint_type = 'PRIMARY KEY'
    );

    IF v_missing_pks IS NOT NULL THEN
        RAISE EXCEPTION 'FAIL Milestone 10: missing primary keys: %', v_missing_pks;
    END IF;
    RAISE NOTICE 'PASS Milestone 10: every module table has a primary key';

    IF NOT EXISTS (
        SELECT 1
        FROM information_schema.columns
        WHERE table_schema = current_schema()
          AND table_name = 'platform_user'
          AND column_name = 'user_id'
          AND data_type = 'bigint'
          AND is_identity = 'YES'
    ) OR NOT EXISTS (
        SELECT 1
        FROM information_schema.columns
        WHERE table_schema = current_schema()
          AND table_name = 'organisation'
          AND column_name = 'organisation_id'
          AND data_type = 'bigint'
          AND is_identity = 'YES'
    ) THEN
        RAISE EXCEPTION 'FAIL Milestone 10: shared identity keys must be BIGINT identity columns';
    END IF;
    RAISE NOTICE 'PASS Milestone 10: shared user and organisation IDs are BIGINT identities';

    IF NOT EXISTS (
        SELECT 1
        FROM information_schema.columns
        WHERE table_schema = current_schema()
          AND table_name = 'platform_user'
          AND column_name = 'public_user_id'
          AND udt_name = 'uuid'
    ) OR NOT EXISTS (
        SELECT 1
        FROM information_schema.columns
        WHERE table_schema = current_schema()
          AND table_name = 'organisation'
          AND column_name = 'public_organisation_id'
          AND udt_name = 'uuid'
    ) THEN
        RAISE EXCEPTION 'FAIL Milestone 10: public identity keys must be UUID';
    END IF;
    RAISE NOTICE 'PASS Milestone 10: public user and organisation IDs are UUIDs';

    IF NOT EXISTS (
        SELECT 1 FROM pg_indexes
        WHERE schemaname = current_schema()
          AND indexname = 'uq_platform_user_email_ci'
    ) THEN
        RAISE EXCEPTION 'FAIL Milestone 10: case-insensitive email index is missing';
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conname = 'ex_organisation_recruiter_mapping_active_period'
    ) THEN
        RAISE EXCEPTION 'FAIL Milestone 10: recruiter mapping range exclusion constraint is missing';
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conname = 'fk_gig_assignment_request_window'
          AND contype = 'f'
    ) OR NOT EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conname = 'fk_gig_assignment_application_consistency'
          AND contype = 'f'
    ) THEN
        RAISE EXCEPTION 'FAIL Milestone 10: gig assignment composite foreign keys are missing';
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_trigger
        WHERE tgname = 'trg_audit_log_append_only'
          AND NOT tgisinternal
    ) OR NOT EXISTS (
        SELECT 1
        FROM pg_trigger
        WHERE tgname = 'trg_organisation_hierarchy_acyclic'
          AND NOT tgisinternal
    ) OR NOT EXISTS (
        SELECT 1
        FROM pg_trigger
        WHERE tgname = 'trg_gig_assignment_integrity'
          AND NOT tgisinternal
    ) THEN
        RAISE EXCEPTION 'FAIL Milestone 10: append-only or concurrency/integrity triggers are missing';
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_trigger
        WHERE tgname = 'trg_gig_worker_block_list_serialized'
          AND NOT tgisinternal
    ) THEN
        RAISE EXCEPTION 'FAIL Milestone 10: worker block changes are not serialized with eligibility checks';
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_proc AS p
        WHERE p.oid = 'enforce_organisation_hierarchy_acyclic()'::regprocedure
          AND p.provolatile = 'v'
    ) OR NOT EXISTS (
        SELECT 1
        FROM pg_proc AS p
        WHERE p.oid = 'enforce_gig_assignment_integrity()'::regprocedure
          AND p.provolatile = 'v'
    ) THEN
        RAISE EXCEPTION 'FAIL Milestone 10: hierarchy and assignment validators must be VOLATILE';
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM pg_extension
        WHERE extname = 'btree_gist'
    ) THEN
        RAISE EXCEPTION 'FAIL Milestone 10: btree_gist extension is not installed';
    END IF;
    RAISE NOTICE 'PASS Milestone 10: critical indexes, composite keys, triggers and extension exist';
    RAISE NOTICE 'Milestone 10 catalogue validation passed.';
END;
$$;
