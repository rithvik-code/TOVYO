# 17. Testing strategy

## 17.1 What testing is for here

Three failure classes matter more than bugs in the ordinary sense:

1. **A wrong answer shown as fact.** Damages trust permanently.
2. **A privacy leak between learners.** Damages the company legally and ethically.
3. **A cost runaway.** Damages the business silently.

The test plan is weighted toward those three.

## 17.2 Test layers

| Layer | Tool | Scope | Runs |
|---|---|---|---|
| Unit | Vitest | Pure functions: mastery arithmetic, scheduling, validation, pricing, quota math | Every commit |
| Integration | Vitest + test database | Service plus real Postgres, RLS active | Every commit |
| Database / RLS | pgTAP | Policies per table per role | Every commit |
| Contract | Vitest + Zod | OpenAPI matches handlers; response shapes | Every commit |
| AI provider | Vitest + recorded fixtures | Adapter behaviour, retries, timeouts, malformed output | Nightly and on adapter change |
| AI evaluation | Custom harness | Prompt quality on a golden set | Nightly and before prompt activation |
| Document pipeline | Vitest + fixture corpus | 40 real files: text PDF, scan, slides, equations, tables, corrupt | Every commit touching ingest |
| End-to-end | Playwright | Critical journeys in a real browser | Every PR, against preview |
| Performance | k6 | Load scenarios per stage | Before releases, nightly at S2+ |
| Security | Dependency scan, secret scan, ZAP baseline | Known classes | Every PR and weekly |
| Accessibility | axe-core in Playwright | WCAG 2.2 AA on core screens | Every PR |

## 17.3 What must be tested before a feature ships

Minimum bar, enforced by review:

1. **Rules** have unit tests, including boundary values.
2. **One happy path and one failure path** per API route, as integration tests.
3. **RLS** for at least two roles on every table the feature touches.
4. **Quota and rate limit** enforced and tested with a request that exceeds.
5. **Authorization** tested with a request from a different user (must fail).
6. **AI output** validated against a schema; a malformed fixture must produce a typed error, not a crash.
7. **UI** states: loading, empty, error, and one keyboard-only path.
8. **Cost**: a note in the PR stating the expected cost per 1,000 operations.

## 17.4 RLS testing

Every table gets a matrix test:

```sql
-- supabase/tests/courses_rls.sql
begin;
select plan(8);

set local role authenticated;
set local request.jwt.claims = '{"sub":"11111111-1111-1111-1111-111111111111"}';

select is(
  (select count(*) from courses where owner_user_id = '22222222-...'),
  0::bigint,
  'user A cannot see user B courses'
);

select throws_ok(
  $$ insert into courses (owner_user_id, title, goal_type)
     values ('22222222-...', 'x', 'credential') $$,
  '42501',
  null,
  'user A cannot insert a course owned by user B'
);

select * from finish();
rollback;
```

Rules:
- CI fails if a new table has RLS disabled or has no test file.
- Tests run against a branch database with seeded users for each role.
- A forged JWT claim must not grant access; the test asserts this.
- Service-role access is tested separately, because it bypasses RLS and a worker bug is a real risk.

## 17.5 AI testing

### Fixtures, not live calls, in CI
Every adapter test uses recorded request and response pairs. Live calls are made only in a nightly job, with a spending cap of $5 and a hard timeout.

### Adapter tests
| Test | Expectation |
|---|---|
| Normal completion | Parsed text, usage recorded |
| Timeout | Typed error, one retry, no duplicate usage row |
| 429 | Retry after backoff, then fallback model |
| 500 twice | Circuit opens, typed error |
| Truncated JSON | Schema validation fails, one repair attempt, then typed error |
| Empty output | Rejected, not shown |
| Usage with zero output tokens | Recorded, not divided by zero |
| Price table missing a model | Fails loudly at startup |

### Evaluation harness
- **Golden set**: 100 items per launch exam with human-written correct answers, plus 60 tutoring transcripts with rubric scores, plus 30 adversarial injection cases.
- **Metrics**: factual accuracy, citation validity, answer-leak rate, refusal correctness, level appropriateness, latency, cost per answer.
- **Thresholds**: factual accuracy ≥ 95% on the golden set, citation validity ≥ 95%, leak rate 0%, refusal correctness ≥ 90%.
- **Gate**: a prompt version cannot be activated unless it meets or beats the active version on every metric within a tolerance band.
- Results stored in `ai_eval_runs`, with the prompt version, model, date and score.

