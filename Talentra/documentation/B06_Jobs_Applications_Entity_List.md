# B06 — Jobs and Applications Entity List

**Basis:** Implemented DDL in `database/005_jobs_applications_schema_and_constraints.sql`; 15 tables are present.

| # | Entity | Purpose |
|---:|---|---|
| 1 | `job_requirement` | Job vacancy lifecycle, publishing, employment, salary and application windows. |
| 2 | `job_position` | Position/vacancy lines under a requirement. |
| 3 | `job_requirement_location` | One or more locations for a requirement. |
| 4 | `job_requirement_skill` | Required/preferred skills for a requirement. |
| 5 | `job_questionnaire` | Stage-specific questionnaire definitions. |
| 6 | `questionnaire_question` | Questions belonging to a questionnaire. |
| 7 | `questionnaire_option` | Selectable question options. |
| 8 | `job_application` | Candidate application and current status. |
| 9 | `application_status_history` | Append-only application status events. |
| 10 | `candidate_job_search_history` | Append-only candidate search events. |
| 11 | `job_shortlist_history` | Append-only requirement-specific shortlist actions. |
| 12 | `job_bookmark_history` | Append-only organisation-specific bookmark actions. |
| 13 | `candidate_questionnaire_response` | Candidate response and submission state. |
| 14 | `candidate_questionnaire_answer` | Scalar answer to a questionnaire question. |
| 15 | `candidate_questionnaire_answer_option` | Selected options, including multiple-choice answers. |

Application history is represented by `job_application` plus `application_status_history`; there is no separate `candidate_application_history` table.

**Validation boundary:** Complete relative to the SQL inventory. The official docket is unavailable, so mandatory/expected-domain coverage remains provisional.
