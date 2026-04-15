# ralf-skills

Agent skills I built for my own workflows—shared here because they’re general enough for others to reuse.

## Installation

```bash
pnpx skills@latest add ralfboltshauser/ralf-skills
```

## Skills

### Basic-setup

Use this after you have an empty Next.js project in place. Run `/basic-setup` and it walks through database + ORM, auth, hooking up the GitHub repo, and getting Vercel deployment sorted.

You’ll need the [Vercel CLI](https://vercel.com/docs/cli) and [GitHub CLI](https://cli.github.com/) installed and logged in before you start.

### Codebase-robustness

Use this when you want **local quality gates**: [Husky](https://typicode.github.io/husky/) hooks, [lint-staged](https://github.com/lint-staged/lint-staged), [jscpd](https://github.com/kucherenko/jscpd) for copy-paste detection, and an optional **pre-push full build** (`pnpm build` and similar). Discovery covers whether pushes run a full build, intentional duplicate ignores, and **optional** GitHub CI (extra cost; off by default for early-stage work).