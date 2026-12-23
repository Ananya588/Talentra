Phase 2 -- Milestone 9: Column Lists
Project: Talentra -- Job Search and Demand Management Platform
Phase: Phase 2 -- Individual Modules
Milestone: Milestone 9 -- Columns Across the Three Modules
B30 -- Administration Column List
Owner: Member A
Deliverable: Administration Column List
1. Objective
   The objective of B30 is to identify the columns required for all
   entities in the Administration module.
   For every column, this document specifies:
   - Column name
   - Data type
   - Domain or allowed values
   - Nullability
   - Sensitive data classification
2. Entities Covered
3. platform_user
4. user_credential
5. role
6. permission
7. user_role
8. role_permission
9. user_session
10. audit_log
11. user_consent
12. user_block_list
13. Column Definitions
    3.1 platform_user
    Purpose: Stores the basic identity and account information of
    platform users.
    Column Name      Data Type      Domain / Allowed  Nullable       Sensitive Data
    Values                           Class
    user_id          BIGINT         Unique internal   No             Internal
    user identifier;
    shared across
    Talentra modules
    public_user_id   UUID           Unique            No             Internal
    external/public
    user identifier
  full_name        VARCHAR(150)   Valid user name   No             Personal

  email            VARCHAR(255)   Valid email       No             Personal
address                          

  phone_number     VARCHAR(20)    Valid phone       Yes            Personal
number                           

  user_type        VARCHAR(30)    CANDIDATE,        No             Internal
EMPLOYER,
RECRUITER,
CONSULTANT, ADMIN                

  account_status   VARCHAR(20)    ACTIVE, INACTIVE, No             Internal
SUSPENDED,
BLOCKED                          

  email_verified   BOOLEAN        TRUE or FALSE     No             Internal

  phone_verified   BOOLEAN        TRUE or FALSE     No             Internal

  created_at       TIMESTAMPTZ    Valid timestamp   No             Internal
updated_at       TIMESTAMPTZ    Valid timestamp   No             Internal
3.2 user_credential
Purpose: Stores authentication credential information securely.
Column Name           Data Type      Domain /        Nullable       Sensitive Data
Allowed Values                 Class
credential_id         UUID           Unique          No             Internal
credential
identifier                     

  user_id               BIGINT         References      No             Internal
platform_user                  

  password_hash         VARCHAR(255)   Secure password No             Highly
hash                           Sensitive

  password_updated_at   TIMESTAMPTZ    Valid timestamp Yes            Sensitive

  failed_attempts       INTEGER        Zero or         No             Sensitive
positive
integer                        

  locked_until          TIMESTAMPTZ    Valid timestamp Yes            Sensitive

  created_at            TIMESTAMPTZ    Valid timestamp No             Internal
updated_at            TIMESTAMPTZ    Valid timestamp No             Internal
3.3 role
Purpose: Stores the roles available in the Talentra platform.
Column Name        Data Type      Domain /       Nullable       Sensitive Data
Allowed Values                Class
role_id            UUID           Unique role    No             Internal
identifier                    

  role_name          VARCHAR(100)   Unique role    No             Internal
name                          

  role_description   TEXT           Description of Yes            Internal
the role                      

  is_system_role     BOOLEAN        TRUE or FALSE  No             Internal

  created_at         TIMESTAMPTZ    Valid          No             Internal
timestamp
updated_at         TIMESTAMPTZ    Valid          No             Internal
timestamp
3.4 permission
Purpose: Stores individual permissions that control access to
platform features.
Column Name              Data Type      Domain /       Nullable       Sensitive Data
Allowed Values                Class
permission_id            UUID           Unique         No             Internal
permission
identifier                    

  permission_code          VARCHAR(100)   Unique         No             Internal
permission
code                          

  permission_name          VARCHAR(150)   Name of        No             Internal
permission                    

  permission_description   TEXT           Description of Yes            Internal
permission                    

  module_name              VARCHAR(100)   Platform       No             Internal
