// Sample data for the prototype. Realistic shapes, invented values.
// No personal data: the learner is a fictional account.

const DATA = {
  learner: {
    name: "Amara Nwosu",
    initials: "AN",
    plan: "Plus",
    streakNote: null, // the product has no streak counter, deliberately
    locale: "en-GB",
  },

  goal: {
    title: "Pass Networks and Systems (MSc)",
    date: "2027-01-12",
    daysLeft: 18,
    sessionsLeft: 6,
    readiness: 68,
    readinessBasis: "4 checks in the last 3 weeks",
  },

  course: {
    id: "networks",
    title: "Networks and Systems",
    subject: "Computer science",
    level: "Postgraduate",
    hours: 6,
    sessions: 14,
    progress: 33,
    lesson: 4,
    lessons: 12,
    sources: "3 documents · 214 pages",
    prerequisites: [
      { name: "Linear algebra", state: "proven" },
      { name: "Probability", state: "practising" },
      { name: "Signals and transforms", state: "not-started" },
    ],
    objectives: [
      "Compute the degree and eigenvalue distribution of a random graph.",
      "Explain why spectral gap controls mixing time.",
      "Model a queue and estimate its expected length.",
      "Decide when a network model is a good approximation.",
      "Read a paper's method section without help.",
    ],
  },

  plan: [
    { n: 4, title: "Eigenvalues and eigenvectors", when: "Today", mins: 24, state: "now" },
    { n: 5, title: "Spectral gap", when: "Tomorrow", mins: 30, state: "next" },
    { n: 6, title: "Mixing time", when: "Sat 19 Dec", mins: 20, state: "next" },
  ],

  lessons: [
    { n: 1, title: "Graphs as matrices", state: "done" },
    { n: 2, title: "Degree distribution", state: "done" },
    { n: 3, title: "Adjacency, adjacency squared", state: "done" },
    { n: 4, title: "Eigenvalues and eigenvectors", state: "now" },
    { n: 5, title: "Spectral gap", state: "next" },
    { n: 6, title: "Mixing time", state: "locked", needs: "Spectral gap" },
    { n: 7, title: "Queueing models", state: "locked", needs: "Probability" },
  ],

  reviewDue: { count: 6, minutes: 9 },

  suggestions: [
    { title: "Why the second eigenvalue matters", reason: "Because you asked about eigenvalues", mins: 8 },
    { title: "Random walks on regular graphs", reason: "Follows today's lesson", mins: 12 },
  ],

  activity: [
    { what: "Proved 3 skills in Eigenvalues", when: "Yesterday" },
    { what: "Check 2 · 14 of 18", when: "Tuesday" },
    { what: "Added lecture 4 (38 pages)", when: "Monday" },
  ],

  explore: {
    categories: [
      { name: "Mathematics", n: 142, mark: "curve" },
      { name: "Sciences", n: 96, mark: "orbit" },
      { name: "Computing", n: 78, mark: "bracket" },
      { name: "Languages", n: 64, mark: "speech" },
      { name: "Humanities", n: 51, mark: "timeline" },
      { name: "Business", n: 43, mark: "rising" },
      { name: "Arts", n: 29, mark: "frame" },
      { name: "Professional", n: 37, mark: "seal" },
    ],
    results: [
      { title: "Spectral methods for networks", subject: "Computing", level: "Advanced", hours: 6, has: "Lessons · practice · check", note: "Follows prerequisites you have proved." },
      { title: "Linear algebra, from vectors to eigenvalues", subject: "Mathematics", level: "Beginner", hours: 8, has: "Lessons · practice", note: "The usual starting point." },
      { title: "Queueing theory for systems", subject: "Computing", level: "Intermediate", hours: 4, has: "Lessons · practice · lab", note: "Uses probability throughout." },
      { title: "Probability for engineers", subject: "Mathematics", level: "Intermediate", hours: 7, has: "Lessons · practice · check", note: "Closes a prerequisite gap." },
      { title: "Reading papers in computer science", subject: "Humanities", level: "Beginner", hours: 3, has: "Lessons · sources", note: "Short, no maths." },
    ],
  },

  progress: {
    proven: 23, total: 41,
    topics: [
      { name: "Graphs as matrices", state: "proven", evidence: "Check 2 · Q3, Q4", review: "in 6 days" },
      { name: "Adjacency powers", state: "proven", evidence: "Practice · 4 items", review: "in 6 days" },
      { name: "Eigenvalues", state: "practising", evidence: "2 of 3 items", review: "today" },
      { name: "Spectral gap", state: "not-started", evidence: "—", review: "—" },
      { name: "Mixing time", state: "not-started", evidence: "—", review: "—" },
      { name: "Queueing", state: "not-started", evidence: "—", review: "—" },
    ],
    checks: [
      { date: "9 Dec", name: "Check 2 · Eigenvalues", score: "14 / 18", proven: 3 },
      { date: "2 Dec", name: "Check 1 · Matrices", score: "11 / 14", proven: 4 },
      { date: "24 Nov", name: "Diagnostic", score: "6 / 10", proven: 2 },
    ],
    activityLevels: [0,1,2,0,0,3,2,1,0,4,3,2,1,0,2,3,4,2,1,0,0,2,3,1,0,2,4,3],
  },

  check: {
    title: "Check 3 · Eigenvalues and spectral gap",
    minutes: 20,
    questions: [
      {
        id: 1, type: "mcq",
        stem: "A graph has adjacency matrix <i>A</i>. What does the largest eigenvalue of <i>A</i> tell you when the graph is <i>d</i>-regular?",
        options: ["The number of components", "The degree <i>d</i>", "The diameter", "The clustering coefficient"],
        answer: 1,
      },
      { id: 2, type: "mcq", stem: "The spectral gap is the difference between which two quantities?", options: ["The largest and smallest eigenvalue", "The two largest eigenvalues", "The largest eigenvalue and the degree", "The trace and the determinant"], answer: 1 },
      { id: 3, type: "multi", stem: "Which statements about a random walk on a connected graph are true?", options: ["It has a unique stationary distribution", "It always mixes in one step", "Its mixing time depends on the spectral gap", "It requires the graph to be a tree"], answer: [0, 2] },
      { id: 4, type: "numeric", stem: "A 4-regular graph has largest eigenvalue 4 and second largest 2. What is the spectral gap?", options: [], answer: "2" },
      { id: 5, type: "mcq", stem: "Doubling the spectral gap generally does what to the mixing time?", options: ["Doubles it", "Halves it", "Leaves it unchanged", "Squares it"], answer: 1 },
      { id: 6, type: "truefalse", stem: "A disconnected graph can have a unique stationary distribution.", options: ["True", "False"], answer: 1 },
      { id: 7, type: "mcq", stem: "Which quantity is most sensitive to a single high-degree node?", options: ["Average degree", "Median degree", "Spectral gap", "Number of edges"], answer: 2 },
      { id: 8, type: "numeric", stem: "How many eigenvalues does the adjacency matrix of a 6-node graph have?", options: [], answer: "6" },
    ],
  },

  lab: {
    title: "Spectral gap explorer",
    task: "Increase the rewiring probability. Watch the spectral gap. What happens to the mixing time?",
    params: [
      { id: "n", label: "Nodes", min: 6, max: 40, value: 16, unit: "" },
      { id: "k", label: "Neighbours", min: 2, max: 8, value: 4, unit: "" },
      { id: "p", label: "Rewiring", min: 0, max: 100, value: 10, unit: "%" },
    ],
  },

  tutorSeed: [
    { role: "tutor", text: "I can see Lesson 4, block 3 — the part about why the second eigenvalue controls mixing. What would you like to do?", sources: [] },
    { role: "user", text: "Why does the second eigenvalue control mixing?" },
    {
      role: "tutor",
      text: "Think of the walk as a vector of probabilities. Each step multiplies that vector by the transition matrix. Any part of the vector that lies along the principal eigenvector stays put; every other part shrinks by the second eigenvalue at each step. If the second eigenvalue is close to 1, the shrinking is slow, so the walk takes longer to forget where it started.",
      math: "‖Pᵗx − π‖₂ ≤ λ₂ᵗ ‖x − π‖₂",
      sources: ["Lecture 4, p 12", "Lecture 4, p 14"],
      follow: "Want the algebra behind that inequality?",
    },
  ],
};
