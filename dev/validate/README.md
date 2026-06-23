# dev/validate — Containerized validation harness

Runs the repo's best-practices checks inside a clean Linux container with the
**GitHub Copilot CLI** installed. Two layers:

1. **Structural checks** (no auth) — JSON validity, hook events, Copilot tool
   names, name/filename match, no Claude prose, no leftover stubs. Mirror of the
   `best-practices-validator` criteria C1, C2, C4, C5, C6, C8.
2. **Live smoke test** (needs a token) — asks the Copilot CLI which agent should
   handle an AWS-cost prompt and checks it auto-selects `finops` (criterion C3).

## Requirements

- Docker Engine running (Docker Desktop started on Windows/macOS).
- For the live test: a GitHub account on any Copilot plan, exposed as `GH_TOKEN`.
  See [Installing Copilot CLI](https://docs.github.com/en/copilot/how-tos/set-up/install-copilot-cli).

## Build

From the **repo root**:

```bash
docker build -f dev/validate/Dockerfile -t copilot-agents-validate .
```

## Run

Structural checks only (no credentials):

```bash
docker run --rm copilot-agents-validate
```

Including the live agent auto-selection test:

```bash
# bash / WSL / macOS
docker run --rm -e GH_TOKEN="$GH_TOKEN" copilot-agents-validate
```

```powershell
# PowerShell
docker run --rm -e GH_TOKEN=$env:GH_TOKEN copilot-agents-validate
```

## Exit codes

- `0` — all blocking checks passed.
- `1` — at least one check failed (details in the `FAIL` lines).

## Known limitation — live test needs a paid Copilot plan

The live C3 probe calls the GitHub Copilot inference API, which requires an account
**entitled to Copilot** (a paid plan). Symptoms when the account is not entitled:

- The fine-grained PAT page does not offer the **"Copilot Requests"** account permission.
- `GET https://api.github.com/copilot_internal/v2/token` returns **403 Forbidden**.
- The probe reports `Authentication failed` and is recorded as `WARN` (not a repo failure).

Copilot **Free** does not grant CLI inference via PAT. Verify your plan at
https://github.com/settings/copilot. The structural checks (everything except C3)
run fully without any Copilot entitlement.

## Notes

- The live test uses programmatic mode: `copilot -p "..." --allow-all-tools`.
  `--allow-all-tools` is safe here because the container is ephemeral and only
  contains this repo.
- Without credentials the live test is skipped (reported as `SKIP`), not failed.
- The same structural checks can be run on the host with `bash dev/validate/validate.sh`
  if you have `bash` + `node` available.