module name
created_at               TIMESTAMPTZ    Valid          No             Internal
timestamp
3.5 user_role
Purpose: Connects platform users with their assigned roles.
Column Name    Data Type      Domain /        Nullable       Sensitive Data
Allowed Values                 Class
user_role_id   UUID           Unique mapping  No             Internal
identifier                     

  user_id        BIGINT         References      No             Internal
platform_user                  

  role_id        UUID           References role No             Internal

  assigned_at    TIMESTAMPTZ    Valid           No             Internal
assignment
timestamp                      

  assigned_by    BIGINT         References      Yes            Internal
platform_user
expires_at     TIMESTAMPTZ    Valid expiry    Yes            Internal
timestamp
3.6 role_permission
Purpose: Connects roles with the permissions assigned to them.
Column Name          Data Type      Domain /        Nullable       Sensitive Data
Allowed Values                 Class
role_permission_id   UUID           Unique mapping  No             Internal
identifier                     

  role_id              UUID           References role No             Internal

  permission_id        UUID           References      No             Internal
permission                     

  assigned_at          TIMESTAMPTZ    Valid           No             Internal
assignment
timestamp
assigned_by          BIGINT         References      Yes            Internal
platform_user
3.7 user_session
Purpose: Stores identity-related user session information.
Column Name          Data Type      Domain /        Nullable       Sensitive Data
Allowed Values                 Class
session_id           UUID           Unique session  No             Internal
identifier                     

  user_id              BIGINT         References      No             Internal
platform_user                  

  session_token_hash   VARCHAR(255)   Secure hash of  No             Highly
session token                  Sensitive

  created_at           TIMESTAMPTZ    Session         No             Internal
creation
timestamp                      

  expires_at           TIMESTAMPTZ    Session expiry  No             Internal
timestamp                      

  revoked_at           TIMESTAMPTZ    Session         Yes            Internal
revocation
timestamp
session_status       VARCHAR(20)    ACTIVE,         No             Internal
EXPIRED,
REVOKED
3.8 audit_log
Purpose: Records important activities performed by users and the
system.
Column Name      Data Type      Domain /        Nullable       Sensitive Data
Allowed Values                 Class
audit_id         UUID           Unique audit    No             Internal
identifier                     

  user_id          BIGINT         References      Yes            Internal
platform_user                  

  action           VARCHAR(100)   Action          No             Internal
performed                      

  entity_name      VARCHAR(100)   Name of         No             Internal
affected entity                

  entity_id        VARCHAR(100)   Identifier of   Yes            Internal
affected record                

  action_details   JSONB          Structured      Yes            Sensitive
action details                 

  ip_address       INET           Valid IP        Yes            Personal
address
created_at       TIMESTAMPTZ    Event timestamp No             Internal
3.9 user_consent
Purpose: Stores user consent records and consent-related
information.
Column Name      Data Type      Domain /        Nullable       Sensitive Data
Allowed Values                 Class
consent_id       UUID           Unique consent  No             Internal
identifier                     

  user_id          BIGINT         References      No             Internal
platform_user                  

  consent_type     VARCHAR(100)   Type of consent No             Internal

  consent_status   VARCHAR(20)    GRANTED,        No             Sensitive
WITHDRAWN,
DENIED                         

  policy_version   VARCHAR(50)    Version of      No             Internal
consent policy                 

  consented_at     TIMESTAMPTZ    Consent         Yes            Sensitive
timestamp                      

  withdrawn_at     TIMESTAMPTZ    Withdrawal      Yes            Sensitive
timestamp
created_at       TIMESTAMPTZ    Record creation No             Internal
timestamp
updated_at       TIMESTAMPTZ    Last update     No             Internal
timestamp
3.10 user_block_list
Purpose: Stores restrictions that prevent specified users from
interacting with other users.
Column Name       Data Type      Domain /        Nullable       Sensitive Data
Allowed Values                 Class
block_id          UUID           Unique blocking No             Internal
record
identifier                     

  blocker_user_id   BIGINT         References      No             Internal
platform_user                  

  blocked_user_id   BIGINT         References      No             Personal
platform_user                  

  reason            TEXT           Reason for      Yes            Sensitive
blocking                       

  block_status      VARCHAR(20)    ACTIVE, REMOVED No             Internal

  created_at        TIMESTAMPTZ    Blocking        No             Internal
