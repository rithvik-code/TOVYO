# 1. Phase 01 review

## 1.1 What Phase 01 approved

The approved product is **TOVYO Study**: upload a syllabus and past papers, get a dated plan, be taught by a grounded Socratic tutor, practise until topics are proven, and receive an honest readiness report.

**In scope at MVP** (Phase 01 §12.2):

| ID | Feature | Architectural consequence |
|---|---|---|
| F01 | Grounded tutor with citations | Retrieval, citation binding, streaming chat |
| F02 | Socratic mode, no-answer default | Server-side policy, intent classification, refusal path |
| F03 | Misconception detection (subset) | Tagged misconception library, evidence mapping |
| F05 | Question generation with verification | Two-pass generation, validation, item store |
| F10 | Goal-to-plan compiler | Scheduler service, plan versioning |
| F11 | Document ingest (PDF, DOCX, PPTX, images) | Async pipeline, OCR, storage, chunks |
| F12 | Syllabus and past-paper mapper | Structured extraction, topic mapping tables |
| F17 | Learner model | Evidence log + derived mastery |
| F18 | Readiness report | Estimation service with confidence and evidence count |
| F19 | Spaced revision scheduler | Scheduling job, revision queue |
| F22 | Practice engine (MCQ, numeric, short answer) | Item types, marking, attempts |
| F28 | Past-paper analysis | Corpus per exam, frequency analysis |
| F33 | Weak-topic drills | Query over mastery |
| F49 | Dashboard | Read models |
| F50 | Weekly report | Scheduled email job |
| Core | Identity, quotas, billing, safety, telemetry | Auth, entitlements, metering, audit |

**Out of scope at MVP**, with the architecture that must still leave room: voice (F09), labs and simulations (F35–F39), coding sandbox (F26), essay marking (F31), native apps, family plan, teacher and parent views, institutions, multiple languages, offline.

## 1.2 Non-functional requirements, extracted

Phase 01 sets numbers; this document turns them into engineering targets.

| ID | Requirement | Target | Source |
|---|---|---|---|
| NFR-01 | Free learner cost | ≤ $0.15/month direct AI cost | Phase 01 §9.3 |
| NFR-02 | Paying learner cost | ≤ $2.00/month; typical $0.40–0.60 on DeepSeek | §9.3, §12.2 |
| NFR-03 | Wrong answer key rate | < 0.5% of items shown | §12.2 |
| NFR-04 | Unsupported claim rate | < 2% of learner-visible claims | §14.1 |
| NFR-05 | Time to first value | ≤ 12 minutes from signup | §14.1 |
| NFR-06 | Week-2 return, week-4 return | ≥ 35%, ≥ 20% | §12.2 |
| NFR-07 | Free-to-paid | ≥ 6% | §12.2 |
| NFR-08 | Marking accuracy | ≥ 98% agreement with expert | §14.1 |
| NFR-09 | Availability | 99.5% MVP, 99.9% by V1 | **[ASSUMPTION]** |
| NFR-10 | Accessibility | WCAG 2.2 AA, no open blockers at release | §11.9 |
| NFR-11 | Privacy | 18+ launch, GDPR + India DPDP readiness | §11.6, §11.5 |
| NFR-12 | Cost visibility | Every AI call attributed to user, course, feature | §7.6 |
| NFR-13 | Abuse control | No unmetered inference, any path | §9.6 |
| NFR-14 | Provider independence | Two providers minimum at V1 | §2.9, ADR-007 |

## 1.3 Functional requirements, grouped

| Group | Requirement | Phase |
|---|---|---|
| Identity | Email/password, OAuth, verification, recovery, deletion, export | MVP |
| Roles | learner, admin, support, system; reserved: teacher, guardian, org_admin | MVP / reserved |
| Documents | Upload 4 formats + images, OCR fallback, delete, version | MVP |
| Courses | Create from documents or description, topic map confirmation | MVP |
| Plans | Generate, version, recompute, show shortfall | MVP |
| Tutor | Streamed chat, citations, level switch, refusal | MVP (level switch V1) |
| Assessment | Generate, serve, mark, dispute, readiness | MVP |
| Mastery | Evidence capture, state transitions, decay | MVP |
| Revision | Queue generation, delivery inside sessions | MVP |
| Billing | Plans, entitlements, quotas, webhooks | Designed now, implemented V1 |
| Admin | User lookup, content review, dispute queue, usage, refunds | V1 |
| Analytics | Funnel, activation, retention, cost | MVP |

## 1.4 Conflicts and gaps found in Phase 01

