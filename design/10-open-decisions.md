# 10 — Open decisions and assumptions

Nothing here is finished. Each item names the decision, the options, the
recommendation, and who must settle it.

## Blocking before build

### D-01. Where does "My learning" end and "Progress" begin?

Both could own the plan. Option A: My learning owns the plan, Progress owns
mastery and evidence. Option B: one "Study" area with tabs.

**Recommendation: A.** The plan is about what to do next; progress is about what
is true. Mixing them produced the dashboard we rejected.
**Owner:** product.

### D-02. Is the tutor docked or a page?

A docked panel keeps context; a page gives room for long explanations and history.

**Recommendation:** docked panel on learning surfaces, plus a full-page tutor at
`/tutor` for long sessions and voice. The panel is not a second product; it is the
same component at a different size.
**Owner:** design + frontend. Risk: two implementations drifting.

### D-03. One course at a time, or many?

The dashboard assumes a primary course with others secondary. If real learners
run three courses at once, the "next action" card becomes a list, and the whole
dashboard changes shape.

**Recommendation:** validate in the first 30 users before locking the layout.
**Owner:** product research.

### D-04. How does a learner switch density for a child account?

We promise one product for all ages but the density switch is not yet designed
where it matters (workspace, check).

**Recommendation:** an account-level "Guided" density that enlarges type, hides
the outline, opens the tutor by default and adds read-aloud. Ship behind a flag.
**Owner:** design.

### D-05. Reveal of mastery to a guardian

A parent view is promised in Phase 01 but its content is not designed. It must
not become surveillance.

**Recommendation:** a weekly summary of proven skills and time, never messages,
never keystrokes, and always visible to the learner. Decide before the 13–17
launch.
**Owner:** product + legal.

## Needs validation, not decision

### A-01. Do learners want a daily plan or a to-do list?

We assume a dated plan. Khan-style learners may prefer a queue.

### A-02. Is "readiness" believed?

A percentage with a date is persuasive and dangerous. We label it an estimate and
show its basis. Whether that is enough trust is unknown.

### A-03. Is the Socratic default acceptable to exam candidates?

If a candidate wants the answer at 23:00 the night before, a question-first tutor
may cause churn. Test the "after two genuine attempts" rule with real users.

### A-04. Do learners use Labs, or do they skip them?

Labs are expensive to build. If usage is under 10 %, they should be a small,
curated set rather than a platform feature.

### A-05. Does the record have value outside TOVYO?

An employer-facing record needs verification we cannot yet provide. Until then,
the record is a personal document, and its copy must not imply accreditation.

## Technical constraints that shaped the design

| Constraint | From | Design consequence |
| --- | --- | --- |
| One surface, no sub-brands | Phase 02 ADR-022 | Four nav items, no product switcher |
| 18+ at launch | Phase 02 ADR-023 | No social features, no public profiles, no leaderboards |
| Mastery is deterministic code, not model judgement | Phase 02 | States are computed and shown with their evidence; the UI never says "the AI thinks you know this" |
| DeepSeek has no embedding model | Phase 02 | Upload flow must tolerate a second vendor's latency; the structure-confirm step buys time |
| Streaming answers | Phase 02 | Tutor is built around streaming, with stop, partial-retain and retry |
| Token budget per plan | Phase 01/02 | Usage meters are learner-facing, not just admin-facing |

## Design debt accepted for now

1. The prototype's charts are drawn as static SVG, not a chart library. The
   specification is written; the implementation will need a library decision.
2. The prototype has no real i18n loader. Strings are in English inline. The
   reference sheet gives the key naming so the build starts correctly.
3. The tutor's scripted replies show formatting but not latency behaviour. The
   spec covers streaming, timeout, rate limit and refusal; none is demonstrated.
4. Icon set: 16 brand icons plus ~30 functional icons specified, ~24 drawn.
   Missing icons use text labels in the prototype rather than fake glyphs.

## What would make me change this design

- If fewer than 40 % of learners upload material, the grounded-tutor premise is
  wrong and Explore, not Upload, must become the front door.
- If learners abandon in onboarding, the four-minute promise is wrong and the
  first lesson must come before any question.
- If checks are used more than lessons, TOVYO is an exam product, and the plan
  should be replaced by a drill queue.
