# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

> Full project structure, commands, coding style, and testing guidelines are in `AGENTS.md`.
> This file covers only Claude Code–specific context.

## Skills & How They're Loaded

Skills in `skills/` are the primary artifact of this repo. Running `./sync-skills.sh`
installs them to `~/.claude/skills/` (and the equivalent dirs for Copilot, OpenCode,
and Codex). Changes to a skill only take effect in Claude Code after syncing.

Each skill directory requires a `SKILL.md` with YAML frontmatter:

```yaml
---
name: <kebab-case>         # display name, max 64 chars
description: >             # when Claude should activate this skill
  ...
---
```

Optional frontmatter fields supported by Claude Code: `allowed-tools`, `context: fork`
(runs skill in a subagent), `agent`, `effort`, `user-invocable`, `disable-model-invocation`.

Heavy reference material goes in `references/` inside the skill directory and is
read on demand — keep `SKILL.md` itself focused on workflow and decision rules.

## Editing Skills

When modifying an existing skill, run a dry-run first to confirm what will change:

```bash
./sync-skills.sh --dry-run claude
```

Then apply:

```bash
./sync-skills.sh claude
```

When adding a new skill, create the directory and `SKILL.md`, then run the full sync.
The script never deletes skills at the target — removals must be done manually.
