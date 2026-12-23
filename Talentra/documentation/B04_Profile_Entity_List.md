# B04 — Profile Entity List

**Basis:** Implemented Profile DDL in `database/004_profile_schema_and_constraints.sql`; 15 Profile-owned tables are present.

| # | Entity | Purpose |
|---:|---|---|
| 1 | `candidate_profile` | Candidate-owned profile identity and summary. |
| 2 | `resume_template` | Available resume-template metadata. |
| 3 | `candidate_contact` | Candidate contact methods and primary-contact flags. |
| 4 | `candidate_education` | Education history and qualification/grade references. |
| 5 | `candidate_experience` | Employment history. |
| 6 | `candidate_skill` | Candidate-to-skill association and proficiency/experience. |
| 7 | `candidate_language` | Candidate-to-language association and ability flags. |
| 8 | `candidate_project` | Candidate projects, outcomes, language and links. |
| 9 | `candidate_resume` | Resume metadata and default selection. |
| 10 | `candidate_resume_version` | Versioned resume file metadata and storage key. |
| 11 | `candidate_assessment` | Assessment type, result and optional scores. |
| 12 | `candidate_course_enrolment` | Course enrolment and completion information. |
| 13 | `profile_completion` | Append-only completion-score snapshots. |
| 14 | `profile_view_history` | Append-only profile-view events. |
| 15 | `candidate_activity_log` | Append-only candidate activity events. |

`candidate_skill` and `candidate_language` are junction entities. Shortlist, bookmark, referral, blocking, and security-audit records are not Profile-owned tables in this DDL; do not count them as implemented Profile entities.

**Validation boundary:** The official docket is missing. This list is complete relative to the actual SQL, not yet certified against the docket.
