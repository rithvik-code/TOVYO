// Rasterise the vector logo assets to the PNG sizes that app stores, favicons
// and email clients require. SVG stays the master; PNGs are derived.
//
// Setup (once):  npm i sharp
// Run:           node _export.mjs
//
// Only text-free SVGs are exported here: librsvg substitutes a fallback font for
// live text, so the templates are outlined or exported from a design tool instead.

import sharp from "sharp";
import { mkdir } from "node:fs/promises";
import { fileURLToPath } from "node:url";
import path from "node:path";

const here = path.dirname(fileURLToPath(import.meta.url));
const logo = path.join(here, "..", "logo");

const jobs = [
  { src: "tovyo-app-icon.svg", out: "app-icon-1024.png", size: 1024 },
  { src: "tovyo-app-icon.svg", out: "app-icon-512.png", size: 512 },
  { src: "tovyo-app-icon.svg", out: "app-icon-192.png", size: 192 },
  { src: "tovyo-app-icon.svg", out: "apple-touch-icon-180.png", size: 180 },
  { src: "tovyo-app-icon-maskable.svg", out: "app-icon-maskable-512.png", size: 512 },
  { src: "tovyo-favicon.svg", out: "favicon-48.png", size: 48 },
  { src: "tovyo-favicon.svg", out: "favicon-32.png", size: 32 },
  { src: "tovyo-favicon.svg", out: "favicon-16.png", size: 16 },
  { src: "tovyo-symbol.svg", out: "symbol-512.png", size: 512 },
  { src: "tovyo-monogram.svg", out: "monogram-512.png", size: 512 },
  { src: "tovyo-logo-primary-light.svg", out: "logo-primary-light-1200w.png", width: 1200 },
  { src: "tovyo-logo-primary-dark.svg", out: "logo-primary-dark-1200w.png", width: 1200 },
];

for (const job of jobs) {
  const img = sharp(path.join(logo, job.src), { density: 900 });
  const resized = job.size
    ? img.resize(job.size, job.size, { fit: "contain", background: { r: 0, g: 0, b: 0, alpha: 0 } })
    : img.resize({ width: job.width });
  await resized.png({ compressionLevel: 9 }).toFile(path.join(here, job.out));
  console.log("wrote", job.out);
}
console.log(`\n${jobs.length} PNG files written to brand/assets/png/`);
