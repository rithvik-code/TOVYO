/* TOVYO prototype — screens inside the app shell. */

const SCREENS = {};
const SCREEN_ACTIONS = {};

function statePill(state) {
  const map = {
    proven: ["full", "Proven"],
    practising: ["half", "Practising"],
    "not-started": ["", "Not started"],
  };
  const [cls, label] = map[state] || map["not-started"];
  return `<span class="state-pill"><i class="${cls}"></i><strong>${label}</strong></span>`;
}

/* ---------------- dashboard ---------------- */
SCREENS.dashboard = () =>
  shell("#/dashboard", {
    crumbs: `<span>Home</span>`,
    content: `
    <div class="page-head">
      <div>
        <h1>Good evening, Amara.</h1>
        <p class="meta" style="margin:6px 0 0">${DATA.goal.daysLeft} days to your networks exam · ${DATA.goal.sessionsLeft} sessions left in the plan.</p>
      </div>
    </div>

    <div class="grid">
      <section class="card col-8" aria-labelledby="next-h">
        <div class="card__head">
          <span class="badge badge--accent">Next</span>
          <span class="meta">Session ${DATA.plan[0].n} · ${DATA.plan[0].mins} min</span>
        </div>
        <h2 id="next-h" style="font-size:26px;margin-bottom:8px">${DATA.plan[0].title}</h2>
        <p class="meta" style="max-width:52ch">Follows matrices, which you proved on Tuesday. This session covers the eigenvalue equation and what the second eigenvalue controls.</p>
        <div style="display:flex;gap:10px;margin-top:20px;flex-wrap:wrap">
          <a class="btn btn--primary" href="#/lesson">Start session</a>
          <a class="btn btn--ghost" href="#/progress">See the plan</a>
        </div>
      </section>

      <section class="card col-4" aria-labelledby="plan-h">
        <div class="card__head"><h3 id="plan-h">This week</h3><span class="meta">3 of 14 done</span></div>
        <div class="bar" style="margin-bottom:16px"><span style="width:33%"></span></div>
        <div class="rows">
          ${DATA.plan
            .map(
              (p) => `<div class="row-item" style="padding:10px 0">
              <span class="dot" style="width:22px;height:22px;border-radius:50%;border:1.5px solid ${p.state === "now" ? "var(--tv-clay)" : "var(--border-control)"};display:grid;place-items:center;font-size:11px;flex:none">${p.n}</span>
              <div class="row-item__main"><strong style="font-size:14px">${p.title}</strong><span>${p.when} · ${p.mins} min</span></div>
            </div>`
            )
            .join("")}
        </div>
        <a class="btn btn--quiet btn--sm btn--block" href="#/progress" style="margin-top:12px">Open the full plan</a>
      </section>

      <section class="col-12">
        <div style="display:flex;align-items:baseline;gap:12px;margin:12px 0">
          <h2 style="font-size:19px">Continue</h2><a class="meta" href="#/explore" style="margin-inline-start:auto">All courses</a>
        </div>
        <div class="grid">
          <a class="card card--link col-4" href="#/lesson">
            <p class="caption" style="margin-bottom:8px">${DATA.course.subject}</p>
            <h3 style="font-size:17px;margin-bottom:10px">${DATA.course.title}</h3>
            <div class="bar" style="margin-bottom:8px"><span style="width:33%"></span></div>
            <p class="caption">Lesson ${DATA.course.lesson} of ${DATA.course.lessons} · resume ${DATA.lessons[3].title}</p>
          </a>
          <a class="card card--link col-4" href="#/lesson">
            <p class="caption" style="margin-bottom:8px">Mathematics</p>
            <h3 style="font-size:17px;margin-bottom:10px">Probability for engineers</h3>
            <div class="bar bar--pine" style="margin-bottom:8px"><span style="width:12%"></span></div>
            <p class="caption">Lesson 2 of 16 · prerequisite for queueing</p>
          </a>
          <div class="card card--pad col-4">
            <p class="caption" style="margin-bottom:10px">Review due</p>
            <p style="font-size:26px;font-family:var(--tv-font-display);font-weight:600;margin:0 0 4px" class="num">${DATA.reviewDue.count} skills</p>
            <p class="caption" style="margin-bottom:14px">About ${DATA.reviewDue.minutes} minutes. Spaced from checks on 2 and 9 December.</p>
            <button class="btn btn--quiet btn--sm btn--block" data-action="open-tutor">Start review</button>
          </div>
        </div>
      </section>

      <section class="card col-7" aria-labelledby="disc-h">
        <div class="card__head"><h3 id="disc-h">Suggested next</h3></div>
        <div class="rows">
          ${DATA.suggestions
            .map(
              (s) => `<div class="row-item">
              <div class="icon-sq">${icon("sparkle")}</div>
              <div class="row-item__main"><strong>${s.title}</strong><span>${s.reason} · ${s.mins} min</span></div>
              <a class="btn btn--quiet btn--sm" href="#/lesson">Open</a>
            </div>`
            )
            .join("")}
        </div>
      </section>

      <section class="card col-5" aria-labelledby="act-h">
        <div class="card__head"><h3 id="act-h">Recent</h3><a class="meta" href="#/progress" style="margin-inline-start:auto">Record</a></div>
        <div class="rows">
          ${DATA.activity
            .map(
              (a) => `<div class="row-item" style="padding:9px 0">
              <div class="row-item__main"><strong style="font-size:14px;font-weight:500">${a.what}</strong><span>${a.when}</span></div>
            </div>`
            )
            .join("")}
        </div>
      </section>
    </div>`,
  });

