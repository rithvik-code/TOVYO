-- TOVYO — reference data for the Universal Learning Engine
-- Phase 06. Taxonomy, institutions, curriculum shells, and three SAMPLE
-- courses. Samples are flagged `is_sample = true` and say so in the interface.
-- Nothing here is a verified syllabus; curriculum rows carry provenance notes.
--
-- Every insert is guarded, so running this file twice changes nothing.
-- Run after 0001_init.sql and 0002_learning_engine.sql.

-- ---------------------------------------------------------------- categories

insert into public.subject_categories (slug, name, description, icon, position) values
  ('mathematics', 'Mathematics',
   'Number, shape, change and proof. From arithmetic to analysis.', 'sum', 1),
  ('sciences', 'Sciences',
   'The physical and living world, measured and tested.', 'flask', 2),
  ('computing', 'Computing',
   'Programs, data, systems and the theory behind them.', 'code', 3),
  ('languages', 'Languages',
   'Spoken and written communication, including grammar and literature.', 'globe', 4),
  ('humanities', 'Humanities',
   'People, societies, ideas and the past.', 'book', 5),
  ('business', 'Business',
   'Money, markets, organisations and work.', 'briefcase', 6),
  ('arts', 'Arts',
   'Sound, image, design and performance.', 'palette', 7),
  ('professional', 'Professional',
   'Skills used at work: tools, methods and practice.', 'wrench', 8)
on conflict (slug) do nothing;

insert into public.subject_categories (slug, name, description, icon, parent_id, position)
select v.slug, v.name, v.description, v.icon, p.id, v.position
from (values
  ('pure-mathematics', 'Pure mathematics',
   'Structure and proof, separate from applied work.', 'sum', 'mathematics', 1),
  ('data-science', 'Data science',
   'Statistics, data handling and machine learning.', 'chart', 'computing', 1),
  ('music', 'Music',
   'Theory, listening, performance and composition.', 'music', 'arts', 1)
) as v(slug, name, description, icon, parent_slug, position)
join public.subject_categories p on p.slug = v.parent_slug
on conflict (slug) do nothing;

-- ------------------------------------------------------------------ subjects

insert into public.subjects
  (slug, name, summary, description, level_scale, tags, search_keywords, visibility, is_featured)
values
  ('algebra', 'Algebra',
   'Symbols, equations and the rules that hold them together.',
   'From solving one equation to working with functions and structures.',
   'school, undergraduate', '{equations,functions}', '{algebra,equations,variables}', 'published', true),
  ('geometry', 'Geometry',
   'Shape, size, position and proof.',
   'Euclidean and coordinate geometry, then transformations and vectors.',
   'school, undergraduate', '{shapes,proof}', '{geometry,shapes,angles}', 'published', false),
  ('calculus', 'Calculus',
   'Rates of change and accumulated totals.',
   'Limits, derivatives and integrals, with applications.',
   'undergraduate', '{derivatives,integrals}', '{calculus,derivative,integral}', 'published', true),
  ('statistics', 'Statistics',
   'Turning data into honest summaries and decisions.',
   'Describing data, sampling, estimation and testing.',
   'school, undergraduate', '{data,inference}', '{statistics,data,average}', 'published', false),
  ('probability', 'Probability',
   'Reasoning about chance.',
   'Sample spaces, distributions and conditional probability.',
   'school, undergraduate', '{chance,distributions}', '{probability,chance,random}', 'published', false),
  ('discrete-mathematics', 'Discrete mathematics',
   'Counting, graphs and logic for computing.',
   'Sets, relations, combinatorics and graph theory.',
   'undergraduate', '{logic,graphs}', '{discrete,combinatorics,graphs}', 'published', false),
  ('physics', 'Physics',
   'Matter, motion, energy and fields.',
   'Mechanics, waves, electricity and modern physics.',
   'school, undergraduate', '{motion,energy}', '{physics,motion,energy}', 'published', true),
  ('chemistry', 'Chemistry',
   'Substances, reactions and bonding.',
   'Atomic structure, reactions, organic and physical chemistry.',
   'school, undergraduate', '{atoms,reactions}', '{chemistry,reactions,bonding}', 'published', false),
  ('biology', 'Biology',
   'Living systems from cells to ecosystems.',
   'Genetics, physiology, ecology and evolution.',
   'school, undergraduate', '{cells,evolution}', '{biology,cells,ecology}', 'published', true),
  ('astronomy', 'Astronomy',
   'Objects and processes beyond the Earth.',
   'The solar system, stars, galaxies and cosmology.',
   'school, undergraduate', '{space,stars}', '{astronomy,stars,planets}', 'published', false),
  ('environmental-science', 'Environmental science',
   'How natural systems work and how people change them.',
   'Climate, resources, ecosystems and sustainability.',
   'school, undergraduate', '{climate,sustainability}', '{environment,climate,ecology}', 'published', false),
  ('earth-science', 'Earth science',
   'The solid Earth, its surface and its history.',
   'Rocks, plate tectonics, weather and geological time.',
   'school', '{geology,weather}', '{earth,geology,weather}', 'published', false),
  ('programming', 'Programming',
   'Writing instructions a computer can run.',
   'Variables, control flow, functions and testing in a first language.',
   'beginner, intermediate', '{code,software}', '{programming,coding,functions}', 'published', true),
  ('databases', 'Databases',
   'Storing facts so they stay correct and useful.',
   'Relational modelling, SQL, indexes and transactions.',
   'beginner, intermediate', '{sql,data}', '{database,sql,tables,joins}', 'published', true),
  ('web-development', 'Web development',
   'Building pages and services for the web.',
   'HTML, CSS, JavaScript, HTTP and server rendering.',
   'beginner, intermediate', '{html,css,javascript}', '{web,html,css,javascript}', 'published', false),
  ('algorithms', 'Algorithms',
   'Methods that solve problems in bounded time.',
   'Sorting, searching, graphs and complexity.',
   'undergraduate', '{complexity,search}', '{algorithms,sorting,complexity}', 'published', false),
  ('data-structures', 'Data structures',
   'Ways to organise data for a task.',
   'Lists, trees, maps, heaps and hash tables.',
   'undergraduate', '{trees,maps}', '{data structures,lists,trees}', 'published', false),
  ('machine-learning', 'Machine learning',
   'Programs that improve from examples.',
   'Regression, classification, evaluation and ethics.',
   'intermediate, advanced', '{models,data}', '{machine learning,models,prediction}', 'published', true),
  ('cybersecurity', 'Cybersecurity',
   'Protecting systems, data and people.',
   'Threats, access control, cryptography basics and response.',
   'intermediate', '{security,risk}', '{security,hacking,passwords}', 'published', false),
  ('english', 'English',
   'Reading, writing and speaking in English.',
   'Grammar, composition, comprehension and literature.',
   'beginner, intermediate, advanced', '{writing,grammar}', '{english,writing,grammar}', 'published', true),
  ('spanish', 'Spanish',
   'The Spanish language, spoken and written.',
   'Grammar, vocabulary, listening and speaking.',
   'beginner, intermediate', '{language,speaking}', '{spanish,espanol,language}', 'published', false),
  ('french', 'French',
   'The French language, spoken and written.',
   'Grammar, vocabulary, listening and speaking.',
   'beginner, intermediate', '{language,speaking}', '{french,langue,language}', 'published', false),
  ('hindi', 'Hindi',
   'The Hindi language, spoken and written.',
   'Devanagari script, grammar, reading and speaking.',
   'beginner, intermediate', '{language,devanagari}', '{hindi,devanagari,language}', 'published', false),
  ('japanese', 'Japanese',
   'The Japanese language, spoken and written.',
   'Kana, kanji, grammar and conversation.',
   'beginner, intermediate', '{language,kana}', '{japanese,kana,kanji}', 'published', false),
  ('linguistics', 'Linguistics',
   'How language works as a system.',
   'Sounds, words, sentences and meaning.',
   'undergraduate', '{phonetics,syntax}', '{linguistics,language,syntax}', 'published', false),
  ('history', 'History',
   'What happened, why it happened and how we know.',
   'Source work, periods and themes across regions.',
   'school, undergraduate', '{sources,periods}', '{history,past,sources}', 'published', false),
  ('geography', 'Geography',
   'Places, landscapes and human activity.',
   'Physical and human geography, maps and regions.',
   'school', '{maps,regions}', '{geography,maps,places}', 'published', false),
  ('philosophy', 'Philosophy',
   'Careful argument about hard questions.',
   'Logic, ethics, knowledge and metaphysics.',
   'undergraduate', '{ethics,logic}', '{philosophy,ethics,logic}', 'published', false),
  ('economics', 'Economics',
   'How people and states use scarce resources.',
   'Microeconomics, macroeconomics and policy.',
   'school, undergraduate', '{markets,policy}', '{economics,markets,money}', 'published', false),
  ('psychology', 'Psychology',
   'How minds and behaviour work, as far as evidence shows.',
   'Cognition, development, social behaviour and methods.',
   'school, undergraduate', '{mind,behaviour}', '{psychology,mind,behaviour}', 'published', false),
  ('accounting', 'Accounting',
   'Recording and reading financial activity.',
   'Statements, double entry, costing and audit basics.',
   'beginner, intermediate', '{finance,statements}', '{accounting,finance,ledger}', 'published', false),
  ('marketing', 'Marketing',
   'Finding, reaching and keeping customers.',
   'Research, positioning, channels and measurement.',
   'beginner, intermediate', '{customers,channels}', '{marketing,brand,customers}', 'published', false),
  ('management', 'Management',
   'Getting work done through other people.',
   'Planning, teams, operations and change.',
   'beginner, intermediate', '{teams,operations}', '{management,teams,operations}', 'published', false),
  ('entrepreneurship', 'Entrepreneurship',
   'Starting and growing something new.',
   'Ideas, validation, funding and running a small firm.',
   'beginner', '{startups,validation}', '{startup,business,founder}', 'published', false),
  ('music-theory', 'Music theory',
   'How music is written, counted and heard.',
   'Notation, intervals, scales, chords and rhythm.',
   'beginner, intermediate, advanced', '{notation,intervals}', '{music,theory,intervals,chords}', 'published', true),
  ('visual-design', 'Visual design',
   'Arranging type, colour and space with intent.',
   'Layout, type, colour, accessibility and critique.',
   'beginner, intermediate', '{layout,type}', '{design,layout,colour}', 'published', false),
  ('art-history', 'Art history',
   'Images and objects in their time and place.',
   'Periods, materials, patronage and interpretation.',
   'school, undergraduate', '{periods,interpretation}', '{art,history,painting}', 'published', false),
  ('project-management', 'Project management',
   'Delivering a result with time, people and money.',
   'Scope, plans, risk, communication and review.',
   'beginner, intermediate', '{scope,risk}', '{project,management,plan}', 'published', false),
  ('communication', 'Communication',
   'Saying things clearly to the people who need them.',
   'Writing, speaking, listening and giving feedback.',
   'beginner, intermediate', '{writing,speaking}', '{communication,writing,speaking}', 'published', false)
