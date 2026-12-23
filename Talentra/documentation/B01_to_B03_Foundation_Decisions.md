# B01–B03 — Foundation and Team Decisions

**Project:** Talentra — Job Search and Demand Management Platform  
**Evidence status:** Repository review; the official Hackathon Docket PDF was not present in the workspace.

## B01 — Database provider

The project is implemented for **PostgreSQL**. Repository evidence includes PostgreSQL-specific `TIMESTAMPTZ`, `JSONB`, identity columns, partial indexes, PL/pgSQL triggers, GiST exclusion constraints, `btree_gist`, and transaction advisory locks. These features support the required relational integrity and concurrency rules.

This records the provider evidenced by the SQL; it does not invent a team vote or approval. The Phase 1 draft still says PostgreSQL 16, while the Milestone 10 execution guide targets PostgreSQL 18.3. The actual server version must be recorded from retained `SELECT version()` output before final sign-off.

## B02 — Module list

The source set explicitly covers:

| Module | Evidence |
|---|---|
| Profile | `documentation/profile_design_draft.md`, `database/004_profile_schema_and_constraints.sql` |
| Jobs and Applications | `documentation/jobs_applications_design_draft.md`, `database/005_jobs_applications_schema_and_constraints.sql` |
| Administration | `documentation/B24_Administration_Entity_List.md`, `database/006_administration_schema_and_constraints.sql` |
| Organisation and Account | `documentation/B25_Organisation_Entity_List.md`, `database/007_organisation_schema_and_constraints.sql` |
| Gig Marketplace | `documentation/B26_Gig_Marketplace_Entity_List.md`, `database/008_gig_marketplace_schema_and_constraints.sql` |

Other named areas (Sourcing, Notifications, Community, Licensing/Devices, Subscriptions/Wallet/Payments) appear as boundaries or future dependencies in the drafts. They are not represented as implemented B1–B35 modules in the SQL inventory. Because the official docket is absent, this is a repository-derived list, not a verified complete docket module list.

## B03 — Module ownership

- **Phase 1 common modules:** Profile and Jobs and Applications are treated as the common modules in this project package. No individual Phase 1 approval or sign-off is present in the repository.
- **Phase 2:** the existing design documents label Administration as Member A, Organisation and Account as Member B, and Gig Marketplace as Member C. These labels are recorded as document metadata, not verified assignments or approvals.
- **Phase 3:** no Phase 3 ownership, assignment record, or approval was found.

## Decisions versus unresolved assumptions

| Item | Evidence-backed decision | Still unverified |
|---|---|---|
| Database engine | PostgreSQL is the implemented engine. | Team selection rationale/approval and server-version evidence. |
| Shared identities | `platform_user.user_id` and `organisation.organisation_id` use BIGINT identity keys to match Phase 1 BIGINT references; public identifiers are UUID. | No additional approval record found. |
| Organisation entity count | Milestone 9 lists 10 entities; B34 implements those 10. | None for the count; the 11-entity wording in an earlier task conflicts with the enumerated/documented list. |
| Full backlog/module scope | Repository inventory is documented here. | Official docket is missing, so completeness cannot be certified. |

## Required next evidence

Provide the official `Talentra-Database-Design-Hackathon-Docket.pdf`, the team-approved module list/ownership record, and a retained PostgreSQL version result. Do not treat this document as evidence of team sign-off.