/* ---------------- explore ---------------- */
SCREENS.explore = () =>
  shell("#/explore", {
    crumbs: `<a href="#/dashboard">Home</a><span>/</span><span>Explore</span>`,
    content: `
    <div class="page-head">
      <div>
        <h1>Explore</h1>
        <p class="meta" style="margin:6px 0 0">Subjects, pathways and single topics. No deadline needed.</p>
      </div>
    </div>

    <div class="field" style="max-width:560px">
      <label for="exq" class="caption">Search subjects, topics, pathways</label>
      <input class="input" id="exq" type="search" placeholder="Try “eigenvalues” or “queueing”" style="height:48px">
    </div>

    <div class="chips" style="margin:20px 0 8px">
      <span class="chip chip--action">Level: Beginner ×</span>
      <span class="chip chip--action">Length: 2–10 h ×</span>
      <span class="chip chip--action">Has check</span>
      <span class="chip chip--action">Language</span>
      <a class="meta" href="#/explore" style="margin-inline-start:auto">Clear all</a>
    </div>

    <div class="grid" style="margin:20px 0 32px">
      ${DATA.explore.categories
        .map(
          (c) => `<a class="card card--link col-3" href="#/course" style="padding:18px">
          <div style="display:flex;align-items:center;gap:10px;margin-bottom:10px">
            <span class="icon-sq" style="width:32px;height:32px;border-radius:8px">${icon("compass", 16)}</span>
            <strong style="font-size:15px">${c.name}</strong>
          </div>
          <p class="caption" style="margin:0">${c.n} pathways</p>
        </a>`
        )
        .join("")}
    </div>

    <div style="display:flex;align-items:baseline;gap:12px;margin-bottom:8px">
      <h2 style="font-size:19px">5 results</h2>
      <span class="meta" style="margin-inline-start:auto">Sorted by fit to your level</span>
    </div>

    <div class="card card--flush">
      ${DATA.explore.results
        .map(
          (r, i) => `<div class="row-item" style="padding:18px 20px;${i ? "border-top:1px solid var(--card-border)" : ""}">
          <div class="row-item__main">
            <strong style="font-size:16px">${r.title}</strong>
            <span>${r.subject} · ${r.level} · about ${r.hours} h</span>
            <p class="caption" style="margin:4px 0 0">${r.has} · ${r.note}</p>
          </div>
          <a class="btn btn--quiet btn--sm" href="#/course">Preview</a>
        </div>`
        )
        .join("")}
    </div>`,
  });

/* ---------------- course preview ---------------- */
SCREENS.course = () =>
  shell("#/explore", {
    crumbs: `<a href="#/explore">Explore</a><span>/</span><a href="#/explore">Computing</a><span>/</span><span>Spectral methods</span>`,
    content: `
    <div class="grid">
      <div class="col-8">
        <p class="overline">Computing · Postgraduate</p>
        <h1 style="margin:8px 0 10px">Spectral methods for networks</h1>
        <p class="meta" style="margin-bottom:24px">6 hours · 14 sessions · updated 3 days ago</p>

        <section class="card" style="margin-bottom:20px">
          <h2 style="font-size:19px;margin-bottom:14px">What you will be able to do</h2>
          <ul style="margin:0;padding-inline-start:20px;display:grid;gap:8px;font-size:15px">
            ${DATA.course.objectives.map((o) => `<li>${o}</li>`).join("")}
          </ul>
        </section>

        <section class="card" style="margin-bottom:20px">
          <h2 style="font-size:19px;margin-bottom:6px">Prerequisites</h2>
          <p class="caption" style="margin-bottom:14px">Told before you start, not after you struggle.</p>
          ${DATA.course.prerequisites
            .map(
              (p) => `<div class="row-item" style="padding:10px 0"><div class="row-item__main"><strong style="font-weight:500;font-size:15px">${p.name}</strong></div>${statePill(p.state)}</div>`
            )
            .join("")}
        </section>

        <section class="card" style="margin-bottom:20px">
          <h2 style="font-size:19px;margin-bottom:14px">What is inside</h2>
          <div class="rows">
            ${DATA.lessons
              .slice(0, 5)
              .map(
                (l) => `<div class="row-item" style="padding:9px 0"><span class="dot" style="width:8px;height:8px;border-radius:50%;background:var(--border-control);flex:none"></span><div class="row-item__main"><strong style="font-weight:500;font-size:14px">${l.title}</strong></div><span class="caption">${l.state === "locked" ? "needs " + l.needs : "open"}</span></div>`
              )
              .join("")}
          </div>
          <p class="caption" style="margin:12px 0 0">7 more topics, including queueing and random walks.</p>
        </section>

        <section class="card">
          <h2 style="font-size:19px;margin-bottom:14px">Assessment</h2>
          <table>
            <thead><tr><th>Type</th><th>Count</th><th>Marked</th><th class="num">Time</th></tr></thead>
            <tbody>
              <tr><td>Practice</td><td>96 items</td><td>Automatic, with explanations</td><td class="num">3 h</td></tr>
              <tr><td>Checks</td><td>3</td><td>Per skill, not per score</td><td class="num">20 min each</td></tr>
              <tr><td>Final</td><td>1</td><td>Mixed, with a record</td><td class="num">45 min</td></tr>
            </tbody>
          </table>
        </section>
      </div>

      <aside class="col-4">
        <div class="card" style="position:sticky;top:80px">
          <p class="overline" style="margin-bottom:10px">Your fit</p>
          <p style="font-size:15px;margin-bottom:16px">You have proved 2 of the 3 prerequisites. <strong>Signals and transforms</strong> is not started.</p>
          <a class="btn btn--primary btn--block btn--lg" href="#/lesson">Add to my learning</a>
          <a class="btn btn--ghost btn--block" href="#/lesson" style="margin-top:8px">Preview a lesson</a>
          <hr class="divider">
          <dl class="kv">
            <dt>Sources</dt><dd>TOVYO reference library<br><span class="caption">Not from your material</span></dd>
            <dt>Commitment</dt><dd>About 6 hours over 2 weeks</dd>
            <dt>Plan</dt><dd>Ends with a final check, no card needed</dd>
          </dl>
        </div>
      </aside>
    </div>`,
  });

