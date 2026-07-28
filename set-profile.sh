#!/usr/bin/env bash
# Set the worker model profile across all agent files.
# Usage: ./set-profile.sh [budget|balanced|max]
set -euo pipefail

PROFILE="${1:-balanced}"
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/agents"
[ -d "$DIR" ] || DIR="$(pwd)/agents"
[ -d "$DIR" ] || { echo "No .claude/agents directory found." >&2; exit 1; }

case "$PROFILE" in
  budget)   R=haiku;  S=sonnet; I=sonnet; C=sonnet; A=sonnet; E=sonnet; T=haiku ;;
  balanced) R=sonnet; S=opus;   I=sonnet; C=opus;   A=sonnet; E=sonnet; T=haiku ;;
  max)      R=opus;   S=fable;  I=opus;   C=opus;   A=sonnet; E=sonnet; T=haiku ;;
  *) echo "Usage: $0 [budget|balanced|max]" >&2; exit 1 ;;
esac

set_model() {  # $1 = agent file stem, $2 = model
  local f="$DIR/$1.md"
  [ -f "$f" ] || { echo "  missing  $1.md"; return; }
  # Replace the model: line only inside the frontmatter block (first 20 lines)
  awk -v m="$2" 'NR<=20 && /^model:/ { print "model: " m; next } { print }' "$f" > "$f.tmp"
  mv "$f.tmp" "$f"
  printf '  %-20s %s\n' "$1" "$2"
}

echo "Applying '$PROFILE' profile to $DIR"
set_model design-researcher "$R"
set_model signature-builder "$S"
set_model ui-implementer    "$I"
set_model design-critic     "$C"
set_model a11y-auditor      "$A"
set_model seo-auditor       "$E"
set_model token-auditor     "$T"

echo
echo "Lead model is set at launch, not here:"
case "$PROFILE" in
  budget)   echo "  claude --model opus" ;;
  balanced) echo "  claude --model opus" ;;
  max)      echo "  claude --model fable" ;;
esac
echo "Check this prints 'unset':  echo \"\${CLAUDE_CODE_SUBAGENT_MODEL:-unset}\""
