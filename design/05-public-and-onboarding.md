# 05 — Public site, authentication, onboarding

## 1. Landing page

One page, ten sections, in this order. Total reading time under three minutes.
Every claim is checkable; no invented statistics, no logos of companies that are
not customers.

### 1.1 Header

Height 64, paper ground, 1 px border bottom, no shadow until scroll. Lockup 120 px
left. Links: How it works · Subjects · Pricing · Help. Right: "Sign in" text
button, "Start free" primary. Mobile: lockup plus menu button; the menu is a full
screen sheet with four links and the two actions.

### 1.2 Hero

Asymmetric, seven columns of type, five of product.

- Overline (11 px caps, `--fg-subtle`): "For students, candidates and professionals"
- H1 (60–72 px, Instrument Sans 600, -0.02em, max 12 words):
  **From what you know to what you must prove.**
- Lead (20 px, max 48 words): one paragraph that names the mechanism — upload
  your material, get a dated plan, practise with a tutor that cites the page.
- Primary button: **Start free** (ink). Secondary: **See a lesson** (quiet, opens
  a 90-second silent walkthrough with captions).
- Trust line under the buttons, 13 px: "No card needed · Your documents stay
  private · Works on a slow connection."
- Product visual: a real lesson screen, cropped at the right edge, with the
  convergence pattern behind it at 18 %. No floating cards, no glow, no laptop
  mockup, no fake dashboard with invented numbers.

### 1.3 How it works

Three steps, one row on desktop, stacked on mobile. Each: number, heading,
one sentence, one small diagram in the house line style.

1. **Bring your material.** A PDF, slides, a syllabus or a past paper. We read it
   and show you the structure we found.
2. **Get a plan to your date.** Topics in prerequisite order, sessions sized to
   the time you have, and an honest warning if the time is not enough.
3. **Prove it.** Practice, checks and a record of what you can now do.

### 1.4 Feature showcase

Six blocks, each with a real cropped screenshot and one sentence. No carousel —
a carousel hides five of six items. Order by user value, not by engineering:

1. Grounded tutor with page citations.
2. Socratic mode: a question before an answer.
3. Practice that follows your mastery.
4. Timed checks with explanations.
5. Labs: change a parameter, watch the idea move.
6. A record of proven skills you can show.

### 1.5 Audience showcase

Four rows, not four cards. Each row: who, one sentence of situation, one
sentence of what TOVYO does. The rows are tabs that swap the screenshot beside
them — University · Exam preparation · Professional certification · Independent
curiosity. Selecting a tab does not navigate.

### 1.6 Interactive preview

A real, small, working thing: one question with three answers, immediate
feedback, and a "why" panel. It uses the real components and real maths
rendering. It is labelled "Try one question — no account needed". This is the
only interactive element on the page; it is why the page is believable.

### 1.7 Trust

Three columns: **Your documents** (private by default, not used for training,
deletable), **Learning quality** (citations, misconception library, a second
model pass that rejects bad generated questions), **Responsible AI** (Socratic by
default, limits stated plainly, no answer-dumping). Link to `/legal/ai`.

No security badges, no fake compliance seals.

### 1.8 Pricing preview

Three plans in one row, the middle one marked "Most chosen". Each shows price,
billing period, the one limit that matters, and three inclusions. A single line
under the row: "Cancel any time. Your record stays readable." Link to `/pricing`
for the full comparison.

### 1.9 FAQ

Eight questions in an accordion, first open. Real questions only: "What if my PDF
is a scan?", "Can it just give me the answer?", "Does it work offline?", "What
happens to my uploads if I cancel?", "Is there a student price?", "Which exams
are supported?", "Can I use it for a language I am learning?", "How accurate is
the tutor?"

### 1.10 Footer

Ink ground, paper text, one clay link colour. Four columns (Product, Learn,
Company, Legal), the lockup at 104 px, the tagline, a language selector and the
theme switch. No newsletter modal, no cookie wall beyond what the law requires.