/* ---------------- lesson workspace ---------------- */
function lessonBody() {
  const mathLesson = `
    <div class="prose">
      <p>An eigenvector is a direction that the matrix does not rotate. Multiply the matrix by the vector and you get the same vector back, scaled by a number. That number is the eigenvalue.</p>
      <p class="math--block"><span class="math">A<strong>v</strong> = λ<strong>v</strong></span></p>
      <p>For a graph with adjacency matrix <span class="math">A</span>, the eigenvectors describe patterns that survive a step of the random walk. The largest eigenvalue is the degree, for a regular graph. The interesting one is the second.</p>

      <div class="block callout">
        <span>${icon("sparkle", 18)}</span>
        <div><strong>Why this matters.</strong> The gap between the first and second eigenvalue measures how quickly the walk forgets where it started. Small gap, slow mixing.</div>
      </div>

      <h3>Worked example</h3>
      <div class="card card--pad" style="font-family:var(--tv-font-ui);font-size:15px">
        <div class="rows">
          ${[
            "Write the transition matrix P = D⁻¹A.",
            "Find the eigenvalues of P. The largest is always 1.",
            "The second largest, λ₂, controls the shrinkage.",
            "Bound the distance after t steps by λ₂ᵗ.",
          ]
            .map(
              (s, i) => `<div class="row-item" style="padding:8px 0"><span class="dot" style="width:22px;height:22px;border-radius:6px;background:var(--chip-bg);display:grid;place-items:center;font-size:12px;font-weight:600;flex:none">${i + 1}</span><div class="row-item__main"><strong style="font-weight:500;font-size:14px">${s}</strong></div></div>`
            )
            .join("")}
        </div>
      </div>

      <h3>Check yourself</h3>
      <div class="card">
        <p style="font-family:var(--tv-font-ui);font-size:15px;margin-bottom:14px">A 6-regular graph has second largest eigenvalue 3. What does that tell you about mixing?</p>
        <div style="display:grid;gap:8px">
          <button class="answer">It mixes faster than a graph with λ₂ = 5</button>
          <button class="answer">It mixes slower than a graph with λ₂ = 5</button>
          <button class="answer">The gap tells you nothing about mixing</button>
        </div>
        <p class="caption" style="margin:12px 0 0">Answering is disabled in this prototype. The feedback pattern is specified in §06.</p>
      </div>

      <h3>Flashcard</h3>
      <div class="flashcard ${STATE.flashcard ? "is-flipped" : ""}" data-action="flip" role="button" tabindex="0" aria-label="Flip flashcard">
        <div class="flashcard__inner">
          <div class="flashcard__face"><div><p class="caption" style="margin-bottom:8px">Term</p><p class="math" style="font-size:1.3em">Spectral gap</p></div></div>
          <div class="flashcard__face flashcard__face--back"><div><p class="caption" style="margin-bottom:8px">Definition</p><p style="font-family:var(--tv-font-ui);font-size:15px;margin:0">The difference between the two largest eigenvalues of the transition matrix.</p></div></div>
        </div>
      </div>
      <p class="caption" style="margin-top:10px">Click or press Space to flip.</p>
    </div>`;

  const codeLesson = `
    <div class="prose">
      <p>This block renders differently from maths. The explanation stays in the serif, the code takes a monospace face, and the output sits under the editor rather than beside it, because a narrow screen cannot hold two columns.</p>
    </div>
    <div class="code block">
      <div class="code__bar"><span>python</span><span style="margin-inline-start:auto">network.py</span></div>
      <pre><code><span class="c"># Second largest eigenvalue of a d-regular graph</span>
<span class="k">import</span> numpy <span class="k">as</span> np

<span class="k">def</span> spectral_gap(A):
    vals = np.linalg.eigvalsh(A)
    vals = np.sort(vals)[::-1]
    <span class="k">return</span> vals[0] - vals[1]

A = np.array([[0,1,1,0],[1,0,0,1],[1,0,0,1],[0,1,1,0]])
<span class="k">print</span>(spectral_gap(A))</code></pre>
      <div class="code__out"><strong>Run output</strong><br>2.0</div>
    </div>
    <div class="prose">
      <p>The gap here is 2, because the graph is disconnected: two pairs share no edge, so the walk cannot mix at all.</p>
    </div>`;

  const bioLesson = `
    <div class="prose">
      <p>Diagram-first lesson. The figure gets the full column, the text stays short, and labels sit on the drawing rather than in a legend.</p>
      <div class="card card--pad block" style="display:grid;place-items:center;min-height:220px;background:var(--bg-canvas)">
        <svg viewBox="0 0 320 180" width="320" height="180" role="img" aria-label="A membrane with two transport proteins">
          <rect x="20" y="70" width="280" height="40" rx="8" fill="none" stroke="#0B1F1C" stroke-width="2" opacity="0.35"/>
          <circle cx="90" cy="90" r="16" fill="none" stroke="#0B1F1C" stroke-width="2"/>
          <circle cx="230" cy="90" r="16" fill="none" stroke="#B24A28" stroke-width="2"/>
          <path d="M90 40 V66" stroke="#0B1F1C" stroke-width="2" stroke-linecap="round"/>
          <path d="M230 110 V136" stroke="#B24A28" stroke-width="2" stroke-linecap="round"/>
          <text x="110" y="34" font-family="Inter, sans-serif" font-size="11" fill="#4A5652">outside the cell</text>
          <text x="110" y="152" font-family="Inter, sans-serif" font-size="11" fill="#B24A28">inside the cell</text>
        </svg>
        <p class="caption" style="margin:10px 0 0">Passive transport (ink) and active transport (clay).</p>
      </div>
      <p>Labelling exercise, not a generated anatomical image — the rule from Phase 02 is that generated anatomy is never presented as fact.</p>
    </div>`;

  return STATE.lessonType === "code" ? codeLesson : STATE.lessonType === "bio" ? bioLesson : mathLesson;
}

