# Phase 10 — Examination Tools: Technology Evaluation

Date: 2026-12-19. Goal: build the examination intelligence engine without new
runtime dependencies and without sending answer keys to learners.

## Decision summary

| Need | Decision | Reason |
| --- | --- | --- |
| Charts and heatmap | Own SVG components (`components/exams/charts.tsx`) | No dependency, server-rendered, accessible text tables and `aria-label`s, small bundle. |
| Math answer equivalence | Own parser in `grading.ts` | No `eval`/`Function`, safe on the server, supports + − × ÷ ^, parentheses, implicit multiplication, constants and a function whitelist. |
| Rich text / math display | Existing KaTeX from Phase 09 (optional dynamic import) | Already installed (MIT). |
| Drag and drop in builders | Move up/down buttons plus select menus | Accessible alternative is the primary control, keyboard and screen-reader safe. |
| QTI 3.0 | Own XML writer/parser (subset) | Full IMS QTI would add a large dependency and still not map all 18 types. Partial support is documented in the export response notes. |
| Moodle XML | Own parser (subset) | Same reason; objective types only, clear warnings. |
| CSV/JSON | Own serialiser and Zod validator | No dependency; size limits; no formula leading characters in exports. |
| PDF reports | Browser print CSS (`/exams/[id]/print`, results print) | No headless browser or PDF library on the server. |
| Server timing | Postgres `now()` and `expires_at` in RPC | Server-authoritative, works without extra clocks. |
| AI rubric suggestion | Existing Phase 07 provider layer (`callProviderJson`) | Labelled `ai_suggested`, never final without human review. |

## Evaluated and not added

| Tool | Verdict | Why |
| --- | --- | --- |
| SurveyJS / FormEngine | Rejected | Heavy renderer and licence mix for 18 custom types; we need answer-key stripping and server grading. |
| React Flow / XFlow | Rejected | Not needed for syllabus or blueprint views. |
| Chart.js / Recharts / ECharts | Rejected | Bundle size; our charts are simple bars, lines, stat tiles and a grid heatmap. |
| math.js / algebra.js | Rejected | Large; own parser handles the supported equivalence cases and stays safe. |
| KaTeX (new install) | Reused | Already present from Phase 09. |
| IMS QTI library / moodle-xml | Rejected | Partial mapping is unavoidable; own code keeps the supported subset explicit. |
| Puppeteer PDF | Rejected | Server cost and browser dependency; print CSS covers paper export. |
| jsPDF | Rejected | Would duplicate print CSS without real benefit. |
| Proctoring SDKs | Rejected | Invasive; the design avoids webcam, keystroke or clipboard monitoring. |
| OCR library (tesseract.js) | Deferred | Scanned PDF import is out of scope; JSON, CSV and text paste are supported. |

## Licences

No new package. Existing stack: Next.js (MIT), React (MIT), Zod (MIT),
KaTeX (MIT; fonts OFL-1.1), Supabase JS (MIT), Tailwind (MIT), Vitest (MIT).
