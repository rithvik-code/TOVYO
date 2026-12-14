# 5. The universal learning experience

This section defines the journey from first contact to mastery, and how it changes for different learners.

Design principle: **the learner never sees the machinery.** They see a goal, a plan, a lesson, a mark, and a report. Everything below is the engine behind those five things.

## 5.1 The journey, in 13 steps

### Step 1 — Discovery

| | |
|---|---|
| What happens | The learner arrives from a search ("past papers for X"), a shared learning report, a study community post, or a friend's invite |
| What they see | A page about *their* job, not about AI. "Turn your syllabus into a 5-week plan." |
| Design rule | The landing page must show the actual product output: a plan, a marked answer, a progress report. No abstract AI imagery |
| Success metric | Landing → signup rate |
| Failure mode | Generic "learn anything" messaging. It reads as a toy and converts nobody |

### Step 2 — Registration

| | |
|---|---|
| What happens | Email + password, or Google/Apple sign-in. Age confirmation. Country. |
| If under 18 | Route to a parent-linked flow (V1.5). At launch, the product is 18+ and says so |
| Design rule | No card at signup. Ask for it only after the learner has seen value |
| Success metric | Signup completion > 70% of clicks |

### Step 3 — Onboarding (3 screens, under 90 seconds)

The learner answers exactly four questions. Every extra question costs conversion.

1. **What do you want to be able to do?** Free text plus suggested goals ("pass my circuits exam", "get certified in X", "understand statistics for my job").
2. **When?** A date. "Not sure" is allowed and produces an open-ended plan.
3. **What do you already have?** Upload, or "nothing yet", or "I have a syllabus description".
4. **How much time can you give it?** Minutes per day and days per week. Default: 30 minutes, 5 days.

Also collected silently or in settings, never as onboarding friction: interface language, text size, read-aloud preference, reduced motion, high contrast.

Not asked at onboarding: age band beyond a compliance check, education level, learning style, "what kind of learner are you". Learning-style quizzes are not supported by evidence and they make the product feel like a horoscope.

### Step 4 — Goal selection and framing

The system turns the free-text goal into a **structured goal object**:

```
goal: pass exam
subject: signals and systems
target_date: 2027-01-22
success_definition: solve past-paper questions at ≥ 70% without notes
constraints: 30 min/day, 5 days/week, laptop in evenings, phone at weekends
```

This object drives everything: plan length, item difficulty, revision schedule, and what "done" means. A goal without a success definition is not a goal. The product asks for one and offers a default.

### Step 5 — Initial knowledge assessment

Three possible modes, chosen by the system, never by a menu:

- **Diagnostic (best case).** 12–20 adaptive questions across the goal's topic map. Cost: 5–8 minutes. Output: a per-topic estimate with confidence.
- **Document-derived start (when no diagnostic is possible).** If the learner uploads marked work or past attempts, we infer starting level.
- **Declared start (weakest).** The learner says "beginner" or "I know the basics". Marked internally as low confidence, and the first three lessons probe harder.

Design rules:
- Never show a score without stating confidence. "We estimate you are solid on 4 of 11 topics. 3 are unknown."
- A diagnostic must be skippable, and skipping must have a visible consequence ("we will start from the beginning and adjust after lesson 3").
- The result is not a grade. It is a map.

### Step 6 — Personalised learning plan

Output: a dated plan, not a list.

```
11 topics · 5 weeks · 34 sessions · 22 hours
Week 1: Topics 1–2 (foundation), diagnostic review
Week 2: Topics 3–4, first past-paper section
...
Padding: 3 buffer sessions
Risk: 6 hours short of the estimate. Options: (a) drop Topic 11, (b) +45 min/day, (c) extend deadline
```

Design rules:
- Show the arithmetic. Learners trust plans that show their assumptions.
- Show the shortfall honestly, with choices. Do not silently compress.
- The plan recomputes weekly from real evidence, and the learner is told what changed and why.
- Every session is 15–40 minutes. No session is "read chapter 3".

### Step 7 — Learning material creation

What the system builds from the inputs:

| Input | What it becomes |
|---|---|
| Syllabus / course outline | Topic map with prerequisite edges and weights |
| Textbook / lecture notes | Chunked, embedded, cited passages plus per-chapter summaries |
| Past papers | Question bank tagged by topic, difficulty and mark scheme |
| Free-text description | A topic map from the curated reference layer, marked "not from your documents" |
| Nothing | A curated pathway for the subject, marked as such |

Rules that protect trust:
- Every generated lesson cites its source passage, or is labelled "general knowledge, unverified against your material".
- Generated content is versioned. When the source changes, the lesson is marked stale.
- The learner can edit any lesson and their edit wins.

### Step 8 — Teaching and practice

