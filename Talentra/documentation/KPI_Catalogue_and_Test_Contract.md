# Talentra baseline KPI catalogue

## Scope

The official Phase 4 Section 8 KPI definitions were not included in the project inventory. The following catalogue is therefore the explicit baseline contract for the KPIs currently supported by the analytics schema. It must be reconciled with the official docket when supplied.

## KPI definitions

| KPI | Definition | Grain | Source fact | Acceptance rule |
|---|---|---|---|---|
| Application volume | Sum of `application_count` | Date, job, source, application status | `mart_fact_application` | Every fact has `application_count = 1`; aggregation is additive |
| Applied-to-joined conversion | Joined candidates divided by applied candidates, multiplied by 100 | Date, job | `mart_fact_hire_funnel` | Null when applied count is zero; otherwise rounded to two decimals |
| Shortlisted-to-joined conversion | Joined candidates divided by shortlisted candidates, multiplied by 100 | Date, job | `mart_fact_hire_funnel` | Null when shortlisted count is zero; otherwise rounded to two decimals |

## Data-quality requirements

- Date, job and dimension foreign keys must resolve.
- Funnel candidate counts cannot be negative.
- Application facts are unique at `(date_key, candidate_key, job_key, application_source_code)`.
- Current Type-2 dimension rows are unique per source identifier.
- Refresh metadata must record status, source watermark and materialized row count.
- KPI refreshes must be idempotent at the declared grain.

## Implemented artifacts

- `database/010_phase4_notifications_shared_analytics.sql` creates the analytics dimensions, facts and refresh metadata.
- `database/011_hardening_and_kpi_views.sql` creates `mart_kpi_application_volume` and `mart_kpi_hire_funnel_conversion`.
- `tests/kpi_analytics_validation.sql` validates the schema and calculation contract using rollback-only fixtures.

## Still dependent on product approval

Targets, alert thresholds, reporting freshness SLA, retention period, privacy suppression thresholds and any additional official KPIs require business-owner approval.