timestamp
removed_at        TIMESTAMPTZ    Removal         Yes            Internal
timestamp
updated_at        TIMESTAMPTZ    Last update     No             Internal
timestamp
4. Sensitive Data Classification
The following classifications are used:
Classification          Meaning                 Examples
Public                  Information intended    Public platform
for public access       information

  Internal                Information used        IDs, role names,
internally by the       timestamps
platform                

  Personal                Information that        Name, email, phone
identifies a person     number, IP address

  Sensitive               Information requiring   Consent details,
additional protection   security activity
Highly Sensitive        Information requiring   Password hashes,
strict security         session token hashes
protection
5. General Column Design Rules
1. BIGINT identity keys are used for shared internal user and
   organisation identifiers so existing Phase 1 foreign-key columns
   remain compatible.
2. UUID public identifiers are retained for external-safe
   identification of users and organisations; standalone module
   entities may continue to use UUID where specified.
3. TIMESTAMPTZ is used for date and time information.
4. BOOLEAN is used for true or false values.
5. VARCHAR is used for text with defined maximum lengths.
6. TEXT is used for longer descriptions.
7. JSONB is used for structured audit details where required.
8. Passwords and session tokens must never be stored in plain text.
9. Sensitive information must be protected through appropriate access
   controls.
10. Required columns must not accept NULL values.
11. Audit records must be protected from unauthorised modification or
    deletion.
12. Pending Design Decisions
    - Shared identity decision: platform_user.user_id is BIGINT and is the
      internal user key across all modules; public_user_id is UUID.
    - Confirm whether users can have multiple credential records.
    - Confirm the final list of role names and permission codes.
    - Confirm whether user sessions require additional identity-related
      fields.
    - Confirm the retention policy for audit records.
    - Confirm the exact consent categories.
    - Confirm whether blocking records need to support different user
      types.
    - Confirm whether all sensitive data classifications match the team's
      security policy.
13. B30 Completion Status
    Status: Draft Completed -- Pending Team Review
    Deliverable: Administration Column List
Next Step: B31 -- Identify Columns for Organisation and Account
B31 -- Organisation and Account Column List
Owner: Member B
Deliverable: Organisation and Account Column List
1. Objective
   The objective of B31 is to identify the columns required for all
   entities in the Organisation and Account module.
   Each column includes its name, data type, domain or allowed values,
   nullability and sensitive data classification.
2. Entities Covered
3. organisation
4. organisation_company_detail
5. organisation_location
6. organisation_identifier
7. organisation_verification
8. organisation_account
9. organisation_account_admin
10. organisation_recruiter_mapping
11. organisation_hierarchy
12. organisation_status_history
13. Column Definitions
    3.1 organisation
    Purpose: Stores the basic information of employer and client
    organisations.
    Column Name              Data Type      Domain / Allowed  Nullable       Sensitive Data
    Values                           Class
    organisation_id          BIGINT         Unique internal   No             Internal
    organisation
    identifier;
    compatible with
    Jobs &
    Applications
    public_organisation_id   UUID           Unique            No             Internal
    external/public
    organisation
    identifier
  organisation_name        VARCHAR(200)   Valid             No             Public
organisation name                

  organisation_type        VARCHAR(30)    EMPLOYER, CLIENT, No             Internal
BOTH                             

  organisation_status      VARCHAR(30)    ACTIVE, INACTIVE, No             Internal
SUSPENDED,
PENDING                          

  created_at               TIMESTAMPTZ    Valid timestamp   No             Internal
updated_at               TIMESTAMPTZ    Valid timestamp   No             Internal
3.2 organisation_company_detail
Purpose: Stores additional company-related information.
Column Name           Data Type      Domain /       Nullable       Sensitive Data
Allowed Values                Class
company_detail_id     UUID           Unique company No             Internal
detail
identifier                    

  organisation_id       BIGINT         References     No             Internal
organisation                  

  legal_name            VARCHAR(200)   Registered     No             Internal
company name                  

  website_url           VARCHAR(255)   Valid website  Yes            Public
URL                           

  industry              VARCHAR(100)   Industry       Yes            Public
