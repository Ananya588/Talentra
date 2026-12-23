require("dotenv").config();

const express = require("express");
const cors = require("cors");
const { Pool } = require("pg");

const app = express();
const port = Number(process.env.PORT || 3000);

if (!process.env.DATABASE_URL) {
  throw new Error("DATABASE_URL is required");
}

const pool = new Pool({
  connectionString: process.env.DATABASE_URL
});

function requestedUserId(req) {
  const value = req.header("x-user-id") || req.query.userId || process.env.DEMO_USER_ID;
  if (!value || !/^\d+$/.test(String(value))) return null;
  return Number(value);
}

async function requireAdmin(req, res) {
  const userId = requestedUserId(req);
  if (!userId) {
    res.status(401).json({ error: "Administrator identity is required" });
    return null;
  }

  const result = await pool.query(`
    SELECT user_id
    FROM platform_user
    WHERE user_id = $1
      AND user_type = 'ADMIN'
      AND account_status = 'ACTIVE'
  `, [userId]);

  if (!result.rows[0]) {
    res.status(403).json({ error: "Administrator access is required" });
    return null;
  }

  return userId;
}

app.use(cors());
app.use(express.json());

app.get("/api/health", async (_req, res) => {
  try {
    const result = await pool.query("SELECT current_database() AS database");
    res.json({ status: "ok", database: result.rows[0].database });
  } catch (error) {
    console.error("Database health check failed:", error.message);
    res.status(503).json({ status: "error", message: "Database unavailable" });
  }
});

app.get("/api/kpis/application-volume", async (_req, res) => {
  try {
    const result = await pool.query(`
      SELECT date_key,
             job_key,
             application_source_code,
             application_status_code,
             application_volume
      FROM mart_kpi_application_volume
      ORDER BY date_key, job_key, application_source_code
    `);

    res.json(result.rows);
  } catch (error) {
    console.error("Application-volume KPI query failed:", error.message);
    res.status(500).json({ error: "Unable to load application-volume KPI" });
  }
});

app.get("/api/kpis/hire-funnel", async (_req, res) => {
  try {
    const result = await pool.query(`
      SELECT date_key,
             job_key,
             applied_candidates,
             shortlisted_candidates,
             joined_candidates,
             applied_to_joined_percent,
             shortlisted_to_joined_percent
      FROM mart_kpi_hire_funnel_conversion
      ORDER BY date_key, job_key
    `);

    res.json(result.rows);
  } catch (error) {
    console.error("Hire-funnel KPI query failed:", error.message);
    res.status(500).json({ error: "Unable to load hire-funnel KPI" });
  }
});

app.get("/api/profile", async (req, res) => {
  const userId = requestedUserId(req);
  if (!userId) return res.json({ profile: null, authenticated: false });

  try {
    const result = await pool.query(`
      SELECT u.user_id,
             u.public_user_id,
             u.full_name,
             u.email,
             u.phone_number,
             cp.id AS candidate_profile_id,
             cp.preferred_name,
             cp.professional_headline,
             cp.professional_summary,
             cp.city_id
      FROM platform_user u
      LEFT JOIN candidate_profile cp ON cp.user_id = u.user_id AND cp.deleted_at IS NULL
      WHERE u.user_id = $1
        AND u.account_status = 'ACTIVE'
    `, [userId]);

    res.json({ profile: result.rows[0] || null, authenticated: Boolean(result.rows[0]) });
  } catch (error) {
    console.error("Profile query failed:", error.message);
    res.status(500).json({ error: "Unable to load profile" });
  }
});

app.patch("/api/profile", async (req, res) => {
  const userId = requestedUserId(req);
  if (!userId) return res.status(401).json({ error: "Authenticated user is required" });

  const fullName = typeof req.body?.full_name === "string" ? req.body.full_name.trim() : "";
  const preferredName = typeof req.body?.preferred_name === "string" ? req.body.preferred_name.trim() : "";
  const phoneNumber = typeof req.body?.phone_number === "string" ? req.body.phone_number.trim() : "";
  const headline = typeof req.body?.professional_headline === "string" ? req.body.professional_headline.trim() : "";
  const summary = typeof req.body?.professional_summary === "string" ? req.body.professional_summary.trim() : "";

  if (!fullName) return res.status(400).json({ error: "Full name is required" });
  if (fullName.length > 150 || preferredName.length > 150 || phoneNumber.length > 20 || headline.length > 250 || summary.length > 2000) {
    return res.status(400).json({ error: "One or more profile fields exceed their allowed length" });
  }

  const client = await pool.connect();
  try {
    await client.query("BEGIN");
    const userResult = await client.query(`
      UPDATE platform_user
      SET full_name = $1, phone_number = NULLIF($2, ''), updated_at = CURRENT_TIMESTAMP
      WHERE user_id = $3 AND account_status = 'ACTIVE'
      RETURNING user_id
    `, [fullName, phoneNumber, userId]);
    if (!userResult.rows[0]) {
      await client.query("ROLLBACK");
      return res.status(404).json({ error: "Active user profile not found" });
    }

    await client.query(`
      INSERT INTO candidate_profile(
        user_id, full_name, preferred_name, professional_headline, professional_summary, created_by, updated_by
      ) VALUES ($1, $2, NULLIF($3, ''), NULLIF($4, ''), NULLIF($5, ''), 'PROFILE_EDITOR', 'PROFILE_EDITOR')
      ON CONFLICT (user_id) WHERE deleted_at IS NULL
      DO UPDATE SET
        full_name = EXCLUDED.full_name,
        preferred_name = EXCLUDED.preferred_name,
        professional_headline = EXCLUDED.professional_headline,
        professional_summary = EXCLUDED.professional_summary,
        updated_by = 'PROFILE_EDITOR',
        updated_at = CURRENT_TIMESTAMP
    `, [userId, fullName, preferredName, headline, summary]);

    await client.query("COMMIT");
    const profileResult = await pool.query(`
      SELECT u.user_id, u.public_user_id, u.full_name, u.email, u.phone_number,
             cp.id AS candidate_profile_id, cp.preferred_name,
             cp.professional_headline, cp.professional_summary, cp.city_id
      FROM platform_user u
      LEFT JOIN candidate_profile cp ON cp.user_id = u.user_id AND cp.deleted_at IS NULL
      WHERE u.user_id = $1
    `, [userId]);
    res.json({ profile: profileResult.rows[0] });
  } catch (error) {
    await client.query("ROLLBACK");
    console.error("Profile update failed:", error.message);
    res.status(500).json({ error: "Unable to save profile" });
  } finally {
    client.release();
  }
});

