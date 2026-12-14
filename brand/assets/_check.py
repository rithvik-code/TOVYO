#!/usr/bin/env python3
"""Check the brand folder: SVG validity, broken file references, asset counts.

Run from the project root:  python brand/assets/_check.py
"""
import pathlib
import re
import sys
import xml.dom.minidom

root = pathlib.Path("brand")
problems = []

for f in sorted(root.rglob("*.svg")):
    try:
        xml.dom.minidom.parse(str(f))
    except Exception as e:  # noqa: BLE001
        problems.append(f"invalid XML: {f} ({e})")

for f in list(root.rglob("*.md")) + list(root.rglob("*.html")):
    text = f.read_text(encoding="utf-8", errors="ignore")
    for target in re.findall(r'(?:src|href)="([^"#:]+)"', text):
        if not (f.parent / target).exists():
            problems.append(f"broken link: {f} -> {target}")
    for ref in re.findall(r"`((?:assets/)?[\w./-]+\.(?:svg|png|md|json|css|py|mjs|html))`", text):
        if (f.parent / ref).exists() or (root / ref).exists() or pathlib.Path(ref).exists():
            continue
        # A bare filename (e.g. tovyo-symbol.svg) may live anywhere under assets/.
        if list((root / "assets").rglob(pathlib.PurePath(ref).name)):
            continue
        problems.append(f"broken reference: {f} -> {ref}")

svgs = list((root / "assets").rglob("*.svg"))
pngs = list((root / "assets").rglob("*.png"))
print(f"svg files: {len(svgs)}")
print(f"png files: {len(pngs)}")
for f in sorted(root.rglob("*.md")):
    print(f"{len(f.read_text(encoding='utf-8').split()):6d} words  {f}")

if problems:
    print(f"\n{len(problems)} problem(s):")
    for p in problems:
        print("  " + p)
    sys.exit(1)
print("\nAll checks passed: XML valid, no broken references.")
