Phase 2 – Milestone 10: Keys and Constraints
Project: Talentra – Job Search and Demand Management Platform
Phase: Phase 2 – Individual Modules
Milestone: Milestone 10 – Keys and Constraints
B33 – Administration Keys and Constraints
Owner: Member A
Deliverable: Administration Keys and Constraints
1. Objective
The objective of B33 is to define primary keys, foreign keys, unique constraints, check constraints and other integrity rules for the Administration module.
2. Primary Keys
Every Administration entity must have a primary key.
Entity	Primary Key	Data Type
platform_user	user_id	BIGINT
user_credential	credential_id	UUID
role	role_id	UUID
permission	permission_id	UUID
user_role	user_role_id	UUID
role_permission	role_permission_id	UUID
user_session	session_id	UUID
audit_log	audit_id	UUID
user_consent	consent_id	UUID
user_block_list	block_id	UUID
3. Foreign Keys
Child Entity	Foreign Key	References
user_credential	user_id	platform_user(user_id)
user_role	user_id	platform_user(user_id)
user_role	role_id	role(role_id)
user_role	assigned_by	platform_user(user_id)
role_permission	role_id	role(role_id)
role_permission	permission_id	permission(permission_id)
role_permission	assigned_by	platform_user(user_id)
user_session	user_id	platform_user(user_id)
audit_log	user_id	platform_user(user_id)
user_consent	user_id	platform_user(user_id)
user_block_list	blocker_user_id	platform_user(user_id)
user_block_list	blocked_user_id	platform_user(user_id)
4. Unique Constraints
1. platform_user.public_user_id must be unique.
2. platform_user.email must be unique.
3. role.role_name must be unique.
4. permission.permission_code must be unique.
5. A user-role combination must not be duplicated; enforce UNIQUE (user_id, role_id).
6. A role-permission combination must not be duplicated; enforce UNIQUE (role_id, permission_id).
7. Store email addresses in a normalised form and enforce case-insensitive uniqueness (for example, a UNIQUE index on lower(email)).
5. Check Constraints
1. user_type must contain an approved user type.
2. account_status must contain an approved account status.
3. failed_attempts must not be negative.
4. session_status must contain an approved session status.
5. consent_status must contain an approved consent status.
6. block_status must contain an approved blocking status.
7. expires_at must be later than assigned_at when provided.
8. removed_at must not be earlier than created_at when provided.
9. blocker_user_id must not equal blocked_user_id.
10. revoked_at, when provided, must not be earlier than the session created_at.
11. withdrawn_at, when provided, must not be earlier than created_at.
6. Role-Based Access Enforcement
- Users receive permissions through assigned roles.
- Roles receive permissions through role-permission mappings.
- Duplicate user-role and role-permission mappings must be prevented.
- Access decisions must be checked against the assigned permissions.
7. Audit Trail Requirements
1. Audit records must be append-only.
2. Existing audit records must not be modified or deleted through normal application operations.
3. Audit records must store the action, affected entity and timestamp.
4. The user reference may be NULL for system-generated events.
5. Access to audit records must be restricted.
6. Enforce append-only behaviour in the database: deny UPDATE and DELETE to the application role and use a trigger to reject those operations where appropriate. Document any privileged retention process separately.
8. Additional Integrity Rules
- Every credential must belong to an existing user.
- Every session must belong to an existing user.
- Every consent record must belong to an existing user.
- A user cannot block themselves; enforce this with a CHECK constraint.
- Every blocking record must identify an existing blocker and blocked user.
- User-role and role-permission mapping uniqueness must be enforced by database constraints.
9. B33 Completion Status
Status: Draft Completed – Pending Team Review

Deliverable: Administration Keys and Constraints