app.get("/api/profile/resumes", async (req, res) => {
  const userId = requestedUserId(req);
  if (!userId) return res.status(401).json({ error: "Authenticated user is required" });
  try {
    const result = await pool.query(`
      SELECT r.id AS resume_id, r.resume_title, r.file_name, r.mime_type,
             r.file_size_bytes, r.is_default, r.created_at, r.uploaded_at
      FROM candidate_resume r
      JOIN candidate_profile cp ON cp.id=r.candidate_profile_id
      WHERE cp.user_id=$1 AND r.deleted_at IS NULL
      ORDER BY r.is_default DESC, r.created_at DESC
    `, [userId]);
    res.json({ resumes: result.rows });
  } catch (error) {
    console.error("Resume list query failed:", error.message);
    res.status(500).json({ error: "Unable to load resumes" });
  }
});

app.post("/api/profile/resumes", async (req, res) => {
  const userId = requestedUserId(req);
  if (!userId) return res.status(401).json({ error: "Authenticated user is required" });
  const resumeTitle = typeof req.body?.resume_title === 'string' ? req.body.resume_title.trim() : '';
  const fileName = typeof req.body?.file_name === 'string' ? req.body.file_name.trim() : '';
  const mimeType = typeof req.body?.mime_type === 'string' ? req.body.mime_type.toLowerCase().trim() : '';
  const contentBase64 = typeof req.body?.content_base64 === 'string' ? req.body.content_base64 : '';
  const allowedMimeTypes = ['application/pdf', 'application/msword', 'application/vnd.openxmlformats-officedocument.wordprocessingml.document'];
  if (!resumeTitle || resumeTitle.length > 200) return res.status(400).json({ error: "A resume title is required" });
  if (!fileName || fileName.length > 255) return res.status(400).json({ error: "A valid file name is required" });
  if (!allowedMimeTypes.includes(mimeType)) return res.status(400).json({ error: "Upload a PDF, DOC, or DOCX file" });
  if (!contentBase64 || contentBase64.length > 7340032) return res.status(400).json({ error: "Resume must be between 1 byte and 5 MB" });
  let fileContent;
  try { fileContent = Buffer.from(contentBase64, 'base64'); } catch (_error) { return res.status(400).json({ error: "Resume file is not valid base64" }); }
  if (!fileContent.length || fileContent.length > 5242880) return res.status(400).json({ error: "Resume must be between 1 byte and 5 MB" });

  const client = await pool.connect();
  try {
    await client.query("BEGIN");
    const profile = await client.query(`SELECT id FROM candidate_profile WHERE user_id=$1 AND deleted_at IS NULL`, [userId]);
    if (!profile.rows[0]) { await client.query("ROLLBACK"); return res.status(404).json({ error: "Candidate profile not found" }); }
    await client.query(`UPDATE candidate_resume SET is_default=false, updated_by='PROFILE_EDITOR', updated_at=CURRENT_TIMESTAMP WHERE candidate_profile_id=$1 AND deleted_at IS NULL`, [profile.rows[0].id]);
    const inserted = await client.query(`
      INSERT INTO candidate_resume(candidate_profile_id, resume_title, is_default, file_name, mime_type, file_size_bytes, file_content, uploaded_at, created_by, updated_by)
      VALUES ($1,$2,true,$3,$4,$5,$6,CURRENT_TIMESTAMP,'PROFILE_EDITOR','PROFILE_EDITOR')
      RETURNING id AS resume_id, resume_title, file_name, mime_type, file_size_bytes, is_default, uploaded_at
    `, [profile.rows[0].id, resumeTitle, fileName, mimeType, fileContent.length, fileContent]);
    await client.query(`INSERT INTO audit_log(user_id, action, entity_name, entity_id, action_details) VALUES ($1,'UPLOAD','candidate_resume',$2,$3)`, [userId, inserted.rows[0].resume_id, JSON.stringify({ file_name: fileName, mime_type: mimeType, file_size_bytes: fileContent.length })]);
    await client.query("COMMIT");
    res.status(201).json({ resume: inserted.rows[0] });
  } catch (error) {
    await client.query("ROLLBACK");
    console.error("Resume upload failed:", error.message);
    res.status(500).json({ error: "Unable to upload resume" });
  } finally { client.release(); }
});

app.get("/api/profile/resumes/:resumeId/download", async (req, res) => {
  const userId = requestedUserId(req);
  if (!userId) return res.status(401).json({ error: "Authenticated user is required" });
  try {
    const result = await pool.query(`
      SELECT r.file_name, r.mime_type, r.file_content
      FROM candidate_resume r JOIN candidate_profile cp ON cp.id=r.candidate_profile_id
      WHERE r.id=$1 AND cp.user_id=$2 AND r.deleted_at IS NULL
    `, [req.params.resumeId, userId]);
    if (!result.rows[0]) return res.status(404).json({ error: "Resume not found" });
    res.setHeader('Content-Type', result.rows[0].mime_type || 'application/octet-stream');
    res.setHeader('Content-Disposition', `attachment; filename="${String(result.rows[0].file_name).replace(/[^a-zA-Z0-9._-]/g, '_')}"`);
    res.send(result.rows[0].file_content);
  } catch (error) {
    console.error("Resume download failed:", error.message);
    res.status(500).json({ error: "Unable to download resume" });
  }
});

