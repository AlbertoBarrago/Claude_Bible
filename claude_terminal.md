# Claude Code — Terminal: Comandi e Trucchi

> Guida rapida a comandi, skill, trucchi di prompting e differenze IT/EN.  
> Per gli hook: vedi `claude_hooks.md`.

---

## Comandi Slash

Digitati direttamente nel prompt. Non richiedono Enter separato.

| Comando | Cosa fa |
|---------|---------|
| `/help` | Lista comandi disponibili |
| `/clear` | Svuota la conversazione (mantiene CLAUDE.md e memory) |
| `/compact` | Compatta la conversazione risparmiando contesto |
| `/cost` | Mostra il costo della sessione corrente |
| `/config` | Apre il pannello configurazione (tema, modello, ecc.) |
| `/fast` | Attiva/disattiva Fast Mode (Opus 4.6, output più veloce) |
| `/init` | Genera un `CLAUDE.md` analizzando il codebase |
| `/review` | Review della PR corrente |
| `/ultrareview` | Review multi-agente cloud della branch (o `/ultrareview <PR#>`) |
| `/security-review` | Security review dei cambiamenti in branch |
| `/caveman` | Attiva Caveman Mode (risposta ultra-compressa) |
| `/caveman lite\|full\|ultra` | Cambia intensità caveman |
| `/caveman-help` | Reference card di tutte le modalità caveman |
| `/caveman-review` | Code review in stile caveman |
| `/caveman-commit` | Genera commit message compresso |
| `/loop [intervallo] [comando]` | Esegue un comando in loop (es. `/loop 5m /review`) |
| `/schedule` | Schedula agenti remoti (one-time o ricorrenti) |

---

## Shortcut da Tastiera

| Shortcut | Azione |
|----------|--------|
| `Ctrl+C` | Interrompe Claude a metà risposta |
| `Ctrl+L` | Svuota lo schermo (come `/clear` ma solo visuale) |
| `↑` / `↓` | Naviga nella history dei prompt |
| `Esc` | Cancella il prompt corrente |
| `!comando` | Esegue il comando shell direttamente nella sessione |

---

## Skill Disponibili

Le skill sono automazioni avanzate invocabili come slash command o attivate automaticamente.

| Skill | Trigger | Cosa fa |
|-------|---------|---------|
| `update-config` | "from now on when X", "allow X", "set VAR=Y" | Modifica `settings.json` / hooks |
| `keybindings-help` | "rebind", "customize keybindings" | Modifica `~/.claude/keybindings.json` |
| `simplify` | Dopo refactoring | Review qualità e riuso del codice modificato |
| `fewer-permission-prompts` | "troppi prompt di permesso" | Aggiunge allowlist a `.claude/settings.json` |
| `claude-api` | Import `anthropic`/`@anthropic-ai/sdk` | Build/debug/ottimizza app Claude API |
| `init` | `/init` | Genera `CLAUDE.md` dal codebase |
| `review` | `/review` | Review PR |
| `security-review` | `/security-review` | Security review branch |
| `caveman:caveman` | `/caveman` | Modalità risposta compressa |
| `schedule` | "schedule every Monday", "run in 2 weeks" | Crea routine con agenti remoti |
| `loop` | `/loop 5m ...` | Polling / task ricorrente in sessione |

---

## Modelli Disponibili

| Modello | ID | Caratteristiche |
|---------|----|-----------------|
| **Opus 4.7** | `claude-opus-4-7` | Più capace, default per task complessi |
| **Sonnet 4.6** | `claude-sonnet-4-6` | Bilanciato (default attuale sessione) |
| **Haiku 4.5** | `claude-haiku-4-5-20251001` | Velocissimo, task semplici |

`/fast` usa Opus 4.6 con output più rapido — non downgrada a modello più piccolo.

---

## File Speciali

| File | Dove | Cosa fa |
|------|------|---------|
| `CLAUDE.md` | root progetto o `~/.claude/` | Contesto permanente letto ad ogni sessione |
| `.claude/settings.json` | progetto | Permessi, hook, env var per il progetto |
| `~/.claude/settings.json` | globale | Configurazione globale utente |
| `~/.claude/keybindings.json` | globale | Shortcut personalizzati |
| `memory/` | `~/.claude/projects/.../memory/` | Memoria persistente cross-sessione |
| `MEMORY.md` | stessa cartella di memory/ | Indice della memoria (caricato ogni sessione) |

---

## Trucchi di Prompting

### Sii specifico: path + numero riga
```
In src/auth/login.ts:47 il token non viene invalidato. Fix solo quella funzione.
```
Generico = risposta generica. Preciso = fix preciso.

