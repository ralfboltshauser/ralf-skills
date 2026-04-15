# Codebase robustness — reference

Concise recipes aligned with current Husky, lint-staged, and jscpd documentation. Adjust names to the target repository.

## Husky

- Install: `pnpm add -D husky`
- Initialize: `pnpm exec husky init`  
  Creates `.husky/pre-commit` and adds `"prepare": "husky"` to `package.json`.  
  Source: [Husky — Get started](https://typicode.github.io/husky/get-started.html)

After `init`, replace the sample hook body with your real commands.

### Disable hooks (document for teams)

- Per command: `HUSKY=0 git push`
- Per commit: `git commit --no-verify` (`-n`)

Hooks are **not** a security boundary. Without optional CI, anyone can bypass with `--no-verify` / `HUSKY=0`; that is an accepted tradeoff for **early-stage** setups until the team opts into CI (see [SKILL.md](SKILL.md) discovery).

## lint-staged

- Install: `pnpm add -D lint-staged`
- Config: `package.json` key `"lint-staged"` or `.lintstagedrc.json` / `.lintstagedrc.cjs` (see [lint-staged readme](https://github.com/lint-staged/lint-staged)).

Example `package.json` fragment:

```json
{
  "lint-staged": {
    "*.{js,jsx,ts,tsx}": ["eslint --fix --max-warnings=0"],
    "*.{js,jsx,ts,tsx,css,md,json,yml,yaml}": ["prettier --write"]
  }
}
```

**Note:** lint-staged v10+ re-stages changes from tasks; avoid obsolete `git add` patterns.

### Typecheck and monorepos

- **Staged-only typecheck** is often misleading (types depend on the whole program). Many teams run **`pnpm exec tsc --noEmit`** on the full project in `pre-commit` or **pre-push** instead of per-file `tsc` in lint-staged (or in CI if they use it).
- In **Turborepo/pnpm workspaces**, use the repo’s documented filter (e.g. `pnpm turbo run lint --filter=...`) from the git root.

## jscpd

Install: `pnpm add -D jscpd`

CLI overview and options: [jscpd apps README](https://github.com/kucherenko/jscpd/blob/master/apps/jscpd/README.md) (options, config file, ignored blocks, reporters).

### Config file (`.jscpd.json` at repo root)

```json
{
  "pattern": "{src,apps/**/src,packages/**/src}/**/*.{js,jsx,ts,tsx}",
  "ignore": [
    "**/node_modules/**",
    "**/dist/**",
    "**/.next/**",
    "**/coverage/**",
    "**/__snapshots__/**",
    "**/*.min.js"
  ],
  "minTokens": 50,
  "minLines": 5,
  "gitignore": true,
  "reporters": ["console"],
  "threshold": 5,
  "exitCode": 1
}
```

Tune **`threshold`** (duplication % above which the run fails — see jscpd docs for semantics in your version) and **`minTokens` / `minLines`** so the hook is strict but not noisy. Alternatively start with a higher threshold and tighten over time.

**Exit behavior:** jscpd’s README documents **`exitCode`** and **`threshold`**; default success exit even when clones exist is a common footgun — always verify with your installed version (`pnpm exec jscpd --help`).

### Ignored blocks (intentional duplication)

From jscpd’s **Ignored Blocks** section:

```javascript
/* jscpd:ignore-start */
// code excluded from duplication detection
/* jscpd:ignore-end */
```

Markup/HTML examples use HTML comments — see the same README section for the exact pattern your markup parser expects.

### Regex ignore (cross-cutting boilerplate)

`ignorePattern` / `--ignore-pattern` excludes **matching code** from detection (e.g. repetitive import lines). Use sparingly; prefer markers or file-level ignores.

### package.json alternative

You can use a `"jscpd": { ... }` section in `package.json` instead of `.jscpd.json` (same keys; see jscpd README **Config File**).

### Script wrapper (optional)

```json
{
  "scripts": {
    "check:duplicates": "jscpd ."
  }
}
```

Point `jscpd` at explicit paths if `.` is too broad or slow.

## Example `.husky/pre-commit`

Husky runs the hook file as a shell script; keep it **POSIX-friendly** ([Husky — How To](https://typicode.github.io/husky/how-to.html)).

```sh
pnpm exec lint-staged
pnpm exec jscpd
```

If jscpd config lives elsewhere: `pnpm exec jscpd --config path/to/jscpd.json`.

Older tutorials source `.husky/_/husky.sh`; current Husky often uses **plain commands** only — follow what `pnpm exec husky init` generates in the target repo.

Order rationale: **lint-staged first** (fix/format staged files), then **jscpd** on configured paths (whole-tree duplication).

## Example `.husky/pre-push` (optional full build)

Only add if the user **explicitly** accepts slower pushes.

```sh
pnpm build
```

Replace `pnpm build` with the repo’s real pipeline (`turbo run build`, workspace-specific script, etc.).

## Optional CI (GitHub Actions, etc.)

**This skill does not add CI by default.** Only use this section after the user explicitly opts in during discovery (they accept **extra CI spend**—minutes per push/PR, often higher for monorepos—and want a **cleaner shared gate** than hooks alone).

When they say **yes**:

- Add or extend workflows under `.github/workflows/` (or their provider’s equivalent).
- Reuse the **same** `package.json` scripts the hooks call (`pnpm run lint`, `pnpm exec jscpd`, `pnpm build`, etc.) so behavior stays in one place.
- In CI, run **full-tree** lint/format/typecheck (not `lint-staged`, which is for staged files on a dev machine).

Example shape (adjust Node version, lockfile, and script names to the repo):

```yaml
- run: pnpm install
- run: pnpm exec eslint . # example; prefer a repo script
- run: pnpm exec jscpd
- run: pnpm build
```

Remind the user: free tiers have limits; private repos and heavy build matrices increase cost; **early-stage teams often skip this** until bypass risk justifies the bill.

## Related quality tools (optional pointers)

Not required for every repo; mention when relevant:

- **commitlint** + **@commitlint/config-conventional** — consistent commit messages.
- **syncpack** / **manypkg** — workspace dependency consistency in monorepos.
- **knip** / **depcheck** — unused exports and dependencies.
- **changesets** — versioning and changelogs for libraries.

These complement hooks; they do not replace jscpd or build verification.
