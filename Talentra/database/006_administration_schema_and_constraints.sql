-- Talentra B33: Administration schema and constraints.
-- Run after 001-005. Phase 1 SQL files and tables are not modified.
BEGIN;

CREATE TABLE platform_user (
    user_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    public_user_id UUID NOT NULL DEFAULT gen_random_uuid(),
    full_name VARCHAR(150) NOT NULL,
    email VARCHAR(255) NOT NULL,
    phone_number VARCHAR(20),
    user_type VARCHAR(30) NOT NULL,
    account_status VARCHAR(20) NOT NULL,
    email_verified BOOLEAN NOT NULL DEFAULT FALSE,
    phone_verified BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_platform_user_public_user_id UNIQUE (public_user_id),
    CONSTRAINT ck_platform_user_full_name CHECK (length(trim(full_name)) > 0),
    CONSTRAINT ck_platform_user_email CHECK (
        length(trim(email)) > 0
        AND position('@' IN email) > 1
        AND position('.' IN split_part(email, '@', 2)) > 1
    ),
    CONSTRAINT ck_platform_user_user_type CHECK (
        user_type IN ('CANDIDATE', 'EMPLOYER', 'RECRUITER', 'CONSULTANT', 'ADMIN')
    ),
    CONSTRAINT ck_platform_user_account_status CHECK (
        account_status IN ('ACTIVE', 'INACTIVE', 'SUSPENDED', 'BLOCKED')
    )
);

CREATE UNIQUE INDEX uq_platform_user_email_ci
    ON platform_user (lower(trim(email)));

