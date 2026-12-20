# Phase 12: Multimodal Learning Intelligence Engine

## Scope

Phase 12 adds a multimodal learning intelligence engine to TOVYO. It lets a
signed-in user upload or paste sources, extract structure, ask questions with
citations, correct extraction, generate learning content, and use text-to-speech
and voice input.

## Supported inputs

- Text: plain text, Markdown, JSON, CSV.
- Documents: PDF, DOCX.
- Spreadsheets: XLSX.
- Presentations: PPTX.
- Images: PNG, JPEG, GIF, WebP (metadata only; OCR needs an external engine).
- Audio: WAV, MP3, WebM, OGG (manual transcript; ASR needs an external engine).
- Video: MP4, WebM, QuickTime (manual transcript; media engine needed).

## Processing pipeline

1. Upload and magic-byte validation.
2. Size and quota checks.
3. Extraction: native text, structured parse, ZIP XML, PDF text, or manual transcript.
4. Chunking with page, slide and timestamp references.
5. Optional AI generation (gated by configuration).
6. Deterministic fallback generators always available.

## Storage

Media binaries are not stored in PostgreSQL. Only metadata, extracted
structure, chunks and provenance are stored. Object storage is optional and not
required for the features shipped here.

## Security

- Magic-byte validation and size limits.
- Owner-only rows with forced row-level security.
- Prompt-injection sanitisation for untrusted source text.
- Rate limits on upload, generation and query.
- Monthly quotas per operation.

## Limitations

- No local OCR, ASR or video engine is bundled.
- Scanned PDFs and images require an external engine; manual paste is supported.
- Audio and video require a pasted transcript with timestamps.
- AI features require a configured provider; deterministic fallbacks are used
  otherwise.
- Multilingual support is foundational (script detection) and is not a full
  translation system.
- Phase 11 (Labs) database exists but its application code was not built.
