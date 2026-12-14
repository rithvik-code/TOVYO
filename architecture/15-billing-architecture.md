# 15. Billing, usage and subscription architecture

Design only. No payment code exists, and none is required for the MVP.

## 15.1 Principles

1. **The provider is not the source of truth.** Local `subscriptions` and `payments` are updated from verified webhooks, and a reconciler corrects drift.
2. **Entitlements are computed, never guessed.** A feature asks a service, not the UI, not a JWT alone.
3. **Quotas are enforced atomically before the spend.** A model call cannot start without a reserved counter.
4. **Billing logic lives in a package, not in components.** `packages/billing` knows nothing about React.
5. **Money is integer minor units with a currency.** No floats, ever.
6. **Every price comes from the server.** The client never sends an amount.

## 15.2 Domain model

```mermaid
flowchart LR
    PL[plans] --> PE[plan_entitlements]
    PR[promo_entitlements] --> EF[effective entitlements]
    PE --> EF
    SUB[subscriptions] --> EF
    EF --> QG[quota guard]
    QG --> UC[usage_counters]
    PG[payments] --> SUB
    WH[webhooks] --> SUB
    WH --> PG
    REC[reconciler] --> SUB
```

- **Plan**: a product tier with a price and a region (`free`, `student`, `pro`, `family`).
- **Entitlements**: a key-value set per plan (`courses.max: 10`, `tutor.replies: 1500`, `ingest.pages: 500`, `voice.enabled: false`).
- **Promo entitlement**: a time-boxed grant on top of a plan (trial, support credit, exam-pack unlock).
- **Effective entitlements** = plan entitlements, then promo grants, then a manual admin override, in that order of precedence.
- **Usage counter**: one row per user, key, and period bucket.

## 15.3 Plans and prices

Indicative rows, from Phase 01 §8.5. Prices are USD, global region:

| Plan | Interval | Price | Key entitlements |
|---|---|---|---|
| `free` | none | 0 | 1 course, 3 docs, 150 tutor replies/month, no voice, basic report |
| `student` | month / year | 799 / 5900 | 10 courses, 500 pages/month, 1,500 replies, mocks, full reports, 1 exam pack |
| `pro` | month / year | 1499 / 11900 | unlimited courses, 2,000 pages/month, 4,000 replies, voice, all packs |
| `family` | month / year | 1999 / 17900 | 5 learners at student level, parent dashboard |

Regional pricing is a row, not a discount code: `plans.region` plus a price in local currency. India pricing is entered as `₹299 / ₹1999` for student **[ESTIMATE from Phase 01]**. Tax handling is delegated to the provider where possible.

## 15.4 Entitlement checks

```ts
type EntitlementKey =
  | 'courses.max' | 'ingest.pages' | 'tutor.replies'
  | 'mock.enabled' | 'voice.enabled' | 'report.full' | 'exam_pack.count';

type CheckResult =
  | { allowed: true; remaining: number; reservationId?: string }
  | { allowed: false; reason: 'limit' | 'plan' | 'trial_expired'; resetsAt: string; upgradeUrl: string };
```

Two kinds of check:

| Kind | Example | Behaviour |
|---|---|---|
| Boolean | `voice.enabled` | Read from effective entitlements, cached 60 s |
| Metered | `tutor.replies` | Atomic increment with a limit condition |

Metered check, one statement, no read-then-write race:

```sql
update usage_counters
   set used = used + $3, updated_at = now()
 where user_id = $1 and key = $2 and bucket = $4
   and used + $3 <= limit_value
returning used, limit_value;
```

If no row is returned, either the limit was reached or no counter exists. A missing counter is created once, in a separate statement with `on conflict do nothing`, then the update is retried once.

Reservation pattern for AI calls:
1. Reserve 1 unit (`reserved = reserved + 1`).
2. On success, convert the reservation to used.
3. On failure, release the reservation.
4. A sweeper releases reservations older than 10 minutes, so a crashed worker cannot lock a user out.

## 15.5 Period buckets

| Key | Bucket format | Reset |
|---|---|---|
| `tutor.replies` | `YYYY-MM` | Calendar month, in the user's timezone for display, UTC for accounting |
| `ingest.pages` | `YYYY-MM` | Calendar month |
| `courses.max` | `lifetime` | Never; it is a count, not a rate |
| `mock.enabled` | `YYYY-MM-DD` | Daily, if limited |

Bucket generation is deterministic: `bucketFor(key, now, timezone)`. Display uses the user's timezone; accounting uses UTC and is stated in the terms.

