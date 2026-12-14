# 1. Executive summary

## 1.1 The one-sentence version

TOVYO turns the material a learner already has — syllabus, textbook, lecture notes, past papers — into a course that teaches the learner, tests the learner, and proves what the learner actually knows.

## 1.2 The problem we are solving

Three problems exist today. They are separate problems, and no product solves all three together.

1. **Generic AI answers questions but does not teach.** A chat assistant will explain a topic. It will not tell you what you do not know, will not build a plan around your exam date, will not remember your weak topics next week, and will not prove progress. Learners use it for one answer and leave.
2. **Study tools organise material but do not teach.** Flashcard and note tools turn a PDF into cards and quizzes. The learner still has to do the teaching themselves. When the learner gets stuck, the tool has nothing to say.
3. **Courses are built for the average learner.** Video courses and LMS platforms deliver a fixed sequence. The learner sits through what they already know and gets no help with what they do not.

The market has already proved two things. Learners pay for study tools — Quizlet sells plans at $35.99 and $44.99 a year **[VERIFIED]**. And learners leave tools that only give answers: Chegg reported Q3 2026 revenue of $46.5M, down 40% year over year **[VERIFIED]**. Answer-giving is now a commodity. Teaching, diagnosis and evidence are not.

## 1.3 What TOVYO does that is different

TOVYO keeps a **persistent learner model**. This is the core asset.

- It records what the learner has demonstrated, topic by topic, with a confidence level and a date.
- It decays. Knowledge that has not been tested in weeks is treated as uncertain, and it comes back for revision at the right time.
- It travels. The learner model is not tied to one course. A learner who masters calculus in school carries that state into a university engineering course.
- It is visible. The learner sees a plain-language report: what you know, what is shaky, what to do next.

Everything else in TOVYO exists to feed that model or to act on it. The tutor produces evidence. Practice produces evidence. Exams produce evidence. The planner reads the model and decides what happens next.

This is the reason a learner chooses TOVYO over a chatbot, and the reason a learner stays.

## 1.4 Recommended strategy

**Do not launch a universal platform. Build a universal engine, and launch it on one narrow, painful, paying problem.**

- The universal vision is a design constraint on the engine, not the scope of launch.
- The launch product is one coherent experience: **upload your own materials → get a plan to your goal date → learn with a tutor that will not hand over answers → practise until each topic is proven → see an honest progress report.**
- The first market is learners with (a) a real deadline, (b) their own documents, and (c) their own money. That means **university STEM students and professional certification candidates in English-speaking markets and India**, not school children and not "everyone who wants to learn".

Reasoning, in short:

- These learners already pay. Private tutoring worldwide is a very large paid market **[VERIFIED, wide range]**, and the average US school parent says they would pay $357 a month for tutoring **[VERIFIED, survey]**.
- They bring documents, which is the input our system needs and the input a chatbot handles worst.
- Their subjects have checkable answers, so our correctness risk is lower than in medicine, law or history.
- Their deadlines create retention. A learner with an exam in 40 days returns tomorrow. A hobby learner does not.
- They are reachable without a big ad budget: campus communities, subreddits, Discord servers, study-group referrals.

Schools, children, seniors and institutions stay in the long-term plan. They are not in the first 12 months.

## 1.5 Positioning statement

> **For learners who must master specific material and prove it, TOVYO is the learning workspace that turns your own documents into a taught, tested and tracked course. Unlike a chatbot, TOVYO keeps a model of what you actually know and changes what it teaches you next. Unlike a course library, TOVYO adapts to your material, your deadline and your gaps.**

Short version for a website header:

> **Your material. Your deadline. A course built around what you actually know.**

## 1.6 What TOVYO is, and is not

**TOVYO is:**

- A teaching system with a memory of the learner.
- A converter: any learning material becomes a structured, taught, tested course.
- A diagnostic tool: it finds gaps and states them honestly, including "we are not sure".
- A study companion across years and subjects, under one account.

**TOVYO is not:**

- A homework answer machine. It will refuse to hand over answers to graded work. This is a product rule, not a setting.
- A video course library. We do not compete on catalogue size.
- A school management system. No attendance, no timetables, no grade book for teachers, not in V1.
- A search engine. We do not try to index the web. We reason over the learner's material and a curated reference layer.
- A social network. No feeds, no followers, no streaks as the main loop.
- A replacement for a qualified teacher in high-stakes or regulated fields. It prepares and it explains. It does not certify competence.

## 1.7 Business model in one paragraph

Freemium with tight, honest limits, plus a 7-day full-access trial. Free users get one active course and a daily tutor quota. Paid learners get unlimited courses, voice, exam packs and full reports. Prices sit below the $20/month AI-assistant norm and above the $3–4/month study-tool norm: **$7.99/month or $59/year for a student**, **$14.99/month or $119/year for a professional**, **$19.99/month for a family of up to five**. Regional pricing is set per market, not converted. Institutions come in V2, not V1.

The reason for the middle price band: our unit cost is AI inference, which is far above a flashcard app's cost and far below a human tutor's. At $7.99 with a hard usage cap, modelled gross margin per paying learner is roughly 75–85% **[ESTIMATE]**.

## 1.8 The three numbers that decide this business

| Question | Why it decides everything | Test in Phase 02 |
|---|---|---|
| Will a learner pay for structure when a free chatbot exists? | If no, there is no business, only a feature | Pre-paid pilot at $29 for 8 weeks |
| Does a 4-week TOVYO course produce measurably better recall than re-reading? | If no, we are selling comfort, and churn will eat us | Small controlled test, n ≥ 60 |
| Do learners come back in week 2 and week 4 without nagging? | If no, paid acquisition never pays back | Cohort retention curve, no push notifications |

## 1.9 What is different from the brief we started with

The brief asked for a universal platform with ten feature families and seven modules. Two parts of that need to be challenged now, before money is spent:

1. **Seven user-facing modules will hurt the product.** Learners do not want seven apps. They want one place that knows them. We keep the module names as internal architecture and expose three modes: **Learn, Practice, Progress**. See [07-ecosystem.md](07-ecosystem.md).
2. **TOVYO Labs (3D, simulations, virtual experiments) is the most expensive feature family and the weakest wedge.** It is beautiful, it demos well, and it does not fix the problem people pay us for. It moves to V3 and should start as partnerships or licensed engines, not in-house 3D. See [06-features.md](06-features.md#f-tovyo-labs-f35f39).

## 1.10 Decisions needed before Phase 02

Full list with options in [14-kpis-risks-decisions.md](14-kpis-risks-decisions.md#145-unresolved-strategic-decisions). The five that block everything:

1. **Beachhead market.** Recommended: university STEM + professional certification, English + India, ages 17–35.
2. **Free tier shape.** Recommended: tight free tier plus a 7-day full-access reverse trial.
3. **Price band.** Recommended: $7.99 / $14.99 / $19.99 family, with regional pricing.
4. **One surface, three modes.** Recommended: yes. No separate Lab or Voice app.
5. **Academic-integrity stance.** Recommended: refuse graded-work answers, teach instead. Publicly stated.
