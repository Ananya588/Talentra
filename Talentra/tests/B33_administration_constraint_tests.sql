-- B33 Administration tests. Run after database/006...sql.
-- All test rows are rolled back.
BEGIN;

DO $$
DECLARE
    v_user_id BIGINT;
    v_other_user_id BIGINT;
    v_role_id UUID;
    v_permission_id UUID;
    v_audit_id UUID;
    v_access_count INTEGER;
BEGIN
    IF (
        SELECT count(*)
        FROM information_schema.tables
        WHERE table_schema = current_schema()
          AND table_name = ANY (ARRAY[
              'platform_user', 'user_credential', 'role', 'permission',
              'user_role', 'role_permission', 'user_session', 'audit_log',
              'user_consent', 'user_block_list'
          ])
    ) <> 10 THEN
        RAISE EXCEPTION 'FAIL B33: expected all 10 Administration tables';
    END IF;
    RAISE NOTICE 'PASS B33: all 10 Administration tables exist';

    INSERT INTO platform_user (
        full_name, email, user_type, account_status
    )
    VALUES ('B33 Test User', 'b33.user@example.invalid', 'ADMIN', 'ACTIVE')
    RETURNING user_id INTO v_user_id;

    INSERT INTO platform_user (
        full_name, email, user_type, account_status
    )
    VALUES ('B33 Other User', 'b33.other@example.invalid', 'CANDIDATE', 'ACTIVE')
    RETURNING user_id INTO v_other_user_id;

    INSERT INTO user_credential (user_id, password_hash)
    VALUES (v_user_id, '$argon2id$' || repeat('x', 48));

    INSERT INTO role (role_name, role_description, is_system_role)
    VALUES ('B33_TEST_ADMIN', 'B33 test role', TRUE)
    RETURNING role_id INTO v_role_id;

    INSERT INTO permission (
        permission_code, permission_name, module_name
    )
    VALUES ('B33_TEST_READ', 'B33 test permission', 'TEST')
    RETURNING permission_id INTO v_permission_id;

    INSERT INTO user_role (user_id, role_id, assigned_by)
    VALUES (v_user_id, v_role_id, v_other_user_id);

    INSERT INTO role_permission (role_id, permission_id, assigned_by)
    VALUES (v_role_id, v_permission_id, v_other_user_id);

    SELECT count(*) INTO v_access_count
    FROM user_role AS ur
    JOIN role_permission AS rp ON rp.role_id = ur.role_id
    JOIN permission AS p ON p.permission_id = rp.permission_id
    WHERE ur.user_id = v_user_id
      AND p.permission_code = 'B33_TEST_READ';
    IF v_access_count <> 1 THEN
        RAISE EXCEPTION 'FAIL B33: role-to-permission access path did not resolve';
    END IF;
    RAISE NOTICE 'PASS B33: user_role and role_permission resolve access';

    BEGIN
        INSERT INTO platform_user (
            full_name, email, user_type, account_status
        )
        VALUES ('Duplicate Email', 'B33.USER@EXAMPLE.INVALID', 'ADMIN', 'ACTIVE');
        RAISE EXCEPTION 'FAIL B33: case-insensitive duplicate email was accepted';
    EXCEPTION
        WHEN unique_violation THEN
            RAISE NOTICE 'PASS B33: case-insensitive email uniqueness enforced';
    END;

    BEGIN
        INSERT INTO user_role (user_id, role_id)
        VALUES (v_user_id, v_role_id);
        RAISE EXCEPTION 'FAIL B33: duplicate user-role mapping was accepted';
    EXCEPTION
        WHEN unique_violation THEN
            RAISE NOTICE 'PASS B33: duplicate user-role mapping rejected';
    END;

    BEGIN
        INSERT INTO role_permission (role_id, permission_id)
        VALUES (v_role_id, v_permission_id);
        RAISE EXCEPTION 'FAIL B33: duplicate role-permission mapping was accepted';
    EXCEPTION
        WHEN unique_violation THEN
            RAISE NOTICE 'PASS B33: duplicate role-permission mapping rejected';
    END;

    BEGIN
        INSERT INTO user_credential (user_id, password_hash)
        VALUES (-9223372036854775807, repeat('x', 48));
        RAISE EXCEPTION 'FAIL B33: credential with missing user was accepted';
    EXCEPTION
        WHEN foreign_key_violation THEN
            RAISE NOTICE 'PASS B33: user credential foreign key enforced';
    END;

    BEGIN
        INSERT INTO user_block_list (blocker_user_id, blocked_user_id)
        VALUES (v_user_id, v_user_id);
        RAISE EXCEPTION 'FAIL B33: self-block was accepted';
    EXCEPTION
        WHEN check_violation THEN
            RAISE NOTICE 'PASS B33: self-block rejected';
    END;

    BEGIN
        INSERT INTO user_session (
            user_id, session_token_hash, expires_at
        )
        VALUES (
            v_user_id,
            repeat('t', 48),
            CURRENT_TIMESTAMP - INTERVAL '1 minute'
        );
        RAISE EXCEPTION 'FAIL B33: session expiry before creation was accepted';
    EXCEPTION
        WHEN check_violation THEN
            RAISE NOTICE 'PASS B33: invalid session expiry rejected';
    END;

    BEGIN
        INSERT INTO user_session (
            user_id, session_token_hash, expires_at
        )
        VALUES (
            v_user_id,
            'short-hash',
            CURRENT_TIMESTAMP + INTERVAL '1 hour'
        );
        RAISE EXCEPTION 'FAIL B33: undersized session token hash was accepted';
    EXCEPTION
        WHEN check_violation THEN
            RAISE NOTICE 'PASS B33: undersized session token hash rejected';
    END;

    BEGIN
        INSERT INTO user_consent (
            user_id, consent_type, consent_status, policy_version,
            withdrawn_at
        )
        VALUES (
            v_user_id, 'B33_TEST', 'WITHDRAWN', '1',
            CURRENT_TIMESTAMP - INTERVAL '1 day'
        );
        RAISE EXCEPTION 'FAIL B33: withdrawal before record creation was accepted';
    EXCEPTION
        WHEN check_violation THEN
            RAISE NOTICE 'PASS B33: invalid consent withdrawal rejected';
    END;

    INSERT INTO audit_log (user_id, action, entity_name)
    VALUES (v_user_id, 'B33_TEST', 'platform_user')
    RETURNING audit_id INTO v_audit_id;

    BEGIN
        UPDATE audit_log SET action = 'CHANGED' WHERE audit_id = v_audit_id;
        RAISE EXCEPTION 'FAIL B33: audit log update was accepted';
    EXCEPTION
        WHEN SQLSTATE '55000' THEN
            RAISE NOTICE 'PASS B33: audit log update rejected';
    END;

    BEGIN
        DELETE FROM audit_log WHERE audit_id = v_audit_id;
        RAISE EXCEPTION 'FAIL B33: audit log delete was accepted';
    EXCEPTION
        WHEN SQLSTATE '55000' THEN
            RAISE NOTICE 'PASS B33: audit log delete rejected';
    END;
END;
$$;

ROLLBACK;
