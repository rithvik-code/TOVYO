# 10. Customer acquisition and growth

## 10.1 The rule that governs this plan

No paid advertising until organic retention is proven. A product with 6% monthly churn cannot be bought into profitability at any ad price. Every channel below either costs time, or costs money only after a retention curve exists.

## 10.2 The growth model, stated simply

```
Reachable audience  ×  signup rate  ×  activation rate  ×  free-to-paid  ×  retention  =  revenue
```

For the beachhead **[ESTIMATE]**:

| Step | Target | Benchmark basis |
|---|---|---|
| Landing page visitor → signup | 12% | Content-matched landing pages typically beat this; generic ones lose badly |
| Signup → activated (first taught concept + first diagnostic) | 55% | **[ASSUMPTION]**; measure from week one |
| Activated → paid by day 7 | 8% | Below "great" freemium (8–12%); above median 3–5% **[VERIFIED — ChartMogul]** |
| Paid monthly churn | 6% | B2C SaaS average is 5.63% monthly **[VERIFIED — Focus Digital 2026]**; education is seasonal |
| Paid lifetime | ~14 months | 1 / 0.06 with a retention bump at exam time |

Implied: to reach 1,000 paying users at 6% monthly churn, we need roughly 1,000 new payers over the period, i.e. about 1.5M landing visitors at a 12% → 55% → 8% funnel. That is a lot for a young company. **The funnel must be improved, not fed.** Two levers dominate: activation rate and annual-plan mix.

## 10.3 First 100 users (weeks 0–8)

**Goal:** learn, not scale. These 100 users are research participants.

| Channel | Tactic | Effort |
|---|---|---|
| Founder interviews | 60 conversations from university Discord servers, subreddits (r/EngineeringStudents, r/GetStudying, r/CompTIA and similar), and LinkedIn certification groups | High |
| Concierge onboarding | 20 users onboarded by hand. We build their course manually, watch them study, and record every friction point | High |
| Campus groups | 5 student societies in 3 universities, offering a free exam-prep sprint for one exam | Medium |
| Study-discord partnerships | A moderator-approved post in 10 servers with a genuinely useful artefact (a past-paper topic-frequency table for that exam) | Medium |
| Waitlist from a public artefact | Publish one free, high-value page per exam: "Topic frequency in the last 8 papers of X". Email capture at the bottom | Medium |

**Success criteria at 100 users:** 40% of signups return in week 2; 8 or more users say they would be "very disappointed" without TOVYO (Sean Ellis test); 3 users pay without being asked.

## 10.4 First 1,000 users (weeks 8–24)

**Goal:** find one channel with repeatable, cheap acquisition.

| Channel | Tactic | Cost | Expected role |
|---|---|---|---|
| **Free exam artefacts (SEO)** | A page per exam: topic frequency, marks distribution, syllabus map, "what changed this year". 20–40 pages. Genuinely useful without signup | Time + $0 | **Primary** |
| **Community answers with proof** | Answer real questions in study communities with a marked example, not a sales pitch | Time | Primary |
| **Referral: give a week, get a week** | Referral grants a week of Pro to both sides. No cash incentives | Low | Secondary |
| **Shareable readiness report** | A public, read-only page: "11 topics proven, 3 weak, exam in 9 days". Watermarked, no personal data | Low | Secondary |
| **Creator partnerships** | 10–20 mid-size study YouTubers and TikTok educators per market. Paid per activation, not per view | $2–5k | Test |
| **University pilots** | 2 free pilots with student societies, in exchange for outcome data and a testimonial | Time | Test |

**Success criteria at 1,000 users:** blended CAC under $12; at least one channel under $5 per activated user; week-4 retention above 25%; annual plan share above 30%.

## 10.5 First 10,000 users (months 6–18)