function tutorPanel() {
  return `<aside class="tutor" aria-label="Tutor">
    <div class="tutor__head">
      <strong style="font-size:15px">Tutor</strong>
      <span class="chip">This lesson</span>
      <button class="btn btn--ghost btn--icon" style="margin-inline-start:auto" data-action="close-tutor" aria-label="Close the tutor">${icon("x", 18)}</button>
    </div>
    <p class="tutor__scope">Reading: Lesson 4, block 3 · <a href="#/lesson">Lecture 4, p 12</a></p>
    <div class="tutor__msgs">
      ${DATA.tutorSeed
        .map((m) =>
          m.role === "user"
            ? `<div class="msg msg--user">${m.text}</div>`
            : `<div class="msg msg--tutor">${m.text}
                ${m.math ? `<p class="math--block"><span class="math">${m.math}</span></p>` : ""}
                ${m.sources && m.sources.length ? `<div class="sources">${m.sources.map((s) => `<span class="source">${icon("file", 12)} ${s}</span>`).join("")}</div>` : ""}
                ${m.follow ? `<p class="caption" style="margin:10px 0 0">${m.follow}</p>` : ""}
              </div>`
        )
        .join("")}
    </div>
    <div class="tutor__composer">
      <div class="tutor__actions">
        ${["Explain more simply", "Give an example", "Show the steps", "Test me", "Challenge me", "Explain visually"]
          .map((c) => `<button class="chip chip--action" data-action="tutor-chip">${c}</button>`)
          .join("")}
      </div>
      <div class="tutor__input">
        <input class="input" placeholder="Ask about this block…" aria-label="Message the tutor">
        <button class="btn btn--ghost btn--icon" aria-label="Attach a file">${icon("upload", 18)}</button>
        <button class="btn btn--ghost btn--icon" aria-label="Speak to the tutor">${icon("mic", 18)}</button>
        <button class="btn btn--primary btn--icon" aria-label="Send">${icon("send", 16)}</button>
      </div>
      <p class="caption" style="margin:0">A question comes before an answer on graded work. <a href="#/lesson">Why</a></p>
    </div>
  </aside>`;
}

SCREENS.lesson = () =>
  shell("#/lesson", {
    wide: true,
    crumbs: `<a href="#/dashboard">Home</a><span>/</span><a href="#/lesson">${DATA.course.title}</a><span>/</span><span>Lesson 4 of 12</span>`,
    topRight: `<div class="chips" role="group" aria-label="Lesson type">
        ${["maths", "code", "bio"].map((t) => `<button class="chip chip--action ${STATE.lessonType === t ? "chip--on" : ""}" data-action="lesson-type" data-t="${t}">${t === "maths" ? "Maths" : t === "code" ? "Code" : "Biology"}</button>`).join("")}
      </div>`,
    content: `
    <div class="lesson">
      <div class="lesson__head">
        <div style="display:flex;align-items:center;gap:12px;margin-bottom:8px">
          <span class="badge">Lesson 4 of 12</span>
          <span class="caption">24 min · 6 blocks · from your lecture 4, p 12</span>
        </div>
        <h1>Eigenvalues and eigenvectors</h1>
        <div class="bar bar--thin" style="margin-top:14px"><span style="width:42%"></span></div>
      </div>
      <div class="lesson__body">
        <div>${lessonBody()}
          <div style="display:flex;gap:10px;align-items:center;margin-top:40px;padding-top:20px;border-top:1px solid var(--card-border);flex-wrap:wrap">
            <a class="btn btn--quiet" href="#/lesson">${icon("arrowLeft", 16)} Previous</a>
            <a class="btn btn--primary" href="#/lesson">Next lesson ${icon("arrowRight", 16)}</a>
            <a class="btn btn--ghost" href="#/lesson" style="margin-inline-start:auto">Mark as done</a>
          </div>
          <p class="meta" style="margin-top:14px">Anything unclear? <a href="#/lesson" data-action="open-tutor">Ask about this block</a>.</p>
        </div>
        ${STATE.tutorOpen ? tutorPanel() : `<aside class="card" style="align-self:start;position:sticky;top:88px;text-align:center">
            <p class="meta" style="margin-bottom:14px">The tutor is closed.</p>
            <button class="btn btn--quiet" data-action="open-tutor">Open the tutor</button>
          </aside>`}
      </div>
    </div>`,
  });

/* ---------------- check ---------------- */
function checkResults() {
  const q = DATA.check.questions;
  const answered = Object.keys(STATE.check.answers).length;
  const correct = q.filter((x) => String(STATE.check.answers[x.id]) === String(x.answer) || (Array.isArray(x.answer) && STATE.check.answers[x.id]?.join?.() === x.answer.join())).length;
  return shell("#/progress", {
    crumbs: `<a href="#/dashboard">Home</a><span>/</span><span>Check results</span>`,
    content: `
    <p class="overline">Check 3 · Eigenvalues and spectral gap</p>
    <h1 style="margin:10px 0 6px">${correct} of ${q.length} correct</h1>
    <p class="meta" style="margin-bottom:24px">Time taken 8 of 20 minutes · 2 of 6 skills now proven</p>

    <div class="grid">
      <section class="card col-7">
        <h2 style="font-size:19px;margin-bottom:14px">By skill</h2>
        <table>
          <thead><tr><th>Skill</th><th>Result</th><th>Evidence</th></tr></thead>
          <tbody>
            <tr><td>Eigenvalue definition</td><td>${statePill("proven")}</td><td class="caption">Q1, Q8</td></tr>
            <tr><td>Spectral gap</td><td>${statePill("proven")}</td><td class="caption">Q2, Q4</td></tr>
            <tr><td>Mixing time</td><td>${statePill("practising")}</td><td class="caption">Q3, Q5</td></tr>
            <tr><td>Disconnected graphs</td><td>${statePill("not-started")}</td><td class="caption">2 of 3 items wrong</td></tr>
          </tbody>
        </table>
        <p class="caption" style="margin-top:14px">A score is not mastery. Each row is computed from the items that tested that skill.</p>
      </section>
      <section class="card col-5">
        <h2 style="font-size:19px;margin-bottom:14px">Next step</h2>
        <p class="meta" style="margin-bottom:16px">Two skills are worth 12 minutes now: disconnected graphs and the stationary distribution.</p>
        <button class="btn btn--primary btn--block" data-action="check-retry">Review 3 skills (12 min)</button>
        <a class="btn btn--ghost btn--block" href="#/progress" style="margin-top:8px">Open the record</a>
        <hr class="divider">
        <p class="caption" style="margin:0">Your answers are saved. You can review every item with its explanation.</p>
      </section>
    </div>`,
  });
}

