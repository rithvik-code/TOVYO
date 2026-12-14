# TOVYO — Design reference

For developers. One page. Detail in `03-design-system.md` and `04-components.md`.

## Shells

| Shell | Width | Nav |
| --- | --- | --- |
| Desktop | ≥ 1280 | Sidebar 248 + top bar 56 + tutor dock 380 |
| Laptop | 1024–1279 | Sidebar 248 + tutor drawer 420 |
| Tablet | 768–1023 | Rail 72 + tutor drawer |
| Mobile | < 768 | Top bar 56 + bottom tabs 64 + tutor sheet |

Four nav items only: **Home, Explore, Learning, Progress**. Tutor, Labs, Checks,
Settings and Billing are contextual or in the account menu. Admin is a separate
shell.

## Tokens

```
brand:   --tv-ink --tv-clay --tv-pine --tv-paper --tv-surface
roles:   --bg-canvas --bg-surface --bg-sunken --bg-elevated --bg-overlay
         --fg-default --fg-muted --fg-subtle --fg-accent --fg-on-accent
         --border-default --border-control --border-strong --border-accent
         --focus-ring --state-hover --state-active --state-selected --skeleton
component: --btn-*-* --card-* --nav-* --input-* --chip-* --table-* --chart-*
```

Grammar: `--{category}-{element}-{property}[-{variant}][-{state}]`.
A component never uses a hex value or a brand token directly.

## Type roles

`--type-display` 60–72/1.03/600 · `--type-page-title` 36/1.15/600 ·
`--type-section` 24/1.25/600 · `--type-body` 16/1.55 ·
`--type-body-reading` 18/1.72 serif · `--type-meta` 14/1.5 ·
`--type-caption` 12/1.45 · `--type-label` 13/1.2/600 ·
`--type-button` 14/600 · `--type-code` 14/1.65 mono · `--type-math` 1.05em.

Minimums: 16 px body, 12 px meta, 44 px touch target.

## Layout

12 columns, 24 gutter, 1200 max, 720 reading, 66ch measure.
Space scale 4 8 12 16 24 32 48 64 96 — no other values.
Radius 4 6 10 12 14 20 999. Elevation: flat / raised / overlay.

## Components, minimum contract

`button` (primary, accent, quiet × sm, md, lg) · `input` · `textarea` · `select` ·
`search` (combobox) · `card` (static, link, selectable, stat) · `dialog` ·
`sheet` · `menu` · `tooltip` · `tabs` · `segmented` · `nav-item` · `progress`
(bar, mastery, ring) · `badge` · `chip` · `toast` · `banner` · `table` · `chart` ·
`avatar` · `list-row` · `accordion` · `switch` · `checkbox` · `radio` ·
`date-field` · `slider` · `stepper`.

Every one: default, hover, focus-visible, active, selected, disabled, loading,
error, success, empty. Focus ring 2 px + 3 px halo, never removed.

## States to implement per screen

Loading (skeleton matching the layout) · empty · error · offline · partial ·
success · permission denied.

## Motion

80 / 140 / 200 / 320 / 480 ms.
`--motion-state` 140 `--motion-control` 200 `--motion-enter-panel` 320
`--motion-progress` 480 spring. Everything 1 ms under reduced motion.
No bounce, no scale on hover, no parallax, no confetti, no counting numbers.

## Copy rules

Verb plus object on buttons. One sentence plus one action in empty states.
Errors name cause and fix. No "Oops", no emoji, no exclamation marks.
Numbers carry units. Say "not proven", not "failed".

## i18n

Keys by intent (`check.submit.confirm`), ICU plurals, `Intl` for dates and
numbers, logical CSS properties only, `dir` on `<html>`, logo never mirrored,
strings tested at +40 % length. No string concatenation.

## Accessibility gates

Keyboard-only pass · screen reader on dashboard, workspace, tutor, check ·
200 % zoom · contrast audit · reduced motion · high contrast · 44 px targets.
These are release blockers.

## Prototype

`design/prototype/index.html` — hash routes:
`#/` `#/signin` `#/onboarding` `#/dashboard` `#/explore` `#/course` `#/lesson`
`#/check` `#/lab` `#/progress` `#/settings` `#/billing` `#/admin`.
Theme switch and reduced-motion switch in the header. `Ctrl/⌘ K` opens search.
