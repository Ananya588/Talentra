-- Candidate job actions: retain the exact job associated with a save event.
-- Existing organisation-level bookmark history remains valid for legacy records.

ALTER TABLE job_bookmark_history
    ADD COLUMN IF NOT EXISTS job_requirement_id BIGINT;

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint WHERE conname = 'fk_job_bookmark_history_job_requirement'
    ) THEN
        ALTER TABLE job_bookmark_history
            ADD CONSTRAINT fk_job_bookmark_history_job_requirement
            FOREIGN KEY (job_requirement_id) REFERENCES job_requirement(id)
            ON UPDATE RESTRICT ON DELETE RESTRICT;
    END IF;
END $$;

CREATE INDEX IF NOT EXISTS idx_job_bookmark_history_candidate_job
    ON job_bookmark_history(candidate_profile_id, job_requirement_id, action_at DESC);
