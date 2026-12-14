# 3. System architecture

## 3.1 Layers

Nine layers, each with one responsibility. A layer may call downward. It may not call upward except through a shared event.

| # | Layer | Responsibility | Lives in |
|---|---|---|---|
| 1 | Presentation | Routes, layouts, components, accessibility, client state | `apps/web` |
| 2 | Application | HTTP handling, validation, auth checks, response shape, streaming | `apps/web` route handlers |
| 3 | Business logic | Domain rules: plans, sessions, mastery, assessment, entitlements | `packages/domain` |
| 4 | Learning intelligence | Mastery model, scheduler, readiness estimation, recommendations | `packages/learning` |
| 5 | AI orchestration | Provider routing, prompt assembly, validation, retries, cost metering | `packages/ai` |
| 6 | Data access | Typed queries, transactions, RLS-aware scoping, migrations | `packages/db` |
| 7 | Storage | Files, objects, private buckets, signed access | Supabase Storage |
| 8 | Infrastructure | Compute, network, queue, cache, secrets, backups | Vercel, Fly, Supabase, Upstash |
| 9 | Observability | Logs, traces, metrics, cost, alerts, audit | Sentry, Axiom, PostHog, tables |

**The rule that keeps this honest:** a layer never imports from a layer above it. `packages/ai` does not know about HTTP. `packages/domain` does not import a React component. This is enforced by lint rules on import paths.

## 3.2 High-level architecture

```mermaid
graph TB
    subgraph Client
        B[Browser]
        M[Future mobile client]
    end

    subgraph Edge
        V[Vercel edge: CDN, static pages, middleware]
    end

    subgraph App["App runtime: Vercel functions"]
        R[Next.js pages and route handlers]
        A[Application services]
        S[SSE streaming endpoint]
    end

    subgraph Worker["Worker runtime: Fly.io container"]
        W[Job processors]
        O[OCR and PDF parsing]
        Q[pg-boss queue]
    end

    subgraph Data
        P[(Postgres 16)]
        VEC[(pgvector index)]
        ST[(Object storage)]
        RD[(Redis cache)]
    end

    subgraph AI
        PORT[AI provider port]
        DS[DeepSeek]
        EMB[Embedding provider]
        ALT[Fallback chat provider]
    end

    subgraph Obs["Observability"]
        SEN[Sentry]
        AX[Axiom logs]
        PH[PostHog]
        MET[(ai_usage_events)]
    end

    B --> V
    M -.-> V
    V --> R
    R --> A
    A --> PORT
    A --> P
    A --> ST
    A --> RD
    S --> PORT
    A --> Q
    Q --> W
    W --> O
    W --> PORT
    W --> P
    W --> ST
    PORT --> DS
    PORT --> EMB
    PORT --> ALT
    P --- VEC
    R --> SEN
    W --> SEN
    A --> AX
    W --> AX
    R --> PH
    PORT --> MET
```

Notes:
- The database is the only shared source of truth. The worker and the app never talk to each other directly; they meet at Postgres and the queue table.
- AI calls leave the system only through the port.

## 3.3 Component architecture

```mermaid
graph LR
    subgraph Web
        UI[UI components]
        Q1[TanStack Query cache]
        STO[Zustand local stores]
    end

    subgraph API["API route handlers"]
        AUTHZ[Auth guard]
        VAL[Zod validation]
        QUOTA[Quota guard]
        RATE[Rate limiter]
    end

    subgraph Domain
        IDN[Identity service]
        CRS[Course service]
        PLN[Plan service]
        TUT[Tutor service]
        ASM[Assessment service]
        MST[Mastery service]
        BIL[Billing service]
        DOC[Document service]
    end

    subgraph Learning
        SCH[Scheduler]
        RDY[Readiness estimator]
        REC[Recommender]
        DEC[Decay model]
    end

    subgraph AIo["AI orchestration"]
        ROUT[Router]
        PRM[Prompt registry]
        VALD[Output validator]
        METR[Metering]
        CITE[Citation binder]
        SAFE[Safety filter]
    end

    subgraph Data
        QRY[Query layer]
        TX[Transaction helper]
        POL[RLS policies]
    end

    UI --> Q1
    UI --> STO
    Q1 --> AUTHZ
    AUTHZ --> RATE
    RATE --> VAL
    VAL --> QUOTA
    QUOTA --> CRS
    QUOTA --> TUT
    QUOTA --> ASM
    CRS --> PLN
    PLN --> SCH
    TUT --> ROUT
    ASM --> ROUT
    MST --> RDY
    MST --> DEC
    PLN --> REC
    ROUT --> PRM
    ROUT --> VALD
    VALD --> CITE
    CITE --> SAFE
    ROUT --> METR
    CRS --> QRY
    PLN --> TX
    MST --> QRY
    BIL --> QRY
    QRY --> POL
```