SCREENS.check = () => {
  if (STATE.check.submitted) return checkResults();
  const qs = DATA.check.questions;
  const cur = qs.find((q) => q.id === STATE.check.current);
  const a = STATE.check.answers;
  return `<div class="check">
    <header class="check__bar">
      <button class="btn btn--ghost btn--sm" data-action="check-exit">${icon("x", 16)} Exit</button>
      <span style="font-weight:600;font-size:14px">${DATA.check.title}</span>
      <span class="caption">Question ${cur.id} of ${qs.length}</span>
      <div style="margin-inline-start:auto;display:flex;gap:10px;align-items:center">
        <button class="btn btn--ghost btn--sm" data-action="check-flag">${icon("flag", 16)} ${STATE.check.flagged.includes(cur.id) ? "Flagged" : "Flag"}</button>
        <span class="check__timer num">${icon("clock", 14)} 12:40</span>
      </div>
    </header>

    <div class="check__body">
      <main id="main">
        <p class="caption" style="margin-bottom:10px">${cur.type === "multi" ? "Select all that apply" : cur.type === "numeric" ? "Enter a number" : cur.type === "truefalse" ? "True or false" : "Choose one"}</p>
        <h1 style="font-size:22px;line-height:1.4;margin-bottom:24px;max-width:34ch">${cur.stem}</h1>
        ${
          cur.type === "numeric"
            ? `<div class="field" style="max-width:240px"><label for="num">Your answer</label><input class="input" id="num" inputmode="decimal" placeholder="0" value="${a[cur.id] ?? ""}" data-action="check-type" data-q="${cur.id}"></div>`
            : `<div style="display:grid;gap:10px;max-width:560px">
                ${cur.options
                  .map((o, i) => {
                    const sel = cur.type === "multi" ? (a[cur.id] || []).includes(i) : a[cur.id] === i;
                    return `<button class="answer ${sel ? "ok" : ""}" data-action="check-answer" data-q="${cur.id}" data-i="${i}" aria-pressed="${sel}">
                      <span class="key">${"ABCD"[i]}</span><span>${o}</span>
                    </button>`;
                  })
                  .join("")}
              </div>`
        }
        <p class="caption" style="margin-top:20px">${icon("shield", 12)} Answers save automatically. You can leave and resume.</p>
      </main>

      <aside class="navigator card card--pad" aria-label="Question navigator">
        <div style="display:flex;justify-content:space-between"><strong style="font-size:14px">Questions</strong><span class="caption">${Object.keys(a).length} answered</span></div>
        <div class="navigator__grid">
          ${qs
            .map((q) => {
              const st = a[q.id] !== undefined ? "answered" : "unanswered";
              return `<button class="qbtn" data-state="${q.id === STATE.check.current ? "current" : st}" data-flagged="${STATE.check.flagged.includes(q.id)}" data-action="check-go" data-q="${q.id}" aria-label="Question ${q.id}${a[q.id] !== undefined ? ", answered" : ""}${STATE.check.flagged.includes(q.id) ? ", flagged" : ""}">${q.id}</button>`;
            })
            .join("")}
        </div>
        <div style="display:grid;gap:6px" class="caption">
          <span>${STATE.check.flagged.length} flagged</span>
          <span>${qs.length - Object.keys(a).length} unanswered</span>
        </div>
      </aside>
    </div>

    <div class="check__foot">
      <button class="btn btn--quiet" data-action="check-prev">${icon("arrowLeft", 16)} Previous</button>
      <div class="right">
        <button class="btn btn--ghost" data-action="check-submit">Review and submit</button>
        <button class="btn btn--primary" data-action="check-next">Save and next ${icon("arrowRight", 16)}</button>
      </div>
    </div>
  </div>`;
};