Next Step: B34 – Organisation and Account Keys and Constraints
B34 – Organisation and Account Keys and Constraints
Owner: Member B
Deliverable: Organisation and Account Keys and Constraints
1. Objective
The objective of B34 is to define primary keys, foreign keys, unique constraints, check constraints and integrity rules for the Organisation and Account module.
2. Primary Keys
Entity	Primary Key	Data Type
organisation	organisation_id	BIGINT
organisation_company_detail	company_detail_id	UUID
organisation_location	location_id	UUID
organisation_identifier	identifier_id	UUID
organisation_verification	verification_id	UUID
organisation_account	account_id	UUID
organisation_account_admin	account_admin_id	UUID
organisation_recruiter_mapping	recruiter_mapping_id	UUID
organisation_hierarchy	hierarchy_id	UUID
organisation_status_history	status_history_id	UUID
3. Foreign Keys
Child Entity	Foreign Key	References
organisation_company_detail	organisation_id	organisation(organisation_id)
organisation_location	organisation_id	organisation(organisation_id)
organisation_identifier	organisation_id	organisation(organisation_id)
organisation_verification	organisation_id	organisation(organisation_id)
organisation_verification	verified_by	platform_user(user_id)
organisation_account	organisation_id	organisation(organisation_id)
organisation_account_admin	account_id	organisation_account(account_id)
organisation_account_admin	user_id	platform_user(user_id)
organisation_account_admin	assigned_by	platform_user(user_id)
organisation_recruiter_mapping	organisation_id	organisation(organisation_id)
organisation_recruiter_mapping	recruiter_user_id	platform_user(user_id)
organisation_recruiter_mapping	mapped_by	platform_user(user_id)
organisation_hierarchy	parent_organisation_id	organisation(organisation_id)
organisation_hierarchy	child_organisation_id	organisation(organisation_id)
organisation_status_history	organisation_id	organisation(organisation_id)
organisation_status_history	changed_by	platform_user(user_id)
4. Unique Constraints
1. organisation.public_organisation_id must be unique.
2. Each organisation can have only one current company detail record.
3. Organisation account names should be unique within the same organisation.
4. An organisation identifier should not be duplicated for the same identifier type and issuing country.
5. Duplicate organisation-account administrator mappings must be prevented.
6. Duplicate active recruiter mappings for the same organisation and recruiter must be prevented.
7. Duplicate parent-child hierarchy mappings must be prevented with UNIQUE (parent_organisation_id, child_organisation_id).
8. Parent and child organisation IDs must differ; enforce CHECK (parent_organisation_id <> child_organisation_id).
5. Check Constraints
1. organisation_type must be EMPLOYER, CLIENT or BOTH.
2. organisation_status must contain an approved status.
3. account_status must contain an approved account status.
4. employee_count must not be negative.
5. founded_year must be a valid year.
6. verification_status must contain an approved verification status.
7. effective_to must be later than effective_from when provided.
8. Parent and child organisation IDs must not be identical.
9. mapping_status must contain an approved mapping status.
10. relationship_type must contain an approved hierarchy relationship type.
6. Effective-Dated Recruiter Mapping
1. Recruiter mappings must record their effective start date.
2. An optional effective end date must be later than the start date.
3. Historical mappings must be retained.
4. Only valid active mappings should be used for current recruiter assignments.
5. Prevent overlapping active mappings for the same organisation and recruiter at database level. In PostgreSQL, use a GiST exclusion constraint over organisation_id, recruiter_user_id and the effective-time range, with the btree_gist extension enabled and the constraint limited to ACTIVE mappings. Use half-open ranges [effective_from, effective_to); treat NULL effective_to as an unbounded end.
7. Organisation Hierarchy Rules
1. Every parent organisation must exist.
2. Every child organisation must exist.
3. An organisation cannot be its own parent or child in a hierarchy row.
4. Circular organisation hierarchy relationships must be prevented.
5. Duplicate parent-child relationships must not be allowed.
6. organisation_hierarchy is the single source of truth for parent-child relationships. Do not also store parent_organisation_id in the organisation table.
Circular hierarchy prevention requires database validation, such as a trigger or controlled transaction logic. The validation must also safely handle concurrent hierarchy changes.
8. Additional Integrity Rules
- Every organisation location must belong to an existing organisation.
- Parent-child organisation relationships are stored only in organisation_hierarchy.
- Every organisation account must belong to an existing organisation.
- Every account administrator must reference an existing account and platform user.
- Every recruiter mapping must reference an existing organisation and platform user.
- Every verification record must reference an existing organisation.
- Organisation status history must preserve previous and new status information.
9. B34 Completion Status
Status: Draft Completed – Pending Team Review

Deliverable: Organisation and Account Keys and Constraints

