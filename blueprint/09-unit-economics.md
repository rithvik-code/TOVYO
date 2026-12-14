# 9. Unit economics and operating costs

Every number in this section is an **[ESTIMATE]** built from verified vendor prices and stated assumptions. None of it is measured. Phase 02 must replace these with real telemetry.

## 9.1 Verified input prices (December 2026)

| Item | Price | Source |
|---|---|---|
| Frontier model | $8 input / $40 output per million tokens | [OpenAI pricing](https://developers.openai.com/api/docs/pricing) |
| Mid model | $1 / $5 per Mtok (also $2 / $10 for the tier above) | [OpenAI pricing](https://developers.openai.com/api/docs/pricing) |
| Small model | $0.10 / $0.50 per Mtok | [OpenAI pricing](https://developers.openai.com/api/docs/pricing); Claude Haiku 5.5 at the same list price ([comparison](https://www.vantasoft.com/resources/llm-prices)) |
| Cached input | ~5–10% of input price | same |
| Batch API | 50% of standard | same |
| Embeddings | $0.02 per Mtok (`text-embedding-3-small`) | [comparison](https://somaai.earth/ai-footprint/guides/embedding-api-pricing-compared) |
| Text-to-speech | $4 per 1M characters (Google/AWS standard) to $15 (OpenAI) to $40 (ElevenLabs Turbo) | [voice pricing trackers](https://limithit.com/voice) |
| Speech-to-text | $0.04 per hour (Groq) to $0.18–0.27 per hour (Google/OpenAI) | [STT reference](https://iadecider.com/articles/speech-to-text-reference-2026) |
| Card processing | 2.9% + $0.30; Billing adds 0.7% | [Stripe](https://stripe.com/pricing) |

## 9.2 Cost per unit of learning

Modelled with the mid model unless stated. Assumes 70% of context is cache-hit.

| Unit | Tokens | Cost | Note |
|---|---|---|---|
| One tutor reply (paid tier) | 1,200 fresh in + 2,800 cached + 450 out | **$0.0036** | Cache is the single biggest lever |
| One tutor reply (free tier, small model) | same shape | **$0.0004** | 9× cheaper |
| One 10-reply session (paid) | — | $0.036 | |
| One generated practice item + verification pass | 600 in + 250 out ×2 | $0.003 | Verification is non-negotiable |
| One marked short answer | 800 in + 200 out | $0.0018 | |
| One 100-page document: structure + lesson generation | 60k in / 12k out, batch | **$0.25** | The largest single cost event |
| One 100-page document: embeddings | 60k | $0.0012 | Negligible |
| One minute of voice output | — | $0.009–0.027 | Depends on voice vendor |
| One minute of voice input | — | $0.0007–0.005 | |
| One weekly report | 3k in + 500 out | $0.008 | |

## 9.3 Cost per active learner per month

| Cost line | Free learner | Paying learner (average) | Paying learner (heavy, top 10%) |
|---|---|---|---|
| Tutor dialogue | 120 replies × $0.0004 = $0.05 | 160 × $0.0036 = $0.58 | 560 × $0.0036 = $2.02 |
| Practice generation and marking | $0.02 | $0.38 | $1.10 |
| Planning and replanning | $0.01 | $0.06 | $0.10 |
| Reports | $0.01 | $0.03 | $0.04 |
| Document ingest (amortised) | $0.03 (first month $0.25) | $0.20 | $0.70 |
| Voice (Pro only) | — | $0.35 | $1.20 |
| Storage, database, bandwidth | $0.02 | $0.03 | $0.06 |
| **Total direct variable cost** | **≈ $0.14** | **≈ $1.63** | **≈ $5.22** |
| Revenue (blended, net of fees) | $0 | $7.20 | $13.80 |
| **Gross margin** | negative (by design) | **≈ 77%** | **≈ 62%** |

Key insight: **the free tier costs about 14 cents per user per month, not dollars.** It is affordable. The dangerous cost is a heavy paying user on the frontier model with unlimited volume. That is why the limits are on *volume*, not on features, and why the model must be routed by task.

## 9.4 The four operating scenarios

Assumptions:
- **Free-to-paid conversion:** 5% at 1k users, 6% at 10k, 8% at 100k (rising with product maturity and pricing experiments). **[ASSUMPTION]**
- **Blended net revenue per paying user:** $7.20/month (annual-plan mix included). **[ESTIMATE]**
- **Direct variable cost:** $0.14 per free user, $1.63 per paying user. **[ESTIMATE]**
- **Fixed costs** are hosting, database, vector store, storage, email, monitoring, support and content QA. **Salaries are excluded** and shown separately, because they are the real constraint.

### Scenario A — 100 active users (5 paying)

| Line | Monthly |
|---|---|
| AI and infrastructure variable | $25 |
| Fixed: hosting, DB, storage, email, monitoring | $60 |
| Support | $0 (founder) |
| Payment fees | already netted |
| **Total** | **≈ $85** |
| Revenue (net) | $36 |
| **Operating result** | **−$49/month** |

Purpose of this stage: learning, not earning. A loss of under $100/month is the cheapest possible research budget.

### Scenario B — 1,000 active users (60 paying, 6%)

| Line | Monthly |
|---|---|
| AI and infrastructure variable | $212 |
| Fixed: hosting, DB, vector, storage, email, CDN, monitoring | $300 |
| Support (part-time, outsourced) | $300 |
| **Total** | **≈ $812** |
| Revenue (net) | $432 |
| **Operating result** | **−$380/month** |

Break-even condition: **105 paying users** (10.5% conversion) at this fixed cost. That is above realistic conversion, so this stage must be treated as investment. The lever that matters is fixed cost discipline, not price.

### Scenario C — 10,000 active users (600 paying, 6%)

| Line | Monthly |
|---|---|
| AI and infrastructure variable | $2,240 |
| Fixed: hosting, DB, vector, storage, CDN, email, monitoring | $1,900 |
| Support (2 part-time) | $1,200 |
| Content QA (exam banks, item review) | $1,000 |
| **Total** | **≈ $6,340** |
| Revenue (net) | $4,320 |
| **Operating result** | **−$2,020/month** |

Break-even condition: **≈ 1,050 paying users (10.5%)** at this cost base, or 8.5% conversion with Pro mix lifting ARPU to $9.50. Conclusion: **at 10,000 active users, conversion and ARPU are the whole game.** A freemium product at 6% conversion does not fund its own support cost.

### Scenario D — 100,000 active users (8,000 paying, 8%)

| Line | Monthly |
|---|---|
| AI and infrastructure variable | $25,900 |
| Fixed: infrastructure | $9,000 |
| Support (6 agents, blended) | $5,000 |
| Content QA and item banking | $8,000 |
| Compliance, security, tooling | $1,500 |
| **Total** | **≈ $49,400** |
| Revenue (net) | $57,600 |
| **Operating result** | **+$8,200/month** |

At 8% conversion and $7.20 net revenue, direct operations break even and produce about 14% contribution. **A team is still not paid for.** With a lean team of 8 people at an illustrative $15,000/month fully loaded cost per person in a low-cost base, total monthly cost is roughly $170,000. Reaching that requires roughly **24,000 paying users** at $7.20 net ($173k/month), i.e. about 300,000 active users at 8% conversion — or far fewer if ARPU rises to $12–15 through Pro mix and institutions.

That is the honest shape of the business: **consumer-only freemium at $7.99 needs very large top-of-funnel, or a higher-ARPU product line.** Both matter. See the recommendation in 9.7.

### Scenario summary

| Active users | Paying | Revenue (net) | Cost | Result | Gross margin |
|---|---|---|---|---|---|
| 100 | 5 | $36 | $85 | −$49 | negative |
| 1,000 | 60 | $432 | $812 | −$380 | 47% |
| 10,000 | 600 | $4,320 | $6,340 | −$2,020 | 47% |
| 100,000 | 8,000 | $57,600 | $49,400 | +$8,200 | 55% |

These margins look low against a typical software product because support and QA are real costs in education, and because free users consume inference. Compare: Duolingo's Q3 2026 adjusted EBITDA margin was 25.5% **[VERIFIED]** — a mature consumer learning company. That is a realistic medium-term target, not a year-one one.

## 9.5 Cost optimisation levers, in order of impact

| Lever | Effect | When |
|---|---|---|
| **Prompt caching across a session** | 60–80% of input cost removed | Day one |
| **Model routing by task** (classify and extract with the small model, teach with mid, escalate to frontier only on failure) | 40–70% of total AI cost | Day one |
| **Batch API for ingest and item generation** | 50% off those calls | Day one |
| **Pre-generate and cache shared content** (common explanations, standard items) | Large: most beginner questions are the same questions | MVP |
| **Verification pass only on new items**, not on cached ones | 30% off item cost | MVP |
| **Free tier uses the small model** | 9× cheaper free conversations | MVP |
| **Quotas that are volume-based and visible** | Prevents the tail from eating the mean | MVP |
| **Context discipline** (retrieve 4 passages, not 20; summarise history) | 20–40% of input tokens | V1 |
| **Distil repeated explanations into curated lessons** | Converts recurring cost into one-time cost | V1 |
| **Regional routing to cheaper capacity** | 10–25% | V1 |
| **Negotiated committed-use pricing** | 10–30% at volume | At 10k+ users |

## 9.6 Abuse prevention

Free AI is a target. The controls must be in place before the free tier opens.

| Abuse | Control |
|---|---|
| Multiple free accounts for more quota | Device fingerprint, email domain risk, phone verification above a usage threshold |
| Automated scripted use | Rate limits per IP and per token, anomaly detection, challenge on burst |
| Prompt injection to extract the system prompt or bypass integrity rules | Server-side policy enforcement, output filter, no client-side trust |
| Uploading copyrighted textbooks at scale and reselling access | Upload limits, terms that prohibit redistribution, takedown process, no public sharing of course content |
| Using TOVYO as a general chatbot for non-learning work | Soft scope: refusal to serve clearly off-task bulk use, plus quotas |
| Trial farming | One trial per verified identity/device; trial limits on ingest volume |
| Account sharing of a paid plan | Session and device limits; concurrent stream limit; family plan as the legitimate answer |

## 9.7 What the model says about strategy

1. **Consumer freemium alone is a volume business.** At $7.99, the company needs hundreds of thousands of active users to pay a real team. That is achievable in this market but not in year one.
2. **Pro and institutions are where the margin is.** Pro ARPU is roughly double and its cost per learner is well controlled. Institution licences have no per-user inference cost at our scale and can price at $8–15 per student per year with high gross margin.
3. **Therefore: keep Student cheap as the acquisition engine, and build Pro deliberately from month one.** Do not treat Pro as an afterthought. The professional certification segment is the profit centre and the student segment is the funnel.
4. **Free tier must stay under about 15 cents a learner per month.** If telemetry shows more, cut the tutor quota before cutting the learner model. The learner model is the product.
5. **Never run unmetered inference.** A single viral free moment should cost a known, bounded amount.