category                      

  company_description   TEXT           Company        Yes            Public
description                   

  employee_count        INTEGER        Positive       Yes            Internal
integer or
zero                          

  founded_year          SMALLINT       Valid year     Yes            Public

  created_at            TIMESTAMPTZ    Valid          No             Internal
timestamp
updated_at            TIMESTAMPTZ    Valid          No             Internal
timestamp
3.3 organisation_location
Purpose: Stores the physical and business locations of
organisations.
Column Name       Data Type      Domain /       Nullable       Sensitive Data
Allowed Values                Class
location_id       UUID           Unique         No             Internal
location
identifier                    

  organisation_id   BIGINT         References     No             Internal
organisation                  

  location_name     VARCHAR(150)   Office or      Yes            Public
branch name                   

  address_line1     VARCHAR(255)   Address line   No             Personal

  address_line2     VARCHAR(255)   Additional     Yes            Personal
address                       

  city              VARCHAR(100)   Valid city     No             Public
name                          

  state             VARCHAR(100)   Valid state    No             Public
name                          

  country           VARCHAR(100)   Valid country  No             Public
name                          

  postal_code       VARCHAR(20)    Valid postal   Yes            Personal
code                          

  is_head_office    BOOLEAN        TRUE or FALSE  No             Internal
created_at        TIMESTAMPTZ    Valid          No             Internal
timestamp
updated_at        TIMESTAMPTZ    Last update     No             Internal
timestamp
3.4 organisation_identifier
Purpose: Stores tax and legal registration identifiers.
Column Name        Data Type      Domain / Allowed   Nullable       Sensitive Data
Values                            Class
identifier_id      UUID           Unique identifier  No             Internal
record                            

  organisation_id    BIGINT         References         No             Internal
organisation                      

  identifier_type    VARCHAR(50)    GSTIN, PAN, CIN,   No             Sensitive
TAX_ID,
REGISTRATION_NO,
OTHER                             

  identifier_value   VARCHAR(100)   Valid identifier   No             Highly
value                             Sensitive

  issuing_country    VARCHAR(100)   Valid country      No             Internal

  created_at         TIMESTAMPTZ    Valid timestamp    No             Internal
updated_at         TIMESTAMPTZ    Valid timestamp    No             Internal
3.5 organisation_verification
Purpose: Stores organisation verification details and status.
Column Name           Data Type      Domain /        Nullable       Sensitive Data
Allowed Values                 Class
verification_id       UUID           Unique          No             Internal
verification
identifier                     

  organisation_id       BIGINT         References      No             Internal
organisation                   

  verification_type     VARCHAR(50)    IDENTITY, TAX,  No             Internal
REGISTRATION,
BUSINESS                       

  verification_status   VARCHAR(30)    PENDING,        No             Internal
VERIFIED,
REJECTED,
EXPIRED                        

  verified_by           BIGINT         References      Yes            Internal
platform_user                  

  verified_at           TIMESTAMPTZ    Valid timestamp Yes            Internal

  rejection_reason      TEXT           Reason for      Yes            Sensitive
rejection
created_at            TIMESTAMPTZ    Valid timestamp No             Internal
updated_at            TIMESTAMPTZ    Last update     No             Internal
3.6 organisation_account
Purpose: Stores account information associated with organisations.
Column Name       Data Type      Domain /       Nullable       Sensitive Data
Allowed Values                Class
account_id        UUID           Unique account No             Internal
identifier                    

  organisation_id   BIGINT         References     No             Internal
organisation                  

  account_name      VARCHAR(150)   Account name   No             Internal

  account_status    VARCHAR(30)    ACTIVE,        No             Internal
INACTIVE,
SUSPENDED,
CLOSED                        

  created_at        TIMESTAMPTZ    Valid          No             Internal
timestamp
updated_at        TIMESTAMPTZ    Valid          No             Internal
timestamp
3.7 organisation_account_admin
Purpose: Maps platform users to organisation accounts as
administrators.
Column Name        Data Type      Domain / Allowed       Nullable       Sensitive Data
Values                                Class
account_admin_id   UUID           Unique mapping         No             Internal
identifier                            

  account_id         UUID           References             No             Internal
