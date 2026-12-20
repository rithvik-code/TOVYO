# TOVYO

From what you know to what you must prove.

## Quick start

```bash
cd app
npm install
cp .env.example .env.local
# Fill in .env.local
npm run dev
```

## Checks

```bash
npm run db:verify
npx tsc --noEmit
npm run lint
npm run build
npx vitest run
```

## Documentation

See `architecture/` and `docs/`.