### Item quality tests
- Every generated item passes schema validation.
- Numeric items: the stated answer satisfies the problem under the independent checker.
- No duplicate stems within a practice set.
- No item whose answer is in the stem.
- Difficulty label within a band of the human-rated difficulty on a 50-item sample.

### Marking tests
- 500 responses with expert marks. Agreement ≥ 98% on objective items and ≥ 85% within one mark on rubric items.
- Disputed marks are reviewed and the verdict is added to the set, so the suite grows.

## 17.6 Document pipeline tests

Fixed corpus of 40 files, each with a known expected result:

| Case | Expected |
|---|---|
| Text PDF, 10 pages | 100% page text, chunks in range, no OCR |
| Scanned PDF, poor quality | OCR used, warning shown, confidence recorded |
| PPTX, 40 slides | Slide titles become headings |
| DOCX with tables | Tables chunked as `kind = 'table'` |
| PDF with equations | Formula blocks preserved as LaTeX |
| 300-page book | Completes under 5 minutes, quota enforced |
| Encrypted PDF | Fails with a clear message, no crash |
| Corrupt file | Fails gracefully, job marked failed, learner informed |
| Duplicate upload | Detected by sha256, no second job |
| EICAR test file | Quarantined, learner informed, nothing parsed |
| ZIP bomb (office) | Rejected at decompression limit |
| No-text image | OCR attempted, warning if confidence low |

## 17.7 End-to-end journeys (Playwright)

Ten journeys, not more:

1. Sign up, verify, complete onboarding, reach a plan.
2. Upload a syllabus, confirm the topic map, generate a course.
3. Complete the first taught lesson and one check question.
4. Take a diagnostic and see a readiness band.
5. Take a practice set, submit an answer, see the mark update mastery.
6. Start a revision session from the queue.
7. Open the dashboard and see four cards with real data.
8. Cancel and resume a subscription (test mode).
9. Delete an account and confirm the sign-in is blocked.
10. Keyboard-only: complete a practice set without a mouse.

Each runs on desktop and on a mobile viewport.

## 17.8 Security tests

| Test | Cadence |
|---|---|
| IDOR sweep: every route called with another user's ids | Every PR for changed routes |
| Auth bypass: every route called without a session | Every PR |
| Role escalation: learner token on admin routes | Every PR |
| Secret scan of the client bundle | Every build |
| Dependency audit | Every PR |
| ZAP baseline against preview | Weekly |
| Prompt injection suite | Nightly |
| File upload fuzzing | Weekly |
| Rate limit verification | Every PR for rate-limited routes |

## 17.9 Performance tests

| Scenario | Load | Pass criteria |
|---|---|---|
| Practice session | 200 concurrent users, 10 items each | p95 submit < 700 ms, no errors |
| Tutor session | 50 concurrent streams | first token p95 < 2 s |
| Dashboard | 300 concurrent reads | p95 < 800 ms |
| Ingest burst | 20 documents at once | queue drains in 10 min, no failure |
| Weekly report | 10,000 users | completes in 30 min |

Load tests run against staging with a production-shaped database, never against production.

## 17.10 Test data and environments

- Factories in `packages/test-utils` create users, courses, documents, items and attempts deterministically.
- Seeded fixtures: one learner with 60 evidence events, one weak course, one ready course.
- No production data in any test environment, ever.
- Preview deployments use a branch database created from migrations plus seed.

## 17.11 CI pipeline

```
1. install (cached)            2. typecheck
3. lint                        4. unit tests
5. build                       6. migration dry run on branch DB
7. RLS tests                   8. integration tests
9. contract + OpenAPI diff     10. secret and dependency scan
11. Playwright on preview      12. axe accessibility checks
```

Merge is blocked on 1–10. Playwright blocks release, not merge, to keep PRs fast.

## 17.12 Coverage and quality gates

- No overall coverage percentage target. It creates gaming.
- Required: every `packages/learning` and `packages/billing` function has a test.
- Required: every API route has an auth and validation test.
- Required: every table has an RLS test.
- Mutation testing on the mastery module at V1, once the algorithm stabilises.

## 17.13 What is not tested and should be before launch

- Real learner outcomes (that is the Phase 01 learning study, not a software test).
- Long-run memory and cost behaviour over a month.
- Payment flows with real cards in a sandbox (needs accounts).
- Load at production scale.
- Accessibility with real assistive-technology users. Automated checks are not a substitute.
