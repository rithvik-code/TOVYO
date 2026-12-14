# 6. Feature specification

Feature IDs are stable. Phase 02 should track work by these IDs.

Priority key: **M** = MVP must have, **S** = V1 should have, **C** = V2 could have, **N** = not yet (V3+).

Complexity key: **1** = days, **2** = 1–3 weeks, **3** = 1–2 months, **4** = a quarter or more.

---

## A. AI Tutor (F01–F09)

### F01 — Grounded conversational tutor
- **Purpose:** Teach through dialogue over the learner's own material.
- **Audience:** All P0 and P1 personas.
- **Problem:** A chatbot answers, then forgets. It also cannot say which page of the lecture notes it used.
- **Behaviour:** Answers cite passage IDs and page numbers from uploaded documents. Uncited statements are labelled "general knowledge". If retrieval confidence is low, the tutor says so and asks a clarifying question.
- **Business value:** The core paid experience.
- **Complexity:** 3 · **Depends on:** document pipeline (F11), retrieval index, model routing (F30) · **Priority:** M

### F02 — Socratic mode (no-answer default)
- **Purpose:** Prevent the tutor from being a homework machine.
- **Audience:** All learners; essential for parents, teachers and institutions.
- **Problem:** Learners copy answers, learn nothing, and institutions ban the tool.
- **Behaviour:** On a graded-style request, the tutor gives a smaller step or a question first. After two genuine attempts, it explains fully. The rule is enforced server-side, not by prompt alone.
- **Business value:** Trust, institutional access, defensible brand position.
- **Complexity:** 2 · **Depends on:** F01, intent classifier · **Priority:** M

### F03 — Misconception detection
- **Purpose:** Diagnose why an answer is wrong, not just that it is wrong.
- **Problem:** "Incorrect, try again" teaches nothing.
- **Behaviour:** Each topic has a small library of known misconceptions and their fingerprints. A wrong answer is matched, named and addressed. Unmatched errors are logged as unknown and reviewed.
- **Business value:** The clearest visible difference from a chatbot; drives the "weak topics" report.
- **Complexity:** 3 · **Depends on:** F05, subject item banks · **Priority:** M (maths/physics subset in MVP)

### F04 — Multi-level explanation
- **Purpose:** Same concept at three depths: simpler, standard, formal.
- **Behaviour:** A single control switches level; the level persists per learner per subject.
- **Business value:** Serves the 10-year-old and the postgraduate with one product; supports accessibility.
- **Complexity:** 2 · **Depends on:** F01 · **Priority:** S

### F05 — Question generation and adaptive difficulty
- **Purpose:** Produce practice items grounded in the material, at the right difficulty.
- **Behaviour:** Items are generated with an answer key and a difficulty tag, checked by a second model pass, and rejected when the check fails. Difficulty follows a simple mastery rule (two right → harder, one wrong → easier).
- **Business value:** The engine of "proven" states; reduces content cost to near zero.
- **Complexity:** 3 · **Depends on:** F11, numeric answer validation · **Priority:** M for objective formats; S for written formats

### F06 — Worked examples with fading guidance
- **Purpose:** Teach a procedure by demonstration, then hand over control.
- **Behaviour:** Full worked example → partly completed → learner completes → independent item.
- **Business value:** Strong for maths, physics and code; a known-effective instructional pattern.
- **Complexity:** 2 · **Depends on:** F05, step-checking · **Priority:** S

### F07 — Ask-my-documents (scoped Q&A)
- **Purpose:** Answer "where in my notes does it say…" without leaving the learner model.
- **Behaviour:** Search across one course or all courses, with snippets and page links.
- **Business value:** Retention hook; competes directly with NotebookLM's strongest feature.
- **Complexity:** 2 · **Depends on:** F11 · **Priority:** S

### F08 — Tutoring in the learner's language
- **Purpose:** Explain in the language the learner thinks in, even when the material is English.
- **Behaviour:** Interface language and explanation language are separate settings. Technical terms stay in the source language with a gloss.
- **Business value:** Opens non-English markets without translating content.
- **Complexity:** 2 (model-dependent) · **Depends on:** F01 · **Priority:** S

