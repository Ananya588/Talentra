import { useEffect, useMemo, useState } from 'react'
import './App.css'

const apiBaseUrl = import.meta.env.VITE_API_BASE_URL || 'http://localhost:3000/api'
const adminUserId = import.meta.env.VITE_ADMIN_USER_ID || '629'

function App() {
  const [activePage, setActivePage] = useState(
    () => window.location.hash.replace('#', '') || 'overview',
  )
  const [funnelRows, setFunnelRows] = useState([])
  const [userApplications, setUserApplications] = useState([])
  const [jobs, setJobs] = useState([])
  const [importedJobs, setImportedJobs] = useState([])
  const [companies, setCompanies] = useState([])
  const [savedJobs, setSavedJobs] = useState([])
  const [profile, setProfile] = useState(null)
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState('')

  useEffect(() => {
    let cancelled = false

    async function loadDashboardData() {
      try {
        const responses = await Promise.all([
          fetch(`${apiBaseUrl}/kpis/hire-funnel`),
          fetch(`${apiBaseUrl}/profile`),
          fetch(`${apiBaseUrl}/applications`),
          fetch(`${apiBaseUrl}/job-catalog?limit=24`),
          fetch(`${apiBaseUrl}/imported-jobs?limit=20`),
          fetch(`${apiBaseUrl}/companies/catalog?limit=24`),
          fetch(`${apiBaseUrl}/saved-jobs`),
        ])

        if (responses.some((response) => !response.ok)) {
          throw new Error('Unable to load dashboard data.')
        }

        const [funnels, profileData, personalApplications, jobCatalog, importedJobData, companyCatalog, savedJobRows] =
          await Promise.all(responses.map((response) => response.json()))

        if (!cancelled) {
          setFunnelRows(funnels)
          setProfile(profileData.profile)
          setUserApplications(personalApplications)
          setJobs(jobCatalog.jobs || [])
          setImportedJobs(importedJobData.jobs || [])
          setCompanies(companyCatalog.companies || [])
          setSavedJobs(savedJobRows)
        }
      } catch (requestError) {
        if (!cancelled) setError(requestError.message)
      } finally {
        if (!cancelled) setLoading(false)
      }
    }

    loadDashboardData()
    return () => {
      cancelled = true
    }
  }, [])

  useEffect(() => {
    const handleHashChange = () => {
      setActivePage(window.location.hash.replace('#', '') || 'overview')
    }

    window.addEventListener('hashchange', handleHashChange)
    return () => window.removeEventListener('hashchange', handleHashChange)
  }, [])

  const totalApplications = useMemo(() => userApplications.length, [userApplications])
  const latestFunnel = funnelRows[0]

  function navigate(page) {
    window.history.pushState({}, '', `#${page}`)
    setActivePage(page)
    window.scrollTo({ top: 0, behavior: 'instant' })
  }

  if (activePage === 'admin') {
    return <AdminShell onNavigate={navigate} />
  }

  return (
    <div className="app-shell">
      <Sidebar activePage={activePage} onNavigate={navigate} />

      <main className="dashboard-main" id="overview">
        <header className="topbar">
          <div className="mobile-brand">
            <span className="brand-mark">T</span>
            talentra
          </div>
          <div className="top-actions">
            <button className="icon-button" aria-label="Notifications" type="button" onClick={() => window.alert('You have no new notifications.') }>
              ♧
            </button>
            <div className="avatar small">TU</div>
          </div>
        </header>

        <div className="page-content">
          {['applications', 'profile', 'jobs', 'companies', 'saved'].includes(activePage) && (
            <PageHeader page={activePage} onBack={() => navigate('overview')} />
          )}

          {activePage === 'overview' && (
            <Overview
              error={error}
              loading={loading}
              totalApplications={totalApplications}
              latestFunnel={latestFunnel}
              userApplications={userApplications}
              jobs={jobs}
              importedJobs={importedJobs}
              onNavigate={navigate}
            />
          )}

          {activePage === 'applications' && <ApplicationsPage applications={userApplications} onNavigate={navigate} />}

          {activePage === 'profile' && <ProfilePage profile={profile} onSaved={setProfile} />}

          {activePage === 'jobs' && <JobsPage jobs={jobs} importedJobs={importedJobs} onNavigate={navigate} />}

          {activePage === 'companies' && <CompaniesPage key={companies.length} companies={companies} onNavigate={navigate} />}

          {activePage === 'saved' && <SavedJobsPage savedJobs={savedJobs} onFindJobs={() => navigate('jobs')} />}

          {activePage.startsWith('job/') && <JobDetailsPage jobId={activePage.split('/')[1]} onBack={() => navigate('jobs')} />}

        </div>
      </main>
    </div>
  )
}

function Sidebar({ activePage, onNavigate }) {
  return (
    <aside className="sidebar">
      <div className="brand">
        <span className="brand-mark">T</span>
        <span>talentra</span>
      </div>

      <div className="user-mini">
        <div className="avatar">TU</div>
        <div>
          <strong>Talentra User</strong>
          <small>Candidate account</small>
        </div>
      </div>

      <nav className="nav" aria-label="Main navigation">
        <NavItem active={activePage === 'overview'} onClick={() => onNavigate('overview')} icon="⌂" label="Overview" />
        <NavItem active={activePage === 'jobs'} onClick={() => onNavigate('jobs')} icon="⌕" label="Find jobs" />
        <NavItem active={activePage === 'applications'} onClick={() => onNavigate('applications')} icon="▣" label="My applications" />
        <NavItem active={activePage === 'saved'} onClick={() => onNavigate('saved')} icon="♡" label="Saved jobs" />
        <NavItem active={activePage === 'profile'} onClick={() => onNavigate('profile')} icon="◎" label="My profile" />
        <NavItem active={activePage === 'companies'} onClick={() => onNavigate('companies')} icon="▤" label="Companies" />
      </nav>

      <div className="sidebar-footer">
        <a href="mailto:support@talentra.test">Help center</a>
        <a href="#profile">Settings</a>
      </div>
    </aside>
  )
}

