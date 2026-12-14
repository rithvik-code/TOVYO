# 19. Architecture decision log

Each entry: what we decided, what we rejected, and what it costs us. "Revisit" states the condition that would change the decision.

## ADR-001 — Modular monolith over microservices
**Decision:** one Next.js app, one worker, one repository, strict internal packages.
**Rejected:** microservices; separate API service.
**Consequence:** simpler deploys, one database, one failure domain. Extraction later is possible because module boundaries are enforced in code.
**Revisit:** when a specific component crosses a measured threshold, or the team exceeds ~15 engineers.

## ADR-002 — Next.js 15 App Router for web and API
**Decision:** pages and route handlers in one deployment.
**Rejected:** SPA + separate API; Remix; SvelteKit.
**Consequence:** one type system, streaming built in, static generation for public pages. App Router caching must be taught, not assumed.
**Revisit:** if a native client needs an independent API cadence, extract the API.

## ADR-003 — REST with OpenAPI over tRPC or GraphQL
**Decision:** versioned REST at `/api/v1`, Zod as the source of truth.
**Rejected:** tRPC (couples clients to server types), GraphQL (complexity without a need).
**Consequence:** more boilerplate, better long-term client compatibility and documented integrator surface.
**Revisit:** never for the public API; tRPC may be added internally for the web app only if boilerplate becomes a real cost.

## ADR-004 — Drizzle ORM plus reviewed SQL migrations
**Decision:** typed queries, SQL migrations, policies in the same files as tables.
**Rejected:** Prisma, Kysely-only, raw `pg` everywhere.
**Consequence:** readable SQL, direct control of RLS, no query engine binary. Fewer batteries; some advanced types need raw SQL.
**Revisit:** if Drizzle blocks a critical feature; the query layer is thin enough to swap.

## ADR-005 — Supabase for database, auth, and storage
**Decision:** one platform for Postgres, Auth, and object storage in EU Central.
**Rejected:** Neon + Auth.js + S3; RDS; self-hosted.
**Consequence:** fast start, integrated JWT and RLS, included backups and storage. Vendor concentration is a risk; migrations are plain SQL, and storage is S3-compatible.
**Revisit:** at multi-region needs, or if egress or compute pricing becomes uncompetitive.

## ADR-006 — Region: EU Central for the MVP
**Decision:** one region, Frankfurt.
**Rejected:** India region first; multi-region at launch.
**Consequence:** EU data stays in the EU; India latency around 120–160 ms (unmeasured). Two-region operation is a V2 project.
**Revisit:** when India traffic justifies a second region, or when an institution requires residency.

## ADR-007 — Own AI provider port, DeepSeek as first adapter
**Decision:** a typed port, adapters per provider, routing in data, all calls metered.
**Rejected:** direct SDK calls in features; a single-vendor design; a framework that owns the abstraction.
**Consequence:** some extra code; full control of cost, fallback, and prompt versioning.
**Revisit:** never remove the port.

## ADR-008 — Streaming with Server-Sent Events
**Decision:** SSE for tutor output.
**Rejected:** WebSockets; polling for token streams.
**Consequence:** simple, proxy-friendly, serverless-compatible. No bidirectional channel until voice or group study.
**Revisit:** when voice or collaborative features require duplex.

## ADR-009 — pg-boss on Postgres for jobs
**Decision:** queue inside the existing database.
**Rejected:** BullMQ + Redis as the primary queue; Inngest; Trigger.dev; SQS.
**Consequence:** transactional enqueue, no new service, polling load. Migration to a dedicated queue is an interface change, not a rewrite.
**Revisit:** above ~10M jobs/month, or when queue polling visibly loads the primary.

## ADR-010 — pgvector over a dedicated vector database
**Decision:** HNSW indexes in Postgres, filtered by owner and course.
**Rejected:** Pinecone, Qdrant, Weaviate.
**Consequence:** one permission model, no sync problem, RAM-bound scaling. A second vector store would duplicate the authorization surface — a security cost, not just an ops cost.
**Revisit:** above ~10–50M chunks, or retrieval p95 above 150 ms after tuning and partitioning.

## ADR-011 — Chunking: 400–600 tokens, page-bound, kind-aware
**Decision:** idea-level chunks with heading context prepended.
**Rejected:** fixed 1,000-token windows; whole-page chunks; semantic-only splitting.
**Consequence:** better citation precision; more chunks and slightly more embedding cost.
**Revisit:** if the golden set shows recall problems; tune with measured evidence.

## ADR-012 — Hybrid retrieval with reciprocal rank fusion
**Decision:** vector plus full-text, fused, then diversified; rerank optional.
**Rejected:** vector-only; keyword-only; a hosted retrieval service.
**Consequence:** better recall on identifiers and formulas; two queries per retrieval.
**Revisit:** add a cross-encoder reranker when the golden set shows a measurable gain.

## ADR-013 — Evidence log plus rebuildable mastery projection
**Decision:** append-only `evidence_events`; `topic_mastery` derived and versioned.
**Rejected:** mutable mastery rows updated by AI; a model that returns mastery as JSON.
**Consequence:** algorithm changes are rebuilds, not migrations; full auditability; slightly more write work per answer.
**Revisit:** never revert; only replace the algorithm behind the same interface.

## ADR-014 — Mastery is arithmetic, not an LLM decision
**Decision:** deterministic code computes state and confidence; the model only generates and marks.
**Rejected:** model-assigned mastery.
**Consequence:** stable, testable, calibratable. Less "smart" flexibility.
**Revisit:** never for state; models may inform misconception tags as advisory metadata.

## ADR-015 — Three enforcement layers, including RLS
**Decision:** route guard, domain check, RLS, plus constraints.
**Rejected:** application-only authorization; frontend gating.
**Consequence:** defence in depth; RLS tests are mandatory; some policies need denormalised columns for speed.
**Revisit:** never weaken; policies can be tuned but not removed.

