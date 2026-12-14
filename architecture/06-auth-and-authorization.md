# 6. Authentication, authorization and user management

## 6.1 Identity model

| Concept | Implementation |
|---|---|
| Identity provider | Supabase Auth (`auth.users`) |
| Application profile | `profiles`, one row per user, created by trigger |
| Credential types | Email + password, email magic link, Google OAuth (MVP), Apple OAuth (V1, required for iOS if an app ships) |
| Session | httpOnly cookie via `@supabase/ssr`, refreshed in middleware |
| Token | Supabase JWT, 1-hour access token, refresh token rotation |
| Roles | `learner` (default), `support`, `admin`, `system`; reserved: `teacher`, `guardian`, `org_admin` |
| Plan claim | `plan` in `app_metadata`, updated by the billing service |

Age: the MVP is 18+. Signup collects a date-of-birth confirmation, not a full date (minimisation). Under-18 accounts are refused with a plain message. `guardian_links` and `age_band` exist for V1.5.

## 6.2 Flows

### Registration

```mermaid
sequenceDiagram
    participant U as User
    participant W as App
    participant SA as Supabase Auth
    participant T as DB trigger

    U->>W: email, password, 18+ confirmation, terms
    W->>W: validate password strength and email format
    W->>SA: signUp
    SA->>U: verification email
    SA->>T: on auth.users insert
    T->>T: create profile, preferences, learner role, consent rows
    U->>SA: click link
    SA->>SA: email confirmed
    U->>W: first sign in
    W->>W: route to onboarding if onboarding_state is empty
```

Rules: no user data beyond email is collected before verification. The account exists but cannot consume quota until the email is confirmed.

### Sign in and session

- Password sign-in returns a session; the app sets cookies through the server client.
- Middleware refreshes the session on every navigation and sets security headers.
- Refresh token rotation is on; a reused refresh token invalidates the family and signs the user out everywhere.
- Idle timeout: 30 days for a remembered session, 12 hours for a session without "remember me" **[ASSUMPTION: product decision]**.

### Password recovery

- Request by email; always respond "if that address exists, we sent a link" (no account enumeration).
- Link expires in 60 minutes, single use, bound to the user id.
- After reset, all sessions for that user are revoked, and an email confirms the change.

### Account deletion

1. User requests deletion in settings and confirms by typing their email.
2. Account enters `pending_deletion` immediately: sign-in blocked, subscription cancelled at period end, worker jobs cancelled.
3. 30-day grace period with a recovery link.
4. Erasure job deletes rows, storage objects, and vector rows; `audit_log` records completion; a receipt email is sent.
5. Payment records are retained and anonymised for tax obligations.

### Account recovery

- Lost email access: support verifies identity with the last four digits of a payment method and account creation date. No security questions.
- Compromised account: forced sign-out of all sessions, password reset, and a review of recent activity shown to the user.

## 6.3 Roles and permissions

| Role | Can | Cannot |
|---|---|---|
| `learner` | Manage own courses, documents, goals, attempts, settings; read own reports; export data | Read another learner's data; see prompts, models, or cost; access admin routes |
| `support` | Read profiles, subscriptions, and usage for a ticket; read dispute queue; trigger password reset email; add notes | Edit learner content; change plans; read document text; delete data |
| `admin` | Manage content, prompts, feature flags, refunds, takedowns, review queue; read audit log | Read learner document text without a logged, approved reason; modify evidence |
| `system` | Worker and migrations; full data access | Human login |
| `teacher` (reserved) | Read class-level aggregates for own org; generate materials | See individual chat transcripts by default |
| `guardian` (reserved) | Read child's weekly report and moderation alerts | Read full transcripts; change the child's data |

Support access to learner data is **break-glass**: it requires a reason string, is time-boxed to 60 minutes, and writes an `audit_log` row that the learner can see in their activity log.

## 6.4 Three enforcement layers

