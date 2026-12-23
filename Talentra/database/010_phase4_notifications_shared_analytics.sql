-- Phase 4 (B48-B59): notification/community, shared identity and analytics.
-- Transactional objects use UUID surrogate keys and UTC timestamps.
BEGIN;

CREATE TABLE notification_preference (
 preference_id UUID PRIMARY KEY DEFAULT gen_random_uuid(), user_id BIGINT NOT NULL REFERENCES platform_user(user_id) ON DELETE RESTRICT,
 channel_code VARCHAR(20) NOT NULL CHECK(channel_code IN ('EMAIL','SMS','PUSH','IN_APP')), notification_type_code VARCHAR(60) NOT NULL,
 is_enabled BOOLEAN NOT NULL DEFAULT TRUE, created_at TIMESTAMPTZ NOT NULL DEFAULT now(), created_by VARCHAR(150) NOT NULL, updated_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_by VARCHAR(150) NOT NULL, UNIQUE(user_id,channel_code,notification_type_code)
);
CREATE TABLE job_alert_preference (
 alert_preference_id UUID PRIMARY KEY DEFAULT gen_random_uuid(), user_id BIGINT NOT NULL REFERENCES platform_user(user_id) ON DELETE RESTRICT,
 search_criteria JSONB NOT NULL, frequency_code VARCHAR(20) NOT NULL CHECK(frequency_code IN ('INSTANT','DAILY','WEEKLY')),
 is_enabled BOOLEAN NOT NULL DEFAULT TRUE, created_at TIMESTAMPTZ NOT NULL DEFAULT now(), created_by VARCHAR(150) NOT NULL, updated_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_by VARCHAR(150) NOT NULL
);
CREATE TABLE user_preference (
 user_preference_id UUID PRIMARY KEY DEFAULT gen_random_uuid(), user_id BIGINT NOT NULL UNIQUE REFERENCES platform_user(user_id) ON DELETE RESTRICT,
 language_id BIGINT REFERENCES language(id) ON DELETE RESTRICT, privacy_setting JSONB NOT NULL DEFAULT '{}'::jsonb,
 created_at TIMESTAMPTZ NOT NULL DEFAULT now(), created_by VARCHAR(150) NOT NULL, updated_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_by VARCHAR(150) NOT NULL
);
CREATE TABLE notification_delivery (
 delivery_id UUID PRIMARY KEY DEFAULT gen_random_uuid(), user_id BIGINT NOT NULL REFERENCES platform_user(user_id) ON DELETE RESTRICT,
 notification_type_code VARCHAR(60) NOT NULL, channel_code VARCHAR(20) NOT NULL CHECK(channel_code IN ('EMAIL','SMS','PUSH','IN_APP')),
 provider_code VARCHAR(40), provider_reference VARCHAR(200), delivery_status VARCHAR(20) NOT NULL CHECK(delivery_status IN ('QUEUED','SENT','DELIVERED','FAILED','SUPPRESSED')),
 idempotency_key VARCHAR(150) NOT NULL UNIQUE, queued_at TIMESTAMPTZ NOT NULL DEFAULT now(), completed_at TIMESTAMPTZ,
 failure_code VARCHAR(80), message_audit_excerpt VARCHAR(500), created_at TIMESTAMPTZ NOT NULL DEFAULT now(), created_by VARCHAR(150) NOT NULL, updated_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_by VARCHAR(150) NOT NULL,
 CHECK(completed_at IS NULL OR completed_at >= queued_at)
);
CREATE INDEX idx_notification_delivery_queue ON notification_delivery(delivery_status,queued_at) WHERE delivery_status='QUEUED';
CREATE INDEX idx_notification_delivery_user_time ON notification_delivery(user_id,queued_at DESC);
CREATE TABLE community_post (
 post_id UUID PRIMARY KEY DEFAULT gen_random_uuid(), author_user_id BIGINT NOT NULL REFERENCES platform_user(user_id) ON DELETE RESTRICT,
 body_text VARCHAR(5000) NOT NULL, content_language_id BIGINT REFERENCES language(id) ON DELETE RESTRICT,
 post_status VARCHAR(20) NOT NULL CHECK(post_status IN ('VISIBLE','HIDDEN','REMOVED')), created_at TIMESTAMPTZ NOT NULL DEFAULT now(), created_by VARCHAR(150) NOT NULL, updated_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_by VARCHAR(150) NOT NULL, deleted_at TIMESTAMPTZ,
 CHECK(length(trim(body_text))>0)
);
CREATE TABLE community_reaction (
 reaction_id UUID PRIMARY KEY DEFAULT gen_random_uuid(), post_id UUID NOT NULL REFERENCES community_post(post_id) ON DELETE RESTRICT,
 user_id BIGINT NOT NULL REFERENCES platform_user(user_id) ON DELETE RESTRICT, reaction_code VARCHAR(20) NOT NULL CHECK(reaction_code IN ('LIKE','HELPFUL','CELEBRATE')),
 created_at TIMESTAMPTZ NOT NULL DEFAULT now(), created_by VARCHAR(150) NOT NULL, updated_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_by VARCHAR(150) NOT NULL, UNIQUE(post_id,user_id,reaction_code)
);
CREATE TABLE support_ticket (
 ticket_id UUID PRIMARY KEY DEFAULT gen_random_uuid(), requester_user_id BIGINT NOT NULL REFERENCES platform_user(user_id) ON DELETE RESTRICT,
 subject VARCHAR(200) NOT NULL, description VARCHAR(5000) NOT NULL, ticket_status VARCHAR(20) NOT NULL CHECK(ticket_status IN ('OPEN','IN_PROGRESS','RESOLVED','CLOSED')),
 assigned_user_id BIGINT REFERENCES platform_user(user_id) ON DELETE RESTRICT, created_at TIMESTAMPTZ NOT NULL DEFAULT now(), created_by VARCHAR(150) NOT NULL, updated_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_by VARCHAR(150) NOT NULL, deleted_at TIMESTAMPTZ
);
CREATE TABLE faq_entry (
 faq_id UUID PRIMARY KEY DEFAULT gen_random_uuid(), faq_key VARCHAR(100) NOT NULL, language_id BIGINT NOT NULL REFERENCES language(id) ON DELETE RESTRICT,
 question VARCHAR(500) NOT NULL, answer VARCHAR(5000) NOT NULL, sort_order INTEGER NOT NULL DEFAULT 0, is_active BOOLEAN NOT NULL DEFAULT TRUE,
 created_at TIMESTAMPTZ NOT NULL DEFAULT now(), created_by VARCHAR(150) NOT NULL, updated_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_by VARCHAR(150) NOT NULL, UNIQUE(faq_key,language_id)
);
CREATE TABLE referral_event (
 referral_event_id UUID PRIMARY KEY DEFAULT gen_random_uuid(), referrer_user_id BIGINT NOT NULL REFERENCES platform_user(user_id) ON DELETE RESTRICT,
 referred_user_id BIGINT REFERENCES platform_user(user_id) ON DELETE RESTRICT, referral_token_hash VARCHAR(255) NOT NULL UNIQUE,
 referral_status VARCHAR(20) NOT NULL CHECK(referral_status IN ('CREATED','REGISTERED','QUALIFIED','REWARDED','EXPIRED')),
 occurred_at TIMESTAMPTZ NOT NULL DEFAULT now(), created_at TIMESTAMPTZ NOT NULL DEFAULT now(), created_by VARCHAR(150) NOT NULL, updated_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_by VARCHAR(150) NOT NULL,
 CHECK(referred_user_id IS NULL OR referred_user_id <> referrer_user_id)
);