/* ---------------- lab ---------------- */
SCREENS.lab = () => {
  const p = STATE.lab;
  const n = p.n ?? DATA.lab.params[0].value;
  const k = p.k ?? DATA.lab.params[1].value;
  const rew = p.p ?? DATA.lab.params[2].value;
  const gap = Math.max(0.02, (k - 1) / k * (1 - rew / 100) + 0.02);
  return shell("#/lesson", {
    crumbs: `<a href="#/lesson">${DATA.course.title}</a><span>/</span><span>Lab</span>`,
    content: `
    <div class="page-head">
      <div><p class="overline">Lab · topic 5</p><h1 style="margin-top:6px">${DATA.lab.title}</h1></div>
      <div class="actions"><a class="btn btn--quiet btn--sm" href="#/lesson">${icon("arrowLeft", 16)} Back to lesson</a></div>
    </div>
    <div class="lab">
      <div>
        <div class="lab__stage">
          <div class="lab__canvas">
            <svg viewBox="0 0 400 300" style="position:absolute;inset:0;width:100%;height:100%" role="img" aria-label="A ring of ${n} nodes, ${k} neighbours each, ${rew} percent rewired. Spectral gap ${gap.toFixed(2)}.">
              ${Array.from({ length: n })
                .map((_, i) => {
                  const ang = (i / n) * Math.PI * 2;
                  const x = 200 + Math.cos(ang) * 110;
                  const y = 150 + Math.sin(ang) * 110;
                  return `<circle cx="${x.toFixed(1)}" cy="${y.toFixed(1)}" r="4.5" fill="var(--fg-default)" opacity="0.8"/>`;
                })
                .join("")}
              ${Array.from({ length: n })
                .map((_, i) => {
                  const ang = (i / n) * Math.PI * 2;
                  const x1 = 200 + Math.cos(ang) * 110, y1 = 150 + Math.sin(ang) * 110;
                  const b = (i + 1) % n;
                  const ang2 = (b / n) * Math.PI * 2;
                  const x2 = 200 + Math.cos(ang2) * 110, y2 = 150 + Math.sin(ang2) * 110;
                  return `<line x1="${x1.toFixed(1)}" y1="${y1.toFixed(1)}" x2="${x2.toFixed(1)}" y2="${y2.toFixed(1)}" stroke="var(--fg-default)" stroke-width="1" opacity="0.22"/>`;
                })
                .join("")}
              <line x1="200" y1="150" x2="${(200 + Math.cos(rew / 12)).toFixed(0)}" y2="${(150 + Math.sin(rew / 12)).toFixed(0)}" stroke="#B24A28" stroke-width="2" stroke-linecap="round"/>
            </svg>
          </div>
          <div class="lab__controls">
            <button class="btn btn--quiet btn--sm" aria-label="Play">${icon("play", 16)}</button>
            <button class="btn btn--quiet btn--sm" aria-label="Reset" data-action="lab-reset">${icon("reset", 16)}</button>
            <span class="caption">Step</span>
            <select class="input" style="width:auto;height:32px;font-size:13px" aria-label="Speed"><option>1×</option><option>0.5×</option><option>2×</option></select>
          </div>
        </div>
        <div class="card" style="margin-top:16px">
          <h2 style="font-size:17px;margin-bottom:8px">Your task</h2>
          <p class="meta" style="margin-bottom:14px">${DATA.lab.task}</p>
          <div class="chips"><button class="chip chip--action" data-action="open-tutor">${icon("sparkle", 14)} Explain what I am seeing</button></div>
        </div>
      </div>

      <aside>
        <div class="card">
          <h2 style="font-size:17px;margin-bottom:14px">Parameters</h2>
          ${[
            ["n", "Nodes", 6, 40, n, ""],
            ["k", "Neighbours", 2, 8, k, ""],
            ["p", "Rewiring", 0, 100, rew, "%"],
          ]
            .map(
              ([id, label, min, max, val, unit]) => `<div style="margin-bottom:18px">
              <div style="display:flex;justify-content:space-between;margin-bottom:8px"><label class="caption" for="p-${id}">${label}</label><span class="caption num"><strong>${val}</strong>${unit}</span></div>
              <input class="slider" id="p-${id}" type="range" min="${min}" max="${max}" value="${val}" data-action="lab-param" data-p="${id}">
            </div>`
            )
            .join("")}
          <hr class="divider">
          <h3 style="font-size:14px;margin-bottom:10px">Readouts</h3>
          <div class="readout"><span>Spectral gap</span><b>${gap.toFixed(2)}</b></div>
          <div class="readout"><span>Est. mixing time</span><b>${Math.round(Math.log(0.01) / Math.log(1 - gap))} steps</b></div>
          <div class="readout"><span>Edges</span><b>${(n * k) / 2}</b></div>
        </div>
        <p class="caption" style="margin-top:12px">Every parameter also has a slider and a number. Dragging is never the only way to set a value.</p>
      </aside>
    </div>`,
  });
};

/* ---------------- progress ---------------- */
SCREENS.progress = () =>
  shell("#/progress", {
    crumbs: `<a href="#/dashboard">Home</a><span>/</span><span>Progress</span>`,
    content: `
    <div class="page-head">
      <div><h1>Progress</h1><p class="meta" style="margin:6px 0 0">What you have proved, and what is next.</p></div>
      <div class="actions"><a class="btn btn--quiet btn--sm" href="#/progress">${icon("download", 16)} Export record</a></div>
    </div>

    <div class="grid">
      <div class="card col-4"><div class="stat">
        <span class="stat__label">Readiness for 12 Jan</span>
        <span class="stat__value">68 %</span>
        <div class="bar" style="margin:6px 0"><span style="width:68%"></span></div>
        <span class="caption">Based on ${DATA.goal.readinessBasis}. An estimate, not a promise.</span>
      </div></div>
      <div class="card col-4"><div class="stat">
        <span class="stat__label">Skills proven</span>
        <span class="stat__value">${DATA.progress.proven} <span style="font-size:16px;color:var(--fg-muted);font-weight:400">of ${DATA.progress.total}</span></span>
        <span class="caption">Each one has a date and the items that produced it.</span>
      </div></div>
      <div class="card col-4"><div class="stat">
        <span class="stat__label">Time to the goal</span>
        <span class="stat__value">${DATA.goal.daysLeft} <span style="font-size:16px;color:var(--fg-muted);font-weight:400">days</span></span>
        <span class="caption">${DATA.goal.sessionsLeft} sessions left. You are 2 sessions behind.</span>
      </div></div>

      <section class="card col-8">
        <div class="card__head"><h2 style="font-size:19px">Mastery by topic</h2><span class="meta">${DATA.course.title}</span></div>
        <table>
          <thead><tr><th>Topic</th><th>State</th><th>Evidence</th><th class="num">Review</th></tr></thead>
          <tbody>
            ${DATA.progress.topics
              .map(
                (t) => `<tr><td>${t.name}</td><td>${statePill(t.state)}</td><td class="caption">${t.evidence}</td><td class="num caption">${t.review}</td></tr>`
              )
              .join("")}
          </tbody>
        </table>
      </section>

      <section class="card col-4">
        <div class="card__head"><h3>Knowledge gaps</h3></div>
        <div class="rows">
          <div class="row-item" style="align-items:flex-start">
            <span class="badge badge--warning" style="margin-top:2px">Blocking</span>
            <div class="row-item__main"><strong style="font-weight:500;font-size:14px">Signals and transforms</strong><span>Blocks 3 topics · 18 min to close</span></div>
          </div>
          <div class="row-item" style="align-items:flex-start">
            <span class="badge" style="margin-top:2px">Weak</span>
            <div class="row-item__main"><strong style="font-weight:500;font-size:14px">Disconnected graphs</strong><span>2 of 3 items wrong on Tuesday</span></div>
          </div>
        </div>
        <a class="btn btn--quiet btn--sm btn--block" href="#/lesson" style="margin-top:12px">Close the gap</a>
      </section>

      <section class="card col-7">
        <div class="card__head"><h3>Checks</h3><a class="meta" href="#/progress" style="margin-inline-start:auto">Show trend</a></div>
        <table>
          <thead><tr><th>Date</th><th>Check</th><th class="num">Score</th><th class="num">Skills</th></tr></thead>
          <tbody>
            ${DATA.progress.checks.map((c) => `<tr><td class="caption">${c.date}</td><td>${c.name}</td><td class="num">${c.score}</td><td class="num">${c.proven}</td></tr>`).join("")}
          </tbody>
        </table>
        <p class="caption" style="margin-top:12px">Three checks is not a trend. A line appears after four.</p>
      </section>

      <section class="card col-5">
        <div class="card__head"><h3>Consistency</h3><span class="meta">Last 4 weeks</span></div>
        <div class="heat" aria-hidden="true">
          ${DATA.progress.activityLevels.map((l) => `<i data-l="${l}"></i>`).join("")}
        </div>
        <p class="meta" style="margin-top:14px">You studied on 9 of the last 14 days. No streak to break.</p>
      </section>
    </div>`,
  });

