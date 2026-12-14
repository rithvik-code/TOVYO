# 12. Real-time and background processing

## 12.1 What must not block a request

| Operation | Typical duration | Why it cannot be synchronous |
|---|---|---|
| Document ingest (100 pages) | 20–90 s | Exceeds serverless limits; CPU and memory heavy |
| OCR of a scanned book | 2–10 min | Very heavy, failure-prone |
| Embedding a corpus | 10 s–5 min | Batched network calls |
| Lesson generation for a course | 30–120 s | Many model calls |
| Bulk item generation (40 items) | 60–180 s | Volume |
| Plan compilation with full mastery | 2–10 s | Borderline; runs in a job for long plans |
| Weekly report generation | 5–20 s per learner | Batched by cohort |
| Mock marking with written answers | 20–60 s | Model-based, must not stream |
| Data export | 10 s–5 min | Full account traversal |
| Account erasure | 30 s–5 min | Many tables plus storage |
| Analytics rollups | minutes | Aggregation |
| Email dispatch | < 1 s but external | Retried independently |

Everything in this table runs in the worker. The request returns a job id and a status.

## 12.2 Queue design

**Choice: pg-boss on the existing Postgres database.**

- Enqueue is transactional with the data write. A document row and its ingest job commit together, or neither does. With an external queue this becomes a dual-write problem.
- Durable, retryable, scheduled jobs, dead-letter handling, and archiving.
- No extra service to operate at MVP.
- Limits: polling load at high throughput, and queue tables need routine maintenance. Both are acceptable to about 10 million jobs/month.

Queues:

| Queue | Job types | Concurrency | Timeout | Priority |
|---|---|---|---|---|
| `ingest` | `document.ingest`, `document.reprocess` | 2 | 15 min | normal |
| `embed` | `chunk.embed`, `chunk.reembed` | 4 | 10 min | normal |
| `forge` | `course.generate`, `items.generate`, `plan.compile`, `topicmap.draft` | 4 | 10 min | normal |
| `marking` | `attempt.mark_written`, `mock.finalize` | 3 | 5 min | high |
| `reports` | `report.weekly`, `snapshot.daily` | 2 | 10 min | low |
| `email` | `email.send` | 8 | 1 min | low |
| `billing` | `webhook.process`, `subscription.reconcile` | 4 | 2 min | high |
| `maintenance` | `cleanup.temp`, `partition.rotate`, `cache.warm` | 1 | 30 min | low |

Rules:
- Interactive cost work (marking) has higher priority than bulk generation, so a large course build never delays a learner's mark.
- A job never calls another queue synchronously. It enqueues the next step and returns.
- Concurrency is a worker-startup setting, not a hard-coded value.

## 12.3 Job payloads

```ts
type IngestJob = {
  jobId: string;              // idempotency key
  documentId: string;
  documentVersionId: string;
  requestedBy: string;        // user id
  attempt: number;
};

type ForgeJob = {
  jobId: string;
  courseId: string;
  topicIds: string[];
  kind: 'lessons' | 'items' | 'topicmap';
  requestedBy: string;
  budgetMicros: number;       // hard cost ceiling for this job
};
```

Every payload carries `requestedBy` so cost is attributable and so a job can be cancelled when the user deletes the resource.

## 12.4 Lifecycle

```mermaid
stateDiagram-v2
    [*] --> queued
    queued --> running: worker picks up
    running --> succeeded: all steps done
    running --> retrying: transient error
    retrying --> running: backoff elapsed
    running --> failed: permanent error or max attempts
    queued --> cancelled: user deleted resource
    running --> cancelled: cooperative cancel
    failed --> queued: manual retry by staff
    succeeded --> [*]
    failed --> [*]
    cancelled --> [*]
```

