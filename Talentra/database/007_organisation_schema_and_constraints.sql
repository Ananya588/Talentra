-- Talentra B34: Organisation and Account schema and constraints.
-- The authoritative Milestone 9 entity list contains 10 entities.
-- Run after 006_administration_schema_and_constraints.sql.
BEGIN;

CREATE EXTENSION IF NOT EXISTS btree_gist;

CREATE TABLE organisation (
    organisation_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    public_organisation_id UUID NOT NULL DEFAULT gen_random_uuid(),
    organisation_name VARCHAR(200) NOT NULL,
    organisation_type VARCHAR(30) NOT NULL,
    organisation_status VARCHAR(30) NOT NULL DEFAULT 'PENDING',
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_organisation_public_id UNIQUE (public_organisation_id),
    CONSTRAINT ck_organisation_name CHECK (
        length(trim(organisation_name)) > 0
    ),
    CONSTRAINT ck_organisation_type CHECK (
        organisation_type IN ('EMPLOYER', 'CLIENT', 'BOTH')
    ),
    CONSTRAINT ck_organisation_status CHECK (
        organisation_status IN ('ACTIVE', 'INACTIVE', 'SUSPENDED', 'PENDING')
    )
);

CREATE TABLE organisation_company_detail (
    company_detail_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    organisation_id BIGINT NOT NULL,
    legal_name VARCHAR(200) NOT NULL,
    website_url VARCHAR(255),
    industry VARCHAR(100),
    company_description TEXT,
    employee_count INTEGER,
    founded_year SMALLINT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_organisation_company_detail_org
        FOREIGN KEY (organisation_id) REFERENCES organisation (organisation_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT uq_organisation_company_detail_org UNIQUE (organisation_id),
    CONSTRAINT ck_organisation_company_detail_legal_name CHECK (
        length(trim(legal_name)) > 0
    ),
    CONSTRAINT ck_organisation_company_detail_employee_count CHECK (
        employee_count IS NULL OR employee_count >= 0
    ),
    CONSTRAINT ck_organisation_company_detail_founded_year CHECK (
        founded_year IS NULL OR founded_year BETWEEN 1 AND 9999
    )
);

CREATE TABLE organisation_location (
    location_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    organisation_id BIGINT NOT NULL,
    location_name VARCHAR(150),
    address_line1 VARCHAR(255) NOT NULL,
    address_line2 VARCHAR(255),
    city VARCHAR(100) NOT NULL,
    state VARCHAR(100) NOT NULL,
    country VARCHAR(100) NOT NULL,
    postal_code VARCHAR(20),
    is_head_office BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_organisation_location_org
        FOREIGN KEY (organisation_id) REFERENCES organisation (organisation_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT ck_organisation_location_address CHECK (
        length(trim(address_line1)) > 0
        AND length(trim(city)) > 0
        AND length(trim(state)) > 0
        AND length(trim(country)) > 0
    )
);

CREATE INDEX idx_organisation_location_org
    ON organisation_location (organisation_id);

CREATE TABLE organisation_identifier (
    identifier_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    organisation_id BIGINT NOT NULL,
    identifier_type VARCHAR(50) NOT NULL,
    identifier_value VARCHAR(100) NOT NULL,
    issuing_country VARCHAR(100) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_organisation_identifier_org
        FOREIGN KEY (organisation_id) REFERENCES organisation (organisation_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT ck_organisation_identifier_type CHECK (
        identifier_type IN ('GSTIN', 'PAN', 'CIN', 'TAX_ID', 'REGISTRATION_NO', 'OTHER')
    ),
    CONSTRAINT ck_organisation_identifier_values CHECK (
        length(trim(identifier_value)) > 0
        AND length(trim(issuing_country)) > 0
    )
);

CREATE UNIQUE INDEX uq_organisation_identifier_type_country_value
    ON organisation_identifier (
        identifier_type,
        issuing_country,
        lower(trim(identifier_value))
    );

CREATE INDEX idx_organisation_identifier_org
    ON organisation_identifier (organisation_id);

CREATE TABLE organisation_verification (
    verification_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    organisation_id BIGINT NOT NULL,
    verification_type VARCHAR(50) NOT NULL,
    verification_status VARCHAR(30) NOT NULL DEFAULT 'PENDING',
    verified_by BIGINT,
    verified_at TIMESTAMPTZ,
    rejection_reason TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_organisation_verification_org
        FOREIGN KEY (organisation_id) REFERENCES organisation (organisation_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_organisation_verification_user
        FOREIGN KEY (verified_by) REFERENCES platform_user (user_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT ck_organisation_verification_type CHECK (
        verification_type IN ('IDENTITY', 'TAX', 'REGISTRATION', 'BUSINESS')
    ),
    CONSTRAINT ck_organisation_verification_status CHECK (
        verification_status IN ('PENDING', 'VERIFIED', 'REJECTED', 'EXPIRED')
    ),
    CONSTRAINT ck_organisation_verification_verified_at CHECK (
        verification_status <> 'VERIFIED' OR verified_at IS NOT NULL
    )
);

CREATE INDEX idx_organisation_verification_org
    ON organisation_verification (organisation_id);

CREATE TABLE organisation_account (
    account_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    organisation_id BIGINT NOT NULL,
    account_name VARCHAR(150) NOT NULL,
    account_status VARCHAR(30) NOT NULL DEFAULT 'ACTIVE',
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_organisation_account_org
        FOREIGN KEY (organisation_id) REFERENCES organisation (organisation_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT uq_organisation_account_name UNIQUE (organisation_id, account_name),
    CONSTRAINT ck_organisation_account_name CHECK (
        length(trim(account_name)) > 0
    ),
    CONSTRAINT ck_organisation_account_status CHECK (
        account_status IN ('ACTIVE', 'INACTIVE', 'SUSPENDED', 'CLOSED')
    )
);

CREATE TABLE organisation_account_admin (
    account_admin_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    account_id UUID NOT NULL,
    user_id BIGINT NOT NULL,
    assigned_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    assigned_by BIGINT,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_organisation_account_admin_account
        FOREIGN KEY (account_id) REFERENCES organisation_account (account_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_organisation_account_admin_user
        FOREIGN KEY (user_id) REFERENCES platform_user (user_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_organisation_account_admin_assigned_by
        FOREIGN KEY (assigned_by) REFERENCES platform_user (user_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT uq_organisation_account_admin_pair UNIQUE (account_id, user_id)
);

CREATE INDEX idx_organisation_account_admin_user
    ON organisation_account_admin (user_id);

CREATE TABLE organisation_recruiter_mapping (
    recruiter_mapping_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    organisation_id BIGINT NOT NULL,
    recruiter_user_id BIGINT NOT NULL,
    mapped_by BIGINT,
    effective_from TIMESTAMPTZ NOT NULL,
    effective_to TIMESTAMPTZ,
    mapping_status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_organisation_recruiter_mapping_org
        FOREIGN KEY (organisation_id) REFERENCES organisation (organisation_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_organisation_recruiter_mapping_recruiter
        FOREIGN KEY (recruiter_user_id) REFERENCES platform_user (user_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_organisation_recruiter_mapping_mapped_by
        FOREIGN KEY (mapped_by) REFERENCES platform_user (user_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT ck_organisation_recruiter_mapping_status CHECK (
        mapping_status IN ('ACTIVE', 'INACTIVE')
    ),
    CONSTRAINT ck_organisation_recruiter_mapping_dates CHECK (
        effective_to IS NULL OR effective_to > effective_from
    ),
    CONSTRAINT ex_organisation_recruiter_mapping_active_period
        EXCLUDE USING gist (
            organisation_id WITH =,
            recruiter_user_id WITH =,
            tstzrange(effective_from, effective_to, '[)') WITH &&
        )
        WHERE (mapping_status = 'ACTIVE')
);

CREATE INDEX idx_organisation_recruiter_mapping_recruiter
    ON organisation_recruiter_mapping (recruiter_user_id);

CREATE TABLE organisation_hierarchy (
    hierarchy_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    parent_organisation_id BIGINT NOT NULL,
    child_organisation_id BIGINT NOT NULL,
    relationship_type VARCHAR(50) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_organisation_hierarchy_parent
        FOREIGN KEY (parent_organisation_id) REFERENCES organisation (organisation_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_organisation_hierarchy_child
        FOREIGN KEY (child_organisation_id) REFERENCES organisation (organisation_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT uq_organisation_hierarchy_parent_child
        UNIQUE (parent_organisation_id, child_organisation_id),
    CONSTRAINT ck_organisation_hierarchy_not_self CHECK (
        parent_organisation_id <> child_organisation_id
    ),
    CONSTRAINT ck_organisation_hierarchy_relationship_type CHECK (
        relationship_type IN ('PARENT', 'SUBSIDIARY', 'BRANCH')
    )
);

CREATE INDEX idx_organisation_hierarchy_child
    ON organisation_hierarchy (child_organisation_id);

CREATE FUNCTION enforce_organisation_hierarchy_acyclic()
RETURNS TRIGGER
LANGUAGE plpgsql
VOLATILE
AS $$
DECLARE
    excluded_hierarchy_id UUID;
BEGIN
    -- One transaction-scoped lock serializes all graph changes, including
    -- changes whose new edges are in different parts of the graph.
    PERFORM pg_advisory_xact_lock(1868786001, 84722);

    excluded_hierarchy_id := NULL;
    IF TG_OP = 'UPDATE' THEN
        excluded_hierarchy_id := OLD.hierarchy_id;
    END IF;

    IF EXISTS (
        WITH RECURSIVE reachable(organisation_id) AS (
            SELECT h.child_organisation_id
            FROM organisation_hierarchy AS h
            WHERE h.parent_organisation_id = NEW.child_organisation_id
              AND (
                  excluded_hierarchy_id IS NULL
                  OR h.hierarchy_id <> excluded_hierarchy_id
              )
            UNION
            SELECT h.child_organisation_id
            FROM organisation_hierarchy AS h
            JOIN reachable AS r
              ON h.parent_organisation_id = r.organisation_id
            WHERE excluded_hierarchy_id IS NULL
               OR h.hierarchy_id <> excluded_hierarchy_id
        )
        SELECT 1
        FROM reachable
        WHERE organisation_id = NEW.parent_organisation_id
    ) THEN
        RAISE EXCEPTION 'organisation hierarchy change would create a cycle'
            USING ERRCODE = '23514';
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_organisation_hierarchy_acyclic
    BEFORE INSERT OR UPDATE OF parent_organisation_id, child_organisation_id
    ON organisation_hierarchy
    FOR EACH ROW
    EXECUTE FUNCTION enforce_organisation_hierarchy_acyclic();

CREATE TABLE organisation_status_history (
    status_history_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    organisation_id BIGINT NOT NULL,
    previous_status VARCHAR(30),
    new_status VARCHAR(30) NOT NULL,
    changed_by BIGINT,
    change_reason TEXT,
    changed_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_organisation_status_history_org
        FOREIGN KEY (organisation_id) REFERENCES organisation (organisation_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_organisation_status_history_user
        FOREIGN KEY (changed_by) REFERENCES platform_user (user_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT ck_organisation_status_history_previous CHECK (
        previous_status IS NULL
        OR previous_status IN ('ACTIVE', 'INACTIVE', 'SUSPENDED', 'PENDING')
    ),
    CONSTRAINT ck_organisation_status_history_new CHECK (
        new_status IN ('ACTIVE', 'INACTIVE', 'SUSPENDED', 'PENDING')
    )
);

CREATE INDEX idx_organisation_status_history_org_time
    ON organisation_status_history (organisation_id, changed_at);

COMMENT ON TABLE organisation_hierarchy IS
    'The single source of truth for parent-child organisation relationships; no parent key is duplicated on organisation.';
COMMENT ON CONSTRAINT ex_organisation_recruiter_mapping_active_period
    ON organisation_recruiter_mapping IS
    'Rejects overlapping ACTIVE recruiter mappings using half-open [effective_from, effective_to) periods.';

COMMIT;
