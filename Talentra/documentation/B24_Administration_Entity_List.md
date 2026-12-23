# B24 – Administration Entity List

**Project:** Talentra – Job Search and Demand Management Platform  
**Phase:** Phase 2 – Individual Modules  
**Milestone:** Milestone 7 – Entities Across the Three Modules  
**Backlog:** B24 – Identify Entities for Administration  
**Owner:** Member A

## 1. Objective

The objective of B24 is to identify all database entities required for the Administration module.

The Administration module manages user identity, credentials, roles, permissions, sessions, audit trails, consent records and blocking lists.

## 2. Scope

The entity identification will cover:

- User identity
- User credentials
- Roles and permissions
- User sessions
- Audit trail
- Consent records
- Blocking lists

## 3. Implementation-Aligned Administration Entities

| No. | Entity Name | Purpose |
|---|---|---|
| 1 | platform_user | Stores user identity and account information. |
| 2 | user_credential | Stores authentication credential information. |
| 3 | role | Stores available user roles. |
| 4 | permission | Stores individual access permissions. |
| 5 | user_role | Maps users to their assigned roles. |
| 6 | role_permission | Maps permissions to roles. |
| 7 | user_session | Stores user session information. |
| 8 | audit_log | Records important user and system activities. |
| 9 | user_consent | Stores user consent records. |
| 10 | user_block_list | Stores blocking relationships and restrictions. |

## 5. Entity Grouping

The proposed entities can be grouped into:

1. Identity Management
   - platform_user
   - user_credential
   - user_session

2. Access Control
   - role
   - permission
   - user_role
   - role_permission

3. Monitoring and Compliance
   - audit_log
   - user_consent

4. Blocking Management
   - user_block_list

   ## 6. Entity Descriptions

| Entity | Description |
|---|---|
| platform_user | Stores the basic identity and account details of every platform user. |
| user_credential | Stores authentication details required for secure login. |
| role | Stores roles such as candidate, employer, recruiter and administrator. |
| permission | Stores individual actions that users are allowed to perform. |
| user_role | Connects users with their assigned roles. |
| role_permission | Connects roles with the permissions they receive. |
| user_session | Stores active user session information. |
| audit_log | Maintains records of important actions performed by users and the system. |
| user_consent | Stores records of user consent and related preferences. |
| user_block_list | Stores restrictions that prevent specified users from interacting with other users. |
## 7. Requirement Coverage

| Administration Requirement | Covered By |
|---|---|
| User identity | platform_user |
| User credentials | user_credential |
| Roles | role |
| Permissions | permission |
| User-to-role mapping | user_role |
| Role-to-permission mapping | role_permission |
| User sessions | user_session |
| Audit trail | audit_log |
| Consent records | user_consent |
| Blocking lists | user_block_list |

## 8. Pending Design Decisions

- Confirm whether platform_user will be shared across all Talentra modules.
- Confirm whether blocking lists require separate records for candidates, employers, recruiters and consultants.
- Ensure audit_log records are append-only.
## 9. B24 Completion Status

**Status:** Entity inventory reconciled to the 10 entities in Milestone 9 and the B33 schema. No team approval or official-docket comparison is evidenced in this workspace.

**Deliverable:** Administration Entity List

**Related implementation:** `database/006_administration_schema_and_constraints.sql`