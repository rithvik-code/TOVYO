# 10. Personalization and learning data architecture

## 10.1 The separation that matters

Phase 01 requires that unreliable AI output can never overwrite verified assessment results. This is expressed as three rules:

1. **Observed facts are appended, never rewritten.** `evidence_events` records what happened: which item, which answer, right or wrong, how much help, when.
2. **Interpretations are derived and versioned.** `topic_mastery` is a projection computed from evidence by a named algorithm version. It can be rebuilt from scratch at any time.
3. **AI suggestions are advisory.** A recommendation or an AI mark of a written answer enters as evidence with a stated confidence, and a human or objective mark always outranks it.

```mermaid
flowchart LR
    R[Response submitted] --> M[Marking]
    M --> O[Objective mark] --> E[evidence_events append]
    M --> A[AI rubric mark] --> E
    E --> P[Mastery projection v3]
    P --> D[Decay update]
    D --> S[Revision scheduler]
    P --> REC[Recommendation]
    E -.-> AU[Audit and rebuild]
```

## 10.2 Data structures

### Evidence event
```ts
type EvidenceEvent = {
  id: string;
  userId: string;
  courseId: string;
  topicId: string;
  source: 'practice' | 'diagnostic' | 'revision' | 'mock' | 'oral' | 'self_report';
  sourceId: string;              // response or attempt id
  outcome: 'correct' | 'partial' | 'incorrect' | 'skipped' | 'hint_assisted';
  difficulty: number;            // 0..1, from the item
  hintsUsed: number;
  weight: number;                // diagnostic > practice > revision
  occurredAt: string;
};
```

`weight` encodes trust, not importance: a diagnostic item answered alone is worth more than a revision item answered after a hint.

### Mastery state
```ts
type TopicMastery = {
  userId: string;
  topicId: string;
  state: 'unknown' | 'introduced' | 'practising' | 'proven' | 'retained' | 'fragile';
  confidence: number;            // 0..1, calibrated
  evidenceCount: number;
  consecutiveCorrect: number;
  lastEvidenceAt: string | null;
  lastCorrectAt: string | null;
  decayedAt: string | null;
  misconceptionTags: string[];
  algorithmVersion: string;
};
```

### State machine

| From | To | Condition |
|---|---|---|
| unknown | introduced | first taught lesson completed, no practice yet |
| introduced | practising | first evidence event |
| practising | proven | 2 correct on unseen items at target difficulty, on different days, no hints |
| proven | retained | a delayed re-test 7+ days later is correct |
| proven / retained | fragile | any later check fails |
| fragile | proven | 2 further corrects |
| any | unknown | algorithm version bump that invalidates the evidence (rare) |

The UI uses these words. "Mastered" is reserved for `proven` + `retained`, as Phase 01 requires.

## 10.3 What the mastery algorithm must do

Specification, not implementation, because constants will be tuned with real data:

1. **Weight evidence by difficulty and independence.** A hard item answered without help is stronger than an easy one.
2. **Discount repeated items.** Answering the same item twice is not double evidence. Cap repetition per item at 1.5 events.
3. **Discount hint-assisted answers.** Correct after two hints counts as `partial`.
4. **Require spaced confirmation.** Proven needs two separate days, not two minutes.
5. **Decay with time and disuse.** Confidence decays from the last correct evidence; the decay rate depends on how many spaced repetitions the topic has.
6. **Stay calibrated.** If the model says 0.8, roughly 80% of such topics should be answered correctly on a later unseen test. This is measured monthly.
7. **Be deterministic.** Same evidence, same state. No randomness, no model call. This is ordinary code, not an LLM.
8. **Be rebuildable.** A rebuild job replays evidence for a user or for everyone, writing a new `algorithm_version`.

Why not let the model decide mastery: it would be unauditable, unstable between runs, and impossible to calibrate. The LLM generates items and marks written answers; the mastery arithmetic is plain code.

## 10.4 Revision scheduling

| Input | Use |
|---|---|
| Last correct date | Base for the interval |
| Number of successful repetitions | Interval multiplier |
| Evidence on failure | Reset to a short interval and add a re-teach step |
| Exam date | Compress intervals as the date approaches |
| Available minutes per day | Cap the daily queue |
| Topic exam weight | Prioritise high-weight topics when time is short |

MVP algorithm: a scheduling curve with intervals of 1, 3, 7, 16, 35 days, adjusted by difficulty and failures. It is deliberately simple and explainable. SM-2-style ease factors are stored (`revision_items.ease`) so the algorithm can improve without a schema change.

Constraints:
- Maximum 12 revision items per day per learner.
- Revision appears inside lessons where possible, not as a separate destination.
- A revision item never uses a question the learner saw in the last 7 days.

## 10.5 Readiness estimation

Readiness answers "am I ready for the exam?" It must show its evidence.

```
readiness = weighted coverage of exam-weight topics at proven state
            × recency factor
            × mock performance factor
```

Rules:
- Report a **band**, not false precision: "moderately ready", "not yet ready", "no evidence".
- Always show: topics proven / total, evidence item count, days since last mock.
- Refuse to estimate when evidence is below a floor (fewer than 20 items or fewer than 5 topics). Say "not enough evidence".
- Never compare the learner to other users. Only to their own past and to the exam threshold.

Calibration loop: `outcome_reports` captures what happened. The estimator's predicted band is compared with reported outcomes quarterly. Phase 01 makes this the most important metric, and it cannot exist without this table.

## 10.6 Preference learning

| Signal | Stored | Effect |
|---|---|---|
| Explanation level chosen | `user_preferences.explanation_level` | Default for new sessions |
| Sessions abandoned early | Derived from `plan_sessions` | Plan offers shorter sessions |
| Accuracy above 90% three sessions running | Derived | Difficulty rises |
| Frequent use of "simpler" | Derived | Level default drops |
| Best study time of day | Derived | Weekly report suggests that window, never a push notification |

Preferences are learned only from behaviour in the learner's own data, and every learned preference is visible and editable in settings. No dark-pattern personalisation.

## 10.7 What the AI is allowed to do to personalisation data

| Action | Allowed | Guard |
|---|---|---|
| Suggest the next topic | Yes | Advisory; the planner decides |
| Mark a written answer | Yes | Recorded as `marking_method = rubric_ai` with confidence |
| Propose a misconception tag | Yes | Stored in evidence metadata, not in `topic_mastery` directly |
| Change a mastery state | No | Only the projection job writes it |
| Delete evidence | No | Nothing in the app deletes evidence |
| Change a plan silently | No | Every replan creates a new plan version and tells the learner what changed |

## 10.8 Scale and performance

| Concern | Design | Trigger |
|---|---|---|
| Row growth | `evidence_events` is append-only and grows fastest | Monthly partitions at 20M rows |
| Projection latency | Update after each response, in the same transaction as the response | Keep under 30 ms |
| Rebuild cost | Rebuild per user on demand; nightly for `fragile` topics only | Full rebuild is an admin job |
| Dashboard reads | Read from `topic_mastery` and a daily `mastery_snapshots` row, not from evidence | — |
| Cold start | New users have no evidence | Diagnostic creates the first 12–20 events |

## 10.9 Reserved for adaptive experimentation

- `algorithm_version` allows A/B comparison of mastery models on the same evidence.
- `mastery_snapshots` gives a time series without scanning evidence.
- `recommendations` has `shown_at` / `acted_at`, which is enough to measure whether advice works.
- No bandit or RL system at MVP. Phase 01's rule applies: do not optimise engagement, optimise proven topics.
