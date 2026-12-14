/* TOVYO prototype — core: icons, theme, shell, router, public screens. */

const ICON = {
  home: '<path d="M3 10.5 12 3l9 7.5"/><path d="M5.5 9.5V21h13V9.5"/>',
  compass: '<circle cx="12" cy="12" r="9"/><path d="M15.5 8.5 13 13l-4.5 2.5L11 11z"/>',
  book: '<path d="M4 5.5A2 2 0 0 1 6 3.5h13v17H6a2 2 0 0 0-2 2z"/><path d="M4 5.5v15"/><path d="M9 8h6"/>',
  chart: '<path d="M4 20V4"/><path d="M4 20h16"/><path d="M8 16v-4M12 16V8M16 16v-6"/>',
  search: '<circle cx="11" cy="11" r="6.5"/><path d="m16 16 4.5 4.5"/>',
  plus: '<path d="M12 5v14M5 12h14"/>',
  arrowRight: '<path d="M4 12h15"/><path d="m13 6 6 6-6 6"/>',
  arrowLeft: '<path d="M20 12H5"/><path d="m11 6-6 6 6 6"/>',
  check: '<path d="m4.5 12.5 5 5 10-11"/>',
  x: '<path d="M6 6l12 12M18 6 6 18"/>',
  clock: '<circle cx="12" cy="12" r="8.5"/><path d="M12 7.5V12l3 2"/>',
  calendar: '<rect x="3.5" y="5" width="17" height="15.5" rx="2.5"/><path d="M3.5 10h17M8 3.5V6M16 3.5V6"/>',
  settings: '<circle cx="12" cy="12" r="3"/><path d="M12 3.5v2M12 18.5v2M4.9 7.5l1.7 1M17.4 15.5l1.7 1M4.9 16.5l1.7-1M17.4 8.5l1.7-1"/>',
  user: '<circle cx="12" cy="8.5" r="4"/><path d="M4.5 20.5a7.5 7.5 0 0 1 15 0"/>',
  card: '<rect x="3" y="5.5" width="18" height="13" rx="2.5"/><path d="M3 10h18"/>',
  mic: '<rect x="9" y="3" width="6" height="11" rx="3"/><path d="M6 11a6 6 0 0 0 12 0M12 17v3"/>',
  send: '<path d="M4.5 12 20 4.5 15 20l-3.5-6z"/>',
  sparkle: '<path d="M12 4.5l1.7 4.3 4.3 1.7-4.3 1.7L12 16.5l-1.7-4.3L6 10.5l4.3-1.7z"/><path d="M18.5 16.5l.8 2 2 .8-2 .8-.8 2-.8-2-2-.8 2-.8z"/>',
  play: '<path d="M8 5.5 19 12 8 18.5z"/>',
  pause: '<path d="M9 5.5v13M15 5.5v13"/>',
  reset: '<path d="M4 12a8 8 0 1 0 3-6.2"/><path d="M4 4v5h5"/>',
  filter: '<path d="M4 6h16l-6 7v6l-4-2v-4z"/>',
  lock: '<rect x="5" y="10.5" width="14" height="10" rx="2.5"/><path d="M8.5 10.5V8a3.5 3.5 0 0 1 7 0v2.5"/>',
  menu: '<path d="M4 7h16M4 12h16M4 17h16"/>',
  sun: '<circle cx="12" cy="12" r="4"/><path d="M12 2.5v2M12 19.5v2M2.5 12h2M19.5 12h2M5.2 5.2l1.4 1.4M17.4 17.4l1.4 1.4M5.2 18.8l1.4-1.4M17.4 6.6l1.4-1.4"/>',
  moon: '<path d="M20 14.5A8.5 8.5 0 1 1 9.5 4a7 7 0 0 0 10.5 10.5z"/>',
  flag: '<path d="M6 21V4"/><path d="M6 4h10l-1.5 4L16 12H6"/>',
  message: '<path d="M4 6.5A2.5 2.5 0 0 1 6.5 4h11A2.5 2.5 0 0 1 20 6.5v7a2.5 2.5 0 0 1-2.5 2.5H10l-4 3.5v-3.5H6.5A2.5 2.5 0 0 1 4 13.5z"/>',
  download: '<path d="M12 4v11"/><path d="m7.5 11 4.5 4.5L16.5 11"/><path d="M4.5 20h15"/>',
  upload: '<path d="M12 16V5"/><path d="m7.5 9 4.5-4.5L16.5 9"/><path d="M4.5 20h15"/>',
  file: '<path d="M6 3.5h7l5 5v12H6z"/><path d="M13 3.5v5h5"/>',
  shield: '<path d="M12 3.5 19 6v6c0 4-3 7-7 8.5C8 19 5 16 5 12V6z"/>',
  list: '<path d="M8 7h12M8 12h12M8 17h12"/><circle cx="4.5" cy="7" r="1"/><circle cx="4.5" cy="12" r="1"/><circle cx="4.5" cy="17" r="1"/>',
  external: '<path d="M14 4.5h5.5V10"/><path d="M19 5 10.5 13.5"/><path d="M18 14v4.5a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h4"/>',
  more: '<circle cx="6" cy="12" r="1.2"/><circle cx="12" cy="12" r="1.2"/><circle cx="18" cy="12" r="1.2"/>',
  trash: '<path d="M4.5 7h15"/><path d="M9 7V4.5h6V7"/><path d="M6.5 7l1 13h9l1-13"/>',
  volume: '<path d="M5 9.5h3l4-3.5v12l-4-3.5H5z"/><path d="M16 9a4 4 0 0 1 0 6"/>',
  camera: '<rect x="3" y="7" width="18" height="13" rx="2.5"/><circle cx="12" cy="13.5" r="3.5"/><path d="M8.5 7 10 4.5h4L15.5 7"/>',
  brainless: '<path d="M12 20c4.5 0 7-2.5 7-6 0-2-1-3.5-2.5-4.5"/>',
};

