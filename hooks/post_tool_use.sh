#!/bin/bash
# PostToolUse — audit log di ogni file modificato

INPUT=$(cat)
TOOL=$(echo "$INPUT" | jq -r '.tool_name // ""' 2>/dev/null)

if [ "$TOOL" = "Edit" ] || [ "$TOOL" = "Write" ]; then
  FILE=$(echo "$INPUT" | jq -r '.tool_input.file_path // "?"' 2>/dev/null)
  LOG_FILE="$HOME/.claude/edit_log.txt"
  mkdir -p "$(dirname "$LOG_FILE")"
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] $(basename "$(pwd)"): $FILE" >> "$LOG_FILE"
fi

exit 0