function AdminShell({ onNavigate }) {
  const [adminPage, setAdminPage] = useState('overview')
  return (
    <div className="app-shell admin-shell">
      <aside className="sidebar admin-sidebar">
        <div className="brand"><span className="brand-mark">T</span><span>talentra</span></div>
        <div className="user-mini"><div className="avatar">AD</div><div><strong>Talentra Admin</strong><small>Administrator workspace</small></div></div>
        <nav className="nav" aria-label="Admin navigation"><NavItem active={adminPage === 'overview'} icon="⌂" label="Operations overview" onClick={() => setAdminPage('overview')} /><NavItem active={adminPage === 'review'} icon="✓" label="Import review" onClick={() => setAdminPage('review')} /><NavItem active={adminPage === 'jobs'} icon="▣" label="Jobs & applications" onClick={() => setAdminPage('jobs')} /></nav>
        <div className="sidebar-footer"><button className="admin-back-link" type="button" onClick={() => onNavigate('overview')}>← Candidate interface</button></div>
      </aside>
      <main className="dashboard-main">
        <header className="topbar"><div className="mobile-brand"><span className="brand-mark">T</span>talentra admin</div><div className="top-actions"><span className="admin-top-label">ADMIN WORKSPACE</span><div className="avatar small">AD</div></div></header>
        <div className="page-content">{adminPage === 'overview' && <AdminOverviewPage onOpenReview={() => setAdminPage('review')} onOpenJobs={() => setAdminPage('jobs')} />}{adminPage === 'review' && <><PageHeader page="import-review" onBack={() => setAdminPage('overview')} /><ImportReviewPage /></>}{adminPage === 'jobs' && <AdminJobsPage />}</div>
      </main>
    </div>
  )
}

function AdminOverviewPage({ onOpenReview, onOpenJobs }) {
  const [data, setData] = useState(null)
  const [error, setError] = useState('')
  useEffect(() => {
    fetch(`${apiBaseUrl}/admin/overview`, { headers: { 'x-user-id': adminUserId } }).then(async (response) => { const result = await response.json(); if (!response.ok) throw new Error(result.error || 'Unable to load operations overview.'); return result }).then(setData).catch((requestError) => setError(requestError.message))
  }, [])
  return <><div className="page-header"><div><p className="eyebrow">ADMIN OPERATIONS</p><h1>Platform overview</h1><p className="muted">Monitor Talentra activity, review imports, and follow the hiring pipeline.</p></div><span className="review-safety">Live operational data</span></div>{error && <div className="error-banner">{error}</div>}<section className="admin-stat-grid">{[['Active users','active_users'],['Pending companies','pending_companies'],['Draft imports','draft_import_jobs'],['Published jobs','published_jobs'],['Applications','applications'],['Today’s job actions','today_job_actions']].map(([label,key]) => <StatCard key={key} label={label} value={data?.summary?.[key] ?? '—'} note="Current database count" />)}</section><section className="dashboard-grid admin-dashboard-grid"><article className="card"><div className="card-heading"><div><p className="eyebrow">REVIEW QUEUES</p><h2>Next actions</h2></div></div><div className="admin-action-list"><button type="button" onClick={onOpenReview}><span>✓</span><div><strong>Review imported companies and jobs</strong><small>{data?.summary?.pending_companies ?? '—'} companies and {data?.summary?.draft_import_jobs ?? '—'} jobs waiting</small></div><b>→</b></button><button type="button" onClick={onOpenJobs}><span>▣</span><div><strong>Inspect applications and job activity</strong><small>Review published jobs and candidate submissions</small></div><b>→</b></button></div></article><article className="card"><div className="card-heading"><div><p className="eyebrow">RECENT ACTIVITY</p><h2>Latest applications</h2></div></div>{data?.recent_applications?.length ? <div className="activity-list">{data.recent_applications.slice(0,5).map((row) => <UserApplicationRow key={row.application_id} row={{ ...row, organisation_name: `${row.organisation_name} · ${row.candidate_name}` }} />)}</div> : <p className="muted">No applications have been submitted yet.</p>}</article></section></>
}

function AdminJobsPage() {
  const [status, setStatus] = useState('ALL')
  const [rows, setRows] = useState([])
  const [error, setError] = useState('')
  useEffect(() => { fetch(`${apiBaseUrl}/admin/jobs?status=${status}`, { headers: { 'x-user-id': adminUserId } }).then(async (response) => { const data = await response.json(); if (!response.ok) throw new Error(data.error || 'Unable to load jobs.'); return data }).then(setRows).catch((requestError) => setError(requestError.message)) }, [status])
  return <section className="detail-section page-section"><div className="section-title"><div><p className="eyebrow">ADMIN OPERATIONS</p><h2>Jobs & applications</h2><p className="muted">See job lifecycle status and application volume across the platform.</p></div><select className="status-select" value={status} onChange={(event) => setStatus(event.target.value)}><option value="ALL">All statuses</option><option value="DRAFT">Draft</option><option value="PUBLISHED">Published</option><option value="CLOSED">Closed</option><option value="CANCELLED">Cancelled</option></select></div>{error && <div className="error-banner">{error}</div>}<div className="admin-job-table"><div className="admin-job-head"><span>JOB</span><span>ORGANISATION</span><span>STATUS</span><span>APPLICATIONS</span></div>{rows.map((row) => <div className="admin-job-row" key={row.job_id}><strong>{row.job_title}</strong><span>{row.organisation_name}</span><span className="review-status">{row.publish_status}</span><b>{row.application_count}</b></div>)}</div></section>
}

