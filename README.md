# copilot-agents

> A **GitHub Copilot CLI configuration hub**: 15 specialized agents + a coordinator,
> 5 workflow skills, MCP servers, lifecycle hooks, and shared instructions.

The Copilot CLI auto-discovers everything in this repo when you run it from the root —
there is no build step. Agent body content is derived from the
[`claude-agents`](https://github.com/Lkodestyle/claude-agents) Claude Code repo, with
Claude-specific machinery removed and Copilot-idiomatic configuration in its place.

---

## Quick start

```bash
# 1. Install the Copilot CLI (needs Node 22+ and a Copilot-entitled GitHub account)
npm install -g @github/copilot

# 2. Clone and enter the repo
git clone https://github.com/Lkodestyle/copilot-agents.git
cd copilot-agents

# 3. Launch from the repo root and log in
copilot
#   then inside the session:
/login
```

Full setup, authentication options, MCP secrets, and verification steps are in
[`INSTALL.md`](./INSTALL.md).

---

## What's inside

| Capability    | Location                     | Notes |
|---------------|------------------------------|-------|
| Agents        | `.github/agents/*.md`        | 15 specialists + a `coordinator`. |
| Skills        | `.github/skills/<name>/SKILL.md` | 5 end-to-end workflow skills. |
| Hooks         | `.github/hooks/*.json`       | `sessionStart`/`sessionEnd` coordination (cross-OS). |
| MCP servers   | `.mcp.json`                  | Repo-level MCP config. |
| Instructions  | `AGENTS.md`                  | Cross-tool standard, read automatically. |

### Specialized agents

`architecture` · `terraform` · `aws` · `azure` · `networking` · `databases` ·
`programming` · `web` · `cicd` · `kubernetes` · `monitoring` · `docker` ·
`finops` · `security` · `mobile` — plus a `coordinator` that delegates multi-domain
requests to the right specialist.

Copilot auto-selects the agent from each agent's `description` field, or you can invoke
one explicitly with `/agent <name>`. See [`AGENTS.md`](./AGENTS.md) for the full
auto-selection routing table.

### Workflow skills

| Skill                    | Description |
|--------------------------|-------------|
| `deploy-pipeline`        | Dockerfile + CI/CD workflow + cloud deploy. |
| `observability-setup`    | Metrics + logging + alerting + dashboards. |
| `infrastructure-as-code` | VPC + Terraform modules + multi-environment. |
| `security-hardening`     | Dependencies + secrets + containers + pipeline audit. |
| `full-stack-scaffold`    | API + DB + frontend + Docker Compose + tests. |

### MCP servers

`memory` · `context7` (no config) · `supabase` (OAuth) · `notion` (`NOTION_TOKEN`) ·
`obsidian-vault` (`OBSIDIAN_VAULT_PATH`). Configure secrets via environment variables
before launching `copilot` — **never commit them**. Details in `INSTALL.md`.

---

## Optional companion: ponytail (YAGNI guardrail)

[ponytail](https://github.com/DietrichGebert/ponytail) (MIT) is a separate Copilot CLI
plugin that injects a *"laziest senior dev in the room"* decision ladder into the agent —
before writing code it checks whether the code is necessary, already exists, is in the
stdlib, or can be a one-liner. It pairs well with this hub: copilot-agents gives you the
15 domain specialists, ponytail keeps what they generate minimal.

It is **not vendored** here (to avoid drift) — install it directly from the marketplace:

```bash
copilot plugin marketplace add DietrichGebert/ponytail
copilot plugin install ponytail@ponytail
```

Inside an interactive Copilot session, use the `/plugin` equivalents. Commands are
namespaced by plugin, e.g. `/ponytail:ponytail ultra`, `/ponytail:ponytail-review`.

| Command | Purpose |
|---------|---------|
| `/ponytail [lite\|full\|ultra\|off]` | Set intensity, or report the current level. |
| `/ponytail-review` | Review the current diff for over-engineering → delete-list. |
| `/ponytail-audit` | Audit the whole repo, not just the diff. |
| `/ponytail-debt` | Track deferred shortcuts in a ledger. |
| `/ponytail-gain` | Measured impact scoreboard (less code, cost, time). |

> ponytail's lifecycle hooks need **Node.js on your PATH** (already required by this hub).
> The skills work without it; only the two hooks are skipped.

---

## Repository layout

```
.github/
  agents/      # 15 specialists + coordinator (Markdown + YAML frontmatter)
  skills/      # 5 workflow skills (one SKILL.md per subdirectory)
  hooks/       # coordination lifecycle hooks
mcp/           # human-readable MCP reference (config.yaml)
dev/           # maintenance tooling (sync-from-core, validation harness)
validators/    # best-practices validation agent
AGENTS.md      # primary cross-tool instructions
INSTALL.md     # installation & verification guide
.mcp.json      # repo-level MCP server config
```

---

## Development

Agent bodies are kept in sync from the upstream Claude repo:

```bash
CLAUDE_AGENTS_DIR=/path/to/claude-agents/.claude/agents ./dev/sync-from-core.sh
```

Structural validation runs in a container (no Copilot auth needed):

```bash
docker build -f dev/validate/Dockerfile -t copilot-agents-validate .
docker run --rm copilot-agents-validate
```
