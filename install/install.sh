#!/usr/bin/env bash
# Installs the task-handoff skill for Claude Code on Linux / macOS.
# Safe to run more than once: nothing is overwritten without a backup,
# and blocks that already exist are not added again.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CLAUDE_DIR="${HOME}/.claude"
SKILL_SRC="${REPO_DIR}/skills/task-handoff/SKILL.md"
SKILL_DST="${CLAUDE_DIR}/skills/task-handoff"
CLAUDE_MD="${CLAUDE_DIR}/CLAUDE.md"
SETTINGS="${CLAUDE_DIR}/settings.json"
HOOKS_EXAMPLE="${REPO_DIR}/examples/settings.hooks.json"
WITH_HOOKS=1
LANG_CODE=en

while [ $# -gt 0 ]; do
  case "$1" in
    --no-hooks) WITH_HOOKS=0 ;;
    --lang) shift; LANG_CODE="${1:-}" ;;
    --lang=*) LANG_CODE="${1#--lang=}" ;;
    -h|--help)
      echo "Usage: install.sh [--lang en|ru] [--no-hooks]"
      echo "  --lang en|ru  language of handoff files (default: en)"
      echo "  --no-hooks    do not touch ~/.claude/settings.json"
      exit 0 ;;
    *) echo "Unknown option: $1" >&2; exit 1 ;;
  esac
  shift
done

case "$LANG_CODE" in
  en) RULE_FILE="${REPO_DIR}/examples/CLAUDE.md" ;;
  ru) RULE_FILE="${REPO_DIR}/examples/CLAUDE.ru.md" ;;
  *) echo "Unsupported language: '$LANG_CODE' (use en or ru)" >&2; exit 1 ;;
esac

say() { printf '\033[1;32m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!!\033[0m %s\n' "$*"; }

[ -f "$SKILL_SRC" ] || { echo "SKILL.md not found: $SKILL_SRC" >&2; exit 1; }

# 1. Skill
mkdir -p "$SKILL_DST"
cp "$SKILL_SRC" "$SKILL_DST/SKILL.md"
say "Skill installed: $SKILL_DST/SKILL.md"

# 2. CLAUDE.md rule (appended, never overwritten)
mkdir -p "$CLAUDE_DIR"
if [ -f "$CLAUDE_MD" ] && grep -q '^## Handoff' "$CLAUDE_MD"; then
  say "CLAUDE.md already has a Handoff section, skipped (to change the language, edit or remove that section and run again)"
else
  { [ -s "$CLAUDE_MD" ] && echo ""; cat "$RULE_FILE"; } >> "$CLAUDE_MD"
  say "Handoff rule ($LANG_CODE) appended to $CLAUDE_MD"
fi

# 3. Handoff folder on Linux servers
if [ "$(uname -s)" = "Linux" ]; then
  mkdir -p "${HOME}/handoffs"
  chmod 700 "${HOME}/handoffs"
  say "Handoff folder ready: ${HOME}/handoffs (chmod 700)"
fi

# 4. Hooks in settings.json
if [ "$WITH_HOOKS" -eq 1 ]; then
  if [ ! -f "$SETTINGS" ]; then
    cp "$HOOKS_EXAMPLE" "$SETTINGS"
    say "Created $SETTINGS with handoff hooks"
  elif grep -q 'task-handoff\|handoff file' "$SETTINGS"; then
    say "Hooks already present in $SETTINGS, skipped"
  elif command -v jq >/dev/null 2>&1; then
    if jq -e '.hooks.SessionStart or .hooks.PreCompact' "$SETTINGS" >/dev/null 2>&1; then
      warn "$SETTINGS already has SessionStart/PreCompact hooks. Add the handoff hooks by hand, see examples/settings.hooks.json"
    else
      backup="${SETTINGS}.bak.$(date +%Y%m%d%H%M%S)"
      cp "$SETTINGS" "$backup"
      jq -s '.[0] * .[1]' "$SETTINGS" "$HOOKS_EXAMPLE" > "${SETTINGS}.tmp" && mv "${SETTINGS}.tmp" "$SETTINGS"
      say "Hooks merged into $SETTINGS (backup: $backup)"
    fi
  else
    warn "jq is not installed, $SETTINGS left unchanged. Add hooks by hand from examples/settings.hooks.json or install jq and run again"
  fi
fi

say "Done. Restart Claude Code, then check with /skills, /memory and /hooks."
