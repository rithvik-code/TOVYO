# 2. Technology selection

Every choice below is reviewed on six points: responsibility, reason, limits, cost, alternatives, and whether it is right for the MVP and for later scale. Prices were read on 13–14 December 2026.

## 2.1 Summary

| Layer | Choice | MVP | Scales to |
|---|---|---|---|
| Web app and API | Next.js 15, React 19, TypeScript, Tailwind | Yes | Yes |
| Language | TypeScript everywhere, strict mode | Yes | Yes |
| Monorepo | pnpm workspaces + Turborepo | Yes | Yes |
| Database | Supabase Postgres 16 + pgvector 0.8 | Yes | Yes, with read replicas and partitioning |
| ORM and SQL | Drizzle ORM + plain SQL migrations | Yes | Yes |
| Auth | Supabase Auth with JWT custom claims | Yes | Yes; SSO at V2 |
| File storage | Supabase Storage, private buckets | Yes | Yes; S3 direct at large scale |
| Queue | pg-boss on Postgres | Yes | Yes to ~10M jobs/month; then dedicated queue |
| Cache and rate limit | Upstash Redis | Yes | Yes |
| Workers | Node 22 container on Fly.io | Yes | Yes, horizontal |
| AI | Own provider port; DeepSeek adapters first | Yes | Yes, multi-provider |
| Embeddings | Separate provider behind the same port | Yes | Yes, re-embeddable |
| Streaming | Server-Sent Events | Yes | Yes |
| Payments | Stripe + Razorpay behind a port | No, designed | Yes |
| Email | Resend | Yes | Yes |
| Errors | Sentry | Yes | Yes |
| Product analytics | PostHog | Yes | Yes |
| Logs | Axiom | Yes | Yes, with sampling |
| CI/CD | GitHub Actions + Vercel + Fly deploy | Yes | Yes |
| Infra as code | Terraform, later; config in repo now | Partial | Yes |
| 3D | Three.js, client only, V3 | No | Yes, isolated |

## 2.2 Frontend

### Next.js 15 with the App Router
- **Responsibility:** routing, server rendering, streaming, API route handlers, image handling.
- **Why:** one deployment for pages and API removes a network hop and a deploy pipeline. Server Components keep AI-written content off the client bundle. Streaming is first-class, which the tutor needs. Vercel deployment is trivial, but the app is not Vercel-locked; it runs on any Node host.
- **Limits:** function duration caps (streaming is fine, long jobs are not); cold starts on rare paths; App Router caching is powerful and easy to get wrong; Server Actions are convenient but make API versioning harder.
- **Cost:** Vercel Pro $20/month base, then usage **[VERIFIED]**. A node host alternative is cheaper only if we accept ops work.
- **Alternatives:** Remix/React Router 7 (good, smaller ecosystem for our needs), SvelteKit (smaller talent pool), plain Vite SPA + separate API (more moving parts, worse SEO for public exam pages).
- **MVP:** yes. **Scale:** yes; the public exam pages move to static generation, which reduces cost sharply.

### React 19 + TypeScript strict
- **Why:** the team's default, best hiring pool, and type safety across client and server is the main defence against API drift.
- **Limits:** React Server Components change mental models; some libraries still assume client rendering.
- **Alternatives:** Vue, Svelte. No reason to take on a smaller ecosystem.
- **Rules:** `strict: true`, no `any` in exported types, `noUncheckedIndexedAccess`, Zod at every boundary.

### Tailwind CSS + shadcn/ui (Radix primitives)
- **Why:** speed of consistent UI; Radix gives accessible primitives (dialog, menu, tabs) that we do not have to build or audit. Copy-in components mean no runtime dependency lock-in.
- **Limits:** utility soup if unmanaged; Radix handles focus and ARIA but not content design.
- **Cost:** $0.
- **Alternatives:** MUI (heavier, themed look), Chakra (runtime CSS), CSS Modules (slower to build).
- **Accessibility note:** WCAG 2.2 AA is a Phase 01 requirement. Radix covers keyboard and focus behaviour. Contrast, text scaling and screen-reader copy remain our work.

### State: TanStack Query + Zustand + URL state
- **Why:** server state belongs in a cache, not in global stores. TanStack Query handles retries, deduplication and streaming invalidation. Zustand covers a few local UI stores (the practice session, the tutor draft). Everything shareable lives in the URL.
- **Limits:** two state tools can confuse; enforce a rule: if it comes from the server, it is TanStack Query; if it is per-screen UI, it is Zustand; if it must survive a refresh, it is the URL or the database.
- **Alternatives:** Redux Toolkit (ceremony for little gain), SWR (fine, less capable for mutations).

