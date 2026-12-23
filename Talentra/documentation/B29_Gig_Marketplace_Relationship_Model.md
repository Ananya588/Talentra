
# B29 – Gig Marketplace Relationship Model

**Project:** Talentra – Job Search and Demand Management Platform  
**Phase:** Phase 2 – Individual Modules  
**Milestone:** Milestone 8 – Relationships Across the Three Modules  
**Backlog:** B29 – Identify Relationships for Gig Marketplace  
**Owner:** Member C

## 1. Objective

The objective of B29 is to identify the relationships between entities in the Gig Marketplace module.

The relationship model explains how gig requests, gig workers, availability, applications, assignments, handoff references, earnings references, restrictions and ratings are connected.

## 2. Entities Covered

The following entities identified in B26 are included:

1. gig_request
2. gig_request_window
3. gig_pricing
4. gig_worker_profile
5. gig_worker_availability
6. gig_application
7. gig_assignment
8. gig_handoff_reference
9. gig_earnings_reference
10. gig_worker_block_list
11. gig_rating

## 3. Relationship Identification

| No. | Parent Entity | Child Entity | Relationship | Description |
|---|---|---|---|---|
| 1 | gig_request | gig_request_window | One-to-Many | One gig request can have multiple scheduled windows. |
| 2 | gig_request | gig_pricing | One-to-Many | One gig request can have multiple pricing records or revisions. |
| 3 | gig_worker_profile | gig_worker_availability | One-to-Many | One worker can have multiple availability periods. |
| 4 | gig_request | gig_application | One-to-Many | One gig request can receive multiple applications. |
| 5 | gig_worker_profile | gig_application | One-to-Many | One worker can apply for multiple gigs. |
| 6 | gig_application | gig_assignment | One-to-Zero-or-One | An accepted application may result in an assignment. |
| 7 | gig_request | gig_assignment | One-to-Many | One gig request may have multiple assignments, depending on its requirements. |
| 8 | gig_assignment | gig_handoff_reference | One-to-Many | An assignment can have multiple handoff references. |
| 9 | gig_assignment | gig_earnings_reference | One-to-Many | An assignment can have multiple external earnings references. |
| 10 | gig_worker_profile | gig_worker_block_list | One-to-Many | A worker can have multiple restriction records. |
| 11 | gig_assignment | gig_rating | One-to-Many | An assignment can have ratings from multiple users; `(assignment_id, rated_by_user_id)` is unique. |

## 4. Important Relationships

### 4.1 Gig Request and Gig Application

- One gig request can receive applications from multiple workers.
- One worker can apply for multiple gig requests.
- The gig_application entity connects gig_request and gig_worker_profile.
- This creates a many-to-many relationship between gig requests and workers.

### 4.2 Application and Assignment

- A worker submits an application for a gig.
- An accepted application may lead to an assignment.
- The gig_assignment entity records the selected worker and assigned gig.

### 4.3 Gig Worker and Availability

- One gig worker can have multiple availability periods.
- Availability records help identify whether a worker is suitable for a requested gig window.

### 4.4 Assignment and Handoff

- An assignment may contain handoff references.
- These references help track work handoffs between systems or parties.

### 4.5 Assignment and Ratings

- Completed gig assignments may receive ratings and feedback.
- Ratings should be associated with the relevant assignment.

## 5. Relationship Diagram

```mermaid
erDiagram
    gig_request ||--o{ gig_request_window : has
    gig_request ||--o{ gig_pricing : has
    gig_worker_profile ||--o{ gig_worker_availability : has
    gig_request ||--o{ gig_application : receives
    gig_worker_profile ||--o{ gig_application : submits
    gig_application ||--o| gig_assignment : results_in
    gig_request ||--o{ gig_assignment : produces
    gig_assignment ||--o{ gig_handoff_reference : has
    gig_assignment ||--o{ gig_earnings_reference : references
    gig_worker_profile ||--o{ gig_worker_block_list : has
    gig_assignment ||--o{ gig_rating : receives
```

## 6. Relationship Rules

1. Every gig request window must belong to an existing gig request.
2. Every pricing record must reference an existing gig request.
3. Every availability record must belong to an existing gig worker.
4. Every application must reference an existing gig request and gig worker.
5. An assignment must reference a valid gig request and selected worker.
6. An assignment resulting from an application must reference the accepted application.
7. Handoff references must be associated with a valid assignment.
8. Earnings references must be associated with a valid assignment.
9. Blocking records must identify the relevant gig worker and restriction.
10. Ratings must reference the relevant assignment.
11. Active assignments must not overlap for a worker. The B35 trigger serializes assignment writes with a worker-keyed transaction advisory lock, checks half-open request-window timestamps, and excludes cancelled assignments.
12. An active worker-wide restriction blocks applications and assignments. The schema has no blocker or organisation-scope columns, so it cannot express per-organisation blocking.

## 7. Remaining Policy Decisions

- Decide who may submit a rating and whether rating is limited to completed assignments; the schema only enforces assignment/user uniqueness and score range.
- Define ownership and removal authority for worker-wide block records.
- Approve or reject a direct-assignment workflow; current trigger rejects assignments without an accepted application.
- Define whether multiple pricing rows are revisions, alternatives, or per-window prices; there are no effective dates on pricing rows.
- Define external handoff/earnings reconciliation and retention policies.

## 8. B29 Completion Status

**Status:** Relationships reconciled with B35 keys and triggers. The schema allows one rating per assignment and rating user; policy on who may rate is not enforced. Team approval and official-docket comparison are not evidenced.

**Deliverable:** Gig Relationship Model

**Related implementation:** `database/008_gig_marketplace_schema_and_constraints.sql`