# ralf-skills

Personal [agent skills](https://cursor.com/docs/skills) — versioned here, consumed by Cursor (and optionally other agents) via symlinks so changes in this repo apply immediately.

## Layout

```text
skills/
  <skill-name>/
    SKILL.md       # required (frontmatter name must match folder)
    reference.md   # optional
```

## Live symlinks (repo is source of truth)

Canonical files live under `skills/<name>/`. Your editor loads skills from a fixed directory (e.g. `~/.cursor/skills/`). Point that directory at this repo with **one symlink per skill**:

- **`~/.cursor/skills/<name>`** → **`/absolute/path/to/ralf-skills/skills/<name>`**

After cloning or adding a skill, run:

```bash
chmod +x ./scripts/link-agent-skills.sh
./scripts/link-agent-skills.sh
```

- If a skill name already exists as a **real directory**, it is **moved aside** to `<name>.bak.<timestamp>` (not deleted), then replaced with a symlink.
- Existing **symlinks** to the same path are left as-is; different targets are replaced.

**Other install roots** (same script):

```bash
AGENT_SKILLS_DEST="$HOME/.claude/skills" ./scripts/link-agent-skills.sh
```

**Dry run:**

```bash
DRY_RUN=1 ./scripts/link-agent-skills.sh
```

## Install via `npx skills` (copy, not symlink)

For machines where you want the CLI to install into `~/.cursor/skills` without linking:

```bash
npx skills add ralfboltshauser/ralf-skills --list
npx skills add ralfboltshauser/ralf-skills --skill basic-setup -a cursor -g
```

On your dev machine, prefer the symlink workflow above so this repo stays the single source of truth.

## Skills

| Skill         | Purpose |
| ------------- | ------- |
| `basic-setup` | Greenfield Next.js: tooling checks → GitHub → Vercel+Git → Neon (region from user/geo) → Drizzle migrations-only → Better Auth → minimal UI; optional AI SDK. |

## References

- [skills.sh](https://skills.sh)
- [vercel-labs/skills CLI](https://github.com/vercel-labs/skills)
- [agentskills.io](https://agentskills.io)
