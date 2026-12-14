# TOVYO — Reference sheet

One page. Pin it. For detail, read `brand-guidelines.md`.

## Name and line

**TOVYO** — always five capitals, never "Tovyo", "TOVYO." or "TOVYO AI".
Tagline: **One intelligence. Every subject. Every learner.**
Short line: **Prove what you can do.**

## The mark

Two arms meet, a stem continues, a clay node resolves. Silhouette = **Y**; node = **O**.
Grid 100, stroke 11, round caps. Node: circle r 9 at (50, 74), clay, no stroke.

```
M20 18 L50 44     left arm
M80 18 L50 44     right arm
M50 44 L50 56     stem
circle 50,74 r9   clay node
```

Wordmark: 464 × 100, stroke 13, Instrument-like monoline, two true circles.
Lockup: 608 × 100, symbol scale 1.12 at (-6.24, -6), wordmark offset x 144.

| Rule | Value |
| --- | --- |
| Clear space | cap height ÷ 4 = 25 units on all sides |
| Min lockup | 120 px / 32 mm |
| Min symbol | 24 px / 8 mm |
| Favicon | 16 px, use `tovyo-favicon.svg` only |
| Never | stretch, rotate, recolour, shadow, busy ground, retype |

## Colour

| Token | Light | Dark | Use |
| --- | --- | --- | --- |
| ink | `#0B1F1C` | `#F4F1E8` text | text, dark grounds, primary button |
| clay | `#B24A28` | `#E08A63` | one accent per screen, the node |
| pine | `#14453B` | `#7FBFAA` | links, secondary |
| paper | `#FAF7F0` | `#071311` | page ground |
| surface | `#FFFFFF` | `#0E1D19` | cards |
| border | `#E3DCCB` | `#24352E` | hairlines |
| border-control | `#8C8578` | `#5E7068` | inputs (3.42 / 3.30:1) |
| text-2 | `#4A5652` | `#B4BCB4` | meta (7.15 / 8.93:1) |
| text-3 | `#5F6B66` | `#8E9A93` | captions (5.19 / 5.95:1) |

Measured: ink on paper 16.00 · clay on paper 5.03 · white on clay 5.38 · pine on paper 10.10.
Use `tokens.css` roles. Never a raw hex in a component.

## Type

| Role | Family | Size / line |
| --- | --- | --- |
| Display | Instrument Sans 600 | 48–72, -0.02em, 1.05 |
| Heading | Instrument Sans 600 | 24–36, -0.01em, 1.15–1.25 |
| UI and body | Inter 400 | 16, 1.5 |
| Reading | Source Serif 4 400 | 18, 1.72, 60–72 chars |
| Code | Geist Mono 400 | 14, 1.6 |
| Maths | KaTeX / STIX Two Math | 1.05× body |

Numbers: tabular, always with units. Never below 16 px body, 14 px meta.

## Space, shape, depth

Space 4/8/12/16/24/32/48/64/96. Radius 6 (control), 10 (input), 14 (card), 20 (panel).
Shadow sm on cards, lg on overlays. No glow, no glass, no gradient except a 4 % paper→clay wash at a section top.

## Icons

24 grid, 1.75 stroke, round caps, 2 padding, currentColor. Sizes 16/20/24/32.
Outline default; filled only for a selected control. Never colour alone for state.

## Motion

80 / 140 / 200 / 320 / 480 ms. Standard `(.2,0,.2,1)`, enter `(.16,1,.3,1)`, exit `(.4,0,1,1)`, spring `(.34,1.3,.64,1)`.
Nothing over 320 ms in a learning surface. Nothing loops. Honour `prefers-reduced-motion`.

## Voice

Exact, calm, warm, direct. Say the thing. One idea per sentence. Numbers with units. No flattery, no scolding, no emoji, no exclamation marks.

- Bad: "Oops! Something went wrong 😅"
- Good: "We could not save that. Your text is still here. Try again."

## One brand

TOVYO only. No Brain, Learn, Explore, Labs, Exam, Voice or Progress sub-brands.
Features are plain nouns: Path, Lesson, Check, Record, Sources, Tutor, Practice.

## Assets

`assets/logo/` · `assets/patterns/` · `assets/icons/` · `assets/templates/` · `assets/tokens/`
Geometry lives in `assets/logo/_generate.py`. Colours live in `assets/tokens/tokens.json`.

## Checks before you ship

1. Is the logo a supplied SVG, unmodified, with clear space?
2. Is there exactly one clay accent on the screen?
3. Does every text colour meet 4.5:1 (3:1 for large and controls)?
4. Is there a static equivalent for every animation?
5. Does the copy name a fact, not a feeling?
6. Does it still work at 320 px, 200 % zoom and RTL?
