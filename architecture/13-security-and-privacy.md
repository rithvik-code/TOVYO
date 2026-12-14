# 13. Security and privacy architecture

## 13.1 Scope and honesty

This document describes controls and design intent. **Implementing controls is not legal compliance.** Phase 01 requires that we never claim compliance because security work exists. Legal review, a data protection impact assessment, signed data-processing agreements and, in most markets, a registration step are separate work, owned by a lawyer and the founder.

Applicable regimes to plan for:
- **GDPR / UK GDPR** — EU and UK learners.
- **India DPDP Act 2023** — Indian learners; rules and thresholds are still being implemented **[ASSUMPTION: confirm current status with counsel]**.
- **COPPA and state child-privacy laws** — not triggered at MVP because the product is 18+, but triggered by the V1.5 family plan.
- **PCI DSS** — not applicable directly; card data never touches our servers, only the payment provider's hosted fields.

## 13.2 Threat model

| # | Threat | Vector | Impact | Control |
|---|---|---|---|---|
| T1 | Read another learner's documents or chats | Forged ids, IDOR, cache key collision | Severe privacy breach | Principal resolution, RLS, `user_id` in every cache key, IDOR tests per route |
| T2 | Quota bypass | Direct API calls, replay, multiple accounts | Cost blowout | Server-side atomic counters, idempotency, device and email risk signals |
| T3 | Prompt injection via uploaded document | Malicious instructions inside a PDF | Wrong or harmful output, data leak | Instruction hierarchy, delimited data, no tools on the tutor path, output leak check |
| T4 | Malicious file upload | Macro, zip bomb, polyglot, oversized file | Worker compromise | Type sniffing, size caps, macro strip, ClamAV, no execution, temp isolation |
| T5 | Account takeover | Credential stuffing, phishing, token theft | Full account access | Rate limits, breached-password check, token rotation, httpOnly cookies, audit |
| T6 | Privilege escalation | Role tampering, admin route exposure | Content or billing damage | Roles write-only by admin, RLS, route guards, audit |
| T7 | Payment fraud | Fake webhooks, replay, price tampering | Revenue loss | Signature verification, idempotency, price read from server, no client price |
| T8 | Data exfiltration through AI output | Model tricked into revealing other users' context | Privacy breach | Retrieval scoped per user, no cross-user context, no tools |
| T9 | Denial of cost | Automated free-tier abuse | Financial | Quotas, rate limits, anomaly alerts, circuit breaker |
| T10 | Insider access | Support or admin curiosity | Privacy breach | Break-glass access, time-boxing, audit visible to the learner |
| T11 | Dependency compromise | Malicious package | Supply chain | Lockfile, Dependabot, `npm audit` in CI, no postinstall scripts from unknown packages |
| T12 | Secret leak | Commit, log, client bundle | Full compromise | Secret scanning, no secrets in client, rotation runbook |
| T13 | Vector store leak | Direct SQL or embedding endpoint | Document exposure | RLS on chunks and embeddings, no public vector endpoint |
| T14 | Backup exposure | Storage misconfiguration | Bulk leak | Private buckets, encryption, access limited to two admins |

## 13.3 Authentication and session security

| Control | Value |
|---|---|
| Password policy | Minimum 10 characters, breached-password check, no forced composition rules |
| MFA | Optional TOTP at V1; enforced for admin from day one |
| Session cookie | `httpOnly`, `Secure`, `SameSite=Lax`, `__Host-` prefix |
| Access token lifetime | 1 hour |
| Refresh rotation | On every use; reuse detection revokes the session family |
| Sign-in rate limit | 5 per hour per email, 10 per 10 minutes per IP |
| Admin sessions | 8-hour maximum, re-authentication before sensitive actions |
| Logout | Revokes the session server-side, clears cookies and client caches |

## 13.4 Authorization

Three layers plus database constraints, as described in [06](06-auth-and-authorization.md). The security rules:

1. Every route declares its auth requirement in one place; a route with no declaration fails CI.
2. Object-level checks are mandatory: the handler resolves the resource through the principal, never by trusting a request body id.
3. RLS is enabled on every tenant table, and CI fails if a new table lacks a policy and a test.
4. The service role is used only by the worker and admin scripts, never in a request path.
5. Admin and support actions require a reason string and write to `audit_log`.

