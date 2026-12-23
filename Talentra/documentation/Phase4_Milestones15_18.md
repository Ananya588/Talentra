# Phase 4 — Milestones 15–18 (B48–B59)

**Engine:** PostgreSQL. New IDs are UUIDs for transactional entities and 64-bit identity keys for analytics dimensions/facts. UI language references reuse `language`; timestamps are UTC. Transactional business tables use created/updated actor stamps. Sensitive personal data is classified below; message content is not retained beyond a short audit excerpt.

## B48–B50 — Entity lists

| Area | Entities |
|---|---|
| Notifications/preferences/community | `notification_preference`, `job_alert_preference`, `user_preference`, `notification_delivery`, `community_post`, `community_reaction`, `support_ticket`, `faq_entry`, `referral_event` |
| Analytics/reporting | `mart_dim_date`, `mart_dim_candidate`, `mart_dim_job`, `mart_dim_organisation`, `mart_fact_application`, `mart_fact_hire_funnel`, `mart_aggregate_refresh` |
| Shared identity | Existing canonical B33 `user_credential`, `user_consent`, `user_session`, `audit_log`, `user_block_list`; credentials are made one-per-user. Do not create duplicate credential/consent/session/audit entities. |

## B51–B53 — Relationships

- User owns notification channel/type preferences, job alert criteria, one language/privacy preference, and notification deliveries. A delivery stores provider/status/idempotency metadata but no long-lived full message. Posts have an author and language; reactions join a user and post. Tickets have requester and optional assignee. FAQ translations join a key and language. Referral events have referrer and optional referred account.
- Facts reference date and applicable candidate/job/organisation dimensions. Type 2 dimensions preserve a natural source identifier and effective interval; `is_current` has one-current-row partial uniqueness. Aggregates are keyed by their grain and tracked through refresh metadata/watermark.
- B33 credential, consent and session rows reference `platform_user`; audit rows reference an optional actor; block rows reference blocker and blocked users. Candidate visibility is enforced using RLS with the authenticated requester ID in `app.user_id`: a candidate owner can see their own row, and a blocked requester cannot read the candidate row.

## B54–B56 — Column domains and classification

All concrete fields, data types, nullability and constraints are defined in `010_phase4_notifications_shared_analytics.sql` and the existing B33 administration schema.

| Data | Class | Nullability rationale |
|---|---|---|
| User IDs, contact/notification route metadata, delivery state, referral IDs | Personal | Provider and completion fields are nullable until dispatched/settled; no raw contact route or provider payload is copied to delivery records. |
| Notification preference and alert criteria JSON | Personal | Alert criteria required; user language is nullable to inherit platform default. Preferences are per-user and access-controlled. |
| Community post body and support ticket text | Personal | Language and ticket assignee are nullable because they may be unknown/unassigned. Bodies are bounded to 5,000 characters. |
| FAQ content and language | Public | No nullable content. Translation is stored as one row per key/language. |
| Referral token hash | Sensitive | Referred user is nullable before registration; only a token hash is kept. |
| Analytics candidate/job/organisation dimensions | Personal (candidate), Internal (job/org) | Candidate attributes are minimized/pseudonymous; dimensions contain no email/phone. Effective end is nullable for the current version. |
| Aggregates and dates | Internal | Refresh error summary is nullable unless a refresh fails. |
| Credentials/session/audit/blocking (existing B33) | Sensitive for credential/token hashes; Personal for other identity events | Existing B33 nullable fields are unchanged. Password/token material must be strong one-way hashes; audit actor may be NULL for system actions. |

## B57–B59 — Keys, constraints and enforcement

- Each new row has a surrogate primary key. Unique keys cover preference grain, post reaction grain, FAQ key/language, referral token, delivery idempotency, current dimension row and aggregate grain. FKs use restrictive deletion where history must survive.
- Delivery queue lookup is indexed by `(delivery_status, queued_at)` with a partial index for queued rows; actor history is indexed by `(user_id, queued_at DESC)`. Deliveries are append-only through a trigger. A worker claims queued rows in short transactions using `FOR UPDATE SKIP LOCKED`; retries reuse the unique idempotency key.
- Slowly changing candidate/job/organisation dimensions retain dated versions; facts use surrogate dimension keys. Refreshes are idempotent upserts at each stated grain, staged then committed atomically; `mart_aggregate_refresh.source_watermark` records the consumed source boundary. No KPI list was found in the provided docket text under Section 8, despite B49/B52 referring to it. The implemented facts cover application counts and hiring funnel stages as explicit baseline measures; a final KPI-to-fact mapping must be added when the missing Section 8 KPI definitions are available.
- Candidate block visibility policy fails closed when no valid `app.user_id` is set. Production must set that variable only from trusted authentication context, grant SELECT through a non-owner role, and ensure the application role does not own/bypass RLS. Candidate block policy is row-level access enforcement; service authorization must also restrict writes and operations by role.
- Existing `audit_log` append-only protection and RBAC remain canonical. App roles should receive only needed SELECT/INSERT/UPDATE privileges; no app role may update/delete audit, ledger, download, consent or notification delivery history. RLS/table-owner configuration is a deployment prerequisite, not proven by schema declarations alone.

## Lifecycle and privacy

Preferences and community content can be soft-deleted; deliveries, reactions, referrals and support history are retained under published retention schedules, with personal links pseudonymised on deletion requests where legal retention permits. Analytics candidate dimensions must be pseudonymised and purged/rekeyed on the same retention schedule; aggregates are retained only where re-identification risk is acceptably low. UI strings use translation keys plus `ui_translation`; user content records its language where known and is stored once in the entered language.
