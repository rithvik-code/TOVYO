# 03 — Design system

The brand tokens are the base. This phase adds component tokens on top, so a
component never reads a raw value.

```
brand token        --tv-clay: #B24A28
semantic role      --fg-accent: var(--tv-clay)
component token    --btn-accent-bg: var(--fg-accent)
component rule     .btn--accent { background: var(--btn-accent-bg) }
```

Three layers, one direction. A component never reaches for a brand token
directly, and never for a hex value.

## 1. Colour tokens

### Brand (from Phase 03, unchanged)

| Token | Light | Dark |
| --- | --- | --- |
| `--tv-ink` | `#0B1F1C` | `#F4F1E8` |
| `--tv-clay` | `#B24A28` | `#E08A63` |
| `--tv-pine` | `#14453B` | `#7FBFAA` |
| `--tv-paper` | `#FAF7F0` | `#071311` |
| `--tv-surface` | `#FFFFFF` | `#0E1D19` |

### Semantic roles (from `tokens.css`, unchanged)

`--bg-canvas`, `--bg-surface`, `--bg-sunken`, `--bg-inverse`, `--fg-default`,
`--fg-muted`, `--fg-subtle`, `--fg-inverse`, `--fg-accent`, `--border-default`,
`--border-control`, `--border-accent`, `--action-primary-bg`,
`--action-primary-fg`, `--action-accent-bg`, `--action-accent-fg`.

### Additions in this phase

These are the only new colour values. Each is a role, not a new pigment.

| Token | Light | Dark | Purpose |
| --- | --- | --- | --- |
| `--bg-elevated` | `#FFFFFF` | `#152A24` | Menus, popovers, drawers |
| `--bg-overlay` | `rgba(11,31,28,.44)` | `rgba(0,0,0,.60)` | Modal scrim |
| `--fg-on-accent` | `#FFFFFF` | `#14211C` | Text on clay |
| `--fg-visited` | `#6B4A7A` | `#C093AE` | Visited links only |
| `--border-strong` | `#C9BFA9` | `#35473E` | Emphasis rules |
| `--focus-ring` | `#B24A28` | `#E08A63` | 2 px ring + 3 px halo |
| `--state-hover` | `rgba(11,31,28,.05)` | `rgba(244,241,232,.07)` | Row and ghost hover |
| `--state-active` | `rgba(11,31,28,.09)` | `rgba(244,241,232,.12)` | Pressed |
| `--state-selected` | `#F7E7DE` | `#2A1B14` | Selected row, active tab |
| `--skeleton` | `#EFEAE0` | `#1A2B25` | Loading block |

### Data colours

Eight series from `tokens.json`, plus `--chart-grid`, `--chart-axis`. Semantic
colours are used for meaning only: success is never a chart series.

## 2. Typography tokens

Families and scale are fixed by Phase 03. This phase names the **roles**:

| Role token | Family | Size | Line | Weight | Tracking |
| --- | --- | --- | --- | --- | --- |
| `--type-display` | Instrument Sans | 60–72 | 1.03 | 600 | -0.02em |
| `--type-page-title` | Instrument Sans | 36 | 1.15 | 600 | -0.02em |
| `--type-section` | Instrument Sans | 24 | 1.25 | 600 | -0.01em |
| `--type-subsection` | Instrument Sans | 19 | 1.35 | 600 | 0 |
| `--type-body` | Inter | 16 | 1.55 | 400 | 0 |
| `--type-body-reading` | Source Serif 4 | 18 | 1.72 | 400 | 0 |
| `--type-body-strong` | Inter | 16 | 1.55 | 600 | 0 |
| `--type-meta` | Inter | 14 | 1.5 | 400 | 0 |
| `--type-caption` | Inter | 12 | 1.45 | 500 | 0.01em |
| `--type-label` | Inter | 13 | 1.2 | 600 | 0.02em |
| `--type-button` | Inter | 14 | 1 | 600 | 0.01em |
| `--type-code` | Geist Mono | 14 | 1.65 | 400 | 0 |
| `--type-math` | KaTeX_Main | 1.05em | 1.5 | 400 | 0 |
| `--type-overline` | Inter | 11 | 1.2 | 600 | 0.08em, caps |

Rules: one display per page. Body never below 16 px, meta never below 12 px.
Figures in tables and timers are `tabular-nums`. No heading is all caps except
`--type-overline`.

## 3. Layout tokens