## 13.5 Input handling and injection

| Risk | Control |
|---|---|
| SQL injection | Parameterised queries only (Drizzle or tagged SQL); no string concatenation; lint rule |
| XSS | React escaping by default; `dangerouslySetInnerHTML` banned except for sanitised lesson HTML, sanitised with DOMPurify on the server; strict CSP |
| CSRF | SameSite cookies, `Origin`/`Referer` check on mutations, no state change on GET |
| SSRF | No user-supplied URLs are fetched server-side at MVP; the document import feature (V2) requires an allow-list and DNS resolution check |
| Open redirect | Allow-list of internal paths for `next` params |
| Prototype pollution | `Object.create(null)` for parsed maps; no deep merge of user objects |
| Header injection | All header values validated; no user input in headers |
| Path traversal | Storage keys generated server-side from UUIDs; original filenames never used as paths |
| Zip bomb | Decompression ratio limit in office file parsing |
| Oversized JSON | Body size limit 1 MB on API routes; uploads bypass the API |
| Unicode tricks | Normalise to NFC; reject bidi control characters in display names |

CSP at MVP:

```
default-src 'self';
script-src 'self' 'nonce-{random}';
style-src 'self' 'unsafe-inline';
img-src 'self' data: blob: https://*.supabase.co;
connect-src 'self' https://*.supabase.co https://*.upstash.io;
frame-ancestors 'none';
base-uri 'self';
form-action 'self';
```

Other headers: `Strict-Transport-Security: max-age=63072000; includeSubDomains; preload`, `X-Content-Type-Options: nosniff`, `Referrer-Policy: strict-origin-when-cross-origin`, `Permissions-Policy` denying camera, microphone and geolocation except where a feature needs the microphone (V2 voice).

## 13.6 File upload security

1. Signed upload URL with a server-generated object key, 10-minute expiry, size range enforced by the storage policy.
2. After upload: magic-byte type detection, not the client-declared MIME.
3. Extension and MIME allow-list; anything else is quarantined.
4. Office files: macros stripped; embedded objects and external links removed.
5. ClamAV scan before parsing.
6. Parsing happens in the worker in a child process with a memory limit and a timeout.
7. Files are never served from the API domain; downloads use short-lived signed URLs (60 s) with `Content-Disposition: attachment`.
8. A quarantine bucket holds suspicious files, with no read access except staff.
9. Every document records its sha256 to detect duplicates and tampering.

## 13.7 Secrets management

| Secret | Where | Access |
|---|---|---|
| Supabase service role | Vercel env, Fly secrets | Server only |
| AI provider keys | Vercel env, Fly secrets | Server only |
| Webhook signing secrets | Vercel env | Server only |
| Database password | Supabase, password manager | Two admins |
| Encryption keys | Provider-managed at rest | — |

Rules: no secret in a commit, in a log, in a client bundle, or in a screenshot. A CI job greps the client build for known secret prefixes. Rotation quarterly and after any suspicion. `.env.example` lists names only.

## 13.8 Encryption

- **In transit:** TLS 1.2+ everywhere, HSTS, no plaintext internal calls across the public internet.
- **At rest:** provider-managed encryption for Postgres, storage and backups.
- **Column-level:** not used at MVP. Payment identifiers are stored as provider references, not card data.
- **Per-tenant keys:** V2 requirement for institutions.
- **Backups:** encrypted, access limited, restore tested quarterly.

## 13.9 Audit logging

Written in the same transaction as the action, never as a fire-and-forget event:

| Action | Captured |
|---|---|
| Plan change, refund, manual entitlement | Actor, before, after, reason, request id |
| Content takedown or edit | Actor, document, reason |
| Break-glass data access | Actor, target, reason, expiry |
| Role change | Actor, target, old role, new role |
| Account deletion | Actor, stage, completion |
| Admin export | Actor, query, row count |
| Prompt version activation | Actor, version, eval result |

The learner can see their own access log in `/me/activity`. Support access appears there.

## 13.10 Rate limiting and abuse prevention

