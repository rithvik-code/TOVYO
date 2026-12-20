# Phase 13 technology evaluation

## Dependencies added

None. Uses Node built-ins (crypto, fetch) and existing dependencies.

## Evaluated tools

- Razorpay SDKs: evaluated, REST API used directly to avoid new dependencies.
- Cashfree SDKs: evaluated, not integrated in first implementation.
- OpenMeter: Apache-2.0, evaluated for usage metering; not integrated.
- Lago: open-source billing; evaluated; not integrated.
- PostHog, Apache ECharts, Recharts: evaluated for analytics; existing UI used.

## Licence notes

All chosen tooling is either MIT/Apache-2.0 or a hosted service. No new
packages were installed.

## Infrastructure cost

Payment gateway fees apply per transaction. AI cost is tracked per usage event.
No additional infrastructure is required beyond PostgreSQL.
