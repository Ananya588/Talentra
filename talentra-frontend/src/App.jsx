import { useEffect, useState } from 'react'
import './App.css'
import Icon from './Icon.jsx'
import { formatCode, formatDate, formatSalary, getInitials, getProfileCompletion } from './format.js'

const apiBaseUrl = import.meta.env.VITE_API_BASE_URL || 'http://localhost:3000/api'
const adminUserId = import.meta.env.VITE_ADMIN_USER_ID || '629'
const activeStatuses = ['APPLIED', 'SHORTLISTED', 'INTERVIEWED', 'OFFERED']

async function fetchJson(path) {
  const response = await fetch(`${apiBaseUrl}${path}`)
  if (!response.ok) throw new Error('Unable to load data.')
  return response.json()
}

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
  const [resumeCount, setResumeCount] = useState(null)
  const [menuOpen, setMenuOpen] = useState(false)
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
          fetch(`${apiBaseUrl}/companies/catalog?limit=24`),
          fetch(`${apiBaseUrl}/saved-jobs`),
        ])

        if (responses.some((response) => !response.ok)) {
          throw new Error('Unable to load data.')
        }

        const [funnels, profileData, personalApplications, jobCatalog, companyCatalog, savedJobRows] =
          await Promise.all(responses.map((response) => response.json()))

        // External listings are slow to load and only shown when there are no published jobs.
        const importedJobData = jobCatalog.jobs?.length ? { jobs: [] } : await fetchJson('/imported-jobs?limit=20')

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
        console.error(requestError)
        if (!cancelled) setError('We couldn’t load your data. Please refresh the page or try again later.')
      } finally {
        if (!cancelled) setLoading(false)
      }
    }

    loadDashboardData()
    fetchJson('/profile/resumes')
      .then((data) => { if (!cancelled) setResumeCount((data.resumes || []).length) })
      .catch(() => {})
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

  const latestFunnel = funnelRows[0]
  const isJobPage = activePage.startsWith('job/')

  function navigate(page) {
    window.history.pushState({}, '', `#${page}`)
    setActivePage(page)
    setMenuOpen(false)
    window.scrollTo({ top: 0, behavior: 'instant' })
  }

  // Keeps counts and lists correct after a job is saved or applied to.
  async function refreshActivity() {
    try {
      const [applications, saved, catalog] = await Promise.all([
        fetchJson('/applications'),
        fetchJson('/saved-jobs'),
        fetchJson('/job-catalog?limit=24'),
      ])
      setUserApplications(applications)
      setSavedJobs(saved)
      setJobs(catalog.jobs || [])
    } catch (requestError) {
      console.error(requestError)
    }
  }

  if (activePage === 'admin') {
    return <AdminShell onNavigate={navigate} />
  }

  return (
    <div className="app-shell">
      <Sidebar activePage={activePage} onNavigate={navigate} open={menuOpen} onClose={() => setMenuOpen(false)} />

      <main className="dashboard-main">
        <Topbar title="talentra" initials="TU" onOpenMenu={() => setMenuOpen(true)}>
          <button className="icon-button" aria-label="Notifications" type="button" onClick={() => window.alert('You have no new notifications.')}>
            <Icon name="bell" size={20} />
          </button>
        </Topbar>

        <div className="page-content">
          {error && !isJobPage && <div className="error-banner" role="alert">{error}</div>}

          {activePage === 'overview' && (
            <Overview
              loading={loading}
              profile={profile}
              resumeCount={resumeCount}
              savedCount={savedJobs.length}
              latestFunnel={latestFunnel}
              userApplications={userApplications}
              jobs={jobs}
              importedJobs={importedJobs}
              onNavigate={navigate}
            />
          )}

          {loading && ['applications', 'profile', 'jobs', 'companies', 'saved'].includes(activePage) && <div className="review-loading">Loading…</div>}

          {!loading && activePage === 'applications' && <ApplicationsPage applications={userApplications} onNavigate={navigate} />}

          {!loading && activePage === 'profile' && <ProfilePage profile={profile} onSaved={setProfile} onResumesChange={setResumeCount} />}

          {!loading && activePage === 'jobs' && <JobsPage jobs={jobs} importedJobs={importedJobs} onNavigate={navigate} onActivityChange={refreshActivity} />}

          {!loading && activePage === 'companies' && <CompaniesPage companies={companies} onNavigate={navigate} />}

          {!loading && activePage === 'saved' && <SavedJobsPage savedJobs={savedJobs} onNavigate={navigate} />}

          {isJobPage && <JobDetailsPage jobId={activePage.split('/')[1]} onBack={() => navigate('jobs')} onActivityChange={refreshActivity} />}
        </div>
      </main>
    </div>
  )
}