### F09 — Voice conversation (TOVYO Voice)
- **Purpose:** Talk to the tutor, hands-free.
- **Audience:** Commuters, learners with reading difficulties, seniors, language learners.
- **Behaviour:** Push-to-talk and continuous modes. Speech in, speech out, with a text transcript stored in the session. Latency target under 1.2 seconds to first audio.
- **Business value:** Higher price tier; accessibility; a real differentiator for the professional learner on a commute.
- **Complexity:** 4 · **Depends on:** F01, STT/TTS vendors, streaming infra · **Priority:** C (V2)

---

## B. AI Course Builder (F10–F16)

### F10 — Goal-to-plan compiler
- **Purpose:** Turn a goal, a date and a material set into a dated session plan.
- **Behaviour:** Produces a topic map, prerequisite edges, session list, hour estimate, buffer, and an explicit shortfall warning. Recomputed weekly from evidence.
- **Business value:** The "plan to your date" promise; the reason a learner returns tomorrow.
- **Complexity:** 3 · **Depends on:** F11, F12, learner model (F17) · **Priority:** M

### F11 — Document ingest pipeline
- **Purpose:** Read PDF, DOCX, PPTX and images, and turn them into structured, citable chunks.
- **Behaviour:** Upload → OCR if needed → structure detection (chapters, headings, figures) → chunking → embedding → quality check. Shows the detected structure for confirmation. Hard limits by plan (pages, files, size).
- **Business value:** The input layer for everything. Also the main cost centre; needs budgeting per plan.
- **Complexity:** 3 · **Depends on:** storage, queue, OCR, embeddings · **Priority:** M

### F12 — Syllabus and past-paper mapper
- **Purpose:** Read a syllabus and past papers, and map questions to syllabus topics with frequency and marks.
- **Behaviour:** Outputs a topic table with weight, frequency by year, and common question patterns. Flags topics never examined and topics examined every year.
- **Business value:** The single most persuasive feature for exam candidates; a local, defensible asset per market.
- **Complexity:** 3 · **Depends on:** F11, curated syllabus templates · **Priority:** M (one exam in MVP)

### F13 — Course generation from a description
- **Purpose:** Build a course with no uploads.
- **Behaviour:** "Teach me linear algebra for machine learning, 4 weeks, 30 min/day" → topic map from the curated reference layer, clearly labelled "not from your material".
- **Business value:** Removes the upload barrier; the entry point for curiosity and professional learners.
- **Complexity:** 3 · **Depends on:** curated reference layer, F10 · **Priority:** S

### F14 — Lesson authoring and editing
- **Purpose:** Let the learner (or a teacher) fix and extend generated lessons.
- **Behaviour:** Block editor over generated content; edits are versioned and take precedence over generated text.
- **Business value:** Correctness escape hatch; the seed of a teacher product.
- **Complexity:** 2 · **Depends on:** F13 · **Priority:** C

### F15 — Stale-content detection
- **Purpose:** Keep the course honest when documents change.
- **Behaviour:** If a source is replaced, affected lessons are marked and re-generated; the learner sees which lessons changed.
- **Business value:** Trust; essential for professional docs that update quarterly.
- **Complexity:** 2 · **Depends on:** F11, hashing · **Priority:** S

### F16 — Import from external sources
- **Purpose:** Pull in a course from a link, a public syllabus, or a connected drive.
- **Behaviour:** URL and (later) Google Drive / OneDrive import; copyright screen for non-user-owned material.
- **Business value:** Removes friction; risk of copyright abuse.
- **Complexity:** 2 · **Depends on:** F11, takedown process · **Priority:** C

---

## C. Personalised Learning (F17–F21)

### F17 — Learner model (TOVYO Brain)
- **Purpose:** The central record of demonstrated knowledge.
- **Behaviour:** Per topic: state, confidence, last evidence date, evidence count, misconception tags, decay estimate. One model per learner, spanning all courses. This is the product's core asset.
- **Business value:** Retention, switching cost, and the input to every adaptive decision.
- **Complexity:** 3 · **Depends on:** F05, F19, F22 · **Priority:** M