app.get("/api/applications", async (req, res) => {
  const userId = requestedUserId(req);
  if (!userId) return res.json([]);

  try {
    const result = await pool.query(`
      SELECT a.id AS application_id,
             j.id AS job_id,
             j.job_title,
             o.organisation_name,
             status.reference_code AS status,
             a.applied_at,
             source.reference_code AS source
      FROM job_application a
      JOIN candidate_profile cp ON cp.id = a.candidate_profile_id
      JOIN job_requirement j ON j.id = a.job_requirement_id
      JOIN organisation o ON o.organisation_id = j.organisation_id
      JOIN reference_code status ON status.id = a.application_status_code_id
      LEFT JOIN reference_code source ON source.id = a.source_code_id
      WHERE cp.user_id = $1
        AND a.deleted_at IS NULL
      ORDER BY a.applied_at DESC
    `, [userId]);

    res.json(result.rows);
  } catch (error) {
    console.error("Applications query failed:", error.message);
    res.status(500).json({ error: "Unable to load applications" });
  }
});

app.get("/api/jobs", async (req, res) => {
  const userId = requestedUserId(req);
  try {
    const result = await pool.query(`
      SELECT j.id AS job_id,
             j.job_title,
             j.job_description,
             j.salary_min_amount,
             j.salary_max_amount,
             j.salary_currency_code,
             j.application_close_at,
             j.published_at,
             o.organisation_id,
             o.organisation_name,
             work.reference_code AS work_type,
             COALESCE(saved.action_code = 'BOOKMARKED', false) AS is_saved,
             COALESCE(applied.has_applied, false) AS has_applied
      FROM job_requirement j
      JOIN organisation o ON o.organisation_id = j.organisation_id
      JOIN reference_code publish_status ON publish_status.id = j.publish_status_code_id
      LEFT JOIN reference_code work ON work.id = j.work_type_code_id
      LEFT JOIN candidate_profile viewer_profile ON viewer_profile.user_id = $1 AND viewer_profile.deleted_at IS NULL
      LEFT JOIN LATERAL (
        SELECT action.reference_code AS action_code
        FROM job_bookmark_history b
        JOIN reference_code action ON action.id = b.action_code_id
        WHERE b.organisation_id = o.organisation_id
          AND b.job_requirement_id = j.id
          AND b.candidate_profile_id = viewer_profile.id
        ORDER BY b.action_at DESC, b.id DESC
        LIMIT 1
      ) saved ON TRUE
      LEFT JOIN LATERAL (
        SELECT true AS has_applied
        FROM job_application a
        WHERE a.job_requirement_id = j.id
          AND a.candidate_profile_id = viewer_profile.id
          AND a.deleted_at IS NULL
        LIMIT 1
      ) applied ON TRUE
      WHERE j.deleted_at IS NULL
        AND o.organisation_status = 'ACTIVE'
        AND publish_status.reference_code = 'PUBLISHED'
      ORDER BY j.published_at DESC NULLS LAST, j.id DESC
    `, [userId]);

    res.json(result.rows);
  } catch (error) {
    console.error("Jobs query failed:", error.message);
    res.status(500).json({ error: "Unable to load jobs" });
  }
});

app.get("/api/jobs/:jobId", async (req, res) => {
  const userId = requestedUserId(req);
  try {
    const result = await pool.query(`
      SELECT j.id AS job_id, j.job_title, j.job_description,
             j.salary_min_amount, j.salary_max_amount, j.salary_currency_code,
             j.experience_min_years, j.experience_max_years, j.published_at,
             j.application_close_at, j.consultant_open,
             o.organisation_id, o.organisation_name,
             work.reference_code AS work_type,
             employment.reference_code AS employment_type,
             loc.location_text,
             COALESCE(saved.action_code = 'BOOKMARKED', false) AS is_saved,
             COALESCE(applied.has_applied, false) AS has_applied
      FROM job_requirement j
      JOIN organisation o ON o.organisation_id = j.organisation_id
      JOIN reference_code publish_status ON publish_status.id = j.publish_status_code_id
      LEFT JOIN reference_code work ON work.id = j.work_type_code_id
      LEFT JOIN reference_code employment ON employment.id = j.employment_type_code_id
      LEFT JOIN LATERAL (SELECT location_text FROM job_requirement_location WHERE job_requirement_id=j.id AND deleted_at IS NULL ORDER BY is_primary DESC, id LIMIT 1) loc ON TRUE
      LEFT JOIN candidate_profile viewer_profile ON viewer_profile.user_id = $1 AND viewer_profile.deleted_at IS NULL
      LEFT JOIN LATERAL (
        SELECT action.reference_code AS action_code FROM job_bookmark_history b JOIN reference_code action ON action.id=b.action_code_id
        WHERE b.organisation_id=o.organisation_id AND b.job_requirement_id=j.id AND b.candidate_profile_id=viewer_profile.id
        ORDER BY b.action_at DESC, b.id DESC LIMIT 1
      ) saved ON TRUE
      LEFT JOIN LATERAL (
        SELECT true AS has_applied FROM job_application a
        WHERE a.job_requirement_id=j.id AND a.candidate_profile_id=viewer_profile.id AND a.deleted_at IS NULL LIMIT 1
      ) applied ON TRUE
      WHERE j.id = $2 AND j.deleted_at IS NULL AND o.organisation_status='ACTIVE' AND publish_status.reference_code='PUBLISHED'
    `, [userId, req.params.jobId]);
    if (!result.rows[0]) return res.status(404).json({ error: "Published job not found" });
    res.json(result.rows[0]);
  } catch (error) {
    console.error("Job detail query failed:", error.message);
    res.status(500).json({ error: "Unable to load job details" });
  }
});

