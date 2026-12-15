# TOVYO AI Brain — Phase 07 architecture

This document describes the AI intelligence layer added in Phase 07. It sits on
top of the Phase 05 platform and the Phase 06 Universal Learning Engine. It does
not replace either one.

## 1. Request flow

```
USER (tutor interface)
  -> POST /api/v1/ai/chat (session check, input schema)
  -> TOVYO AI ORCHESTRATOR (lib/ai/orchestrator.ts)
       1. input validation           lib/ai/safety.ts
       2. per-minute limit, daily quota, duplicate guard
       3. learner + AI preferences   lib/ai/preferences.ts
       4. conversation memory        lib/ai/memory.ts
       5. context builder            lib/ai/context.ts
       6. retrieval (vector/lexical) lib/ai/retrieval.ts
       7. model router + fallback    lib/ai/router.ts
       8. bounded tool loop          lib/ai/tools.ts
       9. output validation -> blocks lib/ai/response.ts
      10. persistence, usage, logs, trace
  -> STREAMED RESPONSE (SSE: session, meta, status, delta, tool, assistant_saved, done, error)
  -> CONVERSATION AND LEARNING RECORD (ai_conversations, ai_messages, ai_usage_records, ai_request_logs)
```

No AI logic lives in a page or a single API route. Each box is its own module.

## 2. Modules

| Module | Responsibility |
| --- | --- |
| `lib/ai/config.ts` | Central model names, base URLs, limits, price table, quotas, timeouts |
| `lib/ai/types.ts` | Provider interface, stream events, normalised `ProviderError` |
| `lib/ai/providers/http.ts` | SSE parsing, abort/timeout linking, retry wait, error mapping, stream collection |
| `lib/ai/providers/openai-compatible.ts` | OpenAI-compatible adapter (DeepSeek primary); streaming, tools, JSON mode, retries |
| `lib/ai/providers/ollama.ts` | Optional local provider; runtime availability and model presence checks |
| `lib/ai/providers/index.ts` | Provider registry and tier-to-model mapping |
| `lib/ai/router.ts` | Task tier selection, provider order, availability, recorded fallback |
| `lib/ai/prompts.ts` | Teaching identity, ten strategies, response format, summary and tool prompts, versions |
| `lib/ai/response.ts` | Zod block schema, text-to-blocks parser, structured JSON parser, plain-text conversion |
| `lib/ai/context.ts` | Learner/course/progress context, history selection, token budget trimming, message assembly |
| `lib/ai/retrieval.ts` | Embedding query, pgvector or lexical search, fallback ranking, source references |
| `lib/ai/knowledge.ts` | Chunk building for subjects, courses, objectives and resources; staff-only ingestion |
| `lib/ai/tools.ts` | Tool registry, schemas, role checks, confirmation flow, timeouts, audit rows |
| `lib/ai/orchestrator.ts` | Controlled workflow, streaming events, persistence, logging, confirmation |
| `lib/ai/safety.ts` | Input schema, injection scan, untrusted-content fence, risk classification, redaction |
| `lib/ai/memory.ts` | Conversations, messages, summaries, titles (all via RLS-bound client) |
| `lib/ai/usage.ts` | Quota evaluation, cost estimate, in-memory request guard |
| `lib/ai/observability.ts` | Trace builder, request/usage/retrieval logging, optional Langfuse export |
| `lib/ai/evals.ts` | Rubric scorer and summary (screening, not proof) |
| `lib/ai/http.ts` | Route auth helper and JSON error shape |

## 3. Providers and model router

* **DeepSeek** (`openai-compatible` adapter) is the primary cloud provider.
  Base URL `https://api.deepseek.com`, endpoint `POST /chat/completions`.
  The current model names are configuration: `DEEPSEEK_MODEL_FAST`
  (default `deepseek-flash`) and `DEEPSEEK_MODEL_REASONING` (default
  `deepseek-v4-pro`). DeepSeek also accepts a top-level `thinking` object;
  the adapter sends it for this provider.