on conflict (slug) do nothing;

insert into public.subject_category_links (subject_id, category_id, is_primary)
select s.id, c.id, v.is_primary
from (values
  ('algebra', 'mathematics', true),
  ('geometry', 'mathematics', true),
  ('calculus', 'mathematics', true),
  ('statistics', 'mathematics', true),
  ('probability', 'mathematics', true),
  ('discrete-mathematics', 'mathematics', true),
  ('discrete-mathematics', 'computing', false),
  ('statistics', 'data-science', false),
  ('probability', 'data-science', false),
  ('physics', 'sciences', true),
  ('chemistry', 'sciences', true),
  ('biology', 'sciences', true),
  ('astronomy', 'sciences', true),
  ('environmental-science', 'sciences', true),
  ('earth-science', 'sciences', true),
  ('programming', 'computing', true),
  ('databases', 'computing', true),
  ('web-development', 'computing', true),
  ('algorithms', 'computing', true),
  ('data-structures', 'computing', true),
  ('machine-learning', 'data-science', true),
  ('machine-learning', 'computing', false),
  ('cybersecurity', 'computing', true),
  ('english', 'languages', true),
  ('spanish', 'languages', true),
  ('french', 'languages', true),
  ('hindi', 'languages', true),
  ('japanese', 'languages', true),
  ('linguistics', 'languages', true),
  ('history', 'humanities', true),
  ('geography', 'humanities', true),
  ('philosophy', 'humanities', true),
  ('economics', 'humanities', true),
  ('economics', 'business', false),
  ('psychology', 'humanities', true),
  ('accounting', 'business', true),
  ('marketing', 'business', true),
  ('management', 'business', true),
  ('entrepreneurship', 'business', true),
  ('music-theory', 'music', true),
  ('visual-design', 'arts', true),
  ('art-history', 'arts', true),
  ('project-management', 'professional', true),
  ('communication', 'professional', true),
  ('english', 'professional', false)
) as v(subject_slug, category_slug, is_primary)
join public.subjects s on s.slug = v.subject_slug
join public.subject_categories c on c.slug = v.category_slug
on conflict do nothing;

-- Subjects that build on other subjects. Shown on the subject page.
insert into public.subject_relations (subject_id, related_subject_id, kind, note)
select a.id, b.id, v.kind, v.note
from (values
  ('calculus', 'algebra', 'builds_on', 'Calculus assumes fluent algebra.'),
  ('algorithms', 'data-structures', 'builds_on', 'Most algorithms are shaped by their structure.'),
  ('machine-learning', 'statistics', 'builds_on', 'Model evaluation rests on statistics.'),
  ('machine-learning', 'programming', 'builds_on', 'Practice needs a working language.')
) as v(subject_slug, related_slug, kind, note)
join public.subjects a on a.slug = v.subject_slug
join public.subjects b on b.slug = v.related_slug
on conflict do nothing;

-- -------------------------------------------------------------- institutions

insert into public.institutions (slug, name, kind, country_code, website, description) values
  ('cbse', 'Central Board of Secondary Education', 'board', 'IN',
   'https://www.cbse.gov.in', 'A national school board in India.'),
  ('ib-organisation', 'International Baccalaureate Organization', 'board', 'CH',
   'https://www.ibo.org', 'An international school programme organisation.'),
  ('cambridge-international', 'Cambridge International', 'board', 'GB',
   'https://www.cambridgeinternational.org', 'An international examination board.'),
  ('college-board', 'College Board', 'board', 'US',
   'https://www.collegeboard.org', 'A United States examinations organisation.'),
  ('abrsm', 'ABRSM', 'certification_body', 'GB',
   'https://www.abrsm.org', 'A music examination board.'),
  ('tovyo', 'TOVYO', 'independent', null,
   'https://tovyo.example', 'Reference pathways written for this engine.'),
  ('university-of-example', 'Example University', 'university', null,
   null, 'A placeholder for institution-owned curricula. Not a real university.')
on conflict (slug) do nothing;

