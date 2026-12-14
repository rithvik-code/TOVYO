# 4. Application and codebase architecture

## 4.1 Modular monolith: yes

**Decision:** one deployable web app plus one worker process, in one repository, with strict internal module boundaries. Not microservices.

Why:
- A team of 2–5 people cannot operate many services. Every service adds a deploy pipeline, a network failure mode, a schema version to coordinate, and an on-call burden.
- The product's hard problems are correctness and cost, not throughput.
- Module boundaries in code give 80% of the isolation benefit at 5% of the cost.

What keeps it modular anyway:
- Enforced import rules between packages.
- One package per domain, with a public `index.ts` and no deep imports.
- Database tables owned by one module; cross-module reads go through the owning module's service or a read model.
- AI, billing and documents are packages with interfaces that can later become services without changing callers.

### When to split a service out

| Trigger | Split | Evidence threshold |
|---|---|---|
| Worker CPU or memory saturates the app | Already split as `apps/worker` | From day one |
| Ingest volume delays other jobs | Separate ingest queue and process | Queue wait > 60 s at p95 |
| Retrieval latency degrades | Dedicated retrieval service or vector store | Retrieval p95 > 150 ms |
| Billing needs PCI-adjacent isolation | Billing service | Never at MVP; provider handles PCI |
| A native app needs an independent API cadence | Standalone API service | When a mobile client ships |
| Institutions need SSO and regional hosting | Separate regional deployment | V2 contract signed |

Trigger rule: split only after a measured threshold is crossed three weeks in a row. No splitting because a diagram looks nicer.

## 4.2 Repository layout

```
tovyo/
├── apps/
│   ├── web/                        # Next.js 15 app: pages, route handlers
│   │   ├── src/app/                # routes only, thin
│   │   │   ├── (marketing)/        # public pages, static
│   │   │   ├── (auth)/             # sign in, sign up, verify
│   │   │   ├── (app)/              # authenticated shell
│   │   │   │   ├── learn/
│   │   │   │   ├── practice/
│   │   │   │   ├── progress/
│   │   │   │   └── settings/
│   │   │   └── api/v1/             # route handlers, no business logic
│   │   ├── src/components/         # shared UI, design system
│   │   ├── src/features/           # feature UI modules
│   │   ├── src/lib/                # client utilities, api client
│   │   └── middleware.ts
│   └── worker/                     # long-running Node process
│       ├── src/queues/             # one file per queue
│       ├── src/processors/         # one folder per job type
│       └── src/index.ts
├── packages/
│   ├── db/                         # schema, queries, migrations
│   ├── domain/                     # business rules per module
│   ├── learning/                   # mastery, scheduler, readiness
│   ├── ai/                         # provider port, adapters, prompts, validation
│   ├── contracts/                  # Zod schemas, OpenAPI, generated client
│   ├── config/                     # env parsing, constants, feature flags
│   ├── ui/                         # design tokens, primitives
│   └── test-utils/                 # factories, fixtures, DB harness
├── supabase/
│   ├── migrations/                 # SQL, forward only
│   ├── policies/                   # RLS policies, tested independently
│   └── seed/                       # local seed data
├── docs/                           # ADRs, runbooks, API docs
├── infra/                          # terraform (later), fly.toml, vercel.json
├── .github/workflows/
├── package.json
├── pnpm-workspace.yaml
└── turbo.json
```

## 4.3 Responsibilities, defined

| Location | Owns | Must not contain |
|---|---|---|
| `app/**/page.tsx` | Fetch data for a route, compose components, set metadata | Business rules, direct SQL, quota logic |
| `app/**/layout.tsx` | Shell, navigation, providers, auth gate for a segment | Data fetching for content pages |
| `components/ui` | Presentational primitives (Button, Dialog, Table) | Domain knowledge, data fetching |
| `features/<name>` | One product feature's UI, hooks, and local state | Cross-feature imports |
| `app/api/v1/**` | Parse, validate, authorize, delegate, shape response | Any business rule |
| `packages/domain/*` | Rules: can this plan be generated, is this topic proven, what does the entitlement allow | HTTP, React, provider SDKs |
| `packages/learning/*` | Mastery update, decay, scheduling, readiness | Data access outside its repository |
| `packages/ai/*` | Prompt assembly, routing, adapters, validation, metering | Domain state decisions |
| `packages/db/queries` | Typed queries, transactions | Business rules |
| `jobs` (worker) | Orchestrate long tasks, retries, progress | User-facing formatting |
| `middleware.ts` | Session refresh, coarse redirects, security headers | Database calls, business rules |

## 4.4 Feature module shape

Each feature folder is self-contained:

```
features/practice/
├── components/          # SessionView, QuestionCard, MarkFeedback
├── hooks/               # usePracticeSession, useSubmitResponse
├── api.ts               # typed calls to /api/v1
├── schemas.ts           # feature-local Zod schemas
├── store.ts             # Zustand store for the live session
└── index.ts             # public surface only
```

Rule: a feature imports from `packages/*`, `components/*` and its own folder. It does not import from another feature. Shared behaviour moves to a package.

## 4.5 Conventions

### Naming
| Item | Convention | Example |
|---|---|---|
| Files | kebab-case | `topic-mastery.ts` |
| Components | PascalCase file matching export | `ReadinessCard.tsx` |
| Hooks | `use` prefix | `usePlanSession` |
| Types and interfaces | PascalCase, no `I` prefix | `TopicMastery` |
| Zod schemas | `XSchema` | `SubmitResponseSchema` |
| Tables | snake_case, plural | `topic_mastery` |
| Columns | snake_case | `last_evidence_at` |
| Booleans | `is_`, `has_`, `can_` | `is_published` |
| Routes | kebab-case, nouns | `/api/v1/practice-sets` |
| Env vars | SCREAMING_SNAKE, prefixed by scope | `SUPABASE_SERVICE_ROLE_KEY` |
| Job types | `noun.verb` | `document.ingest`, `plan.generate` |

