#!/bin/bash
# PreToolUse — blocca comandi distruttivi

INPUT=$(cat)
COMMAND=$(echo "$INPUT" | jq -r '.tool_input.command // ""' 2>/dev/null)

# Blocca rm -rf su path root o home
if echo "$COMMAND" | grep -qE 'rm\s+(-[a-z]*f[a-z]*r?[a-z]*|-rf|-fr)\s+(/|~|/home|/Users)'; then
  echo "Hook BLOCCATO: comando rm -rf su path di sistema non consentito." >&2
  exit 1
fi

# Blocca drop database senza conferma esplicita
if echo "$COMMAND" | grep -qiE 'DROP\s+DATABASE'; then
  echo "Hook BLOCCATO: DROP DATABASE intercettato. Esegui manualmente se intenzionale." >&2
  exit 1
fi

exit 0
