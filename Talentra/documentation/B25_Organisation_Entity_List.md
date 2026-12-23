
# B25 – Organisation and Account Entity List

**Project:** Talentra – Job Search and Demand Management Platform  
**Phase:** Phase 2 – Individual Modules  
**Milestone:** Milestone 7 – Entities Across the Three Modules  
**Backlog:** B25 – Identify Entities for Organisation and Account  
**Owner:** Member B

## 1. Objective

The objective of B25 is to identify all database entities required for the Organisation and Account module.

This module manages employer organisations, client organisations, company details, locations, tax and registration identifiers, verification status, recruiter mapping, account administrators, account status and organisation hierarchy.

## 2. Scope

The entity identification covers:

- Employer organisations
- Client organisations
- Company details
- Organisation locations
- Tax and registration identifiers
- Organisation verification
- Recruiter mapping
- Account administrators
- Account status
- Organisation hierarchy

## 3. Proposed Organisation Entities

| No. | Entity Name | Purpose |
|---|---|---|
| 1 | organisation | Stores the basic details of employer and client organisations. |
| 2 | organisation_company_detail | Stores company information such as company name, description and website. |
| 3 | organisation_location | Stores office and business locations of an organisation. |
| 4 | organisation_identifier | Stores tax and legal registration identifiers. |
| 5 | organisation_verification | Stores organisation verification details and status. |
| 6 | organisation_account | Stores account information associated with an organisation. |
| 7 | organisation_account_admin | Maps account administrators to organisation accounts. |
| 8 | organisation_recruiter_mapping | Maps recruiters to the organisations they manage. |
| 9 | organisation_hierarchy | Represents parent and child organisation relationships. |
| 10 | organisation_status_history | Maintains the history of organisation status changes. |

## 4. Entity Grouping

The proposed entities can be grouped into the following categories:

### 4.1 Organisation Management
- organisation
- organisation_company_detail

### 4.2 Location and Identification
- organisation_location
- organisation_identifier

### 4.3 Verification Management
- organisation_verification

### 4.4 Account Management
- organisation_account
- organisation_account_admin

### 4.5 Recruiter and Hierarchy Management
- organisation_recruiter_mapping
- organisation_hierarchy

### 4.6 Status Management
- organisation_status_history

## 5. Entity Descriptions

| Entity | Description |
|---|---|
| organisation | Stores the main identity of an employer or client organisation. |
| organisation_company_detail | Stores additional company-related information. |
| organisation_location | Stores the different physical locations of an organisation. |
| organisation_identifier | Stores tax numbers and legal registration identifiers. |
| organisation_verification | Stores verification information and verification status. |
| organisation_account | Stores the account associated with an organisation. |
| organisation_account_admin | Records which users administer an organisation account. |
| organisation_recruiter_mapping | Records the recruiters mapped to an organisation. |
| organisation_hierarchy | Stores relationships between parent and child organisations. |
| organisation_status_history | Records changes in organisation status over time. |

## 6. Requirement Coverage

| Organisation Requirement | Covered By |
|---|---|
| Employer organisations | organisation |
| Client organisations | organisation |
| Company details | organisation_company_detail |
| Organisation locations | organisation_location |
| Tax identifiers | organisation_identifier |
| Registration identifiers | organisation_identifier |
| Verification status | organisation_verification |
| Recruiter mapping | organisation_recruiter_mapping |
| Account administrators | organisation_account_admin |
| Account status | organisation_account |
| Organisation hierarchy | organisation_hierarchy |
| Organisation status history | organisation_status_history |

## 7. Pending Design Decisions

- Confirm whether employer and client organisations will use one common organisation entity with an organisation type.
- Confirm whether an organisation can have multiple locations.
- Confirm how tax and registration identifiers will be classified.
- Confirm how organisation verification statuses will be maintained.
- Confirm whether an organisation can have multiple account administrators.
- Confirm how recruiter mapping will reference recruiters owned by the Administration module.
- Confirm how parent and child organisation relationships will be maintained.

## 8. B25 Completion Status

**Status:** Entity inventory reconciled to the 10 entities in Milestone 9 and the B34 schema. No team approval or official-docket comparison is evidenced in this workspace.

**Deliverable:** Organisation Entity List

**Related implementation:** `database/007_organisation_schema_and_constraints.sql`