organisation_account                  

  user_id            BIGINT         References             No             Internal
platform_user                         

  assigned_at        TIMESTAMPTZ    Valid assignment       No             Internal
timestamp                             

  assigned_by        BIGINT         References             Yes            Internal
platform_user
is_active          BOOLEAN        TRUE or FALSE          No             Internal
updated_at         TIMESTAMPTZ    Last update             No             Internal
3.8 organisation_recruiter_mapping
Purpose: Records recruiters mapped to organisations.
Column Name            Data Type      Domain /        Nullable       Sensitive Data
Allowed Values                 Class
recruiter_mapping_id   UUID           Unique mapping  No             Internal
identifier                     

  organisation_id        BIGINT         References      No             Internal
organisation                   

  recruiter_user_id      BIGINT         References      No             Internal
platform_user                  

  mapped_by              BIGINT         References      Yes            Internal
platform_user                  

  effective_from         TIMESTAMPTZ    Mapping start   No             Internal
timestamp                      

  effective_to           TIMESTAMPTZ    Mapping end     Yes            Internal
timestamp                      

  mapping_status         VARCHAR(20)    ACTIVE,         No             Internal
INACTIVE
created_at             TIMESTAMPTZ    Valid timestamp No             Internal
updated_at             TIMESTAMPTZ    Last update     No             Internal
3.9 organisation_hierarchy
Purpose: Stores parent-child organisation relationships.
Column Name              Data Type      Domain /       Nullable       Sensitive Data
Allowed Values                Class
hierarchy_id             UUID           Unique         No             Internal
hierarchy
identifier                    

  parent_organisation_id   BIGINT         References     No             Internal
organisation                  

  child_organisation_id    BIGINT         References     No             Internal
organisation                  

  relationship_type        VARCHAR(50)    PARENT,        No             Internal
SUBSIDIARY,
BRANCH
created_at               TIMESTAMPTZ    Valid          No             Internal
timestamp
updated_at               TIMESTAMPTZ    Last update     No             Internal
timestamp
3.10 organisation_status_history
Purpose: Records changes in organisation status.
Column Name         Data Type      Domain /        Nullable       Sensitive Data
Allowed Values                 Class
status_history_id   UUID           Unique history  No             Internal
identifier                     

  organisation_id     BIGINT         References      No             Internal
organisation                   

  previous_status     VARCHAR(30)    Previous        Yes            Internal
organisation
status                         

  new_status          VARCHAR(30)    New             No             Internal
organisation
status                         

  changed_by          BIGINT         References      Yes            Internal
platform_user                  

  change_reason       TEXT           Reason for      Yes            Sensitive
status change
changed_at          TIMESTAMPTZ    Valid timestamp No             Internal
4. Sensitive Data Classification
Classification          Meaning                 Examples
Public                  Information intended    Company name, website,
for public access       industry

  Internal                Information used within IDs, account status,
the platform            timestamps

  Personal                Information that can    Addresses, postal codes
identify a person or
location                

  Sensitive               Information requiring   Verification and
additional protection   rejection details
Highly Sensitive        Information requiring   Tax and registration
strict security         identifiers
5. General Column Design Rules
1. BIGINT identity keys are used for the shared internal organisation
   identifier to remain compatible with the existing Jobs &
   Applications organisation_id BIGINT column.
2. UUID public identifiers are retained for external-safe organisation
   identification; other standalone organisation-module entities may
   use UUID as specified.
3. TIMESTAMPTZ is used for date and time information.
4. BOOLEAN is used for true or false values.
5. VARCHAR is used for text with defined maximum lengths.
6. TEXT is used for longer descriptions.
7. Foreign-key references must point to the appropriate owning entity.
8. Tax and registration identifiers must be protected.
9. Recruiter mappings must support effective dates.
10. Organisation hierarchy must not contain circular relationships.
    Parent-child relationships are stored only in
    organisation_hierarchy; they are not duplicated in organisation.
