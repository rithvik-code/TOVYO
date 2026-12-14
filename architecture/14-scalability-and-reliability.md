# 14. Scalability, performance and reliability

## 14.1 Growth model

Phase 01 sets the stages. This document says what breaks at each.

| Stage | Active learners | Paying | Requests/day | AI calls/day | Ingest pages/day | Data size |
|---|---|---|---|---|---|---|
| S0 | 100 | 5 | ~20k | ~5k | ~500 | < 1 GB |
| S1 | 1,000 | 60 | ~250k | ~60k | ~5k | ~10 GB |
| S2 | 10,000 | 600 | ~2.5M | ~600k | ~50k | ~120 GB |
| S3 | 100,000 | 8,000 | ~25M | ~6M | ~500k | ~1.5 TB |
| S4 | 1,000,000 | 80,000 | ~250M | ~60M | ~5M | ~15 TB |

Assumptions: 25 requests per active learner per day, 6 AI calls per learner per day, 5 pages ingested per learner per month **[ASSUMPTION — replace with measured values at S1]**.

## 14.2 What breaks first, at each stage

### S0 — 100 users: nothing breaks
Single Supabase Micro instance, one worker, Vercel functions. Everything is comfortably below limits.
The only real risks are a runaway job and a leaked service key. Both are covered by circuit breakers and secret scanning.

### S1 — 1,000 users: connection exhaustion and queue lag
- **Bottleneck:** Postgres connections. Serverless functions open connections per instance; a burst creates hundreds.
- **Fix:** Supabase connection pooler in transaction mode for the app; direct connection only for migrations and the worker.
- **Bottleneck:** a 300-page ingest blocks the only worker for minutes.
- **Fix:** second worker machine, separate `ingest` and `marking` processes.
- **Metrics to watch:** `pg_stat_activity` count, queue wait p95, function duration p95.

### S2 — 10,000 users: CPU on the database, and AI rate limits
- **Bottleneck:** Postgres CPU from retrieval queries and evidence writes.
- **Fix:** upgrade compute; partition `evidence_events` by month; add covering indexes; move dashboard reads to a materialised view refreshed hourly.
- **Bottleneck:** HNSW index RAM. At ~5 million chunks, the index no longer fits in a small instance.
- **Fix:** compute upgrade first; then `halfvec` to halve index size; then per-curriculum partitioning.
- **Bottleneck:** DeepSeek Pro concurrency (500 **[VERIFIED]**) during exam season.
- **Fix:** route only genuinely hard tasks to Pro, queue bulk work off-peak, keep an emergency second chat provider enabled.
- **Bottleneck:** storage egress on document downloads.
- **Fix:** move documents to Cloudflare R2 or add CDN caching for immutable objects.

### S3 — 100,000 users: single-primary write ceiling and cost visibility
- **Bottleneck:** write throughput on one primary (roughly 5–10k writes/s in practice, far sooner for hot rows).
- **Fix:** read replicas for dashboards and reports; separate the analytics and usage tables to their own schema; archive evidence older than two years; batch snapshot writes.
- **Bottleneck:** support load and refund/dispute volume.
- **Fix:** admin tooling, self-serve billing portal, canned responses, a review queue with SLAs.
- **Bottleneck:** AI spend becomes a top-three cost line.
- **Fix:** per-feature budgets, aggressive caching of shared content, negotiated committed-use pricing, and a hard per-user monthly ceiling.
- **Structural change:** split retrieval into its own service if p95 exceeds 150 ms, and evaluate a dedicated vector store only with measured evidence.

### S4 — 1,000,000 users: sharding and regional deployment
- **Bottleneck:** any single-region Postgres, regardless of size.
- **Fix:** shard by `user_id` hash across 2–8 primaries with a routing layer, or move user-scoped data to a distributed Postgres (Citus, PgDog) or a purpose-built store.
- **Bottleneck:** cross-shard analytics.
- **Fix:** event stream to a warehouse (ClickHouse, BigQuery) for analytics; keep the operational database for user-facing reads only.
- **Bottleneck:** regional latency and data residency for institutions.
- **Fix:** regional deployments (EU, India, US) with data residency, one control plane for routing and billing.
- **Structural change:** services separate at this point because team size demands it, not because the monolith failed.

## 14.3 Caching layers

| Layer | What | TTL | Invalidation |
|---|---|---|---|
| CDN / Next.js static | Public marketing and exam analysis pages | 1 hour–1 day | Revalidate on publish |
| CDN / Next.js ISR | Explore pages | 1 hour | Tag-based revalidation |
| Redis | Rate limit counters | seconds–minutes | TTL |
| Redis | Entitlement snapshot per user | 60 s | On subscription event |
| Redis | Retrieval result cache | 1 hour | On document change |
| Redis | Session-adjacent hot data | 5 min | On write |
| Postgres | Materialised view for dashboards | 15 min | Scheduled refresh |
| Application | Prompt response cache | 24 h | Hash-based, exact match |

