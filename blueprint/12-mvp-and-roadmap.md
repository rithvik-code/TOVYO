# 12. MVP, versions and development priorities

## 12.1 The decision rule

A feature enters the MVP only if **removing it breaks the core promise**. The core promise is:

> Upload your material, get a plan to your date, be taught, be tested, and see proof of what you know.

Anything that does not serve that sentence is V1 or later. This rule removes about 70% of the feature list, which is the point.

## 12.2 MVP — "TOVYO Study"

**One-sentence MVP:** a learner uploads a syllabus and past papers for one exam, receives a dated plan, is taught by a grounded Socratic tutor, practises until topics are proven, and gets a readiness report.

**Scope:**
- Web app, mobile-responsive. No native apps.
- One subject family (mathematics and physical sciences/engineering), one exam per market at launch.
- Text-based interaction. No voice. No 3D. No games. No social.
- English only. Prices in USD and one local currency.

**MVP features (all Must, from [06-features.md](06-features.md)):** F01, F02, F03 (limited), F05, F10, F11, F12, F17, F18, F19, F22, F28, F33, F49, F50, plus Core (identity, quotas, billing, safety, telemetry).

**Explicitly excluded from the MVP, with reasons:**

| Excluded | Reason |
|---|---|
| Voice tutor | Large build; not needed to prove the core loop |
| Labs and simulations | Highest cost, weakest link to the paid job |
| Native mobile apps | Web-first; store fees and review cycles slow everything |
| Flashcards | The practice engine covers it; Quizlet owns the mental model |
| Coding exercises | Needs a secure sandbox; a separate engineering track |
| Descriptive essay marking | Highest hallucination risk, lowest objectivity |
| Teacher and parent views | Different buyer, different compliance work |
| Institution features | Different sales motion |
| Multiple languages | Content quality collapse risk before the engine is proven |
| Games, streaks, leaderboards | Detract from the honest-progress brand |
| Marketplace | Different company |

**MVP must still feel like TOVYO, not a demo.** What makes it coherent:
- One learner model behind every screen.
- One plan that visibly updates.
- One honest readiness report.
- The same Socratic voice everywhere.
- The same calm visual language.

**MVP success criteria (gate to V1):**

| Metric | Target |
|---|---|
| Activated learners (taught + diagnosed in first session) | ≥ 50% of signups |
| Week-2 return rate | ≥ 35% |
| Week-4 return rate | ≥ 20% |
| Free-to-paid (trial included) | ≥ 6% |
| Items shown with a wrong key | < 0.5% |
| AI cost per paying learner per month | ≤ $2.00 |
| Learners who say they would be "very disappointed" without it (Sean Ellis) | ≥ 40% |

If the cost or correctness gates fail, fix them before adding features. If the retention gate fails, the wedge is wrong and no amount of features will fix it.

## 12.3 V1 — first commercial release

Adds what paying users demanded, without changing the shape of the product.

| Addition | Why now |
|---|---|
| F04 multi-level explanation, F06 worked examples | Retention and learning quality |
| F07 ask-my-documents | Direct answer to the closest free competitor |
| F13 course from a description | Funnel for non-uploaders |
| F20 next-topic recommendation, F21 pace adaptation | Session start and overwhelm churn |
| F23 flashcards | Familiar entry point; cheap |
| F29 coverage map, F30 timed mocks, F32 trends, F34 exam-day mode | Exam value and seasonality |
| F40 photo of a problem, F42 read-aloud | Delight and accessibility |
| F44 tables and equations in documents | Ingest quality on real material |
| F46 explore a subject, F48 public report, F52 evidence bundle | Growth loops |
| F53 marks-per-hour planner, F57 maintenance mode | Conversion and post-goal retention |
| Family plan, plus F51 teacher class view (free) | The school and parent bridge |
| Second subject family (life sciences, L3-reviewed only) | Expansion |
| Basic mobile web app; no native apps yet | Reach |

## 12.4 V2 — depth and markets

| Area | Content |
|---|---|
| Voice | F09 conversation, F43 pronunciation feedback |
| Labs, first step | F25 interactive diagrams, F35 validated simulations for circuits and mechanics only |
| Professional depth | F26 coding exercises, F27 scenario assignments, F31 descriptive marking with a human review path |
| Growth | F55 study groups, F56 explain-it-back, F54 knowledge debt detection |
| Institutions | F58 cohort analytics, SSO, admin, DPAs, accessibility audit report |
| Markets | 3–5 languages, 3–5 additional exam systems, local payments |
| Under-18s | School-age experience with parent-linked accounts and full child-safety compliance |

## 12.5 Long-term — the universal learning ecosystem

| Capability | Description |
|---|---|
| Lifelong learner graph | A decade-long record of what a person knows, portable across subjects, jobs and countries |
| Validated Labs | A real simulation library for physics, chemistry, biology and engineering, with published validation |
| Multimodal studio | Voice, image, handwriting and visual explanation as first-class inputs |
| Any subject, any system | Curricula for national systems not served by global platforms |
| Institutions and employers | Cohort readiness, evidence-based upskilling, verified skill records |
| Accessibility leadership | The default platform for learners with disabilities, not an afterthought |
| Evidence of efficacy | Published, independent studies on learning outcomes |

## 12.6 The recommended wedge, argued

**Wedge: "Your exam, your documents, your plan — taught and proven."**

Why it is commercially sensible:

1. **It is the shortest path to a paid moment.** A learner with an exam in 5 weeks will pay this week. A learner who wants "to learn something" will not.
2. **The document input is a real differentiator.** A chatbot can explain; only our pipeline can say "page 14 of your lecturer's slide 6".
3. **It produces an emotional payoff in the first session.** The plan and the diagnostic map are immediately valuable and impossible to get from a chatbot in one step.
4. **It avoids the hardest risks.** Objective marking for maths and science limits hallucination damage; 18+ avoids COPPA-class work; no institutions avoids procurement.
5. **It is a natural multi-market engine.** Every country has exams. The engine stays; the content changes.

Why it is technically sensible:

- No real-time media, no 3D, no sandbox — the three hardest engineering problems are out.
- The core is retrieval, generation, validation and a state machine. All are well-understood.
- Cost is controllable through routing and caching.
- It is testable: we can measure whether marking is right, and whether a topic was truly proven.

**The failure mode to watch:** if learners upload once and then stop, the product is a one-time converter. The learner model and the dated plan exist specifically to prevent this. If week-4 retention stays under 15% after two iterations, the wedge is wrong and should be replaced with the professional-certification wedge as the primary, with students as secondary.

## 12.7 Priority conflicts, resolved in advance

| Conflict | Resolution |
|---|---|
| More subjects vs deeper one exam | Deeper. One exam done excellently sells the next one |
| Voice vs mocks | Mocks. They convert and retain; voice impresses |
| Labs vs correctness | Correctness. A wrong simulation is worse than no simulation |
| Free growth vs paid margin | Free tier stays under $0.15 per learner per month, always |
| Native app vs web | Web until mobile web retention is proven |
| Teachers vs learners | Learners first; teachers as a free channel |
| Family plan vs Pro | Pro first — it is the profit centre |

## 12.8 90-day execution roadmap

**Principle: validate demand before writing product code.** Days 1–45 produce evidence, not software. A build gate sits at day 45.

### Days 1–15 — Understand
| Week | Work | Output |
|---|---|---|
| 1 | 25 learner interviews (university STEM, certification candidates). 10 non-users who use ChatGPT for study. Recruit from communities | Interview notes, ranked pain list, verbatim quotes |
| 1 | Competitor teardown: run the same real exam task through ChatGPT, Gemini Notebook, Quizlet, StudyFetch, Khanmigo. Record quality, time, gaps | A scored comparison on 10 real tasks |
| 2 | Pick the exact launch exam. Verify we can obtain 5+ years of papers and a syllabus legally | One named exam, with material in hand |
| 2 | Draft the positioning and the landing page copy. No design yet | Copy doc |

**Gate 1 (day 15):** at least 15 of 25 interviewees describe the "no one tells me what I don't know" problem unprompted. If not, re-interview a different segment.

### Days 16–30 — Test the promise
| Week | Work | Output |
|---|---|---|
| 3 | Landing page + waitlist, with a real artefact ("Mate: topic frequency in the last 8 papers of X") | Live page, visitor→email conversion measured |
| 3 | Concierge offer: "$29 for an 8-week guided plan, built by hand, weekly check-ins" | 10 paying pre-orders, or a clear no |
| 4 | Hand-build 5 learners' plans and courses. Teach by hand over video calls. Time every step | Real cost and time per learner; the manual version of the product |
| 4 | Willingness-to-pay test: 4 price points, Van Westendorp-style questions, 40 responses | A price range, not a single number |

**Gate 2 (day 30):** at least 10 people pay $29 for a hand-built product, and at least 30% of the waitlist says they would pay $7.99/month. If not, the wedge or the price is wrong.

### Days 31–45 — Test the mechanism
| Week | Work | Output |
|---|---|---|
| 5 | Static clickable prototype of plan + tutor + readiness report. 12 usability sessions | Task success rate, top 5 friction points |
| 5 | Small learning test: 60 learners, 3 arms (TOVYO-style practice with feedback / re-reading / flashcards), 2-week delayed test | Effect size on recall, with an honest confidence interval |
| 6 | Build the thinnest internal tool: ingest + plan + tutor for one exam, used by the 10 concierge learners. No billing, no signup | Whether the generated plan is good enough to replace hand-building |
| 6 | Cost measurement: real tokens and dollars per learner per week | Actual cost per active learner, vs the 9-cent assumption |

**BUILD GATE (day 45): all four must be true.**
1. ≥10 paying pre-orders or ≥25 committed early-access users.
2. The learning test shows a positive effect on delayed recall, or at least no harm.
3. Cost per active learner per month is under $2.00 at the observed usage.
4. The generated plan is judged "as good as" the hand-built plan by 7 of 10 learners.

If any one fails, do not build. Fix the assumption, or change the wedge.

### Days 46–90 — Build the MVP, with users inside it
| Week | Work | Output |
|---|---|---|
| 7–8 | MVP core: identity, ingest, plan, tutor, practice, learner model. Deploy behind invite | 10 internal users |
| 9 | Readiness report, weekly email, quotas, billing (one plan) | Paying path works |
| 10 | Onboard 40 early-access users in cohorts of 10. Watch sessions live | Activation rate, top friction |
| 11 | Fix activation. The only work allowed is work that moves the activation number | Activation ≥ 50% |
| 12 | Week-2 retention check, cost check, safety audit, and a go/no-go review | Decision package for Phase 03 |

**Day 90 exit criteria:** 40 early-access users, activation ≥ 50%, week-2 return ≥ 35%, zero critical safety incidents, cost per active learner under $2.00/month, and at least 3 organic referrals.

## 12.9 What "not now" means for the team

These will be requested repeatedly. The answer is in this document, so nobody has to argue twice: voice tutor (V2), mobile apps (V1.5), 3D labs (V3), essay marking (V2 with review), under-18s (V1.5 with compliance), institutions (V2), more languages (V2), marketplace (never), streaks (never as the main loop).