### F18 — Gap and readiness report
- **Purpose:** Answer "am I ready?" honestly.
- **Behaviour:** Readiness estimate with a stated method, evidence count and a plain-language confidence ("we are moderately confident: 14 items on 6 topics"). Refuses to estimate below an evidence threshold.
- **Business value:** The emotional core of the paid product. Also the shareable artefact.
- **Complexity:** 3 · **Depends on:** F17, F12, item banks · **Priority:** M

### F19 — Spaced revision scheduler
- **Purpose:** Keep knowledge from decaying.
- **Behaviour:** A queue over topics and misconceptions, with review items injected into lessons and a weekly review session. Intervals adapt to evidence strength.
- **Business value:** Converts a one-off crammer into a subscriber.
- **Complexity:** 2 · **Depends on:** F17 · **Priority:** M

### F20 — Next-topic recommendation
- **Purpose:** Remove the "what now" question.
- **Behaviour:** One primary recommendation per session, with the reason. Branching for curiosity goals.
- **Business value:** Session starts without a decision; drives daily return.
- **Complexity:** 2 · **Depends on:** F17, F10 · **Priority:** S

### F21 — Pace adaptation
- **Purpose:** Match session length and difficulty to the learner's real behaviour.
- **Behaviour:** If sessions are consistently abandoned at 18 minutes, the plan offers 15-minute sessions. If accuracy is above 90%, difficulty rises.
- **Business value:** Reduces the most common churn cause: overwhelmed learners.
- **Complexity:** 2 · **Depends on:** F17, event tracking · **Priority:** S

---

## D. Interactive Learning (F22–F27)

### F22 — Practice engine (quizzes)
- **Purpose:** Objective-marked practice across formats.
- **Formats:** Multiple choice, multi-select, numeric entry with tolerance, symbolic equivalent, ordering, matching, short answer with rubric, fill-in-the-blank.
- **Business value:** The cheapest evidence generator; drives the learner model.
- **Complexity:** 3 (numeric/symbolic checking is the hard part) · **Depends on:** F05 · **Priority:** M (MCQ, numeric, short answer), S (symbolic)

### F23 — Flashcards with spaced repetition
- **Purpose:** Meet the Quizlet expectation, but feed the same learner model.
- **Business value:** Familiar entry point; cheap to serve.
- **Complexity:** 1 · **Depends on:** F19 · **Priority:** S

### F24 — Learning games
- **Purpose:** Engagement for younger and novice learners.
- **Business value:** Low. Adds a whole mode and a moderation surface.
- **Complexity:** 3 · **Depends on:** F22 · **Priority:** N

### F25 — Interactive diagrams
- **Purpose:** Let the learner manipulate a concept (a graph, a circuit, a cell, a timeline).
- **Behaviour:** Parameterised diagrams, not free art. A small set of templates per subject family.
- **Business value:** High perceived value; moderate engineering cost; a stepping stone to Labs.
- **Complexity:** 3 · **Depends on:** diagram engine, subject templates · **Priority:** C (V2, one or two templates)

### F26 — Coding exercises
- **Purpose:** Practise code with real execution.
- **Behaviour:** Sandboxed runner, tests shown as pass/fail, hints from the tutor that do not reveal the solution.
- **Business value:** Opens the large professional/technical segment properly.
- **Complexity:** 4 (security and sandboxing dominate) · **Depends on:** sandbox infra · **Priority:** C (V2)

### F27 — Scenario and project assignments
- **Purpose:** Assess applied capability, not recall.
- **Business value:** The only credible "capability" goal type for professionals.
- **Complexity:** 3 · **Depends on:** rubric marking · **Priority:** C

---

## E. Examination Intelligence (F28–F34)