| Layer | What it does | Failure it catches |
|---|---|---|
| 1. Route guard | Verifies a session exists, the route needs auth, and the coarse role matches | Anonymous or wrong-role requests |
| 2. Domain check | Resolves the `Principal`, loads the resource, checks ownership or role | A valid user reaching another user's resource |
| 3. Row Level Security | Postgres restricts rows by JWT claims | Any bug in layers 1 and 2, and any direct database client |
| 4. Database constraints | Check constraints, unique indexes, triggers | Logic errors, concurrency, worker bugs |

The frontend renders what the API returns. It is never the enforcement point. Hiding a button is a UX decision, not a security control.

## 6.5 Principal object

Every domain call receives one:

```ts
type Principal = {
  userId: string;
  roles: Role[];
  plan: 'free' | 'student' | 'pro' | 'family';
  orgId: string | null;
  locale: string;
  timezone: string;
  isStaff: boolean;
  requestId: string;
};
```

Rules: domain services never read the request or the JWT. A worker job constructs a `Principal` with `roles: ['system']` explicitly.

## 6.6 JWT claims

```json
{
  "sub": "0193...",
  "role": "authenticated",
  "app_metadata": {
    "role": "learner",
    "plan": "student",
    "org_id": null
  },
  "exp": 1766000000
}
```

- A custom access token hook reads `user_roles` and `subscriptions` and injects the claims.
- On plan change, the billing service updates `subscriptions`, then invalidates the user's sessions so the next token carries the new plan.
- The claims are a cache for RLS performance, not the source of truth. The billing service re-checks the database for high-value actions (starting a paid feature, issuing a refund).

## 6.7 Specific protections

| Threat | Control |
|---|---|
| Credential stuffing | Supabase rate limits plus our own per-IP limit; breached-password check on signup; optional MFA at V1 |
| Account enumeration | Same response for unknown and known emails; no user list anywhere |
| Session fixation | Token rotation; new session on password change; cookies not accepted from URL |
| CSRF | SameSite=Lax cookies, `Origin` check on state-changing requests, no GET mutations |
| Open redirect | Allow-list for `next` parameters |
| Token theft in logs | Tokens and cookies are redacted by the logger |
| Service-role key leak | Server-only env, never imported into client bundles, CI check for `SUPABASE_SERVICE_ROLE_KEY` in client code |
| Privilege escalation | Roles are only writable by `admin` through an audited route; `role` from the client is ignored |
| Trial abuse | One trial per verified email and device fingerprint; phone verification only above a usage threshold |

## 6.8 Entitlements in authorization

Authorization asks two questions, not one:

1. **May this principal act on this resource?** (ownership, role)
2. **Does this principal's plan allow this action?** (entitlement)

The second question is answered by `BillingService.checkEntitlement(principal, key, amount)`, backed by `usage_counters`. A learner with a free plan cannot call the voice route, even if the route is reachable.

Never trust the `plan` claim alone for a costly action. Read `subscriptions` for anything that spends money.

## 6.9 Auth state in the frontend

- `useSession()` returns a server-rendered snapshot; no client-side flash of unauthenticated content.
- Protected segments use a layout-level guard that redirects before rendering.
- Sign-out clears the cookie and the TanStack Query cache to prevent cross-account data on a shared device.
- On a shared device, a "clear my data on sign-out" preference wipes local caches.

## 6.10 Reserved for later

| Future need | Prepared today |
|---|---|
| Family accounts | `guardian_links`, `age_band`, family plan entitlements |
| Teachers | `course_enrollments.role`, role `teacher`, org scoping in RLS helpers |
| Institutions | `organizations`, `org_members`, `org_id` on tenant tables, RLS branch on org membership |
| SSO | Supabase SSO is an enterprise feature; the schema keeps `organizations.sso_config` for the mapping |
| Passkeys | Not supported by the current stack out of the box; add later at the auth layer without data changes |