/* ---------------- settings ---------------- */
SCREENS.settings = () =>
  shell("#/progress", {
    crumbs: `<a href="#/dashboard">Home</a><span>/</span><span>Settings</span>`,
    content: `
    <div class="page-head"><div><h1>Settings</h1><p class="meta" style="margin:6px 0 0">Changes save as you make them.</p></div></div>
    <div class="settings-layout">
      <nav class="settings-nav" aria-label="Settings sections">
        ${["Profile", "Learning", "Language", "Accessibility", "Notifications", "Privacy", "Security", "Billing"].map((s, i) => `<a href="#/settings" ${i === 3 ? 'aria-current="true"' : ""}>${s}</a>`).join("")}
      </nav>
      <div>
        <section class="card" style="margin-bottom:16px">
          <h2 style="font-size:19px;margin-bottom:6px">Accessibility</h2>
          <p class="caption" style="margin-bottom:8px">These apply immediately, everywhere.</p>
          ${[
            ["Text size", "Currently 100 %. Larger text scales the whole interface, up to 125 %.", "select"],
            ["Reduced motion", "Removes transitions and all automatic movement.", "switch", STATE.reduce],
            ["High contrast", "Stronger borders and darker muted text. Does not invert colours.", "switch", false],
            ["Underline links", "Always underline links inside body text.", "switch", false],
            ["Captions", "Show captions on any video or spoken answer.", "switch", true],
            ["Keyboard shortcuts", "⌘K search, G then D for home.", "switch", true],
          ]
            .map(
              ([t, d, kind, on]) => `<div class="setting-row"><div><strong>${t}</strong><span>${d}</span></div>
              ${kind === "switch" ? `<button class="switch" role="switch" aria-checked="${on}" aria-label="${t}" data-action="toggle"></button>` : `<select class="input" style="width:auto" aria-label="${t}"><option>100 %</option><option>112 %</option><option>125 %</option></select>`}
            </div>`
            )
            .join("")}
        </section>
        <section class="card">
          <h2 style="font-size:19px;margin-bottom:6px">Learning</h2>
          <p class="caption" style="margin-bottom:8px">Skipped onboarding answers live here, marked as not set.</p>
          ${[
            ["Goal", "Pass Networks and Systems (MSc)"],
            ["Exam date", "12 January 2027"],
            ["Daily time", "20 minutes"],
            ["Explanation level", "Standard · Mathematics"],
            ["Starting level", "Not set"],
          ]
            .map(
              ([t, v]) => `<div class="setting-row"><div><strong>${t}</strong><span>${v}</span></div><a class="btn btn--ghost btn--sm" href="#/settings">Change</a></div>`
            )
            .join("")}
        </section>
      </div>
    </div>`,
  });

/* ---------------- billing ---------------- */
SCREENS.billing = () =>
  shell("#/progress", {
    crumbs: `<a href="#/dashboard">Home</a><span>/</span><span>Settings</span><span>/</span><span>Billing</span>`,
    content: `
    <div class="page-head"><div><h1>Billing</h1><p class="meta" style="margin:6px 0 0">Plus · renews 14 January 2027</p></div>
      <div class="actions"><a class="btn btn--quiet btn--sm" href="#/billing">Change plan</a></div></div>
    <div class="grid">
      <section class="card col-7">
        <h2 style="font-size:19px;margin-bottom:16px">This period</h2>
        ${[
          ["Documents", 12, 30],
          ["Tutor messages", 1480, 2000],
          ["Checks", 3, 10],
        ]
          .map(
            ([label, used, limit]) => `<div style="margin-bottom:18px">
            <div style="display:flex;justify-content:space-between;margin-bottom:6px"><span style="font-size:14px">${label}</span><span class="caption num">${used} of ${limit}</span></div>
            <div class="bar"><span style="width:${Math.round((used / limit) * 100)}%"></span></div>
          </div>`
          )
          .join("")}
        <p class="caption" style="margin:0">Limits reset on 14 January. At 80 % we tell you once, inside the feature, never in a modal.</p>
      </section>
      <section class="card col-5">
        <h2 style="font-size:19px;margin-bottom:16px">Payment</h2>
        <dl class="kv" style="grid-template-columns:1fr auto;gap:10px">
          <dt>Plan</dt><dd>Plus, monthly</dd>
          <dt>Price</dt><dd class="num">₹499</dd>
          <dt>Next charge</dt><dd>14 Jan 2027</dd>
          <dt>Method</dt><dd>Visa ···· 4242</dd>
        </dl>
        <a class="btn btn--quiet btn--block btn--sm" href="#/billing" style="margin-top:16px">Update payment method</a>
        <hr class="divider">
        <a class="btn btn--ghost btn--block btn--sm" href="#/billing">Cancel plan</a>
        <p class="caption" style="margin:8px 0 0;text-align:center">Two clicks. No questions you cannot skip.</p>
      </section>
      <section class="card col-12">
        <div class="card__head"><h3>Invoices</h3></div>
        <table>
          <thead><tr><th>Date</th><th>Amount</th><th>Status</th><th></th></tr></thead>
          <tbody>
            <tr><td class="caption">14 Dec 2026</td><td class="num">₹499</td><td><span class="badge badge--success">Paid</span></td><td style="text-align:end"><a class="btn btn--ghost btn--sm" href="#/billing">PDF</a></td></tr>
            <tr><td class="caption">14 Nov 2026</td><td class="num">₹499</td><td><span class="badge badge--success">Paid</span></td><td style="text-align:end"><a class="btn btn--ghost btn--sm" href="#/billing">PDF</a></td></tr>
          </tbody>
        </table>
      </section>
    </div>`,
  });

