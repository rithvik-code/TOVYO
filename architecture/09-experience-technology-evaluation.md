# Phase 09 — Interactive learning technology evaluation

Date: 2026-12-18. Question: which interactive, media, math and code tools
should TOVYO use for Phase 09, and which should it reject or defer?

All tools below were checked against their official documentation and license
files in principle; no tool was installed except **KaTeX**. License texts can
change, so re-check before adding any dependency. Nothing here depends on a
paid hosted service.

## Matrix

| Tool | License (core) | Maintenance / status | Hosting and paid use | Browser and mobile | Accessibility | Size / performance | Verdict |
| --- | --- | --- | --- | --- | --- | --- | --- |
| **H5P** | MIT core; **content types have mixed licenses** (some restrict commercial use or modification) | Active (H5P Group) | Self-host needs a CMS plugin (WordPress/Drupal/Moodle) or H5P.com paid SaaS; standalone needs iframe + LMS/xAPI | Good in iframes | Mixed; interactive video and drag types are usable but not consistently keyboard-friendly | iframe runtime per embed; loads on every embed | **Rejected.** Mixed content-type licenses, external LMS/iframe runtime and duplicate data model. Native TOVYO activities are lighter, accessible and RLS-controlled. |
| **Blockly** | Apache-2.0 | Active (Google) | Free self-host | Good desktop; drag-heavy on mobile | Block dragging has keyboard options but is not a full text-editor equivalent | Large (several hundred KB to MB) | **Rejected for now.** Visual programming is not a current objective. Would load only on a specialist page if added later. |
| **JSXGraph** | MIT | Active | Free self-host | Good | Canvas/SVG hybrid; needs labelled text alternatives | Medium (~300 KB+) | **Rejected for now.** Native SVG graph slider covers the seeded algebra lesson. Revisit for geometry, vectors and transformations as a lazy-loaded renderer. |
| **Phaser** | MIT | Active | Free self-host | Good touch support | Poor: canvas games need a separate accessible version | Large (~1 MB+); WebGL/Canvas memory | **Rejected.** No educational mini-game in Phase 09 justifies the size, accessibility gap or mobile cost. |
| **Pyodide** | MPL-2.0 | Active | Free self-host | Works in modern browsers; slow first load | Text-based exercises can be accessible | Very large (10 MB+ with packages) and needs Web Worker isolation | **Deferred (planned).** No Python execution exists today. Any future Python runner must be a lazy Web Worker on a dedicated challenge page; never on the server. |
| **KaTeX** | MIT | Active | Free | Good; CSS + fonts | Output has proper HTML structure; formulas keep text label | Small, synchronous, fast | **Selected.** Installed as `katex@0.16.22`. Used through a dynamic import in the lesson renderer only. |
| **MathJax** | Apache-2.0 | Active | Free | Good | Good | Larger and slower than KaTeX | **Rejected for now.** KaTeX covers school-level notation. Revisit if advanced LaTeX (macros, chemistry, very complex layout) is needed. |
| **Monaco Editor** | MIT | Active | Free | Weak on small touch screens | Improving but complex | Large (~2–4 MB with workers) | **Rejected for now.** A labelled monospace textarea plus Web Worker sandbox is enough for short exercises. |
| **CodeMirror** | MIT (packages) | Active | Free | Good | Good; supports screen readers reasonably | Small when tree-shaken | **Planned.** Best upgrade path for a richer code editor on the dedicated challenge screen. Not installed in Phase 09 to avoid unused weight. |
| **React Flow** | MIT | Active | Free | Fair on touch | Node dragging needs keyboard alternatives | Medium | **Rejected for now.** Concept maps are not an activity type in Phase 09. Use registry blocks and SVG diagrams instead. |
| **Three.js** | MIT | Active | Free | Works with WebGL; battery cost on mobile | Poor without a text alternative | Large (~600 KB+) | **Rejected.** No learning objective in Phase 09 needs 3D. |

## Other choices checked

* **Mermaid** (MIT): useful for static flow diagrams, but adds a renderer for
  little gain. Native text diagrams and SVG are used instead.
* **Sandpack** (Apache-2.0 / MIT packages): web-code previews need a hosted
  bundler service or a heavy in-browser bundler. Rejected for Phase 09 because
  it can mislead about what runs locally.
* **TS-FSRS 6.0.1** (MIT, already installed in Phase 08): reused unchanged for
  flashcard scheduling. No second spaced-repetition library.

## Paid infrastructure and license cautions

* None of the selected tools (KaTeX, TS-FSRS) needs paid hosting or an API key.
* H5P.com, hosted Sandpack bundling and managed xAPI/LRS services are paid or
  limited free tiers. The rejection avoids them.
* H5P content-type licenses are **not uniform**. "Free H5P" does not mean every
  content type is MIT or commercial-use safe. Always read each content type
  license before reuse.
* CodeMirror and TipTap-style packages use MIT for core packages; extensions
  and icons can have different licenses. Check again before adding.
* Fonts shipped with KaTeX are under the SIL Open Font License (OFL-1.1) or
  compatible licenses; keep the KaTeX license and font notices in the build.

## Language and execution support (actual)

| Language | Execution | Isolated? | Notes |
| --- | --- | --- | --- |
| JavaScript (function challenges) | Browser Web Worker, created from a Blob, 1.5 s default time limit | Yes, no DOM access. **Results are client-reported and not tamper-proof.** | Runs only when the learner presses Run on a code activity. Never sent to the server for execution. |
| Any other language (Python, SQL, C, …) | Not executed | n/a | Answer is saved as `needs_review` with a reference explanation. No claim of running code. |
| AI-generated code | Never executed automatically | n/a | Stored as text. Reference solutions are never run on the server. |

## Decision

1. Use **native HTML, SVG and React components** through the activity and block
   registries. They are accessible, small and controlled by RLS.
2. Use **KaTeX** only for formulas, loaded dynamically.
3. Use a **browser Web Worker** for JavaScript challenges, with an explicit
   non-tamper-proof trust model.
4. Keep heavy tools out of the bundle. Add them later only as lazy, opt-in
   renderers behind the registry when a learning objective needs them.

## Revisit when

* Geometry or transformations need JSXGraph.
* Longer code exercises justify CodeMirror.
* Safe Python execution becomes a requirement; then add lazy Pyodide in a
  dedicated Worker page with clear memory and startup expectations.
* A real curriculum needs games; then prototype an accessible game with a
  non-game equivalent and measure learning benefit before bundling Phaser.