### Charts and maths
- **Charts:** Recharts for the readiness and progress views. Small, declarative, accessible enough with aria labels added.
- **Maths:** KaTeX for rendering, not MathJax (faster, smaller). Server-side rendering of KaTeX to avoid layout shift.
- **Limits:** Recharts is weak above ~2,000 points; our series are tiny. KaTeX does not parse input maths; that needs a separate step.

## 2.3 Backend and application

### Next.js route handlers for the synchronous API
- **Responsibility:** CRUD, auth checks, quota checks, streaming tutor responses, webhooks.
- **Why:** colocated with the UI, one type system, one deploy. A separate API service at MVP adds latency and ops with no benefit.
- **Limits:** no long jobs; serverless connection behaviour; per-request cold start cost on rare routes.
- **Alternatives:** a standalone Fastify/NestJS API. Justified only when a second client (native app) or a public API arrives. The API contract is versioned now so the move is a lift-and-shift, not a rewrite.
- **MVP:** yes. **Scale:** yes for reads and streaming; heavy work is already elsewhere.

### REST with OpenAPI, not GraphQL, not tRPC
- **Why:** REST is cacheable at the CDN, easy to document for a future mobile app and institutional integrators, and easy to rate-limit per route. tRPC is faster to write but couples clients to server types, which blocks a native app and a public API.
- **Contract:** Zod schemas are the source of truth; OpenAPI 3.1 is generated from them; typed client is generated from OpenAPI.
- **Versioning:** `/api/v1`. Breaking changes ship as `/api/v2`; additive changes do not bump.
- **Cost:** $0. **Limits:** more boilerplate than tRPC; mitigated by shared schema packages.

### Zod for validation
- **Why:** one schema validates the HTTP body, the form, and the AI structured output. Same library at every boundary.
- **Limits:** runtime cost on very large payloads; deep unions get unreadable.
- **Alternatives:** Yup, Valibot (lighter, smaller ecosystem), io-ts (harder).

### Drizzle ORM
- **Why:** SQL-shaped, typed, no separate query engine, generates plain SQL that we can read and explain. It composes with RLS because we can write raw SQL where needed. Migrations are SQL files we own.
- **Limits:** younger than Prisma; fewer batteries (no built-in seeding UI); some advanced Postgres types need raw SQL.
- **Alternatives:** Prisma (great DX, but a query engine binary, weaker fit with RLS and serverless pooling), Kysely (excellent, less schema tooling), raw `pg`.
- **Decision:** Drizzle for typed queries; raw SQL for analytics, migrations, and policy files. See ADR-004.

### pg-boss for background jobs
- **Why:** a durable queue inside Postgres we already run. No new service, transactional enqueue with the data write (critical for ingest), retries, scheduling, and a dead-letter table.
- **Limits:** polling adds load at very high throughput; Postgres queue tables need vacuum discipline; not ideal above roughly 10 million jobs/month without tuning.
- **Cost:** $0 incremental.
- **Alternatives:** BullMQ + Redis (fast, needs Redis and more moving parts), Inngest or Trigger.dev (managed, excellent DX, vendor lock-in and per-run pricing), SQS (durable, AWS-shaped, more wiring).
- **Decision:** pg-boss at MVP. Revisit at 10k users if queue latency or load becomes visible. See ADR-009.

### Worker service on Fly.io
- **Why:** long jobs (OCR, 300-page PDFs, 40-item generation, weekly reports) exceed serverless limits. A container gives predictable memory for OCR and PDF parsing, and can scale by machine count.
- **Limits:** another deployment target; Fly.io regional availability; we own the process supervision.
- **Cost:** one shared-CPU 512 MB machine runs about $5–7/month; a 1 GB machine about $10–14 **[ESTIMATE from Fly list prices]**.
- **Alternatives:** Railway (simpler, similar cost), Render, AWS ECS (more control, more work), Supabase Edge Functions (too short a runtime for OCR).
- **MVP:** yes. **Scale:** add machines per queue; split queues into separate processes before splitting services.

## 2.4 Data layer