The core loop. One session = teach → check → practice → record.

1. **Frame** (30 seconds): "Today: superposition. You will be able to decompose a signal into two simpler ones. 25 minutes."
2. **Teach** (3–7 minutes): short explanation with one worked example, in the learner's language and at the learner's level.
3. **Check** (2 minutes): two questions to confirm the explanation landed. If both wrong, the system re-teaches differently — new analogy, smaller step, visual.
4. **Practice** (10–20 minutes): 5–12 items, mixed formats, difficulty adapting to performance.
5. **Record**: each item updates the learner model with a timestamp and a confidence.
6. **Close**: one sentence of evidence, not praise. "You can now decompose a signal. Two follow-ups are scheduled for day 3 and day 10."

Tutor behaviour rules (enforced in the system prompt and by a post-filter):
- Never give the final answer to a graded item before the learner has made two attempts.
- Ask a question when the learner's request is ambiguous.
- Detect and name the misconception: "You are treating the two signals as adding in time, but they add in value."
- Offer three levels: same idea simpler, same idea formally, same idea applied.
- Refuse to write assignment text. Offer an outline and feedback instead.

### Step 9 — Assessment

Three kinds, with different rules:

| Kind | Frequency | Marking | Purpose |
|---|---|---|---|
| Check (in-session) | Every session | Auto, objective | Did the explanation land? |
| Practice set | 2–4 per week | Auto + rubric for written work | Build fluency |
| Mock / milestone | Weekly or per topic block | Auto for objective; rubric-based AI marking with a human-review path for high stakes | Estimate readiness |

Rules:
- AI marking of free text must show the rubric and the mark per criterion, so the learner can disagree.
- Any high-stakes output (readiness estimate, predicted grade) shows the evidence and the confidence interval in plain words.
- A learner can dispute a mark. Disputes are logged and feed quality review.

### Step 10 — Progress tracking

The learner sees one screen with four things, in this order:

1. **Where I am against my goal** — a plain percentage of topics proven, plus "on track / behind / ahead" against the date.
2. **What is weak** — a short list, worst first, with the reason ("last tested 16 days ago", "2 of 6 correct").
3. **What happened this week** — sessions, items, new topics.
4. **What to do next** — one primary action.

Not shown by default: hours spent, streak length, XP, leaderboards. Time spent is not learning. These can exist later as settings, never as the headline.

### Step 11 — Revision

Scheduling uses a spaced-repetition model over **topics and misconceptions**, not only over flashcards.

- Each topic has a retention estimate that decays with time and is refreshed by evidence.
- Review is folded into new lessons where possible ("before Topic 5, a 4-minute check on Topic 2").
- The learner is told why: "This is here because you got it right once, 12 days ago, without help."
- Revision never becomes a separate app. It is a queue that appears inside the plan.

### Step 12 — Mastery evaluation

A topic reaches **Proven** when the learner:

- answers unseen items at the target difficulty correctly, twice, on separate days,
- without notes or hints,
- and explains the idea in their own words (AI-checked against a rubric, editable).

States: **Unknown → Introduced → Practising → Proven → Retained** (after a delayed re-test). A "Fragile" flag appears when a Proven topic fails a later check.

The word "mastered" is used only for Proven + Retained. This is a deliberate, explainable definition, and it is the same definition for all subjects.

### Step 13 — Next-stage recommendation

At goal completion the product does three things:

1. **Summarises** what was proven, with the evidence, in a shareable report.
2. **Recommends** the next step: next topic block, next course, next certification, or "maintain: 10 minutes twice a week".
3. **Offers to keep the model**: pause the subscription but keep the learner model, or continue with a maintenance plan at no cost.

That last point matters. A learner who leaves without losing their history returns later. A learner who is forced to re-diagnose does not.

## 5.2 How the journey changes by learner

| Dimension | 10-year-old | 16-year-old exam student | 24-year-old certification | 45-year-old professional | 68-year-old learner |
|---|---|---|---|---|---|
| Tone | Playful, concrete, one idea per screen | Direct, exam-focused | Efficient, professional | Practical, applied | Patient, generous spacing, no jargon |
| Session length | 8–12 min | 25–40 min | 30–45 min | 15–20 min | 10–15 min |
| Primary input | Tap, draw, speak | Text + photos of work | Docs + practice exams | Docs + scenarios | Voice + big buttons |
| Assessment style | Embedded in play, no visible score | Timed, exam-like | Timed, scenario-based | Applied tasks | Gentle recall, no timer |
| Reading level | Age-appropriate, read aloud by default | Grade-appropriate | Professional | Professional | Large text, read aloud optional |
| Plan horizon | Topic-level, no deadline | To the exam date | To the certification date | 2–6 weeks | Open-ended |
| Parent/manager visibility | Parent report | Parent report (opt-in) | Optional employer summary | Optional manager summary | None |
| Safeguards | Parent-linked account, moderated, no open web | Integrity rules, exam-mode restrictions | None beyond standard | None | Scam-protection content filter |
| Success metric | Curiosity maintained, skills gained | Grade, readiness | Pass/fail, time to readiness | Task competence | Independent task completion |

