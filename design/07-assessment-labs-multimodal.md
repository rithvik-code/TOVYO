# 07 — Check, Labs, multimodal input

## 1. Check (assessment)

Two products in one shell: a **quick practice check** (5–10 items, no timer) and a
**mock exam** (timed, navigable, reviewable). The difference is configuration,
not design.

### 1.1 Entry

From a course card or the plan. Always preceded by a start screen, never by a
sudden timer:

- Title, item count, time limit (or "no time limit"), what is marked, what the
  result means.
- One line on honesty: "This is scored. The tutor is not available during a
  check."
- **Start** primary, **Cancel** quiet. A mock exam adds one checkbox: "I am ready
  to start the timer."

### 1.2 Layout

Focus mode: no sidebar, no tab bar, no tutor.

```
top bar:  [Exit]  Exam title · 12 of 30       [timer]   [Flag]  [Review]
──────────────────────────────────────────────────────────────────────
main:     question stem + response area        |  navigator (desktop)
          720 px reading column                 |  240 px grid of numbers
──────────────────────────────────────────────────────────────────────
footer:   [Previous]                    [Save and next]  [Submit]
```

### 1.3 Question types

| Type | Control | Notes |
| --- | --- | --- |
| Multiple choice | Radio list, whole row clickable, A–D letters | Keyboard 1–4 |
| Multiple select | Checkbox list, "Select all that apply" in the stem | Partial credit stated before start |
| True / false | Two large buttons | |
| Numerical | Numeric input with a unit select, tolerance stated | Accepts comma or point |
| Symbolic | Maths input with palette, live parse check | "We read this as …" preview |
| Descriptive | Textarea with word count and optional rich text off | Autosave, no spellcheck suppression |
| Code | Editor, language, Run, visible tests | Tests are part of the question |
| Ordering | Drag list with keyboard alternative (numbers) | |

### 1.4 Navigator

A grid of item numbers, each with a state: unanswered (outline), answered
(filled), flagged (clay corner), current (ring). Above it: "9 answered · 3
flagged · 18 left". Below: a legend in words, not just colours. Collapses into a
"Review" sheet on mobile.

### 1.5 Answer safety

- Every answer is saved to local storage on change, and to the server within 2 s.
- A dropped connection shows "Offline. Your answers are saved on this device and
  will sync." — and they do, on reconnect.
- Leaving shows a confirmation that names what is unsaved: "You have 4 unanswered
  items. Your answers are saved. Leave and resume later?"
- Refresh restores the exact position, the timer state and the flags.
- A resume banner on return: "Resumed from your draft at 14:32."

The timer is server-authoritative. It keeps running while the tab is closed for a
mock exam, and the start screen says so.

### 1.6 Review before submit

A review screen: counts per state, a list of unanswered items as links, flags
listed, and a warning only when something is unanswered. Submit is a dialog:
"Submit 30 answers? 3 are unanswered. You cannot change answers after this."
Primary: **Submit**, quiet: **Keep working**.

### 1.7 Results

1. **Score header**: score, out of, percent, time taken, and one sentence:
   "You can now solve 8 of 12 tested skills."
2. **Per-skill breakdown**, as a table: skill, result, evidence (which items
   proved it). This is the honest part — a score is not mastery.
3. **Item review**: each item with the learner's answer, the correct answer, and
   an explanation that names the misconception where one was detected. Filter by
   wrong / flagged / all.
4. **Next steps**: one primary action, generated from the wrong items —
   "Review 3 skills (12 min)".
5. Actions: retake wrong items only, download the record, back to the course.

Never show a rank percentile unless there is a real reference population, and say
which one when there is.

### 1.8 Accessibility

Keyboard-only completion, no drag requirement, extended time available per
account, no colour-only states in the navigator, adjustable font size inside the
check, screen-reader announcements for question change ("Question 5 of 30"),
and a visible timer that can be hidden but not disabled.

---

## 2. Labs (simulation)

A lab is a topic's playground. It appears inside a lesson and can be opened
fullscreen. Purpose: let a learner change one parameter and watch the idea move.

### 2.1 Layout

```
┌──────────────────────────────┬────────────────┐
│  viewport (16:9 or taller)   │ parameters     │
│  canvas / SVG scene          │ 3–6 controls   │
│  overlay annotations         │ readouts       │
├──────────────────────────────┴────────────────┤
│  playback: ▶ ⏸ ↺  speed · step             │
└───────────────────────────────────────────────┘
```

