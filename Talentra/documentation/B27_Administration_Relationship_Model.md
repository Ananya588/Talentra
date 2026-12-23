
# B27 – Administration Relationship Model

**Project:** Talentra – Job Search and Demand Management Platform  
**Phase:** Phase 2 – Individual Modules  
**Milestone:** Milestone 8 – Relationships Across the Three Modules  
**Backlog:** B27 – Identify Relationships for Administration  
**Owner:** Member A

## 1. Objective

The objective of B27 is to identify the relationships between entities in the Administration module.

The relationship model explains how platform users, credentials, roles, permissions, sessions, audit logs, consent records and blocking records are connected.

## 2. Entities Covered

The following entities identified in B24 are included:

1. platform_user
2. user_credential
3. role
4. permission
5. user_role
6. role_permission
7. user_session
8. audit_log
9. user_consent
10. user_block_list

## 3. Relationship Identification

| No. | Parent Entity | Child Entity | Relationship | Description |
|---|---|---|---|---|
| 1 | platform_user | user_credential | One-to-Many | One user can have multiple credential records over time. |
| 2 | platform_user | user_role | One-to-Many | One user can be assigned multiple roles. |
| 3 | role | user_role | One-to-Many | One role can be assigned to multiple users. |
| 4 | role | role_permission | One-to-Many | One role can contain multiple permission mappings. |
| 5 | permission | role_permission | One-to-Many | One permission can be assigned to multiple roles. |
| 6 | platform_user | user_session | One-to-Many | One user can have multiple active or historical sessions. |
| 7 | platform_user | audit_log | One-to-Many | One user can generate multiple audit records. |
| 8 | platform_user | user_consent | One-to-Many | One user can have multiple consent records. |
| 9 | platform_user | user_block_list | One-to-Many | A user can have multiple blocking records as the blocker. |
| 10 | platform_user | user_block_list | One-to-Many | A user can be the blocked target in multiple records. |

## 4. Important Many-to-Many Relationships

### 4.1 User and Role

- One user can have multiple roles.
- One role can belong to multiple users.
- The user_role entity connects platform_user and role.
- Therefore, platform_user and role have a many-to-many relationship.

### 4.2 Role and Permission

- One role can contain multiple permissions.
- One permission can be assigned to multiple roles.
- The role_permission entity connects role and permission.
- Therefore, role and permission have a many-to-many relationship.

## 5. Relationship Diagram

```mermaid
erDiagram
    platform_user ||--o{ user_credential : has
    platform_user ||--o{ user_role : assigned
    role ||--o{ user_role : contains
    role ||--o{ role_permission : has
    permission ||--o{ role_permission : assigned
    platform_user ||--o{ user_session : creates
    platform_user ||--o{ audit_log : generates
    platform_user ||--o{ user_consent : provides
    platform_user ||--o{ user_block_list : blocks
    platform_user ||--o{ user_block_list : blocked_in
```

## 6. Relationship Rules

1. Every user_role record must refer to an existing user and role.
2. Every role_permission record must refer to an existing role and permission.
3. A user may have multiple roles.
4. A role may have multiple permissions.
5. A user may have multiple session records.
6. Audit records should maintain a reference to the user who performed the action when known.
7. Consent records should be associated with the relevant user.
8. Blocking records should identify the blocking user and the blocked target.

## 7. Pending Design Decisions

- Confirm whether a user can have multiple credential records or only one current credential.
- Confirm whether user roles need effective dates.
- Confirm whether system-generated audit records can exist without a user reference.
- Confirm how blocking relationships will represent different user types.
- Confirm whether consent records need version history.

## 8. B27 Completion Status

**Status:** Logical relationships checked against the B33 foreign keys. These relationships do not by themselves establish database access-control policy. Team approval and official-docket comparison are not evidenced.

**Deliverable:** Administration Relationship Model

**Related implementation:** `database/006_administration_schema_and_constraints.sql`