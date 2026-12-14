# 2. Product vision and positioning

## 2.1 Mission

**Help any person learn anything, at the level they need, and show them honestly what they now know.**

Three parts, each with a product consequence:

- *Any person* — no age gate as a design principle, one account for life. Accessibility is a launch requirement, not a later feature.
- *Anything, at the level they need* — depth is set by the learner's goal, not by a fixed curriculum. A 10-year-old and a medical student can both ask about the heart; the answer differs in model, vocabulary and evidence.
- *Show them honestly* — the product must be able to say "not enough evidence yet" and "this is outside my sources". A learning product that flatters the learner is a product that stops being used.

## 2.2 Vision (10 years)

A person signs up at 12, uses TOVYO for school science, keeps the account through university, uses it to pass a professional certification at 26, and opens it again at 45 to learn a new trade. The learner model is the through-line. TOVYO becomes the place where a person's knowledge is stored, grown and proved.

What this requires and what most competitors do not have:

| Requirement | Why it is hard | Do we need it for launch? |
|---|---|---|
| Persistent, portable learner state | Needs a real model of knowledge, not a chat history | **Yes** — this is the product |
| Correctness that survives scrutiny | Needs grounding, citation and refusal behaviour | **Yes** |
| Low cost per learner | Needs model routing, caching and quotas | **Yes** |
| Multi-subject depth | Needs a large curated reference layer | Partly — launch subject set only |
| Simulation and lab work | Needs validated engines and artists | No (V3) |
| Institutional trust and procurement | Needs compliance, SLAs, references | No (V2) |

## 2.3 Product philosophy

Seven rules. They are written to be usable in an argument about scope.

1. **Teach, do not tell.** The default response to "what is the answer" is a question or a smaller step. Answers are available — after the learner has tried.
2. **Evidence over encouragement.** "You are doing great" is banned as a progress claim. Progress statements must point at a test the learner completed.
3. **Say what you do not know.** Every factual claim drawn from a document is cited to that document. Claims from the model's general knowledge are marked as such. When evidence is thin, the UI says so.
4. **The learner owns the material.** Uploads are private by default, never used to train models, and deletable in one action.
5. **One thing at a time.** The learner sees the next useful action, not a dashboard of twelve metrics.
6. **Respect the learner's time.** A session should end with something learned, not with more content to consume.
7. **Honest limits.** Usage limits are shown before they are hit, with the cost reason stated.

## 2.4 Brand personality

| Trait | What it looks like in product and copy |
|---|---|
| Calm | Quiet surfaces, no confetti except at a real milestone, no red badges for streaks |
| Direct | Short sentences. "This topic is weak. Do 8 questions." Not "Let's crush it!" |
| Rigorous | Numbers, dates and citations. "Last tested 9 days ago." |
| Warm, not childish | Encouraging but never infantile. One visual language for all ages |
| Confident about method, humble about facts | "Here is how we will teach this" vs "this source says…" |
| Non-judgemental | No shaming for gaps. A gap is information |

Anti-personality: it is not a mascot product, not a hustle product, not an exam-fear product. We do not sell anxiety.

## 2.5 Value proposition

**Functional:** Your own material becomes a course with a plan, a tutor, practice and a report.

**Emotional:** You stop guessing whether you are ready.

**Economic:** One subscription replaces a $30–60/hour tutor for the practice-heavy part of learning **[ASSUMPTION: tutors are used mainly for explanation and practice; verification of actual tutor rates per market is a Phase 02 research task]**.

**Social:** Progress you can show — to a parent, a manager, or yourself — as evidence, not as a certificate of attendance.

## 2.6 Core customer promise

> **In your first session, you will learn something you did not know, and see exactly where you stand.**

This promise is testable. Activation metric = a learner completes one taught lesson and one diagnostic check inside the first session (see [14-kpis-risks-decisions.md](14-kpis-risks-decisions.md)).

