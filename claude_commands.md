# Claude Code — Custom Commands e Template di Risposta

> Per hook: `claude_hooks.md`. Per comandi built-in: `claude_terminal.md`.

---

## Custom Slash Commands

Puoi creare i tuoi slash command creando file `.md` in `.claude/commands/`.

```
.claude/
  commands/
    review-pr.md       → /review-pr
    deploy-check.md    → /deploy-check
    bug-report.md      → /bug-report
```

Claude legge il contenuto del file come prompt e lo esegue.

### Struttura base

```markdown
<!-- .claude/commands/review-pr.md -->
Fai una review della PR corrente. Controlla:
- Potenziali bug o regressioni
- Violazioni delle convenzioni del progetto
- Problemi di sicurezza evidenti

Rispondi in italiano, sii conciso.
```

Invocazione: `/review-pr`

---

### Argomenti con `$ARGUMENTS`

`$ARGUMENTS` è la variabile ufficiale per passare input al comando.

```markdown
<!-- .claude/commands/explain.md -->
Spiega il seguente concetto o file in modo semplice, senza gergo: $ARGUMENTS
```

Invocazione: `/explain src/auth/middleware.ts`  
Claude riceve: *"Spiega il seguente concetto... src/auth/middleware.ts"*

Puoi usare `$ARGUMENTS` più volte nello stesso file.

---

## Template di Risposta con `{TAG}`

Non è una feature nativa di Claude Code — è un **pattern di prompt engineering** che funziona perché Claude interpreta i `{TAG}` come istruzioni di struttura.

Inserisci placeholder `{TAG}` nel file del comando: Claude li legge come "cosa mettere qui".

### Esempio: bug report strutturato

```markdown
<!-- .claude/commands/bug-report.md -->
Analizza il problema descritto: $ARGUMENTS

Rispondi esattamente in questo formato:

**{SUMMARY}**
Una riga che descrive il bug.

**{ROOT_CAUSE}**
Causa tecnica precisa con riferimento al file/riga se identificabile.

**{IMPACT}**
Chi o cosa è impattato (utenti, funzionalità, performance).

**{FIX}**
Step concreti per risolvere. Se hai già il fix, mostralo come diff.

**{PREVENTION}**
Come evitare che si ripeta (test, validazione, lint rule, ecc.).
```

Invocazione: `/bug-report utenti non riescono a fare login dopo il deploy di stamattina`

---

### Esempio: ADR (Architecture Decision Record)

```markdown
<!-- .claude/commands/adr.md -->
Scrivi un ADR per la seguente decisione architetturale: $ARGUMENTS

**{TITOLO}**
ADR-[numero]: [titolo breve]

**{CONTESTO}**
Perché questa decisione è necessaria. Quale problema risolve.

**{OPZIONI_CONSIDERATE}**
Lista delle alternative valutate con pro/contro per ognuna.

**{DECISIONE}**
Cosa abbiamo scelto e perché.

**{CONSEGUENZE}**
Impatto positivo e negativo della decisione. Trade-off accettati.
```

---

### Esempio: code review con severità

```markdown
<!-- .claude/commands/cr.md -->
Review del codice che ti mostrerò o del file: $ARGUMENTS

Per ogni problema trovato usa questo formato:

{CRITICAL} — blocca il merge, rischio bug/security
{MAJOR} — importante ma non bloccante
{MINOR} — style, naming, leggibilità
{SUGGESTION} — idee opzionali di miglioramento

Raggruppa per file. Nessun problema = scrivi {LGTM}.
```

---

## Scope dei Commands

| Posizione | Scope | Invocazione |
|-----------|-------|-------------|
| `.claude/commands/` (progetto) | Solo nel progetto corrente | `/nome-comando` |
| `~/.claude/commands/` (globale) | In qualsiasi progetto | `/nome-comando` |

I comandi globali sono utili per template riutilizzabili ovunque (review, ADR, bug report).

---

## Pattern Utili

### Combinare TAG e contesto dinamico da hook

Il `SessionStart` hook inietta dati come `GIT_BRANCH`, `TODO_COUNT` ecc. nel contesto di Claude. I custom command possono sfruttarli:

```markdown
<!-- .claude/commands/standup.md -->
Basandoti sul contesto della sessione (branch, commit recenti, file modificati),
genera un aggiornamento standup in questo formato:

**{IERI}**
Cosa è stato completato (dai commit recenti).

**{OGGI}**
Su cosa sto lavorando (dal branch corrente e file modificati).

**{BLOCKERS}**
Eventuali TODO/FIXME critici o warning nel contesto.
```

### Template con istruzioni di formato rigido

Se vuoi output sempre uguale (es. per copiarlo in Jira, Notion, Slack):

```markdown
<!-- .claude/commands/jira-ticket.md -->
Crea un ticket Jira per: $ARGUMENTS

Usa ESATTAMENTE questo formato, nessuna aggiunta:

h2. {SUMMARY}
[una riga]

h3. Description
{DESCRIPTION}

h3. Acceptance Criteria
{AC_LIST}
- [ ] criterio 1
- [ ] criterio 2

h3. Technical Notes
{TECH_NOTES}

Priority: {PRIORITY} (Blocker/Critical/Major/Minor)
```

---

## Limiti e Note

- `$ARGUMENTS` è l'unica variabile ufficiale — tutto il resto è interpretazione di Claude
- I `{TAG}` non sono sintassi Claude Code: funzionano perché Claude capisce il contesto, non per parsing meccanico
- Se Claude ignora il formato, aggiungi "Usa ESATTAMENTE questo formato, nessuna deviazione"
- I file di comando supportano markdown completo — puoi includere esempi, tabelle, codice
