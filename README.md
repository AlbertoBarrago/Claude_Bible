# Claude Bible

A practical reference for [Claude Code](https://claude.ai/code) — commands, hooks, agents, and prompting patterns.  
Written in Italian, technical terms in English.

## What's inside

| File | Contents |
|------|----------|
| [`claude_terminal.md`](claude_terminal.md) | Slash commands, keyboard shortcuts, skills, models, prompting patterns, IT/EN tips |
| [`claude_hooks.md`](claude_hooks.md) | All 5 hook types with examples (SessionStart, UserPromptSubmit, PreToolUse, PostToolUse, Stop) |
| [`claude_commands.md`](claude_commands.md) | Custom slash commands, `$ARGUMENTS`, `{TAG}` output templates |
| [`claude_agents.md`](claude_agents.md) | Agent types, custom agents, parallel execution, worktree isolation |

## Working examples

### Hooks (`hooks/`)

Drop-in scripts you can wire up in `.claude/settings.json`:

- **`session_start.sh`** — Detects project type from manifest files (package.json, pom.xml, Package.swift…), injects git status, branch warnings, and TODO count into Claude's context at session start.
- **`pre_tool_use.sh`** — Blocks `rm -rf` on system paths and `DROP DATABASE` before execution.
- **`post_tool_use.sh`** — Post-execution logging hook (customize for your needs).
- **`stop.sh`** — Runs when Claude finishes a response (e.g. macOS notification).

The included `.claude/settings.json` wires all hooks with relative paths — works out of the box after cloning.

### Agents (`agents/`)

- **`meta-agent.md`** — Template for authoring custom agents (copy → fill → drop in `.claude/agents/`).
- **`bug-reviewer.md`** — Ready-to-use read-only bug analysis agent with structured output.

## Usage

```bash
git clone https://github.com/YOUR_USERNAME/claude-bible
cd claude-bible
# Open with Claude Code — hooks activate automatically
claude .
```

The hooks need execute permissions:

```bash
chmod +x hooks/*.sh
```

## Contributing

PRs welcome — corrections, new examples, translations.

## License

MIT
