# 8. Business model and monetization

## 8.1 Model in one line

**Consumer subscription with a tight free tier and a 7-day full-access trial. Institution licensing added only in V2.**

## 8.2 Why not other models

| Model | Why not now |
|---|---|
| Pure advertising | Destroys trust in a learning context, conflicts with minors, and monetises attention rather than learning. Also forces high session time, which is the wrong metric |
| One-time purchase / lifetime deal | AI inference is a recurring cost. A lifetime price is a promise to lose money forever |
| Credits-only (pay per question) | Kills habit formation. Learners cannot judge how many "credits" an exam needs, so usage anxiety suppresses the very behaviour we need |
| Usage-metered top-ups as the main product | Same anxiety problem. Keep as an overflow option inside a subscription, not as the model |
| Institution-first B2B | Long cycles, procurement, accessibility audits and reference customers. Right for V2, fatal as a first move |
| Content marketplace (take a cut) | Requires supply, revenue share, disputes and copyright diligence. Different company |
| Human tutor marketplace | Two-sided supply problem. Different company |

## 8.3 The free tier: what it includes and why

The free tier exists to prove value, to feed word of mouth, and to be a real product — not a crippled demo. It must also be cost-capped by design.

| Free tier | Allowance | Rationale |
|---|---|---|
| Active courses | 1 | The unit of value is a course. One is enough to judge the product |
| Documents per course | 3, up to 150 pages total | Enough for a real syllabus plus a paper. Caps ingest cost |
| Tutor replies | 150 per month, on the small model | Generous enough to feel usable; cost ≈ $0.06/month (see [09](09-unit-economics.md)) |
| Practice items | Unlimited objective items from pre-generated sets | Cheap; drives the learner model, which is our hook |
| Diagnostics and topic map | Yes | They show value immediately |
| Revision scheduling | Yes, 1 week ahead | The product must feel alive |
| Weekly report | Basic | Retention hook |
| Readiness estimate | Basic, with evidence shown | Honesty is the brand; do not gate it |
| Voice, exam packs, mock exams, full reports, unlimited courses | No | Paid |
| Support | Community/self-serve | Cost control |

Rules that protect the model:
1. **Limits are visible before they are hit**, with the reason and the price to remove them. Never a surprise wall mid-sentence.
2. **Free tier uses the small model, paid uses routed models.** Free answers are still grounded and cited; they are less deep. This choice is disclosed in plain language.
3. **Ingest quota is monthly, not lifetime**, to stop one-off abuse followed by deletion.

## 8.4 The trial: reverse trial, not free-then-guess

**Recommended: 7 days of full access at signup, no card, then automatic downgrade to the free tier.**