-- ---------------------------------------------------------------- curricula
-- Shells only: names, sources and provenance. No row claims to reproduce a
-- full official syllabus.

insert into public.curricula
  (slug, name, description, country_code, institution_id, issuing_authority,
   qualification_level, source_url, provenance, visibility, is_custom)
select v.slug, v.name, v.description, v.country_code, i.id, v.issuing_authority,
       v.qualification_level, v.source_url, v.provenance, 'published', v.is_custom
from (values
  ('cbse-secondary-mathematics', 'CBSE Secondary Mathematics',
   'A shell for the CBSE mathematics sequence at secondary level.',
   'IN', 'cbse', 'Central Board of Secondary Education', 'secondary',
   'https://www.cbse.gov.in',
   'Names and order follow the public CBSE syllabus outline. Lesson content is not reproduced.', false),
  ('ib-dp-mathematics-aa', 'IB Diploma Mathematics: Analysis and Approaches',
   'A shell for the IB DP Mathematics AA course.',
   null, 'ib-organisation', 'International Baccalaureate Organization', 'diploma',
   'https://www.ibo.org',
   'Structure follows the published IB subject guide headings. Not an official copy.', false),
  ('cambridge-igcse-mathematics', 'Cambridge IGCSE Mathematics',
   'A shell for the Cambridge IGCSE mathematics syllabus.',
   null, 'cambridge-international', 'Cambridge International', 'igcse',
   'https://www.cambridgeinternational.org',
   'Topic names follow the public syllabus. Content is not reproduced.', false),
  ('us-common-core-mathematics', 'US Common Core Mathematics',
   'A shell for the Common Core mathematics standards.',
   'US', 'college-board', 'Common Core State Standards Initiative', 'school',
   'https://www.corestandards.org',
   'Standards are public. This shell groups them; it does not restate them in full.', false),
  ('abrsm-music-theory', 'ABRSM Music Theory',
   'A shell for graded music theory.',
   'GB', 'abrsm', 'ABRSM', 'graded',
   'https://www.abrsm.org',
   'Grade headings follow the public ABRSM syllabus. Content is not reproduced.', false),
  ('tovyo-foundations', 'TOVYO Foundations',
   'A small independent pathway for first courses.',
   null, 'tovyo', 'TOVYO', 'foundation',
   null,
   'Written for this engine. Not tied to any national system.', true),
  ('professional-sql-pathway', 'Professional SQL Pathway',
   'A practical pathway for working with relational data.',
   null, 'tovyo', 'TOVYO', 'professional',
   null,
   'Written for this engine from public PostgreSQL documentation.', true)
) as v(slug, name, description, country_code, institution_slug, issuing_authority,
       qualification_level, source_url, provenance, is_custom)
join public.institutions i on i.slug = v.institution_slug
on conflict (slug) do nothing;

insert into public.curriculum_versions
  (curriculum_id, version_label, effective_from, status, is_current, notes)
select c.id, v.version_label, v.effective_from::date, v.status, v.is_current, v.notes
from (values
  ('cbse-secondary-mathematics', '2026-27', '2026-04-01', 'published', true,
   'Shell for the 2026-27 session.'),
  ('ib-dp-mathematics-aa', '2025 guide', '2025-09-01', 'published', true,
   'Shell for the 2025 subject guide.'),
  ('cambridge-igcse-mathematics', '2026 series', '2026-02-01', 'published', true,
   'Shell for the 2026 examination series.'),
  ('us-common-core-mathematics', '2010 standards', '2010-06-02', 'published', true,
   'The standards have not been replaced.'),
  ('abrsm-music-theory', '2024 syllabus', '2024-01-01', 'published', true,
   'Shell for the 2024 graded syllabus.'),
  ('tovyo-foundations', '1.0', null, 'published', true,
   'First release.'),
  ('professional-sql-pathway', '1.0', null, 'published', true,
   'First release.')
) as v(curriculum_slug, version_label, effective_from, status, is_current, notes)
join public.curricula c on c.slug = v.curriculum_slug
on conflict (curriculum_id, version_label) do nothing;

insert into public.programmes
  (curriculum_version_id, subject_id, code, name, description, level, position)
select cv.id, s.id, v.code, v.name, v.description, v.level, v.position
from (values
  ('cbse-secondary-mathematics', '2026-27', 'algebra', 'MATH-9-A', 'Algebra, Grade 9',
   'Linear equations and polynomials.', 'grade 9', 1),
  ('cbse-secondary-mathematics', '2026-27', 'geometry', 'MATH-9-G', 'Geometry, Grade 9',
   'Triangles, circles and constructions.', 'grade 9', 2),
  ('ib-dp-mathematics-aa', '2025 guide', 'calculus', 'AA-SL-CALC', 'Calculus, SL',
   'Limits and derivatives for the standard level.', 'SL', 1),
  ('ib-dp-mathematics-aa', '2025 guide', 'statistics', 'AA-SL-STAT', 'Statistics, SL',
   'Descriptive statistics and probability.', 'SL', 2),
  ('cambridge-igcse-mathematics', '2026 series', 'algebra', 'IGCSE-ALG', 'Algebra core',
   'Equations and sequences for IGCSE.', 'core', 1),
  ('us-common-core-mathematics', '2010 standards', 'algebra', 'CCSS-8-EE', 'Expressions and Equations, Grade 8',
   'Linear equations and proportional reasoning.', 'grade 8', 1),
  ('abrsm-music-theory', '2024 syllabus', 'music-theory', 'ABRSM-G3', 'Music theory, Grade 3',
   'Intervals, scales and rhythm up to Grade 3.', 'grade 3', 1),
  ('tovyo-foundations', '1.0', 'algebra', 'TVY-ALG-1', 'First algebra steps',
   'One unknown, one equation.', 'foundation', 1),
  ('professional-sql-pathway', '1.0', 'databases', 'TVY-SQL-1', 'Working with SQL',
   'Selecting, joining and summarising relational data.', 'professional', 1)
) as v(curriculum_slug, version_label, subject_slug, code, name, description, level, position)
join public.curricula c on c.slug = v.curriculum_slug
join public.curriculum_versions cv
  on cv.curriculum_id = c.id and cv.version_label = v.version_label
join public.subjects s on s.slug = v.subject_slug
where not exists (
  select 1 from public.programmes p
  where p.curriculum_version_id = cv.id and p.code = v.code
);

-- -------------------------------------------------------------------- skills

insert into public.skills (slug, name, description) values
  ('relational-modelling', 'Relational modelling', 'Turning facts into correct tables and keys.'),
  ('sql-select', 'SQL select', 'Reading data with select, where and order by.'),
  ('sql-join', 'SQL joins', 'Combining tables without losing or duplicating rows.'),
  ('interval-recognition', 'Interval recognition', 'Naming and hearing the distance between notes.'),
  ('ear-training', 'Ear training', 'Matching written music to what you hear.'),
  ('music-notation', 'Music notation', 'Writing and reading notes on a staff.'),
  ('equation-solving', 'Equation solving', 'Finding the value that makes an equation true.'),
  ('algebraic-manipulation', 'Algebraic manipulation', 'Rearranging expressions correctly.'),
  ('problem-translation', 'Problem translation', 'Turning words into an equation and back.')
on conflict (slug) do nothing;

-- ------------------------------------------------------------------- samples
-- Three courses that show the full structure. They are marked is_sample, so the
-- interface shows a sample badge and never calls them a syllabus.

insert into public.courses
  (slug, title, summary, description, subject_id, curriculum_version_id, programme_id,
   audience, level, difficulty, estimated_minutes, language, visibility, access,
   owner_kind, learning_outcomes, prerequisites_summary, tags, is_sample, published_at)
