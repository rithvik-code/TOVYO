# 9. Knowledge retrieval and document processing

## 9.1 Why this is the product, not plumbing

Phase 01's core claim is that TOVYO teaches from the learner's own material and cites it. If ingest fails on a scanned textbook, or retrieval returns the wrong page, the claim is false. This pipeline gets the most test coverage of any part of the system.

## 9.2 Supported formats and limits

| Format | MVP | Notes |
|---|---|---|
| PDF, text-based | Yes | Primary format |
| PDF, scanned | Yes, with OCR | Slower; quality reported to the learner |
| DOCX | Yes | Headings map to structure |
| PPTX | Yes | Slide titles become headings; notes included |
| TXT, MD | Yes | Trivial |
| Images (JPG, PNG, WebP) | Yes, single page | OCR path; used for photos of problems (V1 UI) |
| CSV, XLSX | V1 | Tables only, no maths |
| EPUB | V1 | Chapter structure |
| Audio, video | V2 | Transcription path, separate pipeline |

Limits by plan: documents per course, pages per month, max file size 50 MB, max pages per document 600. Limits are enforced before a signed upload URL is issued.

## 9.3 The pipeline, step by step

```mermaid
flowchart TD
    A[1 Upload request] --> B[2 Validate type and quota]
    B --> C[3 Signed upload URL]
    C --> D[4 Direct upload to storage]
    D --> E[5 Enqueue job]
    E --> F[6 Download and checksum]
    F --> G[7 Malware scan]
    G --> H{Clean}
    H -- no --> Q1[Quarantine and notify]
    H -- yes --> I[8 Extract text]
    I --> J{Text layer}
    J -- no --> K[9 OCR]
    J -- yes --> L[10 Classify document]
    K --> L
    L --> M[11 Extract structure]
    M --> N[12 Chunk]
    N --> O[13 Generate metadata]
    O --> P[14 Embed]
    P --> R[15 Store vectors]
    R --> S[16 Quality checks]
    S --> T[17 Ready, topic map draft]
```

| # | Step | Detail | Failure handling |
|---|---|---|---|
| 1 | Upload request | `POST /documents/upload-url` with filename, size, mime | 400 with a specific reason |
| 2 | Validate | MIME sniff, extension allow-list, size, plan quota, page estimate | 413 or 402 with quota and reset date |
| 3 | Signed URL | 10-minute expiry, single object key, content-length range | Expired URL is reissued on request |
| 4 | Direct upload | Browser uploads straight to storage; the API never proxies 50 MB | Client retries with resume |
| 5 | Enqueue | `document.ingest` with idempotency key `sha256(documentId)` | Duplicate enqueue is a no-op |
| 6 | Download | Worker streams to temp disk; computes sha256 | Mismatch → mark `failed`, keep the object |
| 7 | Scan | ClamAV in the worker; macros stripped from office files | Quarantine, tell the learner, keep a flag for staff |
| 8 | Extract | PDF.js text layer, mammoth for DOCX, python-pptx for PPTX | Per-page extraction; partial success allowed |
| 9 | OCR | Tesseract-class engine on pages with under 100 characters; layout-aware pipeline for tables | Confidence stored per page; low confidence flagged |
| 10 | Classify | Syllabus, past paper, textbook, notes, other | Low confidence asks the learner to confirm |
| 11 | Structure | Headings, page numbers, figures, tables, formula blocks | Fallback: fixed-window pages with heading heuristics |
| 12 | Chunk | See §9.4 | — |
| 13 | Metadata | Language, subject guess, topic hints, `token_count` | — |
| 14 | Embed | Batches of 64, retry per batch | Embedding outage leaves chunks `pending_embedding` |
| 15 | Store | `chunk_embeddings` with model and dim | Re-embed job exists from day one |
| 16 | Quality | Chunk length distribution, duplicate ratio, empty-page ratio, OCR confidence | Below threshold → `ready_with_warnings`, shown to the learner |
| 17 | Topic map | Separate job builds a draft topic map | Learner confirms or edits |

## 9.4 Chunking strategy

One chunk = one idea, within one page where possible.

| Rule | Value | Reason |
|---|---|---|
| Target size | 400–600 tokens | Enough context, still precise enough to cite |
| Max size | 800 tokens | Beyond this, retrieval precision drops |
| Min size | 60 tokens | Smaller chunks are merged with a neighbour |
| Overlap | 60 tokens, only across a page boundary | Prevents split definitions |
| Split priority | heading → paragraph → sentence | Never split mid-formula |
| Page binding | Every chunk stores `page_start`, `page_end` | Required for citations |
| Kind | `text`, `table`, `formula`, `figure_caption`, `heading` | Tables are chunked by row groups, not by characters |
| Formula | Formula blocks stored as LaTeX with surrounding sentence | Numeric retrieval needs the expression |
| Tables | Converted to markdown plus a plain-text description | Enables both display and retrieval |

Each chunk keeps `metadata` with `heading_path`, `char_range`, `level`, `ocr_confidence`. The heading path is prepended to the text at embedding time ("Chapter 4 > Convolution > Properties") so a chunk carries its context.

## 9.5 Handling hard inputs