## 15.6 Subscriptions and lifecycle

```mermaid
stateDiagram-v2
    [*] --> trialing: signup with reverse trial
    trialing --> active: payment succeeds
    trialing --> free: trial ends without payment
    active --> past_due: payment fails
    past_due --> active: payment recovers
    past_due --> canceled: retries exhausted
    active --> canceled: user cancels or period ends
    canceled --> active: user resubscribes
    active --> paused: user pauses
    paused --> active: resume
```

Rules:
- A trial does not require a card. Access is full for 7 days, then drops to `free`.
- `past_due` keeps access for a 3-day grace period with a banner, then drops to `free`. This is honest and reduces involuntary churn.
- `cancel_at_period_end` keeps access until the period ends, then downgrades without deleting data.
- Downgrade never deletes courses. It marks the excess as read-only and shows which ones are locked.
- Resubscribe restores access immediately, with no re-onboarding.

## 15.7 Webhook handling

```mermaid
sequenceDiagram
    participant P as Provider
    participant H as Webhook route
    participant DB as Postgres
    participant Q as Queue
    participant W as Worker

    P->>H: POST /webhooks/stripe with signature
    H->>H: verify signature and timestamp
    alt invalid
        H-->>P: 400
    else valid
        H->>DB: insert subscription_events with event id
        alt duplicate id
            H-->>P: 200 ignored
        else new
            H->>Q: enqueue billing.process
            H-->>P: 200 fast
            Q->>W: process event
            W->>DB: update subscription, payment, entitlements
            W->>DB: audit log
        end
    end
```

Rules:
- Verify the signature with the raw body; never parse first.
- Reject events older than 5 minutes (replay protection), except for reconciliation.
- Respond 200 quickly and process asynchronously. Providers retry on non-2xx.
- Event ids are unique-indexed, so a retry is a no-op.
- Never trust an amount or a plan from the event body alone; re-fetch the subscription from the provider API for state changes.

## 15.8 Refunds, failures and reconciliation

| Case | Handling |
|---|---|
| Voluntary refund | Admin action with reason, emitted to provider, recorded in `payments` and `audit_log`; entitlements removed at once |
| Chargeback | Access suspended, evidence gathered, response submitted within provider deadline |
| Failed payment | Provider retries; local state `past_due`; email at day 1 and day 3 |
| Duplicate payment | Detected by provider id; second payment refunded |
| Webhook missed | Hourly reconciler fetches subscriptions changed in the last 48 h and repairs |
| Plan mismatch | Reconciler sets local state from the provider; audit row records the correction |
| Currency mismatch | Stored per payment; reporting converts at a recorded rate, never silently |

## 15.9 Provider abstraction

```ts
interface BillingProvider {
  id: 'stripe' | 'razorpay';
  createCheckout(input: CheckoutInput): Promise<{ url: string; sessionId: string }>;
  cancelSubscription(id: string, atPeriodEnd: boolean): Promise<void>;
  resumeSubscription(id: string): Promise<void>;
  fetchSubscription(id: string): Promise<NormalizedSubscription>;
  verifyWebhook(raw: string, headers: Headers): WebhookEvent;
  refund(paymentId: string, amountMinor: number, reason: string): Promise<void>;
}
```

Two adapters at launch: Stripe for global cards, Razorpay for India (UPI and local cards). Selection is by the learner's `country_code` and the currency of the plan, overridable in settings.

Both adapters must pass the same contract test suite, run against their test modes.

## 15.10 Idempotency and money safety

- Every checkout uses an idempotency key derived from `(userId, planId, billingPeriod)` for 10 minutes.
- Refunds require a reason and are capped at the original amount.
- A daily job compares local revenue totals with the provider's balance transactions and alerts on a difference above 1%.
- No automated refunds. Refunds are admin actions with an audit row.
- Prices live in the database and are read server-side. A client-sent price is ignored and logged as an anomaly.

## 15.11 What is deliberately deferred

| Item | Why deferred |
|---|---|
| Tax calculation (VAT/GST) | Provider-managed tax where available; a tax engine is a V2 decision |
| Invoicing with local fiscal rules | India GST invoicing needs local review |
| Usage-based pricing | Phase 01 rejects metered anxiety as the main model |
| Coupons and referral credits | Tables exist (`promo_entitlements`, `credit_ledger`); building them can wait |
| Dunning email sequences | Provider handles retries; we add emails at V1 |
| Family and institution billing | V1.5 and V2 |
