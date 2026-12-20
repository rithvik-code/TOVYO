# Phase 12 technology evaluation

## Dependencies added

None. Phase 12 uses only Node built-ins (zlib, crypto) and existing project
dependencies.

## Evaluated open-source tools (not installed)

Tesseract, PaddleOCR, EasyOCR, docTR, Surya, Whisper, faster-whisper,
whisper.cpp, Vosk, Piper, Kokoro, Coqui TTS, FFmpeg, OpenCV, PyMuPDF,
PDF.js, Mammoth, Docling, Unstructured, python-pptx, openpyxl, librosa,
Silero VAD, LlamaIndex, Haystack, LiteLLM, Langfuse, Promptfoo, Playwright.
LiteParse licence is unverified.

## Licence notes

PyMuPDF is AGPL-3.0 or commercial. PDF.js is Apache-2.0. Whisper weights are
MIT. FFmpeg licence depends on build. Coqui TTS is MPL-2.0 and unmaintained.
Surya terms need review before commercial use.

## Infrastructure

PostgreSQL with row-level security, object storage optional, Next.js server
routes, browser SpeechSynthesis and Web Speech recognition with text fallback.
No paid APIs are required.

## Cost considerations

All extraction is deterministic and local. AI generation and queries use the
configured provider and are quota-limited. Text-to-speech uses the browser and
costs nothing.