- **Viewport**: quiet ground (paper in light, dark surface in dark), grid optional
  and off by default. Objects in ink with one clay highlighted element. Labels 12 px.
- **Parameters**: 3–6 sliders with numeric inputs, each with a unit. A reset per
  control and a global reset.
- **Readouts**: live values in tabular figures, three maximum, each with a unit
  and a short label.
- **Playback**: play, pause, reset, speed 0.5× / 1× / 2×, and step. Nothing
  auto-plays on open.
- **Instructions**: a collapsible panel with one task — "Increase the amplitude.
  What happens to the period?" — and a "Check my answer" that opens a short
  response field.

### 2.2 Interaction

Keyboard: Tab to each control, arrows adjust, Home/End jump to limits. The
canvas is never the only input — every draggable object also has a numeric
control, because dragging is not accessible and is imprecise on a phone.

On mobile the parameter panel sits below the viewport, not over it, and the
viewport keeps a 4:3 minimum so the object stays visible.

### 2.3 Performance and fallback

- Target 60 fps for SVG and canvas scenes; if frame time exceeds 24 ms for 2 s,
  reduce quality automatically (fewer samples, no shadows, static labels).
- 3D is not used in the MVP. If it is ever added, it is never the only way to
  understand the concept.
- No WebGL: show the static diagram plus the parameter table and a note — "This
  device cannot run the live simulation. The diagram and values still work."
- `prefers-reduced-motion`: nothing animates automatically; stepping is manual.

### 2.4 AI in the lab

"Explain what I am seeing" opens the tutor with the current parameter values and
the scene name in context. The answer may reference the values. It cannot change
them.

---

## 3. Multimodal input

Every multimodal feature follows the same five states: **permission →
recording → processing → result → error**. No feature starts capturing without an
explicit press, and a visible indicator is always on screen while it does.

### 3.1 Voice

- **Push to talk** is the default. Hold the microphone button, speak, release.
  Continuous mode exists and is off by default.
- While recording: the button becomes a stop control, a waveform shows level, and
  a red (token `--tv-danger`) dot with the word "Listening" is visible.
- Permission: asked on first use, with one sentence of purpose. If denied, the
  button stays but explains how to enable it, with the exact browser path.
- Processing: "Transcribing…" with a cancel. Over 8 s, add "Still working".
- Result: the transcript appears in the composer as editable text. **Nothing is
  sent until the learner presses send.**
- Playback: every tutor answer has a play control. Speaking answers show a
  progress bar and a pause; changing speed is available in the answer menu.
- Transcripts are stored with the conversation and are searchable.

### 3.2 Image and document upload

- Drop zone, paste, or picker. Accepted types are stated before the picker opens.
- Progress per file with a cancel. Files may be removed before processing starts.
- After processing: the detected structure is shown for confirmation ("We found
  4 chapters, 37 pages") before it becomes a source. This prevents a wrong parse
  becoming a wrong answer.
- Failure states: too large (with the limit), wrong type (with a list), no text
  found (offer OCR), password protected (ask for a copy without a password).

### 3.3 Camera

Used for two things: photographing a page, and photographing handwriting.

- Framing guide with a single instruction: "Fit the page inside the frame."
- Capture, then a crop confirm — the learner can adjust the corners.
- Processing shows a preview of the recognised text beside the image, so the
  learner can see what was read before it is used.
- The camera is never opened in the background. The indicator disappears the
  moment capture ends.

### 3.4 Handwriting

A drawing surface for maths and diagrams, 4 px ink stroke, undo, clear, and
"Convert to answer" which produces editable maths. If recognition confidence is
below the threshold, the image is used and the text is not.

### 3.5 Privacy indicators

- A persistent 12 px line under any capture area: "Audio stays on this device
  until you send it."
- Permission state is shown in Settings → Privacy with a revoke control.
- Recording is never started by a page load, a hover, or a keyboard shortcut.
- Anything recorded is listed in Settings → Privacy → Recent captures, with a
  delete control.

### 3.6 Accessibility of multimodal

Every audio answer has a transcript. Every image has alt text or a description
generated and marked as such. Every camera feature has a file-upload alternative.
No feature requires a microphone or a camera to complete a lesson.