function Overview({ error, loading, totalApplications, latestFunnel, userApplications, jobs, importedJobs, onNavigate }) {
  const recommendedJobs = (jobs.length ? jobs : importedJobs).slice(0, 3)
  return (
    <>
      <section className="welcome-row">
        <div>
          <p className="eyebrow">CANDIDATE DASHBOARD</p>
          <h1>Welcome back</h1>
          <p className="muted">Manage your profile, discover opportunities and track your applications.</p>
        </div>
        <button className="primary-button" type="button" onClick={() => onNavigate('profile')}>
          Complete profile <span>→</span>
        </button>
      </section>

      {error && <div className="error-banner">{error} Make sure the Talentra API is running on port 3000.</div>}

      <section className="profile-banner" id="profile">
        <div className="profile-copy">
          <div className="profile-icon">◎</div>
          <div>
            <p className="eyebrow">YOUR PROFILE</p>
            <h2>Build a stronger profile</h2>
            <p className="muted">Add your experience, skills and resume to improve your job matches.</p>
          </div>
        </div>
        <div className="profile-progress">
          <strong>Profile setup</strong>
          <div className="progress-track"><div className="progress-bar" /></div>
          <span>Getting started</span>
        </div>
      </section>

      <section className="stats-grid" aria-label="Account summary">
        <StatCard label="Applications" value={loading ? '—' : totalApplications} note="Your submitted applications" />
        <StatCard label="Saved jobs" value="0" note="No saved jobs yet" />
        <StatCard label="Profile views" value="0" note="Complete your profile to get noticed" />
        <StatCard label="Funnel conversion" value={loading || !latestFunnel ? '—' : `${latestFunnel.shortlisted_to_joined_percent}%`} note="Shortlisted to joined" />
      </section>

      <section className="dashboard-grid">
        <article className="card" id="applications">
          <div className="card-heading">
            <div><p className="eyebrow">APPLICATIONS</p><h2>Recent activity</h2></div>
            <button className="text-link" type="button" onClick={() => onNavigate('applications')}>View all</button>
          </div>
          {userApplications.length ? (
            <div className="activity-list">
              {userApplications.slice(0, 3).map((row) => <UserApplicationRow key={row.application_id} row={row} />)}
            </div>
          ) : (
            <EmptyState title="No applications yet" text="Your submitted applications will appear here." action="Find a job" onAction={() => onNavigate('jobs')} />
          )}
        </article>

        <article className="card" id="jobs">
          <div className="card-heading">
            <div><p className="eyebrow">DISCOVER</p><h2>Recommended for you</h2></div>
            <button className="text-link" type="button" onClick={() => onNavigate('jobs')}>Browse jobs</button>
          </div>
          {recommendedJobs.length ? <div className="recommendation-list">{recommendedJobs.map((job) => <JobCard key={job.job_id || job.import_id} job={job} imported={!jobs.length} />)}</div> : <EmptyState title="Your recommendations are waiting" text="Complete your profile so Talentra can find better opportunities for you." action="Complete profile" onAction={() => onNavigate('profile')} />}
        </article>
      </section>

      <section className="card funnel-card">
        <div className="card-heading">
          <div><p className="eyebrow">TALENTRA INSIGHTS</p><h2>Hiring funnel overview</h2></div>
          <span className="live-pill"><span /> Live data</span>
        </div>
        {latestFunnel ? (
          <div className="funnel-row">
            <FunnelStep label="Applied" value={latestFunnel.applied_candidates} max={latestFunnel.applied_candidates} />
            <FunnelStep label="Shortlisted" value={latestFunnel.shortlisted_candidates} max={latestFunnel.applied_candidates} />
            <FunnelStep label="Joined" value={latestFunnel.joined_candidates} max={latestFunnel.applied_candidates} />
          </div>
        ) : <p className="muted">No funnel data is available yet.</p>}
      </section>
    </>
  )
}

function ApplicationsPage({ applications, onNavigate }) {
  const [filtered, setFiltered] = useState(false)
  const visibleApplications = filtered ? applications.filter((application) => ['SUBMITTED', 'IN_REVIEW', 'SHORTLISTED'].includes(application.status)) : applications
  return (
    <section className="detail-section page-section" id="applications-section">
      <div className="section-title">
        <div><p className="eyebrow">MY APPLICATIONS</p><h2>Track your applications</h2><p className="muted">Follow every opportunity from submission to outcome.</p></div>
        <button className="secondary-button" type="button" onClick={() => setFiltered((value) => !value)}>{filtered ? 'Show all applications' : 'Filter active applications'}</button>
      </div>
      <div className="application-table">
        <div className="application-table-head"><span>POSITION</span><span>COMPANY</span><span>STATUS</span><span>UPDATED</span></div>
        {visibleApplications.length ? visibleApplications.map((row) => <UserApplicationRow key={row.application_id} row={row} />) : <div className="empty-row"><div className="empty-icon">▣</div><div><strong>{filtered ? 'No active applications' : 'No personal applications yet'}</strong><p>{filtered ? 'Try showing all applications or find another job.' : 'Your submitted applications will appear here once your account is connected.'}</p></div><button className="secondary-button" type="button" onClick={() => onNavigate('jobs')}>Find jobs</button></div>}
      </div>
    </section>
  )
}

