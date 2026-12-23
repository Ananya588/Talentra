-- B34 Organisation and Account tests. Run after database/007...sql.
-- Requires the B33 Administration schema. All test rows are rolled back.
BEGIN;

DO $$
DECLARE
    v_user_id BIGINT;
    v_parent_id BIGINT;
    v_child_id BIGINT;
    v_grandchild_id BIGINT;
BEGIN
    IF (
        SELECT count(*)
        FROM information_schema.tables
        WHERE table_schema = current_schema()
          AND table_name = ANY (ARRAY[
              'organisation', 'organisation_company_detail',
              'organisation_location', 'organisation_identifier',
              'organisation_verification', 'organisation_account',
              'organisation_account_admin', 'organisation_recruiter_mapping',
              'organisation_hierarchy', 'organisation_status_history'
          ])
    ) <> 10 THEN
        RAISE EXCEPTION 'FAIL B34: expected the 10 documented Organisation entities';
    END IF;
    RAISE NOTICE 'PASS B34: all 10 documented Organisation tables exist';

    INSERT INTO platform_user (full_name, email, user_type, account_status)
    VALUES ('B34 Test Recruiter', 'b34.recruiter@example.invalid', 'RECRUITER', 'ACTIVE')
    RETURNING user_id INTO v_user_id;

    INSERT INTO organisation (
        organisation_name, organisation_type
    )
    VALUES ('B34 Parent', 'EMPLOYER')
    RETURNING organisation_id INTO v_parent_id;

    INSERT INTO organisation (
        organisation_name, organisation_type
    )
    VALUES ('B34 Child', 'CLIENT')
    RETURNING organisation_id INTO v_child_id;

    INSERT INTO organisation (
        organisation_name, organisation_type
    )
    VALUES ('B34 Grandchild', 'BOTH')
    RETURNING organisation_id INTO v_grandchild_id;

    BEGIN
        INSERT INTO organisation_location (
            organisation_id, address_line1, city, state, country
        )
        VALUES (
            -9223372036854775807, 'Test Address', 'Test City',
            'Test State', 'Test Country'
        );
        RAISE EXCEPTION 'FAIL B34: location for a missing organisation was accepted';
    EXCEPTION
        WHEN foreign_key_violation THEN
            RAISE NOTICE 'PASS B34: organisation foreign key enforced';
    END;

    INSERT INTO organisation_hierarchy (
        parent_organisation_id, child_organisation_id, relationship_type
    )
    VALUES
        (v_parent_id, v_child_id, 'PARENT'),
        (v_child_id, v_grandchild_id, 'SUBSIDIARY');

    BEGIN
        INSERT INTO organisation_hierarchy (
            parent_organisation_id, child_organisation_id, relationship_type
        )
        VALUES (v_grandchild_id, v_parent_id, 'BRANCH');
        RAISE EXCEPTION 'FAIL B34: circular hierarchy was accepted';
    EXCEPTION
        WHEN check_violation THEN
            RAISE NOTICE 'PASS B34: circular hierarchy rejected';
    END;

    BEGIN
        INSERT INTO organisation_hierarchy (
            parent_organisation_id, child_organisation_id, relationship_type
        )
        VALUES (v_parent_id, v_parent_id, 'PARENT');
        RAISE EXCEPTION 'FAIL B34: self-parent hierarchy was accepted';
    EXCEPTION
        WHEN check_violation THEN
            RAISE NOTICE 'PASS B34: self-parent hierarchy rejected';
    END;

    BEGIN
        INSERT INTO organisation_hierarchy (
            parent_organisation_id, child_organisation_id, relationship_type
        )
        VALUES (v_parent_id, v_child_id, 'PARENT');
        RAISE EXCEPTION 'FAIL B34: duplicate parent-child mapping was accepted';
    EXCEPTION
        WHEN unique_violation THEN
            RAISE NOTICE 'PASS B34: duplicate parent-child mapping rejected';
    END;

    INSERT INTO organisation_recruiter_mapping (
        organisation_id, recruiter_user_id, effective_from, effective_to
    )
    VALUES (
        v_parent_id, v_user_id,
        TIMESTAMPTZ '2035-01-01 00:00:00+00',
        TIMESTAMPTZ '2035-01-10 00:00:00+00'
    );

    BEGIN
        INSERT INTO organisation_recruiter_mapping (
            organisation_id, recruiter_user_id, effective_from, effective_to
        )
        VALUES (
            v_parent_id, v_user_id,
            TIMESTAMPTZ '2035-01-09 00:00:00+00',
            TIMESTAMPTZ '2035-01-20 00:00:00+00'
        );
        RAISE EXCEPTION 'FAIL B34: overlapping active recruiter mapping was accepted';
    EXCEPTION
        WHEN exclusion_violation THEN
            RAISE NOTICE 'PASS B34: overlapping active recruiter mapping rejected';
    END;

    INSERT INTO organisation_recruiter_mapping (
        organisation_id, recruiter_user_id, effective_from, effective_to
    )
    VALUES (
        v_parent_id, v_user_id,
        TIMESTAMPTZ '2035-01-10 00:00:00+00',
        TIMESTAMPTZ '2035-01-20 00:00:00+00'
    );
    RAISE NOTICE 'PASS B34: adjacent half-open recruiter mappings accepted';

    BEGIN
        INSERT INTO organisation_company_detail (
            organisation_id, legal_name
        )
        VALUES (v_parent_id, 'B34 Parent Legal Name');
        INSERT INTO organisation_company_detail (
            organisation_id, legal_name
        )
        VALUES (v_parent_id, 'Duplicate B34 Parent Legal Name');
        RAISE EXCEPTION 'FAIL B34: duplicate current company details were accepted';
    EXCEPTION
        WHEN unique_violation THEN
            RAISE NOTICE 'PASS B34: one current company detail per organisation enforced';
    END;
END;
$$;

ROLLBACK;