function icon(name, size = 20) {
  const p = ICON[name] || ICON.more;
  return `<svg viewBox="0 0 24 24" width="${size}" height="${size}" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">${p}</svg>`;
}

const STATE = {
  theme: localStorage.getItem("tv-theme") || "light",
  reduce: localStorage.getItem("tv-reduce") === "1",
  tutorOpen: true,
  lessonType: "maths",
  flashcard: false,
  tryChoice: null,
  audience: 0,
  check: { answers: {}, current: 1, flagged: [], submitted: false },
  lab: {},
  planOpen: false,
};

function applyTheme() {
  const t = STATE.theme;
  const dark = t === "dark" || (t === "system" && matchMedia("(prefers-color-scheme: dark)").matches);
  document.documentElement.className = dark ? "theme-dark" : "theme-light";
  document.documentElement.classList.toggle("reduce-motion", STATE.reduce);
  localStorage.setItem("tv-theme", t);
  localStorage.setItem("tv-reduce", STATE.reduce ? "1" : "0");
  const b = document.querySelector("[data-theme-label]");
  if (b) b.textContent = t === "dark" ? "Dark" : t === "light" ? "Light" : "System";
}

function toggleTheme() {
  STATE.theme = STATE.theme === "dark" ? "light" : "dark";
  applyTheme();
  render();
}

/* ---------------- shell ---------------- */

const NAV = [
  { href: "#/dashboard", label: "Home", icon: "home" },
  { href: "#/explore", label: "Explore", icon: "compass" },
  { href: "#/lesson", label: "Learning", icon: "book" },
  { href: "#/progress", label: "Progress", icon: "chart" },
];

function outlineHTML() {
  return DATA.lessons
    .map(
      (l) => `<a href="#/lesson" ${l.state === "now" ? 'aria-current="true"' : ""}>
        <span class="dot ${l.state === "done" ? "done" : l.state === "now" ? "now" : ""}"></span>
        <span>${l.n}. ${l.title}</span>
        ${l.state === "locked" ? `<span style="margin-inline-start:auto;opacity:.5">${icon("lock", 14)}</span>` : ""}
      </a>`
    )
    .join("");
}

