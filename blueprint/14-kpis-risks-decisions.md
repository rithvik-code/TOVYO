# 14. KPIs, risks, roadmap and open decisions

## 14.1 KPI framework

Rules for this framework:
- Every metric has one definition, one owner and one instrument.
- No metric is reported without its denominator.
- Time-in-app is not a KPI. It can be a diagnostic.
- Learning metrics outrank engagement metrics in any trade-off.

### Acquisition

| Metric | Definition | Why it matters | Instrument |
|---|---|---|---|
| Visitors | Unique visitors to any owned page | Top of funnel | Web analytics with consent |
| Visitor → signup | Signups ÷ unique visitors, by landing page | Measures promise fit | Analytics + event |
| CAC | Total acquisition spend ÷ new paying users in the period | Whether growth is affordable | Finance + attribution |
| Organic share | New users from non-paid sources ÷ new users | Sustainability of growth | Attribution / survey of "how did you hear" |

### Activation

| Metric | Definition | Why it matters | Target |
|---|---|---|---|
| Onboarding completion | Learners who finish the 4 onboarding answers ÷ signups | Finds onboarding friction | ≥ 80% |
| First taught concept | Learner completes one taught lesson (frame→teach→check) | First value moment | ≥ 60% |
| First diagnostic | Learner completes ≥ 8 diagnostic items | Enables personalisation | ≥ 55% |
| **Activation** | First taught concept **and** first diagnostic **and** one practice item recorded, in session 1 | The number that predicts retention | ≥ 50% |
| Time to first value | Median minutes from signup to first taught concept | Speed of value | ≤ 12 min |

### Engagement

| Metric | Definition | Why it matters | Target |
|---|---|---|---|
| Weekly active learners (WAL) | Learners with ≥ 1 recorded learning event in 7 days | Real usage | — |
| Learning sessions per WAL per week | Sessions ÷ WAL | Habit evidence | 2.5+ |
| Lessons completed per week | Taught lessons closed | Progress volume | — |
| Practice items answered per session | Items ÷ sessions | Depth of practice | 8+ |
| Assessment attempts per month | Mocks and milestone tests | Serious usage | — |
| Feature adoption | Share of WAL using each feature | Tells us what to cut | — |

### Learning outcomes (the ones that matter most)

| Metric | Definition | Why it matters | Target |
|---|---|---|---|
| Topic mastery improvement | Topics moving Introduced → Proven per learner per month | The product's actual job | 3+ |
| Assessment performance | Score change on unseen items vs the learner's own baseline | Learning, not activity | Positive trend |
| Knowledge retention | Share of Proven topics still Proven at 30 days | Prevents fake mastery | ≥ 70% |
| Goal completion | Learners reaching their declared success definition ÷ learners who reached their goal date | Outcome delivery | ≥ 50% |
| Readiness calibration | Of learners told "ready", share who pass or score above threshold | Whether our honesty is true | ≥ 80% (measured with consent) |
| Marking accuracy | Share of items and rubrics agreeing with expert review | Trust | ≥ 98% |

Readiness calibration is the most important metric in the company. If we say "ready" and the learner is not, the brand has no meaning. It requires learner-reported outcomes, collected with consent, and it is worth building early.

### Business

| Metric | Definition | Why it matters | Target (year 1) |
|---|---|---|---|
| Free-to-paid | Paying users ÷ registered users (cohort, 30 days) | Freemium health | 4–8% |
| MRR | Sum of recurring revenue, normalised monthly | The number | — |
| ARPU | Net revenue ÷ paying users | Price health | $7.50–9.50 |
| Monthly churn | Paying users lost ÷ paying users at period start | Retention | ≤ 6% |
| Annual plan share | Annual plans ÷ paying users | Cash and retention | ≥ 30% |
| LTV | ARPU × gross margin ÷ monthly churn | Ceiling on CAC | — |
| CAC payback | Months of net revenue to recover CAC | Growth affordability | ≤ 4 months |
| Gross margin | (Revenue − direct AI and infrastructure) ÷ revenue | Sustainability | ≥ 70% at 10k users |
| **AI cost per active learner** | Model, voice, embedding, storage costs ÷ active learners | The cost that can kill us | ≤ $0.20 free, ≤ $2.00 paid |
| Support cost per paying user | Support spend ÷ paying users | Hidden margin killer | ≤ $0.50 |
| Refund rate | Refunds ÷ payments | Promise fit | ≤ 3% |

### Safety and quality

