# 18. Deployment and infrastructure

## 18.1 Environments

| Environment | Purpose | Data | Domain |
|---|---|---|---|
| Local | Development | Seeded local Supabase | `localhost:3000` |
| Preview | One per pull request | Branch database, seeded | `pr-<n>.tovyo.app` |
| Staging | Release candidate, load and E2E | Branch database, synthetic | `staging.tovyo.app` |
| Production | Real learners | Real | `tovyo.app` |

Rules:
- Preview and staging never touch production data or production secrets.
- Production secrets are available only to the production deployment.
- A preview can be shared with a collaborator, and is protected by Vercel authentication.

## 18.2 Runtime topology

```mermaid
graph TB
    DNS[Cloudflare DNS] --> V[Vercel production]
    DNS --> Fly[Fly.io worker]
    V --> S1[Supabase eu-central-1]
    Fly --> S1
    V --> R1[Upstash Redis eu]
    Fly --> A1[DeepSeek]
    V --> A1
    V --> A2[Embedding provider]
    Fly --> A2
    V --> O1[Sentry, Axiom, PostHog]
    Fly --> O1
    V --> P1[Stripe and Razorpay]
    GHA[GitHub Actions] --> V
    GHA --> Fly
    GHA --> S1
```

| Component | Count at MVP | Scaling unit |
|---|---|---|
| Vercel functions | managed | invocations |
| Worker machines | 1 | machine |
| Supabase project | 1 | compute size |
| Redis instance | 1 | plan tier |

## 18.3 CI/CD

```mermaid
flowchart LR
    PR[Pull request] --> CI[CI checks] --> PV[Preview deploy]
    PV --> RV[Review]
    RV --> MG[Merge to main]
    MG --> ST[Staging deploy]
    ST --> SG[Smoke and E2E]
    SG --> PRD[Production deploy]
    PRD --> MON[Monitor 30 min]
    MON -->|error rate ok| DONE[Done]
    MON -->|regression| RB[Rollback]
```

- Pull request: typecheck, lint, unit, integration, RLS, contract, secret scan, preview deploy, Playwright.
- Merge to main: automatic staging deploy, smoke tests, then production deploy behind an approval.
- Database migrations run before the app deploy, and must be backward compatible with the previous app version for one release. This is what makes rollback possible.
- Rollback: Vercel promotes the previous deployment; Fly rolls back the image tag; migrations are never rolled back, so the previous app must still work.

## 18.4 Branching and releases

- Trunk-based. Short-lived branches, maximum 2 days.
- Feature flags hide unfinished work; a half-built feature never ships visible.
- Deploy daily or more. No release trains.
- Every deploy is tagged with a version and a changelog entry.
- A database change and a code change that depend on each other ship in the expand/contract pattern over two releases.

## 18.5 Secrets and configuration

| Secret | Stored in | Rotated |
|---|---|---|
| `SUPABASE_SERVICE_ROLE_KEY` | Vercel and Fly secrets | Quarterly |
| `DEEPSEEK_API_KEY` | Vercel and Fly secrets | Quarterly |
| `EMBEDDING_API_KEY` | Vercel and Fly secrets | Quarterly |
| `STRIPE_SECRET_KEY`, `STRIPE_WEBHOOK_SECRET` | Vercel secrets | Quarterly |
| `RAZORPAY_KEY_ID`, `RAZORPAY_KEY_SECRET` | Vercel secrets | Quarterly |
| `UPSTASH_REDIS_REST_TOKEN` | Vercel and Fly secrets | Quarterly |
| `RESEND_API_KEY` | Vercel secrets | Quarterly |
| `SENTRY_DSN` | Public DSN, safe to expose | — |
| Database password | Password manager, two holders | On suspicion |

Rules: `.env.example` lists names only; CI greps the client build for known secret prefixes; a leaked key is rotated immediately and the event recorded.

## 18.6 Database deployment

- Migrations live in `supabase/migrations`, applied by the Supabase CLI in CI.
- Order: migrate staging, run smoke tests, migrate production, then deploy the app.
- Long migrations run as a separate job with progress, never inside the deploy step.
- Backfills run in the worker in batches of 1,000 rows.
- Destructive changes (drop column, drop table) require a two-release window.
- Every migration is reviewed by two people if it touches money, evidence, or RLS.

## 18.7 Backups and disaster recovery

| Item | Setting |
|---|---|
| Daily backups | Included on Pro, 7 days retention **[VERIFIED]** |
| Point-in-time recovery | Enable before the first paying user |
| Storage backup | Nightly copy to a second bucket |
| Off-provider dump | Weekly logical dump to encrypted cold storage |
| Restore drill | Quarterly, into staging, timed and recorded |
| RPO | 15 minutes |
| RTO | 4 hours |

Disaster scenarios:

| Scenario | Response |
|---|---|
| Accidental data deletion by a query | PITR restore to a new project, verify, then repair production |
| Supabase regional outage | Restore into another region; DNS and env update; communicate a status page |
| Vercel outage | Static status page; wait; no alternative host at MVP |
| Worker outage | Jobs queue; app remains usable for reads and practice |
| Provider data loss | Re-ingest from originals in storage; evidence is the only unrecoverable item, hence separate storage backup |

## 18.8 Infrastructure as code

At MVP, configuration lives in the repository:
- `vercel.json` for headers, redirects, function regions.
- `fly.toml` for the worker machine size and regions.
- `supabase/config.toml` for local stack.
- GitHub Actions for CI/CD.
- Terraform is adopted when there are more than two Supabase projects or any multi-region deployment. Not before.

## 18.9 Cost controls in infrastructure

| Control | Implementation |
|---|---|
| Spending alerts | Supabase, Vercel, Fly, DeepSeek balance alerts at 50%, 80%, 100% of monthly budget |
| AI budget guard | Daily job sums `ai_usage_events`; disables bulk generation flags above 120% of budget |
| Preview cleanup | Preview deployments and branch databases deleted 7 days after merge |
| Log retention | 30 days; no verbose debug in production |
| Storage lifecycle | Deleted documents purged from storage after 30 days |
| Egress | Immutable assets cached at the CDN |

## 18.10 Release checklist

Before a production deploy:

1. CI green on main.
2. Migration reviewed; backward compatible.
3. Feature flags set for the intended rollout.
4. Rollback plan written in the deploy note.
5. Cost impact estimated.
6. Security checklist for any new route, table, or upload path.
7. Smoke test list executed on staging.
8. Monitoring dashboard open during the deploy window.
9. Someone on call for 30 minutes after.

## 18.11 What this plan does not include

- No multi-region deployment at MVP. One EU region.
- No blue-green deployment. Vercel's immutable deployments plus a rollback promotion cover the same need.
- No canary release by percentage at MVP; feature flags provide the equivalent control.
- No chaos engineering.
- No on-call rotation until there is a team. The founder is on call, and that is a stated risk.