function ProfilePage({ profile, onSaved }) {
  const [editing, setEditing] = useState(false)
  const [saving, setSaving] = useState(false)
  const [saveError, setSaveError] = useState('')
  const [resumes, setResumes] = useState([])
  const [resumeFile, setResumeFile] = useState(null)
  const [resumeTitle, setResumeTitle] = useState('My resume')
  const [resumeError, setResumeError] = useState('')
  const [uploadingResume, setUploadingResume] = useState(false)
  const [form, setForm] = useState({
    full_name: profile?.full_name || '',
    preferred_name: profile?.preferred_name || '',
    phone_number: profile?.phone_number || '',
    professional_headline: profile?.professional_headline || '',
    professional_summary: profile?.professional_summary || '',
  })

  useEffect(() => {
    fetch(`${apiBaseUrl}/profile/resumes`).then(async (response) => { const data = await response.json(); if (!response.ok) throw new Error(data.error || 'Unable to load resumes.'); return data }).then((data) => setResumes(data.resumes || [])).catch((requestError) => setResumeError(requestError.message))
  }, [profile?.user_id])

  function updateField(event) {
    setForm((current) => ({ ...current, [event.target.name]: event.target.value }))
  }

  async function saveProfile(event) {
    event.preventDefault()
    setSaving(true)
    setSaveError('')
    try {
      const response = await fetch(`${apiBaseUrl}/profile`, { method: 'PATCH', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(form) })
      const data = await response.json()
      if (!response.ok) throw new Error(data.error || 'Unable to save profile.')
      onSaved(data.profile)
      setEditing(false)
    } catch (requestError) {
      setSaveError(requestError.message)
    } finally {
      setSaving(false)
    }
  }

  async function uploadResume(event) {
    event.preventDefault()
    if (!resumeFile) { setResumeError('Choose a PDF, DOC, or DOCX file first.'); return }
    if (resumeFile.size > 5242880) { setResumeError('Resume files must be 5 MB or smaller.'); return }
    setUploadingResume(true)
    setResumeError('')
    try {
      const bytes = new Uint8Array(await resumeFile.arrayBuffer())
      let binary = ''
      bytes.forEach((byte) => { binary += String.fromCharCode(byte) })
      const response = await fetch(`${apiBaseUrl}/profile/resumes`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ resume_title: resumeTitle.trim() || 'My resume', file_name: resumeFile.name, mime_type: resumeFile.type, content_base64: btoa(binary) }) })
      const data = await response.json()
      if (!response.ok) throw new Error(data.error || 'Unable to upload resume.')
      setResumes((current) => [data.resume, ...current.map((resume) => ({ ...resume, is_default: false }))])
      setResumeFile(null)
      event.target.reset()
    } catch (requestError) { setResumeError(requestError.message) }
    finally { setUploadingResume(false) }
  }

  return (
    <section className="detail-section page-section" id="profile-section">
      <div className="section-title">
        <div><p className="eyebrow">MY PROFILE</p><h2>Present your best self</h2><p className="muted">A complete profile helps employers discover your talent.</p></div>
        {!editing && <button className="primary-button" type="button" onClick={() => { setSaveError(''); setEditing(true) }}>Edit profile <span>→</span></button>}
      </div>
      {saveError && <div className="error-banner">{saveError}</div>}
      {editing ? <form className="profile-edit-form" onSubmit={saveProfile}>
        <label>Full name<input name="full_name" value={form.full_name} onChange={updateField} maxLength="150" required /></label>
        <label>Preferred name<input name="preferred_name" value={form.preferred_name} onChange={updateField} maxLength="150" /></label>
        <label>Phone number<input name="phone_number" value={form.phone_number} onChange={updateField} maxLength="20" /></label>
        <label className="profile-form-wide">Professional headline<input name="professional_headline" value={form.professional_headline} onChange={updateField} maxLength="250" /></label>
        <label className="profile-form-wide">Professional summary<textarea name="professional_summary" value={form.professional_summary} onChange={updateField} maxLength="2000" rows="6" /></label>
        <div className="profile-form-actions"><button className="secondary-button" type="button" onClick={() => setEditing(false)} disabled={saving}>Cancel</button><button className="primary-button" type="submit" disabled={saving}>{saving ? 'Saving…' : 'Save profile'}</button></div>
      </form> : <><div className="profile-details-grid">
        <ProfileDetail icon="◎" title={profile?.full_name || 'About you'} text={profile?.professional_headline || 'Add your headline, summary and location.'} />
        <ProfileDetail icon="◇" title="Professional summary" text={profile?.professional_summary || 'Add a short summary about your experience.'} />
        <ProfileDetail icon="▤" title="Contact" text={profile?.phone_number || profile?.email || 'Add a phone number for employers.'} />
      </div><div className="resume-section"><div><p className="eyebrow">RESUME</p><h3>Upload your latest resume</h3><p className="muted">Accepted formats: PDF, DOC, DOCX. Maximum size: 5 MB.</p></div>{resumeError && <div className="error-banner">{resumeError}</div>}<form className="resume-upload-form" onSubmit={uploadResume}><input aria-label="Resume title" value={resumeTitle} onChange={(event) => setResumeTitle(event.target.value)} placeholder="Resume title" maxLength="200" /><input aria-label="Resume file" type="file" accept=".pdf,.doc,.docx,application/pdf,application/msword,application/vnd.openxmlformats-officedocument.wordprocessingml.document" onChange={(event) => setResumeFile(event.target.files?.[0] || null)} required /><button className="primary-button" type="submit" disabled={uploadingResume}>{uploadingResume ? 'Uploading…' : 'Upload resume'} <span>↑</span></button></form>{resumes.length ? <div className="resume-list">{resumes.map((resume) => <div className="resume-row" key={resume.resume_id}><span className="resume-file-icon">PDF</span><div><strong>{resume.resume_title}</strong><small>{resume.file_name} · {Math.round((resume.file_size_bytes || 0) / 1024)} KB{resume.is_default ? ' · Default' : ''}</small></div><a className="secondary-button" href={`${apiBaseUrl}/profile/resumes/${resume.resume_id}/download?userId=${profile?.user_id || ''}`}>Download</a></div>)}</div> : <p className="muted">No resume uploaded yet.</p>}</div></>}
    </section>
  )
}