function Topbar({ title, initials, onOpenMenu, children }) {
  return (
    <header className="topbar">
      <div className="mobile-brand">
        <button className="icon-button" aria-label="Open menu" type="button" onClick={onOpenMenu}><Icon name="menu" size={22} /></button>
        <span className="brand-mark">T</span>
        {title}
      </div>
      <div className="top-actions">
        {children}
        <div className="avatar small">{initials}</div>
      </div>
    </header>
  )
}

// A fixed column on desktop; a slide-in menu on small screens.
function SidebarFrame({ open, onClose, children }) {
  useEffect(() => {
    if (!open) return undefined
    const handleKeyDown = (event) => { if (event.key === 'Escape') onClose() }
    window.addEventListener('keydown', handleKeyDown)
    return () => window.removeEventListener('keydown', handleKeyDown)
  }, [open, onClose])

  return (
    <>
      <aside className={`sidebar ${open ? 'open' : ''}`}>{children}</aside>
      {open && <button className="sidebar-backdrop" type="button" aria-label="Close menu" onClick={onClose} />}
    </>
  )
}

function Sidebar({ activePage, onNavigate, open, onClose }) {
  return (
    <SidebarFrame open={open} onClose={onClose}>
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
        <NavItem active={activePage === 'overview'} onClick={() => onNavigate('overview')} icon="home" label="Overview" />
        <NavItem active={activePage === 'jobs' || activePage.startsWith('job/')} onClick={() => onNavigate('jobs')} icon="search" label="Find jobs" />
        <NavItem active={activePage === 'applications'} onClick={() => onNavigate('applications')} icon="file" label="My applications" />
        <NavItem active={activePage === 'saved'} onClick={() => onNavigate('saved')} icon="bookmark" label="Saved jobs" />
        <NavItem active={activePage === 'profile'} onClick={() => onNavigate('profile')} icon="user" label="My profile" />
        <NavItem active={activePage === 'companies'} onClick={() => onNavigate('companies')} icon="building" label="Companies" />
      </nav>

      <div className="sidebar-footer">
        <a href="mailto:support@talentra.test">Help center</a>
        <a href="#profile" onClick={onClose}>Settings</a>
      </div>
    </SidebarFrame>
  )
}

