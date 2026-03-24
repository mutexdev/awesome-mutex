# scripts

Personal repository of AI coding assistant skills and utility scripts.
Skills are kept here as the source of truth and synced to all supported agents from one place.

## Supported Agents

| Agent | Skills directory |
|-------|-----------------|
| Claude Code | `~/.claude/skills/` |
| GitHub Copilot | `~/.copilot/skills/` |
| OpenCode | `~/.config/opencode/skills/` |
| OpenAI Codex | `~/.codex/skills/` |

## Skills

| Skill | Description |
|-------|-------------|
| `swe-go` | Senior Go engineer — idiomatic Go, concurrency, APIs, CLIs |
| `swe-java` | Staff Java engineer — modern Java 21/25, Spring Boot, clean architecture |
| `swe-svelte` | Senior frontend engineer — Svelte 5 runes, SvelteKit, strict TypeScript |
| `swe-planner` | Staff architect — detailed implementation plans, ADRs, codebase-first analysis |

## Syncing

```bash
# Preview what would change (no writes)
./sync-skills.sh --dry-run

# Sync to all agents
./sync-skills.sh

# Sync to one agent only
./sync-skills.sh claude
./sync-skills.sh copilot
./sync-skills.sh opencode
./sync-skills.sh codex
```

The script creates or updates files when content has changed, and never deletes skills
at the target that aren't in this repo.

## Adding a Skill

1. Create `skills/<skill-name>/SKILL.md` with YAML frontmatter (`name`, `description`)
2. Optionally add supplemental docs under `skills/<skill-name>/references/`
3. Run `./sync-skills.sh --dry-run` to preview, then `./sync-skills.sh` to apply

## Structure

```
skills/
  <skill-name>/
    SKILL.md          # required — persona, workflow, anti-patterns
    references/       # optional — deep-dive standards and catalogs
sync-skills.sh        # syncs skills/ to all agent directories
```
