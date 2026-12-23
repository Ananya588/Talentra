-- Candidate resume uploads. Binary content is stored for this local Talentra deployment;
-- production storage can replace file_content with an object-storage reference.

ALTER TABLE candidate_resume
    ADD COLUMN IF NOT EXISTS file_name VARCHAR(255),
    ADD COLUMN IF NOT EXISTS mime_type VARCHAR(100),
    ADD COLUMN IF NOT EXISTS file_size_bytes INTEGER,
    ADD COLUMN IF NOT EXISTS file_content BYTEA,
    ADD COLUMN IF NOT EXISTS uploaded_at TIMESTAMPTZ;

ALTER TABLE candidate_resume
    DROP CONSTRAINT IF EXISTS chk_candidate_resume_file_size;

ALTER TABLE candidate_resume
    ADD CONSTRAINT chk_candidate_resume_file_size
    CHECK (file_size_bytes IS NULL OR (file_size_bytes > 0 AND file_size_bytes <= 5242880));

CREATE INDEX IF NOT EXISTS idx_candidate_resume_profile_active
    ON candidate_resume(candidate_profile_id, deleted_at, created_at DESC);