| Setting | Value |
|---|---|
| Max attempts | 4 for ingest and embedding, 2 for generation |
| Backoff | 5 s, 30 s, 2 min, 10 min, with jitter |
| Retryable errors | Network, 429, 5xx, timeout, lock contention |
| Non-retryable | Invalid file, unsupported format, quota exceeded, validation failure, policy refusal |
| Dead letter | `failed` state with the error and last payload; visible in admin |
| Cooperative cancel | Worker checks a `cancelled` flag between steps and at chunk boundaries |
| Orphan detection | Jobs running longer than 3× their timeout are marked failed by a sweeper |

## 12.5 Idempotency

- Job id is derived: `ingest:{documentVersionId}`, `forge:items:{courseId}:{topicHash}:{version}`.
- Duplicate enqueue with the same id is ignored.
- Each step is idempotent: chunks are written with `unique(document_version_id, chunk_index)` and upserted; embeddings keyed by `chunk_id`; usage events are only written once per job step, keyed by `request_id`.
- A resumed job re-does the last incomplete step, not the whole job.

## 12.6 Progress reporting

`job_progress` holds what the learner sees:

```sql
create table job_progress (
  job_key text primary key,
  user_id uuid not null references profiles(id) on delete cascade,
  stage text not null,           -- scanning, extracting, chunking, embedding, generating
  percent int not null check (percent between 0 and 100),
  message text,                  -- plain language, learner-facing
  updated_at timestamptz not null default now()
);
```

- The API returns progress by polling (`GET /documents/:id/status`) every 2 s while the document page is open.
- Server-Sent Events are used only for tutor streaming at MVP. Polling is simpler, cache-friendly and sufficient for progress.
- Progress is honest: if a step is unknown, the message says "reading the file", not a fake percentage.
- Messages are written for learners: "Reading page 42 of 118", not "chunking batch 7".

## 12.7 Worker process

```
apps/worker/src/index.ts
  ├── start queues by env QUEUES="ingest,embed,forge,marking"
  ├── health endpoint on :8080/healthz  (queue lag, db ping)
  ├── graceful shutdown: stop polling, finish in-flight, exit
  └── per-job context: requestId, jobId, attempt, logger
```

Operational rules:
- One process per queue group; scale by adding machines, not by raising concurrency beyond CPU.
- OCR runs in a child process so a crash cannot take down the worker.
- Temp files are written to `/tmp` and removed in a `finally` block.
- The worker uses the service-role database client, so every query must include an explicit `user_id` or `course_id` scope. A lint rule bans unscoped deletes and updates in worker code.

## 12.8 Scheduling

| Job | Schedule | Notes |
|---|---|---|
| `snapshot.daily` | 02:00 UTC | Mastery snapshots for active learners |
| `revision.build` | 03:00 UTC per learner timezone bucket | Build tomorrow's revision queue |
| `report.weekly` | Sunday 17:00 in the learner's timezone | Weekly email |
| `billing.reconcile` | Hourly | Compare provider state with local subscriptions |
| `usage.rollup` | Hourly | Aggregate AI cost by feature and day |
| `partition.rotate` | Monthly | Create next partitions, archive old ones |
| `cleanup.temp` | Daily | Delete expired temp objects and idempotency keys |
| `cache.warm` | Daily | Pre-generate common beginner explanations |

Timezone note: `report.weekly` runs per timezone bucket, not per user, to avoid thousands of cron entries.

## 12.9 What the MVP needs, plainly

At MVP, with under 1,000 active users:
- **One worker machine** running all queues except maintenance.
- **pg-boss** with the default polling interval of 1.5 s.
- **No Redis queue**, no Kafka, no managed workflow engine.
- **No webhook-driven real-time UI**; progress polling is enough.

What would force a change:

| Signal | Change |
|---|---|
| Queue wait p95 above 60 s | Add a second worker machine |
| Postgres CPU above 70% from queue polling | Raise polling interval, then move to a dedicated queue |
| More than ~10M jobs/month | Move to a dedicated queue (BullMQ or a managed service) with the same interfaces |
| Jobs needing multi-step durable orchestration with human approval | Add a workflow engine (Inngest or Temporal) |
| Real-time collaboration required | Add WebSockets or a managed realtime channel |

None of these is needed at launch, and each is an interface change behind `packages/jobs`, not a rewrite.