---

## 2. Authentication

### 2.1 Sign in

Centred card, 400 px, on paper. Lockup, then:

- Email and password. One "Forgot password?" link.
- **Continue with Google** and **Continue with Apple** (both as quiet buttons
  with the provider mark, not as the primary action).
- Below: "New to TOVYO? Create an account."
- Error state: one banner above the fields, "That email and password do not
  match. Try again or reset the password." Field-level errors are not revealed
  separately, to avoid disclosing which accounts exist.

Rate limiting is communicated: "Too many attempts. Try again in 2 minutes."

### 2.2 Create account

Three fields: email, password, password confirmation optional (a show-password
toggle instead). Password rules are stated before typing, and a strength bar
appears only after the first character. Submit: **Create account**.

Below the form, in 13 px: "By continuing you agree to the Terms and the Privacy
Policy." Links open in the same tab, and the form state is preserved.

### 2.3 Email verification

A screen, not a modal: "Check your email. We sent a link to r•••@example.com."
Actions: Resend (disabled for 30 s with a countdown), Change email. The link
opens a verified state with one action: **Continue to setup**. The account is
usable in a limited state before verification; nothing is lost if the learner
verifies a day later.

### 2.4 Password reset

Request: email field, "Send reset link", and a neutral confirmation whatever the
input, so accounts cannot be enumerated. Reset: new password plus confirmation,
then sign-in with the email prefilled.

### 2.5 Age and consent

The birth year is asked once, at account creation. Under 13 (or the local digital
consent age) routes to a guardian-consent step and a reduced onboarding: no
public profile, no social features, no marketing email. The copy changes; the
product does not. 13–17 gets the standard flow with a guardian email optional.

---

## 3. Progressive onboarding

The rule: **the learner reaches a real lesson inside four minutes, and may skip
everything except an email and a password.** Five steps, only two required.

| Step | Question | Required | Skip behaviour |
| --- | --- | --- | --- |
| 0 | Confirm country and interface language | Yes (prefilled) | — |
| 1 | What do you want to do? (pass an exam, understand a subject, learn a skill, keep curious) | No | Defaults to "understand a subject" |
| 2 | Subject and, if it is an exam, which one | No | Suggestion shown on the dashboard |
| 3 | Deadline, or "no date" | No | Plan becomes flexible, no shortfall warning |
| 4 | Roughly how much time a day: 10 / 20 / 30 / 60 minutes | No | Defaults to 20 |
| 5 | Starting point: "I am new to this" or "Take a 6-question check" | No | Starts at the beginning |

Layout: one question per screen, 560 px column, progress as "Step 2 of 6" plus a
1 px line. **Skip** is always visible as a text button, never hidden. **Back**
works. Answers are saved as they are given, so a refresh does not lose them.

After the last step: a single transition screen that says what was built —
"Here is your plan: 14 sessions to 12 March" — with one primary action,
**Open my plan**, and one secondary, **Change the plan**.

### 3.1 First-run dashboard

A new learner does not see the experienced dashboard. They see:

1. A welcome line with the goal they chose, not their name repeated.
2. One card: the first session, with its duration and what it covers.
3. One card: "Add your material" — optional, with the reason ("Grounded answers
   cite your own pages").
4. Nothing else. No empty charts, no zero counters, no badge shelf.

### 3.2 The initial check (optional)

Six questions, 3 minutes, one per screen. Ends with: "You already know 2 of these
topics. We will start at vectors." Two actions: **Start there** and **Show me the
whole map**. The result is stored as evidence, so a later "proven" state is
honest.

### 3.3 Returning to setup

Every skipped question is reachable in Settings → Learning, shown with a quiet
"Not set" beside it. The dashboard promotes the missing piece only when it
changes the plan: a missing deadline becomes one inline prompt inside the plan
card, not a modal.
