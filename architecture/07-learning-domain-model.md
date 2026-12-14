# 7. Universal learning architecture

## 7.1 The problem to solve

TOVYO must teach mathematics, programming, languages, biology, music and professional certifications without becoming seven products. The usual failure is a fixed hierarchy (subject → course → module → chapter → topic → quiz) that fits history and breaks everywhere else.

## 7.2 The answer: a thin spine, pluggable representations

**Spine (universal, all subjects):**

```
Curriculum → Topic → Learning objective → Activity → Evidence
```

Every subject fits this. A French verb conjugation is a topic. A guitar chord change is a topic. A cloud certification domain is a topic. What changes is **what an activity looks like** and **how evidence is produced**.

**Layers above the spine (optional, subject-specific):**

```
Course  → Module → Lesson   (a teaching sequence; optional, because a curiosity learner has no course)
```

**Layers below the spine (optional):**

```
Topic → Activity → Item type → Marking rule
```

The hierarchy in Phase 01 was `Subject → Course → Module → Chapter → Topic → Objective → Activity → Assessment`. This design keeps that as a **default shape** but not a requirement:

- `modules` is optional for shorts; a course can have one implicit module.
- `chapters` are not a separate table. A chapter is a `module` with `parent_module_id`. This avoids four near-identical tables.
- A topic can exist outside a course. `topics` belong to a curriculum, not a course. This is what lets a learner's mastery carry across courses.

## 7.3 Subject representation profiles

Each subject declares a `representation` profile on `subjects.representation`, which switches on capabilities. It is data, and adding a subject family is a row, not a deploy.

```json
{
  "families": ["math"],
  "activity_kinds": ["explain", "worked_example", "numeric", "symbolic", "proof_step"],
  "marking": ["exact", "numeric", "symbolic", "rubric"],
  "renderers": ["text", "katex", "plot2d"],
  "evidence_sources": ["practice", "diagnostic", "mock"],
  "requires_reference_layer": true
}
```

| Subject family | Distinct requirement | How this design handles it |
|---|---|---|
| Mathematics | Formulas, step validity, symbolic equivalence | `kind = 'formula'` chunks; `symbolic` marking; KaTeX rendering; step-level rubric criteria. Note: symbolic equivalence is a real engineering problem, handled by a dedicated checker, not by an LLM judgement |
| Physical sciences | Diagrams, units, numerical models | `renderers: plot2d`, unit checks in numeric marking, figure assets with alt text |
| Engineering | Circuit and mechanism diagrams, design review | V2: diagram engine, later a validated circuit solver. MVP uses figure assets and numeric marking |
| Life sciences | Structure and labelling, higher accuracy bar | L3 verification required; no generated anatomy as fact; figure labelling as an item type |
| Languages | Listening, speaking, vocabulary, grammar | `stt` and `tts` providers registered; `pronunciation` marking in V2; audio assets as first-class |
| Code | Execution, tests, sandboxing | Item type `code` with a sandboxed runner (V2); evidence is test pass/fail, never a model opinion |
| Humanities | Argument, sources, essay quality | Rubric marking with human review path; citation checking; explicitly excluded from MVP marking |
| Professional | Official docs, versioning, scenarios | Version-pinned source documents; `stale-content detection`; scenario item types |
| Arts and hobbies | Audio, notation, performance | Media assets and rubric review; not in MVP |
| Research | Paper comprehension, claim extraction | Grounded reading mode; citation fidelity; not in MVP |

## 7.4 The three registries that keep it extensible

Rather than a class hierarchy, three lookup tables/registries:

1. **Activity types** — code-registered (`explain`, `worked_example`, `numeric`, `mcq`, `short_answer`, `ordering`, `code_run`, `oral_explain`). Each defines: how to render, how to mark, what evidence it produces.
2. **Renderers** — UI components registered by key (`text`, `katex`, `plot2d`, `circuit`, `audio`, `code`). The lesson block carries `kind` and the renderer key.
3. **Evidence adapters** — each activity type maps its result to an `evidence_events` row with `difficulty`, `outcome`, `hints_used`. This is the only way data enters the learner model.

Adding "music theory" means adding topics, a renderer for notation, and an activity kind for listening checks. It does not mean a new service.

## 7.5 Knowledge graph: prerequisites

