# Installing the copilot-agents hub

This repo is a **GitHub Copilot CLI configuration hub**: 15 specialized agents + a
coordinator, 5 workflow skills, MCP servers, lifecycle hooks, and shared instructions.
The Copilot CLI auto-discovers everything when you run it from the repo root — there is
no build step.

## Prerequisites

- **Node.js 22+** (`node --version`).
- A **GitHub account with a Copilot subscription** (required for inference; Copilot Free
  cannot run the CLI's agent inference).
- Optional: **Docker** (only for the validation harness in `dev/validate/`).

## 1. Install the Copilot CLI

```powershell
# Windows
winget install GitHub.Copilot
```

```bash
# macOS / Linux (or any platform via npm)
npm install -g @github/copilot
#   Homebrew alternative:
brew install copilot-cli
```

Verify: `copilot --version`.

## 2. Get the repo

```bash
git clone <your-copilot-agents-remote> copilot-agents
cd copilot-agents
```

## 3. Authenticate

Launch the CLI and log in with your Copilot-enabled account:

```bash
copilot
#   then, inside the session:
/login
```

Non-interactive alternative (CI, containers) — a **fine-grained PAT** with the
**"Copilot Requests"** account permission, exported as `COPILOT_GITHUB_TOKEN`,
`GH_TOKEN`, or `GITHUB_TOKEN` (in that order of precedence):

```powershell
$env:GH_TOKEN = "github_pat_..."
copilot -p "your prompt" --allow-all-tools
```

## 4. What Copilot auto-discovers (run from the repo root)

| Capability | Location | Notes |
|------------|----------|-------|
| Agents | `.github/agents/*.md` | Project agents take precedence over personal (`~/.copilot/agents/`). |
| Skills | `.github/skills/<name>/SKILL.md` | One subdirectory per skill; file must be `SKILL.md`. |
| Hooks | `.github/hooks/*.json` | `coordination.json` runs `sessionStart`/`sessionEnd` (cross-OS bash+powershell). |
| MCP servers | `.mcp.json` | Project-level MCP; overrides user-level (`~/.copilot/mcp-config.json`) on name conflicts. |
| Instructions | `AGENTS.md` | Cross-tool standard, read automatically. |

## 5. Configure MCP secrets

Some MCP servers in `.mcp.json` need environment variables before they connect:

- `notion` → `NOTION_TOKEN`
- `obsidian-vault` → `OBSIDIAN_VAULT_PATH`
- `supabase` → OAuth (prompted on first use)
- `memory`, `context7` → no config

Set them in your shell/profile before launching `copilot`. Never commit these values.

## 6. Verify the install

Inside a `copilot` session at the repo root:

- `/mcp` — confirm the MCP servers are listed/connected.
- Auto-selection smoke test — ask a domain prompt and confirm the right agent fires, e.g.
  *"Which agent should reduce my monthly AWS bill?"* should route to `finops`.
- `/help` — list the available slash commands.

Structural validation (no Copilot auth needed) via the Docker harness:

```powershell
docker build -f dev/validate/Dockerfile -t copilot-agents-validate .
docker run --rm copilot-agents-validate
```

Add the live agent-selection check (needs a Copilot-entitled token):

```powershell
docker run --rm -e GH_TOKEN=$env:GH_TOKEN copilot-agents-validate
```

## 7. Optional: install the ponytail plugin (YAGNI guardrail)

[ponytail](https://github.com/DietrichGebert/ponytail) is an optional, separately-maintained
Copilot CLI plugin that enforces minimal, pragmatic code generation. It is **not bundled**
with this hub — install it from the marketplace so it stays current:

```bash
copilot plugin marketplace add DietrichGebert/ponytail
copilot plugin install ponytail@ponytail
```

Or, inside an interactive `copilot` session:

```
/plugin marketplace add DietrichGebert/ponytail
/plugin install ponytail@ponytail
```

Verify with `/plugin` (it should appear in the installed list). Commands are namespaced by
plugin name — e.g. `/ponytail:ponytail ultra` to set intensity, `/ponytail:ponytail-review`
to scan the current diff. ponytail's lifecycle hooks require **Node.js on your PATH** (this
hub already requires Node 22+); without it the skills still work and only the hooks are skipped.

## Troubleshooting

- **"directory is not trusted"** — set `COPILOT_TRUSTED_DIRECTORIES` to the repo path, or
  accept the trust prompt on first launch.
- **403 / "Copilot Requests" permission missing** — the account is not Copilot-entitled
  (e.g. Free plan). Verify your plan at https://github.com/settings/copilot.
- **A skill or agent isn't picked up** — confirm you launched `copilot` from the repo root
  and that the file path matches the table in step 4 exactly.