function shell(active, { crumbs = "", title = "", content = "", wide = false, topRight = "" } = {}) {
  return `
  <div class="shell">
    <aside class="side">
      <a class="side__logo" href="#/dashboard" aria-label="TOVYO home">
        <img class="brand-mark" src="../../brand/assets/logo/tovyo-symbol.svg" alt="" width="32" height="32">
        <img class="brand-lockup only-light" src="../../brand/assets/logo/tovyo-logo-primary-light.svg" alt="TOVYO" width="122" height="20">
        <img class="brand-lockup only-dark" src="../../brand/assets/logo/tovyo-logo-primary-dark.svg" alt="TOVYO" width="122" height="20">
      </a>
      <nav class="nav" aria-label="Main">
        ${NAV.map(
          (n) => `<a href="${n.href}" ${active === n.href ? 'aria-current="page"' : ""}>${icon(n.icon)}<span>${n.label}</span></a>`
        ).join("")}
      </nav>
      <div class="side__course">
        <p class="overline">${DATA.course.title}</p>
        <div class="outline">${outlineHTML()}</div>
      </div>
      <div class="side__foot">
        <a class="btn btn--quiet btn--sm" href="#/explore">${icon("plus", 16)}<span>New course</span></a>
        <a href="#/settings" class="row-item" style="border:0;padding:8px;border-radius:10px" aria-label="Account settings">
          <span class="avatar" style="width:32px;height:32px;border-radius:50%;background:var(--tv-clay);color:var(--fg-on-accent);display:grid;place-items:center;font-size:12px;font-weight:600">${DATA.learner.initials}</span>
          <span class="row-item__main"><strong style="font-size:13px">${DATA.learner.name}</strong><span>${DATA.learner.plan} plan</span></span>
        </a>
      </div>
    </aside>

    <div class="main">
      <header class="top">
        <button class="btn btn--ghost btn--icon mobile-only" data-action="open-cmdk" aria-label="Search">${icon("search", 18)}</button>
        <nav class="crumbs" aria-label="Breadcrumb">${crumbs}</nav>
        <span class="mobile-only" style="font-weight:600;font-size:15px">${title || ({ "#/dashboard": "Home", "#/explore": "Explore", "#/lesson": "Learning", "#/progress": "Progress" })[active] || "TOVYO"}</span>
        <div class="top__spacer"></div>
        <button class="btn btn--quiet btn--sm" data-action="open-cmdk" style="gap:10px">
          ${icon("search", 16)}<span class="muted" style="font-weight:400">Search</span>
          <kbd class="caption" style="border:1px solid var(--card-border);border-radius:5px;padding:1px 5px">⌘K</kbd>
        </button>
        ${topRight}
        <button class="btn btn--ghost btn--icon" data-action="toggle-theme" aria-label="Switch theme">${icon(STATE.theme === "dark" ? "sun" : "moon", 18)}</button>
        <button class="btn btn--ghost btn--icon" data-action="open-tutor" aria-label="Open the tutor">${icon("message", 18)}</button>
      </header>
      <main id="main" class="content ${wide ? "content--wide" : ""}">${content}</main>
    </div>
  </div>
  ${tabbar(active)}`;
}

function tabbar(active) {
  return `<nav class="tabbar" aria-label="Main">
    ${NAV.map((n) => `<a href="${n.href}" ${active === n.href ? 'aria-current="page"' : ""}>${icon(n.icon, 22)}<span>${n.label}</span></a>`).join("")}
  </nav>`;
}

/* ---------------- public pages ---------------- */

function pubHeader() {
  return `<div class="pub__header">
    <div class="wrap" style="display:flex;align-items:center;gap:28px;width:100%">
      <a href="#/" aria-label="TOVYO home" style="flex:none">
        <img src="../../brand/assets/logo/tovyo-logo-primary-light.svg" alt="TOVYO" style="width:118px" class="only-light">
        <img src="../../brand/assets/logo/tovyo-logo-primary-dark.svg" alt="TOVYO" style="width:118px" class="only-dark">
      </a>
      <nav aria-label="Primary"><a href="#how">How it works</a><a href="#subjects">Subjects</a><a href="#pricing">Pricing</a><a href="#faq">FAQ</a></nav>
      <div class="row">
        <a class="btn btn--ghost" href="#/signin">Sign in</a>
        <a class="btn btn--primary" href="#/signin">Start free</a>
        <button class="btn btn--ghost btn--icon" data-action="toggle-theme" aria-label="Switch theme">${icon(STATE.theme === "dark" ? "sun" : "moon", 18)}</button>
      </div>
    </div>
  </div>`;
}

