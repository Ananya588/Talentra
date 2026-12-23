# Talentra Database Design Project

Talentra's database work is organized into phases covering Profile; Jobs and Applications; Administration, Organisation and Account, Gig Marketplace; Licences, Sourcing and Subscriptions; then Notifications, Analytics and shared identity. The current schemas target PostgreSQL. Read the audit limitations before treating any historical test statement as evidence.

## Current audit

- [B1–B35 master audit and submission verdict](./documentation/Talentra_B1_to_B35_Master_Document.md)
- [Provisional official-docket compliance matrix](./documentation/B01_B35_Official_Docket_Compliance_Matrix.md) — the official docket PDF was not present, so this is not a certified docket comparison.
- [Phase 1 execution guide](./README_B17_TO_B23_EXECUTION.md)
- [Phase 2 Milestone 10 execution guide](./README_Phase2_Milestone10_EXECUTION.md)
- [Phase 3 Milestones 11–14 design](./documentation/Phase3_Milestones11_14.md)
- [Phase 4 Milestones 15–18 design](./documentation/Phase4_Milestones15_18.md)
- [Phase 3/4 validation report](./documentation/Phase3_4_Validation_Report.md)
- [Current validation report](./documentation/Current_Validation_Report.md)
- [Consolidated data dictionary](./documentation/Talentra_Data_Dictionary.md)

No SQL was executed during the current audit. Historical PASS counts are identified as reported results, not current execution evidence. B34/B35 two-session concurrency procedures remain unexecuted.

## B01–B15 foundation and Phase 1 documentation

| Backlog | Deliverable |
|---|---|
| B01–B03 | [Foundation and team decisions](./documentation/B01_to_B03_Foundation_Decisions.md) |
| B04 | [Profile entity list](./documentation/B04_Profile_Entity_List.md) |
| B05 | [Profile entity validation](./documentation/B05_Profile_Entity_Validation.md) |
| B06 | [Jobs and Applications entity list](./documentation/B06_Jobs_Applications_Entity_List.md) |
| B07 | [Jobs and Applications entity validation](./documentation/B07_Jobs_Applications_Entity_Validation.md) |
| B08 | [Profile relationship model](./documentation/B08_Profile_Relationship_Model.md) |
| B09 | [Profile relationship validation](./documentation/B09_Profile_Relationship_Validation.md) |
| B10 | [Jobs and Applications relationship model](./documentation/B10_Jobs_Applications_Relationship_Model.md) |
| B11 | [Jobs and Applications relationship validation](./documentation/B11_Jobs_Applications_Relationship_Validation.md) |
| B12 | [Profile column list](./documentation/B12_Profile_Column_List.md) |
| B13 | [Profile column validation](./documentation/B13_Profile_Column_Validation.md) |
| B14 | [Jobs and Applications column list](./documentation/B14_Jobs_Applications_Column_List.md) |
| B15 | [Jobs and Applications column validation](./documentation/B15_Jobs_Applications_Column_Validation.md) |

## Existing design and implementation documents

- B16/B18 drafts: [Profile](./documentation/profile_design_draft.md), [Jobs and Applications](./documentation/jobs_applications_design_draft.md)
- B17/B19 validation: [Profile](./documentation/B17_profile_validation.md), [Jobs and Applications](./documentation/B19_Validated_Jobs_and_Applications_Design.md)
- B20 keys/constraints: [Profile](./documentation/B20_Profile_Keys_and_Constraints.md)
- B21–B23 tests: `tests/B21_profile_constraint_tests.sql`, `tests/B22_jobs_applications_constraint_tests.sql`, `tests/B23_jobs_applications_schema_validation.sql`
- B24–B26 entity lists: [Administration](./documentation/B24_Administration_Entity_List.md), [Organisation](./documentation/B25_Organisation_Entity_List.md), [Gig Marketplace](./documentation/B26_Gig_Marketplace_Entity_List.md)
- B27–B29 relationship models: [Administration](./documentation/B27_Administration_Relationship_Model.md), [Organisation](./documentation/B28_Organisation_Relationship_Model.md), [Gig Marketplace](./documentation/B29_Gig_Marketplace_Relationship_Model.md)
- B30–B32 column lists: [Phase 2 Milestone 9 column lists](./documentation/Phase2_Milestone9_Column_Lists.md)
- B33–B35 keys/constraints: [Phase 2 Milestone 10 specification](./documentation/Phase2_Milestone10_Keys_and_Constraints.md)
- B36–B47: [Phase 3 design](./documentation/Phase3_Milestones11_14.md) and `database/009_phase3_licences_sourcing_subscriptions.sql`
- B48–B59: [Phase 4 design](./documentation/Phase4_Milestones15_18.md), `database/010_phase4_notifications_shared_analytics.sql`, and the post-schema hardening/KPI migration `database/011_hardening_and_kpi_views.sql`
- KPI baseline: [KPI catalogue and test contract](./documentation/KPI_Catalogue_and_Test_Contract.md) and `tests/kpi_analytics_validation.sql`
- Phase 3/4 validation: [`tests/phase3_phase4_constraint_tests.sql`](./tests/phase3_phase4_constraint_tests.sql)

## SQL and tests

Schema files are ordered by dependency: `database/001_foundation.sql` through `database/010_phase4_notifications_shared_analytics.sql`. Phase 3 objects are in `database/009_phase3_licences_sourcing_subscriptions.sql`; Phase 4 objects are in `database/010_phase4_notifications_shared_analytics.sql`. Do not rerun non-idempotent schema scripts against an initialized database. Test scripts are under `tests/`; follow the execution guides and use a disposable database for revalidation.

## Historical Word document

The two `Talentra_Phase1_B17_to_B23_Master_Document.docx` copies are retained historical records. Their execution/status statements predate the current Phase 2 implementation and are not authoritative for B1–B35; use the Markdown audit and execution guides above.