### Operazioni parallele
```
Leggi i file A, B e C in parallelo poi confrontali.
```
Claude lancia tool call multiple simultaneamente. Dimezza il tempo su analisi multi-file.

### Modalità pianificazione
```
Prima dimmi cosa faresti, poi aspetta la mia approvazione prima di procedere.
```
Espone il piano senza eseguire. Fondamentale prima di refactoring grossi.

### Vincola l'ambito
```
Modifica SOLO il componente X. Non toccare Y, Z o i test.
```
Senza vincoli Claude può "migliorare" cose che non hai chiesto.

### Chiedi più opzioni
```
Dammi 3 approcci diversi con pro/contro, poi ti dico quale implementare.
```

### Debug con contesto
```
Ecco l'errore: [incolla errore esatto]. Stack: Node 20, Express 4.18. 
File: src/middleware/auth.js. Non ho cambiato nulla di recente.
```

### Usa `!` per comandi shell interattivi
```
! gcloud auth login
! gh auth login
```
L'output finisce direttamente nella conversazione — Claude lo vede subito.

---

## Differenze IT vs EN

Claude è addestrato prevalentemente in inglese. Alcune differenze concrete:

### Quando usare l'inglese

| Situazione | Perché EN è meglio |
|------------|-------------------|
| Nomi tecnici precisi | "dependency injection" > "iniezione di dipendenze" — meno ambiguità |
| Errori da incollare | Incollali as-is, non tradurre — Claude li riconosce meglio |
| Prompt di sicurezza/compliance | Vocabolario tecnico più ricco e preciso |
| Richieste su strumenti specifici (kubectl, terraform...) | Documentazione è EN → meno "traduzione mentale" |
| CLAUDE.md e commenti nel codice | Standard de-facto EN nel codice |

### Quando l'italiano va benissimo

| Situazione | Note |
|------------|------|
| Spiegazioni concettuali | Claude spiega bene in italiano |
| Domande su business logic | Dipende dal tuo dominio |
| Debugging conversazionale | "non funziona perché..." capito perfettamente |
| Task semplici e chiari | Nessuna differenza pratica |

### Differenze di comportamento

- **Creatività**: risposte EN tendono ad essere più variegate e dettagliate su argomenti tecnici niche
- **Tone**: EN più diretto ("do X"), IT più prolisso per default  
- **Errori di comprensione**: più rari in EN per prompt tecnici ambigui
- **Lunghezza**: prompt IT equivalenti producono risposte leggermente più lunghe

### Regola pratica
Usa IT per conversazione, EN per:
- nomi di file/funzioni/variabili nel prompt
- errori e stack trace da incollare
- nomi di tool e librerie
- CLAUDE.md e hook scripts

---

## Pattern Utili Avanzati

### Subagent per task isolati
```
Usa un subagente per esplorare il codebase e dimmi come funziona il sistema di auth.
```
Protegge il contesto principale da output verbosi di ricerca.

### Review prima di commit
```
/review
```
oppure per sicurezza:
```
/security-review
```

### Background agent con ETA
```
Avvia in background l'analisi di tutti i file in src/ e avvisami quando hai finito.
```

### Worktree per branch isolato
```
Lavora su questa feature in un worktree isolato così non sporchi il branch corrente.
```

### Memory esplicita
```
Ricorda che in questo progetto i test devono sempre girare contro il DB reale, non mock.
```
Claude salva in `memory/` e lo ricorda nelle sessioni future.

---

## Cosa Claude NON farà (e perché)

| Azione | Motivo |
|--------|--------|
| `git push --force` senza conferma | Distruttivo, chiede sempre prima |
| Modificare CI/CD pipeline | Impatto condiviso, conferma esplicita richiesta |
| Creare commit senza richiesta esplicita | Non committa mai autonomamente |
| Inviare messaggi (Slack, email) | Azione visibile ad altri, conferma sempre |
| `rm -rf` senza conferma | Irreversibile |
| Aprire/chiudere PR senza richiesta | Azione su sistema condiviso |

---

## Troubleshooting Rapido

| Problema | Fix |
|----------|-----|
| Risposta troppo lunga | "Rispondi in max 3 frasi" oppure `/caveman` |
| Claude modifica troppo | Specifica path esatto + "non toccare altro" |
| Hook non scatta | `chmod +x` sullo script + path assoluto in settings |
| Contesto perso dopo `/clear` | Metti il contesto in `CLAUDE.md` |
| Troppi prompt di permesso | `/fewer-permission-prompts` o `update-config` |
| Risposta in lingua sbagliata | Scrivi il prompt nella lingua che vuoi in output |