-- B50 shared items. Existing user_session, user_credential, user_consent and audit_log
-- from B33 remain the canonical shared entities; enforce one credential per account.
CREATE UNIQUE INDEX IF NOT EXISTS uq_user_credential_user_id ON user_credential(user_id);
-- Legacy B33 blocker convention: blocker_user_id may block blocked_user_id. The
-- blocked party is excluded by the mandatory policy predicate documented below.
CREATE UNIQUE INDEX IF NOT EXISTS uq_user_block_list_active_pair ON user_block_list(blocker_user_id,blocked_user_id) WHERE block_status='ACTIVE';

-- Application sessions set app.user_id after authentication. The SELECT policy
-- prevents a blocked employer/recruiter/consultant from seeing that candidate.
CREATE FUNCTION candidate_visible_to_requester(p_candidate_user_id BIGINT,p_requester_user_id BIGINT)
RETURNS BOOLEAN LANGUAGE SQL STABLE SECURITY INVOKER AS $$
 SELECT p_candidate_user_id=p_requester_user_id OR NOT EXISTS (
  SELECT 1 FROM user_block_list b WHERE b.blocker_user_id=p_candidate_user_id
   AND b.blocked_user_id=p_requester_user_id AND b.block_status='ACTIVE'
 )
$$;
ALTER TABLE candidate_profile ENABLE ROW LEVEL SECURITY;
CREATE POLICY candidate_block_visibility ON candidate_profile FOR SELECT
 USING (candidate_visible_to_requester(user_id,current_setting('app.user_id',true)::BIGINT));

-- Append-only delivery and user history: application role must receive INSERT/SELECT
-- only; triggers below protect against accidental UPDATE/DELETE by privileged code.
CREATE FUNCTION reject_notification_delivery_mutation() RETURNS trigger LANGUAGE plpgsql AS $$ BEGIN RAISE EXCEPTION 'notification delivery is append-only' USING ERRCODE='55000'; END $$;
CREATE TRIGGER trg_notification_delivery_append_only BEFORE UPDATE OR DELETE ON notification_delivery FOR EACH ROW EXECUTE FUNCTION reject_notification_delivery_mutation();

