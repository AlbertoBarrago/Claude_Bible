# Claude Code — Guida Pratica per il Team

> Prerequisiti: Claude Code installato, API key configurata, basi di utilizzo già note.

---

## Cos'è un Hook?

Gli hook sono **script shell** che Claude Code esegue automaticamente in risposta a eventi specifici della sessione. Permettono di iniettare contesto, bloccare azioni pericolose, notificare, loggare — senza toccare il prompt.

Si configurano in `.claude/settings.json` (progetto) o `~/.claude/settings.json` (globale).

```json
{
  "hooks": {
    "NomeEvento": [
      {
        "matcher": "NomeStrumento",
        "hooks": [
          {
            "type": "command",
            "command": "bash ./hooks/mio_script.sh"
          }
        ]
      }
    ]
  }
}
```

Il campo `matcher` filtra per nome dello strumento (es. `"Bash"`, `"Edit"`). Lascialo vuoto `""` per catturare tutto.

Gli hook ricevono contesto via **stdin come JSON** e comunicano con Claude via **stdout** (testo = messaggio a Claude) e **exit code** (non-zero = blocca l'azione).

---

## I 5 Hook Disponibili

### 1. `SessionStart`
**Quando:** All'avvio di ogni sessione Claude Code.  
**Input stdin:** `{ "session_id": "...", "cwd": "..." }`  
**Uso tipico:** Iniettare contesto dinamico nel sistema di Claude — stato git, tipo progetto, warning su branch protetti, TODO count. L'output va al contesto di Claude, **non è visibile all'utente nel chat UI**.  
**Non può bloccare** l'avvio (exit code ignorato).

```bash
# Contesto strutturato key-value — leggibile da Claude, non da umani
echo "PROJECT: $(basename $(pwd))"
echo "GIT_BRANCH: $(git branch --show-current 2>/dev/null)"
echo "GIT_MODIFIED: $(git status --porcelain 2>/dev/null | grep -c '^ M\|^M' || echo 0)"
if git branch --show-current 2>/dev/null | grep -qiE '^main$|^master$'; then
  echo "WARNING: on protected branch — confirm destructive ops before executing"
fi
```

> **Nota:** Per contesto statico (convenzioni, stack, comandi) usa `CLAUDE.md`. Il `SessionStart` è per dati dinamici che cambiano ad ogni sessione (branch corrente, file modificati, ecc.).

---

### 2. `UserPromptSubmit`
**Quando:** Ogni volta che l'utente invia un messaggio, prima che Claude lo elabori.  
**Input stdin:** `{ "prompt": "testo del messaggio utente", ... }`  
**Uso tipico:** Arricchire il prompt con contesto (es. aggiungere lingua, ticket ID, environment), logging, rate limiting interno.  
**Può modificare il prompt** stampando su stdout. Può **bloccare** (exit code non-zero + messaggio di errore su stderr).

```bash
# Aggiunge automaticamente il branch corrente al prompt
BRANCH=$(git branch --show-current 2>/dev/null)
echo "Contesto: branch git '$BRANCH'."
```

---

### 3. `PreToolUse`
**Quando:** Prima che Claude esegua qualsiasi strumento (Bash, Edit, Write, Read...).  
**Input stdin:** `{ "tool_name": "Bash", "tool_input": { "command": "rm -rf /" }, ... }`  
**Uso tipico:** Sicurezza (bloccare comandi distruttivi), audit log, approvazioni custom.  
**Può bloccare** stampando su stderr e uscendo con codice non-zero.

```bash
# Blocca rm -rf
COMMAND=$(jq -r '.tool_input.command // ""' 2>/dev/null)
if echo "$COMMAND" | grep -qE 'rm\s+-rf\s+/'; then
  echo "BLOCCATO: rm -rf / non consentito" >&2
  exit 1
fi
```

---

### 4. `PostToolUse`
**Quando:** Dopo che Claude ha eseguito uno strumento, prima di continuare.  
**Input stdin:** `{ "tool_name": "...", "tool_input": {...}, "tool_response": {...}, ... }`  
**Uso tipico:** Logging delle operazioni, notifiche (es. Slack quando finisce un task lungo), metriche, audit trail.  
**Non può bloccare** l'esecuzione già avvenuta.

```bash
# Logga ogni file modificato
TOOL=$(jq -r '.tool_name' 2>/dev/null)
if [ "$TOOL" = "Edit" ] || [ "$TOOL" = "Write" ]; then
  FILE=$(jq -r '.tool_input.file_path // "?"')
  echo "[$(date '+%H:%M:%S')] Modificato: $FILE" >> ~/.claude/edit_log.txt
fi
```

---

### 5. `Stop`
**Quando:** Quando Claude termina una risposta (fine turno).  
**Input stdin:** `{ "stop_reason": "end_turn", ... }`  
**Uso tipico:** Notifiche "Claude ha finito", riepilogo sessione, push automatico su log condiviso.  
**Non può bloccare**.

```bash
# Notifica macOS quando Claude finisce
osascript -e 'display notification "Claude ha finito!" with title "Claude Code"'
```

---

## Tabella Riassuntiva

| Hook              | Quando scatta          | Può bloccare | Può modificare |
|-------------------|------------------------|:------------:|:--------------:|
| `SessionStart`    | Avvio sessione         | No           | No             |
| `UserPromptSubmit`| Invio messaggio        | Si           | Si (prompt)    |
| `PreToolUse`      | Prima di ogni tool     | Si           | No             |
| `PostToolUse`     | Dopo ogni tool         | No           | No             |
| `Stop`            | Fine risposta Claude   | No           | No             |

---

## Demo: SessionStart con Info Progetto

File: `hooks/session_start.sh`  
Configurazione: `.claude/settings.json`

L'hook emette contesto strutturato key-value che Claude riceve come system context:

```
PROJECT: Guide
TYPE: React
DIR: /Users/albz/code/Guide
DATE: 2026-04-24
GIT_BRANCH: feature/auth
GIT_MODIFIED: 3
GIT_UNTRACKED: 1
GIT_STAGED: 0
GIT_RECENT: abc1234 fix login|def5678 add tests|
TODO_COUNT: 12
```

Claude usa questi dati automaticamente nelle risposte (es. avverte se sei su `main`, tiene conto dei file modificati). L'utente non vede questo output direttamente.

---

## Pattern Avanzati Utili

### CLAUDE.md — Il Contesto Permanente
Metti un `CLAUDE.md` nella root del progetto. Claude lo legge automaticamente ad ogni sessione. Tienilo aggiornato con:
- Stack e versioni
- Comandi di build/test
- Convenzioni del team
- Cosa NON toccare

### Subagent Paralleli
```
"Leggi i file A e B in parallelo poi dimmi le differenze"
```
Claude lancia due operazioni contemporaneamente. Utile per review, confronti, analisi multi-file.

### Modalità Pianificazione
```
"Prima dimmi cosa faresti, poi aspetta la mia approvazione"
```
Claude espone il piano senza eseguire. Ottimo prima di refactoring grossi.

### Contesto Esplicito nel Prompt
Invece di: *"sistemami il bug"*  
Scrivi: *"In `src/auth/login.ts:47` il token non viene invalidato al logout. Fix solo quella funzione, non toccare il middleware."*

---

## Errori Comuni

| Errore | Fix |
|--------|-----|
| Claude modifica file non voluti | Specifica sempre il path esatto nel prompt |
| Risposta troppo generica | Aggiungi stack, versione, vincoli nel prompt |
| Hook non parte | Controlla path assoluto e permessi (`chmod +x`) |
| Hook blocca tutto | Exit code 0 = OK, non-zero = blocca. Testa lo script da solo prima |

---

## Risorse

- Documentazione ufficiale: `claude.ai/docs` (sezione Claude Code)  
- Settings locali: `~/.claude/settings.json`  
- Settings progetto: `.claude/settings.json`  
- Log sessione: `~/.claude/logs/`
