# Claude Code — Agents

> Per comandi custom: `claude_commands.md`. Per hook: `claude_hooks.md`.  
> Esempi e template agenti: cartella `Agents/`.

---

## Cosa sono gli Agenti

Un **agente** è un'istanza di Claude lanciata dal Claude principale per eseguire un task in isolamento. Ha il suo contesto, i suoi tool, e non vede la conversazione principale.

```
[Tu] → [Claude principale] → lancia → [Agente A]
                           → lancia → [Agente B]  ← parallelo
                           → lancia → [Agente C]
                          ↑
                   raccoglie risultati
                   e risponde a te
```

Il Claude principale delega, coordina e sintetizza. Gli agenti eseguono.

---

## Perché usarli

| Problema | Soluzione con agenti |
|----------|---------------------|
| Task che genera troppo output (inquina il contesto) | Agente isolato — solo il risultato torna |
| Più ricerche/analisi indipendenti | Agenti in parallelo — dimezza i tempi |
| Task rischiosi su codice in produzione | `isolation: worktree` — lavora su copia git isolata |
| Domanda aperta su un codebase grande | Agente `Explore` — specializzato in ricerca |
| Serve una "seconda opinione" indipendente | Agente senza contesto della conversazione principale |

---

## Tipi di Agenti Built-in

| Tipo | Tool disponibili | Uso ideale |
|------|-----------------|------------|
| `general-purpose` | Tutti | Task complessi, ricerca multi-step |
| `Explore` | Tutti tranne Edit/Write/Agent | Esplorazione codebase, ricerca pattern |
| `Plan` | Tutti tranne Agent/Edit/Write | Pianificazione architetturale |
| `claude-code-guide` | Bash, Read, WebFetch, WebSearch | Domande su Claude Code / API Anthropic |
| `statusline-setup` | Read, Edit | Configurare la status line |

---

## Agenti Custom

Puoi creare agenti personalizzati in `.claude/agents/` con file markdown.

```
.claude/
  agents/
    bug-reviewer.md     → agente specializzato in bug review
    doc-writer.md       → agente per documentazione
    security-audit.md   → agente per security review
```

### Struttura di un agente custom

```markdown
---
name: nome-agente
description: descrizione — usata da Claude per decidere quando lanciarlo
tools: [Read, Bash, WebSearch]
---

System prompt dell'agente: ruolo, vincoli, formato output.
```

Il campo `description` è critico: Claude lo usa per selezionare l'agente giusto automaticamente.

---

## Come Claude lancia un Agente

### Manuale (tu chiedi)
```
Usa un subagente per esplorare il codebase e capire come funziona l'autenticazione.
```

### Automatico (Claude decide)
Claude lancia agenti autonomamente quando:
- Il task è troppo verboso per il contesto principale
- Servono operazioni parallele indipendenti
- La ricerca richiede molte letture di file

### Con isolamento git (worktree)
```
Lavora su questa feature in un worktree isolato.
```
Claude crea un branch temporaneo, l'agente lavora lì. Merge solo se approvi.

---

## Modalità Parallela

Puoi chiedere esplicitamente agenti in parallelo:

```
Analizza in parallelo src/auth/ e src/payments/ e dimmi quale ha più debito tecnico.
```

```
Lancia due agenti: uno che cerca tutti i TODO critici, uno che cerca vulnerabilità SQL injection.
```

Gli agenti girano simultaneamente — il tempo totale è quello del più lento, non la somma.

---

## Dati che un Agente Riceve

L'agente NON vede la conversazione principale. Riceve solo:
- Il **prompt** che Claude principale gli passa
- Il suo **system prompt** (da `Agents/*.md`)
- I **tool** assegnati

Questo è intenzionale: l'isolamento garantisce analisi indipendente e contesto pulito.

---

## Output di un Agente

L'agente restituisce **un singolo messaggio** al Claude principale.  
Claude principale sintetizza e risponde a te.

Se l'agente usa `isolation: worktree` e modifica file:
- Nessuna modifica → worktree rimosso automaticamente
- Modifiche presenti → ricevi path e branch per review

---

## Quando NON usare un Agente

- Task semplici con risposta diretta — overhead inutile
- Quando hai già il file/simbolo preciso da modificare (usa tool direttamente)
- Ricerche che richiedono meno di 3 query (usa `grep`/`find` inline)
- Quando l'agente dovrebbe "decidere in base ai risultati" — quella sintesi è tuo lavoro, non delegarla

---

## Tabella Rapida: Agente vs Tool Diretto

| Situazione | Approccio |
|------------|-----------|
| "trova tutti i file che usano questa funzione" | Tool diretto: `grep` |
| "capiscimi come funziona questo sistema da zero" | Agente `Explore` |
| "analizza questi 5 moduli in parallelo" | 5 agenti paralleli |
| "fix questo bug in `auth.ts:47`" | Tool diretto: Edit |
| "seconda opinione su questa migration" | Agente `general-purpose` |
| "lavora su questa feature senza sporcare main" | Agente + `isolation: worktree` |