## 3.4 Request and response flow: a normal API call

```mermaid
sequenceDiagram
    participant B as Browser
    participant E as Vercel edge
    participant H as Route handler
    participant G as Guards
    participant D as Domain service
    participant DB as Postgres with RLS

    B->>E: GET /api/v1/courses/c_123 with session cookie
    E->>H: forward request
    H->>G: verify session JWT
    G->>G: check role and entitlement
    G->>G: rate limit by user and route
    G->>H: attach principal
    H->>D: getCourse(principal, courseId)
    D->>DB: select scoped by user_id
    DB-->>D: row or none
    D-->>H: domain object or NotFound
    H-->>B: 200 JSON with requestId
```

Rules: the handler never queries the database directly; it calls a domain service. The service never reads `auth.uid()`; it receives a `Principal` object. RLS is the last line of defence, not the first.

## 3.5 Authentication flow

```mermaid
sequenceDiagram
    participant U as User
    participant W as Next.js app
    participant SA as Supabase Auth
    participant DB as Postgres
    participant HK as Access token hook

    U->>W: sign up with email and password
    W->>SA: signUp
    SA->>U: verification email
    U->>SA: click verification link
    SA->>DB: insert auth.users row
    SA->>DB: insert profile via trigger
    U->>W: sign in
    W->>SA: signInWithPassword
    SA->>HK: build JWT
    HK->>DB: read role and plan
    HK-->>SA: claims include role and plan
    SA-->>W: session cookie set httpOnly
    W->>DB: request with JWT
    DB->>DB: auth.uid from JWT, RLS applies
```

Key points:
- The JWT contains `sub`, `role` (app role), and `plan` (entitlement tier). Claims are refreshed on plan change by revoking sessions for that user.
- The service-role key exists only in the worker and in admin scripts. It is never in a client bundle, never in a `NEXT_PUBLIC_` variable.
- Cookie sessions are httpOnly, Secure, SameSite=Lax, refreshed in middleware.

## 3.6 AI request flow

```mermaid
sequenceDiagram
    participant C as Client
    participant H as Tutor handler
    participant QG as Quota guard
    participant T as Tutor service
    participant R as Retriever
    participant P as Provider port
    participant DS as DeepSeek
    participant FB as Fallback provider
    participant V as Validator
    participant DB as Postgres

    C->>H: POST /tutor/messages stream true
    H->>QG: reserve one tutor credit
    QG->>DB: atomic counter update
    QG-->>H: allowed with reservation id
    H->>T: build turn
    T->>R: retrieve passages for course and question
    R->>DB: vector and text search scoped by course
    DB-->>R: passages with page refs
    T->>P: complete request with messages and passages
    P->>P: choose model by task and difficulty
    P->>DS: request with cache-friendly prefix
    alt primary succeeds
        DS-->>P: stream tokens
    else timeout or 5xx or rate limit
        P->>FB: retry once with fallback model
        FB-->>P: stream tokens
    end
    P-->>T: text plus usage
    T->>V: check citations and safety
    V-->>T: accepted text with citation markers
    T->>DB: save message, citations, usage event
    T-->>C: SSE tokens, then a final event
```

Rules:
- The reservation is committed before the call and released if the call fails.
- Usage is written even when the call fails, with `status = error`, so cost is never invisible.
- If the validator removes a claim, the token stream has already been shown. **Design consequence:** streaming text is provisional until the final event. The client renders a subtle "checking sources" state and reconciles on the final event. For high-risk content, the server does not stream; it validates first and returns the whole answer.

## 3.7 Document processing flow

```mermaid
sequenceDiagram
    participant U as User
    participant H as Upload handler
    participant S as Object storage
    participant Q as Queue
    participant W as Worker
    participant DB as Postgres
    participant E as Embedding provider

    U->>H: request signed upload URL with filename and size
    H->>H: validate type, size, plan quota
    H->>DB: create document row status pending
    H->>S: create signed upload URL
    H-->>U: URL and document id
    U->>S: PUT file directly
    U->>H: confirm upload
    H->>Q: enqueue ingest job with idempotency key
    Q->>W: deliver job
    W->>S: download to temp
    W->>W: virus scan, type sniff, checksum
    W->>W: extract text, OCR if needed
    W->>W: detect structure and pages
    W->>DB: write pages, chunks, assets
    W->>E: embed chunks in batches
    W->>DB: write vectors and metadata
    W->>DB: quality checks, set status ready or failed
    W->>Q: enqueue topic map draft job
    U->>H: poll document status
    H-->>U: progress, then ready with topic map
```

