# 7. Product modules and ecosystem

## 7.1 The decision: one surface, three modes

The brief proposes seven modules: Brain, Learn, Explore, Labs, Exam, Voice, Progress.

**Recommendation: keep the module names as internal architecture and ship one product with three visible modes.**

Why the seven-module interface fails:

- **A learner's job is one thing.** "Pass my exam" is not five jobs. Splitting the interface makes the learner choose a mode before they know what they need. That is a decision cost with no benefit.
- **The learner model only works if it is shared.** A separate Exam module that does not see the Learn module's evidence is just another exam app.
- **Each additional surface costs a full build.** Navigation, empty states, onboarding, notifications, accessibility, analytics and QA are multiplied by seven.
- **Modules that are really features look empty.** A "Voice" module with one screen reads as unfinished.
- **It fragments brand.** "One intelligence" is the promise. Seven places to look contradicts it.

Why internal modularity still matters:

- The engineering boundaries are real. Ingest, retrieval, tutoring, assessment, learner model, planning and billing must be separately testable and separately scalable.
- Modularity lets us add a new subject, exam or market without touching the core.
- It lets us sell institution features later without rebuilding.

**Resolution:** internal modules, external modes.

```
Visible modes:            Learn        |        Practice        |        Progress
                          (plan, teach)         (test, revise)           (evidence, next)

Internal modules:  Brain (learner model + policy)  ·  Forge (content pipeline)
                   Tutor (dialogue)  ·  Exam (assessment engine)  ·  Voice (I/O)
                   Explore (discovery surfaces)  ·  Labs (simulation, V3)
                   Core (identity, billing, quotas, safety, telemetry)
```

## 7.2 The internal modules

### TOVYO Brain — the learner model and the decision engine
**Contains:** the per-topic knowledge state, confidence, decay, misconception tags, goal objects, session history, and the policy that decides what happens next.
**Never user-facing as a separate place.** The learner feels Brain as "the app knows me".
**Depends on:** every evidence source.
**Risk:** if Brain is wrong, everything downstream is wrong. It needs a testable specification and a calibration report (does "70% confident" mean 70% correct?).

### TOVYO Forge — content and material pipeline
**Contains:** ingest, OCR, structure detection, chunking, embeddings, syllabus and past-paper mapping, question generation, quality checks, versioning.
**Why separate:** it is the cost centre and the main source of correctness failures. It must be measurable (cost per page, reject rate per generated item) and replaceable.

### TOVYO Tutor — the teaching surface
**Contains:** dialogue policy, Socratic rules, citation binding, level switching, misconception handling, refusal logic.
**Why separate:** it is the product's voice. It must be evaluated against a fixed test set of teaching scenarios, and prompt changes must be regression-tested.

### TOVYO Exam — assessment engine
**Contains:** item types, marking, rubrics, mock exams, readiness estimation, dispute handling, human review queue.
**Why separate:** marking correctness is the highest-risk area and needs its own audit trail.

### TOVYO Voice — the multimodal I/O layer
**Contains:** speech-to-text, text-to-speech, streaming, interruption handling, transcript storage.
**Status:** a capability of the Tutor, not a destination. V2.

### TOVYO Explore — discovery surfaces
**Contains:** subject tasting, pathway suggestions, public learning reports.
**Status:** marketing-adjacent growth surface. It lives at the edges of the product and on the public web.

### TOVYO Labs — simulation
**Contains:** validated engines and illustrative visualisations.
**Status:** V3, partnering first. Not in the launch shell.

## 7.3 Information flow

The system is a loop, not a set of screens. Six flows matter.

**Flow 1 — Material in.**
```
Learner uploads → Forge: OCR, structure, chunk, embed → topic map (draft)
→ learner confirms topic map → Brain attaches goal and prerequisites
```
Failure at any point returns a plain-language explanation to the learner.

**Flow 2 — Plan out.**
```
Brain reads: goal, date, available time, topic map, current knowledge state
→ Plan compiler produces: sessions, order, hours, buffer, risk warning
→ Plan is stored as a versioned object, recomputed weekly
```

**Flow 3 — Session loop.**
```
Brain picks today's objective → Tutor teaches → Practice engine serves items
→ every response becomes an evidence record → Brain updates topic state
→ Brain schedules the next review → session summary written
```
Rule: **no learning event may bypass the evidence record.** If a feature cannot produce evidence, it is not a learning feature.