These need a decision, not a silent assumption.

| # | Issue | Detail | Resolution in this design |
|---|---|---|---|
| C1 | DeepSeek is named as the initial provider, but DeepSeek's public API lists only two chat models and no embedding model | Verified on DeepSeek's pricing page, 14 Dec 2026: models `deepseek-flash` and `deepseek-v4-pro`; no embeddings endpoint is documented | Embeddings come from a second provider behind our own port. See ADR-021 |
| C2 | Phase 01 assumes mid-model pricing ($1/$5 per Mtok) | DeepSeek Flash peaks at $0.30/$1.20, half off-peak | Cost model is conservative. Keep Phase 01 targets, expect lower actual cost |
| C3 | Phase 01 says "one exam per market" but does not name it | Content and QA depend on it | Architecture is exam-agnostic; `curricula` and `exam_papers` are data, not code |
| C4 | Readiness calibration needs pass/fail outcomes, which are not captured | §14.1 makes it the most important metric | Add `outcome_reports` table and a consent flow. Not in MVP UI, but schema exists |
| C5 | Free tier must be generous but capped at $0.15/month | Generosity and cost pull in opposite directions | Quotas are volume-based, model-routed, and atomically enforced. See §15 |
| C6 | Phase 01 excludes under-18s but requires a family plan at V1.5 | Schema and auth must anticipate guardians | `guardian_links` and `age_band` exist from day one, unused at MVP |
| C7 | "One surface, three modes" implies shared state across modes | A session in Practice updates Progress instantly | One Postgres source of truth, event log, server-rendered views |
| C8 | Weekly report must not be a dark pattern | It is also the main retention tool | Report reads from evidence only; no artificial urgency fields |

## 1.5 Requirements that could cause architectural pain later

Ranked by cost if ignored.

1. **The learner model definition will change.** Mastery algorithms will be rewritten two or three times. If state is written in place, every change is a data migration. **Design:** append-only `evidence_events` plus rebuildable projections with `algorithm_version`. Rebuild is a job, not a migration.
2. **Content will be localised, not just translated.** A topic map for one exam differs from another country's. **Design:** every content row carries `locale` and `curriculum_id`; translations live in a side table; nothing is hard-coded in prompts.
3. **Institutions arrive at V2.** They need org isolation, SSO, cohort views, and data-processing agreements. **Design:** nullable `org_id` on tenant rows from day one; RLS policies written against a membership function that has an org branch from the start.
4. **Voice and simulators arrive at V2/V3.** They add streaming binary, long sessions, and GPU-bound work. **Design:** the AI layer is a port, not direct SDK calls; media I/O is a separate provider interface; the worker can grow by queue type.
5. **Billing must never be in the UI.** Phase 01 requires server-side entitlement checks. **Design:** entitlements come from a projection table written only by payment webhooks; the UI reads a boolean.
6. **Cost can run away in one afternoon.** A viral post plus a generous free tier plus no quota is fatal. **Design:** every AI call reserves quota before the call, not after.
7. **Exam corpora are large and legally sensitive.** Bulk past papers create storage and copyright exposure. **Design:** per-course documents, no public sharing of raw text, takedown fields from day one.

## 1.6 Dependencies between Phase 01 decisions and architecture

| Phase 01 decision | Status | Blocks |
|---|---|---|
| D1 Beachhead: university STEM + professional certification | Recommended, not signed | Content schema defaults, exam corpus |
| D2 First exam and market | Open | Ingest corpus, QA plan, launch readiness |
| D3 One surface, three modes | Recommended | Frontend structure (assumed yes) |
| D4 Free tier plus reverse trial | Recommended | Quota tables, trial logic |
| D5 Price band | Recommended | Billing plans rows |
| D6 Integrity stance: refuse graded work | Recommended | Policy service, refusal taxonomy |
| D7 18+ launch | Recommended | Auth age gate, consent text |
| D9 Multi-vendor model routing | Recommended | AI port, adapters |
| D11 Institutions V2 | Recommended | `org_id` reservation |

Architecture proceeds on the recommended values and flags every dependency in [21](21-approvals-before-phase-03.md). If a decision changes, the affected document is listed in that file.

## 1.7 What Phase 02 deliberately does not decide

- The named launch exam (a business decision).
- The final mastery algorithm weights (needs real data; the interface is defined, the constants are not).
- Whether to buy or build OCR and malware scanning (vendor evaluation is a Phase 03 spike).
- The exact visual design system (only the component library and token approach).
- Anything about Labs, 3D, or voice beyond their interfaces.