app.get("/api/job-catalog", async (req, res) => {
  const userId = requestedUserId(req);
  const search = typeof req.query.search === 'string' ? req.query.search.trim() : '';
  const limitValue = Number.parseInt(req.query.limit, 10);
  const offsetValue = Number.parseInt(req.query.offset, 10);
  const limit = Number.isInteger(limitValue) ? Math.min(Math.max(limitValue, 1), 50) : 24;
  const offset = Number.isInteger(offsetValue) ? Math.max(offsetValue, 0) : 0;
  try {
    const [countResult, rowsResult] = await Promise.all([
      pool.query(`
        SELECT count(*)::INTEGER AS total
        FROM job_requirement j JOIN organisation o ON o.organisation_id=j.organisation_id
        JOIN reference_code p ON p.id=j.publish_status_code_id
        WHERE j.deleted_at IS NULL AND o.organisation_status='ACTIVE' AND p.reference_code='PUBLISHED'
          AND ($1='' OR j.job_title ILIKE $2 OR j.job_description ILIKE $2 OR o.organisation_name ILIKE $2)
      `, [search, `%${search}%`]),
      pool.query(`
        SELECT j.id AS job_id, j.job_title, j.job_description, j.salary_min_amount, j.salary_max_amount,
               j.salary_currency_code, j.application_close_at, j.published_at, o.organisation_id,
               o.organisation_name, work.reference_code AS work_type,
               COALESCE(saved.action_code='BOOKMARKED', false) AS is_saved,
               COALESCE(applied.has_applied, false) AS has_applied
        FROM job_requirement j JOIN organisation o ON o.organisation_id=j.organisation_id
        JOIN reference_code p ON p.id=j.publish_status_code_id
        LEFT JOIN reference_code work ON work.id=j.work_type_code_id
        LEFT JOIN candidate_profile viewer_profile ON viewer_profile.user_id=$1 AND viewer_profile.deleted_at IS NULL
        LEFT JOIN LATERAL (SELECT action.reference_code AS action_code FROM job_bookmark_history b JOIN reference_code action ON action.id=b.action_code_id WHERE b.job_requirement_id=j.id AND b.candidate_profile_id=viewer_profile.id ORDER BY b.action_at DESC,b.id DESC LIMIT 1) saved ON TRUE
        LEFT JOIN LATERAL (SELECT true AS has_applied FROM job_application a WHERE a.job_requirement_id=j.id AND a.candidate_profile_id=viewer_profile.id AND a.deleted_at IS NULL LIMIT 1) applied ON TRUE
        WHERE j.deleted_at IS NULL AND o.organisation_status='ACTIVE' AND p.reference_code='PUBLISHED'
          AND ($2='' OR j.job_title ILIKE $3 OR j.job_description ILIKE $3 OR o.organisation_name ILIKE $3)
        ORDER BY j.published_at DESC NULLS LAST, j.id DESC LIMIT $4 OFFSET $5
      `, [userId, search, `%${search}%`, limit, offset]),
    ]);
    res.json({ jobs: rowsResult.rows, total: countResult.rows[0].total, limit, offset, search });
  } catch (error) {
    console.error("Job catalog query failed:", error.message);
    res.status(500).json({ error: "Unable to load job catalog" });
  }
});

app.post("/api/jobs/:jobId/applications", async (req, res) => {
  const userId = requestedUserId(req);
  if (!userId) return res.status(401).json({ error: "Authenticated candidate is required" });
  const coverLetter = typeof req.body?.cover_letter === 'string' ? req.body.cover_letter.trim() : '';
  if (coverLetter.length > 5000) return res.status(400).json({ error: "Cover letter is too long" });

  const client = await pool.connect();
  try {
    await client.query("BEGIN");
    const profile = await client.query(`SELECT id FROM candidate_profile WHERE user_id=$1 AND deleted_at IS NULL`, [userId]);
    if (!profile.rows[0]) { await client.query("ROLLBACK"); return res.status(400).json({ error: "Complete your profile before applying" }); }
    const job = await client.query(`
      SELECT j.id FROM job_requirement j JOIN organisation o ON o.organisation_id=j.organisation_id
      JOIN reference_code p ON p.id=j.publish_status_code_id
      WHERE j.id=$1 AND j.deleted_at IS NULL AND o.organisation_status='ACTIVE' AND p.reference_code='PUBLISHED'
        AND (j.application_close_at IS NULL OR j.application_close_at >= CURRENT_TIMESTAMP)
    `, [req.params.jobId]);
    if (!job.rows[0]) { await client.query("ROLLBACK"); return res.status(404).json({ error: "Job is not open for applications" }); }
    const existing = await client.query(`SELECT id FROM job_application WHERE job_requirement_id=$1 AND candidate_profile_id=$2 AND deleted_at IS NULL`, [req.params.jobId, profile.rows[0].id]);
    if (existing.rows[0]) { await client.query("ROLLBACK"); return res.status(409).json({ error: "You have already applied to this job" }); }
    const inserted = await client.query(`
      INSERT INTO job_application(job_requirement_id, candidate_profile_id, application_status_code_id, cover_letter, source_code_id, created_by, updated_by)
      VALUES ($1,
        $2,
        (SELECT r.id FROM reference_code r JOIN reference_category c ON c.id=r.reference_category_id WHERE c.category_code='APPLICATION_STATUS' AND r.reference_code='APPLIED'),
        NULLIF($3,''),
        (SELECT r.id FROM reference_code r JOIN reference_category c ON c.id=r.reference_category_id WHERE c.category_code='APPLICATION_SOURCE' AND r.reference_code='DIRECT'),
        'CANDIDATE_PORTAL', 'CANDIDATE_PORTAL')
      RETURNING id AS application_id, applied_at
    `, [req.params.jobId, profile.rows[0].id, coverLetter]);
    await client.query(`INSERT INTO audit_log(user_id, action, entity_name, entity_id, action_details) VALUES ($1,'CREATE','job_application',$2,$3)`, [userId, inserted.rows[0].application_id, JSON.stringify({ job_requirement_id: req.params.jobId })]);
    await client.query("COMMIT");
    res.status(201).json({ application: inserted.rows[0] });
  } catch (error) {
    await client.query("ROLLBACK");
    console.error("Job application creation failed:", error.message);
    res.status(500).json({ error: "Unable to submit application" });
  } finally { client.release(); }
});