11. Required columns must not accept NULL values.
12. Pending Design Decisions
    - Shared organisation decision: organisation.organisation_id is BIGINT
      and is compatible with existing Jobs & Applications organisation_id;
      public_organisation_id is UUID.
    - Confirm whether employer and client organisations share the same
      organisation entity.
    - Confirm whether company details can have historical versions.
    - Confirm the supported organisation identifier types.
    - Confirm verification workflows and authorised verifiers.
    - Confirm whether multiple accounts can belong to one organisation.
    - Confirm whether account administrators can manage multiple accounts.
    - Confirm recruiter mapping rules and effective-date handling.
    - Confirm whether an organisation can have multiple parent
      organisations.
    - Confirm the final sensitive data classification with the team.
13. B31 Completion Status
    Status: Draft Completed -- Pending Team Review
    Deliverable: Organisation and Account Column List
Next Step: B32 -- Identify Columns for Gig Marketplace
B32 -- Gig Marketplace Column List
Owner: Member C
Deliverable: Gig Marketplace Column List
1. Objective
   The objective of B32 is to identify the columns required for all
   entities in the Gig Marketplace module.
   Each column includes its name, data type, domain or allowed values,
   nullability and sensitive data classification.
2. Entities Covered
3. gig_request
4. gig_request_window
5. gig_pricing
6. gig_worker_profile
7. gig_worker_availability
8. gig_application
9. gig_assignment
10. gig_handoff_reference
11. gig_earnings_reference
12. gig_worker_block_list
13. gig_rating
14. Column Definitions
    3.1 gig_request
    Purpose: Stores information about gig opportunities.
    Column Name        Data Type      Domain /       Nullable       Sensitive Data
    Allowed Values                Class
    gig_request_id     UUID           Unique gig     No             Internal
    request
    identifier
    organisation_id    BIGINT         References     No             Internal
    organisation
  title              VARCHAR(200)   Gig title      No             Public

  description        TEXT           Gig            Yes            Public
description                   

  gig_category       VARCHAR(100)   Valid gig      No             Internal
category                      

  required_workers   INTEGER        Positive       No             Internal
integer                       

  request_status     VARCHAR(30)    DRAFT, OPEN,   No             Internal
CLOSED,
CANCELLED,
COMPLETED                     

  created_at         TIMESTAMPTZ    Valid          No             Internal
timestamp
updated_at         TIMESTAMPTZ    Valid          No             Internal
timestamp
3.2 gig_request_window
Purpose: Stores the scheduled time windows for gig requests.
Column Name      Data Type      Domain /       Nullable       Sensitive Data
Allowed Values                Class
window_id        UUID           Unique window  No             Internal
identifier                    

  gig_request_id   UUID           References     No             Internal
gig_request                   

  start_time       TIMESTAMPTZ    Valid start    No             Internal
timestamp                     

  end_time         TIMESTAMPTZ    Valid end      No             Internal
timestamp                     

  timezone         VARCHAR(50)    Valid timezone No             Internal
identifier
created_at       TIMESTAMPTZ    Valid          No             Internal
timestamp
updated_at       TIMESTAMPTZ    Last update     No             Internal
timestamp
3.3 gig_pricing
Purpose: Stores pricing information associated with gig requests.
Column Name      Data Type       Domain /       Nullable       Sensitive Data
Allowed Values                Class
pricing_id       UUID            Unique pricing No             Internal
identifier                    

  gig_request_id   UUID            References     No             Internal
gig_request                   

  pricing_type     VARCHAR(30)     FIXED, HOURLY, No             Internal
DAILY                         

  amount           NUMERIC(12,2)   Positive       No             Sensitive
monetary
amount                        

  currency_code    CHAR(3)         Valid ISO      No             Internal
currency code                 

  created_at       TIMESTAMPTZ     Valid          No             Internal
timestamp
updated_at       TIMESTAMPTZ     Valid          No             Internal
timestamp
3.4 gig_worker_profile
Purpose: Stores information about workers participating in the gig
marketplace.
Column Name        Data Type      Domain /        Nullable       Sensitive Data
Allowed Values                 Class
gig_worker_id      UUID           Unique gig      No             Internal
worker
identifier                     

  user_id            BIGINT         References      No             Internal
platform_user                  

  worker_bio         TEXT           Worker          Yes            Personal
