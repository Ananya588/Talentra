-- B35 Gig Marketplace tests. Run after database/008...sql.
-- Requires B33 and B34. All test rows are rolled back.
BEGIN;

DO $$
DECLARE
    v_user_one BIGINT;
    v_user_two BIGINT;
    v_organisation_id BIGINT;
    v_worker_one UUID;
    v_worker_two UUID;
    v_request_one UUID;
    v_request_two UUID;
    v_request_three UUID;
    v_window_one UUID;
    v_window_two UUID;
    v_window_three UUID;
    v_application_one UUID;
    v_application_two UUID;
    v_application_for_window_check UUID;
    v_application_blocked UUID;
    v_assignment_one UUID;
    v_assignment_two UUID;
    v_rating_assignment UUID;
BEGIN
    IF (
        SELECT count(*)
        FROM information_schema.tables
        WHERE table_schema = current_schema()
          AND table_name = ANY (ARRAY[
              'gig_request', 'gig_request_window', 'gig_pricing',
              'gig_worker_profile', 'gig_worker_availability',
              'gig_application', 'gig_assignment', 'gig_handoff_reference',
              'gig_earnings_reference', 'gig_worker_block_list', 'gig_rating'
          ])
    ) <> 11 THEN
        RAISE EXCEPTION 'FAIL B35: expected all 11 Gig Marketplace tables';
    END IF;
    RAISE NOTICE 'PASS B35: all 11 Gig Marketplace tables exist';

    INSERT INTO platform_user (full_name, email, user_type, account_status)
    VALUES ('B35 Worker One', 'b35.worker1@example.invalid', 'CANDIDATE', 'ACTIVE')
    RETURNING user_id INTO v_user_one;

    INSERT INTO platform_user (full_name, email, user_type, account_status)
    VALUES ('B35 Worker Two', 'b35.worker2@example.invalid', 'CANDIDATE', 'ACTIVE')
    RETURNING user_id INTO v_user_two;

    INSERT INTO organisation (organisation_name, organisation_type)
    VALUES ('B35 Test Organisation', 'EMPLOYER')
    RETURNING organisation_id INTO v_organisation_id;

    INSERT INTO gig_worker_profile (user_id)
    VALUES (v_user_one)
    RETURNING gig_worker_id INTO v_worker_one;

    INSERT INTO gig_worker_profile (user_id)
    VALUES (v_user_two)
    RETURNING gig_worker_id INTO v_worker_two;

    INSERT INTO gig_request (
        organisation_id, title, gig_category, required_workers, request_status
    )
    VALUES (
        v_organisation_id, 'B35 Window One', 'VALIDATION', 1, 'OPEN'
    )
    RETURNING gig_request_id INTO v_request_one;

    INSERT INTO gig_request (
        organisation_id, title, gig_category, required_workers, request_status
    )
    VALUES (
        v_organisation_id, 'B35 Overlapping Window', 'VALIDATION', 1, 'OPEN'
    )
    RETURNING gig_request_id INTO v_request_two;

    INSERT INTO gig_request (
        organisation_id, title, gig_category, required_workers, request_status
    )
    VALUES (
        v_organisation_id, 'B35 Blocked Worker Window', 'VALIDATION', 1, 'OPEN'
    )
    RETURNING gig_request_id INTO v_request_three;

    BEGIN
        INSERT INTO gig_request_window (
            gig_request_id, start_time, end_time, timezone
        )
        VALUES (
            v_request_one,
            TIMESTAMPTZ '2035-02-01 10:00:00+00',
            TIMESTAMPTZ '2035-02-01 10:00:00+00',
            'UTC'
        );
        RAISE EXCEPTION 'FAIL B35: zero-length request window was accepted';
    EXCEPTION
        WHEN check_violation THEN
            RAISE NOTICE 'PASS B35: invalid gig request window rejected';
    END;

    INSERT INTO gig_request_window (
        gig_request_id, start_time, end_time, timezone
    )
    VALUES (
        v_request_one,
        TIMESTAMPTZ '2035-02-01 09:00:00+00',
        TIMESTAMPTZ '2035-02-01 12:00:00+00',
        'UTC'
    )
    RETURNING window_id INTO v_window_one;

    INSERT INTO gig_request_window (
        gig_request_id, start_time, end_time, timezone
    )
    VALUES (
        v_request_two,
        TIMESTAMPTZ '2035-02-01 11:00:00+00',
        TIMESTAMPTZ '2035-02-01 13:00:00+00',
        'UTC'
    )
    RETURNING window_id INTO v_window_two;

    INSERT INTO gig_request_window (
        gig_request_id, start_time, end_time, timezone
    )
    VALUES (
        v_request_three,
        TIMESTAMPTZ '2035-02-02 09:00:00+00',
        TIMESTAMPTZ '2035-02-02 11:00:00+00',
        'UTC'
    )
    RETURNING window_id INTO v_window_three;

    INSERT INTO gig_worker_availability (
        gig_worker_id, available_from, available_to, availability_status
    )
    VALUES
        (
            v_worker_one,
            TIMESTAMPTZ '2035-02-01 08:00:00+00',
            TIMESTAMPTZ '2035-02-01 14:00:00+00',
            'AVAILABLE'
        ),
        (
            v_worker_two,
            TIMESTAMPTZ '2035-02-01 08:00:00+00',
            TIMESTAMPTZ '2035-02-03 00:00:00+00',
            'AVAILABLE'
        );

    BEGIN
        INSERT INTO gig_worker_availability (
            gig_worker_id, available_from, available_to, availability_status
        )
        VALUES (
            v_worker_one,
            TIMESTAMPTZ '2035-02-01 11:00:00+00',
            TIMESTAMPTZ '2035-02-01 10:00:00+00',
            'AVAILABLE'
        );
        RAISE EXCEPTION 'FAIL B35: invalid worker availability interval was accepted';
    EXCEPTION
        WHEN check_violation THEN
            RAISE NOTICE 'PASS B35: invalid worker availability interval rejected';
    END;

    INSERT INTO gig_application (
        gig_request_id, gig_worker_id, application_status
    )
    VALUES (v_request_one, v_worker_one, 'APPLIED')
    RETURNING application_id INTO v_application_one;

    BEGIN
        INSERT INTO gig_application (gig_request_id, gig_worker_id)
        VALUES (v_request_one, v_worker_one);
        RAISE EXCEPTION 'FAIL B35: duplicate request-worker application was accepted';
    EXCEPTION
        WHEN unique_violation THEN
            RAISE NOTICE 'PASS B35: duplicate request-worker application rejected';
    END;

    BEGIN
        INSERT INTO gig_assignment (
            gig_request_id, window_id, application_id, gig_worker_id
        )
        VALUES (
            v_request_one, v_window_one, v_application_one, v_worker_one
        );
        RAISE EXCEPTION 'FAIL B35: non-ACCEPTED application created an assignment';
    EXCEPTION
        WHEN raise_exception THEN
            IF SQLERRM LIKE 'FAIL:%' THEN
                RAISE;
            END IF;
            RAISE NOTICE 'PASS B35: only ACCEPTED applications create linked assignments';
    END;

    UPDATE gig_application
    SET application_status = 'ACCEPTED'
    WHERE application_id = v_application_one;

    INSERT INTO gig_assignment (
        gig_request_id, window_id, application_id, gig_worker_id
    )
    VALUES (
        v_request_one, v_window_one, v_application_one, v_worker_one
    )
    RETURNING assignment_id INTO v_assignment_one;
    v_rating_assignment := v_assignment_one;
    RAISE NOTICE 'PASS B35: matching accepted application and window assignment inserted';

    BEGIN
        INSERT INTO gig_assignment (
            gig_request_id, window_id, gig_worker_id
        )
        VALUES (v_request_three, v_window_three, v_worker_two);
        RAISE EXCEPTION 'FAIL B35: unapproved direct assignment was accepted';
    EXCEPTION
        WHEN raise_exception THEN
            IF SQLERRM LIKE 'FAIL:%' THEN
                RAISE;
            END IF;
            RAISE NOTICE 'PASS B35: direct assignments remain disabled pending approval';
    END;

    INSERT INTO gig_application (
        gig_request_id, gig_worker_id, application_status
    )
    VALUES (v_request_two, v_worker_two, 'ACCEPTED')
    RETURNING application_id INTO v_application_for_window_check;

    BEGIN
        INSERT INTO gig_assignment (
            gig_request_id, window_id, application_id, gig_worker_id
        )
        VALUES (
            v_request_two, v_window_one, v_application_for_window_check, v_worker_two
        );
        RAISE EXCEPTION 'FAIL B35: window from a different request was accepted';
    EXCEPTION
        WHEN foreign_key_violation THEN
            RAISE NOTICE 'PASS B35: assignment window must belong to its request';
    END;

    BEGIN
        INSERT INTO gig_assignment (
            gig_request_id, window_id, application_id, gig_worker_id
        )
        VALUES (
            v_request_one, v_window_one, v_application_one, v_worker_two
        );
        RAISE EXCEPTION 'FAIL B35: mismatched application worker was accepted';
    EXCEPTION
        WHEN foreign_key_violation THEN
            RAISE NOTICE 'PASS B35: application request-worker consistency enforced';
    END;

    INSERT INTO gig_application (
        gig_request_id, gig_worker_id, application_status
    )
    VALUES (v_request_two, v_worker_one, 'ACCEPTED')
    RETURNING application_id INTO v_application_two;

    BEGIN
        INSERT INTO gig_assignment (
            gig_request_id, window_id, application_id, gig_worker_id
        )
        VALUES (
            v_request_two, v_window_two, v_application_two, v_worker_one
        );
        RAISE EXCEPTION 'FAIL B35: overlapping active assignment was accepted';
    EXCEPTION
        WHEN exclusion_violation THEN
            RAISE NOTICE 'PASS B35: overlapping active assignments rejected';
    END;

    UPDATE gig_assignment
    SET assignment_status = 'CANCELLED'
    WHERE assignment_id = v_assignment_one;

    BEGIN
        INSERT INTO gig_assignment (
            gig_request_id, window_id, application_id, gig_worker_id
        )
        VALUES (
            v_request_one, v_window_one, v_application_one, v_worker_one
        );
        RAISE EXCEPTION 'FAIL B35: one application produced multiple assignments';
    EXCEPTION
        WHEN unique_violation THEN
            RAISE NOTICE 'PASS B35: an application produces at most one assignment';
    END;

    INSERT INTO gig_assignment (
        gig_request_id, window_id, application_id, gig_worker_id
    )
    VALUES (
        v_request_two, v_window_two, v_application_two, v_worker_one
    )
    RETURNING assignment_id INTO v_assignment_two;
    RAISE NOTICE 'PASS B35: cancelled assignment does not block a future assignment';

    BEGIN
        UPDATE gig_application
        SET application_status = 'WITHDRAWN'
        WHERE application_id = v_application_two;
        RAISE EXCEPTION 'FAIL B35: assigned application was allowed to leave ACCEPTED';
    EXCEPTION
        WHEN raise_exception THEN
            IF SQLERRM LIKE 'FAIL:%' THEN
                RAISE;
            END IF;
            RAISE NOTICE 'PASS B35: linked application remains ACCEPTED';
    END;

    INSERT INTO gig_application (
        gig_request_id, gig_worker_id, application_status
    )
    VALUES (v_request_three, v_worker_two, 'ACCEPTED')
    RETURNING application_id INTO v_application_blocked;

    INSERT INTO gig_worker_availability (
        gig_worker_id, available_from, available_to, availability_status
    )
    VALUES (
        v_worker_two,
        TIMESTAMPTZ '2035-02-02 08:00:00+00',
        TIMESTAMPTZ '2035-02-02 12:00:00+00',
        'UNAVAILABLE'
    );

    BEGIN
        INSERT INTO gig_assignment (
            gig_request_id, window_id, application_id, gig_worker_id
        )
        VALUES (
            v_request_three, v_window_three, v_application_blocked, v_worker_two
        );
        RAISE EXCEPTION 'FAIL B35: conflicting UNAVAILABLE period was ignored';
    EXCEPTION
        WHEN raise_exception THEN
            IF SQLERRM LIKE 'FAIL:%' THEN
                RAISE;
            END IF;
            RAISE NOTICE 'PASS B35: overlapping UNAVAILABLE period blocks assignment';
    END;

    INSERT INTO gig_worker_block_list (gig_worker_id, reason)
    VALUES (v_worker_two, 'B35 test restriction');

    BEGIN
        INSERT INTO gig_application (gig_request_id, gig_worker_id)
        VALUES (v_request_three, v_worker_two);
        RAISE EXCEPTION 'FAIL B35: blocked worker application was accepted';
    EXCEPTION
        WHEN raise_exception THEN
            IF SQLERRM LIKE 'FAIL:%' THEN
                RAISE;
            END IF;
            RAISE NOTICE 'PASS B35: blocked worker cannot apply';
    END;

    BEGIN
        INSERT INTO gig_assignment (
            gig_request_id, window_id, application_id, gig_worker_id
        )
        VALUES (
            v_request_three, v_window_three, v_application_blocked, v_worker_two
        );
        RAISE EXCEPTION 'FAIL B35: blocked worker assignment was accepted';
    EXCEPTION
        WHEN raise_exception THEN
            IF SQLERRM LIKE 'FAIL:%' THEN
                RAISE;
            END IF;
            RAISE NOTICE 'PASS B35: blocked worker cannot be assigned';
    END;

    INSERT INTO gig_rating (assignment_id, rated_by_user_id, rating_score)
    VALUES (v_rating_assignment, v_user_two, 5);

    BEGIN
        INSERT INTO gig_rating (assignment_id, rated_by_user_id, rating_score)
        VALUES (v_assignment_two, v_user_two, 6);
        RAISE EXCEPTION 'FAIL B35: rating score above five was accepted';
    EXCEPTION
        WHEN check_violation THEN
            RAISE NOTICE 'PASS B35: rating score range enforced';
    END;

    INSERT INTO gig_handoff_reference (
        assignment_id, external_system, external_reference
    )
    VALUES (v_assignment_two, 'B35_TEST', 'handoff-1');

    INSERT INTO gig_earnings_reference (
        assignment_id, external_system, external_reference,
        currency_code, amount_reference
    )
    VALUES (v_assignment_two, 'B35_TEST', 'earnings-1', 'USD', 10.00);
    RAISE NOTICE 'PASS B35: external handoff and earnings references inserted';
END;
$$;

ROLLBACK;
