# TOVYO — Brand

Phase 03 output. The identity, the rules, and the files.

## Read in this order

1. `reference-sheet.md` — one page, everything a designer or developer needs daily.
2. `brand-guidelines.md` — the controlling document, 17 sections.
3. `brand-deck.html` — 15-slide presentation of the same material. Open it in a browser.
4. `assets/preview.html` — every asset rendered on light and dark panels. This is the visual check page, not a product screen.

## What this folder contains

```
brand/
├── README.md                 this file
├── reference-sheet.md        one-page summary
├── brand-guidelines.md       the full guidelines, 17 sections
├── brand-deck.html           self-contained presentation
└── assets/
    ├── preview.html          visual check page for every asset
    ├── tokens/
    │   ├── tokens.json       source of truth: colour, type, space, motion, contrast
    │   └── tokens.css        CSS variables, dark theme, reduced motion, semantic roles
    ├── logo/                 13 SVGs + geometry generator + clear-space and misuse diagrams
    ├── patterns/             2 seamless SVG tiles
    ├── icons/                1 icon sheet, 16 icons on a 24 px grid
    ├── templates/            3 editable SVG templates (social, slide, email)
    ├── png/                  12 raster exports + the export script
    └── check/                verification screenshots (internal)
```

## Asset index

### Logo, `assets/logo/`

| File | Size | Use |
| --- | --- | --- |
| `tovyo-logo-primary-light.svg` | 608 × 100 | Default. Paper or white ground |
| `tovyo-logo-primary-dark.svg` | 608 × 100 | Ink ground |
| `tovyo-logo-horizontal-mono.svg` | 608 × 100 | One colour, `currentColor` |
| `tovyo-logo-stacked.svg` | 464 × 236 | Square spaces |
| `tovyo-wordmark-ink.svg` | 464 × 100 | Name without the mark |
| `tovyo-wordmark-white.svg` | 464 × 100 | Name on dark |
| `tovyo-symbol.svg` | 100 × 100 | Standalone mark |
| `tovyo-symbol-mono-ink.svg` | 100 × 100 | One colour |
| `tovyo-symbol-mono-white.svg` | 100 × 100 | One colour, on dark |
| `tovyo-monogram.svg` | 512 × 512 | Clay tile: avatar, sticker |
| `tovyo-app-icon.svg` | 1024 × 1024 | App icon, squircle r 230 |
| `tovyo-app-icon-maskable.svg` | 1024 × 1024 | Android, inside the 80 % safe zone |
| `tovyo-favicon.svg` | 32 × 32 | Browser tab, heavier stroke, solid node |
| `tovyo-logo-clearspace.svg` | 860 × 340 | Diagram: clear space and minimum sizes |
| `tovyo-logo-misuse.svg` | 900 × 620 | Diagram: six incorrect uses |
| `_generate.py` | — | Writes 13 of the files above from one geometry |

### PNG exports, `assets/png/`

`app-icon-1024`, `app-icon-512`, `app-icon-192`, `apple-touch-icon-180`,
`app-icon-maskable-512`, `favicon-48`, `favicon-32`, `favicon-16`,
`symbol-512`, `monogram-512`, `logo-primary-light-1200w`,
`logo-primary-dark-1200w`. All rendered from the SVGs with sharp and inspected.

### Other assets

| File | Size | Use |
| --- | --- | --- |
| `patterns/pattern-convergence.svg` | 240 tile | Background texture: links and clay nodes |
| `patterns/pattern-dotgrid.svg` | 24 tile | Empty states, chart grounds |
| `icons/tovyo-icons.svg` | viewBox 0 0 480 168 | 16 icons, 24 grid, 1.75 stroke, `currentColor` |
| `templates/social-square.svg` | 1080 × 1080 | Social post |
| `templates/slide-cover.svg` | 1920 × 1080 | Presentation cover |
| `templates/email-header.svg` | 600 × 152 | Email header |

## How to change things

**A colour or a size.** Edit `assets/tokens/tokens.json`, then update
`tokens.css` to match. Every colour value in the system exists in those two
files only.

**The mark.** Edit `assets/logo/_generate.py` and run `python _generate.py` from
that folder. It rewrites 13 SVGs. Never hand-edit one file: the family would
drift.

**PNG exports.** `cd assets/png && npm i sharp && node _export.mjs`. The script
only exports text-free SVGs, because a rasteriser substitutes a fallback font for
live text. Outline the template text before exporting it.

**A new asset.** Add the file, add a row to the index above, and add it to
`assets/preview.html` in the same change.

## What is verified

- All SVGs parse as valid XML (checked with an XML parser, 0 failures).
- The preview page was rendered in a browser and inspected: lockups, symbol at
  64/32/24/16 px, monogram, app icon, favicon, palette, data series, pattern,
  icon sheet, three templates, misuse and clear-space diagrams.
- PNG exports were rendered and opened: the 180 px app icon and the 16 px
  favicon are both legible.
- Every contrast ratio in `tokens.json` was measured by a script against the
  stated background, not estimated.
- No font is required to display the logo: the wordmark is drawn as strokes, not
  as text. The three templates do use live text in Instrument Sans.

## What is not verified

1. **Trademark.** A web search found no existing TOVYO brand, but this is not a
   clearance search. Treat the name as unverified until a professional search is
   done. **Unverified.**
2. **Domain and social handles.** Checked only informally. **Unverified.**
3. **Font licences.** Instrument Sans, Inter, Source Serif 4 and Geist Mono are
   open-licence, but the exact terms were not read line by line here. Confirm
   before embedding in a shipped build.
4. **Printed colour.** No press proof exists. Clay `#B24A28` is likely to shift
   on uncoated stock; ask for a proof before a large print run.
5. **The templates' typography.** They set live text in Instrument Sans, which is
   not installed on this machine, so the browser renders a fallback. Outlining the
   text in a design tool will fix it.

## Approved exceptions

None. If a constraint forces a deviation, add it here with the reason, the owner
and the date — then remove it when the constraint goes away.
