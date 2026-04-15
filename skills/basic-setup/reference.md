# Basic setup — Drizzle + Neon reference

Use when choosing drivers or debugging serverless connections.

For **tooling checks** (git, `gh`, `vercel`, Node, pnpm), see the main **“Before you start — verify tooling”** section in [SKILL.md](SKILL.md).

For **Neon region at provision time** (infer user location, pick closest `vercel integration add neon -m region=`), see **§3.0** in [SKILL.md](SKILL.md).

## Links

- [Drizzle: get started with Neon (new DB)](https://orm.drizzle.team/docs/get-started/neon-new)
- [Drizzle: connect Neon](https://orm.drizzle.team/docs/connect-neon) — `neon-http` vs WebSocket/serverless patterns.
- [Drizzle Kit config](https://orm.drizzle.team/docs/drizzle-config-file) — `dialect`, `schema`, `out`.
- [Drizzle Kit `generate`](https://orm.drizzle.team/docs/drizzle-kit-generate)
- [Drizzle Kit `migrate`](https://orm.drizzle.team/docs/drizzle-kit-migrate)
- [Neon serverless driver](https://github.com/neondatabase/serverless) — env vars and pooling notes.
- [AI SDK — agents overview](https://ai-sdk.dev/docs/agents)
- [AI SDK — Next.js App Router](https://ai-sdk.dev/docs/getting-started/nextjs-app-router)
- [Vercel AI Gateway — API Keys (dashboard)](https://vercel.com/d?to=%2F%5Bteam%5D%2F%7E%2Fai-gateway%2Fapi-keys&title=AI+Gateway+API+Keys)
- [Vercel AI Gateway — authentication](https://vercel.com/docs/ai-gateway/authentication)

## Migrations-only discipline

- **Source of truth**: TypeScript Drizzle schema in the repo → **`drizzle-kit generate`** → committed `.sql` + **`drizzle/meta/_journal.json`** and snapshots.
- **Apply to any database** (local, Neon preview, production): **`drizzle-kit migrate`** only — same files, same order.
- **Do not** use **`drizzle-kit push`** for environments that must match git — it skips migration history and causes drift between machines and deploys.
- **Do not** run one-off DDL in the Neon console (or `psql`) to “match” the app unless you immediately backport a **generate**d migration; otherwise the next teammate or deploy will be inconsistent.

## Practical notes

- **`migrate` / `generate`** run in **Node** with `DATABASE_URL` set; ensure `.env.local` is loaded (e.g. `import "dotenv/config"` at the top of `drizzle.config.ts`, or export vars in the shell before `pnpm db:migrate`).
- **Vercel** may provide multiple URLs (pooled vs direct). Pick the one Neon/Drizzle docs recommend for your deployment target; often pooled for serverless. Use that same URL for **`migrate`** when targeting that environment.
- After changing Better Auth plugins, re-run **`auth@latest generate`**, then **`pnpm db:generate`** and **`pnpm db:migrate`**, and commit all new migration artifacts before deploy.