| Input | Problem | Approach |
|---|---|---|
| 400-page textbook | Cost and time | Page-range ingest; embed on demand per chapter; hard cap with a clear message |
| Scanned textbook | No text layer | OCR with layout detection; report confidence; allow the learner to flag bad pages |
| Two-column papers | Reading order breaks | Column detection from layout; fall back to page-level heuristics |
| Tables | Meaning lost as plain text | Structured extraction, markdown render, table chunk kind |
| Mathematical formulas | Symbols mangled | LaTeX detection first; OCR math mode second; keep an image asset as a fallback |
| Diagrams | Text lost | Caption plus generated alt text, stored as `document_assets`; alt text is generated then marked as generated |
| Corrupted file | Crash risk | Catch per page; never fail the whole document for one page |
| Duplicate upload | Wasted cost | `unique(owner_user_id, sha256)`; show "already uploaded" with a link |
| Unsupported type | Confusion | Reject at step 2 with the supported list |
| Encrypted PDF | Silent failure | Detect and ask for a decrypted copy |
| Huge single page image | Memory | Tile and OCR per tile |

## 9.6 Retrieval

**Hybrid retrieval**, not vector-only. Vector search alone misses exact identifiers, function names and numbers.

```mermaid
flowchart LR
    Q[Query] --> N[Rewrite and expand]
    N --> V[Vector search top 40]
    N --> F[Full-text search top 40]
    V --> RR[Reciprocal rank fusion]
    F --> RR
    RR --> D[Diversity filter by page and doc]
    D --> X[Optional cross-encoder rerank top 20]
    X --> C[Context assembly 4 to 6 passages]
    C --> P[Prompt with citation ids]
```

| Setting | Value |
|---|---|
| Vector candidates | 40, `ef_search = 100`, iterative scan relaxed order |
| FTS candidates | 40, `websearch_to_tsquery('simple', ...)` |
| Fusion | RRF with k = 60 |
| Rerank | Optional at MVP; enabled when the eval set shows a gain |
| Final passages | 4–6, max 3,000 tokens total |
| Filters | Always `course_id`; optionally `document_version_id` |
| Cache | Query hash → chunk ids, 1 hour, invalidated on document change |

Query rewrite rules: expand abbreviations from the course glossary, keep the learner's wording in the rewritten query, and never invent a topic that is not in the course.

## 9.7 Context construction

The prompt carries passages as numbered blocks:

```
[P1] page 42, "Signals and Systems, lecture 6"
...text...

[P2] page 43 ...
```

The model must reference `[P1]` style markers. A post-processor converts markers into UI citations with page numbers. A claim without a marker is suspect; the binder checks sentence-level overlap with the cited chunk and marks it `unverified` if the overlap is weak.

Context budget: system prompt 800 tokens, course instructions 200, passages 3,000, history 800, question 200. Total ≈ 5,000. This is well inside a 1M-token window and it keeps cost predictable.

## 9.8 Permission enforcement on retrieval

Three separate barriers, because a retrieval leak is the worst possible bug:

1. **Application layer** — every query is built with `courseId` from the principal's access check, never from the request body alone.
2. **RLS** — `document_chunks` and `chunk_embeddings` are restricted to `owner_user_id = app.uid()`, or to staff.
3. **Retrieval service scoping** — the vector query includes `owner_user_id` as an explicit filter *and* relies on RLS. Defence in depth, and a test asserts that user B gets zero rows for user A's course even with a forged course id.

Cached retrieval results are keyed by `(user_id, course_id, query_hash)`. A cache key without `user_id` would be a data leak.

## 9.9 Quality evaluation

Run on every ingest and weekly across the corpus:

| Check | Threshold | Action |
|---|---|---|
| Mean chunk tokens | 250–700 | Warn |
| Duplicate chunk ratio | < 5% | Drop duplicates |
| Empty pages | < 10% | Warn, suggest re-upload |
| OCR confidence mean | > 0.85 | Warn |
| Embedding coverage | 100% | Re-embed job |
| Retrieval hit rate on a golden set | > 80% top-5 | Tune chunking or rerank |
| Citation validity | > 95% of citations point to a passage that supports the claim | Flag for review |

The golden set: 100 question-answer pairs per launch exam, written by a human, with the correct page as ground truth. It is the single most useful quality asset in the company and should be built during Phase 03, before launch.

## 9.10 Cost of ingest

Per 100 pages, DeepSeek Flash plus embedding **[ESTIMATE]**:

| Step | Cost |
|---|---|
| OCR (worker CPU, amortised) | $0.00–0.02 |
| Structure detection, 60k in / 6k out | $0.03 |
| Item and lesson generation, 12k out | $0.02 |
| Embeddings, 60k tokens | $0.0012 |
| **Total per 100 pages** | **≈ $0.05–0.08** |

This is well below Phase 01's $0.25 assumption. Keep the quota anyway; the saving pays for verification passes, which matter more than headroom.

## 9.11 Known weaknesses

1. **OCR quality on poor scans is the top support burden.** Mitigation: confidence display, page-level retry, and a plain "this page did not read well" message instead of silent failure.
2. **Table extraction is unreliable across PDF generators.** MVP accepts imperfection and marks tables as best-effort.
3. **Maths OCR is a separate problem** and is not solved at MVP. We accept LaTeX, typed formulas, and figures; handwritten maths recognition is V3.
4. **A single 400-page book can cost more than a user's monthly revenue** if generation runs over every chapter. Hence page ranges and on-demand chapter generation.
5. **Retrieval quality depends on the query rewrite, which uses a model.** A bad rewrite silently degrades answers. The golden set catches regressions.