description                    

  experience_years   NUMERIC(4,1)   Zero or         Yes            Internal
positive value                 

  worker_status      VARCHAR(30)    ACTIVE,         No             Internal
INACTIVE,
SUSPENDED,
BLOCKED                        

  created_at         TIMESTAMPTZ    Valid timestamp No             Internal
updated_at         TIMESTAMPTZ    Valid timestamp No             Internal
3.5 gig_worker_availability
Purpose: Stores the periods during which gig workers are available.
Column Name           Data Type      Domain / Allowed     Nullable       Sensitive Data
Values                              Class
availability_id       UUID           Unique availability  No             Internal
identifier                          

  gig_worker_id         UUID           References           No             Internal
gig_worker_profile                  

  available_from        TIMESTAMPTZ    Availability start   No             Internal
timestamp                           

  available_to          TIMESTAMPTZ    Availability end     No             Internal
timestamp                           

  availability_status   VARCHAR(20)    AVAILABLE,           No             Internal
UNAVAILABLE
created_at            TIMESTAMPTZ    Valid timestamp      No             Internal
updated_at            TIMESTAMPTZ    Last update          No             Internal
3.6 gig_application
Purpose: Stores applications submitted by gig workers for gig
requests.
Column Name           Data Type      Domain / Allowed     Nullable       Sensitive Data
Values                              Class
application_id        UUID           Unique application   No             Internal
identifier                          

  gig_request_id        UUID           References           No             Internal
gig_request                         

  gig_worker_id         UUID           References           No             Internal
gig_worker_profile                  

  application_status    VARCHAR(30)    APPLIED,             No             Internal
SHORTLISTED,
ACCEPTED, REJECTED,
WITHDRAWN                           

  applied_at            TIMESTAMPTZ    Application          No             Internal
timestamp                           

  reviewed_at           TIMESTAMPTZ    Review timestamp     Yes            Internal
application_message   TEXT           Message from worker  Yes            Personal
updated_at            TIMESTAMPTZ    Last update          No             Internal
3.7 gig_assignment
Purpose: Stores gig assignments given to selected workers.
Column Name         Data Type      Domain / Allowed     Nullable       Sensitive Data
Values                              Class
assignment_id       UUID           Unique assignment    No             Internal
identifier                          

  gig_request_id      UUID           References           No             Internal
gig_request                         

  window_id           UUID           References           No             Internal
gig_request_window(window_id)        

  application_id      UUID           References           Yes            Internal
gig_application                     

  gig_worker_id       UUID           References           No             Internal
gig_worker_profile                  

  assignment_status   VARCHAR(30)    ASSIGNED,            No             Internal
IN_PROGRESS,
COMPLETED, CANCELLED                

  assigned_at         TIMESTAMPTZ    Assignment timestamp No             Internal

  started_at          TIMESTAMPTZ    Work start timestamp Yes            Internal
completed_at        TIMESTAMPTZ    Work completion      Yes            Internal
timestamp
updated_at          TIMESTAMPTZ    Last update          No             Internal
3.8 gig_handoff_reference
Purpose: Stores references related to gig work handoffs.
Column Name          Data Type      Domain / Allowed Nullable       Sensitive Data
Values                          Class
handoff_id           UUID           Unique handoff   No             Internal
identifier                      

  assignment_id        UUID           References       No             Internal
gig_assignment                  

  external_system      VARCHAR(100)   Name of external No             Internal
system                          

  external_reference   VARCHAR(255)   External handoff No             Sensitive
reference                       

  handoff_status       VARCHAR(30)    PENDING,         No             Internal
COMPLETED,
FAILED
created_at           TIMESTAMPTZ    Valid timestamp  No             Internal
3.9 gig_earnings_reference
Purpose: Stores references to earnings information maintained by
external systems.
Column Name             Data Type       Domain / Allowed Nullable       Sensitive Data
Values                          Class
earnings_reference_id   UUID            Unique earnings  No             Internal
reference
identifier                      

  assignment_id           UUID            References       No             Internal
gig_assignment                  

  external_system         VARCHAR(100)    Name of external No             Internal
earnings system                 

  external_reference      VARCHAR(255)    External         No             Sensitive
