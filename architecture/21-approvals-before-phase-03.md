# 21. Decisions required before Phase 03

Nine decisions. Each one changes the build. Each has a recommendation, an alternative, and a list of documents that must change if it is reversed.

## D-01 — Launch scope: one exam, one subject family, 18+

**Recommendation:** approve. Maths and physical sciences, one university-level exam plus one Indian exam, 18+, English only.

**Alternative:** two exams and two subject families at launch.

**Why it matters:** the document pipeline, the golden set, item verification and QA all cost per exam. Two exams at launch roughly doubles the non-code work, which is the real constraint.

**Changes if reversed:** [01](01-phase-01-review.md) scope tables, [09](09-rag-and-document-processing.md) corpus plan, [20](20-mvp-cost-and-scaling-roadmap.md) QA cost.

---

## D-02 — Technology stack, as specified

**Recommendation:** approve Next.js 15, TypeScript, Drizzle, Supabase (Postgres, Auth, Storage), pg-boss, Fly.io worker, Upstash Redis, DeepSeek first.

**Alternative:** a dedicated Node API service; Prisma; Neon; BullMQ.

**Why it matters:** this is the shape of every hire, every deploy, and every cost line for two years.

**Changes if reversed:** [02](02-technology-selection.md), [04](04-codebase-architecture.md), [05](05-database-schema.md) migration tooling, [18](18-deployment-and-infrastructure.md).

---

## D-03 — Single region: EU Central (Frankfurt)

**Recommendation:** approve one region for the MVP. India traffic served from the EU, with Indian localisation later.

**Alternative:** India region first, or two regions from launch.

**Why it matters:** it sets latency for the primary market, the GDPR posture, and the cost base.

**Risk if wrong:** India latency feels slow, and India is Phase 01's second market. Measure real latency from three Indian cities during Phase 03 before committing traffic.

**Changes if reversed:** [03 §3.10](03-system-architecture.md), [13](13-security-and-privacy.md) sub-processor table, [18](18-deployment-and-infrastructure.md).

---

## D-04 — AI vendor set: DeepSeek chat, separate embedding provider, one fallback chat provider

**Recommendation:** approve. Two live adapters at V1: DeepSeek plus one fallback. Embeddings from a second vendor.

**Alternative:** DeepSeek only, with embeddings postponed.

**Why it matters:** DeepSeek's public price list contains no embedding model **[VERIFIED]**, so "DeepSeek only" is not possible for a RAG product. Also, a single chat provider means a single outage takes the tutor down.

**Changes if reversed:** [08](08-ai-architecture.md), [09](09-rag-and-document-processing.md) embedding section, [20](20-mvp-cost-and-scaling-roadmap.md) AI costs.

---

## D-05 — Learner model: evidence log plus deterministic mastery, versioned

**Recommendation:** approve. No LLM writes learner state. All state is derived, rebuildable, calibrated.

**Alternative:** an LLM that returns a mastery estimate directly.

**Why it matters:** it is Phase 01's core differentiator and the only way to justify a readiness claim. It is also the most expensive thing to retrofit.

**Changes if reversed:** [10](10-personalization-data.md), [05](05-database-schema.md) evidence and projection tables, [17](17-testing-strategy.md) mastery tests.

---

## D-06 — Security model: RLS everywhere, atomic quotas, no service role in request paths

**Recommendation:** approve, including the cost of RLS tests on every table.

**Alternative:** application-level authorization only, with faster early iteration.

**Why it matters:** a cross-tenant leak at any stage is a company-ending event in education. The retrofitted version of this control is always worse.

**Changes if reversed:** [06](06-auth-and-authorization.md), [13](13-security-and-privacy.md), [05 §5.10](05-database-schema.md), [17 §17.4](17-testing-strategy.md).

---

## D-07 — Billing providers: Stripe plus Razorpay, behind one interface

**Recommendation:** approve. Build billing at V1, not MVP. Design now, implement when there is something to sell.

**Alternative:** Stripe only, with India served by cards.

**Why it matters:** India is the second market and UPI is the payment method there. A late addition to billing touches checkout, tax, invoicing and webhooks.

**Changes if reversed:** [15](15-billing-architecture.md), [05 §5.6](05-database-schema.md) billing tables.

