# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What This Repo Is

A personal reference library for Claude Code — written in Italian. Contains guides, working hook scripts, and agent templates. No build system, no tests, no dependencies.

## File Map

| File | Contents |
|------|----------|
| `claude_terminal.md` | Master reference: slash commands, keyboard shortcuts, skills, models, file hierarchy, prompting patterns, IT/EN behavioral differences |
| `claude_hooks.md` | Hook system deep-dive: all 5 hook types, stdin/stdout/exit-code protocol, practical examples |
| `claude_commands.md` | Custom slash commands: `$ARGUMENTS` variable, `{TAG}` output template pattern, scope (project vs global) |
| `claude_agents.md` | Agent system: built-in types, custom agent authoring, parallel execution, isolation modes |

## Hooks (`hooks/`)

Working scripts referenced by `.claude/settings.json`:

- `session_start.sh` — Detects project type (React/Node/Java/Swift/PHP) from manifest files, emits key-value context (PROJECT, TYPE, GIT_BRANCH, TODO_COUNT, etc.) into Claude's session context. Warns on protected branches (`main`, `master`, `production`).
- `pre_tool_use.sh` — Blocks `rm -rf` on system paths (`/`, `~`, `/home`, `/Users`) and `DROP DATABASE` via jq parsing of stdin JSON.
- `post_tool_use.sh` — Logging/notification after tool execution.
- `stop.sh` — Runs at end of each Claude response turn.

**Note:** `.claude/settings.json` currently points hooks at `/Users/albz/code/Guide/hooks/` — update to `/Users/albz/Code/Claude_Bible/hooks/` if running from this directory.

## Agents (`agents/`)

- `meta-agent.md` — Template with placeholder `{TAG}` sections showing the standard agent structure (name, description, tools frontmatter + role/input/steps/constraints/output format).
- `bug-reviewer.md` — Production-ready agent: read-only analysis, outputs structured `{SUMMARY}` / `{ROOT_CAUSE}` / `{IMPACT}` / `{FIX}` / `{TESTS}` / `{PREVENTION}`.

Custom agents go in `.claude/agents/` (project-scoped) or `~/.claude/agents/` (global). The `description` field is the selection criterion Claude uses for automatic dispatch.