select v.slug, v.title, v.summary, v.description, s.id, cv.id, p.id,
       v.audience, v.level, v.difficulty, v.estimated_minutes, 'en', 'published', 'public',
       'tovyo', v.learning_outcomes::text[], v.prerequisites_summary::text[], v.tags::text[], true, now()
from (values
  ('sql-joins-essential', 'Joins in SQL: Essential Patterns',
   'Read data from two or more tables without losing rows or inventing them.',
   'A sample course. It shows how modules, units, topics, objectives and prerequisite edges fit together. It is not a reviewed syllabus.',
   'databases', 'professional-sql-pathway', 'TVY-SQL-1',
   'Anyone who can write a basic select query.', 'beginner', 2, 150,
   array['Read a primary and foreign key from a schema',
         'Write inner, left and multi-table joins',
         'Predict row counts before running a query'],
   array['You can write select, where and order by'],
   '{sql,joins,sample}', true),
  ('music-theory-intervals', 'Intervals: Distance Between Notes',
   'Name, hear and write the intervals that hold music together.',
   'A sample course. It shows the same structure in a subject with different topic kinds (listening, theory, performance). It is not a reviewed syllabus.',
   'music-theory', 'abrsm-music-theory', 'ABRSM-G3',
   'Learners who can read the treble staff.', 'beginner', 2, 120,
   array['Count and name an interval by number and quality',
         'Recognise a perfect fourth and fifth by ear',
         'Write a major third above any note'],
   array['You can name the notes on a treble staff'],
   '{music,theory,intervals,sample}', true),
  ('linear-equations-foundations', 'Linear Equations from the Ground Up',
   'Solve one-unknown equations and check every answer.',
   'A sample course. It shows prerequisites inside one subject and across topics. It is not a reviewed syllabus.',
   'algebra', 'tovyo-foundations', 'TVY-ALG-1',
   'Learners starting algebra or returning to it.', 'beginner', 1, 100,
   array['Explain an equation as a balance',
         'Undo addition, subtraction, multiplication and division',
         'Solve equations with variables on both sides',
         'Translate a word problem into an equation'],
   array['You can do arithmetic with negative numbers'],
   '{algebra,equations,sample}', true)
) as v(slug, title, summary, description, subject_slug, curriculum_slug, programme_code,
       audience, level, difficulty, estimated_minutes, learning_outcomes,
       prerequisites_summary, tags, is_sample)
join public.subjects s on s.slug = v.subject_slug
join public.curricula c on c.slug = v.curriculum_slug
join public.curriculum_versions cv on cv.curriculum_id = c.id and cv.is_current
join public.programmes p on p.curriculum_version_id = cv.id and p.code = v.programme_code
on conflict (slug) do nothing;

-- ------------------------------------------- sample course 1: SQL joins
do $$
declare
  v_course uuid;
  v_module uuid;
  v_unit uuid;
  v_topic uuid;
  v_obj uuid;