function pubFooter() {
  return `<footer class="pub__footer">
    <div class="wrap">
      <div class="cols">
        <div>
          <img src="../../brand/assets/logo/tovyo-logo-primary-dark.svg" alt="TOVYO" style="width:104px;margin-bottom:14px">
          <p style="color:#9aa39c;font-size:14px;max-width:28ch">One intelligence. Every subject. Every learner.</p>
        </div>
        <div><h4>Product</h4><ul><li><a href="#/dashboard">Dashboard</a></li><li><a href="#/explore">Explore</a></li><li><a href="#/lesson">Learning</a></li><li><a href="#/progress">Progress</a></li></ul></div>
        <div><h4>Learn</h4><ul><li><a href="#subjects">Subjects</a></li><li><a href="#how">Method</a></li><li><a href="#pricing">Plans</a></li></ul></div>
        <div><h4>Company</h4><ul><li><a href="#about">About</a></li><li><a href="#contact">Contact</a></li><li><a href="#careers">Careers</a></li></ul></div>
        <div><h4>Legal</h4><ul><li><a href="#privacy">Privacy</a></li><li><a href="#terms">Terms</a></li><li><a href="#ai">Responsible AI</a></li></ul></div>
      </div>
      <div class="base"><span>© 2026 TOVYO</span><span>Interface prototype · Phase 04</span>
        <span style="margin-inline-start:auto;display:flex;gap:8px;align-items:center">
          <span>Theme:</span>
          <button class="btn btn--sm" style="color:#f4f1e8;border-color:#35473e" data-action="cycle-theme"><span data-theme-label>${STATE.theme}</span></button>
        </span>
      </div>
    </div>
  </footer>`;
}