### Supabase Postgres 16
- **Responsibility:** all relational data, the evidence log, mastery projections, quotas, entitlements, job queue.
- **Why:** managed Postgres with the extensions we need (pgvector, pg_trgm, pgcrypto), connection pooling, backups, and a mature client ecosystem. One database is a real advantage at this stage: transactions across learning state and evidence are trivial, and there is one place to reason about consistency.
- **Limits:** single primary write node; vertical scaling steps; storage and egress costs past the included amounts; no built-in read replicas on the base Pro plan.
- **Cost:** Pro from $25/month with 8 GB disk, 100 GB storage, 250 GB egress, and $10 of compute credit **[VERIFIED]**. Compute upgrades cost more; a Small instance is about $30/month net of credit **[VERIFIED via plan calculator reporting]**.
- **Alternatives:** Neon (branching, serverless, good), RDS (more control, more ops), PlanetScale (MySQL, no pgvector), self-hosted (no).
- **MVP:** yes. **Scale:** read replicas, partitioning by course, and eventually a separate analytics store.

### pgvector 0.8 with HNSW
- **Why:** vectors live next to the rows they belong to. Filtering by `course_id` and `user_id` happens in the same query, which is exactly the permission requirement. No second system to keep in sync.
- **Limits:** HNSW needs its index in RAM to stay fast. Supabase's own published figures show 1,000,000 vectors at about 108 ms p95 on an 8 GB instance **[VERIFIED — Supabase docs]**. Selective filters need iterative scans or recall drops.
- **Cost:** included in the database, plus RAM.
- **Alternatives:** Pinecone, Qdrant, Weaviate (better at very large corpora, but add a sync problem and a second permission model — a security risk, not just a cost).
- **Decision:** pgvector at MVP and to at least 10 million chunks. Revisit at 50 million or when p95 retrieval exceeds 150 ms. See ADR-010.

### Drizzle + SQL migrations, applied with the Supabase CLI
- **Why:** migrations are reviewed SQL; RLS policies live in the same files as the tables they protect.
- **Rules:** forward-only migrations; every migration tested against a branch database; destructive changes require a two-step deploy (add column, backfill, then remove).

### Supabase Storage
- **Why:** private buckets, signed URLs, per-object policies, and no extra vendor. 100 GB included on Pro **[VERIFIED]**.
- **Limits:** large file uploads need direct-to-storage upload with signed URLs to avoid passing 200 MB through a function; egress is billed.
- **Alternatives:** S3 + CloudFront (cheaper at volume, more setup), Cloudflare R2 (no egress fees, strong candidate at V1).
- **Decision:** Supabase Storage at MVP. Move to R2 when egress passes about $30/month.

### Upstash Redis
- **Responsibility:** rate limiting, short-lived caches (retrieval results, entitlement snapshots), idempotency keys for webhooks.
- **Why:** serverless-friendly, per-request pricing, free tier of 250 MB and 10 GB bandwidth **[VERIFIED]**. Rate limiting belongs in Redis, not Postgres, because it must be cheap and fast under abuse.
- **Limits:** command pricing can surprise at high volume; 250 MB is small for cache; single-region read latency.
- **Cost:** free at MVP; about $10/month for the fixed 250 MB plan if needed **[VERIFIED]**.
- **Alternatives:** Postgres-based rate limiting (cheap but adds write load under attack), Cloudflare rate limiting (edge, less flexible).

## 2.5 Identity

### Supabase Auth
- **Why:** email/password, magic links, OAuth, email verification, password recovery, session refresh, and JWTs that Postgres can verify directly for RLS. Building this ourselves is weeks of security-sensitive work.
- **Limits:** customisation of flows is limited; MFA and SSO are paid/enterprise features; migrating away later requires a password reset for all users.
- **Cost:** included; 100,000 monthly active users on Pro **[VERIFIED]**.
- **Alternatives:** Clerk (better UX, more expensive per user), Auth.js (free, more work, no built-in RLS integration), Cognito (cheap, poor DX).
- **Decision:** Supabase Auth at MVP, with a custom access token hook that injects `role` and `plan` claims. See ADR-005.

## 2.6 AI

### Own provider port, DeepSeek first
- **Why:** Phase 01 requires provider independence, model routing and per-call cost attribution. Direct SDK calls scattered in features make that impossible.
- **DeepSeek facts [VERIFIED, 14 Dec 2026]:** two models, `deepseek-flash` (V4.1-Flash-1017, 1M context, 384K max output, image input, JSON output, tool calls) and `deepseek-v4-pro` (text only). Prices per million tokens, peak: Flash $0.30 input / $0.006 cache hit / $1.20 output; Pro $1.32 / $0.044 / $3.96. Off-peak is half. Peak is 01:00–04:00 and 06:00–10:00 UTC on weekdays. No batch API. Concurrency limits: 2,500 (Flash), 500 (Pro).
- **Limits:** no embeddings model in the public price list; concurrency caps; a cache hit only applies to a prefix match, so prompt order matters; regional latency from India and Europe is generally good but unmeasured by us **[ASSUMPTION]**.
- **Alternatives:** OpenAI, Anthropic, Gemini, Mistral, Qwen, self-hosted open weights (V3 consideration for privacy-sensitive institutions).
- **Decision:** DeepSeek for chat and generation, a second provider for embeddings, and a third chat provider wired but disabled until the eval suite can compare them. See ADR-007 and ADR-021.