Failure handling is in [12](12-background-jobs.md). The learner sees a plain-language status at every step, as Phase 01 requires.

## 3.8 Learning progress update flow

```mermaid
sequenceDiagram
    participant C as Client
    participant H as Answer handler
    participant A as Assessment service
    participant M as Mastery service
    participant DB as Postgres
    participant SCH as Scheduler
    participant RD as Dashboard

    C->>H: POST attempts with response
    H->>A: mark response
    A->>A: objective check or rubric
    A->>DB: insert response and marks
    A->>M: emit evidence events
    M->>DB: append evidence_events immutable
    M->>DB: update topic_mastery projection
    M->>SCH: request revision item when needed
    SCH->>DB: upsert revision_items
    H-->>C: mark, explanation, next action
    C->>RD: load dashboard
    RD->>DB: read projection view
    DB-->>RD: states, weak topics, plan progress
```

The critical separation: **assessment writes evidence; mastery derives state; nothing else writes state.** An AI-generated guess never becomes a mastery value. This is Phase 01's "evidence over encouragement" rule expressed as a data rule.

## 3.9 Layer responsibilities, stated plainly

| Question | Frontend | Backend | Database | AI service |
|---|---|---|---|---|
| Who decides what a learner may see? | Nobody. It only renders what the API returns | Yes, first check | Yes, RLS as last check | No |
| Who validates input? | Yes, for UX | Yes, authoritatively | Constraints as a third check | No |
| Who enforces quotas? | No | Yes, before the call | Atomic counter | No |
| Who decides the next topic? | No | Domain service | Stores the state | Suggests, never decides |
| Who marks an answer? | No | Assessment service | Stores marks | Proposes for written answers only |
| Who decides what is true about the learner? | No | Mastery service | Evidence is source of truth | No |
| Who builds the prompt? | No | AI orchestration | Stores prompt versions | No |
| Who knows the cost? | No | Metering | `ai_usage_events` | Reports tokens |

## 3.10 Deployed topology

```mermaid
graph TB
    subgraph Vercel
        P1[Production app]
        P2[Preview apps per pull request]
        CDN[CDN and static pages]
    end
    subgraph Fly["Fly.io"]
        W1[Worker process]
        W2[Second worker when needed]
    end
    subgraph Supabase["Supabase, eu-central-1"]
        DB[(Primary Postgres)]
        BK[(Backups)]
        AUTH[Auth]
        STO[(Storage)]
    end
    subgraph Third
        RD[Upstash Redis]
        AI1[DeepSeek]
        AI2[Embeddings]
        STR[Stripe]
        RZP[Razorpay]
    end
    P1 --> DB
    P1 --> AUTH
    P1 --> STO
    P1 --> RD
    P1 --> AI1
    P1 --> AI2
    W1 --> DB
    W1 --> STO
    W1 --> AI1
    W1 --> AI2
    STR --> P1
    RZP --> P1
    DB --> BK
```

**Region choice:** one region, EU Central (Frankfurt), for the MVP.
- EU learner data stays in the EU, which removes a large GDPR transfer question.
- India's DPDP framework permits transfer except to restricted countries, so an EU region is workable for Indian users **[ASSUMPTION: confirm with counsel]**.
- Latency from India to Frankfurt is roughly 120–160 ms **[ASSUMPTION, unmeasured]**, acceptable for a text product.
- A second region (Mumbai or Singapore) is a V2 project for institutional and latency-sensitive markets.

## 3.11 Boundaries that must not leak

| Boundary | Enforced by |
|---|---|
| Client cannot call AI provider directly | Provider keys are server-only; no key in any `NEXT_PUBLIC_` variable; CSP blocks unknown origins |
| Client cannot bypass quota | Quota is reserved server-side before the model call |
| Features cannot import the database client | ESLint `no-restricted-imports` rule on `packages/db` outside the data layer |
| Domain cannot import HTTP | Import rules; domain takes `Principal`, not `Request` |
| Worker cannot use the app's session logic | Separate entry point, service-role client, explicit `org`/`user` scoping |
| Admin cannot act without audit | Admin routes write to `audit_log` in the same transaction |
