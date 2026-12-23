# Phase 3 — Milestones 11–14 (B36–B47)

**Engine and key convention:** PostgreSQL; UUID keys for new transactional entities, matching Phase 2. References to existing phase tables use their existing key names (`job_requirement.id`, `candidate_profile.id`). User-provided text is UTF-8. UTC timestamps use `TIMESTAMPTZ`. Money is `NUMERIC(12,2)` with ISO-style three-letter currency code. New business tables carry creation and update stamps; payment, wallet, download and login histories are retained append-only in normal operation.

## B36–B38 — Entity lists

| Module | Entities |
|---|---|
| Licences, seats, devices, sessions | `subscription_plan`, `subscription_licence`, `licence_seat`, `registered_device`, `licence_session`, `licence_login_attempt`, `licence_revocation_event` |
| Sourcing and consultant requests | `sourcing_request`, `outreach_batch`, `outreach_recipient` (candidate shortlists continue to use the existing Jobs and Applications shortlist) |
| Subscription, wallet, payments and downloads | `subscription_period`, `payment_order`, `invoice`, `payment_refund`, `wallet`, `wallet_ledger_entry`, `profile_download_event`; `subscription_plan` and `subscription_licence` are shared with Licences |

## B39–B41 — Relationships

- A plan sets licence defaults; an organisation owns licences; a licence has effective subscription periods and seats. A seat joins one user to one licence. Devices belong to users. A licence session joins a seat, registered device and existing identity `user_session`. Login attempts and revocations record enforcement outcomes.
- A sourcing request joins a job requirement to a consultant user and stores the decision. An outreach batch belongs to a sender and optionally a job; its recipients join the batch to candidate profiles.
- A subscription period belongs to one licence. Payment orders belong to an organisation and may reference a period; an invoice belongs to a payment order; refunds reference the original payment order. A wallet belongs to an organisation; ledger entries belong to a wallet and may reference a payment or correcting ledger entry. Downloads reference the actor, candidate and optional credit ledger entry.

## B42–B44 — Column/domain and classification summary

The SQL file is the authoritative complete column/type/nullability list. Classification and optional-field rationale:

| Entities / columns | Type/domain | Class | Nullable rationale |
|---|---|---|---|
| Plan and licence IDs, limits, statuses | UUID, integer, controlled status checks | Internal | None; limits must be explicit and positive. |
| Payment, invoice, refund amounts and currency | `NUMERIC(12,2)`, `CHAR(3)` | Sensitive | Payment period is nullable for non-subscription charges; provider references are retained, card/bank data is not stored. |
| Device fingerprint hash | `VARCHAR(255)` hash | Sensitive | Device label and revocation time are nullable until provided/revoked. Raw fingerprint is never stored. |
| Sourcing consultant/job and outreach sender/candidate | UUID/BIGINT FKs | Personal | Job on outreach batch is nullable for general outreach. Decision timestamp/note are nullable while undecided. |
| Wallet ledger payment/original entry references | UUID FK | Sensitive | Payment is absent for non-payment ledger activity; original entry is absent except for corrections. Amount is signed fixed precision. |
| Download actor/candidate/credit deduction | BIGINT FKs, `NUMERIC(12,2)` | Personal | Ledger reference is nullable when the download is free; deduction defaults to zero and is not used as an unknown marker. |
| Login/revocation history | UUID/BIGINT FKs, UTC timestamps | Personal | Device/session association is nullable when the failure happened before device registration; a revocation must name at least one target. |

## B45–B47 — Keys and constraints

- Surrogate PK on every entity; natural codes, provider references, invoice numbers, idempotency keys and per-user device fingerprints are unique. All FK deletes/updates are restrictive to preserve financial and access history.
- `licence_seat` has at most one active seat per user/licence. `licence_session` login trigger locks the seat transactionally and counts active, non-ended sessions against the licence device ceiling. A rejection creates a `licence_login_attempt` with `LIMIT_REACHED`; the caller must also append the corresponding B33 audit event. Expired/revoked sessions cease counting. Session/device revocation has a dedicated event.
- Seat/user-count allocation must be performed under a transaction locking the parent licence and counting active seats against `max_users`; clients must use the controlled allocation transaction. This row-count rule cannot be represented as a PostgreSQL `CHECK` constraint.
- Sourcing inserts/updates lock and check the referenced job row; consultant sourcing is rejected unless `consultant_open=true`. Consultant identity and organisation/job scope still require role authorization at the service/RLS boundary.
- Subscription date ranges use a GiST exclusion constraint to disallow overlap per licence. Wallet ledger mutations raise SQLSTATE `55000`; corrections use a new entry referencing the original. Payment and ledger idempotency keys stop duplicate provider retries.

## Retention and unresolved access mechanics

Licence, login, sourcing, payment, refund, ledger and download histories are hard-retained for audit/financial retention set by policy; profile deletion requests must pseudonymise personal links in a governed retention job without breaking financial integrity. Plans, licences and seats can be soft-ended; devices can be revoked. No credential or payment instrument secret is stored. The DB owner must be distinct from the application role. `009_phase3_licences_sourcing_subscriptions.sql` implements the described tables and database rules; no claims are made here that it has been executed.
