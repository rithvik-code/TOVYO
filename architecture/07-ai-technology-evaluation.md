# TOVYO AI technology evaluation — Phase 07

Question: which free and open-source AI tools should TOVYO use now, which should
it plan for, and which should it reject?

Criteria: problem solved, open-source status and licence, commercial use, paid
infrastructure, hardware needs, maintenance, integration complexity, and whether
TOVYO actually needs it. Licences and activity were reviewed on 2026-12-15; check
again before production adoption.

## Summary

| Need | Choice | Status in Phase 07 |
| --- | --- | --- |
| Local model runtime | Ollama | Integrated as optional provider |
| Cloud model access | DeepSeek (OpenAI-compatible API) | Integrated as primary provider |
| Other providers | Generic OpenAI-compatible adapter | Integrated |
| Other cloud providers | Gemini, Anthropic | Planned adapters, not implemented |
| Model gateway | LiteLLM | Rejected for now |
| Application framework | None (own TypeScript orchestrator) | Selected |
| Alternative frameworks | LlamaIndex, Haystack, LangGraph | Rejected for now, revisit triggers noted |
| Vector store | PostgreSQL + pgvector | SQL integrated; pgvector path conditional |
| Lexical retrieval | PostgreSQL full-text + in-process ranking | Integrated |
| Embeddings | Configurable provider (Ollama or OpenAI-compatible) | Integrated, optional |
| Reranker | None | Not needed at current corpus size |
| Observability | Own Postgres logs + traces; optional Langfuse export | Integrated |
| Evaluation | Own scenario runner and rubric scorer | Integrated |
| Evaluation frameworks | Promptfoo, Ragas, DeepEval | Evaluated, not integrated |
| Agent / tool protocol | Own tool registry | Integrated |
| MCP | Planned adapter | Not implemented |

## Model infrastructure

### Ollama — selected (optional local provider)
- Problem: run open models locally for development, privacy experiments, model
  comparison and zero API cost experiments.
- Licence: MIT. Commercial use permitted. No paid infrastructure.
- Hardware: consumer CPU/GPU; model size determines RAM/VRAM. The app detects an
  unreachable host or a missing model and reports "unavailable"; it does not
  assume every machine can run a model.
- Maintenance: active.
- Complexity: low. One NDJSON endpoint (`/api/chat`) and `/api/tags` detection.
- Needed? Yes for provider independence and local development. Integrated.

### DeepSeek API — selected (primary cloud provider)
- Problem: strong cloud models with a low price, JSON output, tool calls and SSE
  streaming through an OpenAI-compatible endpoint.
- Licence: proprietary hosted API, paid per token (not open source). Current
  models on 2026-12-15: `deepseek-flash`, `deepseek-v4-pro`; both names are
  environment configuration, not code.
- Cost: paid; prices are in `lib/ai/config.ts` (checked 2026-12-15). Off-peak is
  half price. Never assume it is free.
- Maintenance: active.
- Complexity: low. Implemented in `providers/openai-compatible.ts`.
- Needed? Yes as the initial cloud provider. The router and adapters avoid
  permanent dependence on it.

### Generic OpenAI-compatible adapter — selected
- Problem: support other hosted or self-hosted OpenAI-compatible endpoints
  without a new code path.
- Licence: our code. No dependency.
- Complexity: low; same adapter as DeepSeek without the `thinking` parameter.
- Needed? Yes for portability. Integrated.

### Hugging Face Transformers — rejected for now
- Problem: direct access to open models and embedding/reranking pipelines.
- Licence: Apache-2.0. Free. Requires Python, model downloads and GPU/CPU memory.
- Maintenance: active.
- Complexity: high for this stack; adds a Python service or heavy inference load.
- Needed? No. Ollama covers local experiments; a dedicated inference service can
  be added behind the provider interface if needed.

### LiteLLM — rejected for now
- Problem: one gateway in front of many providers, budgets, retries.
- Licence: MIT (open-source core; some enterprise features are commercial).
- Why not now: it is a Python proxy service. The current provider port, router,
  retry and cost tracking are small TypeScript modules inside the app. Adding a
  second service and network hop for two providers is unnecessary complexity.
- Revisit when: several teams need central keys, budgets and provider analytics.

## Frameworks and orchestration

### Own TypeScript orchestrator — selected
- Problem: a controlled, auditable workflow with hard limits (4 tool calls,
  60 s request, token budgets, confirmation gates).
- Licence: our code. No extra infrastructure.
- Needed? Yes; it keeps AI logic modular in the existing Next.js/TypeScript app.

### LlamaIndex (TypeScript) — rejected for now, integration point reserved
- Problem: document loaders, indexing, query engines, agents.
- Licence: MIT. Commercial use permitted. Free core; paid cloud is optional.
- Why not now: Phase 07 has structured learning content and one retrieval path.
  Its chunking and query code is small and already tested. Adding a framework now
  would wrap the same pgvector queries.
- Revisit trigger: Phase 12 document ingestion with many formats, parsers and
  multi-step query pipelines. The retrieval module boundary keeps this cheap.
- Maintenance: active.

### Haystack — rejected for now
- Problem: Python RAG/haystack pipelines.
- Licence: Apache-2.0. Free and self-hostable.
- Why not: Python service in an otherwise TypeScript app; current needs are met.
- Maintenance: active.

### LangGraph — rejected for now
- Problem: stateful multi-step agent workflows.
- Licence: MIT. Free; paid platform optional.
- Why not: Phase 07 deliberately forbids uncontrolled agents. The bounded tool
  loop is simpler and easier to audit.
