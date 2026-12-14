# 01 — Design philosophy

## The interface in one sentence

TOVYO shows one true next step, and gets out of the way while you take it.

Everything below follows from that. A learner arrives with a subject, a deadline
and a limited amount of attention. The interface has one job: spend as little of
that attention as possible on the software.

## What the interface must communicate

| Quality | How it is built, not claimed |
| --- | --- |
| Intelligence | The product states what it knows about you, and what it does not. "3 of 9 skills proven" beats a decorative ring. |
| Simplicity | One primary action per screen. Four navigation items, not nine. |
| Curiosity | Explore is a real place with real depth, not a marketing banner. |
| Exploration | Prerequisites are visible, so a learner can see the map, not just the next room. |
| Trust | Every tutor claim carries a source chip or an "unverified" label. |
| Personalisation | The dashboard changes by stage: new, active, returning, at risk. |
| Progress | Mastery per skill, with the evidence that produced it. |
| Creativity | Labs and diagrams let a learner change a parameter and watch the idea move. |
| Calm | Paper ground, one accent, no animation over 320 ms. |

## Six tensions, and the decision for each

### 1. Minimalism against functionality

**Decision: the screen is minimal, the product is not.**

We do not remove features to look clean. We sequence them. A new learner sees
three things: what to do next, how far along they are, and where to ask a
question. Power sits one level down — inside the lesson, inside the tutor panel,
inside the command palette. Nothing is hidden that a learner needs to finish a
task; several things are hidden that they do not need yet.

Test: can the primary task be completed without opening a menu? If no, the
screen is wrong.

### 2. Visual beauty against readability

**Decision: readability wins, every time.**

No text on images. No low-contrast grey. No decorative type. A serif is used for
long reading because it reads better at 18 px, not because it looks premium. The
brand's calm palette is the beauty; we do not add ornament on top of it.

Test: at 200 % zoom and in bright sunlight, is every word still easy to read?

### 3. Animation against performance

**Decision: motion explains, never entertains, and never blocks.**

Nothing is allowed to delay an action. Durations are 80–320 ms in the product.
No animation is required to understand a state change. Every animation has a
static equivalent, and `prefers-reduced-motion` removes all of them.

Test: switch reduced motion on. Is the product still complete? If not, the
animation was carrying information that belongs in the layout.

### 4. Personalisation against consistency

**Decision: the container is constant, the content is personal.**

Navigation, header, buttons, spacing and motion never move. What changes is what
fills them: the plan, the recommended topics, the empty state, the review queue.
A learner who switches subject must not have to relearn the interface.

Test: take a screenshot of two subjects. The layout should be identical; only
the content should differ.

### 5. Information density against simplicity

**Decision: density is earned per surface.**

A dashboard is sparse. A progress table is dense. A reading screen is a single
column. The rule is not "always simple" — it is "dense only where the user came
to compare numbers". Tables get tabular figures, 12 px meta and horizontal
scroll, not fewer columns.

Test: does this screen exist for reading, for deciding, or for comparing? Each
has one correct density.

### 6. Beginner-friendliness against depth

**Decision: the same screen serves both; the defaults differ.**

An expert sees the same workspace as a beginner, with the tutor panel closed,
the outline visible and keyboard shortcuts on. A beginner sees the tutor open,
the outline collapsed and plain-language labels. Nothing is a separate "simple
mode" that feels like a different product.

Test: can a 10-year-old and a postgraduate both complete the same lesson without
a settings change?

## Design principles

1. **One primary action.** Every screen has exactly one. Secondary actions are
   text links or quiet buttons.
2. **State is visible.** Loading, empty, error and offline are designed, not left
   to a spinner.
3. **Never blame the user.** Errors name the cause and the next step.
4. **No dead ends.** Every empty state offers one way forward.
5. **Numbers carry units and context.** "12 min proven" not "12".
6. **Motion has a direction.** Things enter from where they came from.
7. **Colour is never the only signal.** Shape and text carry meaning too.
8. **The keyboard is a first-class input.** Every task is completable without a
   mouse, in reading order.
9. **Nothing moves while reading.** The tutor may stream; the page may not.
10. **Respect attention.** No badge counts, no red dots, no streak guilt.

## Audience in the interface

| Learner | What they need | Where the design answers it |
| --- | --- | --- |
| University student (launch) | Upload, plan to a date, grounded answers, practice with mark schemes | Upload flow, plan view, tutor source chips, Check |
| Certification candidate | 30–60 min sessions, readiness estimate, revision schedule | Daily plan, progress readiness, spaced review |
| Exam candidate | Timed mocks, past-paper analysis, weak-topic drills | Check interface, topic table |
| Professional | Small blocks, applied practice, proof of skill | Session length choice, Record |
| Researcher | Citation fidelity, export, quiet tone | Source chips, no casual copy |
| School learner (later) | Large text, one instruction per screen, parent view | Density switch, parent summary, no gamified pressure |
| Older adult | 16 px minimum, 44 px targets, no time pressure | Type floor, touch targets, untimed default |

The youngest and oldest users are the constraint. If the design works for a
10-year-old with a slow phone and a 70-year-old with a large font setting, it
works for everyone between them.