/* ---------------- admin ---------------- */
SCREENS.admin = () => `
  <div class="shell">
    <aside class="side" style="background:var(--bg-surface)">
      <div class="side__logo" style="gap:8px">
        <img src="../../brand/assets/logo/tovyo-symbol.svg" alt="" width="28" height="28">
        <span class="badge badge--accent">Admin</span>
      </div>
      <nav class="nav" aria-label="Admin">
        ${[["Today", "home", true], ["Users", "user"], ["Content", "file"], ["Courses", "book"], ["Usage", "chart"], ["Billing", "card"], ["Audit", "shield"]]
          .map(([l, ic, cur]) => `<a href="#/admin" ${cur ? 'aria-current="page"' : ""}>${icon(ic)}<span>${l}</span></a>`)
          .join("")}
      </nav>
      <div class="side__foot"><a class="btn btn--quiet btn--sm" href="#/dashboard">${icon("arrowLeft", 16)}<span>Learner view</span></a></div>
    </aside>
    <div class="main">
      <header class="top">
        <nav class="crumbs"><span>Admin</span><span>/</span><span>Today</span></nav>
        <div class="top__spacer"></div>
        <span class="caption">Data as of 14:03</span>
        <button class="btn btn--ghost btn--icon" data-action="toggle-theme" aria-label="Switch theme">${icon("moon", 18)}</button>
      </header>
      <main id="main" class="content">
        <div class="page-head"><div><h1>Today</h1><p class="meta" style="margin:6px 0 0">Platform health. Every number is a fact with a timestamp.</p></div></div>
        <div class="grid">
          ${[
            ["Error rate", "0.4 %", "within budget"],
            ["Queue depth", "12", "oldest job 41 s"],
            ["Model p95", "1.9 s", "tutor first token"],
            ["Spend today", "₹1,842", "68 % of daily budget"],
          ]
            .map(
              ([l, v, c]) => `<div class="card col-3"><div class="stat"><span class="stat__label">${l}</span><span class="stat__value">${v}</span><span class="caption">${c}</span></div></div>`
            )
            .join("")}
          <section class="card col-12">
            <div class="card__head"><h3>Recent admin actions</h3><a class="meta" href="#/admin" style="margin-inline-start:auto">Full audit</a></div>
            <table>
              <thead><tr><th>Time</th><th>Actor</th><th>Action</th><th>Target</th></tr></thead>
              <tbody>
                ${[
                  ["14:02", "s.okafor", "Disabled item", "networks-q-118"],
                  ["13:47", "s.okafor", "Regenerated course", "cs-2210"],
                  ["11:20", "system", "Budget alert", "daily spend 68 %"],
                ]
                  .map((r) => `<tr>${r.map((c, i) => `<td class="${i === 0 ? "caption num" : ""}">${c}</td>`).join("")}</tr>`)
                  .join("")}
              </tbody>
            </table>
            <p class="caption" style="margin-top:12px">Append-only. No learner personal data appears in list views.</p>
          </section>
        </div>
      </main>
    </div>
  </div>`;

/* ---------------- screen actions ---------------- */
SCREEN_ACTIONS["lesson-type"] = (el) => { STATE.lessonType = el.dataset.t; render(); };
SCREEN_ACTIONS["tutor-chip"] = (el) => { el.classList.toggle("chip--on"); };
SCREEN_ACTIONS["check-answer"] = (el) => {
  const q = Number(el.dataset.q), i = Number(el.dataset.i);
  const qd = DATA.check.questions.find((x) => x.id === q);
  if (qd.type === "multi") {
    const cur = STATE.check.answers[q] || [];
    STATE.check.answers[q] = cur.includes(i) ? cur.filter((x) => x !== i) : [...cur, i];
  } else STATE.check.answers[q] = i;
  render();
};
SCREEN_ACTIONS["check-go"] = (el) => { STATE.check.current = Number(el.dataset.q); render(); };
SCREEN_ACTIONS["check-next"] = () => {
  const ids = DATA.check.questions.map((q) => q.id);
  const i = ids.indexOf(STATE.check.current);
  STATE.check.current = ids[Math.min(i + 1, ids.length - 1)];
  render();
};
SCREEN_ACTIONS["check-prev"] = () => {
  const ids = DATA.check.questions.map((q) => q.id);
  const i = ids.indexOf(STATE.check.current);
  STATE.check.current = ids[Math.max(i - 1, 0)];
  render();
};
SCREEN_ACTIONS["check-flag"] = () => {
  const c = STATE.check.current;
  STATE.check.flagged = STATE.check.flagged.includes(c) ? STATE.check.flagged.filter((x) => x !== c) : [...STATE.check.flagged, c];
  render();
};
SCREEN_ACTIONS["check-submit"] = () => { STATE.check.submitted = true; render(); };
SCREEN_ACTIONS["check-retry"] = () => { STATE.check = { answers: {}, current: 1, flagged: [], submitted: false }; location.hash = "#/check"; render(); };
SCREEN_ACTIONS["check-exit"] = () => { location.hash = "#/dashboard"; };
SCREEN_ACTIONS["lab-param"] = (el) => { STATE.lab[el.dataset.p] = Number(el.value); render(); };
SCREEN_ACTIONS["lab-reset"] = () => { STATE.lab = {}; render(); };

window.SCREENS = SCREENS;
window.SCREEN_ACTIONS = SCREEN_ACTIONS;