-- Analytics objects are prefixed mart_. Facts reference stable dimensions; source
-- IDs are retained for traceability. Type 2 dimensions use effective half-open dates.
CREATE TABLE mart_dim_date (
 date_key INTEGER PRIMARY KEY, calendar_date DATE NOT NULL UNIQUE, calendar_year SMALLINT NOT NULL, calendar_quarter SMALLINT NOT NULL CHECK(calendar_quarter BETWEEN 1 AND 4), calendar_month SMALLINT NOT NULL CHECK(calendar_month BETWEEN 1 AND 12), week_of_year SMALLINT NOT NULL
);
CREATE TABLE mart_dim_candidate (
 candidate_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, candidate_profile_id BIGINT NOT NULL, candidate_segment VARCHAR(40), city_id BIGINT,
 effective_from TIMESTAMPTZ NOT NULL, effective_to TIMESTAMPTZ, is_current BOOLEAN NOT NULL DEFAULT TRUE,
 CHECK(effective_to IS NULL OR effective_to>effective_from), UNIQUE(candidate_profile_id,effective_from)
);
CREATE UNIQUE INDEX uq_mart_dim_candidate_current ON mart_dim_candidate(candidate_profile_id) WHERE is_current;
CREATE TABLE mart_dim_job (
 job_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, job_requirement_id BIGINT NOT NULL, job_category_code VARCHAR(40), work_type_code VARCHAR(40), city_id BIGINT,
 effective_from TIMESTAMPTZ NOT NULL, effective_to TIMESTAMPTZ, is_current BOOLEAN NOT NULL DEFAULT TRUE,
 CHECK(effective_to IS NULL OR effective_to>effective_from), UNIQUE(job_requirement_id,effective_from)
);
CREATE UNIQUE INDEX uq_mart_dim_job_current ON mart_dim_job(job_requirement_id) WHERE is_current;
CREATE TABLE mart_dim_organisation (
 organisation_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, organisation_id BIGINT NOT NULL, organisation_type VARCHAR(30), industry_code VARCHAR(60),
 effective_from TIMESTAMPTZ NOT NULL, effective_to TIMESTAMPTZ, is_current BOOLEAN NOT NULL DEFAULT TRUE,
 CHECK(effective_to IS NULL OR effective_to>effective_from), UNIQUE(organisation_id,effective_from)
);
CREATE UNIQUE INDEX uq_mart_dim_organisation_current ON mart_dim_organisation(organisation_id) WHERE is_current;
CREATE TABLE mart_fact_application (
 application_fact_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, date_key INTEGER NOT NULL REFERENCES mart_dim_date(date_key) ON DELETE RESTRICT,
 candidate_key BIGINT NOT NULL REFERENCES mart_dim_candidate(candidate_key) ON DELETE RESTRICT, job_key BIGINT NOT NULL REFERENCES mart_dim_job(job_key) ON DELETE RESTRICT,
 application_source_code VARCHAR(40) NOT NULL, application_status_code VARCHAR(40) NOT NULL, application_count INTEGER NOT NULL DEFAULT 1 CHECK(application_count=1),
 created_at TIMESTAMPTZ NOT NULL DEFAULT now(), created_by VARCHAR(150) NOT NULL, updated_at TIMESTAMPTZ NOT NULL DEFAULT now(), updated_by VARCHAR(150) NOT NULL, UNIQUE(date_key,candidate_key,job_key,application_source_code)
);
CREATE TABLE mart_fact_hire_funnel (
 funnel_fact_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY, date_key INTEGER NOT NULL REFERENCES mart_dim_date(date_key) ON DELETE RESTRICT,
 job_key BIGINT NOT NULL REFERENCES mart_dim_job(job_key) ON DELETE RESTRICT, stage_code VARCHAR(40) NOT NULL,
 candidate_count BIGINT NOT NULL CHECK(candidate_count>=0), refreshed_at TIMESTAMPTZ NOT NULL DEFAULT now(), UNIQUE(date_key,job_key,stage_code)
);
CREATE TABLE mart_aggregate_refresh (
 aggregate_name VARCHAR(100) PRIMARY KEY, refreshed_at TIMESTAMPTZ NOT NULL, source_watermark TIMESTAMPTZ NOT NULL,
 refresh_status VARCHAR(20) NOT NULL CHECK(refresh_status IN ('RUNNING','SUCCEEDED','FAILED')), row_count BIGINT NOT NULL DEFAULT 0 CHECK(row_count>=0), error_summary VARCHAR(1000)
);
COMMIT;
