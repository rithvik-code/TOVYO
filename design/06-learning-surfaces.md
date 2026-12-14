# 06 — Learning surfaces

The four screens that carry the product. Dashboard to decide, Explore to choose,
Workspace to learn, Tutor to ask.

---

## 1. Dashboard (`/app`)

One screen, 1200 px max, 12 columns. Purpose: **the next action, and the truth
about where you are.** Not a statistics wall.

### 1.1 Layout, top to bottom

1. **Page header** — 32 px headline, and one line of context.
   "Good evening. 18 days to your networks exam." No name shouting, no weather.
2. **Next action card** — spans 8 columns. The single most important card:
   - What: "Session 4 · Eigenvalues and eigenvectors"
   - Why: "Follows matrices, which you proved on Tuesday."
   - Cost: "24 min"
   - One primary button: **Start session**. One quiet link: **See the plan**.
3. **Plan card** — spans 4 columns. A compact list of the next three sessions
   with dates. A thin 2 px progress line at the top shows how much of the plan is
   done. If the plan is behind, the card says so in one sentence, in warning
   colour with an icon and a word, plus one action: **Rebalance**.
4. **Continue learning** — up to three cards, 4 columns each. Course title,
   progress bar with a real value, "Resume · Lesson 4". These are links, and each
   card has exactly one target.
5. **Review due** — a single row card, not a chart: "6 skills are due for review.
   About 9 minutes." Action: **Start review**. Hidden when the queue is empty.
