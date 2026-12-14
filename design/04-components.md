# 04 — Component library

24 components. For each: anatomy, sizes, every state, keyboard behaviour. A
developer should not need to ask what a button does when an account is locked.

All components use tokens only. All interactive components have a visible focus
state: 2 px `--focus-ring` outline, 2 px offset, plus a 3 px 28 % halo. Focus is
never removed; `:focus-visible` is used so a mouse click does not draw a ring,
but a keyboard tab always does.

---

## Button

`<button class="btn btn--primary">`. Three variants, three sizes.

| Variant | Ground | Text | Use |
| --- | --- | --- | --- |
| Primary | ink | paper | The one main action on the screen |
| Accent | clay | white | The single conversion action, e.g. Start the check |
| Quiet | transparent | default | Secondary action |

| Size | Height | Padding-x | Type |
| --- | --- | --- | --- |
| sm | 32 | 12 | 13 / 600 |
| md | 40 | 16 | 14 / 600 |
| lg | 48 | 22 | 15 / 600 |

States: default, hover (darken 6 %, 80 ms), focus (ring), active (translateY 1 px,
no scale), disabled (40 % opacity, `cursor: not-allowed`, `aria-disabled`, no
hover), loading (label stays, 16 px spinner appears to the left, button is
`aria-busy`, click ignored, width locked), success (check icon for 1.2 s then
back), error (danger border, message below, never only colour).

Icon-only buttons need `aria-label` and a 44 × 44 hit area even when the visual
size is 32. The brand rule "one primary action" is a layout rule the button
cannot enforce; it is checked in review.

Keyboard: Enter and Space activate. A `type="button"` default, so a form is never
submitted by accident.

---

## Input, textarea, select

Height 40 (sm 32, lg 48). Radius 10. Border 1 px `--border-control`. Label above,
always visible, never a placeholder as the only label. Help text below, 12 px.
Error text replaces help text and adds `aria-describedby`.

| State | Border | Ground |
| --- | --- | --- |
| Default | `--border-control` | surface |
| Hover | `--border-strong` | surface |
| Focus | 2 px `--border-accent`, ring | surface |
| Filled | default | surface |
| Disabled | default at 60 % | sunken |
| Read-only | default, dashed | sunken |
| Error | 2 px danger | danger wash 40 % |
| Success | success border, check icon | surface |

Textarea grows to 8 rows then scrolls. Select uses a native element on mobile
and a custom listbox on desktop with `role="listbox"`, arrow keys, Home/End,
type-ahead, Escape to close and focus back to the trigger.

Character limits show remaining count only in the last 20 characters. Never
truncate the user's text on blur.

---

## Search field

Combines an input with a results popover. `role="combobox"`, `aria-expanded`,
`aria-controls`, `aria-activedescendant`. Debounce 120 ms. Results grouped with
`role="group"`. Empty state: recent items. No match: "Nothing found for “x”. Try
a subject, a topic, or a document name." Escape closes and clears the highlight,
not the text.

---

## Card

Radius 14, border 1 px, ground surface, padding 24 (compact 16). Optional
header (title + meta + action), body, footer (actions, right-aligned).

Variants: **static**, **link** (whole card is one link, hover raises elevation
and the title underlines), **selectable** (a radio or checkbox inside; the card
gets a 2 px accent border when selected), **stat** (label, value, delta, one
sentence of context — never a chart inside a small card).

A link card has exactly one focusable element. Do not nest a button in a link
card; if two actions are needed, the card is not a link.

---

## Dialog and sheet

Centre dialog, max 560 px, radius 20, `--elev-overlay`, scrim. Mobile: bottom
sheet, full width, 90 vh maximum, drag handle. Title, body, actions (primary
right, cancel left).

Behaviour: focus moves to the first meaningful element; focus is trapped; Escape
closes; clicking the scrim closes only when no data would be lost; focus returns
to the trigger. `aria-modal="true"`, `aria-labelledby`, body scroll locked.

Destructive confirmations name the object and the consequence, and the confirm
button repeats the verb: "Delete note", not "OK".

---

## Tooltip

Hover 400 ms delay, focus 0 ms, dismissed on Escape and on scroll. Text only, one
sentence, max 200 px wide. `role="tooltip"`. Never the only source of important
information. Never on a touch-only target.

---

## Tabs

Two kinds. **Underline tabs** for switching views inside a page; **segmented
control** for a small binary choice (Day / Week).

`role="tablist"`, arrow keys move, Home/End jump, `aria-selected`, panel
`role="tabpanel"` with `tabindex="0"`. Active tab: `--fg-default` text plus a 2 px
accent underline; inactive: `--fg-muted`. The underline slides 140 ms.

---

## Navigation item

| State | Look |
| --- | --- |
| Default | `--fg-muted` icon and label |
| Hover | `--state-hover` ground, `--fg-default` text |
| Focus | ring inside the item |
| Active | `--state-selected` ground, `--fg-default`, 3 px clay bar on the leading edge, `aria-current="page"` |
| Disabled | 40 % opacity, not focusable, tooltip why |

---

## Progress

Three forms, each with one job.