function JobDetailsPage({ jobId, onBack }) {
  const [job, setJob] = useState(null)
  const [coverLetter, setCoverLetter] = useState('')
  const [message, setMessage] = useState('')
  const [error, setError] = useState('')
  const [saving, setSaving] = useState(false)
  const [submitting, setSubmitting] = useState(false)

  useEffect(() => {
    // oxlint-disable-next-line react/set-state-in-effect
    setJob(null)
    setError('')
    fetch(`${apiBaseUrl}/jobs/${jobId}`).then(async (response) => { const data = await response.json(); if (!response.ok) throw new Error(data.error || 'Unable to load job details.'); return data }).then(setJob).catch((requestError) => setError(requestError.message))
  }, [jobId])

  async function toggleSave() {
    setSaving(true)
    setError('')
    try {
      const response = await fetch(`${apiBaseUrl}/jobs/${jobId}/save`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ saved: !job.is_saved }) })
      const data = await response.json()
      if (!response.ok) throw new Error(data.error || 'Unable to update saved job.')
      setJob((current) => ({ ...current, is_saved: data.saved }))
      setMessage(data.saved ? 'Job saved to your list.' : 'Job removed from your saved list.')
    } catch (requestError) { setError(requestError.message) }
    finally { setSaving(false) }
  }

  async function submitApplication(event) {
    event.preventDefault()
    setSubmitting(true)
    setError('')
    try {
      const response = await fetch(`${apiBaseUrl}/jobs/${jobId}/applications`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ cover_letter: coverLetter }) })
      const data = await response.json()
      if (!response.ok) throw new Error(data.error || 'Unable to submit application.')
      setJob((current) => ({ ...current, has_applied: true }))
      setCoverLetter('')
      setMessage(`Application submitted on ${new Date(data.application.applied_at).toLocaleDateString()}.`)
    } catch (requestError) { setError(requestError.message) }
    finally { setSubmitting(false) }
  }

  return <section className="job-details-page page-section"><button className="back-link" type="button" onClick={onBack}>← Back to jobs</button>{error && <div className="error-banner">{error}</div>}{message && <div className="success-banner">{message}</div>}{!job && !error ? <div className="review-loading">Loading job details…</div> : job ? <div className="job-details-layout"><article className="job-details-main"><div className="job-detail-heading"><div><p className="eyebrow">JOB OPPORTUNITY</p><h1>{job.job_title}</h1><p className="job-company-name">{job.organisation_name}</p><p className="muted">{job.location_text || 'Flexible location'} · {job.work_type || 'Flexible work'} · {job.employment_type || 'Employment type not specified'}</p></div><button className="save-large-button" type="button" onClick={toggleSave} disabled={saving}>{saving ? 'Saving…' : job.is_saved ? '♥ Saved' : '♡ Save job'}</button></div><div className="job-detail-meta"><span>{job.work_type || 'Flexible work'}</span><span>{job.salary_currency_code ? `${job.salary_currency_code} ${job.salary_min_amount || '—'}–${job.salary_max_amount || '—'}` : 'Salary not disclosed'}</span><span>{job.has_applied ? 'Application submitted' : 'Accepting applications'}</span></div><div className="job-content-section"><h2>About the role</h2><p className="job-description">{job.job_description || 'No description was provided for this role.'}</p></div></article><aside className="job-apply-card"><p className="eyebrow">APPLICATION</p><h2>{job.has_applied ? 'You applied to this job' : 'Interested in this role?'}</h2>{job.has_applied ? <><p className="muted">Your application is recorded and can be tracked from My applications.</p><button className="primary-button" type="button" onClick={() => { window.location.hash = 'applications' }}>View application status <span>→</span></button></> : <form className="apply-form" onSubmit={submitApplication}><label>Cover letter <textarea value={coverLetter} onChange={(event) => setCoverLetter(event.target.value)} maxLength="5000" rows="8" placeholder="Tell the employer why you are a good fit (optional)" /></label><button className="primary-button" type="submit" disabled={submitting}>{submitting ? 'Submitting…' : 'Apply now'} <span>→</span></button></form>}</aside></div> : null}</section>
}

