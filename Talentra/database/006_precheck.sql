-- PostgreSQL pre-check for Talentra Phase 2 Administration.

-- 1. Check existing tables that may conflict
SELECT
    table_name
FROM information_schema.tables
WHERE table_schema = 'public'
  AND table_name IN (
      'platform_user',
      'user_credential',
      'role',
      'permission',
      'user_role',
      'role_permission',
      'user_session',
      'audit_log',
      'user_consent',
      'user_block_list',
      'candidate_profile',
      'profile_view_history',
      'candidate_activity_log',
      'job_requirement',
      'application_status_history',
      'job_shortlist_history',
      'job_bookmark_history'
  )
ORDER BY table_name;

-- 2. Check Phase 1 user reference columns
SELECT
    table_name,
    column_name,
    data_type
FROM information_schema.columns
WHERE table_schema = 'public'
  AND column_name IN (
      'user_id',
      'viewer_user_id',
      'actor_user_id',
      'created_by_user_id',
      'changed_by_user_id'
  )
  AND table_name IN (
      'candidate_profile',
      'profile_view_history',
      'candidate_activity_log',
      'job_requirement',
      'application_status_history',
      'job_shortlist_history',
      'job_bookmark_history'
  )
ORDER BY table_name, column_name;

-- 3. Confirm PostgreSQL version
SELECT version();