function AdminShell({ onNavigate }) {
  const [adminPage, setAdminPage] = useState('overview')
  const [menuOpen, setMenuOpen] = useState(false)

  function openPage(page) {
    setAdminPage(page)
    setMenuOpen(false)
  }

  return (
    <div className="app-shell">
      <SidebarFrame open={menuOpen} onClose={() => setMenuOpen(false)}>
        <div className="brand"><span className="brand-mark">T</span><span>talentra</span></div>
        <div className="user-mini"><div className="avatar">AD</div><div><strong>Talentra Admin</strong><small>Administrator</small></div></div>
        <nav className="nav" aria-label="Admin navigation">
          <NavItem active={adminPage === 'overview'} icon="home" label="Overview" onClick={() => openPage('overview')} />
          <NavItem active={adminPage === 'review'} icon="check" label="Import review" onClick={() => openPage('review')} />
          <NavItem active={adminPage === 'jobs'} icon="briefcase" label="Jobs & applications" onClick={() => openPage('jobs')} />
        </nav>
        <div className="sidebar-footer"><button className="admin-back-link" type="button" onClick={() => onNavigate('overview')}><Icon name="back" />Candidate view</button></div>
      </SidebarFrame>
      <main className="dashboard-main">
        <Topbar title="talentra admin" initials="AD" onOpenMenu={() => setMenuOpen(true)}>
          <span className="admin-top-label">Admin workspace</span>
        </Topbar>
        <div className="page-content">
          {adminPage === 'overview' && <AdminOverviewPage onOpenReview={() => openPage('review')} onOpenJobs={() => openPage('jobs')} />}
          {adminPage === 'review' && <ImportReviewPage />}
          {adminPage === 'jobs' && <AdminJobsPage />}
        </div>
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
  const stats = [
    ['Active users', 'active_users', 'Accounts in good standing'],
    ['Pending companies', 'pending_companies', 'Waiting for review'],
    ['Draft imports', 'draft_import_jobs', 'Imported jobs not yet published'],
    ['Published jobs', 'published_jobs', 'Visible to candidates'],
    ['Applications', 'applications', 'Submitted by candidates'],
    ['Saved-job activity', 'today_job_actions', 'Jobs saved or removed today'],
  ]
  return (
    <>
      <PageHeader title="Platform overview" description="Monitor activity, review imports and follow the hiring pipeline." />
      {error && <div className="error-banner" role="alert">{error}</div>}
      <section className="admin-stat-grid" aria-label="Platform summary">
        {stats.map(([label, key, note]) => <StatCard key={key} label={label} value={data?.summary?.[key]?.toLocaleString() ?? '—'} note={note} />)}
      </section>
      <section className="dashboard-grid">
        <article className="card">
          <div className="card-heading"><h2>Next actions</h2></div>
          <div className="admin-action-list">
            <button type="button" onClick={onOpenReview}><Icon name="check" size={20} /><div><strong>Review imported companies and jobs</strong><small>{data?.summary?.pending_companies?.toLocaleString() ?? '—'} companies and {data?.summary?.draft_import_jobs?.toLocaleString() ?? '—'} jobs waiting</small></div><Icon name="chevron" /></button>
            <button type="button" onClick={onOpenJobs}><Icon name="briefcase" size={20} /><div><strong>View jobs and applications</strong><small>See job status and application numbers</small></div><Icon name="chevron" /></button>
          </div>
        </article>
        <article className="card">
          <div className="card-heading"><h2>Latest applications</h2></div>
          {data?.recent_applications?.length ? data.recent_applications.slice(0, 5).map((row) => <UserApplicationRow key={row.application_id} row={{ ...row, organisation_name: `${row.organisation_name} · ${row.candidate_name}` }} />) : <p className="muted">No applications have been submitted yet.</p>}
        </article>
      </section>
    </>
  )
}

function AdminJobsPage() {
  const [status, setStatus] = useState('ALL')
  const [rows, setRows] = useState([])
  const [error, setError] = useState('')
  useEffect(() => { fetch(`${apiBaseUrl}/admin/jobs?status=${status}`, { headers: { 'x-user-id': adminUserId } }).then(async (response) => { const data = await response.json(); if (!response.ok) throw new Error(data.error || 'Unable to load jobs.'); return data }).then(setRows).catch((requestError) => setError(requestError.message)) }, [status])
  return (
    <>
      <PageHeader title="Jobs & applications" description="See job status and application numbers across the platform.">
        <select className="status-select" aria-label="Filter by status" value={status} onChange={(event) => setStatus(event.target.value)}><option value="ALL">All statuses</option><option value="DRAFT">Draft</option><option value="PUBLISHED">Published</option><option value="CLOSED">Closed</option><option value="CANCELLED">Cancelled</option></select>
      </PageHeader>
      {error && <div className="error-banner" role="alert">{error}</div>}
      <section className="detail-section">
        <table className="data-table">
          <thead><tr><th>Job</th><th>Company</th><th>Status</th><th className="numeric">Applications</th></tr></thead>
          <tbody>
            {rows.map((row) => (
              <tr key={row.job_id}>
                <td>{row.job_title}</td>
                <td>{row.organisation_name}</td>
                <td><StatusBadge status={row.publish_status} /></td>
                <td className="numeric" data-label="Applications">{row.application_count}</td>
              </tr>
            ))}
          </tbody>
        </table>
      </section>
    </>
  )
}

function Overview({ loading, profile, resumeCount, savedCount, latestFunnel, userApplications, jobs, importedJobs, onNavigate }) {
  const recommendedJobs = (jobs.length ? jobs : importedJobs).slice(0, 3)
  const completion = getProfileCompletion(profile, resumeCount)
  const isComplete = completion.missing.length === 0
  return (
    <>
      <PageHeader title="Welcome back" description="Manage your profile, find jobs and track your applications.">
        <button className="primary-button" type="button" onClick={() => onNavigate('jobs')}>Find jobs</button>
      </PageHeader>

      {profile && (
        <section className="card profile-banner">
          <div>
            <h2>{isComplete ? 'Your profile is complete' : 'Complete your profile'}</h2>
            <p className="muted">{isComplete ? 'Keep it up to date so employers see your latest experience.' : `Still to add: ${completion.missing.join(', ')}.`}</p>
          </div>
          <div className="profile-progress">
            <div className="profile-progress-label"><strong>{completion.percent}% complete</strong><button className="text-link" type="button" onClick={() => onNavigate('profile')}>{isComplete ? 'View profile' : 'Update profile'}</button></div>
            <div className="progress-track" role="progressbar" aria-label="Profile completion" aria-valuenow={completion.percent} aria-valuemin="0" aria-valuemax="100"><div className="progress-bar" style={{ width: `${completion.percent}%` }} /></div>
          </div>
        </section>
      )}

      <section className="stats-grid" aria-label="Account summary">
        <StatCard label="Applications" value={loading ? '—' : userApplications.length} note="Submitted by you" />
        <StatCard label="Saved jobs" value={loading ? '—' : savedCount} note={savedCount ? 'Ready to revisit' : 'No saved jobs yet'} />
        <StatCard label="Shortlist-to-hire rate" value={loading || !latestFunnel ? '—' : `${Number(latestFunnel.shortlisted_to_joined_percent)}%`} note="Shortlisted candidates who joined" />
      </section>

      <section className="dashboard-grid">
        <article className="card">
          <div className="card-heading">
            <h2>Recent applications</h2>
            <button className="text-link" type="button" onClick={() => onNavigate('applications')}>View all</button>
          </div>
          {loading ? <div className="review-loading">Loading…</div> : userApplications.length ? (
            userApplications.slice(0, 3).map((row) => <UserApplicationRow key={row.application_id} row={row} />)
          ) : (
            <EmptyState icon="file" title="No applications yet" text="Your submitted applications will appear here." action="Find jobs" onAction={() => onNavigate('jobs')} />
          )}
        </article>

        <article className="card">
          <div className="card-heading">
            <h2>Latest jobs</h2>
            <button className="text-link" type="button" onClick={() => onNavigate('jobs')}>Browse all</button>
          </div>
          {loading ? <div className="review-loading">Loading…</div> : recommendedJobs.length ? (
            <div className="recommendation-list">{recommendedJobs.map((job) => <JobCard key={job.job_id || job.import_id} job={job} imported={!jobs.length} hasApplied={job.has_applied} onOpen={job.job_id ? () => onNavigate(`job/${job.job_id}`) : undefined} />)}</div>
          ) : (
            <EmptyState icon="briefcase" title="No jobs available" text="New jobs will appear here when employers publish them." />
          )}
        </article>
      </section>

      <section className="card">
        <div className="card-heading"><h2>Hiring funnel</h2></div>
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
  const visibleApplications = filtered ? applications.filter((application) => activeStatuses.includes(application.status)) : applications
  return (
    <>
      <PageHeader title="My applications" description="Follow every application from submission to outcome.">
        {applications.length > 0 && <button className="secondary-button" type="button" onClick={() => setFiltered((value) => !value)}>{filtered ? 'Show all' : 'Show active only'}</button>}
      </PageHeader>
      <section className="detail-section">
        {visibleApplications.length ? (
          <table className="data-table">
            <thead><tr><th>Position</th><th>Company</th><th>Status</th><th>Applied</th></tr></thead>
            <tbody>
              {visibleApplications.map((row) => (
                <tr key={row.application_id}>
                  <td>{row.job_title}</td>
                  <td>{row.organisation_name}</td>
                  <td><StatusBadge status={row.status} /></td>
                  <td className="nowrap" data-label="Applied">{formatDate(row.applied_at)}</td>
                </tr>
              ))}
            </tbody>
          </table>
        ) : (
          <EmptyState icon="file" title={filtered ? 'No active applications' : 'No applications yet'} text={filtered ? 'Show all applications or find another job.' : 'Your submitted applications will appear here.'} action="Find jobs" onAction={() => onNavigate('jobs')} />
        )}
      </section>
    </>
  )
}

function ProfilePage({ profile, onSaved, onResumesChange }) {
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
      onResumesChange(resumes.length + 1)
      setResumeFile(null)
      event.target.reset()
    } catch (requestError) { setResumeError(requestError.message) }
    finally { setUploadingResume(false) }
  }

  return (
    <>
      <PageHeader title="My profile" description="A complete profile helps employers get to know you.">
        {!editing && <button className="primary-button" type="button" onClick={() => { setSaveError(''); setEditing(true) }}>Edit profile</button>}
      </PageHeader>
      <section className="detail-section">
      {saveError && <div className="error-banner">{saveError}</div>}
      {editing ? <form className="profile-edit-form" onSubmit={saveProfile}>
        <label>Full name<input name="full_name" value={form.full_name} onChange={updateField} maxLength="150" required /></label>
        <label>Preferred name<input name="preferred_name" value={form.preferred_name} onChange={updateField} maxLength="150" /></label>
        <label>Phone number<input name="phone_number" value={form.phone_number} onChange={updateField} maxLength="20" /></label>
        <label className="profile-form-wide">Professional headline<input name="professional_headline" value={form.professional_headline} onChange={updateField} maxLength="250" /></label>
        <label className="profile-form-wide">Professional summary<textarea name="professional_summary" value={form.professional_summary} onChange={updateField} maxLength="2000" rows="6" /></label>
        <div className="profile-form-actions"><button className="secondary-button" type="button" onClick={() => setEditing(false)} disabled={saving}>Cancel</button><button className="primary-button" type="submit" disabled={saving}>{saving ? 'Saving…' : 'Save profile'}</button></div>
      </form> : <><div className="profile-details-grid">
        <ProfileDetail icon="user" title={profile?.full_name || 'About you'} text={profile?.professional_headline || 'Add a professional headline.'} />
        <ProfileDetail icon="file" title="Professional summary" text={profile?.professional_summary || 'Add a short summary about your experience.'} />
        <ProfileDetail icon="phone" title="Contact" text={profile?.phone_number || profile?.email || 'Add a phone number for employers.'} />
      </div><div className="resume-section"><div><h2>Resume</h2><p className="muted">Accepted formats: PDF, DOC, DOCX. Maximum size: 5 MB.</p></div>{resumeError && <div className="error-banner">{resumeError}</div>}<form className="resume-upload-form" onSubmit={uploadResume}><input aria-label="Resume title" value={resumeTitle} onChange={(event) => setResumeTitle(event.target.value)} placeholder="Resume title" maxLength="200" /><input aria-label="Resume file" type="file" accept=".pdf,.doc,.docx,application/pdf,application/msword,application/vnd.openxmlformats-officedocument.wordprocessingml.document" onChange={(event) => setResumeFile(event.target.files?.[0] || null)} required /><button className="primary-button" type="submit" disabled={uploadingResume}>{uploadingResume ? 'Uploading…' : 'Upload resume'}</button></form>{resumes.length ? <div className="resume-list">{resumes.map((resume) => <div className="resume-row" key={resume.resume_id}><Icon name="file" size={20} /><div><strong>{resume.resume_title}</strong><small>{resume.file_name} · {Math.round((resume.file_size_bytes || 0) / 1024)} KB{resume.is_default ? ' · Default' : ''}</small></div><a className="secondary-button" href={`${apiBaseUrl}/profile/resumes/${resume.resume_id}/download?userId=${profile?.user_id || ''}`}>Download</a></div>)}</div> : <p className="muted">No resume uploaded yet.</p>}</div></>}
      </section>
    </>
  )
}

