#!/usr/bin/env python3
"""Generate the TOVYO logo family from one geometry definition.

Run from this folder:  python _generate.py

Why a generator: the symbol appears in 12 files. Hand-editing 12 copies of the
same path data is how brand assets drift. Change the numbers here, re-run, and
every file stays identical.

Geometry, symbol, 100 x 100 grid:
  - two arms descend at 36 degrees and meet at (50, 44)
  - one stem continues to (50, 56)
  - a ring at (50, 74) with 6.5 units of air above it
  - stroke 11, round caps, so every terminal is a half circle
  The visual box is x 14.5..85.5, y 12.5..87.5 and is optically centred.

Geometry, wordmark, cap height 100, stroke 13:
  - T O V Y O built from straight strokes plus one true circle
  - advances 86 / 103 / 86 / 86 / 103, total 464
"""
import pathlib

HERE = pathlib.Path(__file__).parent

INK = "#0B1F1C"
CLAY = "#B24A28"
PAPER = "#F4F1E8"
CLAY_DARK = "#E08A63"
WHITE = "#FFFFFF"


def symbol(fg=INK, node=CLAY, stroke=11, scale=1.0, tx=0.0, ty=0.0):
    """Return the symbol as an SVG group. Geometry is fixed; only colour and transform change."""
    return f'''  <g transform="translate({tx:.2f},{ty:.2f}) scale({scale:.4f})" fill="none" stroke-width="{stroke}" stroke-linecap="round" stroke-linejoin="round">
    <path d="M20 18 L50 44" stroke="{fg}"/>
    <path d="M80 18 L50 44" stroke="{fg}"/>
    <path d="M50 44 L50 56" stroke="{fg}"/>
    <circle cx="50" cy="74" r="9" fill="{node}" stroke="none"/>
  </g>'''


def symbol_filled_node(fg=INK, node=CLAY):
    """Small-size variant: solid node so it survives 16 px rendering."""
    return f'''  <g fill="none" stroke="{fg}" stroke-width="11" stroke-linecap="round" stroke-linejoin="round">
    <path d="M20 18 L50 44"/>
    <path d="M80 18 L50 44"/>
    <path d="M50 44 L50 56"/>
  </g>
  <circle cx="50" cy="74" r="8.5" fill="{node}" stroke="{fg}" stroke-width="3"/>'''


def wordmark(fg=INK, dx=0, stroke=13):
    return f'''  <g transform="translate({dx},0)" fill="none" stroke="{fg}" stroke-width="{stroke}" stroke-linecap="round" stroke-linejoin="round">
    <g transform="translate(8,0)">
      <path d="M6.5 6.5 H63.5"/>
      <path d="M35 6.5 V93.5"/>
    </g>
    <g transform="translate(94,0)"><circle cx="43.5" cy="50" r="43.5"/></g>
    <g transform="translate(197,0)">
      <path d="M6.5 6.5 L35 93.5"/>
      <path d="M63.5 6.5 L35 93.5"/>
    </g>
    <g transform="translate(283,0)">
      <path d="M6.5 6.5 L35 50"/>
      <path d="M63.5 6.5 L35 50"/>
      <path d="M35 50 V93.5"/>
    </g>
    <g transform="translate(369,0)"><circle cx="43.5" cy="50" r="43.5"/></g>
  </g>'''


def svg(w, h, title, body, extra=""):
    return f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" width="{w}" height="{h}" role="img" aria-labelledby="tvTitle">{extra}
  <title id="tvTitle">{title}</title>
{body}
</svg>
'''


# Lockup placement: symbol visual height is 84% of cap height.
SYM_S = 1.12          # 75 visual units to 84
SYM_TX = -6.24
SYM_TY = -6.0
WM_DX = 144

files = {}

files["tovyo-symbol.svg"] = svg(100, 100, "TOVYO symbol", symbol())
files["tovyo-symbol-mono-ink.svg"] = svg(100, 100, "TOVYO symbol, monochrome ink", symbol(fg=INK, node=INK))
files["tovyo-symbol-mono-white.svg"] = svg(100, 100, "TOVYO symbol, monochrome white", symbol(fg=WHITE, node=WHITE))
files["tovyo-wordmark-ink.svg"] = svg(464, 100, "TOVYO wordmark", wordmark())
files["tovyo-wordmark-white.svg"] = svg(464, 100, "TOVYO wordmark, white", wordmark(fg=PAPER))

files["tovyo-logo-primary-light.svg"] = svg(
    608, 100, "TOVYO primary logo, light background",
    symbol(tx=SYM_TX, ty=SYM_TY, scale=SYM_S) + "\n" + wordmark(dx=WM_DX))
files["tovyo-logo-primary-dark.svg"] = svg(
    608, 100, "TOVYO primary logo, dark background",
    symbol(fg=PAPER, node=CLAY_DARK, tx=SYM_TX, ty=SYM_TY, scale=SYM_S) + "\n" + wordmark(fg=PAPER, dx=WM_DX))

files["tovyo-logo-horizontal-mono.svg"] = svg(
    608, 100, "TOVYO logo, one colour",
    symbol(fg="currentColor", node="currentColor", tx=SYM_TX, ty=SYM_TY, scale=SYM_S) + "\n"
    + wordmark(fg="currentColor", dx=WM_DX))

files["tovyo-logo-stacked.svg"] = svg(
    464, 236, "TOVYO stacked logo",
    symbol(tx=182, ty=4) + "\n" + wordmark(dx=0).replace('<g transform="translate(0,0)"', '<g transform="translate(0,122)"'))

files["tovyo-monogram.svg"] = svg(
    512, 512, "TOVYO monogram",
    '  <rect width="512" height="512" rx="115" fill="' + CLAY + '"/>\n'
    + symbol(fg="#FAF7F0", node=INK, tx=86, ty=86, scale=3.4),
    extra="")

# App icon: symbol visual height 46% of the tile.
files["tovyo-app-icon.svg"] = svg(
    1024, 1024, "TOVYO app icon",
    '  <rect width="1024" height="1024" rx="230" fill="' + INK + '"/>\n'
    + symbol(fg=PAPER, node=CLAY_DARK, tx=198, ty=198, scale=6.28))
files["tovyo-app-icon-maskable.svg"] = svg(
    1024, 1024, "TOVYO maskable app icon",
    '  <rect width="1024" height="1024" fill="' + INK + '"/>\n'
    + symbol(fg=PAPER, node=CLAY_DARK, tx=232, ty=232, scale=5.6))

# Favicon: 32 grid, optical weight, solid node.
files["tovyo-favicon.svg"] = svg(
    32, 32, "TOVYO favicon",
    '''  <g fill="none" stroke="#0B1F1C" stroke-width="4.4" stroke-linecap="round" stroke-linejoin="round">
    <path d="M7.4 6.2 L15.4 13.4"/>
    <path d="M24.6 6.2 L16.6 13.4"/>
    <path d="M16 13.4 L16 17"/>
  </g>
  <circle cx="16" cy="22.8" r="3" fill="#B24A28"/>''')

for name, content in files.items():
    (HERE / name).write_text(content, encoding="utf-8")
    print("wrote", name)
