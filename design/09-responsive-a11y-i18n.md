# 09 — Responsive, accessibility, internationalisation

## 1. Responsive behaviour by screen

Mobile is not a squeezed desktop. Each screen has a deliberate mobile design.

| Screen | Desktop ≥ 1280 | Laptop 1024–1279 | Tablet 768–1023 | Mobile < 768 |
| --- | --- | --- | --- | --- |
| Landing | Two-column hero, 3-up sections | Same, tighter | Single column, product visual below | Single column, sticky bottom CTA after the hero |
| Dashboard | 12-col, next action 8 + plan 4 | Same | Next action full width, plan below | Single column; next action first; plan collapsed to a summary line |
| Explore | Categories 4 × 2, results list | 3 × 3 | 2 × 4 | 2 × 2 scroll-free tiles, results list, filters in a sheet |
| Course preview | Content 8 + sticky summary 4 | Same | Summary below content | Summary becomes a sticky bottom bar with the price-free action |
| Workspace | Outline + content + docked tutor | Outline + content, tutor drawer | Content + outline disclosure, tutor sheet | Single column, header sticky, tutor full-screen sheet |
| Check | Question + navigator | Same | Navigator in a sheet | Navigator in a sheet, footer buttons full width |
| Lab | Viewport + parameter column | Same | Parameters below | Parameters below, 4:3 viewport minimum |
| Progress | Three summary cards, table | Same | Cards stack 2 + 1 | Cards stack, table becomes two-line rows |
| Settings | Left nav + content | Same | Left nav + content | List of sections, one per screen |
| Pricing | 3 cards + table | 3 cards | 1 card per row, table scrolls sideways | 1 card per row, comparison as an accordion per plan |
| Admin | Sidebar + dense table | Same | Rail + table | Cards per row, table scrolls inside its container |

### 1.1 Rules that apply everywhere

- Content width never exceeds the viewport. If something must scroll sideways,
  it scrolls inside its own container with `overflow-x: auto`, and the container
  shows a shadow hint at the edge.
- Tap targets are at least 44 × 44 px with 8 px of space between adjacent ones.
- No hover-only information on touch. Every tooltip has a tap equivalent or is
  repeated in the layout.
- The on-screen keyboard never covers the primary action: the footer rises, or
  the action moves above the field.
- Safe areas are respected (`env(safe-area-inset-bottom)`) so the tab bar clears
  the home indicator.
- Portrait and landscape both work. Landscape is not blocked on any screen.

### 1.2 Typographic behaviour

Sizes use `clamp()` with a floor: display 72 → 40, page title 36 → 28, section 24
→ 21, body 16 fixed. Reading serif 18 → 17, never below 16. Line height grows as
the column narrows.

---

## 2. Accessibility

Target: **WCAG 2.2 AA**, with three AAA-level choices where they cost nothing
(body contrast, 16 px minimum text, no time limits by default).

### 2.1 Structure

- One `<h1>` per screen; headings in order; landmarks (`header`, `nav`, `main`,
  `aside`, `footer`) with labels when there are several.
- A "Skip to content" link is the first focusable element in the app.
- Route changes move focus to the new `<h1>` and announce the page name once.
- The document title reflects the screen: "Lesson 4 · Eigenvalues · TOVYO".

### 2.2 Keyboard

- Every task is completable with a keyboard, in reading order.
- A visible focus ring at all times (2 px accent + 3 px halo), never suppressed.
- No keyboard trap, including in dialogs and the tutor panel.
- Shortcuts: `⌘K` search, `?` shortcuts list, `G then D` dashboard, `G then L`
  learning, `Escape` closes, `Space` flips a flashcard. All can be turned off.
- `Tab` order follows the visual order. Nothing is reached by Tab that is hidden
  from sight.

### 2.3 Screen readers

- Live regions: tutor answers announce once on completion; lesson progress
  announces on change; toasts use `role="status"`, errors `role="alert"`.
- Icons are `aria-hidden` unless they carry meaning, in which case they have a
  label.
- Form errors are linked with `aria-describedby` and announced.
- A chart exposes a summary and a real table.
- The timer in a check announces at 10, 5 and 1 minute, not every minute.

### 2.4 Vision

- Contrast measured, never estimated: body 4.5:1, large 3:1, controls 3:1.
- The UI works at 200 % zoom and at 400 % reflow (320 px equivalent) without
  loss of content.
- A high-contrast mode raises borders and darkens muted text; it does not invert.
- Text is never in an image. The logo is an image with an accessible name.
- Colour is never the only signal: states carry a shape and a word.

### 2.5 Motion, sound, time

- `prefers-reduced-motion` removes transforms and sets durations to 1 ms.
- No sound plays without a user action. Captions exist for any video.
- No time limit on reading, practice, or onboarding. Only a mock exam is timed,
  and extended time is available as an account setting.

### 2.6 Cognitive access

- One primary action per screen.
- Plain language: sentences under 20 words, no jargon without a gloss.
- A "Simpler explanation" control in the tutor and on any lesson.
- Forms keep their values on error; nothing is retyped.
- No memory tests: nothing requires remembering a code from another screen.

### 2.7 Testing checklist

Keyboard-only pass on every screen; screen-reader pass (VoiceOver and NVDA) on
dashboard, workspace, tutor and check; 200 % zoom pass; contrast audit against
the token table; reduced-motion pass; high-contrast pass. Each is a release gate,
not a one-off.

---

## 3. Internationalisation

### 3.1 Structure

- No string is hardcoded in a component. All copy lives in a message catalogue
  keyed by intent: `lesson.next`, `check.submit.confirm`.
- Messages support variables and plural rules: `{count, plural, one {# skill}
  other {# skills}}`.
- No string concatenation to build a sentence, because word order differs.
- Dates, numbers, currency and lists come from `Intl`, using the account locale.
- The document language is set on `<html lang>` and updated per route.
- Interface language and explanation language are separate settings (Phase 01,
  F08). Technical terms stay in the source language with a gloss.

### 3.2 Layout for other scripts

- Logical properties only: `margin-inline-start`, `padding-inline-end`,
  `inset-inline`. No `left`/`right` in component CSS.
- `dir` is set on `<html>`; the whole layout mirrors for RTL. The logo, the
  wordmark, icons with a fixed meaning (play, check) and charts do **not** mirror.
- Line height increases to 1.8 for Arabic, Hebrew, Devanagari, Bengali, Thai and
  CJK. Font stacks add the matching Noto family.
- No letter-spacing on connected scripts; the display tracking of -0.02em is
  Latin-only.
- Text containers use `min-height` rather than fixed heights, so a longer
  translation does not clip. Buttons grow with their label; a button never has a
  fixed width.
- Copy is written for expansion: English strings are kept short, and layouts are
  tested at +40 % length.

### 3.3 Content and culture

- No idioms, sports metaphors, or culture-specific references in product copy.
- Colour meaning is never assumed: success also has a check and a word.
- Names: one "full name" field, no assumption about family name order.
- Address forms are not used in the product, so no honorific logic is needed.
- Currency and tax display follow the billing country, not the interface language.

### 3.4 Right-to-left specifics

- Sidebar moves to the right; the tutor panel to the left.
- Progress bars fill from the inline start.
- Chevrons and arrows flip; the play triangle does not.
- The convergence pattern is symmetric and needs no flip.
- Numbers stay left-to-right inside RTL text (bidi isolation with `dir="ltr"` on
  numeric spans).
