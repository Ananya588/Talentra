-- Talentra B35: Gig Marketplace schema and constraints.
-- Run after 006_administration_schema_and_constraints.sql and
-- 007_organisation_schema_and_constraints.sql.
BEGIN;

CREATE TABLE gig_request (
    gig_request_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    organisation_id BIGINT NOT NULL,
    title VARCHAR(200) NOT NULL,
    description TEXT,
    gig_category VARCHAR(100) NOT NULL,
    required_workers INTEGER NOT NULL,
    request_status VARCHAR(30) NOT NULL DEFAULT 'DRAFT',
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_gig_request_organisation
        FOREIGN KEY (organisation_id) REFERENCES organisation (organisation_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT ck_gig_request_title CHECK (length(trim(title)) > 0),
    CONSTRAINT ck_gig_request_category CHECK (length(trim(gig_category)) > 0),
    CONSTRAINT ck_gig_request_workers CHECK (required_workers > 0),
    CONSTRAINT ck_gig_request_status CHECK (
        request_status IN ('DRAFT', 'OPEN', 'CLOSED', 'CANCELLED', 'COMPLETED')
    )
);

CREATE INDEX idx_gig_request_organisation_status
    ON gig_request (organisation_id, request_status);

CREATE TABLE gig_request_window (
    window_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    gig_request_id UUID NOT NULL,
    start_time TIMESTAMPTZ NOT NULL,
    end_time TIMESTAMPTZ NOT NULL,
    timezone VARCHAR(50) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_gig_request_window_request
        FOREIGN KEY (gig_request_id) REFERENCES gig_request (gig_request_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT uq_gig_request_window_request_window
        UNIQUE (gig_request_id, window_id),
    CONSTRAINT ck_gig_request_window_time CHECK (end_time > start_time),
    CONSTRAINT ck_gig_request_window_timezone CHECK (
        length(trim(timezone)) > 0
    )
);

CREATE INDEX idx_gig_request_window_time
    ON gig_request_window (start_time, end_time);

CREATE TABLE gig_pricing (
    pricing_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    gig_request_id UUID NOT NULL,
    pricing_type VARCHAR(30) NOT NULL,
    amount NUMERIC(12,2) NOT NULL,
    currency_code CHAR(3) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_gig_pricing_request
        FOREIGN KEY (gig_request_id) REFERENCES gig_request (gig_request_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT ck_gig_pricing_type CHECK (
        pricing_type IN ('FIXED', 'HOURLY', 'DAILY')
    ),
    CONSTRAINT ck_gig_pricing_amount CHECK (amount > 0),
    CONSTRAINT ck_gig_pricing_currency CHECK (
        currency_code ~ '^[A-Z]{3}$'
    )
);

CREATE INDEX idx_gig_pricing_request ON gig_pricing (gig_request_id);

CREATE TABLE gig_worker_profile (
    gig_worker_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id BIGINT NOT NULL,
    worker_bio TEXT,
    experience_years NUMERIC(4,1),
    worker_status VARCHAR(30) NOT NULL DEFAULT 'ACTIVE',
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_gig_worker_profile_user
        FOREIGN KEY (user_id) REFERENCES platform_user (user_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT uq_gig_worker_profile_user UNIQUE (user_id),
    CONSTRAINT ck_gig_worker_profile_experience CHECK (
        experience_years IS NULL OR experience_years >= 0
    ),
    CONSTRAINT ck_gig_worker_profile_status CHECK (
        worker_status IN ('ACTIVE', 'INACTIVE', 'SUSPENDED', 'BLOCKED')
    )
);

CREATE TABLE gig_worker_availability (
    availability_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    gig_worker_id UUID NOT NULL,
    available_from TIMESTAMPTZ NOT NULL,
    available_to TIMESTAMPTZ NOT NULL,
    availability_status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_gig_worker_availability_worker
        FOREIGN KEY (gig_worker_id) REFERENCES gig_worker_profile (gig_worker_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT ck_gig_worker_availability_time CHECK (
        available_to > available_from
    ),
    CONSTRAINT ck_gig_worker_availability_status CHECK (
        availability_status IN ('AVAILABLE', 'UNAVAILABLE')
    )
);

CREATE TABLE gig_application (
    application_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    gig_request_id UUID NOT NULL,
    gig_worker_id UUID NOT NULL,
    application_status VARCHAR(30) NOT NULL DEFAULT 'APPLIED',
    applied_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    reviewed_at TIMESTAMPTZ,
    application_message TEXT,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_gig_application_request
        FOREIGN KEY (gig_request_id) REFERENCES gig_request (gig_request_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_gig_application_worker
        FOREIGN KEY (gig_worker_id) REFERENCES gig_worker_profile (gig_worker_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT uq_gig_application_request_worker
        UNIQUE (gig_request_id, gig_worker_id),
    CONSTRAINT uq_gig_application_assignment_reference
        UNIQUE (application_id, gig_request_id, gig_worker_id),
    CONSTRAINT ck_gig_application_status CHECK (
        application_status IN ('APPLIED', 'SHORTLISTED', 'ACCEPTED', 'REJECTED', 'WITHDRAWN')
    ),
    CONSTRAINT ck_gig_application_reviewed_at CHECK (
        reviewed_at IS NULL OR reviewed_at >= applied_at
    )
);

CREATE INDEX idx_gig_application_worker
    ON gig_application (gig_worker_id, application_status);

CREATE FUNCTION enforce_gig_worker_eligible()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_worker_status VARCHAR(30);
    v_account_status VARCHAR(20);
BEGIN
    PERFORM pg_advisory_xact_lock(
        hashtextextended(NEW.gig_worker_id::TEXT, 0)
    );

    SELECT wp.worker_status, pu.account_status
      INTO v_worker_status, v_account_status
    FROM gig_worker_profile AS wp
    JOIN platform_user AS pu ON pu.user_id = wp.user_id
    WHERE wp.gig_worker_id = NEW.gig_worker_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'gig worker % does not exist', NEW.gig_worker_id
            USING ERRCODE = '23503';
    END IF;

    IF v_worker_status <> 'ACTIVE' OR v_account_status <> 'ACTIVE' THEN
        RAISE EXCEPTION 'only active platform users with active gig worker profiles may apply or be assigned';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM gig_worker_block_list AS b
        WHERE b.gig_worker_id = NEW.gig_worker_id
          AND b.block_status = 'ACTIVE'
    ) THEN
        RAISE EXCEPTION 'blocked gig workers may not apply or be assigned';
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_gig_application_worker_eligible
    BEFORE INSERT OR UPDATE OF gig_worker_id ON gig_application
    FOR EACH ROW
    EXECUTE FUNCTION enforce_gig_worker_eligible();

CREATE TABLE gig_assignment (
    assignment_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    gig_request_id UUID NOT NULL,
    window_id UUID NOT NULL,
    application_id UUID,
    gig_worker_id UUID NOT NULL,
    assignment_status VARCHAR(30) NOT NULL DEFAULT 'ASSIGNED',
    assigned_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    started_at TIMESTAMPTZ,
    completed_at TIMESTAMPTZ,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_gig_assignment_request
        FOREIGN KEY (gig_request_id) REFERENCES gig_request (gig_request_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_gig_assignment_request_window
        FOREIGN KEY (gig_request_id, window_id)
        REFERENCES gig_request_window (gig_request_id, window_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_gig_assignment_application_consistency
        FOREIGN KEY (application_id, gig_request_id, gig_worker_id)
        REFERENCES gig_application (application_id, gig_request_id, gig_worker_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_gig_assignment_worker
        FOREIGN KEY (gig_worker_id) REFERENCES gig_worker_profile (gig_worker_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT uq_gig_assignment_application
        UNIQUE (application_id),
    CONSTRAINT ck_gig_assignment_status CHECK (
        assignment_status IN ('ASSIGNED', 'IN_PROGRESS', 'COMPLETED', 'CANCELLED')
    ),
    CONSTRAINT ck_gig_assignment_started_at CHECK (
        started_at IS NULL OR started_at >= assigned_at
    ),
    CONSTRAINT ck_gig_assignment_completed_at CHECK (
        completed_at IS NULL
        OR started_at IS NULL
        OR completed_at >= started_at
    )
);

COMMENT ON COLUMN gig_assignment.application_id IS
    'Nullable in the Milestone 9 column definition; NULL/direct assignments are rejected until that workflow is explicitly approved.';

CREATE INDEX idx_gig_assignment_worker_status
    ON gig_assignment (gig_worker_id, assignment_status);

CREATE FUNCTION enforce_gig_assignment_integrity()
RETURNS TRIGGER
LANGUAGE plpgsql
VOLATILE
AS $$
DECLARE
    v_lock_key BIGINT;
    v_old_lock_key BIGINT;
    v_new_lock_key BIGINT;
    v_window_start TIMESTAMPTZ;
    v_window_end TIMESTAMPTZ;
    v_application_status VARCHAR(30);
    v_worker_status VARCHAR(30);
    v_account_status VARCHAR(20);
BEGIN
    IF NEW.application_id IS NULL THEN
        RAISE EXCEPTION 'direct assignments are disabled until the workflow is explicitly approved';
    END IF;

    v_new_lock_key := hashtextextended(NEW.gig_worker_id::TEXT, 0);
    IF TG_OP = 'UPDATE' THEN
        v_old_lock_key := hashtextextended(OLD.gig_worker_id::TEXT, 0);
        IF v_old_lock_key <> v_new_lock_key THEN
            IF v_old_lock_key < v_new_lock_key THEN
                PERFORM pg_advisory_xact_lock(v_old_lock_key);
                PERFORM pg_advisory_xact_lock(v_new_lock_key);
            ELSE
                PERFORM pg_advisory_xact_lock(v_new_lock_key);
                PERFORM pg_advisory_xact_lock(v_old_lock_key);
            END IF;
        ELSE
            PERFORM pg_advisory_xact_lock(v_new_lock_key);
        END IF;
    ELSE
        PERFORM pg_advisory_xact_lock(v_new_lock_key);
    END IF;

    SELECT w.start_time, w.end_time
      INTO v_window_start, v_window_end
    FROM gig_request_window AS w
    WHERE w.gig_request_id = NEW.gig_request_id
      AND w.window_id = NEW.window_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'assignment window must belong to its gig request'
            USING ERRCODE = '23503';
    END IF;

    SELECT wp.worker_status, pu.account_status
      INTO v_worker_status, v_account_status
    FROM gig_worker_profile AS wp
    JOIN platform_user AS pu ON pu.user_id = wp.user_id
    WHERE wp.gig_worker_id = NEW.gig_worker_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'gig worker % does not exist', NEW.gig_worker_id
            USING ERRCODE = '23503';
    END IF;

    IF v_worker_status <> 'ACTIVE' OR v_account_status <> 'ACTIVE' THEN
        RAISE EXCEPTION 'only active platform users with active gig worker profiles may be assigned';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM gig_worker_block_list AS b
        WHERE b.gig_worker_id = NEW.gig_worker_id
          AND b.block_status = 'ACTIVE'
    ) THEN
        RAISE EXCEPTION 'blocked gig workers may not be assigned';
    END IF;

    IF NEW.application_id IS NOT NULL THEN
        SELECT a.application_status
          INTO v_application_status
        FROM gig_application AS a
        WHERE a.application_id = NEW.application_id
          AND a.gig_request_id = NEW.gig_request_id
          AND a.gig_worker_id = NEW.gig_worker_id
        FOR UPDATE;

        IF NOT FOUND THEN
            RAISE EXCEPTION 'linked application must match the assignment request and worker'
                USING ERRCODE = '23503';
        END IF;

        IF v_application_status <> 'ACCEPTED' THEN
            RAISE EXCEPTION 'only ACCEPTED applications may create linked assignments';
        END IF;
    END IF;

    IF NEW.assignment_status IN ('ASSIGNED', 'IN_PROGRESS') THEN
        IF NOT EXISTS (
            SELECT 1
            FROM gig_worker_availability AS av
            WHERE av.gig_worker_id = NEW.gig_worker_id
              AND av.availability_status = 'AVAILABLE'
              AND av.available_from <= v_window_start
              AND av.available_to >= v_window_end
        ) THEN
            RAISE EXCEPTION 'active assignment window must be covered by worker availability';
        END IF;

        IF EXISTS (
            SELECT 1
            FROM gig_worker_availability AS av
            WHERE av.gig_worker_id = NEW.gig_worker_id
              AND av.availability_status = 'UNAVAILABLE'
              AND tstzrange(av.available_from, av.available_to, '[)')
                  && tstzrange(v_window_start, v_window_end, '[)')
        ) THEN
            RAISE EXCEPTION 'an UNAVAILABLE period conflicts with the active assignment window';
        END IF;

        IF EXISTS (
            SELECT 1
            FROM gig_assignment AS a
            JOIN gig_request_window AS w
              ON w.gig_request_id = a.gig_request_id
             AND w.window_id = a.window_id
            WHERE a.gig_worker_id = NEW.gig_worker_id
              AND a.assignment_status IN ('ASSIGNED', 'IN_PROGRESS')
              AND (TG_OP <> 'UPDATE' OR a.assignment_id <> OLD.assignment_id)
              AND tstzrange(w.start_time, w.end_time, '[)')
                  && tstzrange(v_window_start, v_window_end, '[)')
        ) THEN
            RAISE EXCEPTION 'worker has an overlapping active gig assignment'
                USING ERRCODE = '23P01';
        END IF;
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_gig_assignment_integrity
    BEFORE INSERT OR UPDATE OF
        gig_request_id, window_id, application_id, gig_worker_id, assignment_status
    ON gig_assignment
    FOR EACH ROW
    EXECUTE FUNCTION enforce_gig_assignment_integrity();

CREATE FUNCTION protect_assigned_gig_application()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.application_status <> 'ACCEPTED'
       AND EXISTS (
           SELECT 1
           FROM gig_assignment AS a
           WHERE a.application_id = OLD.application_id
       ) THEN
        RAISE EXCEPTION 'an application linked to an assignment must remain ACCEPTED';
    END IF;
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_gig_application_assigned_status
    BEFORE UPDATE OF application_status ON gig_application
    FOR EACH ROW
    EXECUTE FUNCTION protect_assigned_gig_application();

CREATE TABLE gig_handoff_reference (
    handoff_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    assignment_id UUID NOT NULL,
    external_system VARCHAR(100) NOT NULL,
    external_reference VARCHAR(255) NOT NULL,
    handoff_status VARCHAR(30) NOT NULL DEFAULT 'PENDING',
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_gig_handoff_assignment
        FOREIGN KEY (assignment_id) REFERENCES gig_assignment (assignment_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT uq_gig_handoff_external_reference
        UNIQUE (external_system, external_reference),
    CONSTRAINT ck_gig_handoff_values CHECK (
        length(trim(external_system)) > 0
        AND length(trim(external_reference)) > 0
    ),
    CONSTRAINT ck_gig_handoff_status CHECK (
        handoff_status IN ('PENDING', 'COMPLETED', 'FAILED')
    )
);

CREATE INDEX idx_gig_handoff_assignment
    ON gig_handoff_reference (assignment_id);

CREATE TABLE gig_earnings_reference (
    earnings_reference_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    assignment_id UUID NOT NULL,
    external_system VARCHAR(100) NOT NULL,
    external_reference VARCHAR(255) NOT NULL,
    currency_code CHAR(3) NOT NULL,
    amount_reference NUMERIC(12,2),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_gig_earnings_assignment
        FOREIGN KEY (assignment_id) REFERENCES gig_assignment (assignment_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT uq_gig_earnings_external_reference
        UNIQUE (external_system, external_reference),
    CONSTRAINT ck_gig_earnings_values CHECK (
        length(trim(external_system)) > 0
        AND length(trim(external_reference)) > 0
    ),
    CONSTRAINT ck_gig_earnings_currency CHECK (
        currency_code ~ '^[A-Z]{3}$'
    ),
    CONSTRAINT ck_gig_earnings_amount CHECK (
        amount_reference IS NULL OR amount_reference >= 0
    )
);

CREATE INDEX idx_gig_earnings_assignment
    ON gig_earnings_reference (assignment_id);

CREATE TABLE gig_worker_block_list (
    block_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    gig_worker_id UUID NOT NULL,
    reason TEXT,
    block_status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    removed_at TIMESTAMPTZ,
    CONSTRAINT fk_gig_worker_block_list_worker
        FOREIGN KEY (gig_worker_id) REFERENCES gig_worker_profile (gig_worker_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT ck_gig_worker_block_list_status CHECK (
        block_status IN ('ACTIVE', 'REMOVED')
    ),
    CONSTRAINT ck_gig_worker_block_list_removed_at CHECK (
        removed_at IS NULL OR removed_at >= created_at
    ),
    CONSTRAINT ck_gig_worker_block_list_removed_state CHECK (
        (block_status = 'REMOVED') = (removed_at IS NOT NULL)
    )
);

CREATE UNIQUE INDEX uq_gig_worker_block_list_active_worker
    ON gig_worker_block_list (gig_worker_id)
    WHERE block_status = 'ACTIVE';

CREATE FUNCTION serialize_gig_worker_block_changes()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    PERFORM pg_advisory_xact_lock(
        hashtextextended(NEW.gig_worker_id::TEXT, 0)
    );
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_gig_worker_block_list_serialized
    BEFORE INSERT OR UPDATE OF gig_worker_id, block_status
    ON gig_worker_block_list
    FOR EACH ROW
    EXECUTE FUNCTION serialize_gig_worker_block_changes();

CREATE TABLE gig_rating (
    rating_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    assignment_id UUID NOT NULL,
    rated_by_user_id BIGINT NOT NULL,
    rating_score SMALLINT NOT NULL,
    feedback TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_gig_rating_assignment
        FOREIGN KEY (assignment_id) REFERENCES gig_assignment (assignment_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_gig_rating_user
        FOREIGN KEY (rated_by_user_id) REFERENCES platform_user (user_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT uq_gig_rating_assignment_user
        UNIQUE (assignment_id, rated_by_user_id),
    CONSTRAINT ck_gig_rating_score CHECK (rating_score BETWEEN 1 AND 5)
);

CREATE INDEX idx_gig_rating_assignment
    ON gig_rating (assignment_id);

COMMENT ON FUNCTION enforce_gig_assignment_integrity() IS
    'Serializes assignment writes per worker with a transaction advisory lock, then validates application, availability, block and time-window overlap rules.';

COMMIT;