- `topic_prerequisites` holds a directed acyclic graph per curriculum.
- A trigger check rejects cycles at write time. A cyclic graph would make the planner loop.
- Cross-curriculum prerequisites are allowed through a nullable `source_curriculum_id` and are used for "knowledge debt" (V2).
- The planner uses the graph in two ways: **ordering** (never teach a topic before its prerequisites are at least `practising`) and **repair** (when a learner fails a topic three times, walk up the graph to find a missing prerequisite).

## 7.6 What a "course" is, precisely

| Property | Definition |
|---|---|
| Owner | A learner, or the system |
| Scope | A set of topics from one curriculum, plus a plan |
| Source | Documents, a description, or a curated pathway |
| Version | `topic_map_version` increments when topics are added, removed, or reordered |
| Lifecycle | draft → generating → ready → archived |
| Not | A container of videos, a class, or a cohort |

A course with no plan is possible (exploration). A plan without a course is not.

## 7.7 Activities and evidence mapping

| Activity | Rendered as | Marked by | Evidence produced |
|---|---|---|---|
| Explanation | Lesson block | — | none (reading is not evidence) |
| Worked example | Lesson block | — | none |
| Check question | Inline item | Exact/numeric | `outcome`, difficulty, hints |
| Practice item | Practice set | Exact/numeric/rubric | `outcome`, difficulty, hints, time |
| Diagnostic item | Diagnostic set | Exact/numeric | `outcome`, high weight |
| Mock question | Mock attempt | Exact/numeric/rubric | `outcome`, exam conditions flag |
| Revision item | Revision queue | Exact/numeric | `outcome`, scheduling effect |
| Explain-it-back | Recorder (V2) | Rubric AI + review | `outcome` with low confidence |
| Code exercise (V2) | Editor + tests | Test runner | pass/fail per test case |

Rule from Phase 01: **if a feature cannot produce evidence, it is not a learning feature.** Reading a lesson produces no evidence; that is correct, and it is why reading alone never marks a topic as proven.

## 7.8 Curriculum-agnostic content generation

The generation pipeline never assumes a subject in code. It receives a **content contract**:

```ts
type GenerationRequest = {
  curriculumId: string;
  topicId: string;
  locale: string;
  level: 'simpler' | 'standard' | 'formal';
  representation: RepresentationProfile;   // from subjects
  sourceChunks: ChunkRef[];                // may be empty for curated topics
  constraints: {
    maxWords: number;
    itemCount: number;
    allowedFormats: QuestionFormat[];
    requireCitations: boolean;
    verificationLevel: 'L1' | 'L2' | 'L3';
  };
};
```

The output is validated against the contract. A biology request with `verificationLevel: 'L3'` cannot publish without a review record. A maths request with `allowedFormats: ['numeric','symbolic']` cannot return an MCQ.

## 7.9 Exam-specific logic is data

Phase 01 requires per-market exam intelligence. It is modelled, not coded:

| Concept | Table | Example |
|---|---|---|
| Exam system | `curricula` | "University X, Signals and Systems, 2026" |
| Syllabus point | `topics` | "LTI systems: convolution" |
| Past paper | `exam_papers` | 2021–2025 papers |
| Question mapping | `exam_paper_questions` → `topic_id` | Q3(b) → convolution, 8 marks |
| Aggregate analysis | `paper_topic_stats` | Frequency, mean marks, trend |
| Weight in planning | `topics.exam_weight` | 9.5% of marks |

Adding an exam: ingest syllabus, ingest papers, run the mapper, review the mapping, publish stats. No deploy.

## 7.10 Why this does not become disconnected systems

Four constraints prevent drift:

1. **One evidence schema.** Every subject writes the same `evidence_events` shape. If a new activity cannot produce that shape, it is not integrated.
2. **One planner.** The plan compiler reads topics, prerequisites, mastery and time. It does not know the subject.
3. **One renderer contract.** A renderer receives a block and a locale and returns UI. It cannot fetch data.
4. **One verification ladder.** L1–L4 applies to every subject. A subject that needs higher assurance raises its required level; it does not invent a new process.

## 7.11 MVP subset, and the path out

| MVP | V1 | V2 | V3 |
|---|---|---|---|
| Maths and physical science topics, one curriculum | Second curriculum, second subject family (life sciences, L3) | Code execution, language audio, more curricula | Arts, research, labs, simulations |
| Text and KaTeX renderers | Plot renderer, table renderer | Audio and code renderers | 3D and simulation renderers |
| MCQ, numeric, short answer | Symbolic marking, ordering | Code tests, oral explanation | — |
| One exam corpus | 2–3 exam corpora | 6–10 | Any |

The engine does not change shape across these columns. Only rows and renderers are added.
