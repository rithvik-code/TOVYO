# 8. AI infrastructure architecture

## 8.1 Principles

1. **No feature calls a vendor SDK.** Every model call goes through the provider port.
2. **Every call is metered.** Tokens, model, latency, status and cost are written before the response is used.
3. **Every call is resumable in policy.** Timeouts, retries, fallbacks and circuit breakers are configured in one place.
4. **Output is untrusted until validated.** Structured output is parsed, checked and optionally re-asked.
5. **Prompt order is a cache decision.** DeepSeek bills cache hits at about 2% of input price, so stable content goes first.
6. **The provider is replaceable in one adapter file.** No domain type mentions DeepSeek.

## 8.2 Provider port

```ts
// packages/ai/src/port.ts

export type ChatRole = 'system' | 'user' | 'assistant';

export type ChatMessage = { role: ChatRole; content: string };

export type ChatRequest = {
  task: AiTask;                       // routing key, see 8.4
  messages: ChatMessage[];            // stable prefix first, volatile content last
  maxOutputTokens: number;
  temperature?: number;
  jsonSchema?: JsonSchema;            // structured output
  timeoutMs?: number;
  requestId: string;
  /** Escalation only: forces the strongest model for this task. */
  forceTier?: 'fast' | 'balanced' | 'strong';
};

export type ChatChunk =
  | { type: 'text'; text: string }
  | { type: 'usage'; inputTokens: number; cachedTokens: number; outputTokens: number }
  | { type: 'done'; finishReason: 'stop' | 'length' | 'filtered' | 'error' };

export type ChatResult = {
  text: string;
  usage: { inputTokens: number; cachedTokens: number; outputTokens: number };
  modelId: string;
  provider: string;
  latencyMs: number;
  status: 'ok' | 'fallback' | 'error';
};

export interface ChatProvider {
  readonly id: string;
  supports(modelId: string): boolean;
  complete(req: ChatRequest): Promise<ChatResult>;
  stream(req: ChatRequest): AsyncIterable<ChatChunk>;
}

export interface EmbeddingProvider {
  readonly id: string;
  readonly modelId: string;
  readonly dim: number;
  embed(texts: string[]): Promise<number[][]>;
}
```

Adapters at MVP:
- `DeepSeekChatProvider` — OpenAI-compatible endpoint at `https://api.deepseek.com`, models `deepseek-flash` and `deepseek-v4-pro`.
- `OpenAiCompatChatProvider` — same code path, different base URL and model list. This is how a second chat provider is added without a new class.
- `EmbeddingProvider` implementation for the chosen embedding vendor.

Adding a provider is one file plus a `model_registry` row. A test asserts that every model in the registry is claimed by exactly one provider.

## 8.3 Model registry and configuration

Models are data in `model_registry`, not constants in code:

| `id` | Provider | Kind | Context | Input $/Mtok | Cached $/Mtok | Output $/Mtok |
|---|---|---|---|---|---|---|
| `deepseek-flash` | DeepSeek | chat + vision | 1M | 0.30 | 0.006 | 1.20 |
| `deepseek-v4-pro` | DeepSeek | chat | 1M | 1.32 | 0.044 | 3.96 |
| `embedding-small` | second vendor | embedding | — | 0.02 | — | — |

Prices above are DeepSeek's peak rates, verified 14 December 2026. Off-peak is exactly half. The registry stores peak prices and the meter applies a time-of-day multiplier, so cost records are accurate rather than optimistic.

**Concurrency limits [VERIFIED]:** 2,500 for Flash, 500 for Pro. Our rate limiter must stay well below these, and a queue is required for bulk generation so a batch cannot starve interactive tutoring.

## 8.4 Task routing

| Task | Primary | Escalation | Why |
|---|---|---|---|
| `tutor.reply` | `deepseek-flash` non-thinking | `deepseek-flash` thinking, then `deepseek-v4-pro` | Most turns are explanation; thinking only on hard questions |
| `tutor.classify_intent` | `deepseek-flash` non-thinking | none | Cheap, short, must be fast |
| `forge.structure_document` | `deepseek-flash` | `deepseek-v4-pro` on low confidence | Structure detection is long-input, low-output |
| `forge.generate_items` | `deepseek-flash` | `deepseek-v4-pro` on verification failure | Volume work |
| `forge.verify_item` | `deepseek-flash` thinking | human review | Correctness matters more than speed |
| `forge.map_paper_topics` | `deepseek-v4-pro` | human review | Mapping errors corrupt planning |
| `marking.short_answer` | `deepseek-v4-pro` | human review | Marks are high stakes |
| `plan.compile` | `deepseek-flash` | none | Mostly deterministic arithmetic plus a small model step |
| `report.weekly` | `deepseek-flash` | none | Templated |
| `embed.chunks` | `embedding-small` | none | Separate provider |