function landing() {
  const feature = (t, d) => `<div class="card card--pad"><h3 style="font-size:16px;margin-bottom:6px">${t}</h3><p class="meta" style="margin:0">${d}</p></div>`;
  return `<div class="pub">
    ${pubHeader()}
    <div class="wrap">
      <section class="hero">
        <div class="hero__pattern" aria-hidden="true"></div>
        <div>
          <p class="overline">For students, candidates and professionals</p>
          <h1>From what you know<br>to what you must prove.</h1>
          <p class="hero__lead">Bring your lecture notes, slides or syllabus. TOVYO builds a plan to your date, teaches with a tutor that cites your own pages, and keeps a record of what you can now do.</p>
          <div class="hero__actions">
            <a class="btn btn--primary btn--lg" href="#/signin">Start free</a>
            <a class="btn btn--quiet btn--lg" href="#/lesson">See a lesson</a>
          </div>
          <p class="hero__trust">No card needed · Your documents stay private · Works on a slow connection</p>
        </div>
        <div class="hero__shot">
          <div class="card" style="padding:18px">
            <div class="row-item" style="padding-top:0">
              <div class="icon-sq">${icon("calendar")}</div>
              <div class="row-item__main"><strong>Session 4 · Eigenvalues</strong><span>24 min · follows matrices, proven Tuesday</span></div>
            </div>
            <div class="bar" style="margin:14px 0 10px"><span style="width:33%"></span></div>
            <p class="caption" style="margin:0 0 14px">Lesson 4 of 12 · 33 %</p>
            <a class="btn btn--primary btn--block" href="#/lesson">Start session</a>
          </div>
          <p class="caption" style="margin-top:10px">Real screen from the prototype, not a mockup.</p>
        </div>
      </section>

      <section class="section" id="how">
        <p class="overline">How it works</p>
        <h2>Three steps, and an honest warning when the time is short.</h2>
        <p class="section__lead">No onboarding tour. The product shows you its work from the first minute.</p>
        <div class="steps">
          <div class="step"><p class="step__n">01</p><h3>Bring your material</h3><p class="meta">A PDF, slides, a syllabus or a past paper. We show you the structure we found before it becomes a source.</p></div>
          <div class="step"><p class="step__n">02</p><h3>Get a plan to your date</h3><p class="meta">Topics in prerequisite order, sessions sized to the time you actually have.</p></div>
          <div class="step"><p class="step__n">03</p><h3>Prove it</h3><p class="meta">Practice, timed checks, and a record of what you can now do — with the evidence behind it.</p></div>
        </div>
      </section>

      <section class="section" id="features">
        <p class="overline">What is inside</p>
        <h2>Six things that decide whether a study tool is real.</h2>
        <div class="features" style="margin-top:28px">
          ${feature("Grounded tutor", "Every claim cites a page of your material, or says it is general knowledge.")}
          ${feature("Socratic by default", "A question before an answer. After two genuine attempts, the full explanation.")}
          ${feature("Practice that follows you", "Two right, harder. One wrong, easier. The skill state is computed, not guessed.")}
          ${feature("Timed checks", "Real exam conditions, then explanations that name the misconception.")}
          ${feature("Labs", "Change a parameter, watch the idea move. No 3D spectacle.")}
          ${feature("A record, not a certificate", "Skills proven, with dates and evidence. We say what it is not.")}
        </div>
      </section>

      <section class="section" id="audiences">
        <p class="overline">Who it is for</p>
        <h2>One product. Four very different weeks.</h2>
        <div class="audience" style="margin-top:28px">
          <div class="audience__list" role="tablist" aria-label="Audiences">
            ${[
              ["University", "Six lectures behind, an exam in three weeks."],
              ["Exam preparation", "A fixed syllabus, past papers, and a rank to beat."],
              ["Professional certification", "Thirty minutes a day, an official doc, a fee at stake."],
              ["Independent curiosity", "No deadline. Just a subject you keep avoiding."],
            ]
              .map(
                ([t, d], i) => `<button role="tab" aria-selected="${STATE.audience === i}" data-action="audience" data-i="${i}">${t}<br><span class="caption">${d}</span></button>`
              )
              .join("")}
          </div>
          <div class="card">
            <h3 style="margin-bottom:10px">${["A week in the life: MSc, exam in 18 days", "A week in the life: competitive exam", "A week in the life: cloud certification", "A week in the life: no deadline"][STATE.audience]}</h3>
            <p class="meta" style="margin-bottom:16px">${
              [
                "Monday: upload lecture 4 and a past paper. Tuesday: 24-minute session on eigenvalues. Wednesday: a 9-minute review of what faded. Thursday: a timed check of 14 items. The plan moves when evidence moves.",
                "A fixed syllabus mapped to past-paper frequency. Each morning a 20-minute drill on the two weakest topics. Sunday: a full timed mock, then a diagnosis, not just a score.",
                "The official documentation is version-pinned. Three sessions a week at 30 minutes, a scenario check on Friday, and a readiness estimate that updates as you go.",
                "Pick a subject and a curiosity. No plan, no warnings, no streak. The dashboard offers one next thing to read and a tutor that answers without condescension.",
              ][STATE.audience]
            }</p>
            <div class="row-item" style="border:0;padding:0">
              <div class="icon-sq">${icon("check")}</div>
              <div class="row-item__main"><strong>${DATA.course.title}</strong><span>Lesson 4 of 12 · 33 % complete</span></div>
              <a class="btn btn--quiet btn--sm" href="#/dashboard">Open</a>
            </div>
          </div>
        </div>
      </section>

      <section class="section" id="preview">
        <p class="overline">Try one question</p>
        <h2>No account. One question from a real lesson.</h2>
        <div class="tryit" style="margin-top:28px">
          <div class="card">
            <p class="caption" style="margin-bottom:10px">Networks · Eigenvalues · item 3 of 14</p>
            <p style="font-size:18px;line-height:1.5;margin-bottom:18px">For a <i>d</i>-regular graph, what is the largest eigenvalue of its adjacency matrix?</p>
            <div class="stack" style="display:grid;gap:10px">
              ${["The number of components", "The degree <i>d</i>", "The diameter", "The clustering coefficient"]
                .map(
                  (o, i) => `<button class="answer ${STATE.tryChoice === i ? (i === 1 ? "ok" : "bad") : ""}" data-action="try-answer" data-i="${i}" aria-pressed="${STATE.tryChoice === i}">
                    <span class="key">${"ABCD"[i]}</span><span>${o}</span>
                    ${STATE.tryChoice === i ? `<span style="margin-inline-start:auto;color:${i === 1 ? "var(--tv-success)" : "var(--tv-danger)"}">${icon(i === 1 ? "check" : "x", 18)}</span>` : ""}
                  </button>`
                )
                .join("")}
            </div>
          </div>
          <div class="card" style="background:var(--bg-canvas)">
            ${
              STATE.tryChoice === null
                ? `<p class="meta">Choose an answer to see how feedback works.</p><p class="caption">Feedback names the cause, never just "incorrect".</p>`
                : STATE.tryChoice === 1
                ? `<p class="badge badge--success" style="margin-bottom:12px">Correct</p><p style="margin-bottom:12px">The all-ones vector is an eigenvector for any <i>d</i>-regular graph, with eigenvalue <i>d</i>.</p><p class="caption">Next: why the <em>second</em> eigenvalue matters. <a href="#/lesson">Open the lesson</a></p>`
                : `<p class="badge badge--warning" style="margin-bottom:12px">Not yet</p><p style="margin-bottom:12px">You may be thinking of the number of components, which shows up as repeated eigenvalues of 1 in the transition matrix.</p><p class="caption">The largest eigenvalue of <i>A</i> for a <i>d</i>-regular graph is <i>d</i>. <a href="#/lesson">See the step-by-step</a></p>`
            }
          </div>
        </div>
      </section>

      <section class="section" id="trust">
        <p class="overline">Trust</p>
        <h2>Three promises we can keep.</h2>
        <div class="features" style="margin-top:28px">
          <div class="card card--pad"><h3 style="font-size:16px;margin-bottom:8px">Your documents</h3><p class="meta">Private by default. Not used to train models. Deletable at any time, with a receipt of what was removed.</p></div>
          <div class="card card--pad"><h3 style="font-size:16px;margin-bottom:8px">Learning quality</h3><p class="meta">Citations on claims. A misconception library behind every wrong answer. Generated questions are checked by a second pass and rejected when they fail.</p></div>
          <div class="card card--pad"><h3 style="font-size:16px;margin-bottom:8px">Responsible AI</h3><p class="meta">Socratic by default. The limits are written down in plain language, including what the tutor cannot do.</p></div>
        </div>
      </section>

      <section class="section" id="pricing">
        <p class="overline">Pricing</p>
        <h2>Pay for the term you need.</h2>
        <p class="section__lead">Monthly or yearly. Cancel any time; your record stays readable.</p>
        <div class="pricing">
          <div class="card plan"><h3>Free</h3><p class="meta">To see whether the method fits.</p><p class="plan__price">₹0</p><ul><li>1 course</li><li>30 documents</li><li>40 tutor messages a month</li><li>Practice and one check per course</li></ul><a class="btn btn--quiet btn--block" href="#/signin">Start free</a></div>
          <div class="card plan plan--chosen"><p class="badge badge--accent" style="align-self:flex-start">Most chosen</p><h3>Plus</h3><p class="meta">One exam, one term, done properly.</p><p class="plan__price">₹499<span style="font-size:15px;font-weight:400;color:var(--fg-muted)"> / month</span></p><ul><li>Unlimited courses</li><li>2 000 tutor messages a month</li><li>Checks with explanations</li><li>Labs and voice</li></ul><a class="btn btn--primary btn--block" href="#/signin">Choose Plus</a></div>
          <div class="card plan"><h3>Institution</h3><p class="meta">For a department or a cohort.</p><p class="plan__price">Talk<span style="font-size:15px;font-weight:400;color:var(--fg-muted)"> to us</span></p><ul><li>Seats and reporting</li><li>SSO and data controls</li><li>Shared content library</li><li>Support with an SLA</li></ul><a class="btn btn--quiet btn--block" href="#/signin">Contact</a></div>
        </div>
      </section>

      <section class="section" id="faq">
        <p class="overline">Questions</p>
        <h2>Eight things people actually ask.</h2>
        <div style="margin-top:20px">
          ${[
            ["What if my PDF is a scan?", "We run OCR and show you the detected text and structure before it becomes a source. If the scan is too poor, we say so instead of guessing."],
            ["Can it just give me the answer?", "No, not on a graded-style question. It gives a step or a question first, then the full explanation after two genuine attempts."],
            ["Does it work offline?", "Reading a lesson you already opened works offline. The tutor needs a connection."],
            ["What happens to my uploads if I cancel?", "They stay readable for 30 days, then are deleted. You can export or delete them at any time from Settings."],
            ["How accurate is the tutor?", "It cites pages, and it labels statements that are not from your material. It can still be wrong; every answer has a report control."],
          ].map(([q, a], i) => `<details class="faq" ${i === 0 ? "open" : ""}><summary>${q}</summary><p>${a}</p></details>`).join("")}
        </div>
      </section>
    </div>
    ${pubFooter()}
  </div>`;
}

