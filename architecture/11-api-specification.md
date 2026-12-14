# 11. API specification

## 11.1 Conventions

| Item | Convention |
|---|---|
| Base path | `/api/v1` |
| Transport | HTTPS only, JSON in and out, UTF-8 |
| Auth | Session cookie for the web app; `Authorization: Bearer <jwt>` allowed for future clients |
| Versioning | Path version. Additive changes do not bump; breaking changes ship as `/v2` |
| Content type | `application/json`, except uploads (signed URL) and streams (`text/event-stream`) |
| IDs | UUIDv7 strings, opaque to clients |
| Pagination | Cursor-based: `?limit=20&cursor=...`, response `meta.nextCursor` |
| Filtering | Explicit allow-listed query params, validated by Zod |
| Sorting | `?sort=-created_at`, allow-list per route |
| Idempotency | `Idempotency-Key` header required on all POST routes that create money or jobs |
| Rate limits | Per user and per IP, per route class (see §11.10) |
| Errors | Stable `code`, safe `message`, `requestId`, `retryable` |
| Docs | OpenAPI 3.1 generated from Zod schemas, published at `/docs/api` |
| Deprecation | `Deprecation` and `Sunset` headers, 90 days minimum notice |

## 11.2 Route groups

### Auth and account

| Method | Path | Purpose | Auth |
|---|---|---|---|
| POST | `/auth/signup` | Create account (delegates to Supabase) | none |
| POST | `/auth/signin` | Sign in | none |
| POST | `/auth/signout` | End session | session |
| POST | `/auth/password/request` | Start password reset | none |
| POST | `/auth/password/reset` | Complete reset with token | none |
| GET | `/me` | Profile, plan, entitlements, onboarding state | session |
| PATCH | `/me` | Update name, locale, timezone | session |
| PATCH | `/me/preferences` | Explanation level, accessibility, notifications | session |
| POST | `/me/export` | Request a data export (async job) | session |
| POST | `/me/delete` | Request account deletion | session + re-auth |
| GET | `/me/activity` | Recent account activity (audit view) | session |

### Catalog

| Method | Path | Purpose | Auth |
|---|---|---|---|
| GET | `/subjects` | List subject families | none |
| GET | `/curricula` | List curricula, filter by country, level | none |
| GET | `/curricula/:id` | Curriculum with topics and weights | none |
| GET | `/curricula/:id/topics` | Topic tree | none |
| GET | `/curricula/:id/exam-analysis` | Public topic frequency analysis | none |
| GET | `/search` | Search topics and courses | optional |

### Courses

| Method | Path | Purpose | Auth |
|---|---|---|---|
| POST | `/courses` | Create a course from documents or a description | session + entitlement |
| GET | `/courses` | List my courses | session |
| GET | `/courses/:id` | Course with modules, topics, status | session + access |
| PATCH | `/courses/:id` | Rename, change goal type, archive | owner |
| DELETE | `/courses/:id` | Soft delete | owner |
| POST | `/courses/:id/topic-map/confirm` | Confirm the generated topic map | owner |
| GET | `/courses/:id/topic-map` | Current draft or confirmed map | access |
| POST | `/courses/:id/generate` | Start lesson and item generation (async) | owner + entitlement |
| GET | `/courses/:id/coverage` | Syllabus coverage and weights | access |
| GET | `/courses/:id/share-link` | Create or fetch a read-only link | owner |

### Documents

| Method | Path | Purpose | Auth |
|---|---|---|---|
| POST | `/documents/upload-url` | Get a signed upload URL | session + quota |
| POST | `/documents` | Confirm upload and enqueue ingest | owner |
| GET | `/documents` | List my documents with status | session |
| GET | `/documents/:id` | Document detail, pages, warnings | owner or staff |
| GET | `/documents/:id/status` | Progress for the ingest job | owner |
| DELETE | `/documents/:id` | Delete document, chunks, vectors | owner |
| POST | `/documents/:id/reprocess` | Retry failed stages | owner + quota |
| GET | `/documents/:id/pages/:n` | Page text and layout, for citation preview | owner |

### Lessons and tutor

| Method | Path | Purpose | Auth |
|---|---|---|---|
| GET | `/lessons/:id` | Lesson blocks, sources, verification level | access |
| POST | `/lessons/:id/complete` | Mark complete, create evidence for the check | session |
| POST | `/conversations` | Start a conversation for a course or lesson | session + quota |
| GET | `/conversations/:id` | Conversation with messages and citations | owner |
| POST | `/conversations/:id/messages` | Send a message; streams SSE | session + quota |
| POST | `/messages/:id/feedback` | Helpful, wrong, unsafe | owner |
| POST | `/messages/:id/dispute` | Dispute an answer for review | owner |

Streaming contract:

```
POST /api/v1/conversations/:id/messages
{ "content": "why does convolution commute?", "clientMessageId": "..." }

200 text/event-stream
event: token        data: {"text":"Convolution "}
event: token        data: {"text":"is commutative "}
event: citation     data: {"claimIndex":0,"chunkId":"...","page":42}
event: state        data: {"verification":"checking"}
event: done         data: {"messageId":"...","verification":"ok","quotaRemaining":148}
event: error        data: {"code":"AI_TIMEOUT","retryable":true}
```

### Practice and assessment

| Method | Path | Purpose | Auth |
|---|---|---|---|
| POST | `/practice-sets` | Create a drill, mixed, revision or diagnostic set | session + quota |
| GET | `/practice-sets/:id` | Set with items (answers withheld) | owner |
| POST | `/attempts` | Start an attempt | session |
| GET | `/attempts/:id` | Attempt state and remaining items | owner |
| POST | `/attempts/:id/responses` | Submit a response, get a mark | owner |
| POST | `/attempts/:id/submit` | Close the attempt | owner |
| POST | `/responses/:id/dispute` | Dispute an AI mark | owner |
| GET | `/mocks` | Available mocks for a curriculum | session |
| POST | `/mocks` | Start a timed mock | entitlement |

### Progress

| Method | Path | Purpose | Auth |
|---|---|---|---|
| GET | `/progress/summary` | Four-item dashboard payload | session |
| GET | `/progress/topics` | Mastery per topic, sortable | session |
| GET | `/progress/readiness` | Readiness band with evidence | session + course |
| GET | `/progress/history` | Snapshots over time | session |
| GET | `/revision/queue` | Due items for today | session |
| POST | `/revision/queue/:id/complete` | Mark a revision item done | session |
| GET | `/reports/weekly` | Latest weekly report | session |
| GET | `/plans/current` | Current plan and sessions | session |

### Plans and goals

| Method | Path | Purpose | Auth |
|---|---|---|---|
| POST | `/goals` | Create a goal | session |
| PATCH | `/goals/:id` | Change date, time, success definition | owner |
| POST | `/goals/:id/plan` | Generate or regenerate a plan | owner |
| GET | `/plans/:id` | Plan with sessions and shortfall | access |
| PATCH | `/plan-sessions/:id` | Mark done, skipped, moved | owner |

### Personalization and discovery

| Method | Path | Purpose | Auth |
|---|---|---|---|
| GET | `/recommendations/next` | One next action with a reason | session |
| POST | `/recommendations/:id/act` | Record that the learner acted | session |
| GET | `/explore/:subject` | Subject taste content | none |
| POST | `/outcomes` | Report an exam result (consented) | session |

### Billing

| Method | Path | Purpose | Auth |
|---|---|---|---|
| GET | `/plans` | Available plans and prices by region | none |
| GET | `/subscription` | Current subscription and entitlements | session |
| POST | `/subscription/checkout` | Create a checkout session | session |
| POST | `/subscription/cancel` | Cancel at period end | session |
| POST | `/subscription/resume` | Undo a scheduled cancel | session |
| POST | `/billing/portal` | Provider customer portal link | session |
| GET | `/invoices` | Invoice list | session |
| POST | `/webhooks/stripe` | Payment events | signature |
| POST | `/webhooks/razorpay` | Payment events | signature |
| GET | `/usage` | Quota counters and reset dates | session |

### Admin

| Method | Path | Purpose | Auth |
|---|---|---|---|
| GET | `/admin/users` | Search users | admin |
| GET | `/admin/users/:id` | Profile, subscription, usage | admin or support |
| POST | `/admin/users/:id/plan` | Change plan, with reason | admin |
| POST | `/admin/users/:id/refund` | Issue refund | admin |
| GET | `/admin/review-queue` | Disputes and flagged content | admin or support |
| POST | `/admin/review-queue/:id/resolve` | Resolve with a note | admin |
| POST | `/admin/content/:id/takedown` | Takedown a document | admin |
| GET | `/admin/usage/cost` | Cost by feature and model | admin |
| GET | `/admin/jobs` | Job health, failures, retries | admin |
| POST | `/admin/flags/:key` | Toggle a feature flag | admin |
| GET | `/admin/audit` | Audit log query | admin |

## 11.3 Response examples

Tutor message (non-streaming variant, used for high-risk tasks):

```json
{
  "data": {
    "messageId": "0193f0c2-...",
    "role": "assistant",
    "content": "Convolution commutes because the operation is symmetric in ...",
    "citations": [
      { "claimIndex": 0, "documentId": "0193...", "page": 42, "verified": true }
    ],
    "verification": "ok",
    "suggestedNext": { "kind": "practice", "topicId": "0193...", "reason": "2 of 3 attempts correct" }
  },
  "meta": { "requestId": "req_01HQ..." }
}
```

Response submission:

```json
{
  "data": {
    "isCorrect": true,
    "score": 8,
    "maxScore": 8,
    "markingMethod": "numeric",
    "explanation": "Correct: the impulse response is 2δ(t).",
    "masteryAfter": { "state": "proven", "confidence": 0.74 },
    "nextAction": { "kind": "revision", "dueOn": "2027-01-04" }
  },
  "meta": { "requestId": "req_01HQ...", "quotaRemaining": 148 }
}
```

## 11.4 Error codes

| HTTP | Code | When |
|---|---|---|
| 400 | `VALIDATION_ERROR` | Body or query failed schema, with field details |
| 401 | `UNAUTHENTICATED` | No session or expired token |
| 403 | `FORBIDDEN` | Wrong role, not the owner |
| 403 | `ENTITLEMENT_REQUIRED` | Plan does not include the feature |
| 404 | `NOT_FOUND` | Resource absent or not visible to this principal (same response for both, to avoid enumeration) |
| 409 | `CONFLICT` | Duplicate resource, concurrent edit |
| 413 | `FILE_TOO_LARGE` | Upload over limit |
| 415 | `UNSUPPORTED_MEDIA_TYPE` | Format not supported |
| 422 | `UNPROCESSABLE` | Semantically valid but impossible: cyclic prerequisite, plan date in the past |
| 402 | `QUOTA_EXCEEDED` | Quota used up, with reset date |
| 429 | `RATE_LIMITED` | With `Retry-After` |
| 409 | `JOB_IN_PROGRESS` | Duplicate long job |
| 503 | `AI_UNAVAILABLE` | Provider down after fallback |
| 504 | `AI_TIMEOUT` | Provider timed out after retry |
| 500 | `INTERNAL_ERROR` | Unexpected, logged, no internals leaked |

Error body:

```json
{
  "error": {
    "code": "QUOTA_EXCEEDED",
    "message": "You have used all 150 tutor replies this month.",
    "requestId": "req_01HQ...",
    "retryable": false,
    "details": { "limit": 150, "used": 150, "resetsAt": "2027-01-01T00:00:00Z", "upgradeUrl": "/plans" }
  }
}
```

## 11.5 Validation rules

- All bodies and query strings parsed by Zod; unknown keys rejected with `.strict()`.
- IDs validated as UUID format before any database call.
- Text fields: max length per field, trimmed, control characters stripped.
- Tutor message: 1–4,000 characters; empty or whitespace-only rejected.
- Upload request: filename sanitised, MIME allow-list, size 1 byte–50 MB.
- Dates: ISO 8601; plan dates must be today or later.
- No client-supplied `userId`, `role`, `plan`, `price`, or `isCorrect` field is ever read.

## 11.6 Authorization per route group

| Group | Rule |
|---|---|
| `/me/**` | Session required; operates only on the caller's rows |
| `/courses/**` | Owner, enrolled learner, or system course for reads; owner or staff for writes |
| `/documents/**` | Owner or staff; staff access is break-glass and audited |
| `/conversations/**` | Owner only |
| `/practice-sets/**`, `/attempts/**` | Owner only; answers withheld until submission |
| `/mocks` | Owner plus `mock` entitlement |
| `/progress/**` | Owner only; aggregate sharing only through a signed share link |
| `/plans`, `/goals` | Owner only |
| `/subscription/**`, `/invoices` | Owner only |
| `/admin/**` | `admin` role; `support` limited to the listed read routes |
| `/webhooks/**` | Provider signature verification, no session |

## 11.7 Rate limits

| Class | Routes | Limit |
|---|---|---|
| Auth | signup, signin, password request | 10 / 10 min per IP, 5 / hour per email |
| Standard read | GET routes | 300 / min per user |
| Standard write | PATCH, POST | 60 / min per user |
| AI chat | tutor messages | 20 / min per user, plus plan quota |
| Generation | course generate, reprocess | 5 / hour per user |
| Upload | upload-url | 30 / hour per user |
| Admin | `/admin/**` | 120 / min per admin |
| Public | catalog and explore | 60 / min per IP |

Implementation: Upstash Redis sliding window, keyed by `user:{id}:{routeClass}`. A 429 returns `Retry-After`.

## 11.8 Idempotency

- `Idempotency-Key` is required on POST routes that create money or long jobs.
- Keys are stored in `idempotency_keys` with a 24-hour expiry and the original response.
- A repeated key returns the stored response with `Idempotent-Replay: true`.
- Webhooks use the provider event id as the key; duplicates are acknowledged and ignored.

## 11.9 Documentation and client generation

- Zod schemas in `packages/contracts` produce OpenAPI 3.1.
- A typed client is generated into `packages/contracts/client` and used by the web app, so a breaking change fails typecheck.
- The docs page renders from OpenAPI, with examples for every route.
- Every route requires a description and an example in the schema, or CI fails.

## 11.10 What this API deliberately excludes

- No public read access to documents or lesson text. Only summaries and analysis are public.
- No bulk export endpoint without a job; exports are asynchronous.
- No GraphQL. No unversioned `/api/*` routes.
- No `?include=` graph expansion; separate routes return related resources.