begin
  select id into v_course from public.courses where slug = 'sql-joins-essential';
  if v_course is null then return; end if;

  -- Module 1
  select id into v_module from public.modules
  where course_id = v_course and title = 'Why joins exist' limit 1;
  if v_module is null then
    insert into public.modules (course_id, title, summary, position, estimated_minutes)
    values (v_course, 'Why joins exist',
      'Keys, duplication and the question a single table cannot answer.', 1, 40)
    returning id into v_module;
  end if;

  select id into v_unit from public.units
  where module_id = v_module and title = 'Tables and keys' limit 1;
  if v_unit is null then
    insert into public.units (module_id, title, summary, position, estimated_minutes)
    values (v_module, 'Tables and keys',
      'How rows refer to other rows.', 1, 20)
    returning id into v_unit;
  end if;

  select id into v_topic from public.topics
  where unit_id = v_unit and title = 'Primary and foreign keys' limit 1;
  if v_topic is null then
    insert into public.topics (unit_id, title, summary, position, estimated_minutes, kind)
    values (v_unit, 'Primary and foreign keys',
      'One row is identified by a primary key. A foreign key points at it.', 1, 12, 'concept')
    returning id into v_topic;
  end if;

  select id into v_obj from public.learning_objectives
  where topic_id = v_topic and title = 'Identify a primary key in a schema' limit 1;
  if v_obj is null then
    insert into public.learning_objectives
      (topic_id, title, description, difficulty, estimated_minutes, assessment_criteria, position)
    values (v_topic, 'Identify a primary key in a schema',
      'Given a table definition, point to the column that identifies each row.',
      1, 6, array['Names the primary key of two different tables'], 1)
    returning id into v_obj;
  end if;
  insert into public.objective_skills (objective_id, skill_id, weight)
  select v_obj, s.id, 1 from public.skills s
  where s.slug = 'relational-modelling'
  on conflict do nothing;

  select id into v_obj from public.learning_objectives
  where topic_id = v_topic and title = 'Read a foreign key relationship' limit 1;
  if v_obj is null then
    insert into public.learning_objectives
      (topic_id, title, description, difficulty, estimated_minutes, assessment_criteria, position)
    values (v_topic, 'Read a foreign key relationship',
      'Explain which row in the child table points at which row in the parent.',
      1, 6, array['Reads one foreign key aloud in plain words'], 2)
    returning id into v_obj;
  end if;
  insert into public.objective_skills (objective_id, skill_id, weight)
  select v_obj, s.id, 1 from public.skills s
  where s.slug = 'relational-modelling'
  on conflict do nothing;

  select id into v_topic from public.topics
  where unit_id = v_unit and title = 'Why one table is not enough' limit 1;
  if v_topic is null then
    insert into public.topics (unit_id, title, summary, position, estimated_minutes, kind)
    values (v_unit, 'Why one table is not enough',
      'Storing a customer once, not on every order.', 2, 10, 'concept')
    returning id into v_topic;
  end if;

  select id into v_obj from public.learning_objectives
  where topic_id = v_topic and title = 'Explain the duplication problem' limit 1;
  if v_obj is null then
    insert into public.learning_objectives
      (topic_id, title, description, difficulty, estimated_minutes, assessment_criteria, position)
    values (v_topic, 'Explain the duplication problem',
      'Describe what goes wrong when the same fact is stored in two places.',
      1, 8, array['Gives one concrete example of an update anomaly'], 1)
    returning id into v_obj;
  end if;
  insert into public.objective_skills (objective_id, skill_id, weight)
  select v_obj, s.id, 1 from public.skills s
  where s.slug = 'relational-modelling'
  on conflict do nothing;

  select id into v_unit from public.units
  where module_id = v_module and title = 'Join types' limit 1;
  if v_unit is null then
    insert into public.units (module_id, title, summary, position, estimated_minutes)
    values (v_module, 'Join types',
      'Inner and left joins, and when each one is correct.', 2, 20)
    returning id into v_unit;
  end if;

  select id into v_topic from public.topics
  where unit_id = v_unit and title = 'Inner join' limit 1;
  if v_topic is null then
    insert into public.topics (unit_id, title, summary, position, estimated_minutes, kind)
    values (v_unit, 'Inner join',
      'Keep only rows that match on both sides.', 1, 12, 'exercise')
    returning id into v_topic;
  end if;

  -- objective 4
  select id into v_obj from public.learning_objectives
  where topic_id = v_topic and title = 'Write an inner join' limit 1;
  if v_obj is null then
    insert into public.learning_objectives
      (topic_id, title, description, difficulty, estimated_minutes, assessment_criteria, position)
    values (v_topic, 'Write an inner join',
      'Combine two tables on their key columns.',
      2, 8, array['Query returns only matching rows', 'Join condition uses the key columns'], 1)
    returning id into v_obj;
  end if;
  insert into public.objective_skills (objective_id, skill_id, weight)
  select v_obj, s.id, 1 from public.skills s where s.slug = 'sql-join'
  on conflict do nothing;

  -- prerequisite: inner join requires keys
  insert into public.objective_prerequisites (objective_id, prerequisite_id, note)
  select v_obj, o.id, 'You must be able to name the key columns first.'
  from public.learning_objectives o
  where o.topic_id = (
    select t.id from public.topics t
    join public.units u on u.id = t.unit_id
    join public.modules m on m.id = u.module_id
    where m.course_id = v_course and t.title = 'Primary and foreign keys' limit 1)
    and o.title = 'Read a foreign key relationship'
  on conflict do nothing;

  select id into v_obj from public.learning_objectives
  where topic_id = v_topic and title = 'Predict the row count of an inner join' limit 1;
  if v_obj is null then
    insert into public.learning_objectives
      (topic_id, title, description, difficulty, estimated_minutes, assessment_criteria, position)
    values (v_topic, 'Predict the row count of an inner join',
      'Say how many rows a join will return before you run it.',
      2, 8, array['Prediction matches the result on two examples'], 2)
    returning id into v_obj;
  end if;
  insert into public.objective_skills (objective_id, skill_id, weight)
  select v_obj, s.id, 1 from public.skills s where s.slug = 'sql-join'
  on conflict do nothing;

  insert into public.objective_prerequisites (objective_id, prerequisite_id)
  select v_obj, o.id
  from public.learning_objectives o
  where o.topic_id = v_topic and o.title = 'Write an inner join'
  on conflict do nothing;

  select id into v_topic from public.topics
  where unit_id = v_unit and title = 'Left join' limit 1;
  if v_topic is null then
    insert into public.topics (unit_id, title, summary, position, estimated_minutes, kind)
    values (v_unit, 'Left join',
      'Keep every row from the left table, with nulls where nothing matches.', 2, 14, 'exercise')
    returning id into v_topic;
  end if;

  select id into v_obj from public.learning_objectives
  where topic_id = v_topic and title = 'Write a left join' limit 1;
  if v_obj is null then
    insert into public.learning_objectives
      (topic_id, title, description, difficulty, estimated_minutes, assessment_criteria, position)
    values (v_topic, 'Write a left join',
      'Return every parent row, including rows with no children.',
      2, 8, array['No parent row is lost', 'Nulls appear only where expected'], 1)
    returning id into v_obj;
  end if;
  insert into public.objective_skills (objective_id, skill_id, weight)
  select v_obj, s.id, 1 from public.skills s where s.slug = 'sql-join'
  on conflict do nothing;

  insert into public.objective_prerequisites (objective_id, prerequisite_id)
  select v_obj, o.id
  from public.learning_objectives o
  where o.topic_id = (
    select t.id from public.topics t
    join public.units u on u.id = t.unit_id
    join public.modules m on m.id = u.module_id
    where m.course_id = v_course and t.title = 'Inner join' limit 1)
    and o.title = 'Write an inner join'
  on conflict do nothing;

  select id into v_obj from public.learning_objectives
  where topic_id = v_topic and title = 'Find rows with no match' limit 1;
  if v_obj is null then
    insert into public.learning_objectives
      (topic_id, title, description, difficulty, estimated_minutes, assessment_criteria, position)
    values (v_topic, 'Find rows with no match',
      'Use a null test on the joined column to find orphans.',
      3, 8, array['Query returns exactly the orphans'], 2)
    returning id into v_obj;
  end if;
  insert into public.objective_skills (objective_id, skill_id, weight)
  select v_obj, s.id, 1 from public.skills s where s.slug = 'sql-join'
  on conflict do nothing;

  insert into public.objective_prerequisites (objective_id, prerequisite_id)
  select v_obj, o.id
  from public.learning_objectives o
  where o.topic_id = v_topic and o.title = 'Write a left join'
  on conflict do nothing;

  -- Module 2
  select id into v_module from public.modules
  where course_id = v_course and title = 'Joins in practice' limit 1;
  if v_module is null then
    insert into public.modules (course_id, title, summary, position, estimated_minutes)
    values (v_course, 'Joins in practice',
      'Three tables at once, and filters in the right place.', 2, 60)
    returning id into v_module;
  end if;

  select id into v_unit from public.units
  where module_id = v_module and title = 'Multi-table queries' limit 1;
  if v_unit is null then
    insert into public.units (module_id, title, summary, position, estimated_minutes)
    values (v_module, 'Multi-table queries',
      'Chain joins and keep the row count honest.', 1, 30)
    returning id into v_unit;
  end if;

  select id into v_topic from public.topics
  where unit_id = v_unit and title = 'Joining three tables' limit 1;
  if v_topic is null then
    insert into public.topics (unit_id, title, summary, position, estimated_minutes, kind)
    values (v_unit, 'Joining three tables',
      'A join can use the result of another join.', 1, 16, 'project')
    returning id into v_topic;
  end if;

  select id into v_obj from public.learning_objectives
  where topic_id = v_topic and title = 'Join three tables' limit 1;
  if v_obj is null then
    insert into public.learning_objectives
      (topic_id, title, description, difficulty, estimated_minutes, assessment_criteria, position)
    values (v_topic, 'Join three tables',
      'Write a query that reads a fact table and two lookup tables.',
      3, 10, array['Query runs and returns the expected columns'], 1)
    returning id into v_obj;
  end if;
  insert into public.objective_skills (objective_id, skill_id, weight)
  select v_obj, s.id, 1 from public.skills s where s.slug = 'sql-join'
  on conflict do nothing;

  insert into public.objective_prerequisites (objective_id, prerequisite_id)
  select v_obj, o.id
  from public.learning_objectives o
  where o.title in ('Write a left join', 'Predict the row count of an inner join')
    and o.topic_id in (
      select t.id from public.topics t
      join public.units u on u.id = t.unit_id
      join public.modules m on m.id = u.module_id
      where m.course_id = v_course)
  on conflict do nothing;

  select id into v_obj from public.learning_objectives
  where topic_id = v_topic and title = 'Filter after a join, not before' limit 1;
  if v_obj is null then
    insert into public.learning_objectives
      (topic_id, title, description, difficulty, estimated_minutes, assessment_criteria, position)
    values (v_topic, 'Filter after a join, not before',
      'Explain how a where clause can turn a left join into an inner join.',
      3, 8, array['Explains the difference with one example'], 2)
    returning id into v_obj;
  end if;
  insert into public.objective_skills (objective_id, skill_id, weight)
  select v_obj, s.id, 1 from public.skills s where s.slug = 'sql-select'
  on conflict do nothing;

  insert into public.objective_prerequisites (objective_id, prerequisite_id)
  select v_obj, o.id
  from public.learning_objectives o
  where o.topic_id = v_topic and o.title = 'Join three tables'
  on conflict do nothing;

  -- relation: row counts help with the three-table query
  insert into public.objective_relations (objective_id, related_objective_id, kind)
  select a.id, b.id, 'enrichment'
  from public.learning_objectives a, public.learning_objectives b
  where a.title = 'Join three tables' and a.topic_id = v_topic
    and b.title = 'Predict the row count of an inner join'
  on conflict do nothing;
end
$$;

-- ---------------------------------------- sample course 2: music intervals
do $$
declare
  v_course uuid;
  v_module uuid;
  v_unit uuid;
  v_topic uuid;
  v_obj uuid;