## 5.3 How the journey changes by goal type

The product must not assume every learner wants an exam, a grade or a certificate. Four goal archetypes, each with a different default journey:

| Goal archetype | Example | Plan shape | Assessment | Success signal |
|---|---|---|---|---|
| **Credential** | Pass an exam or certification | Dated, dense, mock-driven | Timed mocks, readiness estimate | Pass, or readiness ≥ threshold |
| **Capability** | "Use Python for data analysis at work" | Project-led, 4–8 weeks | Applied tasks, artefact review | A working artefact plus a skill checklist |
| **Comprehension** | "Understand this research paper" | Single-session, guided reading | Explanation in own words | A correct summary and answered questions |
| **Curiosity** | "I want to understand how music theory works" | Open, branching, no date | Low-stakes checks, no scores | Topics explored, questions asked |

The default is inferred from onboarding answers and can be changed at any time. A learner who picks "curiosity" must never be shown an exam countdown.

## 5.4 How the journey changes by subject

| Subject family | Teaching pattern | Assessment | Failure risk | Extra requirement |
|---|---|---|---|---|
| Mathematics | Worked example → faded guidance → independent items | Objective, step-checked | Marking is hard; a wrong mark destroys trust | Symbolic checking, step validation |
| Physical sciences | Concept → demonstration → calculation | Objective + explanation | Misconception-heavy | Simulation or diagram support |
| Engineering | Concept → circuit/mechanism diagram → problem set | Objective + design review | Diagrams are hard to generate reliably | Diagram engine, units checking |
| Life sciences | Structure → function → system | Recall + reasoning + labelling | Medical accuracy risk | Curated validated content, no improvisation |
| Languages | Input → production → correction | Speech and writing | Pronunciation feedback quality | Speech recognition, latency |
| Code | Concept → exercise → tests | Executed tests, not model judgement | Broken execution environments | Sandboxed runner |
| Humanities | Argument → evidence → counter-argument | Essay rubric, source use | Plagiarism and bias | Citation checking, essay feedback not writing |
| Professional/technical | Official docs → scenario → decision | Scenario items, case reasoning | Outdated docs | Version-pinned sources |

Two rules that follow from this table:

1. **Launch with objective-marking subjects only** (maths, physical sciences, engineering, code). Everything else waits.
2. **Never launch a subject family without a marking strategy that the learner can audit.**

## 5.5 The first-session script (the most important 12 minutes)

This is the activation moment. It should be written, tested and measured as a single artefact.

```
0:00  "What do you want to be able to do?" (one field, autocomplete)
0:20  "By when?" (date picker, "not sure" allowed)
0:35  Upload (drag, or "I'll describe it instead")
1:10  Processing shown honestly: "Reading 42 pages. About 40 seconds."
1:50  "Here is your topic map: 11 topics. We estimate 22 hours."
2:10  Quick check: 5 questions, 3 minutes, "so the plan is not generic"
5:10  Plan shown: sessions, weeks, date, the shortfall warning
5:40  "Start session 1" → frame, teach, check, 4 practice items
11:30 Close: "You can now identify a linear system. Next: day 2."
```

If a learner reaches 11:30 with one taught concept and one recorded result, activation is achieved. Everything before that is cost, and everything after is retention.

## 5.6 Failure and recovery paths

| Failure | What the learner sees | What the system does |
|---|---|---|
| Upload fails (scanned PDF, 200MB) | "We could not read this file. Supported: text PDF, DOCX, PPTX, images with clear text." | Offers OCR for images, splits large files, logs the failure type |
| Document has no structure | "We found 3 likely chapters. Is this right?" | Shows the guess, lets the learner edit the topic map |
| Learner fails the same topic 3 times | "This topic has a prerequisite you may be missing: X. Try this 6-minute lesson first." | Backtracks on the prerequisite graph |
| Learner is behind schedule | "You are 4 sessions behind. Three options: …" | Replans with explicit trade-offs |
| Learner disputes a mark | "Thank you. Your answer and our rubric are saved for review." | Opens a review item; the topic state is held, not advanced |
| The system is not confident | "This is outside your material and I am not confident. Here are two sources to check." | Refuses to assert, offers verification |
| Learner asks for an assignment answer | "I will not write this for you. I can give you an outline, then feedback on your draft." | Integrity rule; logs the request |
