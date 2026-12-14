# 08 — Progress, account, billing, admin

## 1. Progress (`/progress`)

The rule: **a number appears only if it changes a decision.** Everything else is
evidence, available one level deeper.

### 1.1 Page structure

1. **Summary row** — three facts, no more:
   - Readiness for the current goal: "Likely ready · 68 %" with the date it
     refers to. If there is no goal with a date, this card is absent.
   - Skills proven: "23 of 41" with a 2 px bar.
   - Time to the goal: "18 days · 6 sessions left".

   Each carries one sentence of plain meaning: "Readiness is based on 4 checks
   in the last 3 weeks. It is an estimate, not a promise."

2. **Mastery by topic** — the core view. A table: topic, state (Not started /
   Practising / Proven), last evidence, next review. Sortable. Filterable by
   state. Expand a topic to see the skills inside it and the items that proved
   them. This is where a learner answers "what do I actually know?"
3. **Knowledge gaps** — up to three, each with the reason and one action:
   "Prerequisites: vectors is blocking 3 topics. 18 min to close." This comes from
   the prerequisite graph, not from a guess.
4. **Checks** — a list of past checks: date, type, score, skills proven. Not a
   chart by default. A trend line is available as a tab ("Show trend"), with the
   data table underneath.
5. **Consistency** — a 12-week grid of days, four levels of intensity. One
   sentence: "You studied on 9 of the last 14 days." No streak language, no
   broken-chain guilt.
6. **Next steps** — three actions, ordered: review due, unproven prerequisite,
   next session.

### 1.2 Charts, and when not to use one

| Question the learner asks | Correct form |
| --- | --- |
| What can I do? | Table with states |
| Am I on track? | One readiness figure with a date and a confidence note |
| Am I improving? | Line of check scores over time, max 12 points |
| Where is my time going? | Stacked bar by subject, 4 subjects max |
| What is left? | A list, not a chart |

Never: doughnut charts of course completion, radar charts of "skills", gauge
dials, a percentage with no denominator, a streak flame.

Every chart has a "Show data" table. Axis labels carry units. No chart starts at
a misleading baseline.

### 1.3 Record (`/progress/record`)

A shareable, printable page: learner name, period, skills proven with dates and
evidence type, checks taken, and a plain statement of what the record is and is
not ("Evidence of practice on TOVYO. Not an accredited qualification.").

Export as PDF. The export is generated server-side, the button shows progress,
and the file name is predictable: `tovyo-record-2026-12-14.pdf`.

---

## 2. Settings (`/settings`)

Left column nav (200 px), right column content (max 640 px), one section per
screen on mobile. Save is automatic for toggles and explicit for text fields,
with a "Saved" toast for each.

| Section | Contents |
| --- | --- |
| **Profile** | Name, display name, avatar, time zone, country. Email change requires confirmation. |
| **Learning** | Goal, deadline, daily time, level, explanation level per subject, subjects of interest. Every skipped onboarding answer lives here, marked "Not set". |
| **Language** | Interface language, explanation language (separate, per Phase 01 F08), date and number format. |
| **Accessibility** | Text size (100 / 112 / 125 %), reduced motion, high contrast, underline links, dyslexia-friendly spacing, captions on/off, keyboard shortcuts on/off. Each applies immediately. |
| **Notifications** | Per channel (email, push, in-app) × per type (plan, review due, weekly summary, product news). Product news defaults off. |
| **Privacy** | What is stored, download my data, delete a document, recent captures, training opt-out (default off), connected apps. |
| **Security** | Password, two-factor, active sessions with device and last-seen, sign out everywhere. |
| **Billing** | Plan, renewal date, payment method, invoices, usage this period, change plan, cancel. |
| **Danger zone** | Delete account. Two confirmations, an export offer, and clear text on what is deleted and when. |

### 2.1 Accessibility panel detail

