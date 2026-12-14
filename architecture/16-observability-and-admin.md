# 16. Observability and administration

## 16.1 Three questions observability must answer

1. **Is the product working right now?** Availability, error rate, latency, queue lag.
2. **Is the product teaching correctly?** Verification failures, disputes, retrieval miss rate, eval scores.
3. **What does it cost, and who is spending it?** Cost per feature, per model, per learner, per day.

Most monitoring stops at question 1. TOVYO's failure mode is silent wrongness, so question 2 is not optional.

## 16.2 Signals

| Layer | Signals | Tool |
|---|---|---|
| Client | Web vitals, JS errors, failed fetches | Vercel Analytics, Sentry |
| Edge | 4xx/5xx rate, blocked requests, cache hit ratio | Vercel |
| API | Request rate, p50/p95/p99, error codes, rate-limit hits | Axiom, Sentry performance |
| Domain | Activation, sessions, attempts, plans generated, disputes | PostHog |
| AI | Calls, tokens, cost, latency, status, fallbacks, circuit state | `ai_usage_events`, Axiom |
| Queue | Depth, wait time, failure rate, retries, dead letters | `job_progress`, admin dashboard |
| Database | Connections, CPU, slow queries, locks, replication lag | Supabase metrics, `pg_stat_statements` |
| Storage | Bytes, egress, failed uploads | Supabase |
| Billing | Webhook success, subscription drift, refunds | `billing.reconcile` metrics |
| Security | Auth failures, break-glass access, cost anomalies | Axiom, alerts |

## 16.3 Logging

- Structured JSON to stdout, shipped to Axiom.
- One log line per request, one per job step, one per AI call.
- Fields required: `ts`, `level`, `msg`, `requestId`, `route` or `job`, `durationMs`, plus context (`userId` hashed in production).
- Never log: prompt text containing learner documents, full messages, tokens, signed URLs, payment data.
- Log levels: `debug` off in production, `info` for state changes, `warn` for recoverable issues, `error` for failures that need a human.
- Sampling: 100% of errors, 10% of successful AI calls at S1+, 100% of billing events.

## 16.4 Tracing

- Sentry performance: a trace per request, with spans for auth, database query, retrieval, AI call, validation.
- 10% of requests sampled; 100% of slow requests over 2 s.
- Trace id equals `requestId` so a user report can be traced end to end.
- Worker jobs create a trace per job and a span per step.

## 16.5 Metrics that page a human

| Alert | Condition | Severity |
|---|---|---|
| API error rate | > 5% over 5 min | Page |
| Tutor failure rate | > 10% over 10 min | Page |
| Database connections | > 80% of limit for 5 min | Page |
| Queue lag | `marking` or `ingest` wait p95 > 5 min | Page |
| Payment webhook failures | > 3 in 15 min | Page |
| Auth failure spike | > 3× baseline for 10 min | Page |
| Cost anomaly | Single user > $2/day, or total > 2× daily budget | Page |
| Certificate expiry | < 14 days | Ticket |
| Backup failure | Missing daily backup | Page |
| Verification failure rate | > 5% of generated items | Ticket |
| Retrieval miss rate | > 25% on golden set | Ticket |
| Disk/storage | > 80% | Ticket |

Rules: every page has a runbook link and an owner. An alert without a runbook is deleted or given one.

## 16.6 Dashboards

**Product health** (daily): active learners, sessions, activation rate, week-2 retention, items answered, disputes, readiness reports generated.

**AI quality** (daily): calls by task, verification pass rate, fallback rate, refusal count, citation validity, eval scores per prompt version.

**Cost** (daily): spend by feature and model, cost per active learner, cost per paying learner, top 10 spenders, free-tier cost per user against the $0.15 target.

**Queue** (live): depth per queue, oldest waiting job, failure count, dead letters.

**Billing** (daily): MRR, new and churned subscribers, failed payments, refunds, reconciliation differences.

**Security** (live): auth failures, rate-limit hits, break-glass sessions, unusual data access.

## 16.7 The admin surface

One admin area, role-gated, server-rendered, with a persistent audit trail. It is a tool for a small team, not a second product.

### Users

- Search by email, id, or subscription id.
- View profile, plan, entitlements, usage counters, recent AI cost, recent errors.
- Actions: reset password email, change plan (with reason), grant a promo entitlement, refund, suspend, delete.
- Every action requires a reason and writes to `audit_log`.
- Document text is not visible to support. Admin can see page counts, types and warnings, not content, unless a break-glass session is opened with a written reason and a 60-minute limit.

### Content

- Review queue for generated items flagged by verification, learner disputes, and reported content.
- Edit a question, rubric, or lesson block; the edit creates a new version and records the reviewer.
- Publish or unpublish an exam analysis page.
- Takedown a document with a rights complaint, with a template response.

### AI operations

- Prompt versions: view, diff, activate, roll back.
- Eval results per prompt version and per suite.
- Model routing table, with cost and latency per model.
- Circuit breaker state and manual override.
- Per-feature cost budgets.

### Platform health

- Queue depth and dead letters, with retry and cancel.
- Recent failed jobs with payload summary and error.
- Feature flags with rollout percentage.
- Database slow query list.
- Recent webhooks and their processing state.

### Audit

- Query by actor, action, target, date.
- Export to CSV for a compliance request.
- Immutable: no route to edit or delete audit rows.

## 16.8 Admin security

| Control | Requirement |
|---|---|
| Access | `admin` role only; MFA required; session 8 h maximum |
| Least privilege | Support sees billing and usage, not content |
| Break-glass | Time-boxed, reason required, visible to the affected learner |
| Rate limits | Sensitive actions (refund, delete, plan change) limited to 20 per hour per admin |
| Audit | Every mutation writes actor, before, after, reason, request id |
| Separation | No admin route reachable from the learner UI; separate navigation |
| Offboarding | One command revokes roles and sessions, recorded in the audit log |

## 16.9 Runbooks required before launch

| Runbook | Trigger |
|---|---|
| AI provider outage | Circuit open, 503 spike |
| Queue backlog | Lag alert |
| Database failover | Connection errors, read-only mode |
| Suspected data breach | Any alert flagged as security |
| Payment drift | Reconciler mismatch |
| Cost spike | Budget alert |
| Bad prompt deployed | Eval regression or dispute spike |
| Document pipeline failure | Ingest failure rate |
| Account deletion stuck | Erasure job failure |

Each runbook: symptoms, immediate checks, mitigation, escalation, and a post-mortem template.

## 16.10 What is not instrumented yet

- No real-user monitoring beyond web vitals.
- No synthetic checks for the tutor flow (needed: a canary account that runs one scripted session every 15 minutes).
- No per-tenant tracing for institutions (not needed at MVP).
- No anomaly detection beyond fixed thresholds.