### F28 — Past-paper analysis
- **Purpose:** Show what actually gets examined.
- **Behaviour:** 5+ years of papers → topic frequency, marks distribution, question archetypes, "guaranteed" topics, never-examined topics, difficulty trend.
- **Business value:** Strongest conversion feature in exam markets.
- **Complexity:** 3 · **Depends on:** F12 · **Priority:** M (single exam)

### F29 — Question bank and syllabus coverage map
- **Purpose:** Prove coverage against the syllabus.
- **Behaviour:** Every syllabus point has ≥1 mapped item; a coverage percentage is shown per topic.
- **Business value:** Parents and institutions ask for this first.
- **Complexity:** 3 · **Depends on:** F05, F12 · **Priority:** S

### F30 — Timed mock examinations
- **Purpose:** Simulate the real thing.
- **Behaviour:** Full-length, real timing, section rules, auto-submit, no hints, integrity mode.
- **Business value:** The highest-intent moment in the learner's year.
- **Complexity:** 3 · **Depends on:** F28, F22 · **Priority:** S

### F31 — Descriptive answer evaluation
- **Purpose:** Mark written answers against a mark scheme.
- **Behaviour:** Criterion-by-criterion marks with quoted evidence from the learner's answer, plus a total and a "dispute" control.
- **Business value:** Huge for essay-based exams; also the highest hallucination risk.
- **Complexity:** 4 · **Depends on:** rubric engine, human review path · **Priority:** C (V2, with review)

### F32 — Performance report and predicted band
- **Purpose:** Show trajectory, not a single score.
- **Behaviour:** Score by topic over time, predicted band with confidence, comparison against the learner's own past performance only (never against other users).
- **Business value:** Retention; the artifact learners share.
- **Complexity:** 2 · **Depends on:** F17, F30 · **Priority:** S

### F33 — Weak-topic drills
- **Purpose:** Fix the worst thing first.
- **Behaviour:** Targeted 10-item sets on the lowest-scoring topics, with a short re-teach before each set.
- **Complexity:** 1 · **Depends on:** F17, F22 · **Priority:** M

### F34 — Exam-day mode
- **Purpose:** The last 48 hours.
- **Behaviour:** A reduced plan: formula sheet, 20 highest-yield items, two 10-minute recall checks, no new topics.
- **Business value:** Emotional value; strong word-of-mouth moment.
- **Complexity:** 1 · **Depends on:** F28 · **Priority:** S

---

## F. TOVYO Labs (F35–F39)

**Stance:** Labs is the most expensive feature family in the brief and the least connected to the paid job. It is V3, and should start with licensed engines and partnerships rather than in-house 3D.

### F35 — Scientific simulations (validated)
- **Purpose:** Let a learner change parameters and see physically correct results.
- **Definition:** A **validated simulation** computes from stated equations or a recognised engine (e.g. an established circuit solver), and the model and its limits are printed in the UI. Test cases exist and are part of release QA.
- **Complexity:** 4 · **Depends on:** engine choice, subject experts · **Priority:** N

### F36 — Illustrative visualisations (not validated)
- **Purpose:** Show a concept attractively.
- **Definition:** An **illustrative visualisation** is a drawing or animation that helps intuition but is not a physical model. It must be labelled "illustration, not a simulation" in the UI. This distinction is a trust requirement, not a design preference.
- **Complexity:** 2–3 · **Depends on:** art pipeline · **Priority:** N (V3, limited templates)

### F37 — 3D anatomy and structure exploration
- **Complexity:** 4 · **Depends on:** licensed 3D assets, medical review · **Priority:** N

### F38 — Virtual experiments with data recording
- **Complexity:** 4 · **Depends on:** F35 · **Priority:** N

### F39 — Interactive engineering demos (circuits, mechanisms)
- **Complexity:** 4 · **Depends on:** F35 (circuit engine) · **Priority:** N

---

## G. Multimodal Learning (F40–F45)

### F40 — Image understanding (photo of a problem)
- **Purpose:** Snap a page, a diagram or a handwritten solution.
- **Behaviour:** Reads the image, identifies the problem, teaches it. Handwriting confidence is shown; low-confidence reads ask for a clearer photo.
- **Business value:** The single most requested feature in student surveys of this category **[ASSUMPTION — verify in Phase 02]**.
- **Complexity:** 2 · **Depends on:** vision model · **Priority:** S