## ADR-016 — Supabase Auth with custom claims
**Decision:** Supabase Auth; role and plan injected by an access-token hook.
**Rejected:** Clerk; Auth.js; custom auth.
**Consequence:** tight RLS integration, no auth build. Limited flow customisation; migration away requires password resets.
**Revisit:** if SSO requirements for institutions arrive, evaluate Supabase SSO first.

## ADR-017 — Entitlements projection, atomic quotas in Postgres
**Decision:** entitlement check service plus `usage_counters` updated in one statement with a limit condition.
**Rejected:** counting after the fact; Redis-only counters (drift risk); UI gating.
**Consequence:** no overspend from concurrency; one extra write per metered action.
**Revisit:** move counters to Redis only if Postgres write load from counters becomes measurable, and keep the database authoritative.

## ADR-018 — DeepSeek Flash as default, Pro as escalation
**Decision:** flash for most tasks, thinking mode on hard turns, Pro for mapping and marking.
**Rejected:** Pro everywhere (cost), flash everywhere (accuracy on high-stakes tasks).
**Consequence:** routing logic and eval per task. Peak/off-peak price difference must be honoured in cost accounting.
**Revisit:** when eval data shows a cheaper model meets the threshold for a task.

## ADR-019 — Embeddings from a second provider
**Decision:** a separate embedding provider behind the same port, with model and dim stored per chunk.
**Rejected:** waiting for a DeepSeek embedding model; local embedding only.
**Consequence:** an extra vendor and a re-embed capability from day one; avoids a dead end.
**Revisit:** adopt a multilingual embedding model when a second language ships; re-embed is a job.

## ADR-020 — Prompt versions in the database, activated by eval
**Decision:** prompts are data with versions, eval scores, and an activation flag.
**Rejected:** prompts in code; prompts edited in a vendor dashboard.
**Consequence:** auditable answers, safe rollback, eval gating. Slightly slower iteration.
**Revisit:** no.

## ADR-021 — No embeddings dependency on the chat provider
Covered by ADR-019; listed separately because Phase 01's "DeepSeek only" wording conflicts with it. See [01 §1.4 C1](01-phase-01-review.md).

## ADR-022 — One visible surface, three modes
**Decision:** navigation is Learn, Practice, Progress. Internal modules stay internal.
**Rejected:** seven public modules from Phase 01's first draft.
**Consequence:** simpler IA, shared state, fewer empty screens.
**Revisit:** only when a module has enough depth to justify its own navigation.

## ADR-023 — 18+ at launch, schema ready for guardians
**Decision:** age gate at signup; `guardian_links` and `age_band` exist but are unused.
**Rejected:** all ages at launch with parental consent.
**Consequence:** avoids COPPA-class work for months; loses the school market at MVP, which Phase 01 already deferred.
**Revisit:** V1.5 with a parental consent flow and a written retention policy.

## ADR-024 — Defer Three.js, voice, and sandbox behind interfaces
**Decision:** no 3D, speech, or code execution at MVP; define interfaces so they fit later.
**Rejected:** shipping a demo-friendly Labs feature early.
**Consequence:** less impressive demo, much lower risk and cost.
**Revisit:** V2 for voice, V2/V3 for sandbox, V3 for 3D.

## ADR-025 — Single-region, single-database MVP with a sharding direction
**Decision:** scale vertically first; partition the two growth tables; shard only at measured limits.
**Rejected:** pre-emptive sharding; multi-region from day one.
**Consequence:** cheapest path to launch; a future migration project is accepted and planned.
**Revisit:** at S3–S4 thresholds in [14](14-scalability-and-reliability.md).

## ADR-026 — Job progress by polling, not websockets
**Decision:** poll every 2 s while a document page is open.
**Rejected:** realtime channels; SSE for job progress.
**Consequence:** simple, cacheable, no connection state. Slightly more requests.
**Revisit:** if progress UX needs sub-second updates, or realtime collaboration arrives.

## Summary table

| ADR | Decision | Reversible? | Changes if |
|---|---|---|---|
| 001 | Modular monolith | Yes, expensive | Team > 15, measured threshold |
| 002 | Next.js | Yes, expensive | Native client cadence |
| 003 | REST + OpenAPI | Yes | — |
| 004 | Drizzle | Yes, cheap | Feature blocker |
| 005 | Supabase | Yes, expensive | Pricing or residency |
| 006 | EU Central region | Yes, costly | India scale or institution requirement |
| 007 | AI port | No | — |
| 008 | SSE | Yes | Voice, collaboration |
| 009 | pg-boss | Yes, moderate | Queue volume |
| 010 | pgvector | Yes, expensive | Retrieval latency |
| 011 | Chunking | Yes, re-embed | Golden-set recall |
| 012 | Hybrid retrieval | Yes | Eval evidence |
| 013 | Evidence + projection | No | — |
| 014 | Deterministic mastery | No | — |
| 015 | RLS | No | — |
| 016 | Supabase Auth | Yes, expensive | SSO requirement |
| 017 | Atomic quotas | No | — |
| 018 | Model routing | Yes, data change | Eval results |
| 019 | Second embedding vendor | Yes | Multilingual need |
| 020 | Versioned prompts | No | — |
| 021 | Embeddings from a second vendor | Yes | Multilingual need |
| 022 | Three modes | Yes, cheap | Module depth |
| 023 | 18+ launch | Yes, with compliance work | Family plan |
| 024 | Defer 3D and voice | Yes | V2/V3 |
| 025 | Vertical scaling first | Yes, project | S3/S4 |
| 026 | Polling progress | Yes | Realtime need |