function signin() {
  return `<div class="auth">
    <div class="auth__card">
      <a href="#/" style="display:inline-block;margin-bottom:28px"><img src="../../brand/assets/logo/tovyo-logo-primary-light.svg" alt="TOVYO" style="width:120px"></a>
      <h1 style="font-size:26px;margin-bottom:6px">Sign in</h1>
      <p class="meta" style="margin-bottom:24px">Continue where your plan left off.</p>
      <form data-action="fake-signin">
        <div class="field"><label for="email">Email</label><input class="input" id="email" type="email" value="amara@example.edu" autocomplete="email"></div>
        <div class="field"><label for="pw">Password</label><input class="input" id="pw" type="password" value="••••••••••" autocomplete="current-password">
          <span class="hint"><a href="#/signin">Forgot password?</a></span></div>
        <button class="btn btn--primary btn--block btn--lg" type="submit" style="margin-top:8px">Sign in</button>
      </form>
      <div class="divider-text">or</div>
      <button class="btn btn--quiet btn--block">${icon("user", 16)} Continue with Google</button>
      <p class="meta" style="margin-top:20px">New to TOVYO? <a href="#/onboarding">Create an account</a></p>
      <p class="caption" style="margin-top:28px;padding-top:16px;border-top:1px solid var(--card-border)">Prototype note: this form does not submit anywhere. It opens the onboarding flow.</p>
    </div>
  </div>`;
}

