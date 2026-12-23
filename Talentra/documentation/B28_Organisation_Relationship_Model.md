
# B28 – Organisation and Account Relationship Model

**Project:** Talentra – Job Search and Demand Management Platform  
**Phase:** Phase 2 – Individual Modules  
**Milestone:** Milestone 8 – Relationships Across the Three Modules  
**Backlog:** B28 – Identify Relationships for Organisation and Account  
**Owner:** Member B

## 1. Objective

The objective of B28 is to identify the relationships between entities in the Organisation and Account module.

This relationship model explains how organisations, company details, locations, identifiers, verification records, accounts, account administrators, recruiters and organisation hierarchy are connected.

## 2. Entities Covered

The following entities identified in B25 are included:

1. organisation
2. organisation_company_detail
3. organisation_location
4. organisation_identifier
5. organisation_verification
6. organisation_account
7. organisation_account_admin
8. organisation_recruiter_mapping
9. organisation_hierarchy
10. organisation_status_history

## 3. Relationship Identification

| No. | Parent Entity | Child Entity | Relationship | Description |
|---|---|---|---|---|
| 1 | organisation | organisation_company_detail | One-to-Zero-or-One | An organisation can have no company-detail row or one row; `organisation_id` is unique in the child table. |
| 2 | organisation | organisation_location | One-to-Many | One organisation can have multiple locations. |
| 3 | organisation | organisation_identifier | One-to-Many | One organisation can have multiple tax or registration identifiers. |
| 4 | organisation | organisation_verification | One-to-Many | One organisation can have multiple verification records over time. |
| 5 | organisation | organisation_account | One-to-Many | An organisation can have multiple associated accounts. |
| 6 | organisation_account | organisation_account_admin | One-to-Many | One account can have multiple administrators. |
| 7 | organisation | organisation_recruiter_mapping | One-to-Many | One organisation can be mapped to multiple recruiters. |
| 8 | organisation | organisation_hierarchy | Two One-to-Many roles | An organisation may appear as parent and/or child in multiple hierarchy rows. The schema does not enforce a single parent. |
| 9 | organisation | organisation_status_history | One-to-Many | One organisation can have multiple status history records. |

## 4. Important Relationships

### 4.1 Organisation and Location

- One organisation can have multiple office or business locations.
- Each location belongs to an organisation.
- The organisation_location entity maintains these details.

### 4.2 Organisation and Account

- An organisation can have one or more associated accounts.
- Each account belongs to an organisation.
- Account administrators are mapped through organisation_account_admin.

### 4.3 Organisation and Recruiter Mapping

- An organisation can be mapped to multiple recruiters.
- A recruiter may be mapped to multiple organisations if permitted by business rules.
- The organisation_recruiter_mapping entity records these mappings.
- Recruiter identity is owned by the Administration module; this module stores the mapping.

### 4.4 Organisation Hierarchy

- An organisation can have a parent organisation.
- A parent organisation can have multiple child organisations.
- The organisation_hierarchy entity records these relationships.

## 5. Relationship Diagram

```mermaid
erDiagram
    organisation ||--o| organisation_company_detail : has
    organisation ||--o{ organisation_location : has
    organisation ||--o{ organisation_identifier : owns
    organisation ||--o{ organisation_verification : undergoes
    organisation ||--o{ organisation_account : has
    organisation_account ||--o{ organisation_account_admin : managed_by
    organisation ||--o{ organisation_recruiter_mapping : maps
    organisation ||--o{ organisation_hierarchy : parent
    organisation ||--o{ organisation_hierarchy : child
    organisation ||--o{ organisation_status_history : records
```

## 6. Relationship Rules

1. Every company detail record must refer to an existing organisation.
2. Every location must belong to an existing organisation.
3. Every organisation identifier must belong to an existing organisation.
4. Verification records must be associated with an organisation.
5. Every organisation account must reference an existing organisation.
6. Every account administrator mapping must reference an existing account and user.
7. Recruiter mappings must reference an existing organisation and recruiter identity.
8. Organisation hierarchy records must reference valid parent and child organisations.
9. Status history records must reference an existing organisation.
10. `organisation_hierarchy` is the only stored parent-child relationship; the trigger serializes hierarchy writes before cycle validation.
11. Active recruiter mappings use a GiST exclusion constraint over half-open `[effective_from, effective_to)` ranges; adjacent ranges are permitted.

## 7. Remaining Policy Decisions

- Decide whether company-detail history is needed; the current schema permits one row per organisation.
- Confirm whether the schema's multiple-account and multi-account-admin cardinalities are intended.
- Confirm recruiter mapping policy across organisations; overlap prevention applies per organisation/recruiter pair.
- Decide whether an organisation may have multiple parents; the current schema permits it while preventing cycles.
- Define retention and correction policy for verification/status history and configure append-only permissions where required.

## 8. B28 Completion Status

**Status:** Relationships reconciled with B34 foreign keys and cardinalities. The schema permits an organisation to appear in more than one parent relationship; a single-parent policy is not implemented. Team approval and official-docket comparison are not evidenced.

**Deliverable:** Organisation Relationship Model

**Related implementation:** `database/007_organisation_schema_and_constraints.sql`