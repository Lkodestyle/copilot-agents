# dev/ — Maintenance Tools

This directory contains tools for syncing content from the Claude Code repo
([`Lkodestyle/claude-agents`](https://github.com/Lkodestyle/claude-agents)).

`copilot-agents` is self-contained: everything needed to use it is already committed.
You only need these tools if you also have `Lkodestyle/claude-agents` available locally
and want to propagate body changes from there.

---

## Tools

### `sync-from-core.sh`

Pulls agent bodies from `Lkodestyle/claude-agents` and updates the committed bodies
in `.github/agents/`.

**Pre-requisites:**
- `Lkodestyle/claude-agents` must be cloned locally
- Set `CLAUDE_AGENTS_DIR` to its `.claude/agents/` path

**Usage:**
```bash
# Apply: overwrite each agent body with the core body, keeping Copilot frontmatter
CLAUDE_AGENTS_DIR=/path/to/claude-agents/.claude/agents ./dev/sync-from-core.sh

# Check for drift only (no changes; exits 1 if any body differs) — useful in CI
CLAUDE_AGENTS_DIR=/path/to/claude-agents/.claude/agents ./dev/sync-from-core.sh --check

# Preview what would change without writing
CLAUDE_AGENTS_DIR=/path/to/claude-agents/.claude/agents ./dev/sync-from-core.sh --dry-run
```

**What it preserves:** the script only replaces the **body** of each agent. The
hand-optimized Copilot frontmatter (`description`, remapped `tools`) committed in
`.github/agents/` is kept as-is. `coordinator.md` and any Copilot-only agents are
never touched.

**When to run:** After editing agent bodies in `Lkodestyle/claude-agents` and wanting
to propagate changes here. Changes flow one direction only: `claude-agents` → `copilot-agents`.
