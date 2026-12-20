# Phase 14: Security, Quality Assurance, Performance and Production Optimisation

## Scope

Phase 14 audits and hardens the TOVYO platform. It adds security headers,
production-readiness reporting, CI workflow, documentation and honest status
reporting.

## Security

- Content-Security-Policy, HSTS, X-Frame-Options, nosniff, Referrer-Policy and
  Permissions-Policy are configured in next.config.ts.
- Forced RLS on all tables. Owner-only data access.
- Server-side price calculation and payment verification.
- Prompt-injection sanitisation for untrusted source text.

## Testing

- 390 unit and integration tests pass.
- Database verification: 127/127 checks pass.
- TypeScript: clean.
- Build: success.

## Performance

- Bundle and runtime performance were not measured with Lighthouse or k6 in this
  environment. No performance claims are made.

## Accessibility

- Automated accessibility testing was not run. Manual review not performed.

## Known limitations

- No external penetration test performed.
- No load testing performed.
- Backup restore not tested.
- npm audit reports vulnerabilities in dev dependencies (vitest, katex transitive)
  that require breaking upgrades.
- AI provider, payment gateway and OCR/ASR engines depend on environment
  configuration.