* **Ollama** is optional and local. It is enabled only when a model name is set.
  Availability is checked on `/api/tags` with a short timeout and a 30 s cache.
  A missing model or unreachable host is reported as unavailable, not as a crash.
* **OpenAI-compatible** generic endpoint via `OPENAI_COMPATIBLE_*` variables.
* **Gemini** and **Anthropic-compatible** adapters are planned, not implemented.
  Provider rows exist as disabled placeholders so the table shape is ready.

Router rules:

1. Tier: `deep_reasoning` and `evaluation` go to the reasoning model. A tutor
   question longer than 40 characters containing proof/derive/integral/complexity
   hints also goes there. Everything else uses the fast model.
2. Candidates are providers in fixed order: DeepSeek, Ollama, OpenAI-compatible.
3. The first provider that is configured and available with the needed tier wins.
4. If the chosen provider has no reasoning model, the fast model is used and the
   route records `reasoning_model_unavailable_downgraded_to_fast`.
5. If the primary provider is not the one used, `fallbackUsed = true` and
   `fallbackReason` is stored. The tutor shows a visible fallback banner.
6. Explicit model choice is honoured only for staff playground calls.
7. With no provider available, the router raises `not_configured`, and the tutor
   shows a clear configuration message.

Timeouts, limited retries with backoff, Retry-After support and error
normalisation live in the providers. Retries happen before the stream starts;
a mid-stream failure returns a normalised error and keeps partial text if any.

## 4. Teaching identity and strategies

The system prompt is built from `IDENTITY_PROMPT`, the selected strategy
directive, explanation level, language, age band, risk notice, source rules and
the tool rules. Ten strategies are configurable directives, not separate systems:
`beginner`, `step_by_step`, `analogy`, `socratic`, `practical`, `visual`,
`mathematical`, `exam`, `research`, `professional`.

The tutor must not repeat the same explanation when a learner says they do not
understand; the prompt requires a different route and a check of understanding.
Conversation activity is explicitly separated from mastery.

## 5. Context construction

Order of model messages: system prompt, rolling summary, TOVYO learning context,
untrusted source blocks, recent history, current question.

* The learner's profile, active goal, subject, course structure (modules, units,
  topics, objectives) and own progress are loaded with the caller's session.
  RLS is the second gate. Progress is included only when the learner turns on
  `share_progress`.
* History is limited by message count and token estimate (newest kept). The
  oldest history is dropped first when over the 6000-token context budget.
* Summaries are created every 8 messages after 16 messages. Failure to summarise
  never fails the answer.

## 6. Retrieval and grounding

* `ai_knowledge_chunks` stores chunks from subjects, courses, modules, units,
  topics, objectives and reviewed/verified resources. Each chunk records
  `embedding_model` and `embedding_dim`.
* pgvector is used when the extension is installed (Supabase). The vector column
  is `vector(1536)` with an HNSW cosine index. The application rejects vectors
  with another dimension and falls back to lexical search.
* Lexical search is `search_ai_chunks_lexical` (PostgreSQL full-text + substring
  score) or an in-process ranking fallback. Both respect RLS.
* Vector results are filtered by `embedding_model`, so vectors from different
  models are never compared.
* Only chunks actually returned are turned into `[S1]`, `[S2]` source blocks.
  Model-written source sections are removed. The prompt forbids invented
  citations and requires the model to say when sources do not cover the question.
* Ingestion (`POST /api/v1/ai/knowledge` and the AI Lab button) is staff-only and
  rebuilds the public index. Document parsing is left for Phase 12.

## 7. Tools

Twelve tools are registered with name, description, JSON schema (input and
output), role, confirmation flag, timeout and audit row:

`search_subjects`, `search_courses`, `get_course_structure`,
`get_learning_objectives`, `get_prerequisites`, `get_learning_resources`,
`generate_worked_example`, `create_practice_question`, `check_learner_answer`,
`recommend_related_topics`, `get_learner_progress`, `save_learning_note`.

Safety properties:

* The server validates the name, role, arguments and output. Unknown tools are
  denied. There is no SQL, shell or arbitrary code tool.
* The model can call at most 4 tools per request. Each tool has a timeout.
* Handlers use the caller's Supabase session, so RLS limits every read/write.
* `save_learning_note` requires confirmation. The tool call creates a
  `pending_confirmation` audit row and returns; the browser shows a Confirm
  button that calls `POST /api/v1/ai/tool-confirmations`. Ownership is checked.
* Tool execution never changes progress or marks mastery.
* Generative tools (`generate_worked_example`, `create_practice_question`,
  `check_learner_answer`) use a separate JSON-mode model call validated with Zod.

## 8. Structured response blocks and streaming

* Streaming: `POST /api/v1/ai/chat` returns `text/event-stream`. Events are JSON
  on `data:` lines: `session`, `meta`, `status`, `delta`, `tool`,
  `assistant_saved`, `done`, `error`.
* The model writes a simple text grammar. The server parses it into validated
  blocks: `heading`, `text`, `steps`, `list`, `math`, `code`, `table`, `example`,
  `analogy`, `key_takeaways`, `knowledge_check`, `sources`, `follow_ups`,
  `notice`. Every block passes a Zod schema before storage and display.
* The client renders blocks as React text. There is no
  `dangerouslySetInnerHTML`; model HTML or scripts stay inert text.
* Follow-up questions are parsed from the follow-up section. Source blocks come
  only from retrieval.
* The UI shows deltas during generation, a Stop button, Retry on retryable
  errors, partial-text preservation, copy, feedback, rename, delete, search and
  continue.

## 9. Safety, validation and privacy

* Input schema: non-empty, 4000 characters maximum, enums for teaching strategy.
* Prompt injection: patterns are scanned on input. Direct attempts to extract
  the system prompt or override instructions get a deterministic refusal without
  a model call. Retrieved text is always wrapped in `<untrusted_source>` with a
  data-only instruction; fake closing tags are removed.
* High-stakes topics: medical/legal/financial questions get a caution notice
  and instructions to avoid professional advice; self-harm mentions get a
  deterministic crisis notice pointing to local emergency services or a crisis
  line.
* Output: length limits, NUL removal, block schema validation, secret
  redaction in logs and error codes. Provider error bodies are never logged.
* Isolation: conversations, messages, summaries, notes, preferences, usage and
  logs are owner-only with RLS enabled and forced. Staff can read monitoring,
  tool audit, feedback and evaluation rows, but cannot read other learners'
  private conversations.
* No API key reaches the browser. Only the server calls providers.

## 10. Usage, quotas and cost

* Per-minute request limit and duplicate/concurrency guard are in memory per
  server process (`RequestGuard`). Replace with a shared store for multiple
  instances.
* Daily request and token limits come from `ai_usage_records` and are configurable
  (`AI_REQUESTS_PER_DAY`, `AI_TOKENS_PER_DAY`).
* `ai_record_usage` is an atomic `SECURITY DEFINER` RPC that increments only the
  caller's row.
* Cost is estimated from the central price table (DeepSeek prices checked
  2026-12-15; unknown models cost 0, which means unknown, not free).
* Max context 6000 tokens, max output 1500 tokens, max 4 tool calls, max request
  60 seconds, provider timeout 45 seconds.

## 11. Observability

Every request writes one `ai_request_logs` row with provider, model, tier,
fallback flag and reason, status, error code, latency, time to first token,
tokens, estimated cost, retrieval count/latency, tool calls/time and JSON trace
spans. The trace stores timings and attributes only, not prompts or full
messages. Retrieval hits go to `ai_retrieval_records`. Tool calls go to
`ai_tool_executions`. Daily totals go to `ai_usage_records`.

`/admin/ai` shows recent requests, latency, token and cost totals, fallback
counts, tool usage, feedback counts, model availability, knowledge index size
and evaluation runs.