function JobDetailsPage({ jobId, onBack, onActivityChange }) {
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
      onActivityChange()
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
      onActivityChange()
      setCoverLetter('')
      setMessage(`Application submitted on ${formatDate(data.application.applied_at)}.`)
    } catch (requestError) { setError(requestError.message) }
    finally { setSubmitting(false) }
  }

  return (
    <section>
      <button className="back-link" type="button" onClick={onBack}><Icon name="back" size={16} />Back to jobs</button>
      {error && <div className="error-banner" role="alert">{error}</div>}
      {message && <div className="success-banner" role="status">{message}</div>}
      {!job && !error && <div className="review-loading">Loading job details…</div>}
      {job && (
        <div className="job-details-layout">
          <article className="job-details-main">
            <div className="job-detail-heading">
              <div>
                <h1>{job.job_title}</h1>
                <p className="job-company-name">{job.organisation_name}</p>
              </div>
              <button className={`save-button ${job.is_saved ? 'saved' : ''}`} type="button" onClick={toggleSave} disabled={saving}><Icon name="bookmark" filled={job.is_saved} />{saving ? 'Saving…' : job.is_saved ? 'Saved' : 'Save job'}</button>
            </div>
            <JobFacts job={job} showMissing />
            <div className="job-detail-meta"><span className={job.has_applied ? 'badge success' : 'badge info'}>{job.has_applied ? 'Application submitted' : 'Accepting applications'}</span></div>
            <div className="job-content-section"><h2>About the role</h2><p className="job-description">{job.job_description || 'No description was provided for this role.'}</p></div>
          </article>
          <aside className="job-apply-card">
            <h2>{job.has_applied ? 'You’ve applied for this job' : 'Apply for this job'}</h2>
            {job.has_applied ? (
              <><p className="muted">You can track its progress in My applications.</p><button className="primary-button" type="button" onClick={() => { window.location.hash = 'applications' }}>View my applications</button></>
            ) : (
              <form className="apply-form" onSubmit={submitApplication}><label>Cover letter (optional)<textarea value={coverLetter} onChange={(event) => setCoverLetter(event.target.value)} maxLength="5000" rows="8" placeholder="Tell the employer why you’re a good fit" /></label><button className="primary-button" type="submit" disabled={submitting}>{submitting ? 'Submitting…' : 'Submit application'}</button></form>
            )}
          </aside>
        </div>
      )}
    </section>
  )
}