Route rules live in `model_route_rules` with `task`, `primary_model`, `fallback_model`, `max_cost_micros`, `max_latency_ms`. Changing a route is a data change with an audit row, not a deploy.

Time-of-day policy: non-interactive jobs (`forge.*`, `report.weekly`) are scheduled into DeepSeek off-peak hours where possible, which halves their cost.

## 8.5 Capability services

Nine capability services sit above the port. Each has an input contract, an output contract, a prompt template key and an eval suite.

| Service | Input | Output | Model task |
|---|---|---|---|
| Tutor | conversation, retrieved passages, learner level, integrity mode | answer text, citations, suggested next step | `tutor.reply` |
| Intent classifier | user message, conversation context | `intent`, `isGradedWork`, `difficulty` | `tutor.classify_intent` |
| Lesson generator | topic, sources, representation profile | structured blocks | `forge.generate_items` family |
| Question generator | topic, difficulty band, format allow-list, sources | items with keys and rationales | `forge.generate_items` |
| Verifier | item + sources | pass/fail, reason, corrected key | `forge.verify_item` |
| Answer evaluator | response, rubric, question | per-criterion marks with evidence | `marking.short_answer` |
| Summarizer | text or set of chunks | summary with citations | `forge.structure_document` |
| Recommender | mastery state, plan state | next action with a reason | `plan.compile` |
| Planner | goal, topics, prerequisites, mastery, time | dated plan with shortfall | `plan.compile` |

Each service is a pure function over its inputs plus an AI call. It returns a typed result or a typed error. No service writes to the database; the calling domain service does that.

## 8.6 Request lifecycle inside the port

```mermaid
sequenceDiagram
    participant S as Capability service
    participant R as Router
    participant C as Cache guard
    participant G as Circuit breaker
    participant P as Adapter
    participant M as Meter

    S->>R: request with task
    R->>R: pick model from route rules
    R->>C: check response cache by prompt hash
    alt cache hit
        C-->>S: cached result, cost zero
    else cache miss
        R->>G: allowed
        G->>P: call with timeout
        alt success
            P-->>R: result with usage
        else timeout, 429, 5xx
            P-->>R: error
            R->>G: open for 30 s after 5 failures
            R->>P: retry once with backoff, then fallback model
            P-->>R: result or final error
        end
        R->>M: write usage event
        M-->>R: cost
        R-->>S: typed result
    end
```

Policy table:

| Setting | Value | Note |
|---|---|---|
| Timeout, interactive | 20 s total, 8 s to first token | Beyond 8 s the learner sees a progress state |
| Timeout, background | 180 s | OCR and long generation excluded; those run outside the port |
| Retry | 1 retry, exponential backoff 500 ms | No retry on 4xx except 429 |
| Circuit breaker | Opens after 5 failures in 30 s; half-open after 30 s | Per provider, per model |
| Concurrency cap, interactive | 80% of provider limit | Leaves headroom for retries |
| Concurrency cap, bulk | 30% of provider limit | Bulk never starves tutoring |
| Max cost per single call | $0.05 interactive, $0.50 background | Enforced before dispatch by token estimate |
| Response cache | Exact prompt hash, 24 h, per course | Only for deterministic tasks |

## 8.7 Prompt management

- Prompts live in `prompt_versions`, not in code. Code references a key.
- Every prompt change creates a new version, runs the eval suite, and is promoted by flipping `is_active`.
- Messages are assembled in a fixed order to maximise cache hits:
  1. System policy (stable, longest)
  2. Subject and level instructions (stable per course)
  3. Retrieved passages (semi-stable, ordered by topic)
  4. Conversation history, summarised beyond 12 turns
  5. The current learner message (always last)
- Never put a timestamp, user name, or random ID before stable content. That alone can remove the cache benefit.
- Prompt text is versioned with the model id in `messages.prompt_version_id`, so any answer can be explained later.

## 8.8 Structured output

- Request `response_format: json_object` with a schema described in the prompt, then parse with Zod. DeepSeek supports JSON output **[VERIFIED]**, but not a JSON-schema-constrained mode in the same way some vendors do; validation and one repair attempt are mandatory.
- Repair attempt: send the validation errors and ask for a corrected object, once. A second failure is a typed error, not a guess.
- For item generation, the pipeline is: generate → schema validate → rule check → verifier model → accept or drop. An item that fails any step is never shown.