Rule: no cache without a key that includes `user_id` where the data is learner-specific. A shared cache key is a data leak.

## 14.4 Performance targets

| Journey | Target p95 | Measured how |
|---|---|---|
| Marketing page load (LCP) | < 1.8 s | Vercel Analytics, field data |
| App shell load | < 2.0 s | Web vitals |
| API read | < 300 ms | Server timing |
| API write | < 500 ms | Server timing |
| Dashboard load | < 800 ms | Server timing |
| Tutor first token | < 2.0 s | Custom span |
| Tutor full answer (300 words) | < 8 s | Custom span |
| Practice item serve | < 400 ms | Server timing |
| Answer submission to mark | < 700 ms | Server timing |
| Retrieval query | < 150 ms | `pg_stat_statements` |
| Document status poll | < 200 ms | Server timing |
| First session to first taught concept | < 12 min | Product analytics |
| Ingest 100 pages | < 90 s | Job duration |
| Weekly report batch (10k users) | < 30 min | Job duration |

These are targets, not results. Nothing here has been measured yet.

## 14.5 Graceful degradation

| Failure | Degraded behaviour |
|---|---|
| AI provider down | Circuit opens; tutor shows a clear message; practice, revision, plans, dashboards and documents still work |
| AI provider slow | Streaming shows a progress state after 3 s; a non-streaming fallback is offered |
| Embedding provider down | Ingest pauses at the embedding stage; documents remain readable via full-text search |
| Redis down | Rate limiting falls back to an in-process limiter with conservative limits; caches bypass to the database |
| Worker down | Jobs queue; UI shows "queued" with an honest wait message |
| Postgres primary failover | Brief errors; retry with backoff; read-only banner if writes fail |
| Storage egress limit | Cached pages still serve; new uploads blocked with a clear message |
| Payment provider down | Existing entitlements continue; checkout shows an unavailable message |

Rule: **the product must never be a blank screen because a third party is down.** Every page has a data-free fallback.

## 14.6 Reliability targets and error budgets

| Stage | Availability target | Monthly downtime budget | Error budget policy |
|---|---|---|---|
| S0–S1 | 99.5% | ~3.6 h | Fix before new features if budget exhausted |
| S2 | 99.8% | ~1.4 h | Same |
| S3+ | 99.9% | ~43 min | Freeze feature work until restored |

Measured on the app's own health checks, not on provider status pages.

## 14.7 Database scaling plan

| Stage | Compute | Storage | Read replicas | Partitions |
|---|---|---|---|---|
| S0 | Micro (shared) | < 1 GB | no | no |
| S1 | Small (2 GB) | 10 GB | no | no |
| S2 | Medium (4 GB) or Large (8 GB) | 50–120 GB | one, for reports | `evidence_events`, `ai_usage_events` by month |
| S3 | XL (16 GB+) | 1.5 TB | two | plus `responses` by month |
| S4 | Sharded or Citus | 15 TB | per shard | per shard |

Supabase's published benchmark is a useful anchor: 1,000,000 vectors at HNSW `m=32, ef_construction=80` on an 8 GB instance gives about 108 ms p95 lookup and 270 queries per second **[VERIFIED — Supabase docs]**. Our target of 150 ms at 5 million chunks therefore needs an XL instance or partitioning, which is a planned cost, not a surprise.

## 14.8 Cost scaling inflection points

| Signal | Action | Cost effect |
|---|---|---|
| Storage egress > $30/month | Move documents to R2 | Saves 80% of egress |
| HNSW RAM pressure | Upgrade compute | +$100–300/month |
| AI spend > $500/month | Negotiate committed use; cache more aggressively | −20–30% |
| Worker CPU saturated | Add machines, then split queues | Linear |
| Support > 0.5 tickets/user/month | Invest in in-app answers | −40% support time |
| Vercel function invocations > plan | Move heavy routes to the worker or a container | Depends |

## 14.9 Load testing

- Scenario: 200 concurrent learners taking practice items, 50 in tutor sessions, 5 ingesting documents.
- Tool: k6, run against a staging environment with a production-shaped database.
- Cadence: before every major release, and before any marketing push.
- Pass criteria: targets in §14.4 hold at 2× the expected peak for the current stage.
- Never load test against production data or production credentials.

## 14.10 What this design does not claim

- No part of this system has been load tested or benchmarked by us.
- The stage thresholds are estimates from general platform limits, not from measurement.
- The sharding design is a direction, not a plan with a schedule.
- Cost per stage is modelled in [20](20-mvp-cost-and-scaling-roadmap.md) and is not verified.