| Metric | Definition | Target |
|---|---|---|
| Unsupported claim rate | Learner-visible claims failing the citation check ÷ claims | < 2% |
| Verified item error rate | Items with a wrong key ÷ items shown | < 0.5% |
| Disputes per 1,000 marked answers | Learner disputes | < 5 |
| Integrity refusals | Refusals of graded-work requests | Tracked, not capped |
| Safety incidents | Moderation escalations per 1,000 sessions | Tracked; zero tolerance for severe |
| Accessibility defects | Open blockers against WCAG 2.2 AA | 0 at release |

## 14.2 Metric traps

| Trap | Why it is a trap | Instead |
|---|---|---|
| Daily active users as the headline | Encourages notification spam and shallow opens | Weekly active learners + retention |
| Time on platform | Rewards video watching and idle tabs | Topics proven per week |
| Streak length | Punishes honest rest and illness | Return after a gap, without shame |
| Cards reviewed | Volume without comprehension | Delayed retention |
| Session count | Short sessions rewarded | Mastery per hour of study |
| NPS | A feeling, not an outcome | Sean Ellis "very disappointed" share + goal completion |
| Number of features shipped | Activity, not value | Activation and retention movement |

## 14.3 Risk register

Likelihood and impact: H / M / L. Owner is a role, not a name.

| # | Risk | Likelihood | Impact | Early warning | Mitigation | Owner |
|---|---|---|---|---|---|---|
| R1 | Free general AI assistants make our core feel unnecessary | H | H | Free-to-paid under 2%; interviews say "I just use ChatGPT" | Compete on learner model, plan, proof; ship the readiness report early; never compete on breadth | Product |
| R2 | One confident wrong answer goes viral and destroys trust | M | H | Rising disputes; a screenshot on social media | Citation enforcement, verification pass, dispute queue, public corrections log, fast apology protocol | AI quality |
| R3 | AI inference costs exceed the model | M | H | Cost per active learner above $2 | Routing, caching, quotas, pre-generation, tier-based models; weekly cost review | Engineering |
| R4 | Low retention: learners upload once and leave | H | H | Week-4 under 20%; second-course rate under 10% | Dated plan, revision scheduling, weekly report, maintenance mode, goal-date recalculated | Product |
| R5 | Semester and exam seasonality wrecks cash flow | H | M | Two consecutive months of negative net new payers | Professional segment as counter-seasonal base; annual plans; regional offset (northern/southern hemispheres) | Growth |
| R6 | Document ingest fails on real material | M | H | Upload failure rate above 15% | Test corpus of 200 real files; OCR; clear failure messages; manual repair path | Engineering |
| R7 | Copyright complaint from a publisher | M | H | Takedown notice | Private-study limits, no bulk reproduction, takedown process, no public sharing of uploads | Legal |
| R8 | Under-18 users join anyway and trigger child-privacy duties | H | H | Age-signal mismatch; support reports | 18+ terms, age gate, detection and removal, no child-directed marketing, compliance work before family plan | Legal / Trust |
| R9 | Academic-integrity backlash from universities | M | M | Institution bans; public criticism | Published integrity policy, refusal behaviour, teacher tools, no essay writing | Trust |
| R10 | A platform vendor ships our exact thesis | M | H | Competitor release notes | Own local exam content and the assessment layer; multi-model; institutional fallback | Strategy |
| R11 | Exam content cannot be licensed lawfully | M | H | Legal review fails | Choose exams with public past papers; licence where required; prefer syllabuses and learner-uploaded papers | Legal |
| R12 | We build too much before validating | H | H | Feature count grows while retention stays flat | Build gate at day 45; one metric per cycle; this document as the referee | Founder |
| R13 | Key-person dependency on the founder | M | M | Bus factor = 1 on decisions | Written specs (this document), decision log, second owner per area | Founder |
| R14 | Price war with a funded competitor | M | M | Competitor price cut | Do not compete on price; annual plans; regional pricing; Pro tier | Growth |
| R15 | Accessibility lawsuit | L | H | Audit findings | WCAG 2.2 AA from launch, audit at V1, published conformance report | Design |
| R16 | Model provider changes terms or prices | M | M | Vendor announcements | Two providers minimum; abstraction layer; cost model sensitivity analysis | Engineering |
| R17 | Support load per paying user too high | M | M | Tickets per user above 0.5/month | In-product answers, honest error messages, self-serve docs | Support |
| R18 | Learner data breach | L | H | Security alert | Encryption, least privilege, no-training terms, pen test at V1, incident plan | Security |

## 14.4 Long-term roadmap

Nothing here is committed. Dates are deliberately absent beyond year 1, because they would be fiction.

### Year 1 — Prove the wedge
- MVP for one exam, maths and physical sciences, web only.
- 40 early-access users → 1,000 active → 3,000 active.
- Student plan live; Pro plan at month 9–10.
- Two markets: one English-speaking, one India.
- Learning-outcome study with one university partner.
- Target: 6%+ free-to-paid, week-4 retention above 25%, gross margin above 60%.

