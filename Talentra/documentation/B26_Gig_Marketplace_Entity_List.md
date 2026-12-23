
# B26 – Gig Marketplace Entity List

**Project:** Talentra – Job Search and Demand Management Platform  
**Phase:** Phase 2 – Individual Modules  
**Milestone:** Milestone 7 – Entities Across the Three Modules  
**Backlog:** B26 – Identify Entities for Gig Marketplace  
**Owner:** Member C

## 1. Objective

The objective of B26 is to identify the database entities required for the Gig Marketplace module.

The module manages gig requests, gig worker profiles, worker availability and gig applications. It also supports assignments, handoff references, earnings references, gig worker restrictions and ratings.

## 2. Scope

The entity identification covers:

- Gig requests
- Gig request windows and pricing
- Gig worker profiles
- Gig worker availability
- Gig applications
- Gig assignments
- Handoff references
- Earnings references from external systems
- Gig worker lists and blacklists
- Gig ratings

## 3. Proposed Gig Marketplace Entities

| No. | Entity Name | Purpose |
|---|---|---|
| 1 | gig_request | Stores gig opportunities and their basic details. |
| 2 | gig_request_window | Stores the start and end dates or times for a gig request. |
| 3 | gig_pricing | Stores pricing information associated with a gig request. |
| 4 | gig_worker_profile | Stores gig worker profile information. |
| 5 | gig_worker_availability | Stores the availability periods of gig workers. |
| 6 | gig_application | Stores applications submitted by gig workers for gig requests. |
| 7 | gig_assignment | Stores details of gig workers assigned to gig requests. |
| 8 | gig_handoff_reference | Stores references related to gig handoffs. |
| 9 | gig_earnings_reference | Stores references to earnings information maintained by external systems. |
| 10 | gig_worker_block_list | Stores restrictions or blacklist records for gig workers. |
| 11 | gig_rating | Stores ratings and feedback related to gig work. |

## 4. Entity Grouping

The proposed entities can be grouped into the following categories:

### 4.1 Gig Request Management
- gig_request
- gig_request_window
- gig_pricing

### 4.2 Gig Worker Management
- gig_worker_profile
- gig_worker_availability

### 4.3 Application and Assignment Management
- gig_application
- gig_assignment

### 4.4 Handoff and Earnings References
- gig_handoff_reference
- gig_earnings_reference

### 4.5 Restrictions and Ratings
- gig_worker_block_list
- gig_rating

## 5. Entity Descriptions

| Entity | Description |
|---|---|
| gig_request | Maintains information about gig opportunities created in the marketplace. |
| gig_request_window | Maintains the time window during which a gig is scheduled. |
| gig_pricing | Maintains the pricing details of a gig opportunity. |
| gig_worker_profile | Maintains information about workers participating in the gig marketplace. |
| gig_worker_availability | Records the periods when gig workers are available for assignments. |
| gig_application | Records applications submitted by workers for available gigs. |
| gig_assignment | Records the assignment of a gig to a selected worker. |
| gig_handoff_reference | Maintains references associated with transferring or handing off gig work. |
| gig_earnings_reference | Maintains references to earnings records managed by external systems. |
| gig_worker_block_list | Maintains records of gig workers who are restricted or blacklisted. |
| gig_rating | Maintains ratings and feedback associated with gig work. |

## 6. Requirement Coverage

| Gig Marketplace Requirement | Covered By |
|---|---|
| Gig requests | gig_request |
| Gig windows | gig_request_window |
| Gig pricing | gig_pricing |
| Gig worker profiles | gig_worker_profile |
| Worker availability | gig_worker_availability |
| Gig applications | gig_application |
| Gig assignments | gig_assignment |
| Handoff references | gig_handoff_reference |
| External earnings references | gig_earnings_reference |
| Gig worker lists and blacklists | gig_worker_block_list |
| Ratings | gig_rating |

## 7. Pending Design Decisions

- Confirm whether gig requests can contain multiple scheduled windows.
- Confirm how gig pricing will be represented.
- Confirm how gig worker profiles will reference the platform user identity.
- Confirm how worker availability will be recorded.
- Confirm how duplicate applications will be handled.
- Confirm how assignments will reference accepted applications.
- Confirm how handoff references will connect to external systems.
- Confirm how external earnings references will be maintained.
- Confirm how gig worker restrictions and blacklists will be managed.
- Confirm how ratings will be associated with completed gig assignments.

## 8. B26 Completion Status

**Status:** Entity inventory reconciled to the 11 entities in Milestone 9 and the B35 schema. No team approval or official-docket comparison is evidenced in this workspace.

**Deliverable:** Gig Marketplace Entity List

**Related implementation:** `database/008_gig_marketplace_schema_and_constraints.sql`