function onboarding() {
  return `<div class="auth">
    <div class="auth__card" style="max-width:560px">
      <p class="overline">Step 2 of 6</p>
      <div class="bar bar--thin" style="margin:10px 0 28px"><span style="width:33%"></span></div>
      <h1 style="font-size:26px;margin-bottom:8px">What do you want to do?</h1>
      <p class="meta" style="margin-bottom:24px">This shapes the plan. You can change it later in Settings.</p>
      <div style="display:grid;gap:10px">
        ${[
          ["Pass an exam", "A date, a syllabus, past papers"],
          ["Understand a subject", "For a course, a job, or curiosity"],
          ["Learn a skill", "A tool, a language, a method"],
        ]
          .map(
            ([t, d], i) => `<button class="answer" style="justify-content:flex-start" ${i === 0 ? 'aria-pressed="true"' : ""} data-action="onboard"><span><strong style="display:block">${t}</strong><span class="caption">${d}</span></span></button>`
          )
          .join("")}
      </div>
      <div style="display:flex;gap:10px;margin-top:28px;align-items:center">
        <a class="btn btn--ghost" href="#/onboarding">Back</a>
        <a class="btn btn--primary" href="#/dashboard" style="margin-inline-start:auto">Continue</a>
      </div>
      <p style="margin-top:18px"><a class="btn btn--ghost btn--sm" href="#/dashboard">Skip for now</a></p>
      <p class="caption" style="margin-top:24px">Skipping is always available. The dashboard explains what you can add later.</p>
    </div>
  </div>`;
}