| Token | Value | Note |
| --- | --- | --- |
| `--container-max` | 1200 px | App content |
| `--container-marketing` | 1180 px | Landing sections |
| `--container-reading` | 720 px | Lesson prose |
| `--measure` | 66ch | Serif reading measure |
| `--sidebar-w` | 248 px | Desktop |
| `--rail-w` | 72 px | Tablet |
| `--tutor-w` | 380 px | Docked panel |
| `--topbar-h` | 56 px | |
| `--tabbar-h` | 64 px | Mobile |
| `--gutter` | 24 px | 16 px on mobile |

Grid: 12 columns, 24 px gutter, 24 px page margin on desktop, 16 px on mobile.
Cards span 12 / 8 / 6 / 4 columns. A card never spans 7 or 5 — the eye cannot
follow an irregular rhythm.

Space scale: 4, 8, 12, 16, 24, 32, 48, 64, 96. Only these values. Component
padding is 16 or 24; section spacing is 48 or 96; nothing uses an odd number.

Radii: 4 (chip), 6 (control), 10 (input), 12 (small card), 14 (card), 20 (panel,
dialog), 999 (pill). Tiles for icons use 22.5 %.

Elevation, three steps only:

| Token | Value | Use |
| --- | --- | --- |
| `--elev-flat` | none, 1 px border | Default card |
| `--elev-raised` | `0 1px 3px rgba(11,31,28,.08), 0 1px 2px rgba(11,31,28,.04)` | Hover, sticky bar |
| `--elev-overlay` | `0 12px 32px rgba(11,31,28,.10), 0 2px 6px rgba(11,31,28,.05)` | Dialog, drawer, menu |

## 4. Breakpoints

| Name | Width | Shell |
| --- | --- | --- |
| `sm` | < 640 | Mobile, bottom tabs |
| `md` | 640–767 | Mobile wide, bottom tabs |
| `lg` | 768–1023 | Tablet, icon rail |
| `xl` | 1024–1279 | Laptop, sidebar, tutor overlay |
| `2xl` | ≥ 1280 | Desktop, sidebar + docked tutor |

CSS uses `min-width` queries in this order, mobile first. No JavaScript layout
switching except for the tutor panel mode.

## 5. Motion tokens

Durations 80 / 140 / 200 / 320 / 480 ms. Easing standard, enter, exit, spring
(see `brand-guidelines.md` §12).

Named transitions, so components do not invent their own:

| Token | Spec |
| --- | --- |
| `--motion-state` | 140 ms standard, colour and opacity |
| `--motion-control` | 200 ms standard, background, border, shadow |
| `--motion-enter-panel` | 320 ms enter, translateY 8px + fade |
| `--motion-enter-sheet` | 320 ms enter, translateY 100% |
| `--motion-progress` | 480 ms spring, one shot |
| `--motion-skeleton` | 1.4 s linear, opacity 0.6→1, only in loading |

Forbidden: bounce on buttons, scale on hover, parallax, animated gradients,
confetti, animated numbers that count up.

## 6. Iconography

16 icons from `brand/assets/icons/tovyo-icons.svg` are the base. This phase adds
the functional set the product needs, drawn to the same rules: 24 grid, 1.75
stroke, round caps, 2 px padding.

Additions: home, compass, book-open, chart, search, plus, chevron, arrow-left,
arrow-right, check, x, clock, calendar, flame-off, trash, settings, user,
credit-card, shield, download, upload, mic, camera, file, play, pause, reset,
grid, list, filter, more, external, lock, sparkle, flag, message.

Every icon has a text label somewhere in the DOM, or an `aria-label`. A purely
decorative icon is `aria-hidden="true"`.

## 7. Naming convention

```
--{category}-{element}-{property}[-{variant}][-{state}]

--btn-accent-bg-hover
--card-border
--nav-item-fg-active
--input-border-focus
--chip-success-bg
```

Category is one of `color, bg, fg, border, btn, input, card, nav, chip, table,
dialog, menu, tab, chart, elev, motion, type, space, radius, size`. State is one
of `hover, focus, active, disabled, selected, loading, error, success`. That is
the whole grammar; a token outside it is a mistake.

## 8. Themes

Three settings: **Light**, **Dark**, **System**. Default is System. The choice is
stored on the account and mirrored to `localStorage` so a reload does not flash.
`color-scheme` is set on `html` so native controls match.

Dark mode is a second set of values for the same roles, not an inversion filter.
Clay lightens, pine lightens, borders keep the same relative step. Shadows are
reduced in dark mode, because a dark ground shows them badly; elevation is
carried by surface lightness instead.

## 9. Tokens in code

- `brand/assets/tokens/tokens.css` — the base, unchanged.
- `design/prototype/app.css` — component tokens, in a `:root` block at the top,
  then `[data-theme="dark"]`. Nothing else defines a colour.

A component that needs a value not in the list gets a token added in the same
change, with a name from the grammar, and a line in this document.