app.post("/api/jobs/:jobId/save", async (req, res) => {
  const userId = requestedUserId(req);
  if (!userId) return res.status(401).json({ error: "Authenticated candidate is required" });
  const saved = req.body?.saved !== false;
  try {
    const result = await pool.query(`
      SELECT j.id AS job_requirement_id, j.organisation_id, cp.id AS candidate_profile_id
      FROM job_requirement j JOIN candidate_profile cp ON cp.user_id=$1 AND cp.deleted_at IS NULL
      WHERE j.id=$2 AND j.deleted_at IS NULL
    `, [userId, req.params.jobId]);
    if (!result.rows[0]) return res.status(404).json({ error: "Job or candidate profile not found" });
    await pool.query(`
      INSERT INTO job_bookmark_history(organisation_id, job_requirement_id, candidate_profile_id, actor_user_id, action_code_id, action_at, reason, created_by)
      VALUES ($1, $2, $3, $4,
        (SELECT r.id FROM reference_code r JOIN reference_category c ON c.id=r.reference_category_id WHERE c.category_code='BOOKMARK_ACTION' AND r.reference_code=$5),
        CURRENT_TIMESTAMP, 'Candidate job bookmark', 'CANDIDATE_PORTAL')
    `, [result.rows[0].organisation_id, result.rows[0].job_requirement_id, result.rows[0].candidate_profile_id, userId, saved ? 'BOOKMARKED' : 'REMOVED']);
    await pool.query(`INSERT INTO audit_log(user_id, action, entity_name, entity_id, action_details) VALUES ($1,$2,'job_bookmark_history',$3,$4)`, [userId, saved ? 'CREATE' : 'REMOVE', req.params.jobId, JSON.stringify({ job_requirement_id: req.params.jobId, saved })]);
    res.json({ saved });
  } catch (error) {
    console.error("Job bookmark update failed:", error.message);
    res.status(500).json({ error: "Unable to update saved job" });
  }
});

app.get("/api/imported-jobs", async (req, res) => {
  const requestedLimit = Number.parseInt(req.query.limit, 10);
  const limit = Number.isInteger(requestedLimit) ? Math.min(Math.max(requestedLimit, 1), 100) : 20;
  const search = typeof req.query.search === "string" ? req.query.search.trim() : "";

  try {
    const result = await pool.query(`
      SELECT import_id,
             source_job_id,
             job_title,
             role,
             company,
             location,
             country,
             salary_range,
             work_type,
             job_posting_date,
             job_portal,
             skills
      FROM job_description_import
      WHERE ($1 = '' OR job_title ILIKE $2 OR role ILIKE $2 OR company ILIKE $2 OR location ILIKE $2 OR skills ILIKE $2)
      ORDER BY job_posting_date DESC NULLS LAST, import_id
      LIMIT $3
    `, [search, `%${search}%`, limit]);

    res.json({ source: 'job_descriptions.csv', count: result.rows.length, jobs: result.rows });
  } catch (error) {
    console.error("Imported jobs query failed:", error.message);
    res.status(500).json({ error: "Unable to load imported jobs" });
  }
});

app.get("/api/companies", async (_req, res) => {
  try {
    const result = await pool.query(`
      SELECT organisation_id,
             public_organisation_id,
             organisation_name,
             organisation_type,
             organisation_status
      FROM organisation
      WHERE organisation_status = 'ACTIVE'
      ORDER BY organisation_name
    `);

    res.json(result.rows);
  } catch (error) {
    console.error("Companies query failed:", error.message);
    res.status(500).json({ error: "Unable to load companies" });
  }
});

app.get("/api/companies/catalog", async (req, res) => {
  const search = typeof req.query.search === 'string' ? req.query.search.trim() : '';
  const limitValue = Number.parseInt(req.query.limit, 10);
  const offsetValue = Number.parseInt(req.query.offset, 10);
  const limit = Number.isInteger(limitValue) ? Math.min(Math.max(limitValue, 1), 50) : 24;
  const offset = Number.isInteger(offsetValue) ? Math.max(offsetValue, 0) : 0;
  try {
    const [countResult, rowsResult] = await Promise.all([
      pool.query(`SELECT count(*)::INTEGER AS total FROM organisation o LEFT JOIN organisation_company_detail d ON d.organisation_id=o.organisation_id WHERE o.organisation_status='ACTIVE' AND ($1='' OR o.organisation_name ILIKE $2 OR d.industry ILIKE $2)`, [search, `%${search}%`]),
      pool.query(`
        SELECT o.organisation_id, o.public_organisation_id, o.organisation_name, o.organisation_type,
               o.organisation_status, d.industry, d.employee_count, d.website_url
        FROM organisation o LEFT JOIN organisation_company_detail d ON d.organisation_id=o.organisation_id
        WHERE o.organisation_status='ACTIVE' AND ($1='' OR o.organisation_name ILIKE $2 OR d.industry ILIKE $2)
        ORDER BY o.organisation_name LIMIT $3 OFFSET $4
      `, [search, `%${search}%`, limit, offset]),
    ]);
    res.json({ companies: rowsResult.rows, total: countResult.rows[0].total, limit, offset, search });
  } catch (error) {
    console.error("Company catalog query failed:", error.message);
    res.status(500).json({ error: "Unable to load company catalog" });
  }
});

