# Testing tools

## Lighthouse (performance)
1. Start the app: `npm run dev`.
2. Run: `npm run test:lighthouse`.
3. Open `lighthouse-report.html`.

## axe (accessibility)
1. Start the app.
2. Run: `npm run test:axe`.

## k6 (load)
1. Install k6 from https://k6.io (free).
2. Start the app.
3. Run: `npm run test:k6` with BASE_URL set if needed.