1. **Bar** — course completion. 6 px, radius pill, track `--border-default`,
   fill `--fg-accent`. Label above: "Lesson 4 of 12 · 33 %". `role="progressbar"`
   with `aria-valuenow`. Real values only; indeterminate uses a skeleton, never a
   fake percentage.
2. **Mastery** — per skill. A three-state pill row: **Not started · Practising ·
   Proven**, each with a shape (empty circle, half ring, filled check) and a word.
3. **Ring** — readiness only, one per screen, 96 px, value in the centre.

No progress animation on load. A value changes once, in 480 ms, then stops.

---

## Badge and chip

Badge: 20 px tall, radius pill, 11 px 600 caps, three tones (neutral, success,
warning, danger) always with a word. A dot with no label is not a status.

Chip: filter or applied tag, 28 px, icon optional, removable with an × that is a
real 44 × 44 hit area. Chips are never the only way to clear a filter — the
results header also has "Clear all".

---

## Notification and toast

Toast: bottom-left on desktop (bottom-centre above the tab bar on mobile), 320 px
max, radius 12, one sentence plus one action, auto-dismiss 6 s, pause on hover and
on focus. `role="status"` for success, `role="alert"` for errors. Never more than
one at a time; a queue of three collapses into a summary.

Inline banner: for a persistent condition (offline, draft recovered, plan
shortfall). Full width of the content column, wash ground, one line of text plus
an action.

---

## Table

Header 40 px, `--fg-subtle`, 12 px caps, sticky on scroll. Rows 48 px, 1 px
divider, hover `--state-hover`. Numeric columns right-aligned with tabular
figures. Sortable headers are buttons with `aria-sort`. Mobile: the table becomes
a list of two-line rows — the first cell as a title, two key values as meta, no
horizontal scroll for the primary content.

Empty state inside the table keeps the header and shows one sentence plus an
action.

---

## Chart

Rules, not a library choice.

- Axis labels 12 px `--fg-subtle`; grid 1 px dashed `--chart-grid`; no vertical grid.
- One highlighted series in `--fg-accent`; others from `--tv-series-*`.
- Direct labels on the last point; a legend only when there are four or more series.
- Tooltip on hover and on focus; the same numbers are always available in a table
  below or via "Show data".
- Height 240 for a card chart, 320 for a page chart. Never 3D, never a gauge, never
  a word cloud.
- A chart with no data shows the empty state, not empty axes.

Accessibility: the chart has `role="img"` with a summary label, and a real `<table>`
alternative that is visually hidden but reachable with "Show data".

---

## Avatar, list row, accordion, stepper, slider, switch, checkbox, radio, date field

**Avatar** — initials on a token colour, or an image. 24 / 32 / 40 / 64. Falls
back to initials, never to a broken image icon.

**List row** — 56 px, leading icon or avatar, title, meta, trailing action. Whole
row is a link when it navigates; the trailing action is a separate button with
its own label.

**Accordion** — one open by default in a FAQ, several open allowed in settings.
`<details>`/`<summary>` where possible, so it works without JavaScript.

**Stepper** — used only in onboarding and checkout. Shows 3 steps maximum; more
than three means the flow is too long.

**Slider** — for a simulation parameter, 4 px track, 20 px thumb, value shown
beside it, keyboard ±1 (Shift ±10). Always paired with a numeric input, because
a slider alone cannot set an exact value.

**Switch** — for an immediate setting, not for a form submit. `role="switch"`,
Space toggles, label stays visible.

**Checkbox / radio** — 20 px, 44 px hit area, label clickable, group has a
`fieldset` and `legend`.

**Date field** — native date input on mobile, three-part text field on desktop,
with a calendar popover. Always shows the format beside the label.

---

## State matrix (all components)

| State | Visual | Screen reader | Motion |
| --- | --- | --- | --- |
| Default | tokens as specified | label and role | none |
| Hover | ground +6 %, 80 ms | unchanged | 80 ms |
| Focus visible | 2 px ring + halo | unchanged | instant |
| Active / pressed | ground +10 %, 1 px shift | `aria-pressed` if toggled | 80 ms |
| Selected | selected ground + accent edge | `aria-selected` / `aria-current` | 140 ms |
| Disabled | 40 % opacity, no hover | `aria-disabled="true"`, still in tab order for discoverability unless it is a menu item | none |
| Loading | spinner + locked width, `aria-busy` | "Loading" announced once | 1.4 s skeleton pulse |
| Error | danger border, message, icon | `aria-invalid`, message linked | 140 ms |
| Success | success icon, message, 1.2 s | announced politely | 200 ms in, hold |
| Empty | one sentence + one action | normal | none |
| Offline | banner, actions queued | announced | none |

---

## Forms

- Label above the field, always. Placeholder is an example, never the label.
- Required is marked in the label text ("Email (required)"), not only with a star.
- Validate on blur, not on every keystroke. Re-validate on submit.
- One error summary at the top of a long form, with links to each field.
- Error text says what to do: "Use at least 10 characters." Not "Invalid".
- Never clear a field on error.
- Never disable the submit button as the only way to show a problem; disable it
  only while a request is in flight.

## Copy inside components

Buttons use verb plus object ("Save changes"). Empty states offer one action.
Errors name cause and fix. Confirmations repeat the verb of the action they
confirm. No "Oops", no exclamation marks, no emoji in product copy.