begin
  select id into v_course from public.courses where slug = 'music-theory-intervals';
  if v_course is null then return; end if;

  select id into v_module from public.modules
  where course_id = v_course and title = 'Sound and distance' limit 1;
  if v_module is null then
    insert into public.modules (course_id, title, summary, position, estimated_minutes)
    values (v_course, 'Sound and distance',
      'Number and quality: the two parts of every interval name.', 1, 50)
    returning id into v_module;
  end if;

  select id into v_unit from public.units
  where module_id = v_module and title = 'Intervals by number' limit 1;
  if v_unit is null then
    insert into public.units (module_id, title, summary, position, estimated_minutes)
    values (v_module, 'Intervals by number',
      'Counting letter names from one note to the next.', 1, 20)
    returning id into v_unit;
  end if;

  select id into v_topic from public.topics
  where unit_id = v_unit and title = 'Counting steps' limit 1;
  if v_topic is null then
    insert into public.topics (unit_id, title, summary, position, estimated_minutes, kind)
    values (v_unit, 'Counting steps',
      'A third spans three letter names, not three semitones.', 1, 10, 'theory')
    returning id into v_topic;
  end if;

  select id into v_obj from public.learning_objectives
  where topic_id = v_topic and title = 'Count diatonic steps' limit 1;
  if v_obj is null then
    insert into public.learning_objectives
      (topic_id, title, description, difficulty, estimated_minutes, assessment_criteria, position)
    values (v_topic, 'Count diatonic steps',
      'Count the letter names from the lower note to the upper note, inclusive.',
      1, 6, array['Correct count for four written pairs'], 1)
    returning id into v_obj;
  end if;
  insert into public.objective_skills (objective_id, skill_id, weight)
  select v_obj, s.id, 1 from public.skills s where s.slug = 'music-notation'
  on conflict do nothing;

  select id into v_obj from public.learning_objectives
  where topic_id = v_topic and title = 'Name an interval by number' limit 1;
  if v_obj is null then
    insert into public.learning_objectives
      (topic_id, title, description, difficulty, estimated_minutes, assessment_criteria, position)
    values (v_topic, 'Name an interval by number',
      'Give the number part of the name: second, third, fifth and so on.',
      1, 6, array['Correct number for six written pairs'], 2)
    returning id into v_obj;
  end if;
  insert into public.objective_skills (objective_id, skill_id, weight)
  select v_obj, s.id, 1 from public.skills s where s.slug = 'interval-recognition'
  on conflict do nothing;

  insert into public.objective_prerequisites (objective_id, prerequisite_id)
  select v_obj, o.id
  from public.learning_objectives o
  where o.topic_id = v_topic and o.title = 'Count diatonic steps'
  on conflict do nothing;

  select id into v_topic from public.topics
  where unit_id = v_unit and title = 'Interval quality' limit 1;
  if v_topic is null then
    insert into public.topics (unit_id, title, summary, position, estimated_minutes, kind)
    values (v_unit, 'Interval quality',
      'Major, minor, perfect, augmented and diminished.', 2, 14, 'theory')
    returning id into v_topic;
  end if;

  select id into v_obj from public.learning_objectives
  where topic_id = v_topic and title = 'Identify major and minor intervals' limit 1;
  if v_obj is null then
    insert into public.learning_objectives
      (topic_id, title, description, difficulty, estimated_minutes, assessment_criteria, position)
    values (v_topic, 'Identify major and minor intervals',
      'Use semitone counts to tell a major third from a minor third.',
      2, 8, array['Correct quality for four written pairs'], 1)
    returning id into v_obj;
  end if;
  insert into public.objective_skills (objective_id, skill_id, weight)
  select v_obj, s.id, 1 from public.skills s where s.slug = 'interval-recognition'
  on conflict do nothing;

  insert into public.objective_prerequisites (objective_id, prerequisite_id)
  select v_obj, o.id
  from public.learning_objectives o
  where o.topic_id in (
    select t.id from public.topics t
    join public.units u on u.id = t.unit_id
    join public.modules m on m.id = u.module_id
    where m.course_id = v_course)
    and o.title = 'Name an interval by number'
  on conflict do nothing;

  select id into v_obj from public.learning_objectives
  where topic_id = v_topic and title = 'Identify perfect intervals' limit 1;
  if v_obj is null then
    insert into public.learning_objectives
      (topic_id, title, description, difficulty, estimated_minutes, assessment_criteria, position)
    values (v_topic, 'Identify perfect intervals',
      'Explain why the fourth, fifth and octave are called perfect.',
      2, 8, array['Names all three perfect intervals without notes'], 2)
    returning id into v_obj;
  end if;
  insert into public.objective_skills (objective_id, skill_id, weight)
  select v_obj, s.id, 1 from public.skills s where s.slug = 'interval-recognition'
  on conflict do nothing;

  insert into public.objective_prerequisites (objective_id, prerequisite_id)
  select v_obj, o.id
  from public.learning_objectives o
  where o.topic_id = v_topic and o.title = 'Identify major and minor intervals'
  on conflict do nothing;

  select id into v_module from public.modules
  where course_id = v_course and title = 'Intervals in use' limit 1;
  if v_module is null then
    insert into public.modules (course_id, title, summary, position, estimated_minutes)
    values (v_course, 'Intervals in use',
      'Hearing them and writing them.', 2, 60)
    returning id into v_module;
  end if;

  select id into v_unit from public.units
  where module_id = v_module and title = 'Intervals by ear' limit 1;
  if v_unit is null then
    insert into public.units (module_id, title, summary, position, estimated_minutes)
    values (v_module, 'Intervals by ear',
      'Two intervals that appear everywhere in Western music.', 1, 30)
    returning id into v_unit;
  end if;

  select id into v_topic from public.topics
  where unit_id = v_unit and title = 'Hearing the fourth and fifth' limit 1;
  if v_topic is null then
    insert into public.topics (unit_id, title, summary, position, estimated_minutes, kind)
    values (v_unit, 'Hearing the fourth and fifth',
      'Practice with a reference song for each.', 1, 16, 'listening')
    returning id into v_topic;
  end if;

  select id into v_obj from public.learning_objectives
  where topic_id = v_topic and title = 'Recognise a perfect fifth by ear' limit 1;
  if v_obj is null then
    insert into public.learning_objectives
      (topic_id, title, description, difficulty, estimated_minutes, assessment_criteria, position)
    values (v_topic, 'Recognise a perfect fifth by ear',
      'Identify a perfect fifth in a short played example.',
      2, 8, array['Four correct answers from six examples'], 1)
    returning id into v_obj;
  end if;
  insert into public.objective_skills (objective_id, skill_id, weight)
  select v_obj, s.id, 1 from public.skills s where s.slug = 'ear-training'
  on conflict do nothing;

  insert into public.objective_prerequisites (objective_id, prerequisite_id)
  select v_obj, o.id
  from public.learning_objectives o
  where o.topic_id in (
    select t.id from public.topics t
    join public.units u on u.id = t.unit_id
    join public.modules m on m.id = u.module_id
    where m.course_id = v_course)
    and o.title = 'Identify perfect intervals'
  on conflict do nothing;

  select id into v_obj from public.learning_objectives
  where topic_id = v_topic and title = 'Recognise a perfect fourth by ear' limit 1;
  if v_obj is null then
    insert into public.learning_objectives
      (topic_id, title, description, difficulty, estimated_minutes, assessment_criteria, position)
    values (v_topic, 'Recognise a perfect fourth by ear',
      'Tell a perfect fourth from a perfect fifth in a short example.',
      2, 8, array['Four correct answers from six mixed examples'], 2)
    returning id into v_obj;
  end if;
  insert into public.objective_skills (objective_id, skill_id, weight)
  select v_obj, s.id, 1 from public.skills s where s.slug = 'ear-training'
  on conflict do nothing;

  insert into public.objective_prerequisites (objective_id, prerequisite_id)
  select v_obj, o.id
  from public.learning_objectives o
  where o.topic_id = v_topic and o.title = 'Recognise a perfect fifth by ear'
  on conflict do nothing;

  select id into v_unit from public.units
  where module_id = v_module and title = 'Intervals on the staff' limit 1;
  if v_unit is null then
    insert into public.units (module_id, title, summary, position, estimated_minutes)
    values (v_module, 'Intervals on the staff',
      'Writing the upper note from a starting note.', 2, 30)
    returning id into v_unit;
  end if;

  select id into v_topic from public.topics
  where unit_id = v_unit and title = 'Reading interval shapes' limit 1;
  if v_topic is null then
    insert into public.topics (unit_id, title, summary, position, estimated_minutes, kind)
    values (v_unit, 'Reading interval shapes',
      'Space and line patterns that make intervals quick to read.', 1, 16, 'technique')
    returning id into v_topic;
  end if;

  select id into v_obj from public.learning_objectives
  where topic_id = v_topic and title = 'Write a major third above a note' limit 1;
  if v_obj is null then
    insert into public.learning_objectives
      (topic_id, title, description, difficulty, estimated_minutes, assessment_criteria, position)
    values (v_topic, 'Write a major third above a note',
      'Place the upper note four semitones above the lower one, inside the key.',
      2, 8, array['Writes four correct thirds in treble clef'], 1)
    returning id into v_obj;
  end if;
  insert into public.objective_skills (objective_id, skill_id, weight)
  select v_obj, s.id, 1 from public.skills s where s.slug = 'music-notation'
  on conflict do nothing;

  insert into public.objective_prerequisites (objective_id, prerequisite_id)
  select v_obj, o.id
  from public.learning_objectives o
  where o.title = 'Identify major and minor intervals'
    and o.topic_id in (
      select t.id from public.topics t
      join public.units u on u.id = t.unit_id
      join public.modules m on m.id = u.module_id
      where m.course_id = v_course)
  on conflict do nothing;

  select id into v_obj from public.learning_objectives
  where topic_id = v_topic and title = 'Spot a compound interval' limit 1;
  if v_obj is null then
    insert into public.learning_objectives
      (topic_id, title, description, difficulty, estimated_minutes, assessment_criteria, position)
    values (v_topic, 'Spot a compound interval',
      'Recognise an interval larger than an octave and reduce it.',
      3, 8, array['Names the simple interval and the octave it spans'], 2)
    returning id into v_obj;
  end if;
  insert into public.objective_skills (objective_id, skill_id, weight)
  select v_obj, s.id, 1 from public.skills s where s.slug = 'interval-recognition'
  on conflict do nothing;

  insert into public.objective_prerequisites (objective_id, prerequisite_id)
  select v_obj, o.id
  from public.learning_objectives o
  where o.topic_id = v_topic and o.title = 'Write a major third above a note'
  on conflict do nothing;
