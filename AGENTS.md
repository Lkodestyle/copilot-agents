# copilot-agents

> Primary instructions for GitHub Copilot CLI.
> Derived from `CLAUDE.md` in the `Lkodestyle/claude-agents` repo — Claude-specific
> references removed. See `CONTEXT.md` for architecture decisions and build status.

---

## Agent Auto-Selection

Copilot automatically routes prompts to the appropriate specialized agent based on
each agent's `description` field. The table below shows which agent fires for which
context — use it to write sharp descriptions and to understand auto-selection behavior.

| Context Detected | Agent |
|-----------------|-------|
| `.tf`, `.tfvars`, "terraform", "infrastructure as code" | `terraform` |
| AWS, EC2, S3, Lambda, ECS, RDS, IAM | `aws` |
| Azure, App Service, AKS, Azure Functions, Cosmos DB | `azure` |
| `Dockerfile`, `docker-compose.yml`, containers, images | `docker` |
| K8s YAML, Helm charts, pods, deployments, operators | `kubernetes` |
| `.github/workflows/`, pipelines, CI/CD, GitLab CI | `cicd` |
| SQL queries, migrations, schemas, database design | `databases` |
| Metrics, alerts, Prometheus, Grafana, CloudWatch, logs | `monitoring` |
| VPCs, subnets, CIDR, security groups, load balancers | `networking` |
| Code review, design patterns, SOLID, tests, refactoring | `programming` |
| React, Next.js, Node.js, APIs, frontend/backend web | `web` |
| React Native, Expo, Flutter, iOS, Android, mobile MVP | `mobile` |
| Cloud costs, billing, rightsizing, Savings Plans, budgets | `finops` |
| CVEs, OWASP, secrets scanning, IAM policies, hardening | `security` |
| System design, C4 diagrams, ADRs, trade-offs, microservices | `architecture` |
| Multi-domain or multi-step requests | `coordinator` |

---

## Available Agents

**15 specialized agents** — each lives in `.github/agents/` as a Markdown file with
YAML frontmatter. Invoked via `/agent <name>` or auto-selected by the model.

| Agent | Specialty |
|-------|-----------|
| `architecture` | System design, C4, ADRs, trade-offs |
| `terraform` | Terraform, Terraspace, Terragrunt, IaC |
| `aws` | Amazon Web Services (EC2, ECS, RDS, Lambda, etc.) |
| `azure` | Microsoft Azure (App Services, AKS, Functions, etc.) |
| `networking` | VPCs, subnets, CIDR, security groups, firewalls |
| `databases` | PostgreSQL, DynamoDB, Redis, MongoDB, migrations |
| `programming` | Clean code, patterns, testing, code review |
| `web` | React, Node.js, Docker, REST/GraphQL APIs, Nginx |
| `cicd` | GitHub Actions, GitLab CI, Jenkins, pipelines |
| `kubernetes` | K8s, Helm, Kustomize, operators, troubleshooting |
| `monitoring` | Prometheus, Grafana, CloudWatch, SLOs, alerting |
| `docker` | Dockerfiles, multi-stage builds, Compose, security |
| `finops` | Cost optimization, rightsizing, Savings Plans, budgets |
| `security` | CVE scanning, OWASP, secrets detection, IAM |
| `mobile` | React Native, Expo, Flutter, iOS, Android, MVPs |

**Coordinator agent:** `coordinator` — receives user intent and delegates to the
appropriate specialized subagent(s). Use when the request spans multiple domains.

---

## Workflow Skills

5 workflow skills orchestrate multiple agents for end-to-end workflows.
Each is a Copilot Agent Skill at `.github/skills/<name>/SKILL.md`.

| Skill | Agents Involved | Description |
|-------|----------------|-------------|
| `deploy-pipeline` | cicd, docker, aws/azure, networking, security | Complete CI/CD pipeline: Dockerfile + workflow + cloud deploy |
| `observability-setup` | monitoring, aws/azure, kubernetes | Full observability: metrics + logging + alerting + dashboards |
| `infrastructure-as-code` | terraform, networking, aws/azure, security, architecture | IaC: VPC + Terraform modules + multi-environment |
| `security-hardening` | security, docker, cicd, aws/azure | Security audit: dependencies + secrets + containers + pipeline |
| `full-stack-scaffold` | architecture, web/mobile, databases, programming, docker | Scaffold: API + DB + frontend + Docker Compose + tests |

---

## Slash Commands

8 commands implemented as agents or prompt files (no direct Copilot CLI equivalent —
use `/agent` or trigger via context).

| Command | Description |
|---------|-------------|
| `commit` | Generate Conventional Commits message |
| `pr` | Create PR with auto-generated description |
| `review` | Code review of staged changes or files |
| `test` | Generate unit tests for code |
| `explain` | Explain how code works |
| `refactor` | Suggest and apply refactoring |
| `debug` | Help debug errors |
| `doc` | Generate documentation (README, JSDoc, docstrings) |

---

## MCP Servers

| Server | Description | Requires Config |
|--------|-------------|-----------------|
| `memory` | Persistent memory across sessions | No |
| `context7` | Up-to-date library docs (add "use context7" to prompt) | No |
| `supabase` | Supabase project interaction | OAuth |
| `notion` | Notion workspace access | `NOTION_TOKEN` env var |
| `obsidian-vault` | Read/write/search in Obsidian vault | `OBSIDIAN_VAULT_PATH` env var |

MCP config: `mcp/config.yaml`. Secret substitution via `$COPILOT_MCP_ENV_VAR_VALUE`.

---

## Multi-Agent Coordination

The `coordinator` agent is the central orchestrator. For multi-step or multi-domain
tasks, the coordinator delegates to specialized subagents.

Lifecycle hooks in `.github/hooks/coordination.json` manage coordination state
(`sessionStart` initializes it, `sessionEnd` cleans it up; cross-OS `bash`/`powershell`).

For parallel subagent coordination: `/fleet`. For async cloud coding agent: `/delegate`.

---

## Templates

Reusable infrastructure and workflow templates in `templates/`:

- `ecs-service/` — ECS service template
- `github-workflow/` — GitHub Actions workflow
- `gitlab-ci/` — GitLab CI pipeline
- `terraform-module/` — Terraform module scaffold

---

## General Preferences

### Communication
- Language: Spanish (casual) for conversation, English for code and comments
- Technical documentation: English or Spanish depending on context

### Principles
- Security first: never expose credentials or sensitive data
- Simplicity: prefer simple, maintainable solutions over complex ones
- DRY: modularize and reuse
- Infrastructure as Code: everything versionable and reproducible
- Documentation: self-documenting code + README when needed

### Output style
- Complete, functional code — not partial snippets
- Include error handling
- Use variables for configurable values
- Explanatory comments in complex sections

---

## Environment Variables

| Variable | Description | Required |
|----------|-------------|----------|
| `NOTION_TOKEN` | Notion integration token | For MCP Notion |
| `GITHUB_TOKEN` | GitHub Personal Access Token | For MCP GitHub |
| `OBSIDIAN_VAULT_PATH` | Path to Obsidian vault | For MCP Obsidian |

---

## References

Agent body content sourced from `Lkodestyle/claude-agents`. Update via:
```bash
CLAUDE_AGENTS_DIR=/path/to/claude-agents/.claude/agents ./dev/sync-from-core.sh
```

See `CONTEXT.md` for full architecture decisions, portability map, and build status.