---

## D-08 — Data policy: no training on learner material, EU sub-processors where possible, 30-day erasure

**Recommendation:** approve, and make the AI provider's data terms a launch gate. If DeepSeek's terms do not allow a no-training configuration for our traffic, choose a different chat provider for verified learner material.

**Alternative:** accept provider defaults and disclose them.

**Why it matters:** it is a public promise in Phase 01 §11.5. Breaking it later is worse than a slower launch.

**Changes if reversed:** [13](13-security-and-privacy.md), marketing claims, terms of service.

---

## D-09 — MVP deferrals: no voice, no 3D, no sandbox, no native app, no under-18 accounts

**Recommendation:** approve all five deferrals.

**Alternative:** include voice in the MVP.

**Why it matters:** voice is the most requested "wow" feature and the least necessary for the paid job. It adds streaming audio, latency budgets, and cost per minute. It is correctly a V2 item.

**Changes if reversed:** [02](02-technology-selection.md), [08](08-ai-architecture.md), [12](12-background-jobs.md), [20](20-mvp-cost-and-scaling-roadmap.md).

---

## 21.1 Sign-off table

| # | Decision | Recommendation | Owner | Status |
|---|---|---|---|---|
| D-01 | Launch scope | Approve as specified | Founder | Pending |
| D-02 | Technology stack | Approve as specified | Founder + engineering | Pending |
| D-03 | Single EU region | Approve, with an India latency test first | Founder | Pending |
| D-04 | AI vendor set | Approve three adapters | Founder + engineering | Pending |
| D-05 | Evidence-based learner model | Approve | Founder + product | Pending |
| D-06 | RLS-first security | Approve | Founder + engineering | Pending |
| D-07 | Stripe + Razorpay at V1 | Approve | Founder | Pending |
| D-08 | Data policy and provider terms | Approve, provider terms as a gate | Founder + counsel | Pending |
| D-09 | MVP deferrals | Approve | Founder | Pending |

## 21.2 Phase 03 spikes to run before writing product code

Each spike is time-boxed and has a fail condition. Total: about two weeks.

| Spike | Question | Time | Fail condition |
|---|---|---|---|
| S-1 Ingest reality | Can the pipeline handle 40 real student documents, including scans and slides? | 4 days | More than 20% unusable |
| S-2 Retrieval quality | On 100 golden questions, what is top-5 hit rate? | 3 days | Below 80% |
| S-3 Item quality | Do generated maths and physics items pass verification at 95%? | 3 days | Below 90% |
| S-4 Cost reality | What is the measured cost per learner per week? | 2 days, runs alongside S-1 | Above $0.60/month equivalent |
| S-5 India latency | What is p95 latency from Mumbai, Bengaluru and Delhi to Frankfurt? | 1 day | Above 250 ms |
| S-6 Provider terms | Does the chat provider offer a no-training configuration with written terms? | 3 days, legal | No written assurance |
| S-7 Plan quality | Is a generated plan judged equal to a hand-built plan by 7 of 10 learners? | 4 days | Below 7 of 10 |

If S-1, S-2 or S-3 fails, do not proceed to implementation. Fix the pipeline first; the architecture is fine, the content quality is not.

## 21.3 What Phase 03 can start immediately, once approved

In this order, because each step de-risks the next:

1. Repository, CI, environments, and the Supabase project with migrations for identity and catalog.
2. Document pipeline end-to-end for one exam, behind a feature flag, no UI beyond an internal page.
3. Retrieval plus tutor with citations, evaluated against the golden set.
4. Plan compiler and mastery projection with unit tests on synthetic evidence.
5. Practice engine with numeric and MCQ marking, then the readiness report.
6. Dashboard, weekly report, quotas, and the one paid plan.
7. Onboard 10 users, then 40, as Phase 01's day-90 plan requires.

## 21.4 Closing statement

This architecture is designed to survive the things Phase 01 says will happen: a second exam, a third subject family, a second country, institutions, voice, simulators, and a learner model that is rebuilt several times. It is not designed to be impressive. It is designed so that the first version can ship without a rewrite and the tenth version does not need one either.

Nothing in it has been load tested, benchmarked, or run in production. It is a design, and the spikes in §21.2 are the first honest test of it.