We deliberately do not promise a grade, a pass, or a job. Those promises cannot be kept honestly across subjects and countries.

## 2.7 Market positioning

Positioning map — two axes that matter to buyers:

- **X axis: adapts to the learner** (fixed sequence → adapts to this learner's gaps)
- **Y axis: teaches** (organises material → actively teaches, diagnoses and tests)

| | Organises material only | Teaches and diagnoses |
|---|---|---|
| **Fixed sequence** | Coursera, Udemy, Khan Academy content | Khanmigo (within Khan's own content) |
| **Adapts to the learner** | Quizlet, NotebookLM/Gemini Notebook, StudyFetch | **TOVYO (target position)** |

TOVYO's claim is the top-right quadrant: adaptive **and** teaching, over the learner's own material, with a persistent model.

The honest risk: the top-right quadrant is where OpenAI, Google and Anthropic could move with one product decision. Section 2.9 explains why we can still win there.

## 2.8 Competitive advantages, ranked by durability

| Advantage | Durability | Comment |
|---|---|---|
| Learner model with decay and cross-course memory | **High** | Accumulates with use. Hard to copy because it needs data over time |
| Subject-specific diagnostic item banks and rubrics | Medium-high | Expensive to build, defensible per market |
| Exam intelligence tied to specific papers and syllabuses | Medium-high | Local knowledge, slow for a global player to enter per country |
| Teaching quality tuned for Socratic behaviour | Medium | Copyable, but requires product discipline most competitors lack |
| Cost per learner (routing, caching, quotas) | Medium | Becomes an advantage at scale, matters for margin from day one |
| Content library | Low | We are not building one |
| Model quality | None | We rent it. Never claim it as ours |

The honest conclusion: the moat is the learner model plus local exam knowledge. If we do not build those two, TOVYO is a wrapper, and wrappers get absorbed.

## 2.9 Why a learner picks TOVYO over a general chatbot

Six concrete differences, each a feature a chatbot does not have by default:

1. **It knows your material.** Answers cite the page of your textbook or your lecture slide.
2. **It knows your gaps.** A chatbot starts cold every time. TOVYO opens with "3 topics are weak, 1 is rusty since 12 days".
3. **It plans to a date.** "You have 34 days and 11 hours a week. Here is the plan. It is 6 hours short — cut two topics or add 45 minutes a day."
4. **It tests you.** A chatbot answers. TOVYO asks, marks, and updates a state.
5. **It keeps you honest.** It reports "not enough evidence" rather than guessing that you are ready.
6. **It will not do your homework.** For learners who want to actually learn — and for parents and teachers who care about that — this is a reason to choose us.

What a chatbot has that we must match: raw breadth, speed, and the fact that it is already in the learner's daily habit. A multimodal assistant is a hard habit to break. That is why the wedge must be a job the chatbot does badly, and why we must not ask learners to abandon their chatbot — we ask them to bring their material to a place built for it.

## 2.10 Why a learner stays instead of using five apps

Switching cost is not data lock-in. It is **accumulated evidence**.

- Notes live in one app, cards in another, plans in a third, and none of them know the learner.
- Every week TOVYO's model gets better at teaching that specific learner. Leaving means starting the diagnosis again.
- Revision timing is generated from the learner's own history. A flashcard app cannot do spaced repetition on a topic the learner never made a card for.
- One subscription replaces three or four: tutor, flashcard app, exam practice, planner.

## 2.11 What TOVYO is not — and why each boundary exists

| Boundary | Reason |
|---|---|
| Not an LMS | Institutions bring procurement cycles, accessibility audits, SSO and SLAs. That is a V2 business with a different sales motion |
| Not a course marketplace | Marketplaces fight on catalogue and price. We fight on adaptation. A marketplace also creates a content licensing and revenue-share burden |
| Not a homework solver | The fastest way to get banned from universities and classrooms, and to lose the trust of the parents who pay |
| Not a search engine or web clipper | Being right matters more than being broad. Web-scale answers invite hallucination and copyright problems |
| Not a social network | Social loops add moderation cost and age-verification burden, and do not improve learning |
| Not a 3D lab at launch | Highest cost, lowest retention impact, weakest tie to the paid job |
| Not a certificate authority | We can show evidence of learning. We cannot legally or ethically certify competence |

## 2.12 The differences from each adjacent category

**Traditional LMS (Canvas, Moodle, Google Classroom).** They manage a course for a class. They assume a teacher, an institution and a fixed calendar. TOVYO assumes one learner, their own goal and their own material. An LMS records what was assigned. TOVYO records what was learned.

**Online course platforms (Coursera, Udemy).** They sell access to recorded instruction. Value is in the catalogue and the credential. TOVYO's value is in adaptation to one learner's gaps. Coursera Plus is $59/month or $399/year **[VERIFIED]**. We do not compete on catalogue; we compete on the 80% of study time that is practice, not watching.

**AI chatbots (ChatGPT, Claude, Gemini).** Broad assistants. Excellent at explanation on demand. No model of the learner, no plan, no assessment state, no evidence of retention. A learner must supply all the structure. Main paid plans sit at $20/month, with cheaper tiers at $4.99–$8 **[VERIFIED]**.

**AI study assistants (StudyFetch, Quizlet's AI modes, NotebookLM/Gemini Notebook).** Strong at converting material into summaries, cards and quizzes. Weak at sustained teaching, at diagnosing misconceptions, and at carrying state across subjects. NotebookLM's free tier offers 100 notebooks with 50 sources each; higher limits come with Google AI plans at $4.99–$99.99 **[VERIFIED]**. StudyFetch's app lists Premium at $19.99/month and $96/year **[VERIFIED]**. These are our closest competitors on the input side and our weakest competitors on the outcome side.

**Exam-prep apps.** Deep in one exam, often one country, often a large question bank. They beat us on volume of past papers. They lose on any subject outside their exam, on teaching (they explain after you get it wrong, not before), and on carrying knowledge forward. They also depend on the exam cycle, which makes revenue seasonal.

**Search engines.** Give links. A learner still has to read, judge, understand and remember. TOVYO does those four steps.

**Educational video (YouTube, Khan Academy).** Best-in-class explanation at zero cost, at a fixed pace, with no diagnosis. Khan Academy reaches 100M learners a school year and is free **[VERIFIED]**; its AI tutor Khanmigo adds $4/month or $44/year **[VERIFIED]**. This is the price anchor for "AI help with learning" in the consumer mind. We must be visibly worth more than $4/month, and we must not try to out-produce Khan's video library.

## 2.13 Positioning statement, three lengths

**Website header:** Your material. Your deadline. A course built around what you actually know.

**One paragraph (About page, investor deck):** TOVYO is a learning workspace for people who must master specific material and prove it. A learner brings a syllabus, a textbook, lecture notes or past papers. TOVYO builds a plan to their date, teaches with a tutor that cites their own pages, tests until each topic is proven, and keeps a model of what they know that follows them across subjects and years. It is not a chatbot and not a course library. It is the layer that turns material into mastery, and it shows its evidence.

**Investor paragraph (problem, product, wedge, why now):** Learners spend billions on tutoring and study tools that do not adapt, while free AI assistants answer questions without ever knowing the learner. TOVYO builds the missing layer: a persistent, subject-aware learner model that plans, teaches and tests over the learner's own material. We start with university STEM and certification learners, where the deadline, the documents and the willingness to pay all exist at once. We expand by subject and by country on the same engine, and we sell to institutions only after consumer retention is proven.

## 2.14 Three claims we will not make

1. "Personalised for everyone" without saying what is personalised. Instead: "the plan, the explanations and the revision schedule change with your results."
2. "Replaces a teacher." It does not, and in regulated fields it must not claim to.
3. "Guaranteed results." We report evidence. We do not promise grades.
