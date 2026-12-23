# B08 — Profile Relationship Model

**Basis:** Physical foreign keys in `database/004_profile_schema_and_constraints.sql`; external identity references are shown as logical only.

| Parent | Child | Cardinality | Enforcement |
|---|---|---|---|
| `candidate_profile` | `candidate_contact` | 1:N | FK; child required. |
| `candidate_profile` | `candidate_education` | 1:N | FK; child required. |
| `candidate_profile` | `candidate_experience` | 1:N | FK; child required. |
| `candidate_profile` | `candidate_skill` | 1:N | FK; unique active candidate/skill pair. |
| `skill` | `candidate_skill` | 1:N | FK; forms candidate/skill M:N. |
| `candidate_profile` | `candidate_language` | 1:N | FK; unique active candidate/language pair. |
| `language` | `candidate_language` | 1:N | FK; forms candidate/language M:N. |
| `candidate_profile` | `candidate_project` | 1:N | FK; child required. |
| `candidate_profile` | `candidate_resume` | 1:N | FK; at most one active default per candidate. |
| `resume_template` | `candidate_resume` | 1:N | Optional FK from resume. |
| `candidate_resume` | `candidate_resume_version` | 1:N | FK; child required. |
| `candidate_profile` | `candidate_assessment`, `candidate_course_enrolment`, `profile_completion`, `profile_view_history`, `candidate_activity_log` | 1:N each | FKs to Profile parent. |
| `city` | `candidate_profile`, `candidate_experience` | 1:N each | Optional master-data FKs. |
| `country` | `candidate_contact` | 1:N | Optional master-data FK. |
| `language` | `candidate_project`, `candidate_resume_version` | 1:N each | Optional master-data FKs. |
| `reference_code` | Lookup-bearing Profile records | 1:N | FK; category validated by trigger. |
| Administration user | `candidate_profile`, `profile_view_history`, `candidate_activity_log` | Logical only | BIGINT columns; no physical Administration FK in `004`. |

```mermaid
erDiagram
    candidate_profile ||--o{ candidate_contact : has
    candidate_profile ||--o{ candidate_education : records
    candidate_profile ||--o{ candidate_experience : records
    candidate_profile ||--o{ candidate_skill : links
    skill ||--o{ candidate_skill : referenced_by
    candidate_profile ||--o{ candidate_language : links
    language ||--o{ candidate_language : referenced_by
    candidate_profile ||--o{ candidate_project : owns
    candidate_profile ||--o{ candidate_resume : owns
    resume_template o|--o{ candidate_resume : formats
    candidate_resume ||--o{ candidate_resume_version : versions
    candidate_profile ||--o{ candidate_assessment : has
    candidate_profile ||--o{ candidate_course_enrolment : has
    candidate_profile ||--o{ profile_completion : snapshots
    candidate_profile ||--o{ profile_view_history : viewed
    candidate_profile ||--o{ candidate_activity_log : records
```

All shown child FKs use `ON UPDATE RESTRICT` and `ON DELETE RESTRICT`. Audit events/snapshots are trigger-protected against UPDATE/DELETE. The diagram omits lookup tables for readability; the relationship table above records them.