function JobsPage({ jobs, importedJobs, onNavigate, onActivityChange }) {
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
    if (!job.job_id) { setJobError('More details aren’t available for this external listing.'); return }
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
    if (!job.job_id) { setJobError('External listings can’t be saved.') ; return }
    const jobId = job.job_id
    const nextSaved = !(savedState[jobId] ?? job.is_saved)
    setSavingJobId(String(jobId))
    setJobError('')
    try {
      const response = await fetch(`${apiBaseUrl}/jobs/${jobId}/save`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ saved: nextSaved }) })
      const data = await response.json()
      if (!response.ok) throw new Error(data.error || 'Unable to update saved job.')
      setSavedState((current) => ({ ...current, [jobId]: data.saved }))
      onActivityChange()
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
      setJobMessage(`Application submitted on ${formatDate(data.application.applied_at)}.`)
    } catch (requestError) { setJobError(requestError.message) }
  }
  return (
    <>
      <PageHeader title="Find jobs" description="Search open roles by title, company or keyword." />
      <section className="detail-section">
      <SearchForm label="Search jobs" value={searchTerm} onChange={setSearchTerm} onSubmit={searchJobs} placeholder="Job title, company or keyword" />
      {jobMessage && <div className="success-banner" role="status">{jobMessage}</div>}
      {jobError && <div className="error-banner" role="alert">{jobError}</div>}
      {!jobs.length && importedJobs.length > 0 && <p className="import-note">These listings come from an external source. You can apply for and save jobs published on Talentra.</p>}
      {visibleJobs.length > 0 && (
        <div className="job-list">
          {visibleJobs.map((job) => jobs.length
            ? <JobCard key={job.job_id} job={job} isSaved={savedState[job.job_id] ?? job.is_saved} hasApplied={appliedState[job.job_id] ?? job.has_applied} onOpen={openJob} onSave={saveJob} saving={savingJobId === String(job.job_id)} />
            : <JobCard key={job.import_id} job={job} imported />)}
        </div>
      )}
      {!visibleJobs.length && (submittedSearch
        ? <EmptyState icon="search" title="No jobs match your search" text="Try a different job title, company or keyword." action="Clear search" onAction={() => { setSearchTerm(''); setSubmittedSearch(''); setRemoteJobs(null) }} />
        : <EmptyState icon="briefcase" title="No jobs available" text="New jobs will appear here when employers publish them." />)}
      {selectedJob && <div className="job-detail-panel"><div className="job-detail-header"><div><h3>{selectedJob.job_title}</h3><p className="muted">{selectedJob.organisation_name || selectedJob.company} · {selectedJob.location_text || selectedJob.location || 'Flexible location'}</p></div><button className="icon-button" type="button" aria-label="Close job details" onClick={() => setSelectedJob(null)}><Icon name="close" /></button></div><JobFacts job={selectedJob} showMissing /><p className="job-description">{selectedJob.job_description || selectedJob.description || 'No description was provided for this role.'}</p>{selectedJob.job_id && !(selectedJob.has_applied || appliedState[selectedJob.job_id]) && <form className="apply-form" onSubmit={applyToJob}><label>Cover letter <textarea value={coverLetter} onChange={(event) => setCoverLetter(event.target.value)} maxLength="5000" rows="4" placeholder="Tell the employer why you are a good fit (optional)" /></label><button className="primary-button" type="submit">Apply to this job</button></form>}{selectedJob.job_id && <button className="secondary-button" type="button" onClick={() => saveJob(selectedJob)} disabled={Boolean(savingJobId)}>{(savedState[selectedJob.job_id] ?? selectedJob.is_saved) ? 'Remove saved job' : 'Save job'}</button>}</div>}
      </section>
    </>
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
    <>
      <PageHeader title="Companies" description="Explore employers hiring on Talentra." />
      <section className="detail-section">
        <SearchForm label="Search companies" value={searchTerm} onChange={setSearchTerm} onSubmit={searchCompanies} placeholder="Company name or industry" />
        {listedCompanies.length ? (
          <div className="company-grid">{listedCompanies.map((company) => <CompanyCard key={company.organisation_id} company={company} onExplore={() => onNavigate('jobs')} />)}</div>
        ) : (
          <EmptyState icon="building" title="No companies found" text="Try a different company name or industry." />
        )}
      </section>
    </>
  )
}