function JobsPage({ jobs, importedJobs, onNavigate }) {
  const [searchTerm, setSearchTerm] = useState('')
  const [submittedSearch, setSubmittedSearch] = useState('')
  const [selectedJob, setSelectedJob] = useState(null)
  const [coverLetter, setCoverLetter] = useState('')
  const [jobMessage, setJobMessage] = useState('')
  const [jobError, setJobError] = useState('')
  const [savingJobId, setSavingJobId] = useState('')
  const [savedState, setSavedState] = useState({})
  const [appliedState, setAppliedState] = useState({})
  const [remoteJobs, setRemoteJobs] = useState(null)
  const searchableJobs = remoteJobs || (jobs.length ? jobs : importedJobs)
  const visibleJobs = searchableJobs.filter((job) => {
    const text = `${job.job_title || ''} ${job.organisation_name || job.company || ''} ${job.location || ''} ${job.skills || ''}`.toLowerCase()
    return text.includes(submittedSearch.toLowerCase())
  })

  async function openJob(job) {
    setJobMessage('')
    setJobError('')
    if (!job.job_id) { setJobError('This source listing does not have a Talentra detail page yet.'); return }
    onNavigate(`job/${job.job_id}`)
  }

  async function searchJobs(event) {
    event.preventDefault()
    const term = searchTerm.trim()
    if (!jobs.length) { setSubmittedSearch(term); return }
    try {
      const response = await fetch(`${apiBaseUrl}/job-catalog?limit=50&search=${encodeURIComponent(term)}`)
      const data = await response.json()
      if (!response.ok) throw new Error(data.error || 'Unable to search jobs.')
      setRemoteJobs(data.jobs || [])
      setSubmittedSearch(term)
    } catch (requestError) { setJobError(requestError.message) }
  }

  async function saveJob(job) {
    if (!job.job_id) { setJobError('This source listing is for reference only. Apply and save actions are available for published Talentra jobs.') ; return }
    const jobId = job.job_id
    const nextSaved = !(savedState[jobId] ?? job.is_saved)
    setSavingJobId(String(jobId))
    setJobError('')
    try {
      const response = await fetch(`${apiBaseUrl}/jobs/${jobId}/save`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ saved: nextSaved }) })
      const data = await response.json()
      if (!response.ok) throw new Error(data.error || 'Unable to update saved job.')
      setSavedState((current) => ({ ...current, [jobId]: data.saved }))
      if (selectedJob?.job_id === jobId) setSelectedJob((current) => ({ ...current, is_saved: data.saved }))
      setJobMessage(data.saved ? 'Job saved to your list.' : 'Job removed from your saved list.')
    } catch (requestError) { setJobError(requestError.message) }
    finally { setSavingJobId('') }
  }

  async function applyToJob(event) {
    event.preventDefault()
    if (!selectedJob?.job_id) return
    setJobError('')
    try {
      const response = await fetch(`${apiBaseUrl}/jobs/${selectedJob.job_id}/applications`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ cover_letter: coverLetter }) })
      const data = await response.json()
      if (!response.ok) throw new Error(data.error || 'Unable to submit application.')
      setAppliedState((current) => ({ ...current, [selectedJob.job_id]: true }))
      setSelectedJob((current) => ({ ...current, has_applied: true }))
      setCoverLetter('')
      setJobMessage(`Application submitted on ${new Date(data.application.applied_at).toLocaleDateString()}.`)
    } catch (requestError) { setJobError(requestError.message) }
  }
  return (
    <section className="detail-section page-section" id="jobs-section">
      <div className="section-title"><div><p className="eyebrow">JOBS</p><h2>Find your next opportunity</h2><p className="muted">Search roles that match your goals and experience.</p></div><button className="primary-button" type="button" onClick={() => document.getElementById('job-search')?.focus()}>Search jobs <span>→</span></button></div>
      <form className="search-box" onSubmit={searchJobs}><span>⌕</span><input id="job-search" aria-label="Search jobs" value={searchTerm} onChange={(event) => setSearchTerm(event.target.value)} placeholder="Search by role, skill or keyword" /><button className="secondary-button" type="submit">Search</button></form>
      {jobMessage && <div className="success-banner">{jobMessage}</div>}{jobError && <div className="error-banner">{jobError}</div>}
      {jobs.length ? <div className="job-list">{visibleJobs.map((job) => <JobCard key={job.job_id} job={job} isSaved={savedState[job.job_id] ?? job.is_saved} hasApplied={appliedState[job.job_id] ?? job.has_applied} onOpen={openJob} onSave={saveJob} saving={savingJobId === String(job.job_id)} />)}</div> : importedJobs.length ? <><p className="import-note">Showing imported job listings from <code>job_descriptions.csv</code>. Published Talentra jobs support applying and saving.</p><div className="job-list">{visibleJobs.map((job) => <JobCard key={job.import_id} job={job} imported onOpen={openJob} onSave={saveJob} />)}</div></> : <div className="directory-empty"><div className="empty-icon">⌕</div><strong>No published jobs are available</strong><p>Published Talentra jobs will appear here when employers add them.</p></div>}
      {!visibleJobs.length && searchableJobs.length > 0 && <div className="directory-empty"><strong>No jobs match your search</strong><button className="secondary-button" type="button" onClick={() => { setSearchTerm(''); setSubmittedSearch(''); setRemoteJobs(null) }}>Clear search</button></div>}
      {selectedJob && <div className="job-detail-panel"><div className="job-detail-header"><div><p className="eyebrow">JOB DETAILS</p><h3>{selectedJob.job_title}</h3><p className="muted">{selectedJob.organisation_name || selectedJob.company} · {selectedJob.location_text || selectedJob.location || 'Flexible location'}</p></div><button className="icon-button" type="button" aria-label="Close job details" onClick={() => setSelectedJob(null)}>×</button></div><div className="job-detail-meta"><span>{selectedJob.work_type || 'Flexible work'}</span><span>{selectedJob.salary_currency_code && `${selectedJob.salary_currency_code} ${selectedJob.salary_min_amount || '—'}–${selectedJob.salary_max_amount || '—'}`}</span><span>{selectedJob.has_applied || appliedState[selectedJob.job_id] ? 'Application submitted' : 'Open to applications'}</span></div><p className="job-description">{selectedJob.job_description || selectedJob.description || 'No description was provided for this role.'}</p>{selectedJob.job_id && !(selectedJob.has_applied || appliedState[selectedJob.job_id]) && <form className="apply-form" onSubmit={applyToJob}><label>Cover letter <textarea value={coverLetter} onChange={(event) => setCoverLetter(event.target.value)} maxLength="5000" rows="4" placeholder="Tell the employer why you are a good fit (optional)" /></label><button className="primary-button" type="submit">Apply to this job <span>→</span></button></form>}{selectedJob.job_id && <button className="secondary-button" type="button" onClick={() => saveJob(selectedJob)} disabled={Boolean(savingJobId)}>{(savedState[selectedJob.job_id] ?? selectedJob.is_saved) ? 'Remove saved job' : 'Save job'}</button>}</div>}
    </section>
  )
}

function CompaniesPage({ companies, onNavigate }) {
  const [searchTerm, setSearchTerm] = useState('')
  const [listedCompanies, setListedCompanies] = useState(companies)
  async function searchCompanies(event) {
    event.preventDefault()
    const response = await fetch(`${apiBaseUrl}/companies/catalog?limit=50&search=${encodeURIComponent(searchTerm.trim())}`)
    const data = await response.json()
    if (response.ok) setListedCompanies(data.companies || [])
  }
  return (
    <section className="detail-section page-section" id="companies-section">
      <div className="section-title"><div><p className="eyebrow">COMPANIES</p><h2>Explore companies</h2><p className="muted">Discover employers and learn about the teams behind the roles.</p></div><button className="secondary-button" type="button" onClick={() => document.getElementById('company-list')?.scrollIntoView({ behavior: 'smooth' })}>Browse companies</button></div>
      <form className="search-box" onSubmit={searchCompanies}><span>⌕</span><input aria-label="Search companies" value={searchTerm} onChange={(event) => setSearchTerm(event.target.value)} placeholder="Search by company or industry" /><button className="secondary-button" type="submit">Search</button></form>
      {listedCompanies.length ? <div className="company-grid" id="company-list">{listedCompanies.map((company) => <CompanyCard key={company.organisation_id} title={company.organisation_name} text={`${company.industry || company.organisation_type} · ${company.employee_count ? `${company.employee_count} employees` : 'Employer'}`} onExplore={() => onNavigate('jobs')} />)}</div> : <div className="directory-empty"><div className="empty-icon">▤</div><strong>No active companies are available</strong><p>Active Talentra organisations will appear here when they are published.</p></div>}
    </section>
  )
}

