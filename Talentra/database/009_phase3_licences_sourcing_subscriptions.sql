-- Phase 3 (B36-B47): licences, sourcing, subscriptions, wallet and downloads.
-- PostgreSQL; run after 008_gig_marketplace_schema_and_constraints.sql.
BEGIN;
CREATE EXTENSION IF NOT EXISTS btree_gist;

CREATE TABLE subscription_plan (
 plan_id UUID PRIMARY KEY DEFAULT gen_random_uuid(), plan_code VARCHAR(40) NOT NULL UNIQUE,
 plan_name VARCHAR(150) NOT NULL, monthly_price NUMERIC(12,2) NOT NULL,
 currency_code CHAR(3) NOT NULL, credit_entitlement INTEGER NOT NULL DEFAULT 0,
 max_users INTEGER NOT NULL, max_devices_per_user INTEGER NOT NULL, is_active BOOLEAN NOT NULL DEFAULT TRUE,
 created_at TIMESTAMPTZ NOT NULL DEFAULT now(), created_by VARCHAR(150) NOT NULL,
 updated_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_by VARCHAR(150) NOT NULL, deleted_at TIMESTAMPTZ,
 CHECK(monthly_price >= 0 AND credit_entitlement >= 0 AND max_users > 0 AND max_devices_per_user > 0),
 CHECK(currency_code ~ '^[A-Z]{3}$')
);
CREATE TABLE subscription_licence (
 licence_id UUID PRIMARY KEY DEFAULT gen_random_uuid(), organisation_id BIGINT NOT NULL REFERENCES organisation(organisation_id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 plan_id UUID NOT NULL REFERENCES subscription_plan(plan_id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 licence_status VARCHAR(20) NOT NULL CHECK(licence_status IN ('PENDING','ACTIVE','PAUSED','CANCELLED','EXPIRED')),
 max_users INTEGER NOT NULL CHECK(max_users > 0), max_devices_per_user INTEGER NOT NULL CHECK(max_devices_per_user > 0),
 created_at TIMESTAMPTZ NOT NULL DEFAULT now(), created_by VARCHAR(150) NOT NULL, updated_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_by VARCHAR(150) NOT NULL, deleted_at TIMESTAMPTZ
);
CREATE TABLE licence_seat (
 seat_id UUID PRIMARY KEY DEFAULT gen_random_uuid(), licence_id UUID NOT NULL REFERENCES subscription_licence(licence_id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 user_id BIGINT NOT NULL REFERENCES platform_user(user_id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 seat_status VARCHAR(20) NOT NULL CHECK(seat_status IN ('ACTIVE','REVOKED')), assigned_at TIMESTAMPTZ NOT NULL DEFAULT now(), released_at TIMESTAMPTZ,
 created_at TIMESTAMPTZ NOT NULL DEFAULT now(), created_by VARCHAR(150) NOT NULL, updated_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_by VARCHAR(150) NOT NULL, deleted_at TIMESTAMPTZ,
 CHECK(released_at IS NULL OR released_at >= assigned_at)
);
CREATE UNIQUE INDEX uq_licence_seat_active_user ON licence_seat(licence_id,user_id) WHERE seat_status='ACTIVE' AND deleted_at IS NULL;
CREATE FUNCTION enforce_licence_seat_limit() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE v_limit INTEGER; v_active INTEGER;
BEGIN
 IF NEW.seat_status <> 'ACTIVE' OR NEW.deleted_at IS NOT NULL THEN RETURN NEW; END IF;
 PERFORM pg_advisory_xact_lock(hashtextextended(NEW.licence_id::text,1));
 SELECT max_users INTO v_limit FROM subscription_licence WHERE licence_id=NEW.licence_id AND licence_status='ACTIVE' FOR UPDATE;
 IF v_limit IS NULL THEN RAISE EXCEPTION 'active licence required for seat allocation'; END IF;
 SELECT count(*) INTO v_active FROM licence_seat WHERE licence_id=NEW.licence_id AND seat_status='ACTIVE' AND deleted_at IS NULL AND seat_id<>NEW.seat_id;
 IF v_active >= v_limit THEN RAISE EXCEPTION 'licence seat limit reached' USING ERRCODE='23514'; END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER trg_licence_seat_limit BEFORE INSERT OR UPDATE OF seat_status,deleted_at,licence_id ON licence_seat FOR EACH ROW EXECUTE FUNCTION enforce_licence_seat_limit();
CREATE TABLE registered_device (
 device_id UUID PRIMARY KEY DEFAULT gen_random_uuid(), user_id BIGINT NOT NULL REFERENCES platform_user(user_id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 device_fingerprint_hash VARCHAR(255) NOT NULL, device_label VARCHAR(150), is_revoked BOOLEAN NOT NULL DEFAULT FALSE, registered_at TIMESTAMPTZ NOT NULL DEFAULT now(), revoked_at TIMESTAMPTZ,
 created_at TIMESTAMPTZ NOT NULL DEFAULT now(), created_by VARCHAR(150) NOT NULL, updated_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_by VARCHAR(150) NOT NULL, deleted_at TIMESTAMPTZ,
 UNIQUE(user_id,device_fingerprint_hash), CHECK(revoked_at IS NULL OR revoked_at >= registered_at)
);
CREATE TABLE licence_session (
 licence_session_id UUID PRIMARY KEY DEFAULT gen_random_uuid(), seat_id UUID NOT NULL REFERENCES licence_seat(seat_id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 device_id UUID NOT NULL REFERENCES registered_device(device_id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 session_id UUID NOT NULL UNIQUE REFERENCES user_session(session_id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 started_at TIMESTAMPTZ NOT NULL DEFAULT now(), last_activity_at TIMESTAMPTZ NOT NULL DEFAULT now(), ended_at TIMESTAMPTZ,
 session_status VARCHAR(20) NOT NULL CHECK(session_status IN ('ACTIVE','EXPIRED','REVOKED')),
 created_at TIMESTAMPTZ NOT NULL DEFAULT now(), created_by VARCHAR(150) NOT NULL, updated_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_by VARCHAR(150) NOT NULL,
 CHECK(last_activity_at >= started_at), CHECK(ended_at IS NULL OR ended_at >= started_at)
);
CREATE UNIQUE INDEX uq_licence_session_active_device ON licence_session(seat_id,device_id) WHERE session_status='ACTIVE';
CREATE TABLE licence_login_attempt (
 attempt_id UUID PRIMARY KEY DEFAULT gen_random_uuid(), user_id BIGINT NOT NULL REFERENCES platform_user(user_id) ON DELETE RESTRICT,
 device_id UUID REFERENCES registered_device(device_id) ON DELETE RESTRICT, attempted_at TIMESTAMPTZ NOT NULL DEFAULT now(), outcome VARCHAR(20) NOT NULL CHECK(outcome IN ('ALLOWED','DENIED','LIMIT_REACHED')),
 created_at TIMESTAMPTZ NOT NULL DEFAULT now(), created_by VARCHAR(150) NOT NULL, updated_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_by VARCHAR(150) NOT NULL
);
CREATE TABLE licence_revocation_event (
 revocation_id UUID PRIMARY KEY DEFAULT gen_random_uuid(), device_id UUID REFERENCES registered_device(device_id) ON DELETE RESTRICT,
 licence_session_id UUID REFERENCES licence_session(licence_session_id) ON DELETE RESTRICT, revoked_by BIGINT NOT NULL REFERENCES platform_user(user_id) ON DELETE RESTRICT,
 reason VARCHAR(500) NOT NULL, revoked_at TIMESTAMPTZ NOT NULL DEFAULT now(), created_at TIMESTAMPTZ NOT NULL DEFAULT now(), created_by VARCHAR(150) NOT NULL, updated_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_by VARCHAR(150) NOT NULL,
 CHECK(device_id IS NOT NULL OR licence_session_id IS NOT NULL)
);
-- Count only live sessions. Advisory transaction lock serializes concurrent login
-- attempts for one seat before enforcing its plan's device ceiling.
CREATE FUNCTION enforce_licence_device_limit() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE v_licence UUID; v_limit INTEGER; v_live INTEGER;
BEGIN
 IF NEW.session_status <> 'ACTIVE' THEN RETURN NEW; END IF;
 SELECT ls.licence_id,ls.max_devices_per_user INTO v_licence,v_limit
 FROM licence_seat s JOIN subscription_licence ls ON ls.licence_id=s.licence_id
 WHERE s.seat_id=NEW.seat_id AND s.seat_status='ACTIVE' FOR UPDATE OF ls;
 IF v_licence IS NULL THEN RAISE EXCEPTION 'active licence seat required'; END IF;
 PERFORM pg_advisory_xact_lock(hashtextextended(NEW.seat_id::text,0));
 SELECT count(*) INTO v_live FROM licence_session WHERE seat_id=NEW.seat_id
  AND session_status='ACTIVE' AND (ended_at IS NULL OR ended_at>now())
  AND licence_session_id<>NEW.licence_session_id;
 IF v_live >= v_limit THEN
  INSERT INTO licence_login_attempt(user_id,device_id,outcome,created_by,updated_by)
   SELECT s.user_id,NEW.device_id,'LIMIT_REACHED','system:licence','system:licence' FROM licence_seat s WHERE s.seat_id=NEW.seat_id;
  RAISE EXCEPTION 'licence device limit reached' USING ERRCODE='23514';
 END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER trg_licence_device_limit BEFORE INSERT OR UPDATE OF session_status,ended_at ON licence_session FOR EACH ROW EXECUTE FUNCTION enforce_licence_device_limit();

CREATE TABLE subscription_period (
 period_id UUID PRIMARY KEY DEFAULT gen_random_uuid(), licence_id UUID NOT NULL REFERENCES subscription_licence(licence_id) ON DELETE RESTRICT,
 starts_on DATE NOT NULL, ends_on DATE, period_status VARCHAR(20) NOT NULL CHECK(period_status IN ('SCHEDULED','ACTIVE','CANCELLED','ENDED')),
 created_at TIMESTAMPTZ NOT NULL DEFAULT now(), created_by VARCHAR(150) NOT NULL, updated_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_by VARCHAR(150) NOT NULL, deleted_at TIMESTAMPTZ,
 CHECK(ends_on IS NULL OR ends_on >= starts_on), EXCLUDE USING gist (licence_id WITH =, daterange(starts_on, ends_on + 1, '[)') WITH &&) WHERE (period_status IN ('SCHEDULED','ACTIVE'))
);
CREATE TABLE payment_order (
 payment_order_id UUID PRIMARY KEY DEFAULT gen_random_uuid(), organisation_id BIGINT NOT NULL REFERENCES organisation(organisation_id) ON DELETE RESTRICT,
 period_id UUID REFERENCES subscription_period(period_id) ON DELETE RESTRICT, provider_code VARCHAR(40) NOT NULL, provider_reference VARCHAR(200) NOT NULL,
 amount NUMERIC(12,2) NOT NULL CHECK(amount >= 0), currency_code CHAR(3) NOT NULL CHECK(currency_code ~ '^[A-Z]{3}$'), payment_status VARCHAR(20) NOT NULL CHECK(payment_status IN ('PENDING','SUCCEEDED','FAILED','REFUNDED')),
 idempotency_key VARCHAR(150) NOT NULL UNIQUE, created_at TIMESTAMPTZ NOT NULL DEFAULT now(), created_by VARCHAR(150) NOT NULL, updated_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_by VARCHAR(150) NOT NULL, UNIQUE(provider_code,provider_reference)
);
CREATE TABLE invoice (
 invoice_id UUID PRIMARY KEY DEFAULT gen_random_uuid(), payment_order_id UUID NOT NULL UNIQUE REFERENCES payment_order(payment_order_id) ON DELETE RESTRICT,
 invoice_number VARCHAR(80) NOT NULL UNIQUE, issued_at TIMESTAMPTZ NOT NULL DEFAULT now(), amount NUMERIC(12,2) NOT NULL CHECK(amount >= 0), currency_code CHAR(3) NOT NULL CHECK(currency_code ~ '^[A-Z]{3}$'),
 created_at TIMESTAMPTZ NOT NULL DEFAULT now(), created_by VARCHAR(150) NOT NULL, updated_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_by VARCHAR(150) NOT NULL
);
CREATE TABLE payment_refund (
 refund_id UUID PRIMARY KEY DEFAULT gen_random_uuid(), payment_order_id UUID NOT NULL REFERENCES payment_order(payment_order_id) ON DELETE RESTRICT,
 provider_reference VARCHAR(200) NOT NULL UNIQUE, amount NUMERIC(12,2) NOT NULL CHECK(amount > 0), currency_code CHAR(3) NOT NULL CHECK(currency_code ~ '^[A-Z]{3}$'), refund_status VARCHAR(20) NOT NULL CHECK(refund_status IN ('PENDING','SUCCEEDED','FAILED')),
 created_at TIMESTAMPTZ NOT NULL DEFAULT now(), created_by VARCHAR(150) NOT NULL, updated_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_by VARCHAR(150) NOT NULL
);
CREATE TABLE wallet (
 wallet_id UUID PRIMARY KEY DEFAULT gen_random_uuid(), organisation_id BIGINT NOT NULL UNIQUE REFERENCES organisation(organisation_id) ON DELETE RESTRICT,
 currency_code CHAR(3) NOT NULL CHECK(currency_code ~ '^[A-Z]{3}$'), created_at TIMESTAMPTZ NOT NULL DEFAULT now(), created_by VARCHAR(150) NOT NULL, updated_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_by VARCHAR(150) NOT NULL
);
CREATE TABLE wallet_ledger_entry (
 ledger_entry_id UUID PRIMARY KEY DEFAULT gen_random_uuid(), wallet_id UUID NOT NULL REFERENCES wallet(wallet_id) ON DELETE RESTRICT,
 payment_order_id UUID REFERENCES payment_order(payment_order_id) ON DELETE RESTRICT, original_entry_id UUID REFERENCES wallet_ledger_entry(ledger_entry_id) ON DELETE RESTRICT,
 entry_type VARCHAR(30) NOT NULL CHECK(entry_type IN ('RECHARGE','CONSUMPTION','REFUND','CORRECTION')), amount NUMERIC(12,2) NOT NULL CHECK(amount <> 0),
 currency_code CHAR(3) NOT NULL CHECK(currency_code ~ '^[A-Z]{3}$'), idempotency_key VARCHAR(150) NOT NULL UNIQUE, created_at TIMESTAMPTZ NOT NULL DEFAULT now(), created_by VARCHAR(150) NOT NULL, updated_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_by VARCHAR(150) NOT NULL
);
CREATE FUNCTION reject_wallet_ledger_mutation() RETURNS trigger LANGUAGE plpgsql AS $$ BEGIN RAISE EXCEPTION 'wallet ledger is append-only' USING ERRCODE='55000'; END $$;
CREATE TRIGGER trg_wallet_ledger_append_only BEFORE UPDATE OR DELETE ON wallet_ledger_entry FOR EACH ROW EXECUTE FUNCTION reject_wallet_ledger_mutation();
CREATE TABLE profile_download_event (
 download_event_id UUID PRIMARY KEY DEFAULT gen_random_uuid(), actor_user_id BIGINT NOT NULL REFERENCES platform_user(user_id) ON DELETE RESTRICT,
 candidate_profile_id BIGINT NOT NULL REFERENCES candidate_profile(id) ON DELETE RESTRICT, ledger_entry_id UUID REFERENCES wallet_ledger_entry(ledger_entry_id) ON DELETE RESTRICT,
 credit_deduction NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK(credit_deduction >= 0), occurred_at TIMESTAMPTZ NOT NULL DEFAULT now(),
 created_at TIMESTAMPTZ NOT NULL DEFAULT now(), created_by VARCHAR(150) NOT NULL, updated_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_by VARCHAR(150) NOT NULL
);
CREATE TABLE sourcing_request (
 sourcing_request_id UUID PRIMARY KEY DEFAULT gen_random_uuid(), job_requirement_id BIGINT NOT NULL REFERENCES job_requirement(id) ON DELETE RESTRICT,
 consultant_user_id BIGINT NOT NULL REFERENCES platform_user(user_id) ON DELETE RESTRICT, request_status VARCHAR(20) NOT NULL CHECK(request_status IN ('OPEN','ACCEPTED','DECLINED','CANCELLED','CLOSED')),
 decision_at TIMESTAMPTZ, decision_note VARCHAR(1000), created_at TIMESTAMPTZ NOT NULL DEFAULT now(), created_by VARCHAR(150) NOT NULL, updated_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_by VARCHAR(150) NOT NULL,
 CHECK((request_status IN ('ACCEPTED','DECLINED')) = (decision_at IS NOT NULL))
);
CREATE FUNCTION enforce_sourcing_consultant_open() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE v_open BOOLEAN;
BEGIN
 SELECT consultant_open INTO v_open FROM job_requirement WHERE id=NEW.job_requirement_id FOR SHARE;
 IF v_open IS DISTINCT FROM TRUE THEN RAISE EXCEPTION 'consultant sourcing is not open for this requirement' USING ERRCODE='23514'; END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER trg_sourcing_consultant_open BEFORE INSERT OR UPDATE OF job_requirement_id ON sourcing_request FOR EACH ROW EXECUTE FUNCTION enforce_sourcing_consultant_open();
CREATE TABLE outreach_batch (
 outreach_batch_id UUID PRIMARY KEY DEFAULT gen_random_uuid(), sender_user_id BIGINT NOT NULL REFERENCES platform_user(user_id) ON DELETE RESTRICT,
 job_requirement_id BIGINT REFERENCES job_requirement(id) ON DELETE RESTRICT, batch_status VARCHAR(20) NOT NULL CHECK(batch_status IN ('DRAFT','QUEUED','SENT','CANCELLED')),
 created_at TIMESTAMPTZ NOT NULL DEFAULT now(), created_by VARCHAR(150) NOT NULL, updated_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_by VARCHAR(150) NOT NULL
);
CREATE TABLE outreach_recipient (
 recipient_id UUID PRIMARY KEY DEFAULT gen_random_uuid(), outreach_batch_id UUID NOT NULL REFERENCES outreach_batch(outreach_batch_id) ON DELETE RESTRICT,
 candidate_profile_id BIGINT NOT NULL REFERENCES candidate_profile(id) ON DELETE RESTRICT, delivery_status VARCHAR(20) NOT NULL CHECK(delivery_status IN ('QUEUED','SENT','FAILED','SUPPRESSED')),
 created_at TIMESTAMPTZ NOT NULL DEFAULT now(), created_by VARCHAR(150) NOT NULL, updated_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_by VARCHAR(150) NOT NULL, UNIQUE(outreach_batch_id,candidate_profile_id)
);
COMMIT;