| Layer | Control |
|---|---|
| Edge | Vercel WAF, bot filtering on auth routes |
| API | Per-user and per-IP sliding window in Redis |
| AI | Per-user quota plus a per-minute message cap |
| Signup | Email domain risk, disposable domain blocklist, device fingerprint |
| Trial | One per verified email and device; higher ingest quota requires email verification |
| Cost anomaly | Alert when a single user exceeds $2/day or $20/month in AI cost |
| Bulk generation | Per-course budget ceiling in the job payload |

## 13.11 Privacy by design

| Principle | Implementation |
|---|---|
| Minimisation | No date of birth stored, only an age band; no phone unless needed; no address |
| Purpose limitation | Documents used only to serve the owner; no model training on uploads |
| Consent | `consents` table records terms, privacy, AI processing, outcome reporting, marketing, each versioned |
| Transparency | Public model and vendor list; plain-language data page; learner-visible activity log |
| Access | Full export in JSON plus original files |
| Erasure | 30-day grace, then a full pipeline including vectors and objects |
| Portability | Export includes evidence and mastery, so a learner's history is genuinely theirs |
| No sale | Learner data is never sold, licensed or used for advertising |
| Children | 18+ at launch; V1.5 requires verifiable parental consent and a written retention policy |

## 13.12 Data processing and sub-processors

| Sub-processor | Data | Purpose | Region |
|---|---|---|---|
| Supabase | All application data, files | Database, auth, storage | EU Central |
| Vercel | Request metadata, logs | Hosting | Global edge, EU compute option |
| Fly.io | Job payloads in memory, temp files | Workers | EU region |
| DeepSeek | Prompt text and retrieved passages | Model inference | Provider-controlled **[RISK: confirm data residency and retention terms before launch]** |
| Embedding vendor | Document text | Embeddings | Provider-controlled |
| Upstash | Rate limit keys, cache | Caching | Choose EU region |
| Sentry | Error traces, may include ids | Monitoring | Choose EU region |
| PostHog | Product events | Analytics | EU cloud |
| Axiom | Logs | Logging | US or EU dataset |
| Resend | Email address, email content | Email | US |
| Stripe / Razorpay | Payment data | Payments | Provider |

Actions required before launch:
1. Read and record each provider's data-retention and training terms.
2. Prefer EU regions for every processor that allows it.
3. Publish the sub-processor list.
4. Do not send full documents to a provider when a few passages are enough. This is both a privacy and a cost control.
5. Have a lawyer review the AI provider's terms against GDPR Article 28 requirements.

## 13.13 GDPR and DPDP operational readiness

| Requirement | Status at MVP design |
|---|---|
| Lawful basis recorded | Consent for account and AI processing; contract basis for service delivery |
| Records of processing | Maintained in `docs/privacy/ropa.md` |
| Data protection impact assessment | Required before launch, because we process learner material with AI |
| Retention schedule | Defined in [05](05-database-schema.md#513-data-retention) |
| Subject access and portability | Export job |
| Erasure | Deletion pipeline |
| Breach notification | Incident runbook with 72-hour GDPR deadline |
| Processor agreements | Needed with every sub-processor |
| EU representative | Required if no EU establishment and offering to EU users **[ASSUMPTION: confirm]** |
| DPDP consent notice | Plain-language notice in English and the local language |
| DPDP grievance officer | Named contact required |
| Data residency | EU region for MVP; India region is a V2 option |

## 13.14 Incident response

1. **Detect** — alert on auth anomalies, cost spikes, error rate, data-access anomalies.
2. **Contain** — revoke keys, disable a route with a feature flag, block an IP range.
3. **Assess** — who is affected, what data, what jurisdictions.
4. **Notify** — regulator within 72 hours where required; affected users without undue delay when risk is high.
5. **Fix** — patch, rotate, deploy.
6. **Review** — written post-mortem within 5 working days, published internally, action items tracked.

Runbook kept in `docs/runbooks/`. Contact list maintained by the founder.

## 13.15 Security work that is not done yet

Stated so it is not assumed:
- No penetration test has run. One is required before the first paying customer.
- No SOC 2 or ISO 27001 work has started. Institutions will ask.
- No WAF tuning has been done against real traffic.
- No per-tenant encryption keys.
- No vulnerability disclosure programme yet.
- No independent review of the AI provider's data handling.
