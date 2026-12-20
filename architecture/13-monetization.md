# Phase 13: Monetization, Payments and Revenue Intelligence

## Scope

Phase 13 adds the commercial layer to TOVYO. It includes subscription plans,
entitlements, AI credit wallets, usage metering, cost tracking, payment
abstraction, checkout, coupons, referrals, organisations, invoices and a revenue
dashboard.

## Payment provider

Primary provider is selected by environment variables. Razorpay is used when
RAZORPAY_KEY_ID and RAZORPAY_KEY_SECRET are set. Cashfree is used when
CASHFREE_APP_ID and CASHFREE_SECRET_KEY are set. Otherwise a mock provider is
used for development and testing. No provider is hard-coded.

## Subscription states

pending, trialing, active, past_due, paused, cancelled, expired, failed.
Transitions are validated by a state machine.

## AI credit system

Each user has a credit wallet. Credits are added, debited, reserved and
released. Usage events record provider, model, tokens, cost and feature.
Failed operations do not consume credits unless policy says otherwise.

## Security

- Server-side price calculation from the plan catalogue.
- Webhook signature verification.
- Idempotent events and credit transactions.
- Owner-only rows with forced RLS.
- Admin-only revenue dashboard.

## Limitations

- No live payment gateway account is configured in this environment. Mock
  provider is used for tests.
- Indian GST and e-invoicing are not implemented; qualified tax review is
  required before production.
- OpenMeter and Lago were evaluated but not integrated; internal metering is
  used for initial scale.