function SavedJobsPage({ savedJobs, onNavigate }) {
  return (
    <>
      <PageHeader title="Saved jobs" description="Jobs you’ve saved to come back to." />
      <section className="detail-section">
        {savedJobs.length ? (
          <div className="job-list">{savedJobs.map((job) => <JobCard key={job.job_id} job={job} onOpen={() => onNavigate(`job/${job.job_id}`)} />)}</div>
        ) : (
          <EmptyState icon="bookmark" title="No saved jobs yet" text="Save jobs you’re interested in and they’ll appear here." action="Find jobs" onAction={() => onNavigate('jobs')} />
        )}
      </section>
    </>
  )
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
    <>
      <PageHeader title="Import review" description="Approve imported companies and jobs before they go live.">
        <button className="secondary-button" type="button" onClick={processBulk} disabled={bulkBusy}>{bulkBusy ? 'Processing…' : isCompanies ? 'Approve next 1,000 companies' : 'Publish next 1,000 jobs'}</button>
      </PageHeader>
      <section className="detail-section">
      <div className="review-tabs" role="tablist" aria-label="Import type"><button className={isCompanies ? 'review-tab active' : 'review-tab'} type="button" onClick={() => changeType('companies')}>Companies {isCompanies && <span>{reviewData.total.toLocaleString()}</span>}</button><button className={!isCompanies ? 'review-tab active' : 'review-tab'} type="button" onClick={() => changeType('jobs')}>Jobs {!isCompanies && <span>{reviewData.total.toLocaleString()}</span>}</button></div>
      <SearchForm label={`Search ${reviewType}`} value={search} onChange={setSearch} onSubmit={(event) => { event.preventDefault(); setOffset(0); setSubmittedSearch(search.trim()) }} placeholder={isCompanies ? 'Company, industry or city' : 'Job, company or location'} />
      {error && <div className="error-banner">{error}</div>}
      {bulkMessage && <div className="success-banner">{bulkMessage}</div>}
      {loading ? <div className="review-loading">Loading review queue…</div> : reviewData.items.length ? <div className="review-list">{reviewData.items.map((item) => { const id = isCompanies ? item.organisation_id : item.job_requirement_id; return <article className="review-card" key={id}><div className="review-card-copy"><div className="review-card-heading"><strong>{isCompanies ? item.organisation_name : item.job_title}</strong><StatusBadge status={isCompanies ? 'PENDING' : 'DRAFT'} /></div>{isCompanies ? <p>{item.industry || 'Industry not provided'} · {item.city || 'Location not provided'}{item.employee_count ? ` · ${item.employee_count} employees` : ''}</p> : <p>{item.organisation_name} · {item.location_text || 'Location not provided'}{formatSalary(item) && ` · ${formatSalary(item)}`}</p>}<small>Source ID: {isCompanies ? item.source_company_id : item.source_job_id}</small></div><div className="review-actions"><button className="reject-button" type="button" disabled={Boolean(actionId)} onClick={() => reviewItem(item, 'reject')}>{actionId === `${reviewType}-${id}` ? 'Working…' : 'Reject'}</button><button className="approve-button" type="button" disabled={Boolean(actionId)} onClick={() => reviewItem(item, 'approve')}>Approve</button></div></article> })}</div> : <EmptyState icon="check" title={submittedSearch ? 'No results' : 'Nothing to review'} text={submittedSearch ? 'Try a different search.' : 'This queue is clear.'} />}
      <div className="review-pagination"><span>Page {currentPage.toLocaleString()} of {totalPages.toLocaleString()}</span><div><button className="secondary-button" type="button" disabled={offset === 0 || loading} onClick={() => setOffset(Math.max(offset - pageSize, 0))}>Previous</button><button className="secondary-button" type="button" disabled={offset + pageSize >= reviewData.total || loading} onClick={() => setOffset(offset + pageSize)}>Next</button></div></div>
      </section>
    </>
  )
}