Next Step: B35 – Gig Marketplace Keys and Constraints
B35 – Gig Marketplace Keys and Constraints
Owner: Member C
Deliverable: Gig Marketplace Keys and Constraints
1. Objective
The objective of B35 is to define primary keys, foreign keys, unique constraints, check constraints and integrity rules for the Gig Marketplace module.
2. Primary Keys
Entity	Primary Key	Data Type
gig_request	gig_request_id	UUID
gig_request_window	window_id	UUID
gig_pricing	pricing_id	UUID
gig_worker_profile	gig_worker_id	UUID
gig_worker_availability	availability_id	UUID
gig_application	application_id	UUID
gig_assignment	assignment_id	UUID
gig_handoff_reference	handoff_id	UUID
gig_earnings_reference	earnings_reference_id	UUID
gig_worker_block_list	block_id	UUID
gig_rating	rating_id	UUID
3. Foreign Keys
Child Entity	Foreign Key	References
gig_request	organisation_id	organisation(organisation_id)
gig_request_window	gig_request_id	gig_request(gig_request_id)
gig_pricing	gig_request_id	gig_request(gig_request_id)
gig_worker_profile	user_id	platform_user(user_id)
gig_worker_availability	gig_worker_id	gig_worker_profile(gig_worker_id)
gig_application	gig_request_id	gig_request(gig_request_id)
gig_application	gig_worker_id	gig_worker_profile(gig_worker_id)
gig_assignment	gig_request_id	gig_request(gig_request_id)
gig_assignment	(gig_request_id, window_id)	gig_request_window(gig_request_id, window_id)
gig_assignment	(application_id, gig_request_id, gig_worker_id)	gig_application(application_id, gig_request_id, gig_worker_id)
gig_assignment	gig_worker_id	gig_worker_profile(gig_worker_id)
gig_handoff_reference	assignment_id	gig_assignment(assignment_id)
gig_earnings_reference	assignment_id	gig_assignment(assignment_id)
gig_worker_block_list	gig_worker_id	gig_worker_profile(gig_worker_id)
gig_rating	assignment_id	gig_assignment(assignment_id)
gig_rating	rated_by_user_id	platform_user(user_id)
Important composite-key requirements:
- gig_request_window must have UNIQUE (gig_request_id, window_id).
- gig_application must have UNIQUE (application_id, gig_request_id, gig_worker_id), in addition to its primary key on application_id.
- gig_assignment must reference (gig_request_id, window_id) as a composite foreign key. This guarantees the selected window belongs to the same gig request.
- When application_id is not NULL, gig_assignment must reference (application_id, gig_request_id, gig_worker_id) as a composite foreign key. This guarantees that the linked application belongs to the same request and worker. A NULL application_id is permitted only for an approved direct-assignment workflow.
4. Unique Constraints
1. Each platform user can have only one gig worker profile.
2. A worker must not submit duplicate applications for the same gig request.
3. An application can produce at most one assignment.
4. A gig assignment must reference one specific gig request window.
5. Duplicate external handoff references for the same external system must be prevented where required.
6. Duplicate external earnings references for the same external system must be prevented where required.
7. Enforce UNIQUE (gig_request_id, window_id) on gig_request_window for the composite foreign key.
8. Enforce UNIQUE (application_id, gig_request_id, gig_worker_id) on gig_application for assignment consistency.
5. Check Constraints
1. required_workers must be greater than zero.
2. request_status must contain an approved request status.
3. end_time must be later than start_time.
4. amount must be greater than zero.
5. experience_years must not be negative.
6. worker_status must contain an approved worker status.
7. available_to must be later than available_from.
8. availability_status must contain an approved availability status.
9. application_status must contain an approved application status.
10. assignment_status must contain an approved assignment status.
11. completed_at must not be earlier than started_at when both are provided.
12. rating_score must be between 1 and 5.
13. block_status must contain an approved blocking status.
14. removed_at must not be earlier than created_at when provided.
15. amount_reference must not be negative when provided.
6. Gig Assignment and Window Integrity
1. Every assignment must reference an existing gig request.
2. Every assignment must reference an existing gig worker.
3. Every assignment must reference a specific gig request window.
4. The selected window must belong to the same gig request referenced by the assignment.
5. The assigned worker must match the worker recorded in the accepted application when an application is linked.
6. A worker must not have overlapping active assignments.
7. Cancelled assignments must not block future assignments.
8. Enforce the overlap rule at database level using a trigger or equivalent database logic that checks actual gig window times. Serialize competing assignment attempts for the same worker (for example, with a transaction-level advisory lock keyed by gig_worker_id before checking overlaps) so concurrent transactions cannot create overlapping active assignments.
7. Application and Assignment Rules
1. Every application must reference an existing gig request and worker.
2. Only ACCEPTED applications may produce assignments when an application is linked.
3. An application must not produce duplicate assignments; enforce UNIQUE (application_id) for non-NULL application IDs.
4. When an application is linked, its gig_request_id and gig_worker_id must match the assignment's gig_request_id and gig_worker_id.
5. A direct assignment with NULL application_id is permitted only if the approved business workflow allows it.
6. A worker must not be assigned to a gig if the worker is blocked.
7. Assignment status must follow the approved workflow.
8. Additional Integrity Rules
- Every pricing record must belong to an existing gig request.
- Every availability record must belong to an existing gig worker.
- Every handoff reference must belong to an existing assignment.
- Every earnings reference must belong to an existing assignment.
- Every rating must reference an existing assignment and platform user.
- Gig worker restrictions must be retained for audit and review.
- The assignment overlap check must ignore CANCELLED assignments and inspect the actual time interval in the referenced gig request window.
- External earnings information must remain linked to its external reference.
9. B35 Completion Status
Status: Draft Completed – Pending Team Review

Deliverable: Gig Marketplace Keys and Constraints

Next Step: Phase 2 – SQL Schema Implementation and Validation