Why:
- It shows the whole product (voice, mocks, unlimited courses) at the moment of highest intent.
- No card keeps signup friction low. A card-required trial converts far better but attracts far fewer signups; for a product that must first prove its teaching works, no-card is the right trade.
- Data point for calibration: median free-to-paid conversion across 200 self-serve products is 8%; freemium sits at 3–5% for a "good" result; card-required trials convert around 30% but recruit fewer users **[VERIFIED — ChartMogul 2026](https://chartmogul.com/reports/saas-conversion-report)**.

Conversion moments inside the trial, in order of expected power:
1. After the first plan is generated (value is immediate and personal).
2. After the first readiness estimate (the emotional payoff).
3. At trial end, when the free tier's limits become concrete.
4. At the first mock exam (only inside the trial — a deliberate, visible reason to upgrade).

## 8.5 Pricing hypothesis

Anchors, all verified in December 2026:

| Product | Price |
|---|---|
| Quizlet Plus / Unlimited | $7.99 or $9.99 per month; $35.99 or $44.99 per year |
| Quizlet Family | $83.99 per year |
| Khanmigo | $4 per month, $44 per year |
| StudyFetch Premium | $19.99 per month, $96 per year |
| ChatGPT Plus / Claude Pro / Google AI Pro | $20 / $20 / $19.99 per month |
| Coursera Plus | $59 per month, $399 per year |
| Median consumer subscription app price (2025) | $12.99 per month, $38.42 per year **[REPORTED — Adapty]** |

Proposed structure:

| Plan | Monthly | Annual | Includes | Target |
|---|---|---|---|---|
| **Free** | $0 | — | As in 8.3 | Everyone |
| **Student** | $7.99 | $59 (≈ $4.92/mo) | 10 active courses, 500 pages/month ingest, 1,500 tutor replies, unlimited practice and mocks, full readiness reports, 1 exam pack | University and school students |
| **Pro** | $14.99 | $119 (≈ $9.92/mo) | Unlimited courses, 2,000 pages/month, 4,000 replies, voice tutor, all exam packs, PDF evidence bundle, priority support | Certification candidates, professionals, researchers |
| **Family** | $19.99 | $179 | 5 learners, each with a Student allowance, parent dashboard | Parents |
| **Exam pack** (add-on) | — | $19–39 per exam cycle | Past-paper analysis for one exam, mark schemes, 10 mocks, predicted band | Exam candidates without Pro |
| **Regional** | Per market | Per market | Same features, local price | India, SEA, LatAm, Africa |

**Regional pricing rule:** price against local purchasing power and local tutor cost, never by currency conversion. Indicative: India ₹299/month and ₹1,999/year for Student; ₹599/₹3,999 for Pro. **[ESTIMATE — validate in Phase 02 with willingness-to-pay research]**

**Why the Student price sits at $7.99:** above Quizlet's $7.99/month-equivalent but below the $20 AI norm, and clearly below StudyFetch's $19.99. It reads as "a serious tool, not a toy, not an AI subscription". The annual price ($59) is 74% off twelve monthly payments — aggressive on purpose, because annual plans carry the retention we need.

**Why Pro at $14.99:** the professional's alternative is a $300 exam resit or a $40/hour tutor. $14.99 is easy to approve, and often employer-reimbursed.

## 8.6 Revenue streams, assessed

| Stream | Target customer | Value delivered | Price hypothesis | Operational requirement | Profitability | Disadvantages |
|---|---|---|---|---|---|---|
| **Student subscription** | University/school students | Plan, tutor, practice, reports | $7.99/mo, $59/yr | Consumer billing, quotas, support | Good at scale; thin at low conversion | Price-sensitive, seasonal churn |
| **Pro subscription** | Certification/professionals | Everything + voice + exam packs | $14.99/mo, $119/yr | Same + more inference | **Best margin** | Needs professional-grade content per certification |
| **Family plan** | Parents | 5 learners, parent visibility | $19.99/mo, $179/yr | Multi-account, parental controls, COPPA-grade consent | Good; high retention | Safeguarding and support load |
| **Exam packs** | Exam candidates | One exam, deeply covered | $19–39 per cycle | Verified item banks, mark schemes, per-exam QA | Good; seasonal spikes | Wrong key = lost trust; must be re-verified yearly |
| **Regional annual plans** | Emerging markets | Same, local price | ₹1,999/yr etc. | Local payments (UPI, Pix, cards), local support | Good if inference cost per learner is low | Low ARPU; heavy free usage |
| **Institution licences** | Universities, training firms | Cohort view, SSO, admin, readiness data | $8–15 per student per year | Security review, DPA, SSO, SLAs, sales | High at scale | Long cycles; procurement; accessibility audits |
| **Team/enterprise certification** | Employers | Upskilling with evidence | $20–30 per seat/month | Admin console, invoicing, reporting | High ARPU | Sales-led; needs case studies first |
| **Content marketplace** | Creators, teachers | Sell pathways | 20–30% take rate | Supply, vetting, payouts, disputes | Uncertain | Copyright risk, quality control, distracts from core |
| **Ads** | Free users | — | — | — | — | **Rejected.** Conflicts with minors and with the brand |
| **AI-training data licensing** | Third parties | — | — | — | — | **Rejected.** Violates a core promise to learners |

## 8.7 Recommended initial monetization

1. **Launch with two plans only: Free and Student.** Adding Pro at launch splits a small team and a small user base.
2. **Add Pro when the certification segment is live**, with voice and exam packs as its reason to exist.
3. **Add Family at V1.5**, when the product is ready for under-18s. Family is the bridge to the school market and the highest-trust purchase.
4. **Add Exam packs as add-ons for markets where an exam is a national event.** They convert at exam time and are the cheapest way to test a new market.
5. **Institutions in V2**, after we can show a retention curve and an outcome study. Not before: procurement teams ask for both.

## 8.8 Packaging principles

- **Charge for depth and volume, never for correctness.** Safety, citations and diagrees are free for everyone. A product that sells accuracy is a product that admits it is sometimes wrong.
- **One visible number.** "150 replies left this month", not five separate meters.
- **No feature removed mid-session.** A limit hits at a session boundary.
- **Annual plans get a real discount**, not a fake one.
- **Cancel in two clicks.** Keep the learner model for 12 months after cancellation, and say so. It is both honest and the best re-acquisition tool we have.
- **No dark patterns.** No hidden auto-renew, no "are you sure" maze. Beyond ethics, several markets (EU, UK, Australia from 2027) are moving to explicit renewal reminders **[REPORTED]**.

## 8.9 What we will not do with pricing

- No lifetime deals to raise cash.
- No per-question micropayments.
- No price that differs by device (a pricing page that knows you are on iOS and charges more).
- No selling learner data, in any form, to anyone.
- No "AI credits" that expire in 30 days while a subscription runs.

## 8.10 Pricing risks

| Risk | Effect | Mitigation |
|---|---|---|
| $20 AI assistants bundle enough study help | Price ceiling collapses | Compete on outcomes and structure; keep Student at $7.99 |
| Free NotebookLM tier is "good enough" | Free-to-paid stays under 2% | Make the learner model the visible difference; 7-day trial shows it |
| Emerging-market ARPU too low to pay for inference | Negative margin per paying user | Small-model routing per market tier; regional ingest caps |
| Apple/Google in-app purchase fees (15–30%) on mobile | Margin loss of up to 30% on mobile revenue | Web checkout first; mobile app read-mostly at launch; store-compliant pricing where required |
| Exam-cycle seasonality | Cash spikes and droughts | Professional segment as the counter-seasonal base; annual plans |
