# B10 — Jobs and Applications Relationship Model

**Basis:** Physical foreign keys in `database/005_jobs_applications_schema_and_constraints.sql`; external Administration and Organisation relationships are logical only where noted.

| Parent | Child | Cardinality | Enforcement |
|---|---|---|---|
| `job_requirement` | `job_position`, `job_requirement_location`, `job_requirement_skill`, `job_questionnaire`, `job_application` | 1:N each | Physical FKs. |
| `skill` | `job_requirement_skill` | 1:N | Physical FK; junction relation. |
| `job_questionnaire` | `questionnaire_question` | 1:N | Physical FK. |
| `questionnaire_question` | `questionnaire_option` | 1:N | Physical FK. |
| `job_application` | `application_status_history` | 1:N | Physical FK; append-only child. |
| `candidate_profile` | `job_application`, `candidate_job_search_history`, `job_shortlist_history`, `job_bookmark_history`, `candidate_questionnaire_response` | 1:N each | Physical Profile FK. |
| `candidate_resume` | `job_application` | 1:N | Optional FK from application. |
| `job_questionnaire` | `candidate_questionnaire_response` | 1:N | Physical FK. |
| `candidate_questionnaire_response` | `candidate_questionnaire_answer` | 1:N | Physical FK. |
| `questionnaire_question` | `candidate_questionnaire_answer` | 1:N | Physical FK. |
| `candidate_questionnaire_answer` | `candidate_questionnaire_answer_option` | 1:N | Physical FK; selected-option uniqueness. |
| Organisation | `job_requirement`, `job_bookmark_history` | Logical only | BIGINT columns without FKs in `005`. |
| Administration user | Job/application actor columns | Logical only | BIGINT columns without FKs in `005`. |
| Reference/master data | Lookup-bearing job/search/history/questionnaire records | 1:N | FK plus category-check triggers for reference codes. |

```mermaid
erDiagram
    job_requirement ||--o{ job_position : has
    job_requirement ||--o{ job_requirement_location : located_at
    job_requirement ||--o{ job_requirement_skill : requires
    skill ||--o{ job_requirement_skill : referenced_by
    job_requirement ||--o{ job_questionnaire : defines
    job_questionnaire ||--o{ questionnaire_question : contains
    questionnaire_question ||--o{ questionnaire_option : offers
    job_requirement ||--o{ job_application : receives
    candidate_profile ||--o{ job_application : submits
    candidate_resume o|--o{ job_application : attached_to
    job_application ||--o{ application_status_history : records
    candidate_profile ||--o{ candidate_job_search_history : searches
    job_requirement ||--o{ job_shortlist_history : tracks
    candidate_profile ||--o{ job_shortlist_history : shortlisted
    candidate_profile ||--o{ job_bookmark_history : bookmarked
    job_questionnaire ||--o{ candidate_questionnaire_response : answered
    candidate_questionnaire_response ||--o{ candidate_questionnaire_answer : contains
    questionnaire_question ||--o{ candidate_questionnaire_answer : answered_by
    candidate_questionnaire_answer ||--o{ candidate_questionnaire_answer_option : selects
    questionnaire_option ||--o{ candidate_questionnaire_answer_option : selected
```

The diagram omits reference-code/master-data tables for readability. Histories are append-only by trigger. The database does not implement recruiter scope, blocking policy, or organization/user FKs for the legacy Phase 1 schema.
