#!/usr/bin/env bash
# validate.sh — structural validation for the copilot-agents hub.
#
# Runs the mechanical subset of the best-practices-validator criteria (C1, C2,
# C5, C6, C8). These need no GitHub auth. If a Copilot-enabled token is present
# (GH_TOKEN / GITHUB_TOKEN / COPILOT_PROVIDER_API_KEY), it additionally runs a
# live `copilot` smoke test (C3 auto-selection).
#
# Exit code: 0 if all blocking checks pass, 1 otherwise.

set -uo pipefail

AGENTS_DIR=".github/agents"
SKILLS_DIR=".github/skills"
VALIDATORS_DIR="validators"
# Skills live one subdirectory deep as <name>/SKILL.md; hooks as .github/hooks/*.json.
SKILL_FILES=( "$SKILLS_DIR"/*/SKILL.md )
HOOK_FILES=( .github/hooks/*.json )
fail=0

section() { printf '\n=== %s ===\n' "$1"; }
pass()    { printf '  PASS  %s\n' "$1"; }
err()     { printf '  FAIL  %s\n' "$1"; fail=1; }

section "Environment"
node --version
if command -v copilot >/dev/null 2>&1; then
  echo "copilot CLI: $(copilot --version 2>/dev/null || echo 'installed')"
else
  echo "copilot CLI: NOT FOUND"
fi

# --- C-JSON: config files parse ---------------------------------------------
section "C4/C5 — JSON config validity"
json_files=( .mcp.json )
for hk in "${HOOK_FILES[@]}"; do [ -e "$hk" ] && json_files+=( "$hk" ); done
for f in "${json_files[@]}"; do
  if node -e "JSON.parse(require('fs').readFileSync(process.argv[1],'utf8'))" "$f" 2>/dev/null; then
    pass "$f parses"
  else
    err "$f is not valid JSON"
  fi
done

# Hooks use only real lifecycle events.
for hk in "${HOOK_FILES[@]}"; do
  [ -e "$hk" ] || continue
  bad_events=$(node -e '
    const h=JSON.parse(require("fs").readFileSync(process.argv[1],"utf8")).hooks||{};
    const ok=new Set(["sessionStart","sessionEnd","userPromptSubmitted","preToolUse","postToolUse","agentStop","subagentStop","errorOccurred"]);
    console.log(Object.keys(h).filter(k=>!ok.has(k)).join(","));
  ' "$hk")
  [ -z "$bad_events" ] && pass "$hk uses only valid lifecycle events" \
    || err "$hk contains unknown events: $bad_events"
done

# --- C2: Copilot-native tool names (frontmatter only) -----------------------
# Only the YAML frontmatter is inspected; body prose (e.g. a "Bash" entry under
# a Scripting list) is not a tool declaration and must not trip this check.
section "C2 — Copilot tool identifiers"
c2=0
for f in "$AGENTS_DIR"/*.md "${SKILL_FILES[@]}"; do
  [ -e "$f" ] || continue
  fm=$(awk 'NR==1 && $0 !~ /^---[[:space:]]*$/ {exit} {print} /^---[[:space:]]*$/ {c++; if(c==2) exit}' "$f")
  if printf '%s\n' "$fm" \
       | grep -nE '^[[:space:]]*-[[:space:]]*(Read|Glob|Grep|Edit|Write|Bash|MultiEdit|WebFetch|Task)[[:space:]]*$' >/dev/null; then
    err "Claude tool identifier in frontmatter of $f"
    c2=1
  fi
done
[ "$c2" -eq 0 ] && pass "no Claude tool identifiers in agent/skill frontmatter"

# --- C1: name matches filename (agents) / directory (skills) -----------------
section "C1 — frontmatter name matches location"
c1=0
for f in "$AGENTS_DIR"/*.md; do
  [ -e "$f" ] || continue
  n=$(grep -m1 '^name:' "$f" | sed 's/name:[[:space:]]*//; s/[[:space:]]*$//')
  b=$(basename "$f" .md)
  if [ "$n" != "$b" ]; then err "name mismatch in $f (name='$n')"; c1=1; fi
done
# Skills are <name>/SKILL.md — the frontmatter name must match the directory name.
for f in "${SKILL_FILES[@]}"; do
  [ -e "$f" ] || continue
  n=$(grep -m1 '^name:' "$f" | sed 's/name:[[:space:]]*//; s/[[:space:]]*$//')
  d=$(basename "$(dirname "$f")")
  if [ "$n" != "$d" ]; then err "name mismatch in $f (name='$n', dir='$d')"; c1=1; fi
done
[ "$c1" -eq 0 ] && pass "all agent names match filename and skill names match their directory"

# --- C6: no Claude-specific prose in shipped bodies -------------------------
section "C6 — no Claude-specific prose"
if grep -rniE '\.claude/|context router|postcompact|superpowers|skill-creator|MUST BE USED' \
     "$AGENTS_DIR" "$SKILLS_DIR" 2>/dev/null; then
  err "Claude-specific prose found in an agent/skill body"
else
  pass "no Claude-specific prose in agents/skills"
fi

# --- C8: no leftover stubs --------------------------------------------------
section "C8 — no leftover stubs"
if grep -rniE 'not yet implemented|to be defined|TODO: implement' \
     "$AGENTS_DIR" "$SKILLS_DIR" "$VALIDATORS_DIR" mcp 2>/dev/null \
     | grep -v 'grep -rni'; then
  err "leftover stub/TODO found in a shipped deliverable"
else
  pass "no leftover stubs in agents/skills/validators/mcp"
fi

# --- C3 (optional): live Copilot agent auto-selection smoke test ------------
section "C3 — live Copilot smoke test (optional)"
if [ -n "${GH_TOKEN:-}${GITHUB_TOKEN:-}${COPILOT_PROVIDER_API_KEY:-}" ] && command -v copilot >/dev/null 2>&1; then
  echo "Credentials detected — running live agent auto-selection probe..."
  out=$(copilot -p "Which custom agent in .github/agents should handle: 'reduce my monthly AWS bill'? Reply with only the agent name." \
        --allow-all-tools 2>&1) || true
  echo "$out"
  if echo "$out" | grep -qi 'finops'; then
    pass "Copilot auto-selected the finops agent"
  else
    echo "  WARN  could not confirm finops auto-selection (review output above)"
  fi
else
  echo "  SKIP  no credentials (set GH_TOKEN) or copilot CLI missing — structural checks only"
fi

section "Result"
if [ "$fail" -eq 0 ]; then
  echo "ALL BLOCKING CHECKS PASSED"
  exit 0
else
  echo "VALIDATION FAILED — see FAIL lines above"
  exit 1
fi