function SavedJobsPage({ savedJobs, onFindJobs }) {
  return <section className="detail-section page-section"><div className="section-title"><div><p className="eyebrow">SAVED JOBS</p><h2>Keep opportunities close</h2><p className="muted">Jobs you save will appear here for easy access later.</p></div><button className="primary-button" type="button" onClick={onFindJobs}>Find more jobs <span>→</span></button></div>{savedJobs.length ? <div className="job-list">{savedJobs.map((job) => <div className="job-card" key={job.job_id}><div className="job-card-main"><strong>{job.job_title}</strong><p>{job.organisation_name}</p>{job.salary_min_amount || job.salary_max_amount ? <small>{job.salary_currency_code || ''} {job.salary_min_amount || '—'}–{job.salary_max_amount || '—'}</small> : null}</div><span className="saved-badge">Saved</span></div>)}</div> : <div className="directory-empty"><div className="empty-icon">♡</div><strong>No saved jobs yet</strong><p>Browse jobs and save the ones you want to revisit.</p><button className="secondary-button" type="button" onClick={onFindJobs}>Find jobs</button></div>}</section>
}

function ImportReviewPage() {
  const [reviewType, setReviewType] = useState('companies')
  const [search, setSearch] = useState('')
  const [submittedSearch, setSubmittedSearch] = useState('')
  const [offset, setOffset] = useState(0)
  const [reviewData, setReviewData] = useState({ total: 0, items: [] })
  const [loading, setLoading] = useState(true)
  const [actionId, setActionId] = useState('')
  const [error, setError] = useState('')
  const [bulkMessage, setBulkMessage] = useState('')
  const [bulkBusy, setBulkBusy] = useState(false)
  const pageSize = 25

  async function loadReview(nextType = reviewType, nextOffset = offset, nextSearch = submittedSearch) {
    setLoading(true)
    setError('')
    try {
      const response = await fetch(`${apiBaseUrl}/admin/import-review?type=${nextType}&limit=${pageSize}&offset=${nextOffset}&search=${encodeURIComponent(nextSearch)}`, { headers: { 'x-user-id': adminUserId } })
      const data = await response.json()
      if (!response.ok) throw new Error(data.error || 'Unable to load the import review queue.')
      setReviewData(data)
    } catch (requestError) {
      setError(requestError.message)
    } finally {
      setLoading(false)
    }
  }

  // oxlint-disable-next-line react/set-state-in-effect
  useEffect(() => { loadReview() }, [reviewType, offset, submittedSearch])

  function changeType(nextType) {
    setReviewType(nextType)
    setOffset(0)
    setSearch('')
    setSubmittedSearch('')
  }

  async function reviewItem(item, action) {
    const isCompanies = reviewType === 'companies'
    const label = isCompanies ? item.organisation_name : item.job_title
    if (!window.confirm(`Are you sure you want to ${action} “${label}”?`)) return
    const id = isCompanies ? item.organisation_id : item.job_requirement_id
    setActionId(`${reviewType}-${id}`)
    try {
      const response = await fetch(`${apiBaseUrl}/admin/import-review/${reviewType}/${id}`, { method: 'PATCH', headers: { 'Content-Type': 'application/json', 'x-user-id': adminUserId }, body: JSON.stringify({ action }) })
      const data = await response.json()
      if (!response.ok) throw new Error(data.error || 'Unable to update review status.')
      await loadReview()
    } catch (requestError) {
      setError(requestError.message)
    } finally {
      setActionId('')
    }
  }

  async function processBulk() {
    const action = reviewType === 'companies' ? 'approve' : 'approve'
    const label = reviewType === 'companies' ? 'approve the next 1,000 companies' : 'publish the next 1,000 jobs whose companies are active'
    if (!window.confirm(`Are you sure you want to ${label}?`)) return
    setBulkBusy(true)
    setBulkMessage('')
    setError('')
    try {
      const response = await fetch(`${apiBaseUrl}/admin/import-review/bulk`, { method: 'POST', headers: { 'Content-Type': 'application/json', 'x-user-id': adminUserId }, body: JSON.stringify({ type: reviewType, action, limit: 1000 }) })
      const data = await response.json()
      if (!response.ok) throw new Error(data.error || 'Unable to process bulk review.')
      setBulkMessage(`${data.changed} ${reviewType} processed. Refreshing the queue…`)
      await loadReview()
    } catch (requestError) { setError(requestError.message) }
    finally { setBulkBusy(false) }
  }

  const isCompanies = reviewType === 'companies'
  const totalPages = Math.max(Math.ceil(reviewData.total / pageSize), 1)
  const currentPage = Math.floor(offset / pageSize) + 1

  return (
    <section className="detail-section page-section review-page">
      <div className="section-title"><div><p className="eyebrow">ADMIN WORKSPACE</p><h2>Import review</h2><p className="muted">Approve trusted imports before companies go live or jobs are published.</p></div><div className="review-header-actions"><span className="review-safety">Admin-only review</span><button className="secondary-button" type="button" onClick={processBulk} disabled={bulkBusy}>{bulkBusy ? 'Processing…' : reviewType === 'companies' ? 'Approve next 1,000 companies' : 'Publish next 1,000 jobs'}</button></div></div>
      <div className="review-tabs" role="tablist" aria-label="Import type"><button className={isCompanies ? 'review-tab active' : 'review-tab'} type="button" onClick={() => changeType('companies')}>Companies <span>{isCompanies ? reviewData.total : '—'}</span></button><button className={!isCompanies ? 'review-tab active' : 'review-tab'} type="button" onClick={() => changeType('jobs')}>Jobs <span>{!isCompanies ? reviewData.total : '—'}</span></button></div>
      <form className="review-search" onSubmit={(event) => { event.preventDefault(); setOffset(0); setSubmittedSearch(search.trim()) }}><input aria-label={`Search ${reviewType}`} value={search} onChange={(event) => setSearch(event.target.value)} placeholder={isCompanies ? 'Search company, industry or city' : 'Search job, company or location'} /><button className="secondary-button" type="submit">Search</button></form>
      {error && <div className="error-banner">{error}</div>}
      {bulkMessage && <div className="success-banner">{bulkMessage}</div>}
      {loading ? <div className="review-loading">Loading review queue…</div> : reviewData.items.length ? <div className="review-list">{reviewData.items.map((item) => { const id = isCompanies ? item.organisation_id : item.job_requirement_id; return <article className="review-card" key={id}><div className="review-card-copy"><div className="review-card-heading"><strong>{isCompanies ? item.organisation_name : item.job_title}</strong><span className="review-status">{isCompanies ? 'PENDING' : 'DRAFT'}</span></div>{isCompanies ? <p>{item.industry || 'Industry not provided'} · {item.city || 'Location not provided'}{item.employee_count ? ` · ${item.employee_count} employees` : ''}</p> : <p>{item.organisation_name} · {item.location_text || 'Location not provided'}{item.salary_min_amount || item.salary_max_amount ? ` · ${item.salary_currency_code || ''} ${item.salary_min_amount || '—'}–${item.salary_max_amount || '—'}` : ''}</p>}<small>Source ID: {isCompanies ? item.source_company_id : item.source_job_id}</small></div><div className="review-actions"><button className="reject-button" type="button" disabled={Boolean(actionId)} onClick={() => reviewItem(item, 'reject')}>{actionId === `${reviewType}-${id}` ? 'Working…' : 'Reject'}</button><button className="approve-button" type="button" disabled={Boolean(actionId)} onClick={() => reviewItem(item, 'approve')}>Approve</button></div></article> })}</div> : <div className="directory-empty"><div className="empty-icon">✓</div><strong>No items need review</strong><p>The selected import queue is clear.</p></div>}
      <div className="review-pagination"><span>Page {currentPage} of {totalPages}</span><div><button className="secondary-button" type="button" disabled={offset === 0 || loading} onClick={() => setOffset(Math.max(offset - pageSize, 0))}>Previous</button><button className="secondary-button" type="button" disabled={offset + pageSize >= reviewData.total || loading} onClick={() => setOffset(offset + pageSize)}>Next</button></div></div>
    </section>
  )
}

