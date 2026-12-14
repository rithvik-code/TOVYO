# 13. Validation before large-scale development

A technically impressive product with no product-market fit is the most common way this company dies. This section exists to spend money on evidence instead of features.

## 13.1 The assumptions that could destroy TOVYO

Ranked by how much damage a wrong assumption does.

| # | Assumption | If wrong | How to test | Cost | Kill threshold |
|---|---|---|---|---|---|
| **A1** | Learners will pay for structure and proof when a free chatbot exists | No business. Only a feature of someone else's product | Pre-sale of a hand-built 8-week programme at $29 | ~$0 (time) | Fewer than 10 sales from 300 qualified visitors |
| **A2** | TOVYO's teaching produces measurably better delayed recall than re-reading | We sell comfort, not learning. Churn follows, and the brand claim is false | 3-arm test, n=60, 2-week delayed post-test | $300–800 in incentives | No difference, or worse than re-reading |
| **A3** | Learners return in week 2 and week 4 without manipulation | CAC never pays back; every channel looks broken | Cohort retention with no push notifications | Time | Week-2 < 25%, week-4 < 15% |
| **A4** | Document ingest works on real student material (scans, slides, equations, tables) | The core input fails and the product cannot start | Run 200 real files through the pipeline | Time + API cost | > 20% of files unusable without manual repair |
| **A5** | Marking is right often enough to be trusted | One wrong key destroys a market | 500 items double-marked by a human expert | $500–1,500 | Error rate > 2% on objective items |
| **A6** | AI cost per learner stays under $2/month at real usage | Negative gross margin at any price | Instrumented usage in the concierge phase | Time | Cost > $4/month at 30 min/day usage |
| **A7** | We can acquire users for under $25 each | Growth is impossible without a large budget | One channel test per market | $500–2,000 | CAC > $40 after 2 iterations on the best channel |
| **A8** | Exam content can be obtained and used legally | The launch market is blocked | Legal review of source material per exam | $500–2,000 | No lawful path to past papers for the chosen exam |
| **A9** | Learners will accept being refused answers | They leave for a cheating tool | Measure refusal-related churn | Time | Refusal cited by > 25% of cancellations |
| **A10** | A learner model across subjects is valued, not just one course | We are a one-time converter with no retention | Ask returning users; measure second-course rate | Time | < 10% of paid users start a second course within 3 months |

## 13.2 Validation methods, in the order to use them

### 1. User interviews (days 1–15)
- **Who:** 25 learners from the beachhead, 10 ChatGPT-for-study users.
- **How:** 30 minutes, past behaviour only. "Tell me about the last time you studied for an exam. What did you do on the Tuesday?" Never "would you use…".
- **Evidence we want:** unprompted mention of not knowing what to study, distrust of generic answers, use of past papers, money already spent.
- **Sample size honesty:** 25 interviews find themes, not statistics. Do not compute percentages from them.

### 2. Competitor task test (days 1–15)
- **How:** 10 real exam tasks. Run each through ChatGPT, Gemini Notebook, Quizlet, StudyFetch and Khanmigo. Score on correctness, grounding, teaching behaviour and time to a usable answer.
- **Output:** a public-facing comparison we can defend. If a competitor wins on a task, say so internally and fix it.

### 3. Landing page and waitlist (days 16–30)
- **How:** one page per exam, offering a real artefact, not a promise.
- **Measure:** visitor → email. Target 8%+ for a matched page, 3%+ for a generic one.
- **Beware:** a waitlist is cheap to join and proves little beyond copy quality. It is a top-of-funnel signal, not demand.

### 4. Pre-sale (days 16–30) — the strongest single test
- **How:** sell a hand-built 8-week guided programme at $29, delivered by a human using our prompts and plan format. Refundable.
- **Why it works:** money is the only honest signal of demand.
- **Target:** 10 sales from 300 qualified visitors (3.3%).
- **What it also gives us:** the manual version of the product, the real cost per learner, and 10 users who will tell us what to build.

### 5. Prototype testing (days 31–40)
- **How:** clickable prototype of the three core screens (plan, tutor, readiness). 12 sessions, 20 minutes, think-aloud.
- **Measure:** task success, time to first value, comprehension of the readiness report ("what does 68% mean to you?").

### 6. Learning-outcome test (days 31–45)
- **How:** 60 learners, one topic, three arms: (a) TOVYO-style taught practice with feedback, (b) re-reading the material, (c) self-made flashcards. 2-week delayed test with unseen items.
- **Why:** this is the only test that validates the brand claim.
- **Honesty:** n=60 is small. Report the effect size and the interval, and do not claim more than it supports. Plan a proper study with a university partner for V1.

### 7. Concierge pilot (days 31–46)
- **How:** 10 learners taught by hand with our internal tooling for 2 weeks.
- **Measure:** time per learner per week, cost per learner per week, what the learner asks for that we do not have, and whether they return after the human contact stops.

### 8. Early access (days 76–90)
- **How:** 40 users, cohorts of 10, watched live. Weekly instrumentation review.
- **Measure:** activation, week-2 return, free-to-paid, cost per learner, safety incidents.

### 9. Retention and usage measurement (continuous from day 60)
- **Cohorts by week**, with no push notifications during the measurement window.
- **Feature usage:** which features predict week-4 return. Cut features that nobody uses and that do not predict return.

### 10. Willingness-to-pay (days 22–30)
- **How:** 40 responses across four price points, plus a real $29 pre-sale.
- **Output:** a range, and the price at which the annual plan becomes attractive.

## 13.3 The experiment plan on one page

| Week | Experiment | Sample | Primary metric | Decision |
|---|---|---|---|---|
| 1–2 | Interviews | 25 | Unprompted pain mentions | Continue / change segment |
| 1–2 | Competitor task test | 10 tasks × 5 tools | Task success and teaching score | Where we must win |
| 3 | Landing page | 1,000 visitors | Email conversion | Copy and promise fit |
| 3–4 | Pre-sale | 300 visitors | Paid conversions | **Biggest go/no-go** |
| 4 | Price test | 40 | Acceptable range | Pricing hypothesis |
| 5 | Prototype | 12 | Task success | UX direction |
| 5–6 | Learning test | 60 | Delayed recall delta | Product claim validity |
| 6 | Concierge pilot | 10 | Time and cost per learner | Build assumptions |
| 7–11 | Internal tool, then early access | 10 → 40 | Activation, week-2 | **Build gate then MVP gate** |
| 12 | Cost and safety audit | all | Cost per learner, incidents | Proceed / fix |

## 13.4 What we will NOT treat as validation

- A waitlist of 5,000 emails.
- Praise in interviews ("this is a great idea").
- A successful demo to friends or investors.
- A viral social post.
- A single delighted user.
- Investors wanting to fund it. Money from investors validates the story, not the product.
- Our own excitement about the technology.

## 13.5 Kill criteria

Written now, while nobody is emotionally invested, so they are usable later.

**Kill or pivot the wedge if, by day 90:**
- Fewer than 10 people paid for the hand-built product, **and**
- Week-2 retention is under 20%, **and**
- The learning test shows no benefit.

**Pivot to professional certification as the primary wedge if:**
- Student conversion is under 4% but professionals convert above 10%.
- Seasonality makes student revenue unusable, while professional revenue is steady.

**Stop the company, not just the wedge, if:**
- Two different wedges both fail the pre-sale test in two different markets.
- Unit cost cannot be brought under $3/month per paying learner at realistic usage.
- Nobody will pay more than $5/month in any market we can reach.

These are uncomfortable. Having them written down is what makes them usable.