/* ---------------- router ---------------- */

function render() {
  const hash = location.hash || "#/";
  const app = document.getElementById("app");
  const path = hash.replace(/^#\/?/, "").split("?")[0];

  applyTheme();

  if (path === "" || path === "/") {
    app.innerHTML = landing();
  } else if (path === "signin") {
    app.innerHTML = signin();
  } else if (path === "onboarding") {
    app.innerHTML = onboarding();
  } else if (window.SCREENS && window.SCREENS[path]) {
    app.innerHTML = window.SCREENS[path]();
  } else {
    app.innerHTML = landing();
  }
  window.scrollTo({ top: 0, behavior: "instant" });
  const h1 = document.querySelector("main h1, #app h1");
  if (h1) h1.setAttribute("tabindex", "-1");
}

/* ---------------- global events ---------------- */

document.addEventListener("click", (e) => {
  const el = e.target.closest("[data-action]");
  if (!el) return;
  const a = el.dataset.action;

  if (a === "toggle-theme") { toggleTheme(); return; }
  if (a === "cycle-theme") {
    STATE.theme = STATE.theme === "light" ? "dark" : "light";
    applyTheme();
    render();
    return;
  }
  if (a === "try-answer") { STATE.tryChoice = Number(el.dataset.i); render(); return; }
  if (a === "audience") { STATE.audience = Number(el.dataset.i); render(); return; }
  if (a === "flip") { STATE.flashcard = !STATE.flashcard; render(); return; }
  if (a === "open-tutor") { STATE.tutorOpen = true; render(); return; }
  if (a === "close-tutor") { STATE.tutorOpen = false; render(); return; }
  if (a === "open-cmdk") { openCmdk(); return; }
  if (a === "toggle") {
    const on = el.getAttribute("aria-checked") === "true";
    el.setAttribute("aria-checked", String(!on));
    return;
  }
  if (a === "fake-signin") { e.preventDefault(); location.hash = "#/onboarding"; return; }
  if (a === "onboard") { location.hash = "#/dashboard"; return; }
  if (window.SCREEN_ACTIONS && SCREEN_ACTIONS[a]) { SCREEN_ACTIONS[a](el, e); return; }
});

document.addEventListener("keydown", (e) => {
  if ((e.metaKey || e.ctrlKey) && e.key.toLowerCase() === "k") { e.preventDefault(); openCmdk(); }
  if (e.key === "Escape") { const d = document.getElementById("cmdk"); if (d && d.open) d.close(); }
});

window.addEventListener("hashchange", render);
window.addEventListener("DOMContentLoaded", render);

/* ---------------- command palette ---------------- */

const CMDS = [
  ["Home", "#/dashboard", "Page"],
  ["Explore subjects", "#/explore", "Page"],
  ["Learning", "#/lesson", "Page"],
  ["Progress", "#/progress", "Page"],
  ["Settings", "#/settings", "Page"],
  ["Billing", "#/billing", "Page"],
  ["Admin", "#/admin", "Admin"],
  ["Start a 10-minute session", "#/lesson", "Action"],
  ["Ask the tutor about this page", "#/lesson", "Action"],
  ["Take the current check", "#/check", "Action"],
  ["Switch theme", "theme", "Action"],
];

function openCmdk() {
  const d = document.getElementById("cmdk");
  const input = document.getElementById("cmdkInput");
  const list = document.getElementById("cmdkList");
  const draw = (q = "") => {
    list.innerHTML = CMDS.filter((c) => c[0].toLowerCase().includes(q.toLowerCase()))
      .map(([label, href, kind], i) => `<li role="option" aria-selected="${i === 0}"><button data-href="${href}">${label}<span class="caption">${kind}</span></button></li>`)
      .join("");
  };
  draw();
  input.value = "";
  input.oninput = () => draw(input.value);
  list.onclick = (e) => {
    const b = e.target.closest("button");
    if (!b) return;
    d.close();
    if (b.dataset.href === "theme") { STATE.theme = STATE.theme === "dark" ? "light" : "dark"; render(); }
    else location.hash = b.dataset.href;
  };
  d.showModal();
  input.focus();
}