end
$$;

-- ------------------------------------- sample course 3: linear equations
do $$
declare
  v_course uuid;
  v_module uuid;
  v_unit uuid;
  v_topic uuid;
  v_obj uuid;
begin
  select id into v_course from public.courses where slug = 'linear-equations-foundations';
  if v_course is null then return; end if;

  select id into v_module from public.modules
  where course_id = v_course and title = 'Balance and equality' limit 1;
  if v_module is null then
    insert into public.modules (course_id, title, summary, position, estimated_minutes)
    values (v_course, 'Balance and equality',
      'What an equation claims, and the moves that keep it true.', 1, 40)
    returning id into v_module;
  end if;

  select id into v_unit from public.units
  where module_id = v_module and title = 'What an equation says' limit 1;
  if v_unit is null then
    insert into public.units (module_id, title, summary, position, estimated_minutes)
    values (v_module, 'What an equation says',
      'Two expressions, one value of the unknown.', 1, 20)
    returning id into v_unit;
  end if;

  select id into v_topic from public.topics
  where unit_id = v_unit and title = 'Equality as balance' limit 1;
  if v_topic is null then
    insert into public.topics (unit_id, title, summary, position, estimated_minutes, kind)
    values (v_unit, 'Equality as balance',
      'An equation is a scale that must stay level.', 1, 10, 'concept')
    returning id into v_topic;
  end if;

  select id into v_obj from public.learning_objectives
  where topic_id = v_topic and title = 'Explain an equation as a balance' limit 1;
  if v_obj is null then
    insert into public.learning_objectives
      (topic_id, title, description, difficulty, estimated_minutes, assessment_criteria, position)
    values (v_topic, 'Explain an equation as a balance',
      'Say in plain words what 2x + 3 = 11 claims.',
      1, 6, array['Uses a balance or scale in the explanation'], 1)
    returning id into v_obj;
  end if;
  insert into public.objective_skills (objective_id, skill_id, weight)
  select v_obj, s.id, 1 from public.skills s where s.slug = 'equation-solving'
  on conflict do nothing;

  select id into v_obj from public.learning_objectives
  where topic_id = v_topic and title = 'Check a solution by substitution' limit 1;
  if v_obj is null then
    insert into public.learning_objectives
      (topic_id, title, description, difficulty, estimated_minutes, assessment_criteria, position)
    values (v_topic, 'Check a solution by substitution',
      'Put the value back in and show both sides are equal.',
      1, 6, array['Shows the substituted arithmetic'], 2)
    returning id into v_obj;
  end if;
  insert into public.objective_skills (objective_id, skill_id, weight)
  select v_obj, s.id, 1 from public.skills s where s.slug = 'equation-solving'
  on conflict do nothing;

  select id into v_unit from public.units
  where module_id = v_module and title = 'Inverse operations' limit 1;
  if v_unit is null then
    insert into public.units (module_id, title, summary, position, estimated_minutes)
    values (v_module, 'Inverse operations',
      'Undo one operation at a time.', 2, 20)
    returning id into v_unit;
  end if;

  select id into v_topic from public.topics
  where unit_id = v_unit and title = 'Undoing operations' limit 1;
  if v_topic is null then
    insert into public.topics (unit_id, title, summary, position, estimated_minutes, kind)
    values (v_unit, 'Undoing operations',
      'Addition undoes subtraction. Multiplication undoes division.', 1, 14, 'skill')
    returning id into v_topic;
  end if;

  select id into v_obj from public.learning_objectives
  where topic_id = v_topic and title = 'Undo addition and subtraction' limit 1;
  if v_obj is null then
    insert into public.learning_objectives
      (topic_id, title, description, difficulty, estimated_minutes, assessment_criteria, position)
    values (v_topic, 'Undo addition and subtraction',
      'Apply the same operation to both sides to remove a constant.',
      1, 8, array['Two correct one-step equations'], 1)
    returning id into v_obj;
  end if;
  insert into public.objective_skills (objective_id, skill_id, weight)
  select v_obj, s.id, 1 from public.skills s where s.slug = 'algebraic-manipulation'
  on conflict do nothing;

  insert into public.objective_prerequisites (objective_id, prerequisite_id)
  select v_obj, o.id
  from public.learning_objectives o
  where o.topic_id in (
    select t.id from public.topics t
    join public.units u on u.id = t.unit_id
    join public.modules m on m.id = u.module_id
    where m.course_id = v_course)
    and o.title = 'Explain an equation as a balance'
  on conflict do nothing;

  select id into v_obj from public.learning_objectives
  where topic_id = v_topic and title = 'Undo multiplication and division' limit 1;
  if v_obj is null then
    insert into public.learning_objectives
      (topic_id, title, description, difficulty, estimated_minutes, assessment_criteria, position)
    values (v_topic, 'Undo multiplication and division',
      'Divide both sides by the coefficient to isolate the variable.',
      2, 8, array['Two correct equations with a coefficient'], 2)
    returning id into v_obj;
  end if;
  insert into public.objective_skills (objective_id, skill_id, weight)
  select v_obj, s.id, 1 from public.skills s where s.slug = 'algebraic-manipulation'
  on conflict do nothing;

  insert into public.objective_prerequisites (objective_id, prerequisite_id)
  select v_obj, o.id
  from public.learning_objectives o
  where o.topic_id = v_topic and o.title = 'Undo addition and subtraction'
  on conflict do nothing;

  select id into v_module from public.modules
  where course_id = v_course and title = 'Solving steps' limit 1;
  if v_module is null then
    insert into public.modules (course_id, title, summary, position, estimated_minutes)
    values (v_course, 'Solving steps',
      'Two steps, both sides, then words.', 2, 50)
    returning id into v_module;
  end if;

  select id into v_unit from public.units
  where module_id = v_module and title = 'One unknown' limit 1;
  if v_unit is null then
    insert into public.units (module_id, title, summary, position, estimated_minutes)
    values (v_module, 'One unknown',
      'The same variable, in more than one place.', 1, 30)
    returning id into v_unit;
  end if;

  select id into v_topic from public.topics
  where unit_id = v_unit and title = 'Isolate the variable' limit 1;
  if v_topic is null then
    insert into public.topics (unit_id, title, summary, position, estimated_minutes, kind)
    values (v_unit, 'Isolate the variable',
      'A short order of operations, done in reverse.', 1, 16, 'skill')
    returning id into v_topic;
  end if;

  select id into v_obj from public.learning_objectives
  where topic_id = v_topic and title = 'Solve a two-step equation' limit 1;
  if v_obj is null then
    insert into public.learning_objectives
      (topic_id, title, description, difficulty, estimated_minutes, assessment_criteria, position)
    values (v_topic, 'Solve a two-step equation',
      'Solve equations of the form ax + b = c, showing each step.',
      2, 10, array['Correct answer with steps shown', 'Answer checked by substitution'], 1)
    returning id into v_obj;
  end if;
  insert into public.objective_skills (objective_id, skill_id, weight)
  select v_obj, s.id, 1 from public.skills s where s.slug = 'equation-solving'
  on conflict do nothing;

  insert into public.objective_prerequisites (objective_id, prerequisite_id)
  select v_obj, o.id
  from public.learning_objectives o
  where o.title in ('Undo addition and subtraction', 'Undo multiplication and division')
    and o.topic_id in (
      select t.id from public.topics t
      join public.units u on u.id = t.unit_id
      join public.modules m on m.id = u.module_id
      where m.course_id = v_course)
  on conflict do nothing;

  select id into v_obj from public.learning_objectives
  where topic_id = v_topic and title = 'Solve with variables on both sides' limit 1;
  if v_obj is null then
    insert into public.learning_objectives
      (topic_id, title, description, difficulty, estimated_minutes, assessment_criteria, position)
    values (v_topic, 'Solve with variables on both sides',
      'Collect the variable terms on one side first.',
      3, 10, array['Correct answer for three examples'], 2)
    returning id into v_obj;
  end if;
  insert into public.objective_skills (objective_id, skill_id, weight)
  select v_obj, s.id, 1 from public.skills s where s.slug = 'equation-solving'
  on conflict do nothing;

  insert into public.objective_prerequisites (objective_id, prerequisite_id)
  select v_obj, o.id
  from public.learning_objectives o
  where o.topic_id = v_topic and o.title = 'Solve a two-step equation'
  on conflict do nothing;

  select id into v_unit from public.units
  where module_id = v_module and title = 'Word problems' limit 1;
  if v_unit is null then
    insert into public.units (module_id, title, summary, position, estimated_minutes)
    values (v_module, 'Word problems',
      'Name the unknown, write the equation, answer the question.', 2, 20)
    returning id into v_unit;
  end if;

  select id into v_topic from public.topics
  where unit_id = v_unit and title = 'From sentence to equation' limit 1;
  if v_topic is null then
    insert into public.topics (unit_id, title, summary, position, estimated_minutes, kind)
    values (v_unit, 'From sentence to equation',
      'Every unknown gets a letter. Every relation gets a symbol.', 1, 16, 'project')
    returning id into v_topic;
  end if;

  select id into v_obj from public.learning_objectives
  where topic_id = v_topic and title = 'Translate a sentence to an equation' limit 1;
  if v_obj is null then
    insert into public.learning_objectives
      (topic_id, title, description, difficulty, estimated_minutes, assessment_criteria, position)
    values (v_topic, 'Translate a sentence to an equation',
      'Turn one written condition into one equation with a named unknown.',
      2, 8, array['Equation matches the sentence'], 1)
    returning id into v_obj;
  end if;
  insert into public.objective_skills (objective_id, skill_id, weight)
  select v_obj, s.id, 1 from public.skills s where s.slug = 'problem-translation'
  on conflict do nothing;

  insert into public.objective_prerequisites (objective_id, prerequisite_id)
  select v_obj, o.id
  from public.learning_objectives o
  where o.title = 'Solve a two-step equation'
    and o.topic_id in (
      select t.id from public.topics t
      join public.units u on u.id = t.unit_id
      join public.modules m on m.id = u.module_id
      where m.course_id = v_course)
  on conflict do nothing;

  select id into v_obj from public.learning_objectives
  where topic_id = v_topic and title = 'Answer the question that was asked' limit 1;
  if v_obj is null then
    insert into public.learning_objectives
      (topic_id, title, description, difficulty, estimated_minutes, assessment_criteria, position)
    values (v_topic, 'Answer the question that was asked',
      'Turn the value of the unknown back into a sentence with units.',
      2, 8, array['Final answer has units and matches the question'], 2)
    returning id into v_obj;
  end if;
  insert into public.objective_skills (objective_id, skill_id, weight)
  select v_obj, s.id, 1 from public.skills s where s.slug = 'problem-translation'
  on conflict do nothing;

  insert into public.objective_prerequisites (objective_id, prerequisite_id)
  select v_obj, o.id
  from public.learning_objectives o
  where o.topic_id = v_topic and o.title = 'Translate a sentence to an equation'
  on conflict do nothing;
end
$$;

-- ------------------------------------------------------------- resource
-- One reviewed public resource. Reviewed means a person read it and checked the
-- link; it does not mean TOVYO wrote it.

insert into public.resources
  (title, description, kind, url, course_id, subject_id, owner_id, source, licence,
   verification, verified_at, visibility)
select
  'PostgreSQL documentation: Joins Between Tables',
  'The official tutorial on joins, from the PostgreSQL project.',
  'website', 'https://www.postgresql.org/docs/current/tutorial-join.html',
  c.id, s.id, null, 'PostgreSQL Global Development Group', 'PostgreSQL License',
  'reviewed', now(), 'public'
from public.courses c
join public.subjects s on s.slug = 'databases'
where c.slug = 'sql-joins-essential'
  and not exists (
    select 1 from public.resources r
    where r.url = 'https://www.postgresql.org/docs/current/tutorial-join.html'
  );