- Revisit trigger: multi-step study-plan generation or exam workflows with
  branching state and resumable checkpoints.
- Maintenance: active.

## Retrieval and embeddings

### PostgreSQL + pgvector — selected where available
- Problem: store embeddings next to rows and filter with existing RLS and SQL.
- Licence: PostgreSQL Licence (pgvector). Free, open source.
- Infrastructure: included with Supabase. No second vector database.
- Hardware: HNSW index should fit in RAM; fine at current scale.
- Complexity: low. The migration installs the extension when possible and keeps
  a lexical-only path otherwise (local PGlite has no pgvector).
- Maintenance: active.
- Needed? Yes; matches the Phase 02 architecture and keeps one permission model.

### Embeddings through a configurable provider — selected (optional)
- Problem: semantic retrieval.
- Options: Ollama embedding model (default `nomic-embed-text`) or an
  OpenAI-compatible `/embeddings` endpoint. Licences depend on the model and
  endpoint; verify each model card before commercial use.
- Constraint: the column is `vector(1536)`. Other dimensions are rejected and
  logged, not silently truncated. Every stored chunk records `embedding_model`
  and `embedding_dim`; vector search filters by model.
- Cost/hardware: local embeddings use local CPU/GPU; hosted embeddings are paid.
- Needed? Nice to have. Without them, lexical retrieval works.

### Reranking models — rejected for now
- Problem: reorder retrieved chunks for better precision.
- Why not: small curated corpus and a 6-chunk limit; a reranker would add
  latency and another model dependency. Revisit when retrieval precision is
  measurably poor.

## Observability

### Own Postgres logs and traces + optional Langfuse export — selected
- Problem: see provider, model, latency, time to first token, tokens, cost,
  retrieval, tools, errors, fallbacks and feedback.
- Licence of Langfuse: MIT for the open-source core; enterprise features are
  commercial. Self-hosting is free; Langfuse Cloud has paid tiers.
- Why this shape: `ai_request_logs` with JSON trace spans and admin dashboard
  works with no extra service. When Langfuse keys are present, the same request
  is exported through the public ingestion API. No SDK dependency was added.
- Complexity: low. Hardware: none unless self-hosting Langfuse.
- Needed? Core logging is essential and implemented. Langfuse is optional.
- Maintenance: active.

### OpenTelemetry — not integrated
- Problem: standard traces/metrics across services.
- Licence: Apache-2.0, free. Why not now: one web app, one database; JSON spans
  and request logs cover Phase 07. Revisit when a worker service is added
  (Phase 12 ingestion) so traces cross process boundaries.

## Evaluation

### Own scenario runner + rubric scorer — selected
- Problem: repeatable checks with real provider calls and no fake results.
- Licence: our code. Free.
- What it covers: 12 fixed multi-subject and safety scenarios, automated rubric
  checks, latency and token recording. It labels itself screening only.
- Why this shape: zero dependencies, runs with the existing Node toolchain, and
  clearly separates automated checks from human review.

### Promptfoo — not integrated now
- Problem: prompt/model matrix testing, assertions and comparison UI.
- Licence: MIT. Free/open source; cloud offering optional.
- Why not now: needs Node CLI setup and its own config/test files; the current
  scenario set is small. It is a good next step for prompt regression tests when
  the prompt set grows.
- Maintenance: active.

### Ragas — not integrated now
- Problem: reference-free RAG metrics (faithfulness, context relevance, answer
  relevance).
- Licence: Apache-2.0. Free; needs Python and usually a judge model (cost).
- Why not now: no Python service in the stack; judge-based scores cost tokens
  and need calibration. Documented as a planned add-on for retrieval quality.
- Maintenance: active.

### DeepEval — not integrated now
- Problem: LLM evaluation framework with metrics, datasets and CI integration.
- Licence: Apache-2.0. Free; Python; judge-model costs.
- Why not now: same reasons as Ragas; our rubric runner covers the basics.
- Maintenance: active.

### LLM-as-judge — not implemented
- Needs a separated judge prompt, cost budget and calibration against human
  scores. Not faked or claimed in Phase 07.

## Agent integrations

### Own tool registry — selected
- Problem: safe educational tools with validation, permissions, timeouts,
  confirmation and audit.
- Licence: our code. Free.
- Needed? Yes. The model requests tools; the server executes them with the
  caller's session.

### Model Context Protocol (MCP) — planned, not implemented
- Problem: connect external, compatible tool servers with one protocol.
- Licence: specification and reference SDKs are open (MIT for official SDKs);
  third-party servers vary. Free/self-hosted in most cases.
- Why not now: no external tool server is needed yet, and connecting arbitrary
  servers would widen the attack surface before the internal tool boundary is
  proven in production.
- Preparation: every tool already declares a name, description, input schema,
  output schema, permission, timeout and confirmation need. That maps cleanly to
  MCP tools later. Remote MCP calls will stay server-side with an allow-list.

## Cost notes

| Item | Cost |
| --- | --- |
| Next.js modules, tool registry, router, retriever, evaluator | Free (our code) |
| Ollama and local models | Free software; hardware and electricity are real costs |
| DeepSeek API | Paid per token; see central price table |
| Hosted embeddings (if chosen) | Paid per token by the provider |
| Langfuse export | Free when self-hosted or within free cloud tier; paid otherwise |
| pgvector on Supabase | Included in the database plan |

## Rejected anti-patterns

* A dedicated vector database: adds a second permission model and sync problem.
* A Python microservice for orchestration: not needed for the current workflow.
* Paid evaluation or observability SaaS as a hard dependency: optional exports
  only.
* Framework-first adoption: frameworks are added only when a measured problem
  justifies them.