### TypeScript standards
- `strict: true`, `noUncheckedIndexedAccess`, `exactOptionalPropertyTypes`.
- No `any` in exported signatures. `unknown` plus a Zod parse at boundaries.
- No non-null assertions (`!`) except in tests.
- Discriminated unions for state machines: `type JobState = {status:'queued'} | {status:'running', progress:number} | ...`.
- Dates are ISO strings in JSON, `timestamptz` in the database, never local time without a zone.
- Money is integer minor units (`amount_minor`, `currency`), never a float.
- IDs are UUIDv7 strings in JSON.

### Error handling
One error type crosses every boundary:

```ts
type AppError = {
  code: AppErrorCode;      // stable, documented
  message: string;         // safe for users, no internals
  requestId: string;
  details?: Record<string, unknown>; // field errors only
  retryable: boolean;
};
```

Rules:
- Throw typed errors in domain code. Never throw strings.
- The API layer maps errors to status codes. A domain never sets a status code.
- Unexpected errors are logged with stack, then replaced by `INTERNAL_ERROR`. Internal messages never reach the client.
- Provider errors are wrapped: `AI_TIMEOUT`, `AI_RATE_LIMITED`, `AI_UNAVAILABLE`, `AI_INVALID_OUTPUT`.
- Every response carries `x-request-id`.

### Component rules
- Server Components by default. `"use client"` only for interactivity, and only at the leaf.
- One component per file. Props typed and readonly.
- No data fetching in a presentational component.
- Every interactive element reachable by keyboard and labelled for screen readers.
- Loading, empty, error and partial states are part of the component's contract, not an afterthought.
- Text never hard-coded in a component; all copy through a message catalog, even with one language, so localisation does not require refactoring.

### Validation
- Zod at every boundary: HTTP body, query params, env vars, job payloads, AI structured output, webhook payloads.
- Database constraints duplicate critical invariants (check constraints, unique indexes). If validation is only in code, a worker bug can corrupt data.
- Never trust a client-supplied ID for ownership. Always resolve through the principal.

## 4.6 API response format

Success:
```json
{ "data": { }, "meta": { "requestId": "req_01H..." } }
```

List with pagination:
```json
{
  "data": [ ],
  "meta": {
    "requestId": "req_01H...",
    "nextCursor": "eyJpZCI6...",
    "hasMore": true
  }
}
```

Error:
```json
{
  "error": {
    "code": "QUOTA_EXCEEDED",
    "message": "You have used all 150 tutor replies this month.",
    "requestId": "req_01H...",
    "retryable": false,
    "details": { "limit": 150, "resetsAt": "2027-01-01T00:00:00Z" }
  }
}
```

Rules: `data` and `error` never appear together. Cursors are opaque. Timestamps are ISO 8601 UTC. Enums are stable strings, never numbers.

## 4.7 Logging standards

| Field | Always | Notes |
|---|---|---|
| `ts` | yes | ISO |
| `level` | yes | debug, info, warn, error |
| `msg` | yes | Short, stable, greppable |
| `requestId` | yes | Same value returned to the client |
| `userId` | when known | Hashed in production logs for non-admin contexts |
| `route` | yes for HTTP | Route pattern, not raw path |
| `durationMs` | yes for HTTP and jobs | |
| `jobId`, `attempt` | yes in worker | |
| `model`, `tokensIn`, `tokensOut`, `costMicros` | yes for AI calls | Cost is logged, not computed later |
| `err` | on error | Name, message, stack |

Never log: prompt text containing learner documents, full tutor messages, email addresses in plain text, tokens, signed URLs, payment details. Log references (`documentId`, `messageId`) instead.

## 4.8 Environment configuration

- One schema in `packages/config/env.ts`, parsed with Zod at boot. The app fails fast if a required variable is missing.
- Three environments: `development`, `preview` (per PR), `production`. Preview uses a separate Supabase branch database, never production data.
- Public variables are explicitly named `NEXT_PUBLIC_*` and contain no secrets. Provider keys, service-role keys, and webhook secrets are server-only.
- Secrets live in Vercel, Fly and GitHub Secrets. No `.env` file in git. `.env.example` lists names only.
- Rotation: quarterly for provider keys, immediately on any suspected leak, and recorded in the runbook.

## 4.9 Testing location

- Unit and integration tests sit beside the code (`*.test.ts`).
- Cross-cutting tests live in `packages/test-utils` and `e2e/`.
- Database and RLS tests are SQL-first, in `supabase/tests`, run in CI against a branch database.
- AI evals live in `packages/ai/evals` with fixtures and a scoring script. See [17](17-testing-strategy.md).

## 4.10 Definition of done for a feature

A feature is complete when all of these are true:

1. Typecheck and lint pass; no `any` added.
2. Unit tests cover the rules, not the framework.
3. An integration test covers the happy path and one failure path.
4. RLS is tested for at least two roles.
5. Quota and rate limit are enforced server-side and tested.
6. Loading, empty and error states exist and are accessible.
7. Logs are emitted with a stable message and a request id.
8. No new dependency without a note in the ADR log.
9. Docs and OpenAPI updated.
10. Cost impact noted in the pull request description.
