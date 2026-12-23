# B09 — Profile Relationship Validation

| Review | Result |
|---|---|
| Profile-owned parent/child FKs | Present for Profile children and relevant master data in `004`. |
| Candidate–skill and candidate–language M:N | Correctly represented through junction tables; partial unique indexes prevent duplicate active pairs. |
| Resume versions | FK to resume exists; historical mutation protection is not implemented in the shown DDL. |
| User ownership/viewer/actor | Logical relationships only. `004` intentionally omits Administration FKs. |
| Lookup categories | Ordinary FK proves code existence; category-specific correctness is trigger-enforced. |
| Delete behavior | Profile child/master FKs use RESTRICT; Profile soft-delete fields apply to mutable records. |
| Append-only histories | `profile_completion`, `profile_view_history`, `candidate_activity_log` have mutation triggers. Application-role privileges are not defined. |
| Legacy design consistency | Some earlier tables/columns and ownership descriptions do not match the SQL. Use B04/B12 as physical inventory; do not infer tables from the old draft. |

**Status:** PARTIAL. The physical relationship model is documented, while external FKs, resume-version protection, access grants, official-docket comparison, and actual test logs remain outstanding.