Each control has a live preview line beneath it, in the chosen setting. Text size
uses `rem` scaling with a cap at 125 % so layouts do not break. Reduced motion is
a real switch that sets `prefers-reduced-motion` behaviour in the app, not only
in the OS.

### 2.2 Account deletion

Step 1: what will be deleted (account, documents, conversations, record) and what
is kept (invoices for the legal period). Step 2: type the email to confirm. Then:
"We will delete this in 7 days. You can cancel until then." A single recovery
path, clearly time-boxed.

---

## 3. Subscription (`/pricing`, `/settings/billing`)

Honesty is the design constraint. No dark patterns, no countdowns, no "only 3
left", no pre-ticked add-ons, no hidden fees.

### 3.1 Pricing page

Three plans, one row, equal height. Each card: name, one-line who it is for,
price with period and currency, the billing toggle (monthly / yearly, with the
real saving stated as an amount, not a percentage badge), four inclusions, one
limit, and a button. The current plan is marked "Your plan" and is not clickable.

Below: a **comparison table** with rows grouped (Learning, Documents, Tutor,
Checks, Support) and honest cells — a feature is "—" if absent, never greyed out
with a lock to imply it exists. A footnote explains per-plan limits precisely:
"30 documents, 300 pages each, 2 000 tutor messages a month."

### 3.2 Checkout

Single page, no forced account creation if the account exists, no upsell modal.
Order summary stays visible: plan, period, price, tax line, total. Payment fields
with proper labels. A single primary: **Pay ₹499 and start**. Errors appear inline
next to the field.

Success: a receipt screen with the renewal date, what was charged, and one action
"Start learning". The invoice is emailed and listed in Billing → Invoices.

### 3.3 Change plan, cancel, fail

- **Upgrade** — immediate, prorated, with the prorated amount shown before
  confirming.
- **Downgrade** — takes effect at the end of the period, with a plain sentence
  about what stops and what stays readable.
- **Cancel** — two clicks maximum, no retention gauntlet. One screen: what stops,
  when, what remains, and "Keep my plan" vs "Cancel plan". A single optional
  reason with a free-text field; skipping it is one click.
- **Payment failed** — a banner in the app, an email, a grace period stated in
  days, and a **Update payment** action. Learning access is not cut immediately.

### 3.4 Usage limits

In Billing: three meters (documents, tutor messages, checks) with used, limit,
reset date. At 80 %: a quiet inline notice with the reset date. At 100 %: the
feature explains itself and offers the upgrade, once. No modal interruptions
during a lesson.

---

## 4. Admin (`/admin`)

A separate shell. 248 px sidebar, dark ink header with a clay "Admin" tag, and no
learner navigation. Reached only from the account menu, with a confirmation if
the account also has a learner role.

### 4.1 Sections

| Section | Purpose | Key rules |
| --- | --- | --- |
| **Today** | Health: error rate, queue depth, model latency, spend today, failed jobs | Read-only by default |
| **Users** | Search, filter by plan and status, open a user | Row-level detail; every action logged |
| **Content** | Topics, items, misconception library, flagged content | A bad item can be disabled in one click |
| **Courses** | Generated courses, quality flags, regeneration queue | Shows why a course was flagged |
| **Usage** | Tokens, cost per user and per feature, top spenders, budget alerts | Numbers, not vanity charts |
| **Billing** | Subscriptions, failed payments, refunds, dunning | Refunds require a reason |
| **Audit** | Every admin action with actor, target, time, before/after | Append-only, exportable |

### 4.2 Admin rules

- Density is allowed here: tables with 10 columns, saved views, bulk actions.
- Destructive actions require typing the object's name.
- Every screen states the data's freshness ("as of 14:03").
- No learner PII in list views beyond what the task needs; full detail is behind
  an explicit open, and the open is logged.
- Impersonation does not exist. Support asks the learner to share a session link.

### 4.3 Empty and error states

An operator needs to know whether a zero is good or broken. Every zero state says
which: "No failed jobs in the last 24 h" versus "No data. The worker has not
reported since 13:02."