CREATE TABLE user_credential (
    credential_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id BIGINT NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    password_updated_at TIMESTAMPTZ,
    failed_attempts INTEGER NOT NULL DEFAULT 0,
    locked_until TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_user_credential_user
        FOREIGN KEY (user_id) REFERENCES platform_user (user_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT ck_user_credential_hash CHECK (
        length(trim(password_hash)) >= 32
    ),
    CONSTRAINT ck_user_credential_failed_attempts CHECK (failed_attempts >= 0),
    CONSTRAINT ck_user_credential_lock_time CHECK (
        locked_until IS NULL OR locked_until > created_at
    )
);

CREATE INDEX idx_user_credential_user_id ON user_credential (user_id);

CREATE TABLE role (
    role_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    role_name VARCHAR(100) NOT NULL,
    role_description TEXT,
    is_system_role BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_role_role_name UNIQUE (role_name),
    CONSTRAINT ck_role_name CHECK (length(trim(role_name)) > 0)
);

CREATE TABLE permission (
    permission_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    permission_code VARCHAR(100) NOT NULL,
    permission_name VARCHAR(150) NOT NULL,
    permission_description TEXT,
    module_name VARCHAR(100) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_permission_code UNIQUE (permission_code),
    CONSTRAINT ck_permission_code CHECK (length(trim(permission_code)) > 0),
    CONSTRAINT ck_permission_name CHECK (length(trim(permission_name)) > 0),
    CONSTRAINT ck_permission_module_name CHECK (length(trim(module_name)) > 0)
);

CREATE TABLE user_role (
    user_role_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id BIGINT NOT NULL,
    role_id UUID NOT NULL,
    assigned_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    assigned_by BIGINT,
    expires_at TIMESTAMPTZ,
    CONSTRAINT fk_user_role_user
        FOREIGN KEY (user_id) REFERENCES platform_user (user_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_user_role_role
        FOREIGN KEY (role_id) REFERENCES role (role_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_user_role_assigned_by
        FOREIGN KEY (assigned_by) REFERENCES platform_user (user_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT uq_user_role_pair UNIQUE (user_id, role_id),
    CONSTRAINT ck_user_role_expiry CHECK (
        expires_at IS NULL OR expires_at > assigned_at
    )
);

CREATE INDEX idx_user_role_role_id ON user_role (role_id);

CREATE TABLE role_permission (
    role_permission_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    role_id UUID NOT NULL,
    permission_id UUID NOT NULL,
    assigned_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    assigned_by BIGINT,
    CONSTRAINT fk_role_permission_role
        FOREIGN KEY (role_id) REFERENCES role (role_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_role_permission_permission
        FOREIGN KEY (permission_id) REFERENCES permission (permission_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_role_permission_assigned_by
        FOREIGN KEY (assigned_by) REFERENCES platform_user (user_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT uq_role_permission_pair UNIQUE (role_id, permission_id)
);

CREATE INDEX idx_role_permission_permission_id
    ON role_permission (permission_id);

CREATE TABLE user_session (
    session_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id BIGINT NOT NULL,
    session_token_hash VARCHAR(255) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    expires_at TIMESTAMPTZ NOT NULL,
    revoked_at TIMESTAMPTZ,
    session_status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    CONSTRAINT fk_user_session_user
        FOREIGN KEY (user_id) REFERENCES platform_user (user_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT uq_user_session_token_hash UNIQUE (session_token_hash),
    CONSTRAINT ck_user_session_token_hash CHECK (
        length(trim(session_token_hash)) >= 32
    ),
    CONSTRAINT ck_user_session_status CHECK (
        session_status IN ('ACTIVE', 'EXPIRED', 'REVOKED')
    ),
    CONSTRAINT ck_user_session_expiry CHECK (expires_at > created_at),
    CONSTRAINT ck_user_session_revocation_time CHECK (
        revoked_at IS NULL OR revoked_at >= created_at
    ),
    CONSTRAINT ck_user_session_revoked_state CHECK (
        (session_status = 'REVOKED') = (revoked_at IS NOT NULL)
    )
);

CREATE INDEX idx_user_session_user_status
    ON user_session (user_id, session_status);

CREATE TABLE audit_log (
    audit_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id BIGINT,
    action VARCHAR(100) NOT NULL,
    entity_name VARCHAR(100) NOT NULL,
    entity_id VARCHAR(100),
    action_details JSONB,
    ip_address INET,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_audit_log_user
        FOREIGN KEY (user_id) REFERENCES platform_user (user_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT ck_audit_log_action CHECK (length(trim(action)) > 0),
    CONSTRAINT ck_audit_log_entity CHECK (length(trim(entity_name)) > 0)
);

CREATE INDEX idx_audit_log_created_at ON audit_log (created_at);
CREATE INDEX idx_audit_log_user_created_at ON audit_log (user_id, created_at);

CREATE FUNCTION reject_audit_log_mutation()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    RAISE EXCEPTION 'audit_log is append-only; UPDATE, DELETE and TRUNCATE are prohibited'
        USING ERRCODE = '55000';
END;
$$;

CREATE TRIGGER trg_audit_log_append_only
    BEFORE UPDATE OR DELETE OR TRUNCATE ON audit_log
    FOR EACH STATEMENT
    EXECUTE FUNCTION reject_audit_log_mutation();

CREATE TABLE user_consent (
    consent_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id BIGINT NOT NULL,
    consent_type VARCHAR(100) NOT NULL,
    consent_status VARCHAR(20) NOT NULL,
    policy_version VARCHAR(50) NOT NULL,
    consented_at TIMESTAMPTZ,
    withdrawn_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_user_consent_user
        FOREIGN KEY (user_id) REFERENCES platform_user (user_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT ck_user_consent_type CHECK (length(trim(consent_type)) > 0),
    CONSTRAINT ck_user_consent_policy_version CHECK (
        length(trim(policy_version)) > 0
    ),
    CONSTRAINT ck_user_consent_status CHECK (
        consent_status IN ('GRANTED', 'WITHDRAWN', 'DENIED')
    ),
    CONSTRAINT ck_user_consent_withdrawal_time CHECK (
        withdrawn_at IS NULL OR withdrawn_at >= created_at
    ),
    CONSTRAINT ck_user_consent_withdrawn_state CHECK (
        (consent_status = 'WITHDRAWN') = (withdrawn_at IS NOT NULL)
    )
);

CREATE INDEX idx_user_consent_user_type
    ON user_consent (user_id, consent_type);

CREATE TABLE user_block_list (
    block_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    blocker_user_id BIGINT NOT NULL,
    blocked_user_id BIGINT NOT NULL,
    reason TEXT,
    block_status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    removed_at TIMESTAMPTZ,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_user_block_list_blocker
        FOREIGN KEY (blocker_user_id) REFERENCES platform_user (user_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_user_block_list_blocked
        FOREIGN KEY (blocked_user_id) REFERENCES platform_user (user_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT ck_user_block_list_status CHECK (
        block_status IN ('ACTIVE', 'REMOVED')
    ),
    CONSTRAINT ck_user_block_list_not_self CHECK (
        blocker_user_id <> blocked_user_id
    ),
    CONSTRAINT ck_user_block_list_removed_at CHECK (
        removed_at IS NULL OR removed_at >= created_at
    ),
    CONSTRAINT ck_user_block_list_removed_state CHECK (
        (block_status = 'REMOVED') = (removed_at IS NOT NULL)
    )
);

CREATE UNIQUE INDEX uq_user_block_list_active_pair
    ON user_block_list (blocker_user_id, blocked_user_id)
    WHERE block_status = 'ACTIVE';

COMMENT ON TABLE platform_user IS
    'Shared internal user identity. BIGINT is retained for Phase 1 compatibility; expose public_user_id externally.';
COMMENT ON COLUMN user_credential.password_hash IS
    'Password hash only. Applications should use a password KDF such as Argon2id; plaintext passwords are prohibited.';
COMMENT ON COLUMN user_session.session_token_hash IS
    'Cryptographic hash of the session token. Never store or log the raw token.';
COMMENT ON TABLE audit_log IS
    'Append-only audit trail. The application role must not own this table and must not receive UPDATE, DELETE or TRUNCATE privileges.';

-- After creating the application role, grant only the required audit_log
-- privileges (normally SELECT and INSERT); do not grant UPDATE, DELETE or
-- TRUNCATE. Table owners and superusers can bypass triggers and must be
-- reserved for controlled administration.

COMMIT;