app.get("/api/saved-jobs", async (req, res) => {
  const userId = requestedUserId(req);
  if (!userId) return res.json([]);

  try {
    const result = await pool.query(`
      SELECT DISTINCT ON (b.job_requirement_id, b.candidate_profile_id)
             b.id AS bookmark_id,
             b.job_requirement_id AS job_id,
             b.organisation_id,
             o.organisation_name,
             j.job_title,
             j.job_description,
             j.salary_min_amount,
             j.salary_max_amount,
             j.salary_currency_code,
             b.action_at,
             action.reference_code AS action_code
      FROM job_bookmark_history b
      JOIN candidate_profile cp ON cp.id = b.candidate_profile_id
      JOIN organisation o ON o.organisation_id = b.organisation_id
      JOIN job_requirement j ON j.id = b.job_requirement_id
      JOIN reference_code action ON action.id = b.action_code_id
      WHERE cp.user_id = $1 AND b.job_requirement_id IS NOT NULL
      ORDER BY b.job_requirement_id, b.candidate_profile_id, b.action_at DESC, b.id DESC
    `, [userId]);

    res.json(result.rows.filter((row) => row.action_code === 'BOOKMARKED'));
  } catch (error) {
    console.error("Saved jobs query failed:", error.message);
    res.status(500).json({ error: "Unable to load saved jobs" });
  }
});

app.get("/api/recruitment-insights", async (_req, res) => {
  try {
    const [summary, byLocation, byEducation, byPython] = await Promise.all([
      pool.query(`
        SELECT count(*)::INTEGER AS total_records,
               count(*) FILTER (WHERE recruitment_status = 'Y')::INTEGER AS accepted_records,
               count(*) FILTER (WHERE recruitment_status = 'N')::INTEGER AS rejected_records,
               ROUND(AVG(score), 2) AS average_score,
               ROUND(AVG(salary_10e4), 2) AS average_salary_10e4,
               ROUND(AVG(experience_years), 2) AS average_experience_years,
               count(talentra_user_id)::INTEGER AS linked_user_records,
               count(candidate_profile_id)::INTEGER AS linked_profile_records,
               count(organisation_id)::INTEGER AS linked_company_records,
               count(job_requirement_id)::INTEGER AS linked_job_records,
               ROUND(AVG(source_missing_field_count), 2) AS average_missing_source_fields
        FROM recruitment_decision_tree_import
      `),
      pool.query(`
        SELECT location,
               count(*)::INTEGER AS total_records,
               count(*) FILTER (WHERE recruitment_status = 'Y')::INTEGER AS accepted_records
        FROM recruitment_decision_tree_import
        GROUP BY location
        ORDER BY location
      `),
      pool.query(`
        SELECT COALESCE(education, 'Unknown') AS education,
               count(*)::INTEGER AS total_records,
               count(*) FILTER (WHERE recruitment_status = 'Y')::INTEGER AS accepted_records
        FROM recruitment_decision_tree_import
        GROUP BY COALESCE(education, 'Unknown')
        ORDER BY education
      `),
      pool.query(`
        SELECT COALESCE(python_exp, 'Unknown') AS python_exp,
               count(*)::INTEGER AS total_records,
               count(*) FILTER (WHERE recruitment_status = 'Y')::INTEGER AS accepted_records
        FROM recruitment_decision_tree_import
        GROUP BY COALESCE(python_exp, 'Unknown')
        ORDER BY python_exp
      `),
    ]);

    res.json({
      source: 'recruitment_decision_tree.csv',
      summary: summary.rows[0],
      byLocation: byLocation.rows,
      byEducation: byEducation.rows,
      byPythonExperience: byPython.rows,
    });
  } catch (error) {
    console.error("Recruitment insights query failed:", error.message);
    res.status(500).json({ error: "Unable to load recruitment insights" });
  }
});

app.get("/api/admin/import-review", async (req, res) => {
  try {
    if (!await requireAdmin(req, res)) return;

    const type = req.query.type === 'jobs' ? 'jobs' : 'companies';
    const requestedLimit = Number.parseInt(req.query.limit, 10);
    const requestedOffset = Number.parseInt(req.query.offset, 10);
    const limit = Number.isInteger(requestedLimit) ? Math.min(Math.max(requestedLimit, 1), 100) : 25;
    const offset = Number.isInteger(requestedOffset) ? Math.max(requestedOffset, 0) : 0;
    const search = typeof req.query.search === 'string' ? req.query.search.trim() : '';

    if (type === 'companies') {
      const result = await pool.query(`
        SELECT m.source_company_id,
               o.organisation_id,
               o.organisation_name,
               o.organisation_status,
               d.website_url,
               d.industry,
               d.employee_count,
               l.city,
               l.state,
               l.country,
               count(*) OVER()::INTEGER AS total_count
        FROM ext_company_map m
        JOIN organisation o ON o.organisation_id = m.organisation_id
        LEFT JOIN organisation_company_detail d ON d.organisation_id = o.organisation_id
        LEFT JOIN LATERAL (
          SELECT city, state, country
          FROM organisation_location
          WHERE organisation_id = o.organisation_id
          ORDER BY is_head_office DESC, location_id
          LIMIT 1
        ) l ON TRUE
        WHERE o.organisation_status = 'PENDING'
          AND ($1 = '' OR o.organisation_name ILIKE $2 OR d.industry ILIKE $2 OR l.city ILIKE $2)
        ORDER BY o.organisation_name, o.organisation_id
        LIMIT $3 OFFSET $4
      `, [search, `%${search}%`, limit, offset]);
      return res.json({ type, total: result.rows[0]?.total_count || 0, items: result.rows });
    }

    const [countResult, result] = await Promise.all([
      pool.query(`
        SELECT count(*)::INTEGER AS total_count
        FROM ext_job_map m
        JOIN job_requirement j ON j.id = m.job_requirement_id
        JOIN organisation o ON o.organisation_id = j.organisation_id
        JOIN reference_code status ON status.id = j.publish_status_code_id
        WHERE j.created_by = 'EXTERNAL_JOB_IMPORT'
          AND status.reference_code = 'DRAFT'
          AND ($1 = '' OR j.job_title ILIKE $2 OR o.organisation_name ILIKE $2 OR EXISTS (
            SELECT 1 FROM job_requirement_location jl
            WHERE jl.job_requirement_id = j.id
              AND jl.deleted_at IS NULL
              AND jl.location_text ILIKE $2
          ))
      `, [search, `%${search}%`]),
      pool.query(`
      SELECT m.source_job_id,
             j.id AS job_requirement_id,
             j.job_title,
             o.organisation_id,
             o.organisation_name,
             j.salary_min_amount,
             j.salary_max_amount,
             j.salary_currency_code,
             j.created_at,
             l.location_text
      FROM ext_job_map m
      JOIN job_requirement j ON j.id = m.job_requirement_id
      JOIN organisation o ON o.organisation_id = j.organisation_id
      LEFT JOIN LATERAL (
        SELECT location_text
        FROM job_requirement_location
        WHERE job_requirement_id = j.id AND deleted_at IS NULL
        ORDER BY is_primary DESC, id
        LIMIT 1
      ) l ON TRUE
      JOIN reference_code status ON status.id = j.publish_status_code_id
      WHERE j.created_by = 'EXTERNAL_JOB_IMPORT'
        AND status.reference_code = 'DRAFT'
        AND ($1 = '' OR j.job_title ILIKE $2 OR o.organisation_name ILIKE $2 OR l.location_text ILIKE $2)
      ORDER BY j.created_at DESC, j.id DESC
      LIMIT $3 OFFSET $4
    `, [search, `%${search}%`, limit, offset]),
    ]);
    return res.json({ type, total: countResult.rows[0]?.total_count || 0, items: result.rows });
  } catch (error) {
    console.error("Import review query failed:", error.message);
    res.status(500).json({ error: "Unable to load import review items" });
  }
});