function StatCard({ label, value, note }) { return <article className="stat-card"><span>{label}</span><strong>{value}</strong><small>{note}</small></article> }
function NavItem({ active, onClick, icon, label }) { return <button className={`nav-item ${active ? 'active' : ''}`} type="button" onClick={onClick}><span>{icon}</span>{label}</button> }
function PageHeader({ page, onBack }) { const titles = { applications: ['MY APPLICATIONS', 'Track your applications'], profile: ['MY PROFILE', 'Present your best self'], jobs: ['JOBS', 'Find your next opportunity'], companies: ['COMPANIES', 'Explore companies'], saved: ['SAVED JOBS', 'Keep opportunities close'], 'import-review': ['ADMIN WORKSPACE', 'Review imported data'] }; const [eyebrow, title] = titles[page] || titles.applications; return <div className="page-header"><div><p className="eyebrow">{eyebrow}</p><h1>{title}</h1></div><button className="secondary-button" type="button" onClick={onBack}>← Overview</button></div> }
function UserApplicationRow({ row }) { return <div className="activity-row"><div className="activity-symbol">↗</div><div><strong>{row.job_title}</strong><small>{row.organisation_name} · {row.status}</small></div><span className="activity-count">{new Date(row.applied_at).toLocaleDateString()}</span></div> }
function JobCard({ job, imported = false, onOpen, onSave, isSaved = false, hasApplied = false, saving = false }) { return <div className="job-card"><div className="job-card-main"><strong>{job.job_title}</strong><p>{job.organisation_name || job.company} · {job.work_type || 'Flexible work'}{job.location || job.location_text ? ` · ${job.location || job.location_text}` : ''}</p>{job.salary_min_amount || job.salary_max_amount ? <small>{job.salary_currency_code || ''} {job.salary_min_amount || '—'}–{job.salary_max_amount || '—'}</small> : null}</div>{onOpen ? <div className="job-card-actions"><span className={imported ? 'import-badge' : 'badge'}>{imported ? 'Imported' : hasApplied ? 'Applied' : 'Live'}</span><button className="secondary-button" type="button" onClick={() => onOpen(job)}>View details</button>{!imported && <button className="save-button" type="button" onClick={() => onSave(job)} disabled={saving} aria-label={isSaved ? 'Remove saved job' : 'Save job'}>{saving ? '…' : isSaved ? '♥' : '♡'}</button>}</div> : <span className={imported ? 'import-badge' : 'badge'}>{imported ? 'Imported' : 'Live'}</span>}</div> }
function EmptyState({ title, text, action, onAction }) { return <div className="empty-state"><div className="empty-icon">＋</div><strong>{title}</strong><p>{text}</p><button className="secondary-button" type="button" onClick={onAction}>{action}</button></div> }
function ProfileDetail({ icon, title, text }) { return <div className="profile-detail"><div className="detail-icon">{icon}</div><div><strong>{title}</strong><p>{text}</p></div><span>→</span></div> }
function CompanyCard({ title, text, onExplore }) { return <div className="company-card"><div className="company-logo">T</div><strong>{title}</strong><p>{text}</p><button className="secondary-button" type="button" onClick={onExplore}>Explore related jobs</button></div> }
function FunnelStep({ label, value, max }) { const width = max ? Math.max((Number(value) / Number(max)) * 100, 8) : 0; return <div className="funnel-step"><div className="funnel-label"><span>{label}</span><strong>{value}</strong></div><div className="funnel-track"><div className="funnel-bar" style={{ width: `${width}%` }} /></div></div> }

export default App