6. **Explore strip** — two suggestions with a one-line reason each ("Because you
   asked about eigenvalues"). Not a carousel; two items and a "See all" link.
7. **Recent activity** — last three items, 14 px, as a plain list with dates.
   Honest, small, at the bottom.

No streak counter, no badge case, no "keep it up!" banner, no percent ring on
the dashboard. Readiness lives in Progress, where it can be explained.

### 1.2 Dashboard by stage

| Stage | What changes |
| --- | --- |
| **New** (0 sessions) | Welcome line, first-session card, "Add your material" card. No charts, no zeros. |
| **Active** (session in last 7 days) | Full layout above. |
| **Returning** (8–30 days away) | "Welcome back. A short session is the best restart." The next action is a 10-minute review, not the hardest lesson. |
| **At risk** (plan behind by more than 20 %) | A single banner above the next action with the shortfall and two choices: rebalance, or move the date. Never a guilt message. |
| **Complete** (course finished) | The card becomes "Prove it: take the final check" or "Start something new", plus the record link. |

### 1.3 States

- **Loading**: skeleton of the same layout — three blocks, correct heights.
  Never a centred spinner on a page with known structure.
- **Empty** (no course): one card, "Start with one subject. You can change it
  later." Plus three subject suggestions and a search field.
- **Error** (plan failed to load): "We could not load your plan. Your progress is
  safe." One action: Try again. A quiet link to Report.
- **Offline**: banner, cached last-known plan shown with a "Last updated" time.

---

## 2. Explore (`/explore`)

Discovery must feel like a good bookshop, not a casino. No autoplay, no infinite
scroll trap, no urgency.

### 2.1 Structure

1. **Search field**, focused on entry, with the scope label "Subjects, topics,
   pathways".
2. **Categories** — 8 tiles in a 4 × 2 grid: Mathematics, Sciences, Computing,
   Languages, Humanities, Business, Arts, Professional. Each tile shows the
   category name and the number of pathways, in the house line style with one
   geometric signature per family.
3. **Filters** — a horizontal row above the results, not a permanent sidebar:
   Level (Beginner, Intermediate, Advanced), Length (under 2 h, 2–10 h, 10 h+),
   Has check, Language, Free only. Applied filters appear as chips with a count:
   "Level: Beginner ×".
4. **Results** — a list, not a card grid. A row is easier to compare than a card.
   Each row: title, subject, 10-word description, level, estimated hours,
   activities available ("lessons · practice · check"), and one action.
5. **Sections before results** (only when no filter is active): "Start here"
   (three beginner pathways), "Because you are studying X" (two items), "Popular
   this week" (five, ranked by completion not by clicks).

### 2.2 Course preview (`/course/:id`)

The decision page. Two columns: content 8, summary 4.

**Left:**
- Title, subject, level, total hours, "Updated 3 days ago".
- **What you will be able to do** — five objectives, each a verb and an object.
- **Prerequisites** — as a list with a mastery state beside each ("Matrices —
  proven", "Vectors — practising"). This is the honesty feature: it tells a
  learner before they start that they are missing something.
- **How it works** — the plan shape: number of sessions, typical length, what a
  session contains.
- **What is inside** — topics list, collapsible, with prerequisites drawn as
  small indents.
- **Assessment** — a table: type, count, what is marked, time.
- **Sources** — either "Built from your 3 documents" or "Built from the TOVYO
  reference library, not from your material", which matters for trust.

**Right (sticky):**
- Primary: **Add to my learning**. If already added: **Continue** plus the progress.
- Secondary: **Preview a lesson** (opens a read-only lesson).
- The one limit that applies: "12 of 30 uploads used".
- A single line on commitment: "About 6 hours over 2 weeks. No card needed."

### 2.3 States

Loading rows with skeletons at row height. No results: "Nothing matches those
filters." with **Clear filters** and two suggested near-matches. Offline: cached
categories, search disabled with a reason.

---

## 3. Workspace (`/lesson/:id`)

The most important screen. Three zones: outline, content, tutor.

```
┌──────────┬───────────────────────────────┬──────────────┐
│ outline  │  lesson header + progress     │   tutor      │
│ 240 px   │  content 720 px reading col.  │   380 px     │
│          │  blocks, practice, notes      │  (dockable)  │
└──────────┴───────────────────────────────┴──────────────┘
```

### 3.1 Outline (left)

Course title, lesson list with states: done (check), current (clay bar),
locked (quiet lock plus the prerequisite name on hover), available. Collapsible;
collapsed by default below 1280 px. It is a secondary control, never the main
focus, and it disappears in focus mode.

### 3.2 Lesson content (centre)

Header: breadcrumb, lesson title (28 px), meta line ("24 min · 6 blocks · from
your lecture 3, page 12"), and a 2 px progress line for the lesson.

Content is a sequence of **blocks**, each a component:

| Block | Spec |
| --- | --- |
| Prose | Serif 18 / 1.72, 66ch, no first-line indent |
| Maths | KaTeX at 1.05× body, display equations centred with 24 px above and below, equation numbers right |
| Diagram | SVG or image, 100 % width up to 640, caption below, alt text required, "Open larger" available |
| Table | From the component library, header sticky if long |
| Code | Geist Mono 14, line numbers, language label, a copy button, output panel below with a "Run" button when executable |
| Worked example | Numbered steps, each step collapsible to a single line, so a learner can fade the guidance |
| Practice | Question, answer area, Check button, feedback with the reason and a "Show the steps" link |
| Flashcard | Front, flip control, "I knew it / Not yet", keyboard: Space flips, 1 and 2 answer |
| Simulation | A lab embedded at 16:9, with an "Open full screen" control |
| Callout | Three kinds only: note, warning, source. Wash ground, icon plus word |
| Source chip | "Lecture 3, p 12" — links to the page image in a drawer |

Reading rules: one idea per paragraph, no walls of text, no auto-advance. The
learner scrolls; the product does not move the page under them.

### 3.3 Lesson footer

**Previous** and **Next lesson** as buttons, plus "Mark as done" as a quiet
action which is separate from evidence — reading is not proof. Below, a single
"Anything unclear?" line that opens the tutor with the current block quoted.

### 3.4 Content-type adaptation

The same shell, different defaults:

- **Mathematics** — display equations full width; practice area opens a maths
  input with a symbol palette; steps are numbered and checkable.
- **Languages** — audio player at the top of each block, pronunciation control,
  text-to-speech on any sentence, vocabulary cards, no long maths column.
- **Code** — editor panel split 60/40 with output, run button, tests as a list of
  pass/fail rows, error output in a scrollable pane with the failing line
  highlighted.
- **Biology and chemistry** — diagrams get more space (up to 100 %), labelling
  exercises, and no generated anatomical images (Phase 02 rule).
- **Humanities** — wider measure for essay sources, quotation blocks, and
  rubric-based feedback on written answers.

### 3.5 Notes and bookmarks

A notes drawer from the right, per lesson, autosaved every 2 s with a "Saved"
state. A selection of text offers "Save to notes" and "Ask the tutor about this".
Bookmarks mark a block, not a page, so the return point is exact.

### 3.6 Mobile workspace

Single column, outline behind a disclosure at the top, tutor as a full-screen
sheet. The lesson header sticks with a 2 px progress line. Practice inputs are
full width, with the on-screen keyboard accounted for (the Check button stays
above the keyboard). Code blocks scroll horizontally inside their own container;
the page never scrolls sideways.

---

## 4. Tutor

A panel, not a personality. It is a tool inside the lesson, and it looks like one.

### 4.1 Panel anatomy

1. **Header**: "Tutor" and a scope chip — "This lesson" / "This course" / "My
   documents". A new-conversation button. A close button.
2. **Context strip** (one line, 12 px): what the tutor can see right now —
   "Reading: Lesson 4, block 3". Clicking it opens the source.
3. **Messages**: user right-aligned in a wash bubble, tutor left-aligned on the
   surface with no bubble, so long explanations read as text rather than as chat.
4. **Sources**: under any tutor answer, 1–3 source chips, or a quiet label
   "General knowledge — not from your documents".
5. **Composer**: text field, attach button, microphone button, send. Below it,
   the teaching actions as one scrollable row of chips.

### 4.2 Teaching actions

Six chips, always in the same order: **Explain more simply · Give an example ·
Show the steps · Test my understanding · Give me a challenge · Explain visually**.
They are shortcuts to a prompt, not modes. Chosen once, they apply to the
current answer.

A difficulty control sits in the header menu: **Simpler · Standard · Formal**,
persisting per learner per subject (Phase 01, F04).

### 4.3 Message behaviour

- **Streaming**: text appears as it arrives; the message is `aria-live="polite"`
  and announces once when complete, not per token. A "Stop" button replaces Send
  while streaming.
- **Formatting**: markdown subset — paragraphs, lists, bold, inline code, fenced
  code with a copy button, tables, and `$...$` / `$$...$$` maths via KaTeX.
- **Feedback**: thumbs up and down on each answer, with an optional one-line
  reason. No emoji reactions.
- **Regenerate**: available on the last answer only, with the reason given when
  the answer was cut short or refused.
- **Refusal**: when a request is a graded answer, the tutor says what it will do
  instead: "I will not do the whole problem. Here is the first step — what does
  the gradient tell you?" This is Socratic mode, and it is explained once, in the
  first conversation, with a link to why.
- **Uncertainty**: an answer with low retrieval confidence starts with "I am not
  certain this is in your material." and offers to search wider.

### 4.4 Attachments

Drag, paste or pick. Images and PDFs up to the plan limit. The upload row shows
name, size, progress and a remove control. A scanned PDF triggers the OCR state:
"Reading the scan. This can take a minute." Failure states name the cause: too
large, unsupported format, no text found, password protected.

### 4.5 Conversation organisation

Conversations are saved per course, titled from the first user message, and
listed in a history drawer with date and course. Search across conversations.
Delete is permanent, with a confirmation that names the conversation.

### 4.6 Failure states

| Case | What the learner sees |
| --- | --- |
| Network lost mid-answer | The partial answer stays, a banner says "Connection lost. The answer stopped." Buttons: Retry, Copy what arrived. |
| Model timeout | "The tutor took too long. Try again, or ask a shorter question." |
| Rate limit | "You have reached today's tutor limit on this plan. Resets in 3 h 12 m." Plus what the limit is and a link to plans. |
| Retrieval empty | "Nothing in your documents matches that. Answer from general knowledge?" Two buttons: Yes, or Add a source. |
| Blocked content | Plain explanation, no lecture. |

### 4.7 Where the tutor lives

Docked on desktop, drawer at 1024–1279 px, full-screen sheet on mobile. It is
available on every learning surface but never opens by itself. It is not
available in a check, where help would invalidate the result.