app.get("/api/admin/overview", async (req, res) => {
  try {
    if (!await requireAdmin(req, res)) return;
    const [counts, recentApplications] = await Promise.all([
      pool.query(`
        SELECT
          (SELECT count(*) FROM platform_user WHERE account_status='ACTIVE')::INTEGER AS active_users,
          (SELECT count(*) FROM organisation WHERE organisation_status='PENDING')::INTEGER AS pending_companies,
          (SELECT count(*) FROM organisation WHERE organisation_status='ACTIVE')::INTEGER AS active_companies,
          (SELECT count(*) FROM job_requirement j JOIN reference_code r ON r.id=j.publish_status_code_id WHERE r.reference_code='DRAFT' AND j.created_by='EXTERNAL_JOB_IMPORT')::INTEGER AS draft_import_jobs,
          (SELECT count(*) FROM job_requirement j JOIN reference_code r ON r.id=j.publish_status_code_id WHERE r.reference_code='PUBLISHED')::INTEGER AS published_jobs,
          (SELECT count(*) FROM job_application WHERE deleted_at IS NULL)::INTEGER AS applications,
          (SELECT count(*) FROM job_bookmark_history WHERE action_at >= CURRENT_DATE)::INTEGER AS today_job_actions
      `),
      pool.query(`
        SELECT a.id AS application_id, j.job_title, o.organisation_name,
               u.full_name AS candidate_name, s.reference_code AS status, a.applied_at
        FROM job_application a
        JOIN candidate_profile cp ON cp.id=a.candidate_profile_id
        JOIN platform_user u ON u.user_id=cp.user_id
        JOIN job_requirement j ON j.id=a.job_requirement_id
        JOIN organisation o ON o.organisation_id=j.organisation_id
        JOIN reference_code s ON s.id=a.application_status_code_id
        WHERE a.deleted_at IS NULL
        ORDER BY a.applied_at DESC LIMIT 8
      `),
    ]);
    res.json({ summary: counts.rows[0], recent_applications: recentApplications.rows });
  } catch (error) {
    console.error("Admin overview query failed:", error.message);
    res.status(500).json({ error: "Unable to load admin overview" });
  }
});

app.post("/api/admin/import-review/bulk", async (req, res) => {
  const adminUserId = await requireAdmin(req, res);
  if (!adminUserId) return;
  const type = req.body?.type === 'jobs' ? 'jobs' : 'companies';
  const action = req.body?.action;
  const limitValue = Number.parseInt(req.body?.limit, 10);
  const limit = Number.isInteger(limitValue) ? Math.min(Math.max(limitValue, 1), 5000) : 1000;
  const allowed = type === 'companies' ? ['approve', 'reject'] : ['approve', 'reject'];
  if (!allowed.includes(action)) return res.status(400).json({ error: "Action must be approve or reject" });
  try {
    if (type === 'companies') {
      const status = action === 'approve' ? 'ACTIVE' : 'INACTIVE';
      const result = await pool.query(`
        WITH batch AS (
          SELECT o.organisation_id FROM organisation o JOIN ext_company_map m ON m.organisation_id=o.organisation_id
          WHERE o.organisation_status='PENDING' ORDER BY o.organisation_id LIMIT $2
        )
        UPDATE organisation o SET organisation_status=$1, updated_at=CURRENT_TIMESTAMP
        FROM batch WHERE o.organisation_id=batch.organisation_id
        RETURNING o.organisation_id
      `, [status, limit]);
      res.json({ type, action, changed: result.rowCount, requested: limit, reviewed_by: adminUserId });
      return;
    }
    const status = action === 'approve' ? 'PUBLISHED' : 'CANCELLED';
    const result = await pool.query(`
      WITH batch AS (
        SELECT j.id FROM job_requirement j JOIN ext_job_map m ON m.job_requirement_id=j.id
        JOIN organisation o ON o.organisation_id=j.organisation_id
        JOIN reference_code p ON p.id=j.publish_status_code_id
        WHERE j.created_by='EXTERNAL_JOB_IMPORT' AND p.reference_code='DRAFT'
          AND (($1='PUBLISHED' AND o.organisation_status='ACTIVE') OR $1='CANCELLED')
        ORDER BY j.id LIMIT $2
      )
      UPDATE job_requirement j SET publish_status_code_id=(SELECT r.id FROM reference_code r JOIN reference_category c ON c.id=r.reference_category_id WHERE c.category_code='JOB_PUBLISH_STATUS' AND r.reference_code=$1), published_at=CASE WHEN $1='PUBLISHED' THEN COALESCE(j.published_at,CURRENT_TIMESTAMP) ELSE NULL END, updated_by='IMPORT_REVIEW', updated_at=CURRENT_TIMESTAMP
      FROM batch WHERE j.id=batch.id RETURNING j.id
    `, [status, limit]);
    res.json({ type, action, changed: result.rowCount, requested: limit, reviewed_by: adminUserId });
  } catch (error) {
    console.error("Bulk import review failed:", error.message);
    res.status(500).json({ error: "Unable to process bulk import review" });
  }
});