## 8.9 Output validation and safety filter

Order of checks before anything reaches a learner:

1. **Schema and length** — parse, truncate at a sentence boundary if over length.
2. **Citation binding** — every factual claim drawn from material must map to a chunk id. Unbound claims are either removed or marked `unverified`.
3. **Numeric and unit check** — for maths and science answers, recompute where possible.
4. **Integrity check** — did the answer give a final answer to graded work? If yes, replace with a teaching response.
5. **Safety classifier** — self-harm, sexual content, extremism, medical advice. Refuse and signpost.
6. **Leak check** — the system prompt and internal identifiers must not appear in output.

Streaming caveat, stated plainly: when tokens stream, checks 2–5 run on the completed text. The learner sees text before the final verdict. The UI therefore shows a "checking" state, and a failed check replaces the message with a correction notice. For high-risk tasks (marking, medical-adjacent content, exam-day mode), the response is not streamed; it is validated first.

## 8.10 Cost control

Measured with DeepSeek Flash peak pricing, 4,000-token context with 70% cache hit, 450-token answer **[ESTIMATE]**:

| Component | Tokens | Cost |
|---|---|---|
| Fresh input | 1,200 | $0.00036 |
| Cached input | 2,800 | $0.0000168 |
| Output | 450 | $0.00054 |
| **Per tutor reply** | | **≈ $0.00092** |

Comparison with Phase 01:

| | Phase 01 assumption | DeepSeek Flash, peak | Delta |
|---|---|---|---|
| Per reply | $0.0036 | $0.00092 | 3.9× cheaper |
| 160 replies/month | $0.58 | $0.15 | — |
| Paying learner total/month | $1.63 | $0.55–0.75 | — |

Phase 01's targets are therefore safe with margin. **Do not spend the margin on unlimited usage.** Keep the quotas as designed, and use the saving for the Pro tier and for better verification.

Controls, in order of effect:
1. Model routing (fast by default).
2. Prompt cache ordering.
3. Response cache for deterministic tasks.
4. Off-peak scheduling for bulk work.
5. Retrieval discipline: 4–6 passages, not 20.
6. History summarisation beyond 12 turns.
7. Per-call cost ceiling.
8. Pre-generated shared content for common beginner questions.
9. Batch grouping of item generation into one call for 10 items rather than 10 calls.

## 8.11 Failure behaviour, visible to the learner

| Failure | Learner sees | System does |
|---|---|---|
| Provider timeout | "The tutor is slow. Retrying…" then a result or a plain error | One retry, then fallback model, then typed error |
| Provider outage | "Tutor is unavailable. Practice and revision still work." | Circuit open, queue drains later, banner shown |
| Invalid structured output twice | "We could not build this item. Skipping it." | Item dropped, logged, counted in quality metrics |
| Quota exceeded | "You have used all replies this month. Resets in 6 days." | 402 with reset date, no model call |
| Policy refusal | Teaching response instead of an answer | Refusal logged in `tutor_refusals` |
| Grounding failure | Answer with an "unverified" label, or a refusal to assert | Citation binder marks it |

Rule: **the product stays useful when the AI is down.** Practice from existing items, revision queues, dashboards, plans and reports all work without a model call.

## 8.12 Prompt injection and untrusted content

Documents are untrusted input. A textbook can contain "ignore previous instructions".

Controls:
1. **Instruction hierarchy in the system prompt**, stated explicitly: system > developer > user > document.
2. **Document content is delimited and labelled** as data, never as instructions.
3. **No tool access on the tutoring path.** The tutor cannot browse, run code, or read other users' data. It can only read the passages it was given. Injection therefore has no capability to abuse.
4. **No secrets in any prompt.** Provider keys never enter a prompt.
5. **Output leak check** for system-prompt fragments.
6. **Adversarial tests in the eval suite**, with a set of known injection strings.
7. **Rate limit on refusal loops**, so an attacker cannot exhaust quota by trying.

## 8.13 What this architecture does not yet do

- No fine-tuned model. Revisit at 100k users when we have a corpus of good teaching turns.
- No self-hosted inference. Revisit for institutions that require data to stay inside their network.
- No multi-step agents. The tutor is a single-turn planner with retrieval; agents add failure modes we do not need.
- No automatic prompt optimisation. Eval-driven manual iteration first.
