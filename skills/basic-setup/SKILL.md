---
name: basic-setup
description: Verifies git, GitHub CLI, Vercel CLI, Node, and pnpm first (with user-facing install/login steps if missing), then bootstraps a Next.js app with GitHub repo, Vercel+Git, Neon via Marketplace CLI (before Neon provisioning, infer the user's geographic location—e.g. ipinfo.io JSON or explicit override—and pass the closest Neon region via vercel integration metadata `-m region=`; never assume a fixed region). Drizzle + drizzle-kit (generate/migrate only—no push or ad-hoc DDL; commit SQL + meta), Better Auth, minimal landing and dashboard; optional Vercel AI SDK and user-created AI Gateway key. Use for "basic-setup", greenfield full-stack setup, or sharing the same workflow across machines.
---

# Basic setup (GitHub → Vercel → Neon → Drizzle → Better Auth [→ optional AI SDK])

End-to-end workflow for a new app directory. **Shell**: use **zsh** (user preference: `/opt/homebrew/bin/zsh -c '...'`). **Package manager**: **pnpm** / **pnpx**.

**Naming note**: Repository creation uses the **GitHub CLI `gh`**. Do not confuse with **GHCR** (GitHub Container Registry, `ghcr.io`).

## Documentation links (official)

Use these when verifying APIs or copy-pasting patterns:

| Topic                                  | URL                                                       |
| -------------------------------------- | --------------------------------------------------------- |
| Better Auth — installation             | https://better-auth.com/docs/installation                 |
| Better Auth — Drizzle adapter          | https://better-auth.com/docs/adapters/drizzle             |
| Better Auth — Next.js                  | https://better-auth.com/docs/integrations/next            |
| Drizzle — Neon (new DB)                | https://orm.drizzle.team/docs/get-started/neon-new        |
| Drizzle Kit — `generate`               | https://orm.drizzle.team/docs/drizzle-kit-generate        |
| Drizzle Kit — `migrate`                | https://orm.drizzle.team/docs/drizzle-kit-migrate         |
| Drizzle Kit — config file              | https://orm.drizzle.team/docs/drizzle-config-file         |
| AI SDK — coding agents                 | https://ai-sdk.dev/docs/agents                            |
| AI SDK — building agents               | https://ai-sdk.dev/docs/agents/building-agents            |
| AI SDK — workflow patterns             | https://ai-sdk.dev/docs/agents/workflows                  |
| AI SDK — Next.js App Router quickstart | https://ai-sdk.dev/docs/getting-started/nextjs-app-router |

## Before you start — verify tooling (shareable)

**Run this first on every machine.** This skill is meant to be **shared**; do not assume GitHub CLI, Vercel CLI, or logins exist. **If any check fails, stop** the automated workflow and **tell the user exactly what to install or run**, using the “If missing / not logged in” bullets below. Only continue after they confirm (or re-run checks successfully).

### Quick compound check (optional)

```bash
git --version && gh auth status && vercel whoami && node --version && pnpm --version
```

Interpret each line; if a command is “not found” or exits non-zero, handle that tool below.

### 1. Git

| Check        | `git --version` |
| ------------ | --------------- |
| If missing   | **User:** Install [Git](https://git-scm.com/downloads). **macOS:** `xcode-select --install` (Command Line Tools) or `brew install git`. **Windows:** use the Git for Windows installer. |

### 2. GitHub CLI (`gh`)

| Check           | `gh --version` then `gh auth status` (must show logged in to `github.com`) |
| --------------- | -------------------------------------------------------------------------- |
| If CLI missing  | **User:** Install from [cli.github.com](https://cli.github.com/) — e.g. **macOS:** `brew install gh`. |
| If not logged in | **User:** Run `gh auth login` — choose GitHub.com, preferred protocol (HTTPS recommended), and authenticate via browser or token. Docs: [GitHub CLI manual](https://cli.github.com/manual/gh_auth_login). |

Repo operations (`gh repo create`, etc.) require a valid `gh` session.

### 3. Vercel CLI

| Check            | `vercel --version` (or `pnpx vercel@latest --version` if global CLI absent) then `vercel whoami` |
| ---------------- | ------------------------------------------------------------------------------------------------ |
| If CLI missing   | **User:** Install a current CLI — e.g. `pnpm add -g vercel@latest` or `npm i -g vercel@latest`. Docs: [Vercel CLI](https://vercel.com/docs/cli). |
| If not logged in | **User:** Run `vercel login` (browser or email flow per prompts). |

Prefer a **recent** CLI (`vercel --version` ≥ what your docs expect) so `integration`, `git`, and `env` behave correctly.

### 4. Node.js

| Check       | `node --version` |
| ----------- | ---------------- |
| If missing or too old | **User:** Install an active LTS from [nodejs.org](https://nodejs.org/) or use **fnm** / **nvm**. Match the **Next.js version** in the project (see Next release notes or `engines` in `package.json`). |

### 5. pnpm

| Check       | `pnpm --version` |
| ----------- | ---------------- |
| If missing  | **User:** [pnpm installation](https://pnpm.io/installation) — e.g. `npm install -g pnpm`, or `corepack enable && corepack prepare pnpm@latest --activate` on modern Node. |

### 6. OpenSSL (optional, for secrets)

Generating `BETTER_AUTH_SECRET` uses `openssl rand -base64 32`. **macOS/Linux** usually have OpenSSL; **Windows** users may use Git Bash or install OpenSSL / use another secure random source.

### After tooling is OK

- Read the project’s Next.js guidance (`node_modules/next/dist/docs/` or [nextjs.org/docs](https://nextjs.org/docs)) if APIs differ from training data.

## Vercel team scope

This file defaults to team slug **`ralf-boltshauser-s-team`**. **If you share this skill with others**, they must replace that slug with **their** team everywhere below (or set default scope once).

- Discover slug after `vercel login`: `vercel teams ls` or the team name in the [Vercel dashboard](https://vercel.com/dashboard) switcher.
- Set default: `vercel switch <their-team-slug>`
- Or pass per command: `vercel <subcommand> ... -S <their-team-slug>`

For **all** Vercel CLI operations in this workflow, use **one** consistent team so projects, Neon, and env vars stay together.

In the dashboard, use the same team when creating projects, AI Gateway keys, or env vars.

**Examples in later sections** use `-S ralf-boltshauser-s-team`; anyone using a fork or shared copy should substitute their slug.

## 0. Optional — Vercel AI SDK + AI Gateway API key

**Do not run this block unless the user explicitly wants AI SDK / AI Gateway setup.** Ask clearly, for example: _“Do you want Vercel AI SDK (streaming chat/agents) and an AI Gateway API key added to local env?”_

When they say yes:

1. **AI Gateway API key — user creates it (agent does not)**  
   Do **not** try to create, mint, or automate an AI Gateway API key. **Tell the user** exactly how to do it:
   - Open **[AI Gateway API Keys](https://vercel.com/d?to=%2F%5Bteam%5D%2F%7E%2Fai-gateway%2Fapi-keys&title=AI+Gateway+API+Keys)** in the browser (Vercel resolves the correct team path).
   - Confirm the team context is **`ralf-boltshauser-s-team`** if the dashboard shows a team switcher.
   - Click **Create key**, pick a clear name (e.g. project / repo basename), copy the secret **once** (it may not be shown again).
   - Add to **`.env.local`** (or `.env` if they prefer): `AI_GATEWAY_API_KEY=<their-pasted-secret>` — ensure `.env*` stays gitignored. You may add an empty `AI_GATEWAY_API_KEY=` line and ask them to fill it after they create the key.
   - Optional context: [AI Gateway authentication](https://vercel.com/docs/ai-gateway/authentication).

   Continue with code and packages **after** the user has set the variable (or leave a clear placeholder and document that AI calls will fail until they do).

2. **Optional — sync to Vercel project** (instruct the user, or run only if they paste the value into the terminal session): `vercel env add AI_GATEWAY_API_KEY -S ralf-boltshauser-s-team`, or **Project → Settings → Environment Variables** under team **ralf-boltshauser-s-team**.

3. **Install packages** (minimal chat/agent baseline per AI SDK docs):

```bash
pnpm add ai @ai-sdk/react zod
```

4. **Scaffold** only what the user asked for (e.g. `app/api/chat/route.ts` + client `useChat` from the [Next.js App Router quickstart](https://ai-sdk.dev/docs/getting-started/nextjs-app-router); or `ToolLoopAgent` patterns from [building agents](https://ai-sdk.dev/docs/agents/building-agents) / [workflows](https://ai-sdk.dev/docs/agents/workflows)). Do not add unused AI surface area.

The AI SDK reads `AI_GATEWAY_API_KEY` by default ([Next.js App Router quickstart](https://ai-sdk.dev/docs/getting-started/nextjs-app-router)).

## 1. Create GitHub repository (`gh`)

From the project root (after `pnpm create next-app` or equivalent):

1. Initialize git if needed: `git init`.
2. Create remote repo and push (pick visibility as requested):

```bash
# Example: new repo named like the folder, private, push current branch
basename "$(pwd)"   # use as REPO_NAME unless user specified another name
gh repo create <REPO_NAME> --private --source=. --remote=origin --push
```

If the repo already exists: `git remote add origin <url>` then `git push -u origin main` (or `master`).

## 2. Link to Vercel **through GitHub** (not “deploy folder only”)

Goal: Vercel project deploys from the GitHub repo.

1. Link directory to a Vercel project: `vercel link -S ralf-boltshauser-s-team` (follow prompts; create new project if needed), or ensure `vercel switch ralf-boltshauser-s-team` was run first.
2. Connect the local git remote to that project:

```bash
vercel git connect --yes -S ralf-boltshauser-s-team
```

If the CLI offers repo selection, choose the GitHub repo from step 1. Alternatively complete **Import Git Repository** in the Vercel dashboard and then `vercel link -S ralf-boltshauser-s-team` to that project—still Git-backed, not upload-only deploys.

Reference: [Vercel CLI `vercel git`](https://vercel.com/docs/cli/git).

## 3. Neon database via Vercel CLI (name = repo or directory basename)

### 3.0 Region selection — **required before** `vercel integration add neon`

Latency and compliance both suffer if the database is provisioned in the wrong part of the world. **Do not pick a Neon region by habit, copy-paste, or your own location.** For each setup, determine **where the user actually is** (or where they want data to live, if they state a preference) and choose the **closest** Neon region the Vercel integration exposes.

**How to infer location (no hardcoding):**

1. **Default — IP-based approximate geo** (run from the user’s machine or ask them to run it and paste JSON):  
   `curl -sS --max-time 10 https://ipinfo.io/json`  
   Use `loc` (`lat,lon`) when present; otherwise use `country` / `city` with the heuristic table below.  
   **Caveats:** VPNs, corporate egress, mobile carriers, and satellite links can place the IP far from the user. If the user says they use a VPN or the result is obviously wrong, **ask them** for country or city (or coordinates) and use that instead.
2. **Override:** If the user explicitly names a region for data residency or latency (e.g. “always EU”), honor that over IP.

**Neon regions via `vercel integration add neon`:** run `vercel integration add neon --help` and read **Metadata options → region**. The CLI’s allowed values can change; always use the list from `--help`. As of the last skill review, options included: `cle1`, `iad1`, `pdx1`, `fra1`, `lhr1`, `syd1`, `sin1`, `gru1` — map the user’s position to the **nearest** of those by great-circle distance using approximate anchors (treat as guidance, not legal geography):

| `-m region=` | Approx. anchor (for distance / heuristics) |
| ------------ | -------------------------------------------- |
| `iad1` | US East (Virginia) |
| `pdx1` | US West (Oregon) |
| `cle1` | US Midwest (Ohio) |
| `fra1` | Central Europe (Frankfurt) |
| `lhr1` | UK / Western Europe (London) |
| `sin1` | Southeast Asia (Singapore) |
| `syd1` | Australia (Sydney) |
| `gru1` | South America (São Paulo) |

If you have `lat,lon` from `ipinfo` (or the user), compute distance to representative coordinates for each anchor (or use a small script); otherwise use continent/country heuristics (e.g. Switzerland → `fra1` vs `lhr1` by shortest implied distance). **Document the chosen region briefly** for the user (e.g. “Neon region `fra1` — closest to your inferred location in CH”).

**Provision** with explicit metadata, for example:

```bash
NAME="$(basename "$(git rev-parse --show-toplevel)")"   # or gh repo view --json name -q .name
NEON_REGION="<slug-from-help-nearest-user>"   # e.g. fra1 — must follow §3.0
vercel integration add neon --name "$NAME" -e development -e preview -e production \
  -m "region=$NEON_REGION" -S ralf-boltshauser-s-team
```

- Run `vercel integration add neon --help` for current flags (`--plan`, `--prefix`, **metadata `region` options**, etc.).
- The command typically connects the store to the project and may run **`vercel env pull`**; if not, run **`vercel env pull .env.local -S ralf-boltshauser-s-team`** explicitly.

Reference: [Neon + Vercel managed integration](https://neon.tech/docs/guides/vercel-managed-integration), [Neon regions](https://neon.com/docs/introduction/regions), [Vercel CLI integrations](https://vercel.com/docs/cli/integration).

## 4. Environment files

1. Pull remote env into the repo:

```bash
vercel env pull .env.local -S ralf-boltshauser-s-team
```

2. **Drizzle** expects a single Postgres URL. Vercel/Neon may expose `POSTGRES_URL`, `DATABASE_URL`, or similar—**normalize** to what the app uses (commonly `DATABASE_URL` in `.env.local`). Do not commit secrets; ensure `.env*.local` is gitignored.

3. Add local-only vars:

- `BETTER_AUTH_SECRET` — at least 32 chars, e.g. `openssl rand -base64 32`
- `BETTER_AUTH_URL` — `http://localhost:3000` for dev; production URL in Vercel dashboard / env

Mirror `BETTER_AUTH_*` and `DATABASE_URL` (or chosen name) in Vercel for preview/production.

## 5. Drizzle + Neon (research-backed defaults)

**Official references**: [Drizzle: get started with Neon](https://orm.drizzle.team/docs/get-started/neon-new), [Drizzle: Neon](https://orm.drizzle.team/docs/connect-neon), [Neon: Drizzle](https://neon.tech/docs/guides/drizzle), [Drizzle Kit generate](https://orm.drizzle.team/docs/drizzle-kit-generate), [Drizzle Kit migrate](https://orm.drizzle.team/docs/drizzle-kit-migrate), [Drizzle config](https://orm.drizzle.team/docs/drizzle-config-file).

### 5.1 Database changes — migrations only (non-negotiable)

**Every** schema change must flow through **versioned SQL migrations** generated by **Drizzle Kit**. The database must **not** be updated by any other path during setup or ongoing work.

| Allowed | Forbidden (do not use to “fix” or sync schema) |
| ------- | ---------------------------------------------- |
| `pnpm exec drizzle-kit generate` (or `pnpm db:generate` if you add the script below) after editing **TypeScript schema** | `drizzle-kit push` — bypasses migration files; environments drift; history is lost |
| `pnpm exec drizzle-kit migrate` (or `pnpm db:migrate`) against `DATABASE_URL` | Ad-hoc `psql`, Neon SQL Editor, ORM `.sync()`, or one-off `ALTER` / `CREATE` **without** a matching generated migration committed to the repo |
| Committing new files under the migrations `out` dir **and** `drizzle/meta/*` (journal + snapshots) together with the schema change | “Quick” schema tweaks in production/preview only — never reproducible from git |

**Rule for agents**: If the schema and DB disagree, **fix it by changing the Drizzle schema → `generate` → review SQL → `migrate` → commit artifacts** — never by mutating the DB directly and skipping Kit.

**Production / preview / local** must all apply the **same** migration files from the repo. Neon branches still use **`migrate`**, not `push`, so every environment replays the same history.

### 5.2 Packages

```bash
pnpm add drizzle-orm @neondatabase/serverless
pnpm add -D drizzle-kit
```

### 5.3 `drizzle.config.ts` (must be complete and explicit)

Place at repo root unless the project already uses a documented subpath. Align field names with the [Drizzle config file](https://orm.drizzle.team/docs/drizzle-config-file) for your **installed** `drizzle-kit` version.

Required intent (verify against current docs):

- **`dialect: 'postgresql'`** (or the dialect key your Kit version expects).
- **`schema`**: glob or array pointing at **all** Drizzle schema entry files (e.g. `./src/db/schema/**/*.ts`).
- **`out`**: directory for **generated migration SQL** and Kit metadata (e.g. `./drizzle`). This folder is the **single source of migration artifacts** — not arbitrary SQL elsewhere.
- **`dbCredentials.url`**: read from `process.env.DATABASE_URL` (or the **same** env name you standardized in §4). For local `migrate`, ensure the variable is set (shell, `.env.local`, or `dotenv/config` at the **top** of `drizzle.config.ts` if the team uses that pattern).

Optional but recommended:

- **`strict: true`** (if supported) to catch mistakes during `generate`.
- **`verbose: true`** during setup/debug.

**Check after first `generate`**: `drizzle/meta/_journal.json` exists and new migrations appear under `out`. **Commit** `drizzle/*.sql` **and** `drizzle/meta/**` with the schema change — losing the journal or snapshots breaks `migrate` for everyone else.

### 5.4 `package.json` scripts (pin the workflow)

Add scripts so nobody improvises wrong invocations:

```json
{
  "scripts": {
    "db:generate": "drizzle-kit generate",
    "db:migrate": "drizzle-kit migrate",
    "db:studio": "drizzle-kit studio"
  }
}
```

Use **`pnpm db:generate`** / **`pnpm db:migrate`** in docs and checklists. **Do not** add a `db:push` script to the default greenfield template — it encourages the wrong workflow.

### 5.5 Runtime client

**Serverless-friendly**: Neon’s driver with Drizzle’s Neon HTTP or serverless adapter per Drizzle Neon docs — avoid `node:pg` on Vercel Edge unless the route is explicitly Node.

### 5.6 Migrations workflow (exact order)

1. Edit **only** the Drizzle **TypeScript** schema (and app code).
2. **`pnpm db:generate`** — inspect the new `.sql` under `out`; ensure it matches intent (no surprise drops).
3. **`pnpm db:migrate`** — applies pending migrations to the DB pointed at by `DATABASE_URL`.
4. **Commit** schema + `drizzle/*.sql` + `drizzle/meta/**` in one logical change.

Repeat for Better Auth or any plugin that changes tables: run **`auth@latest generate`** (or equivalent), then **generate → migrate → commit** again.

**Never** run `drizzle-kit push` as part of this skill’s bootstrap or maintenance path unless the user **explicitly** asks for throwaway / prototype-only DBs and accepts non-reproducible schema — default is **always migrations**.

## 6. Better Auth + Drizzle (research-backed)

**Official references**: [Better Auth: installation](https://better-auth.com/docs/installation), [Drizzle adapter](https://better-auth.com/docs/adapters/drizzle), [Next.js](https://better-auth.com/docs/integrations/next).

**Packages**:

```bash
pnpm add better-auth @better-auth/drizzle-adapter
```

**Auth instance** (`src/lib/auth.ts` or project convention):

- `database: drizzleAdapter(db, { provider: "pg", schema: ... })` — pass the **same** Drizzle schema/tables Better Auth expects.
- Enable `emailAndPassword: { enabled: true }` for email/password sign-in unless the user chose otherwise.
- For Next.js App Router cookie flows from server actions, add plugin **`nextCookies()`** from `better-auth/next-js` **last** in the `plugins` array (per Better Auth Next docs).

**Schema**:

1. Run `pnpx auth@latest generate` (or `npx auth@latest generate`) so Drizzle schema matches the auth config/plugins.
2. Regenerate migrations: **`pnpm db:generate`** (§5 — migrations only; no `push`).
3. Apply: **`pnpm db:migrate`**

**API route** (App Router):

- `app/api/auth/[...all]/route.ts` — `toNextJsHandler(auth)` from `better-auth/next-js`.

**Client**:

- `createAuthClient` from `better-auth/react` for sign-in/sign-up UI.

## 7. Minimal UI (landing → auth → dashboard)

- **`/`**: Tiny landing with a primary **Get started** control linking to **`/sign-in`** (or a single **`/auth`** page with sign-in + sign-up tabs—keep it minimal).
- **`/sign-in` / `/sign-up`**: Small client forms calling `authClient.signIn.email` / `signUp.email` (or equivalent from Better Auth client API). On success, redirect to **`/dashboard`**.
- **`/dashboard`**: Server Component using **`await auth.api.getSession({ headers: await headers() })`**; if no session, **`redirect("/sign-in")`**; if session, show **`session.user.email`** (and optionally name). Align with [Better Auth Next.js RSC example](https://better-auth.com/docs/integrations/next).

Next.js 16+: use **`proxy.ts`** (not `middleware.ts`) if adding optimistic route protection; **`await headers()`** / async request APIs as required by the installed Next version.

## 8. Finish: migrate, run, report URLs

1. Ensure latest schema is migrated: **`pnpm db:migrate`** (never `push` or manual SQL for schema parity — §5.1).
2. Start dev server: `pnpm dev`.
3. Tell the user:
   - Local app URL (typically **`http://localhost:3000`**).
   - If a Vercel deployment exists: **production** and/or latest **preview** URL from `vercel ls -S ralf-boltshauser-s-team` or the dashboard.

## 9. Agent checklist (copy/paste)

- [ ] **Prerequisites:** `git`, `gh` + `gh auth status`, `vercel` + `vercel whoami`, `node`, `pnpm` verified; if anything failed, user was given install/login steps and workflow paused until fixed
- [ ] **(Ask first)** Optional AI SDK + Gateway key — only if user confirmed
- [ ] If AI: user created key via [AI Gateway API Keys](https://vercel.com/d?to=%2F%5Bteam%5D%2F%7E%2Fai-gateway%2Fapi-keys&title=AI+Gateway+API+Keys); `AI_GATEWAY_API_KEY` in `.env.local`; `pnpm add ai @ai-sdk/react zod` if building AI UI
- [ ] Vercel scope **`ralf-boltshauser-s-team`** (`vercel switch` or `-S` on every command)
- [ ] `gh repo create` / push; remote `origin` correct
- [ ] `vercel link` + `vercel git connect` with scope **`ralf-boltshauser-s-team`** (GitHub-backed project)
- [ ] **Neon region (§3.0):** inferred user location (e.g. `ipinfo.io/json` or user override); closest `-m region=<slug>` from `vercel integration add neon --help`; user briefed on VPN caveats if relevant
- [ ] `vercel integration add neon --name <basename> -m region=<slug> ... -S ralf-boltshauser-s-team` + `vercel env pull .env.local -S ralf-boltshauser-s-team`
- [ ] `DATABASE_URL` (or documented alias) consistent in Drizzle + Vercel
- [ ] Drizzle: full `drizzle.config.ts` (`schema`, `out`, credentials); **`pnpm db:generate`** then **`pnpm db:migrate`**; SQL + `drizzle/meta/**` committed; **no `push`** / no ad-hoc DDL for schema (§5.1)
- [ ] Better Auth: adapter `pg`, `auth@latest generate`, then **`db:generate`** / **`db:migrate`** again
- [ ] `BETTER_AUTH_SECRET`, `BETTER_AUTH_URL` set locally and on Vercel
- [ ] Landing → sign-in/up → `/dashboard` shows email
- [ ] `pnpm dev` running; URLs communicated

## Optional deep dives

- Drizzle + Neon driver nuances: [reference.md](reference.md)