app.get("/api/admin/jobs", async (req, res) => {
  try {
    if (!await requireAdmin(req, res)) return;
    const status = typeof req.query.status === 'string' ? req.query.status.toUpperCase() : 'ALL';
    const result = await pool.query(`
      SELECT j.id AS job_id, j.job_title, o.organisation_name,
             p.reference_code AS publish_status, j.created_at,
             count(a.id)::INTEGER AS application_count
      FROM job_requirement j
      JOIN organisation o ON o.organisation_id=j.organisation_id
      JOIN reference_code p ON p.id=j.publish_status_code_id
      LEFT JOIN job_application a ON a.job_requirement_id=j.id AND a.deleted_at IS NULL
      WHERE j.deleted_at IS NULL AND ($1='ALL' OR p.reference_code=$1)
      GROUP BY j.id, j.job_title, o.organisation_name, p.reference_code, j.created_at
      ORDER BY j.created_at DESC, j.id DESC LIMIT 100
    `, [status]);
    res.json(result.rows);
  } catch (error) {
    console.error("Admin jobs query failed:", error.message);
    res.status(500).json({ error: "Unable to load admin jobs" });
  }
});

app.patch("/api/admin/import-review/companies/:organisationId", async (req, res) => {
  const adminUserId = await requireAdmin(req, res);
  if (!adminUserId) return;
  const action = req.body?.action;
  const nextStatus = action === 'approve' ? 'ACTIVE' : action === 'reject' ? 'INACTIVE' : null;
  if (!nextStatus) return res.status(400).json({ error: "Action must be approve or reject" });

  try {
    const result = await pool.query(`
      UPDATE organisation o
      SET organisation_status = $1, updated_at = CURRENT_TIMESTAMP
      FROM ext_company_map m
      WHERE o.organisation_id = $2
        AND m.organisation_id = o.organisation_id
        AND o.organisation_status = 'PENDING'
      RETURNING o.organisation_id, o.organisation_name, o.organisation_status
    `, [nextStatus, req.params.organisationId]);
    if (!result.rows[0]) return res.status(409).json({ error: "Company is no longer pending or was not imported" });
    res.json({ item: result.rows[0], reviewed_by: adminUserId });
  } catch (error) {
    console.error("Company import review update failed:", error.message);
    res.status(500).json({ error: "Unable to update company review status" });
  }
});

app.patch("/api/admin/import-review/jobs/:jobId", async (req, res) => {
  const adminUserId = await requireAdmin(req, res);
  if (!adminUserId) return;
  const action = req.body?.action;
  const statusCode = action === 'approve' ? 'PUBLISHED' : action === 'reject' ? 'CANCELLED' : null;
  if (!statusCode) return res.status(400).json({ error: "Action must be approve or reject" });

  try {
    const result = await pool.query(`
      UPDATE job_requirement j
      SET publish_status_code_id = (
            SELECT r.id
            FROM reference_code r
            JOIN reference_category c ON c.id = r.reference_category_id
            WHERE c.category_code = 'JOB_PUBLISH_STATUS'
              AND r.reference_code = $1
          ),
          published_at = CASE WHEN $1 = 'PUBLISHED' THEN COALESCE(j.published_at, CURRENT_TIMESTAMP) ELSE NULL END,
          updated_by = 'IMPORT_REVIEW',
          updated_at = CURRENT_TIMESTAMP
      FROM ext_job_map m
      WHERE j.id = $2
        AND m.job_requirement_id = j.id
        AND j.created_by = 'EXTERNAL_JOB_IMPORT'
        AND j.publish_status_code_id = (
          SELECT r.id
          FROM reference_code r
          JOIN reference_category c ON c.id = r.reference_category_id
          WHERE c.category_code = 'JOB_PUBLISH_STATUS'
            AND r.reference_code = 'DRAFT'
        )
      RETURNING j.id AS job_requirement_id, j.job_title, $1 AS review_status
    `, [statusCode, req.params.jobId]);
    if (!result.rows[0]) return res.status(409).json({ error: "Job is no longer a draft or was not imported" });
    res.json({ item: result.rows[0], reviewed_by: adminUserId });
  } catch (error) {
    console.error("Job import review update failed:", error.message);
    res.status(500).json({ error: "Unable to update job review status" });
  }
});

app.use((_req, res) => {
  res.status(404).json({ error: "Endpoint not found" });
});

const server = app.listen(port, () => {
  console.log(`Talentra API listening on http://localhost:${port}`);
});

async function shutdown(signal) {
  console.log(`${signal} received; shutting down`);
  server.close(async () => {
    await pool.end();
    process.exit(0);
  });
}

process.on("SIGINT", () => shutdown("SIGINT"));
process.on("SIGTERM", () => shutdown("SIGTERM"));
