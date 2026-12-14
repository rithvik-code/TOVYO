# 02 — Information architecture and navigation

## The model

TOVYO has three kinds of surface, and they must not be mixed:

1. **Public** — landing, pricing, help, legal. Anyone can see it. No app chrome.
2. **Learner app** — the product. One shell, one navigation, four destinations.
3. **Admin** — staff only. A separate shell with its own navigation, its own
   colour cue and no learner features. A learner can never see it; an admin
   switches to it deliberately.

## Sitemap

```
Public
├── /                        Landing
├── /pricing                 Plans and comparison
├── /how-it-works            Method, evidence, limits
├── /subjects                Catalogue index (SEO entry)
├── /help                    Search, articles, contact
├── /legal/{privacy,terms,ai}
└── /signin /signup /reset /verify

Learner app  (shell: sidebar + top bar + tutor)
├── /app                     Dashboard
├── /explore                 Discovery: search, categories, pathways
│   ├── /explore/:subject
│   └── /course/:id          Course preview before joining
├── /learning                My learning: active courses, plan, review queue
│   ├── /course/:id/plan
│   └── /lesson/:id          Workspace
│       └── /lesson/:id/practice
├── /check/:id               Assessment (focus mode, no shell nav)
├── /lab/:id                 Simulation (focus mode)
├── /progress                Analytics
│   ├── /progress/:course
│   └── /progress/record     Record of proven skills
└── /settings                Account, learning, accessibility, privacy, billing

Admin  (separate shell)
├── /admin                   Health and today
├── /admin/users
├── /admin/content
├── /admin/courses
├── /admin/usage
├── /admin/billing
└── /admin/audit
```

## Why four primary items and not nine

The brief lists ten possible destinations. Nine of them are not destinations.

| Proposed | Decision | Where it lives |
| --- | --- | --- |
| Dashboard | **Primary** | `/app` |
| Learn | **Primary**, named "My learning" | `/learning` — active courses, plan, review |
| Explore | **Primary** | `/explore` |
| Progress | **Primary** | `/progress` |
| AI Tutor | **Not navigation.** It is a persistent panel on every learning surface, and a destination only by deep link | Tutor panel, `⌘K → Ask` |
| TOVYO Labs | **Not navigation.** A lab belongs to a topic | Inside a lesson, `/lab/:id` |
| Examinations | **Not navigation.** A check belongs to a course | Inside a course, `/check/:id` |
| Profile | **Not navigation.** It is an account menu | Avatar menu |
| Settings | **Account menu**, plus a footer link on every screen | Avatar menu, `/settings` |
| Subscription | **Inside settings**, with a pricing entry point in the account menu | `/settings/billing` |

Four items are enough for a thumb and a glance. Everything else is contextual,
which is the correct place for it: a lab is a thing you do inside a topic, not a
place you go to hunt for something to do.

## Navigation by breakpoint

### Desktop, 1024 px and wider

- **Sidebar**, 248 px, fixed. Lockup at 120 px. Four nav items. Below them, the
  active course context (outline of the current course, collapsible). At the
  bottom: a "New course" action and the account row.
- **Top bar**, 56 px inside the content area: breadcrumb on the left, search
  field with `⌘K` hint in the middle-right, then theme toggle and help.
- **Tutor panel**, 380 px, docked right, collapsible. Opens from the top bar, the
  lesson toolbar, or `⌘K → Ask the tutor`.

### Laptop, 1024–1279 px

Same as desktop. Sidebar stays 248 px; the tutor panel becomes an overlay drawer
(420 px) instead of taking a column, because the reading column must not shrink
below 640 px.

### Tablet, 768–1023 px

- **Rail**, 72 px: icons only, with labels on hover and on focus. The active item
  is marked by a clay 3 px bar on the leading edge plus a wash pill.
- Tutor opens as a right drawer over the content.
- The course outline becomes a disclosure at the top of the lesson, collapsed by
  default.

### Mobile, under 768 px

- **Bottom tab bar**, 64 px, four items: Home, Explore, Learning, Progress.
  Labels are always visible; icons alone are not enough for a 10-year-old.
- **Top bar**, 56 px: back or menu on the left, screen title in the middle,
  search icon on the right. No logo in the app top bar on mobile — the tab bar
  already carries identity, and the space is needed.
- The tutor is a **full-screen sheet** that slides up, with a visible drag
  handle and a close button. It never covers the keyboard.
- Checks and Labs are **focus mode**: no tab bar, no top bar, one exit control
  behind a confirmation.

## Breadcrumbs

Used in the app only, never on the landing page. Maximum three levels:
`My learning / Thermodynamics / Lesson 4 of 12`. The current page is not a link.
The last crumb truncates with an ellipsis at 24 characters, and the full text is
available in the tooltip.

In a focus mode (check, lab) breadcrumbs are hidden, because leaving is a
deliberate action.

## Search

One search field, three scopes, chosen by context:

1. **Global** (`⌘K`): navigation, courses, topics, settings, actions.
2. **Explore**: subjects, topics and public pathways.
3. **Course**: this course's lessons and sources.

Search is a real input, not a decorative button. Typing shows grouped results in
under 200 ms from a local index; the network fills in long-tail results after.
Empty query shows recent items and suggested actions.

## The command palette

`Ctrl/⌘ K` on desktop, and a search icon on mobile. It is a convenience, never the
only path to anything.

Contents: navigation ("Go to Progress"), actions ("Start a 10-minute session",
"New course", "Switch theme", "Ask the tutor about this page"), recent items.
Arrow keys move, Enter runs, Escape closes, and focus returns to where it was.
It is a dialog with `role="dialog"`, `aria-modal="true"` and a labelled input.

## Contextual navigation

- **Inside a lesson**: previous and next, the outline, and the tutor. Progress is
  a 2 px line at the top of the content column, not a ring.
- **Inside a check**: question navigator (grid of numbers), timer, flag, submit.
- **Inside a lab**: the parameter panel and the instruction panel. Leaving warns
  only if the learner has changed parameters in a scored activity.

## Permissions and feature flags

The shell is built from a navigation list that is filtered by three inputs:

1. **Role** — `learner`, `guardian`, `teacher`, `admin`. An admin sees an extra
   "Admin" entry in the account menu, never in the main navigation.
2. **Entitlement** — free, plus, institution. A locked feature is shown with a
   quiet lock and one sentence, never a red badge. Locked items are still
   navigable so the learner can see what the feature is.
3. **Capability** — device and locale. Voice needs a microphone; a lab with WebGL
   needs a capable GPU. Unsupported features are hidden, not disabled.

Never show a feature the account cannot reach, unless the point is to explain it.

## History and state

- Back and forward work as the user expects: every screen is a URL.
- Filter and tab state live in the query string, so a shared link opens the same view.
- Scroll position is restored on back; a new screen starts at the top.
- A lesson resumes where it stopped, from saved position, not from a cookie alone.
- A check in progress survives a refresh and a lost connection, from local storage
  plus a server draft. The recovery banner states the time of the saved draft.