### Embeddings: second provider from day one
- **Why:** retrieval quality is the product. A single-vendor design that cannot embed is not a design.
- **Options:** OpenAI `text-embedding-3-small` at $0.02 per million tokens **[VERIFIED]**; a multilingual model if we add languages; a self-hosted model at volume.
- **Cost:** negligible at MVP. 1,000,000 tokens of documents costs about $0.02.
- **Limit:** changing embedding models changes the vector space, so a re-embed job must exist from day one. Store `embedding_model` and `embedding_dim` on every chunk.

### Streaming with Server-Sent Events
- **Why:** one-way token streaming, works through proxies and Vercel, trivial to resume-check, no sticky sessions. WebSockets are for bidirectional real-time, which we do not need until voice or study groups.
- **Limits:** no client-to-server messages mid-stream; some corporate proxies buffer SSE (mitigated with a heartbeat comment).

## 2.7 Supporting services

| Need | Choice | Why | Cost | Alternative |
|---|---|---|---|---|
| Transactional email | Resend | Clean API, React email templates, good deliverability | Free tier, then ~$20/mo **[ESTIMATE]** | Postmark, SES |
| Error tracking | Sentry | Stack traces, release tracking, performance spans | Free tier, Team ~$26/mo **[ESTIMATE]** | Better Stack, Rollbar |
| Product analytics | PostHog | Funnels, cohorts, session replay, feature flags in one | Free tier generous | Amplitude, Mixpanel |
| Logs | Axiom | Cheap ingest, SQL query, Vercel integration | Free tier, then usage | Better Stack, Datadog (expensive) |
| Uptime | Better Stack or Vercel checks | Simple synthetic checks | $0–10 | Pingdom |
| Payments | Stripe + Razorpay | Global cards and subscriptions; India UPI and cards | 2.9% + $0.30 (Stripe US) **[VERIFIED]**; Razorpay per-market pricing | Paddle (merchant of record, handles tax) |
| File scanning | ClamAV in the worker | Free, no data leaves our infrastructure | $0 (CPU) | VirusTotal API, Cloudmersive |
| CI/CD | GitHub Actions | Already on GitHub | Free tier, then minutes | CircleCI |

## 2.8 Deliberately not chosen

| Technology | Why not now |
|---|---|
| Microservices | A team of 2–5 cannot operate 8 services. A modular monolith gives the same boundaries without the network. See §4.3 |
| GraphQL | Solves client-driven over-fetching we do not have. Adds complexity to caching, rate limits and permissions |
| Kubernetes | No workload here needs it at MVP. Fly machines and Vercel cover the need |
| Kafka or a message bus | Job volume is thousands per day, not millions per second |
| A dedicated vector database | Adds a second permission model and a sync problem. pgvector is enough to 10M chunks |
| A separate search engine | Full-text search in Postgres is enough for MVP; adding Elasticsearch or Typesense is premature |
| Prisma | Good tool, weaker fit with RLS-first design and serverless pooling |
| Redis as primary queue | Two stores to keep consistent; pg-boss gives transactional enqueue |
| Three.js at MVP | No 3D in MVP scope. Client-only dynamic import when V3 starts |
| Native mobile app | Web-first per Phase 01. The API is designed for a future client |
| Self-hosted LLM | Cost and quality are worse than the API at our volume; keep the port ready |

## 2.9 Cost summary at MVP

| Item | Monthly |
|---|---|
| Vercel Pro | $20 |
| Supabase Pro, one project on Micro | $25 |
| Worker on Fly.io, one 1 GB machine | $10–14 |
| Upstash Redis, free tier | $0 |
| Sentry, free tier | $0 |
| PostHog, free tier | $0 |
| Axiom, free tier | $0 |
| Resend, free tier | $0 |
| Domain | ~$1.25 |
| **Fixed total** | **≈ $57–61** |
| AI variable at 100 active users | $5–15 |
| **Total** | **≈ $62–76/month** |

Full model in [20](20-mvp-cost-and-scaling-roadmap.md).
