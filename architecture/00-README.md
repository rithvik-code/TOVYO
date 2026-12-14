# TOVYO — Phase 02 Architecture

**Status:** design only. No application code, no database, no deployment exists yet.
**Input:** `blueprint/` (Phase 01, 15 documents).
**Prepared:** 14 December 2026.

## Reading order

| # | Document | What it settles |
|---|---|---|
| [01](01-phase-01-review.md) | Phase 01 review | Requirements, conflicts, dependencies, flagged risks |
| [02](02-technology-selection.md) | Technology selection | Every choice, why, limits, cost, alternatives |
| [03](03-system-architecture.md) | System architecture | Layers, component diagrams, six flow diagrams |
| [04](04-codebase-architecture.md) | Codebase architecture | Monorepo layout, module boundaries, conventions |
| [05](05-database-schema.md) | Database schema | ER diagrams, ~45 tables, indexes, RLS, migrations |
| [06](06-auth-and-authorization.md) | Auth and authorization | Identity, roles, session, three enforcement layers |
| [07](07-learning-domain-model.md) | Universal learning model | How one engine serves maths, code, language, music |
| [08](08-ai-architecture.md) | AI architecture | Provider port, routing, validation, cost control |
| [09](09-rag-and-document-processing.md) | RAG and documents | 15-step pipeline, chunking, citations, permissions |
| [10](10-personalization-data.md) | Personalization data | Evidence vs inference, mastery, scheduling |
| [11](11-api-specification.md) | API specification | All endpoint groups, formats, errors, limits |
| [12](12-background-jobs.md) | Background jobs | Queue, retries, idempotency, progress |
| [13](13-security-and-privacy.md) | Security and privacy | Threat model, controls, GDPR/DPDP notes |
| [14](14-scalability-and-reliability.md) | Scalability | 100 → 1,000,000 users, bottlenecks, targets |
| [15](15-billing-architecture.md) | Billing | Entitlements, atomic quotas, webhooks |
| [16](16-observability-and-admin.md) | Observability and admin | Logs, traces, alerts, admin surfaces |
| [17](17-testing-strategy.md) | Testing | Test types, definition of done, AI evals |
| [18](18-deployment-and-infrastructure.md) | Deployment | Environments, CI/CD, secrets, backup, DR |
| [19](19-adr-log.md) | ADR log | 26 decisions, alternatives rejected |
| [20](20-mvp-cost-and-scaling-roadmap.md) | Cost and scaling | MVP bill, growth stages, what changes when |
| [21](21-approvals-before-phase-03.md) | Approvals | 9 decisions needed before implementation |

## Labels used in this set

- **[VERIFIED]** — read on a vendor or primary source on the date shown.
- **[ESTIMATE]** — arithmetic from verified inputs, with assumptions shown.
- **[ASSUMPTION]** — untested belief. Treat as a risk.
- **[DESIGN]** — our decision. Not tested in production. Do not call it proven.

## The one-paragraph architecture

A TypeScript monorepo: a Next.js 15 web app on Vercel serves pages and a versioned REST API. A separate long-running worker container runs document ingestion, plan generation, and AI batch work from a Postgres-backed queue. Supabase provides Postgres with pgvector, Auth, and private object storage. Every AI call goes through our own provider port, with DeepSeek as the first adapter and two more adapters planned. The learner model is an append-only evidence log plus a derived mastery projection, so AI can never overwrite verified results. Row Level Security enforces tenant isolation in the database itself, not only in application code.

## What this design does not do

- It does not implement billing, only its shape.
- It does not choose the launch exam. That is a Phase 01 decision still open.
- It does not prove performance. Every number here is a design target or an estimate.
- It does not cover Labs, voice, native apps, or institutions beyond interfaces and reserved fields.