function StatCard({ label, value, note }) { return <article className="stat-card"><span>{label}</span><strong>{value}</strong><small>{note}</small></article> }

function NavItem({ active, onClick, icon, label }) { return <button className={`nav-item ${active ? 'active' : ''}`} type="button" aria-current={active ? 'page' : undefined} onClick={onClick}><Icon name={icon} />{label}</button> }

function PageHeader({ title, description, children }) {
  return (
    <div className="page-header">
      <div><h1>{title}</h1><p className="muted">{description}</p></div>
      {children}
    </div>
  )
}

const statusTones = {
  APPLIED: 'info', SHORTLISTED: 'warning', INTERVIEWED: 'warning', OFFERED: 'success', JOINED: 'success', REJECTED: 'danger',
  PENDING: 'warning', DRAFT: 'warning', PUBLISHED: 'success', CANCELLED: 'danger',
}
function StatusBadge({ status }) { return <span className={`badge ${statusTones[status] || ''}`}>{formatCode(status)}</span> }

function SearchForm({ label, value, onChange, onSubmit, placeholder }) {
  return (
    <form className="search-box" role="search" onSubmit={onSubmit}>
      <div className="search-field"><Icon name="search" /><input aria-label={label} value={value} onChange={(event) => onChange(event.target.value)} placeholder={placeholder} /></div>
      <button className="primary-button" type="submit">Search</button>
    </form>
  )
}