### Year 2 — Depth and the second wedge
- Second and third exam systems; regional pricing live.
- Pro and exam packs as the margin engine.
- Family plan, under-18 compliance, parent dashboard.
- Free teacher tools; first institutional pilots.
- Voice tutor; interactive diagrams.
- Target: 15,000 active, 1,200 paying, gross margin above 70%, CAC payback under 4 months.

### Year 3 — Universality within reason
- 4–6 languages, 6–10 exam systems, three subject families.
- Validated Labs (circuits, mechanics) with published validation.
- Institutional licences as a real revenue line.
- Coding exercises and scenario assessment for professionals.
- Target: 60,000 active, 5,000 paying, institutional revenue above 25%.

### Year 4–5 — The lifelong platform
- One learner account that spans school, university and career.
- Verified evidence bundles accepted, in partnership, by at least one institution or employer.
- Accessibility leadership position, published and audited.
- Independent efficacy studies published.
- Target: 300,000+ active learners; sustainable profitability.

## 14.5 Unresolved strategic decisions

Each needs a decision, and a name against it. Recommendation included, but the decision is the founder's.

| # | Decision | Options | Recommendation | Why it matters |
|---|---|---|---|---|
| D1 | Beachhead segment | (a) University STEM (b) Professional certification (c) Competitive exams (d) School-age | **(a) + (b) together** | Sets the product, the price and the channel |
| D2 | First exam and market | Named exam, named country | **One national university-level exam in an English-speaking market, plus one Indian exam** | Content quality must be provable, not generic |
| D3 | One surface or modules | (a) One surface, three modes (b) Seven products | **(a)** | Determines the entire build |
| D4 | Free tier shape | (a) Tight free (b) Reverse trial (c) Both | **(c) both** | Determines margin and conversion |
| D5 | Price band | (a) $4.99 (b) $7.99 (c) $12.99 (d) usage-based | **(b) student, (c) pro** | Below $5 cannot fund inference and QA |
| D6 | Academic integrity stance | (a) Refuse graded-work answers (b) Optional setting (c) No policy | **(a), publicly stated** | Brand, institutions, parents |
| D7 | Under-18s at launch | (a) 18+ only (b) All ages with compliance | **(a) 18+** | Adds months of legal and moderation work |
| D8 | Labs timing | (a) V1 (b) V2 (c) V3 partner-led | **(c)** | Highest cost, lowest link to revenue |
| D9 | Model strategy | (a) Single frontier vendor (b) Multi-vendor routing (c) Fine-tuned own model | **(b) now, consider (c) at 100k users** | Cost, resilience, margin |
| D10 | Measurement of efficacy | (a) None (b) Internal test (c) Independent study | **(b) at MVP, (c) in year 1** | The brand claim needs evidence |
| D11 | Institutions | (a) V2 (b) V1 (c) Never | **(a)** | A different company if done early |
| D12 | Brand and visual system | Calm and rigorous vs playful | **Calm and rigorous** | Determines the audience we attract |

## 14.6 The recommended product strategy, in ten lines

1. Build a persistent learner model, not a better chatbot.
2. Sell one job first: pass an exam you already have material for.
3. One surface, three modes. No module zoo.
4. Start 18+, English, maths and physical sciences, one exam per market.
5. Free tier tight but honest; a 7-day full-access trial; $7.99 student, $14.99 pro.
6. Route models by task; keep free under 15 cents a learner per month.
7. Never give answers to graded work. Say so loudly.
8. Prove learning outcomes with a real study before claiming them.
9. Institutions, labs, voice, under-18s and languages are V2 and V3.
10. Spend the first 45 days on evidence, not code.

## 14.7 The five decisions that must be approved before Phase 02 starts

| # | Decision | Recommendation |
|---|---|---|
| 1 | **Beachhead**: university STEM + professional certification, ages 17–35 | Approve |
| 2 | **First exam and market**: one named university-level exam plus one Indian exam | Approve, with the specific exams named in the Phase 02 kickoff |
| 3 | **One surface, three modes**; no separate Lab, Voice or Explore product | Approve |
| 4 | **Pricing and free tier**: Free + 7-day trial, $7.99 student, $14.99 pro, $19.99 family, regional pricing | Approve, then test with the price experiment in [13](13-validation.md) |
| 5 | **Integrity stance** and **18+ launch scope** | Approve both |

Phase 02 should not start until these five are written down and signed. Every other decision in [14.5](#145-unresolved-strategic-decisions) can be made during Phase 02, but these five change the entire build.
