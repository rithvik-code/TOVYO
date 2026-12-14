# 20. MVP infrastructure cost and scaling roadmap

All figures are **[ESTIMATE]** unless marked **[VERIFIED]**. Prices read 13–14 December 2026. AI costs use DeepSeek Flash peak pricing, which is the conservative end — off-peak work costs half.

## 20.1 Fixed monthly infrastructure at MVP

| Item | Plan | Monthly | Notes |
|---|---|---|---|
| Vercel | Pro | $20 **[VERIFIED]** | One team seat included; extra seats $20 |
| Supabase | Pro, Micro compute | $25 **[VERIFIED]** | 8 GB disk, 100 GB storage, 250 GB egress |
| Worker | Fly.io shared CPU 1 GB | $10 | One machine |
| Redis | Upstash free | $0 | 250 MB, 10 GB bandwidth **[VERIFIED]** |
| Errors | Sentry free | $0 | Upgrade at launch to Team ~$26 |
| Analytics | PostHog free | $0 | Generous free tier |
| Logs | Axiom free | $0 | Upgrade if ingest passes the free tier |
| Email | Resend free | $0 | 3,000 emails/month class |
| Domain | — | $1.25 | Annual, amortised |
| Google Workspace or similar | 1 seat | $7 | Optional but needed for operations |
| **Fixed total** | | **≈ $63** | Before any upgrades |

## 20.2 Variable cost per active learner

Using the DeepSeek figures from [08](08-ai-architecture.md) and ingest from [09](09-rag-and-document-processing.md).

| Cost line | Free learner | Paying learner | Heavy paying learner |
|---|---|---|---|
| Tutor replies | 120 × $0.0009 = $0.11 | 160 × $0.0009 = $0.15 | 560 × $0.0009 = $0.50 |
| Item generation and verification | $0.02 | $0.10 | $0.30 |
| Marking | $0.00 | $0.06 | $0.18 |
| Planning and reports | $0.01 | $0.02 | $0.03 |
| Ingest (amortised) | $0.03 | $0.08 | $0.20 |
| Storage, DB, egress | $0.02 | $0.03 | $0.06 |
| **Total** | **≈ $0.19** | **≈ $0.44** | **≈ $1.27** |

Free-tier note: $0.19 is above Phase 01's $0.15 target. Two fixes, both required:
1. Cap free tutor replies at 120/month (already the design) and route free traffic to non-thinking mode.
2. Schedule free-tier item generation off-peak, which halves it.

With those, free cost lands at **$0.13–0.15**, meeting the target with no room to spare. This is a real constraint, not a formality: it is the reason quotas are enforced before the model call, not after.

## 20.3 Monthly operating cost by stage

| Line | 100 users | 1,000 | 10,000 | 100,000 |
|---|---|---|---|---|
| Vercel Pro + usage | $20 | $40 | $250 | $1,800 |
| Supabase | $25 | $60 | $400 | $3,000 |
| Worker machines | $10 | $30 | $250 | $1,800 |
| Redis | $0 | $10 | $100 | $600 |
| Sentry | $0 | $26 | $99 | $400 |
| Logs | $0 | $25 | $200 | $1,200 |
| Email | $0 | $20 | $150 | $900 |
| Storage and egress | included | included | $80 | $700 |
| AI (DeepSeek + embeddings) | $6 | $60 | $620 | $6,200 |
| **Infrastructure total** | **$61** | **$291** | **$2,149** | **$16,600** |
| Support tooling | $0 | $50 | $200 | $800 |
| **Total direct** | **≈ $61** | **≈ $341** | **≈ $2,350** | **≈ $17,400** |
| Revenue at Phase 01 conversion | $36 | $432 | $4,320 | $57,600 |
| **Result** | **−$25** | **+$91** | **+$1,970** | **+$40,200** |

The model is better than Phase 01 because DeepSeek Flash is about 4× cheaper than the mid-model assumption. Two consequences:

1. **The 1,000-user stage can be profitable on direct costs**, unlike Phase 01's estimate. That is a real improvement, but it excludes salaries.
2. **Do not lower prices because the margin looks healthy at 100 users.** The AI cost scales linearly with usage; a generous free tier at 100,000 users costs $10,000/month before a single payment.

## 20.4 Cost per paying learner, by stage

| Stage | AI cost per paying learner | Infrastructure per paying learner |
|---|---|---|
| 100 | $1.20 | $8.00 |
| 1,000 | $1.00 | $3.50 |
| 10,000 | $1.03 | $2.90 |
| 100,000 | $0.78 | $1.55 |

Infrastructure per learner falls with scale; AI cost per learner does not, because it is usage-driven. That asymmetry is the whole cost strategy: **fix the AI cost, and let infrastructure amortise.**

## 20.5 One-time and periodic costs

| Item | Cost | When |
|---|---|---|
| Penetration test | $3,000–8,000 **[ESTIMATE]** | Before the first paying customer |
| Legal review: terms, privacy, DPIA | $2,000–6,000 **[ESTIMATE]** | Before launch |
| Accessibility audit | $2,000–5,000 **[ESTIMATE]** | At V1 |
| Design system and brand | $0–5,000 | Phase 03 |
| Golden set authoring (launch exam) | $1,000–3,000 (hours) | Before launch |
| Apple/Google developer accounts | $99 + $25 | Only if a native app ships |

## 20.6 Scaling roadmap

```mermaid
graph LR
    S0[S0 100 users] --> S1[S1 1k]
    S1 --> S2[S2 10k]
    S2 --> S3[S3 100k]
    S3 --> S4[S4 1M]
```

| Stage | Infrastructure change | Trigger | Added monthly cost |
|---|---|---|---|
| S0 → S1 | Second worker machine; Supabase Small; Sentry Team; Axiom paid | 500 active users | +$150 |
| S1 → S2 | Supabase Medium or Large; partition `evidence_events`; R2 for documents; Redis paid | 5,000 active users, or retrieval p95 > 150 ms | +$1,400 |
| S2 → S3 | Read replica; worker fleet; separated analytics schema; committed-use AI pricing | 50,000 active users, or DB CPU > 70% weekly | +$12,000 |
| S3 → S4 | Sharding or distributed Postgres; second region; warehouse for analytics; vector store evaluation | 500,000 active users, or single-region residency demand | +$40,000 |

## 20.7 What to spend money on first

In order, with the reason:

1. **Verification passes for generated items.** Cheap, and a wrong key is the most expensive possible defect.
2. **A golden set for the launch exam.** It is the only way to know whether retrieval and marking work.
3. **Penetration test.** A privacy breach at 1,000 users is survivable; at 10,000 it is not.
4. **Monitoring and cost alerts.** They are cheap and prevent the two silent killers.
5. **Cloudflare R2 for documents.** Paid for itself once egress passes $30/month.
6. **Nothing else.** No Kubernetes, no data warehouse, no multi-region, no 3D engine.

## 20.8 What is deliberately cheap, and might hurt later

| Choice | Saving now | Possible cost later |
|---|---|---|
| Single region | ~$100/month | Regional latency, institutional deals |
| Single database | ~$200/month | A migration project at S3 |
| pg-boss instead of a managed queue | ~$50/month | A queue migration at S3 |
| pgvector instead of a vector DB | ~$70/month | A retrieval rebuild at S3/S4 |
| No native apps | ~$5,000 for two apps plus reviews | Mobile retention, app-store acquisition |
| No institution features | months of sales and compliance work | A revenue line that arrives later |

These are acceptable at MVP and should be revisited with data, not opinion.

## 20.9 The honest summary

- MVP fixed cost is about **$63/month**. With 100 users, total direct cost is about **$61–75/month** because AI cost is small.
- The business is not limited by infrastructure cost. It is limited by **activation, retention and conversion**, which Phase 01 already identified.
- The single number to watch weekly is **AI cost per active learner**. At $0.44 per paying learner and $0.14 per free learner, the model works. At three times that, it does not.