earnings
reference                       

  currency_code           CHAR(3)         Valid ISO        No             Internal
currency code                   

  amount_reference        NUMERIC(12,2)   Non-negative     Yes            Sensitive
referenced
amount
created_at              TIMESTAMPTZ     Valid timestamp  No             Internal
3.10 gig_worker_block_list
Purpose: Stores restrictions and blacklist records for gig workers.
Column Name     Data Type      Domain / Allowed     Nullable       Sensitive Data
Values                              Class
block_id        UUID           Unique blocking      No             Internal
record identifier                   

  gig_worker_id   UUID           References           No             Internal
gig_worker_profile                  

  reason          TEXT           Reason for           Yes            Sensitive
restriction                         

  block_status    VARCHAR(20)    ACTIVE, REMOVED      No             Internal

  created_at      TIMESTAMPTZ    Valid timestamp      No             Internal
removed_at      TIMESTAMPTZ    Removal timestamp    Yes            Internal
3.11 gig_rating
Purpose: Stores ratings and feedback associated with gig work.
Column Name        Data Type      Domain / Allowed Values  Nullable       Sensitive Data
Class
rating_id          UUID           Unique rating identifier No             Internal

  assignment_id      UUID           References               No             Internal
gig_assignment                          

  rated_by_user_id   BIGINT         References               No             Internal
platform_user(user_id)                  

  rating_score       SMALLINT       Integer from 1 to 5      No             Internal

  feedback           TEXT           Optional rating comments Yes            Personal
created_at         TIMESTAMPTZ    Valid timestamp          No             Internal
4. Sensitive Data Classification
Classification          Meaning                 Examples
Public                  Information intended    Gig title and
for public access       description

  Internal                Information used within IDs, statuses and
the platform            timestamps

  Personal                Information related to  Worker bio and feedback
an individual           

  Sensitive               Information requiring   Pricing and external
additional protection   references
Highly Sensitive        Information requiring   Protected
strict security         authentication or
financial secrets
5. General Column Design Rules
1. Shared user and organisation references use BIGINT internal keys,
   matching Administration and Organisation modules and existing Phase
   1 columns.
2. UUID remains suitable for standalone gig entity identifiers where
   specified.
3. TIMESTAMPTZ is used for date and time information.
4. NUMERIC is used for monetary values.
5. BOOLEAN is used for true or false values.
6. VARCHAR is used for text with defined maximum lengths.
7. TEXT is used for longer descriptions.
8. Every gig application must reference an existing gig request and
   worker.
9. Every gig assignment must reference the specific gig request window
   assigned to the worker.
10. The selected window must belong to the same gig request referenced
    by the assignment; this consistency will be enforced in B35.
11. Gig windows must have a valid start and end time.
12. Earnings references must point to the relevant external system
    record.
13. Sensitive information must be protected through suitable access
    controls.
14. Required Key Combinations for B35
    The following unique key combinations must be implemented in B35:
15. gig_request_window must have a UNIQUE constraint on
    (gig_request_id, window_id). This allows gig_assignment to use a
    composite foreign key that guarantees its selected window belongs
    to the same gig request.
16. gig_application must have a UNIQUE constraint on
    (gig_request_id, gig_worker_id). This prevents duplicate applications
    by the same worker for the same gig request and supports assignment
    consistency validation.
These are key constraints on existing columns; no additional columns
are required for these two combinations.
7. Pending Design Decisions
   - Confirm the final gig categories and request statuses.
   - Confirm whether gig requests can have multiple workers.
   - Confirm pricing rules and supported currencies.
   - Gig worker profiles reference platform_user.user_id using BIGINT,
     the shared internal identity key.
   - Confirm whether availability can contain overlapping periods.
   - Confirm how accepted applications become assignments.
   - Confirm the external systems used for handoff and earnings
     references.
   - Confirm who can block gig workers and remove restrictions.
   - Confirm whether both workers and organisations can submit ratings.
8. B32 Completion Status
   Status: Draft Completed -- Pending Team Review
   Deliverable: Gig Marketplace Column List
Next Step: Milestone 10 -- Keys and Constraints (B33--B35)