### F41 — Handwriting recognition for maths
- **Purpose:** Let learners work by hand on a tablet or paper.
- **Complexity:** 4 (mathematical handwriting is a hard problem) · **Depends on:** F40, maths OCR vendor · **Priority:** N

### F42 — Text-to-speech and audio lessons
- **Purpose:** Listen to a lesson or a revision summary.
- **Business value:** Accessibility; commute use; cheap to add.
- **Complexity:** 2 · **Depends on:** TTS vendor · **Priority:** S

### F43 — Speech recognition and pronunciation feedback
- **Purpose:** Language learning and voice input.
- **Complexity:** 3 · **Depends on:** STT, phoneme scoring · **Priority:** C

### F44 — Document understanding beyond text (tables, charts, equations)
- **Behaviour:** Tables become structured data; equations are read in LaTeX; charts are described.
- **Business value:** Prerequisite for real STEM ingest.
- **Complexity:** 3 · **Depends on:** F11 · **Priority:** S

### F45 — Visual explanation generation
- **Purpose:** Generate a diagram or a step-by-step visual for a concept.
- **Behaviour:** Template-based diagrams first; generated images only with a "illustration" label and no numeric claims.
- **Business value:** High perceived value; high risk of subtly wrong images.
- **Complexity:** 3 · **Depends on:** diagram templates · **Priority:** C

---

## H. Learning Discovery (F46–F48)

### F46 — Explore a subject
- **Purpose:** Show a learner what a field actually contains before committing.
- **Behaviour:** A 10-minute "taste" of any subject: 3 concepts, 3 questions, an honest summary of what the field demands.
- **Business value:** Top-of-funnel; the acquisition surface for curiosity learners.
- **Complexity:** 2 · **Depends on:** F13 · **Priority:** S

### F47 — Interest-based pathway suggestions
- **Behaviour:** Suggests adjacent subjects from the learner model and stated goals, with a reason.
- **Business value:** Expansion revenue and retention between goals.
- **Complexity:** 2 · **Depends on:** F17 · **Priority:** C

### F48 — Public learning reports (shareable)
- **Purpose:** A learner can share a read-only report of what they proved.
- **Business value:** The main organic growth loop. Must show evidence, not badges.
- **Complexity:** 2 · **Depends on:** F18, privacy controls · **Priority:** S

---

## I. Learning Analytics (F49–F51)

