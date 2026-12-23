const codeLabels = { ON_SITE: 'On-site' }

// Turns database codes such as FULL_TIME into "Full time"; other text is left as it is.
export function formatCode(code) {
  if (!code) return ''
  if (codeLabels[code]) return codeLabels[code]
  if (!/^[A-Z_]+$/.test(code)) return code
  const words = code.replaceAll('_', ' ').toLowerCase()
  return words.charAt(0).toUpperCase() + words.slice(1)
}

function formatAmount(amount) {
  return Number(amount).toLocaleString('en-US', { maximumFractionDigits: 2 })
}

export function formatSalary(job) {
  const min = Number(job.salary_min_amount) > 0 ? formatAmount(job.salary_min_amount) : ''
  const max = Number(job.salary_max_amount) > 0 ? formatAmount(job.salary_max_amount) : ''
  if (!min && !max) return job.salary_range || ''
  let range = min || max
  if (min && max && min !== max) range = `${min}–${max}`
  else if (min && !max) range = `From ${min}`
  else if (max && !min) range = `Up to ${max}`
  return job.salary_currency_code ? `${job.salary_currency_code} ${range}` : range
}

export function formatDate(value) {
  return new Date(value).toLocaleDateString(undefined, { day: 'numeric', month: 'short', year: 'numeric' })
}

export function getInitials(name) {
  const words = (name || '').replace(/[^\p{L}\p{N}\s]/gu, '').trim().split(/\s+/).filter(Boolean)
  return words.slice(0, 2).map((word) => word[0]).join('').toUpperCase() || '–'
}

// resumeCount is null until it is known, and is then left out of the calculation.
export function getProfileCompletion(profile, resumeCount) {
  const items = [
    ['full name', profile?.full_name],
    ['preferred name', profile?.preferred_name],
    ['phone number', profile?.phone_number],
    ['headline', profile?.professional_headline],
    ['summary', profile?.professional_summary],
  ]
  if (resumeCount !== null) items.push(['resume', resumeCount > 0])
  const missing = items.filter(([, value]) => !value).map(([label]) => label)
  return { percent: Math.round(((items.length - missing.length) / items.length) * 100), missing }
}