function UserApplicationRow({ row }) {
  return (
    <div className="activity-row">
      <div><strong>{row.job_title}</strong><small>{row.organisation_name}</small></div>
      <div className="activity-meta"><StatusBadge status={row.status} /><small>{formatDate(row.applied_at)}</small></div>
    </div>
  )
}

function JobFacts({ job, showMissing = false }) {
  const location = job.location_text || job.location
  const salary = formatSalary(job)
  const type = [job.work_type, job.employment_type].filter(Boolean).map(formatCode).join(' · ')
  if (!location && !type && !salary && !showMissing) return null
  return (
    <div className="job-facts">
      {(location || showMissing) && <span><Icon name="pin" size={15} />{location || 'Location not specified'}</span>}
      {type && <span><Icon name="briefcase" size={15} />{type}</span>}
      {(salary || showMissing) && <span className={salary ? 'salary' : ''}>{salary || 'Salary not disclosed'}</span>}
    </div>
  )
}

function JobCard({ job, imported = false, onOpen, onSave, isSaved = false, hasApplied = false, saving = false }) {
  return (
    <div className="job-card">
      <div className="job-card-main">
        <strong>{job.job_title}</strong>
        <p>{job.organisation_name || job.company}</p>
        <JobFacts job={job} />
      </div>
      <div className="job-card-actions">
        {imported && <span className="badge">External listing</span>}
        {hasApplied && <span className="badge success">Applied</span>}
        {onOpen && <button className="secondary-button" type="button" aria-label={`View details for ${job.job_title}`} onClick={() => onOpen(job)}>View details</button>}
        {onSave && <button className={`save-button ${isSaved ? 'saved' : ''}`} type="button" onClick={() => onSave(job)} disabled={saving} aria-label={isSaved ? 'Remove saved job' : 'Save job'}><Icon name="bookmark" filled={isSaved} /></button>}
      </div>
    </div>
  )
}

function EmptyState({ icon, title, text, action, onAction }) { return <div className="empty-state"><Icon name={icon} size={28} /><strong>{title}</strong><p>{text}</p>{action && <button className="secondary-button" type="button" onClick={onAction}>{action}</button>}</div> }

function ProfileDetail({ icon, title, text }) { return <div className="profile-detail"><Icon name={icon} size={20} /><div><strong>{title}</strong><p>{text}</p></div></div> }

function CompanyCard({ company, onExplore }) {
  const name = company.organisation_name.trim()
  const size = company.employee_count ? `${company.employee_count.toLocaleString()} ${company.employee_count === 1 ? 'employee' : 'employees'}` : ''
  return (
    <div className="company-card">
      <div className="company-heading"><div className="company-logo" aria-hidden="true">{getInitials(name)}</div><strong>{name}</strong></div>
      <p>{[company.industry || formatCode(company.organisation_type), size].filter(Boolean).join(' · ')}</p>
      <button className="text-link" type="button" onClick={onExplore}>Browse jobs</button>
    </div>
  )
}

function FunnelStep({ label, value, max }) { const width = Number(max) ? (Number(value) / Number(max)) * 100 : 0; return <div><div className="funnel-label"><span>{label}</span><strong>{value}</strong></div><div className="funnel-track"><div className="funnel-bar" style={{ width: `${width}%` }} /></div></div> }

export default App
