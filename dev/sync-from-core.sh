#!/usr/bin/env bash
# sync-from-core.sh
#
# Pulls agent bodies from Lkodestyle/claude-agents and updates the committed
# bodies in .github/agents/. Requires that claude-agents is cloned locally.
#
# copilot-agents is self-contained: all agent bodies are committed directly in
# .github/agents/. This script is only needed if you have claude-agents available
# and want to propagate body changes from there.
#
# Pre-requisites:
#   - Lkodestyle/claude-agents must be cloned locally
#   - CLAUDE_AGENTS_DIR must point to its .claude/agents/ directory
#
# Usage:
#   CLAUDE_AGENTS_DIR=/path/to/claude-agents/.claude/agents ./dev/sync-from-core.sh
#
# What it does:
#   1. Reads each agent .md from the Claude repo (body only, strips frontmatter)
#   2. Keeps the existing Copilot frontmatter already committed in .github/agents/
#      (descriptions + remapped tools are hand-optimized — never overwritten)
#   3. Writes <existing Copilot frontmatter> + <fresh body from core> to the target
#   4. Leaves coordinator.md and any Copilot-only agents untouched
#
# Options:
#   --check     Report which bodies differ from core; make no changes. Exit 1 if drift.
#   --dry-run   Show what would be written; make no changes.

set -euo pipefail

CLAUDE_AGENTS_DIR="${CLAUDE_AGENTS_DIR:-}"
COPILOT_AGENTS_DIR=".github/agents"

MODE="apply"
case "${1:-}" in
  --check)   MODE="check" ;;
  --dry-run) MODE="dry-run" ;;
  "")        MODE="apply" ;;
  *) echo "[sync] ERROR: unknown option '$1' (use --check or --dry-run)"; exit 2 ;;
esac

AGENTS=(
  architecture terraform aws azure kubernetes
  docker cicd databases monitoring networking
  programming web mobile finops security
)

if [[ -z "$CLAUDE_AGENTS_DIR" ]]; then
  echo "[sync] ERROR: CLAUDE_AGENTS_DIR is not set."
  echo "[sync] Usage: CLAUDE_AGENTS_DIR=/path/to/claude-agents/.claude/agents ./dev/sync-from-core.sh [--check|--dry-run]"
  exit 1
fi

if [[ ! -d "$CLAUDE_AGENTS_DIR" ]]; then
  echo "[sync] ERROR: Directory not found: $CLAUDE_AGENTS_DIR"
  exit 1
fi

# Print the YAML frontmatter block (both '---' delimiters inclusive).
# Emits nothing if the file does not start with '---'.
extract_frontmatter() {
  awk 'NR==1 && $0 !~ /^---[[:space:]]*$/ { exit }
       { print }
       /^---[[:space:]]*$/ { c++; if (c==2) exit }' "$1"
}

# Print the body (everything after the second '---').
# If the file has no frontmatter, prints the whole file.
strip_frontmatter() {
  if [[ "$(head -n1 "$1")" != "---" ]]; then
    cat "$1"
    return
  fi
  awk 'c>=2 { print } /^---[[:space:]]*$/ { c++ }' "$1"
}

echo "[sync] Source: $CLAUDE_AGENTS_DIR"
echo "[sync] Target: $COPILOT_AGENTS_DIR"
echo "[sync] Mode:   $MODE"
echo ""

drift=0
changed=0
missing=0

for agent in "${AGENTS[@]}"; do
  src="$CLAUDE_AGENTS_DIR/${agent}.md"
  dst="$COPILOT_AGENTS_DIR/${agent}.md"

  if [[ ! -f "$src" ]]; then
    echo "[sync] MISSING in core: ${agent}.md — skipping"
    missing=$((missing+1))
    continue
  fi
  if [[ ! -f "$dst" ]]; then
    echo "[sync] MISSING target:  ${agent}.md — skipping (frontmatter must exist first)"
    missing=$((missing+1))
    continue
  fi

  fm="$(extract_frontmatter "$dst")"
  if [[ -z "$fm" ]]; then
    echo "[sync] NO FRONTMATTER: ${dst} — skipping"
    missing=$((missing+1))
    continue
  fi

  tmp="$(mktemp)"
  {
    printf '%s\n\n' "$fm"
    strip_frontmatter "$src"
  } > "$tmp"

  if cmp -s "$tmp" "$dst"; then
    echo "[sync] up-to-date: ${agent}.md"
    rm -f "$tmp"
    continue
  fi

  case "$MODE" in
    check)
      echo "[sync] DRIFT: ${agent}.md body differs from core"
      drift=$((drift+1))
      rm -f "$tmp"
      ;;
    dry-run)
      echo "[sync] would update: ${agent}.md"
      changed=$((changed+1))
      rm -f "$tmp"
      ;;
    apply)
      mv "$tmp" "$dst"
      echo "[sync] updated: ${agent}.md"
      changed=$((changed+1))
      ;;
  esac
done

echo ""
echo "[sync] Done. changed=$changed missing=$missing drift=$drift (mode=$MODE)"
echo "[sync] Note: coordinator.md and Copilot-only agents are intentionally never synced."

if [[ "$MODE" == "check" && "$drift" -gt 0 ]]; then
  exit 1
fi
