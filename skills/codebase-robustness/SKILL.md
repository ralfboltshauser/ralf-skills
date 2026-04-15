---
name: codebase-robustness
description: Guides local Git hook and quality-gate setup (Husky, lint-staged, jscpd, formatters, typecheck, optional pre-push build) without assuming CI. Use when hardening a repo, adding pre-commit or pre-push hooks, copy-paste detection, or when the user mentions Husky, lint-staged, jscpd, or local robustness checks.
---

# Codebase robustness (local gates)

## Goal

Add **fast, reliable local checks** so broken or low-quality changes are caught before they land on a shared branch. **Default scope is local only** (Husky + tools). Do **not** add or extend GitHub Actions (or other CI) unless the user explicitly opts in during discovery (see below).

## Discovery (ask first)

Use **AskQuestion** when available; otherwise ask in chat.

1. **Package manager** (default **pnpm** if the repo already uses it).
2. **Monorepo**: single `package.json` at git root, or nested apps/packages? Hooks must run from the directory that contains `.husky` and the intended `package.json`.
3. **Pre-push full build** (see below) — **yes or no**.
4. **GitHub CI / Actions** (see below) — **yes or no** (default **no** for early-stage work).

### Pre-push: `pnpm build` (or equivalent)

**Ask explicitly:**

> Do you want the **pre-push** hook to run a **full production build** (e.g. `pnpm build`)?  
> **Pros:** Pushes are blocked if the project does not compile or bundle.  
> **Cons:** Every push waits on a full build; large projects may find this slow.

If **yes**: add `.husky/pre-push` with the repo’s real build script (`pnpm build`, `turbo build`, etc.).  
If **no**: keep checks on **pre-commit** / optional **pre-push** (lighter commands) and **manual** `pnpm build` when needed.

Document the choice in the PR or team notes so expectations stay aligned.

### GitHub CI / Actions (optional, not default)

**Do not** scaffold or edit `.github/workflows/*` unless the user answers **yes** here.

**Ask explicitly:**

> Do you want **GitHub Actions** (or similar CI) to run the same checks (lint, jscpd, build) on every push/PR?  
> **Pros:** Catches issues when someone uses `git commit --no-verify` or `HUSKY=0`; single enforced pipeline for the team.  
> **Cons:** **Extra cost** (billable CI minutes, larger teams multiply runs; caches help but do not remove usage). For **early-stage** projects this is **usually not recommended**—local hooks plus discipline are enough until the repo and team need a shared gate.

If **no** (recommended default for early stage): stop at local hooks; mention they can revisit CI later.  
If **yes**: add or extend workflows using the patterns in [reference.md](reference.md); align job steps with the same `package.json` scripts the hooks call.

## Recommended stack

| Piece | Role |
|--------|------|
| **Husky** | Installs Git hooks from `.husky/`; `prepare` script wires clones installs. |
| **lint-staged** | Runs formatters/linters on **staged** files only (fast). |
| **jscpd** | Detects **copy-paste / duplication** across the tree (usually **not** staged-only). |
| **Prettier / ESLint / `tsc --noEmit`** | Common companions via lint-staged. |
| **CI (optional)** | Only if the user opts in—enforces checks when hooks are skipped; adds **ongoing CI cost** (see discovery). |

Official entry points: [Husky](https://typicode.github.io/husky/), [lint-staged](https://github.com/lint-staged/lint-staged), [jscpd](https://github.com/kucherenko/jscpd).

## Setup order (high level)

1. Add dev deps: `husky`, `lint-staged`, `jscpd`, plus ESLint/Prettier/etc. as needed.
2. `pnpm exec husky init` — creates `.husky/pre-commit` and sets `"prepare": "husky"` in `package.json` ([Husky init](https://typicode.github.io/husky/get-started.html)).
3. Configure **lint-staged** (see [reference.md](reference.md)).
4. Add **`.jscpd.json`** or `"jscpd"` in `package.json` (threshold, ignore, `exitCode` — see [reference.md](reference.md)).
5. Edit **`.husky/pre-commit`**: call `pnpm exec lint-staged`, then **`pnpm exec jscpd`** (or `pnpm run check:duplicates`) over the paths you care about.
6. Optionally add **`.husky/pre-push`** with full build if the user opted in.
7. **Only if discovery CI = yes:** add or adjust GitHub Actions (or the CI the user named) to run the agreed checks—see [reference.md](reference.md).

Detailed snippets, hook file examples, and footguns are in [reference.md](reference.md).

## jscpd on pre-commit

- Duplicates often span **unstaged** files; running jscpd **only** inside lint-staged on staged paths can **miss** clones. Prefer a **second step** in `pre-commit` that runs jscpd on configured roots (e.g. `.` or `src packages`).
- **Tune** `minTokens` / `minLines` so trivial repetition does not fail the hook; raise gradually.
- **Fail the hook:** jscpd defaults to exit code **0** when clones exist unless you set failure behavior — use **`exitCode`** / **`threshold`** as documented in jscpd (see [reference.md](reference.md)).

### Intentional duplication

Not all repetition is debt (generated code, parallel API clients, deliberate symmetry).

1. **Inline ignore (preferred for local intent):** wrap the block in language-appropriate comments:

   ```javascript
   /* jscpd:ignore-start */
   // duplicated on purpose
   /* jscpd:ignore-end */
   ```

   HTML/markup uses the HTML comment form shown in the [jscpd “Ignored Blocks” docs](https://github.com/kucherenko/jscpd/blob/master/apps/jscpd/README.md#ignored-blocks).

2. **Config ignores:** `ignore` globs for `**/__snapshots__/**`, `**/dist/**`, `**/*.generated.ts`, etc.

3. **Pattern ignore:** `ignorePattern` (regexp) for repeated boilerplate (e.g. repetitive import lines) when appropriate.

Prefer **narrow** ignores (markers or tight globs) over disabling jscpd entirely.

## Agent behavior when applying this skill

1. Run **Discovery** (package manager, monorepo layout, pre-push build yes/no, **CI yes/no** with cost / early-stage framing).
2. Propose hook contents and config paths **matching the repo** (scripts names, workspace layout).
3. Remind that **`git commit --no-verify`** and **`HUSKY=0`** skip hooks. If **CI = no**, say that plainly; if **CI = yes**, note CI catches those bypasses.
4. After edits, suggest one local test: staged change → `git commit` (should run hooks); optional `git push` to exercise pre-push if enabled.

## Additional resources

- Full command snippets, `package.json` fragments, and hook templates: [reference.md](reference.md)