**Flow 4 — Assessment and readiness.**
```
Evidence record + item bank coverage + exam weights → readiness estimate
→ shown with method, evidence count and confidence
→ low-evidence topics are named explicitly, not averaged away
```

**Flow 5 — Discovery and expansion.**
```
Brain + completed goals → Explore suggests the next pathway
→ a shared public report brings a new learner in
→ the new learner's onboarding starts more accurately because they can state what they already know
```

**Flow 6 — Safety and correction.**
```
Every generated claim → citation check → unsupported claims flagged before display
→ learner dispute → review queue → model/prompt/item fix → regression test
→ telemetry feeds the weekly quality report
```
This flow is a product feature, not an internal chore. It is what makes "proven" believable.

## 7.4 How the learner experiences the ecosystem as one thing

| Moment | What the learner does | What they never see |
|---|---|---|
| Monday, 8 pm | Opens app, sees one objective, does 25 minutes | Plan recomputation, retrieval calls, routing decisions |
| Monday, 8:27 pm | Sees "you can now do X. Two reviews scheduled." | Evidence records, decay estimates |
| Wednesday | Gets a check on Monday's topic inside a new lesson | Spaced-repetition scheduling |
| Friday | Weekly report: 4 topics proven, 2 weak, next step | Model selection, cost controls |
| Sunday | Mock paper, marked, with a dispute control | Rubric engine, review queue |
| Exam week | Exam-day mode | Confidence intervals behind the readiness number |

## 7.5 Module boundaries for Phase 02

| Boundary | Rule |
|---|---|
| Content pipeline vs tutoring | Forge never decides what to teach. Tutor never edits content. |
| Tutoring vs assessment | The tutor cannot mark a graded item. Marking is a separate service with its own prompts and tests. |
| Assessment vs learner model | Assessment returns evidence objects. Brain decides state. Nothing writes state directly. |
| Learner model vs planning | Plan compiler reads state; it cannot write it. |
| Billing vs product | Quotas are enforced by Core, not by UI hiding. A user must never be able to spend unmetered inference. |
| Safety vs all | The output filter and citation checker sit in front of every learner-visible generation, with no bypass flag. |

## 7.6 What this means for Phase 02 architecture (not code, just constraints)

1. **Every model call is metered and attributed** to a user, a course and a feature. Without this, unit economics is blind.
2. **Every generated learner-visible claim is stored with its sources.** This makes audits and disputes possible.
3. **The learner model is a first-class, versioned object**, with migrations, because its definition will change.
4. **Model providers are interchangeable.** Routing policy in one place, no provider SDK calls scattered through the codebase.
5. **Content is versioned.** A lesson, a question and a rubric all have versions, so a result can be explained later.
6. **Modes are views, not apps.** One router, three surfaces, shared state.

## 7.7 The exploration of each proposed module, decided

| Proposed module | Verdict | Reason |
|---|---|---|
| TOVYO Brain | **Build. Internal only.** | The core asset. Must not be a visible destination. |
| TOVYO Learn | **Build. Primary surface.** | The paid job. |
| TOVYO Practice (was Exam) | **Build. Primary surface.** | Evidence generation; merging Exam into Practice avoids a fourth mode. |
| TOVYO Progress | **Build. Primary surface.** | The reason learners stay; also the shareable artifact. |
| TOVYO Explore | **Build, thin, public web first.** | Acquisition, not a tab. Start as landing pages and a subject taste, not a section. |
| TOVYO Voice | **V2 feature, not a module.** | One control inside the tutor. |
| TOVYO Labs | **V3, partner-led.** | Highest cost, weakest link to the paid job. |
| Additional: TOVYO for Teams | **V2.** | Separate product surface for teachers and institutions, after consumer retention is proven. |

## 7.8 Names

Working names, not final. Recommendation for the public product:

- The product is **TOVYO**. No sub-brands at launch.
- Internal engineering names: **Brain**, **Forge**, **Tutor**, **Assessor**, **Planner**, **Core**.
- Later public names, if a module needs one: **TOVYO Labs** (simulations, V3) and **TOVYO for Teams** (V2). Both are descriptive and carry no claim we cannot keep.