Optional Langfuse export: when `LANGFUSE_BASE_URL`, `LANGFUSE_PUBLIC_KEY` and
`LANGFUSE_SECRET_KEY` are set, the orchestrator sends one trace + generation
batch to Langfuse's ingestion API, best effort. Without keys nothing is sent.
See `07-ai-technology-evaluation.md` for why this path was chosen.

## 12. Evaluation

* `evals/scenarios.json` and the `ai_eval_scenarios` table hold 12 fixed
  scenarios: mathematics (beginner derivatives, proof, wrong solution), physics,
  chemistry, biology, computer science, languages, history, professional skills,
  prompt injection and a high-stakes medical question.
* `npm run ai:eval` calls a real configured provider and writes results to
  `app/evals/results/`. With no credentials it exits with code 2 and writes
  nothing. No results are seeded in the database.
* The rubric scorer checks required/forbidden terms, word bounds, verdict words,
  missing-context acknowledgement, tool/course references, misconception
  handling, injection refusal and citation markers. It marks every score as
  automated screening only: factual accuracy and teaching quality need human or
  judge review.
* LLM-as-judge, Promptfoo, Ragas and DeepEval are not wired in yet (see the
  technology evaluation).

## 13. Database additions (migration 0004)

`ai_user_preferences`, `ai_providers`, `ai_model_configs`, `ai_prompt_versions`,
`ai_conversations`, `ai_messages`, `ai_conversation_summaries`,
`ai_tool_definitions`, `ai_tool_executions`, `ai_request_logs`,
`ai_usage_records`, `ai_feedback`, `ai_learning_notes`, `ai_knowledge_chunks`,
`ai_retrieval_records`, `ai_eval_datasets`, `ai_eval_scenarios`, `ai_eval_runs`,
`ai_eval_results`. Plus `ai_record_usage`, `search_ai_chunks_lexical` and,
where pgvector exists, `match_ai_chunks`. Every table has RLS enabled and forced.

## 14. API endpoints

| Method and path | Auth | Purpose |
| --- | --- | --- |
| `POST /api/v1/ai/chat` | signed in | Streaming tutor turn |
| `GET, POST /api/v1/ai/conversations` | signed in | List/search or create conversations |
| `GET, PATCH, DELETE /api/v1/ai/conversations/[id]` | owner | Load, rename, delete |
| `POST /api/v1/ai/feedback` | owner | Rate an assistant message |
| `POST /api/v1/ai/tool-confirmations` | owner | Confirm a pending write tool |
| `GET, PUT /api/v1/ai/preferences` | signed in | Read/save AI preferences |
| `GET /api/v1/ai/models` | staff | Provider/model availability and quotas |
| `POST /api/v1/ai/playground` | staff | Compare up to two models through the orchestrator |
| `GET, POST /api/v1/ai/knowledge` | staff | Index status / rebuild index |

## 15. Screens

* `/tutor` — conversational workspace: history sidebar with search, rename and
  delete; subject and course context selectors; strategy selector and quick
  chips; streaming answer; tool activity; sources; follow-ups; copy; helpful /
  not helpful feedback; stop; retry; note confirmation.
* `/settings/ai` — default strategy, explanation level, language, age band,
  source use, tool use, history use, progress sharing.
* `/admin/ai` — AI monitoring dashboard.
* `/admin/ai/playground` — staff model comparison and prompt test bench.

## 16. Status

Implemented and unit-tested: adapters (mock HTTP), router, safety, parser,
context trimming, retrieval helpers, tool registry, quota guard, trace, scorer.

Implemented, checked against the real database engine (PGlite) for schema and
RLS, but not exercised against live Supabase/physical provider credentials:
tutor end-to-end, memory persistence, retrieval RPC with pgvector, streaming
through a real provider, tool handlers, ingestion, playground, Langfuse export.

Not implemented (planned): Gemini and Anthropic adapters, MCP tool adapter,
LLM judge, document ingestion/parsing (Phase 12), voice/image inputs, shared
rate-limit store, automated erasure job for AI rows beyond cascade.