| Channel | Tactic | Notes |
|---|---|---|
| **Programmatic exam SEO** | One page per exam per subject, generated with review, not published unreviewed. Hundreds of pages, each useful | The compounding asset. Must be reviewed for correctness, not auto-published |
| **Free teacher tools** | A teacher creates a course and shares a code with 30 students | The highest-leverage loop in education |
| **Certification partnerships** | Study communities for 5–10 major certifications; official-doc alignment | Pro-tier acquisition |
| **Local communities per market** | Local language pages, local payment methods, local exam artefacts | India first |
| **Paid social, capped** | Only with a proven activation-to-paid funnel and payback under 3 months. Cap at 20% of acquisition volume | Never before month 9 |
| **Institutions (V2)** | University departments, training providers | Revenue, not user count |

**Success criteria at 10,000 users:** CAC payback in under 4 months; organic share of new users above 60%; Pro share of revenue above 40%.

## 10.6 Channels we are deliberately not using

| Channel | Why not |
|---|---|
| App store paid search at launch | 15–30% store fees plus CPI costs make student ARPU impossible |
| Broad influencer campaigns | Poor attribution, wrong audience, high cost per activation |
| "Study hack" content | Attracts the segment least likely to persist and most likely to churn |
| Exam-dump / leaked-paper partnerships | Illegal in many markets and fatal to institutional trust |
| Referral cash bonuses | Attracts fraud and non-learners |
| Buying an email list | Never |
| Push notification spam | Destroys the calm brand and increases uninstalls |

## 10.7 Retention: the real growth strategy

Acquisition is bought. Retention is designed. Six mechanisms, all honest:

1. **A dated plan.** The learner has a reason to open the product tomorrow that is not a notification: a session is scheduled.
2. **The weekly report.** The most-read email we will send. It reports evidence, not activity.
3. **Revision inside lessons.** The learner returns because the product remembers what they will forget.
4. **Session boundaries.** Sessions end with a closing statement and a scheduled next step, not with an infinite feed.
5. **Exam-day mode.** The final week creates a peak of gratitude and word of mouth.
6. **The learner model survives cancellation.** A learner who comes back does not start again. This is the most powerful re-acquisition tool available and it costs nothing.

Retention curves to watch: day 1, day 7, day 28, and post-exam. The post-exam drop is where the business either has a maintenance plan (F57) or loses the customer.

## 10.8 Growth mechanics we reject

- **Streaks as the main loop.** It optimises for opening the app, not learning, and it punishes honest gaps.
- **Leaderboards across users.** Encourages shallow speed over mastery and exposes weaker learners publicly.
- **Time-in-app as a success metric.** Actively harmful. A 12-minute session that proves a topic is better than an hour of video.
- **Notification-driven resurrection.** One useful weekly email. Not five.
- **Artificial scarcity on exam dates.** It works. It is also the kind of tactic that makes a learning brand untrustworthy.

## 10.9 International expansion, without complicating the MVP

The engine is built for expansion from day one. The launch is not global.

**What is built from day one (cheap):**
- Text in and out is not hard-coded; one locale file.
- Explanation language is separate from material language.
- Prices are per market records, not constants.
- Payments: one provider that supports local methods (India UPI, Brazil Pix) at the same integration.
- Right-to-left and long-string layouts tested.

**What waits for a market decision:**
- Local exam content and item banking (the expensive part).
- Local support hours.
- Local legal review (see [11-trust-safety.md](11-trust-safety.md)).
- Local marketing.

**Market order, recommended:** India (1) for scale and price sensitivity, United States/UK/Canada (2) for ARPU, then Indonesia, Brazil, Nigeria, the Gulf (3). **[ASSUMPTION: these markets have the best combination of exam intensity, digital payment penetration and English-medium material. Validate before entering.]**

## 10.10 The one growth idea that could change the trajectory

**Free, public, exam-level topic analysis for every major exam, maintained yearly.**

Why it wins: it is genuinely useful without a signup, it ranks in search because it changes every year, it proves our analytical quality before anyone pays, and it is the same engine we sell. It is also expensive to copy because it needs per-exam human review.

Risk: if it is auto-generated and wrong, it destroys the brand in public. Mitigation: every published analysis is reviewed by a named human before publication, and corrections are public.