### F49 — Learner dashboard
- **Purpose:** The four-item screen defined in [05-user-journey.md](05-user-journey.md#51-the-journey-in-13-steps).
- **Complexity:** 2 · **Depends on:** F17 · **Priority:** M

### F50 — Weekly learning report (email + in-app)
- **Behaviour:** What was proven, what is weak, what is next, in one scroll. Never opens with "you spent 4 hours".
- **Business value:** The strongest retention mechanic we have that is not a manipulation.
- **Complexity:** 1 · **Depends on:** F17, F49 · **Priority:** M

### F51 — Teacher and parent class view
- **Behaviour:** Aggregate gaps for a group, individual drill-down, no raw chat transcripts by default.
- **Business value:** The institution channel; enables the teacher-led growth loop.
- **Complexity:** 3 · **Depends on:** F49, role model, consent model · **Priority:** C (V1.5 as free teacher tool)

---

## J. Additional opportunities (F52–F58)

These are the ideas that could make TOVYO materially different from every competitor. They are listed to be evaluated, not to be built.

### F52 — Readiness certificate (evidence bundle)
A downloadable PDF: topics proven, dates, item counts, method. Not an accredited credential, and labelled as such. **Value:** shareable proof for a manager or a parent; a growth loop. **Complexity:** 2 · **Priority:** S

### F53 — Exam-date planner with syllabus weight optimisation
Allocates study hours to topics by marks-per-hour, not by chapter order. **Value:** the single best "why pay" argument for exam candidates. **Complexity:** 2 · **Depends on:** F28 · **Priority:** S

### F54 — Knowledge debt detector
Detects prerequisite gaps that earlier courses should have covered, and repairs them. **Value:** unique; explains mysterious failures. **Complexity:** 3 · **Depends on:** prerequisite graph, F17 · **Priority:** C

### F55 — Study group with shared learner model
2–6 learners, shared plan, each sees their own gaps, the group sees group gaps. **Value:** the strongest retention mechanic for students; a viral loop. **Complexity:** 3 · **Depends on:** sharing model, moderation · **Priority:** C

### F56 — "Explain it back" oral assessment
The learner explains a concept aloud; the system scores the explanation against a rubric. **Value:** the closest thing to a real viva; hard to fake. **Complexity:** 3 · **Depends on:** F09, rubric engine · **Priority:** C

### F57 — Maintenance mode
After a goal is achieved, a small free plan keeps knowledge alive with 10 minutes twice a week. **Value:** reduces churn at the most predictable churn moment. **Complexity:** 1 · **Depends on:** F19 · **Priority:** S

### F58 — Institutional cohort analytics
For universities and training providers: cohort gaps, readiness distribution, intervention list. **Value:** the V2 revenue line. **Complexity:** 4 · **Depends on:** F51, compliance work · **Priority:** N

---

## 6.1 Prioritized feature matrix

| ID | Feature | Segment served | Problem solved | Business value | Complexity | Priority | Phase |
|---|---|---|---|---|---|---|---|
| F01 | Grounded tutor | P0 | Answers not grounded in own material | Core paid value | 3 | M | MVP |
| F02 | Socratic mode | P0, parents | Homework copying, institutional bans | Trust | 2 | M | MVP |
| F05 | Question generation | P0 | Expensive content, no practice | Core loop | 3 | M | MVP |
| F10 | Goal-to-plan compiler | P0 | No structure, no schedule | The promise | 3 | M | MVP |
| F11 | Document ingest | P0 | Material locked in PDFs | Input layer | 3 | M | MVP |
| F12 | Syllabus/past-paper mapper | P0 exam | No exam intelligence | Best conversion feature | 3 | M | MVP (1 exam) |
| F17 | Learner model | All | Nothing remembers the learner | Moat | 3 | M | MVP |
| F18 | Readiness report | P0 | "Am I ready?" unanswered | Emotional core | 3 | M | MVP |
| F19 | Revision scheduler | All | Knowledge decays | Retention | 2 | M | MVP |
| F22 | Practice engine | All | No way to prove knowledge | Evidence | 3 | M | MVP |
| F28 | Past-paper analysis | P0 exam | Studying blind | Conversion | 3 | M | MVP (1 exam) |
| F33 | Weak-topic drills | P0 | Practising what is already known | Retention | 1 | M | MVP |
| F49 | Dashboard | All | No visibility | Retention | 2 | M | MVP |
| F50 | Weekly report | All | Learners forget the product | Retention | 1 | M | MVP |
| F03 | Misconception detection | P0 | Wrong answers unexplained | Differentiation | 3 | M | MVP (subset) |
| F04 | Multi-level explanation | All | One level fits nobody | Reach | 2 | S | V1 |
| F06 | Worked examples | STEM | Procedure not taught | Learning quality | 2 | S | V1 |
| F07 | Ask-my-documents | All | Can't find the page | Competes with NotebookLM | 2 | S | V1 |
| F13 | Course from description | Non-uploaders | No documents to upload | Widens funnel | 3 | S | V1 |
| F15 | Stale-content detection | Professionals | Docs change | Trust | 2 | S | V1 |
| F20 | Next-topic recommendation | All | "What now?" | Daily return | 2 | S | V1 |
| F21 | Pace adaptation | All | Overwhelm churn | Retention | 2 | S | V1 |
| F23 | Flashcards | School | Familiar format | Cheap entry | 1 | S | V1 |
| F29 | Coverage map | Parents, teachers | Coverage unknown | B2B2C | 3 | S | V1 |
| F30 | Timed mocks | Exam | No exam simulation | High intent | 3 | S | V1 |
| F32 | Performance trend | Exam | One score says nothing | Retention | 2 | S | V1 |
| F34 | Exam-day mode | Exam | Last-48-hours panic | Word of mouth | 1 | S | V1 |
| F40 | Photo of a problem | Students | Typing maths is hard | Delight | 2 | S | V1 |
| F42 | TTS / audio lessons | Accessibility | Reading load | Accessibility | 2 | S | V1 |
| F44 | Tables/equations in docs | STEM | Ingest fails on real documents | Quality | 3 | S | V1 |
| F46 | Explore a subject | Top of funnel | Commitment fear | Acquisition | 2 | S | V1 |
| F48 | Public learning report | All | No shareable proof | Growth loop | 2 | S | V1 |
| F52 | Readiness certificate | Professionals | Nothing to show | Growth loop | 2 | S | V1 |
| F53 | Marks-per-hour planner | Exam | Wasted study time | Conversion | 2 | S | V1 |
| F57 | Maintenance mode | All | Churn at goal completion | Retention | 1 | S | V1 |
| F09 | Voice conversation | Professionals, seniors | Hands-busy, reading difficulty | Higher tier | 4 | C | V2 |
| F14 | Lesson authoring | Teachers | Wrong lessons can't be fixed | Trust | 2 | C | V2 |
| F16 | External import | All | Upload friction | Funnel | 2 | C | V2 |
| F25 | Interactive diagrams | STEM | Static text is flat | Perceived value | 3 | C | V2 |
| F26 | Coding exercises | Professionals | No code practice | Segment access | 4 | C | V2 |
| F27 | Scenario assignments | Professionals | Recall ≠ capability | Segment access | 3 | C | V2 |
| F31 | Descriptive answer marking | Exam (essay) | Essays unmarked | Big market, big risk | 4 | C | V2 |
| F43 | Pronunciation feedback | Language | No speaking practice | Later market | 3 | C | V2 |
| F45 | Generated visuals | All | Concepts are visual | Perceived value | 3 | C | V2 |
| F47 | Interest pathways | Independent | What next after a goal | Expansion | 2 | C | V2 |
| F51 | Teacher class view | Teachers | Prep and marking load | Channel | 3 | C | V1.5 |
| F54 | Knowledge debt detector | STEM | Unexplained failures | Differentiation | 3 | C | V2 |
| F55 | Study group | Students | Isolation, motivation | Viral loop | 3 | C | V2 |
| F56 | Explain-it-back oral | All | Recognition ≠ recall | Differentiation | 3 | C | V2 |
| F35 | Validated simulations | STEM | No labs | Brand, later market | 4 | N | V3 |
| F36 | Illustrative visuals | School | Abstract concepts | Brand | 3 | N | V3 |
| F37 | 3D anatomy | Medical | No 3D access | Later market | 4 | N | V3 |
| F38 | Virtual experiments | School | No lab access | Later market | 4 | N | V3 |
| F39 | Engineering demos | Engineering | No interactive circuits | Later market | 4 | N | V3 |
| F41 | Maths handwriting | Students | Paper workflow | Nice to have | 4 | N | V3 |
| F24 | Learning games | Children | Engagement | Weak link to outcome | 3 | N | V3 |
| F58 | Cohort analytics | Institutions | No institutional view | V2 revenue | 4 | N | V2 |

## 6.2 Three features we are deliberately not building, and why

1. **A general web-search answer engine (a "TOVYO search").** It puts us in direct competition with free assistants on their strongest ground, and it multiplies hallucination and copyright risk. If the learner needs the open web, we link out.
2. **A human tutor marketplace.** It sounds like an obvious extension. It brings supply management, payouts, quality control, cancellations, refunds and a two-sided cold-start — an entirely different company.
3. **A certificate or accreditation programme.** We cannot certify competence credibly as a young company. We can produce an evidence bundle (F52) and say plainly that it is not a credential.
