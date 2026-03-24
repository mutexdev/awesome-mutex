#!/usr/bin/env bash
# sync-skills.sh — Sync skills from this repo to all supported AI coding assistants.
#
# Behaviour:
#   - Creates a skill in the target if it doesn't exist yet
#   - Updates a skill file only when content has changed (byte-for-byte comparison)
#   - Never deletes skills in the target that aren't in this repo
#   - Syncs entire skill directory (SKILL.md + any references/ or other files)
#
# Supported agents:
#   claude    → ~/.claude/skills/
#   copilot   → ~/.copilot/skills/
#   opencode  → ~/.config/opencode/skills/
#   codex     → ~/.codex/skills/
#
# Usage:
#   ./sync-skills.sh              # sync all agents
#   ./sync-skills.sh --dry-run    # preview changes without writing
#   ./sync-skills.sh claude       # sync a single agent
#   ./sync-skills.sh --dry-run claude

set -euo pipefail

# ── Paths ─────────────────────────────────────────────────────────────────────

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_DIR="$SCRIPT_DIR/skills"

# All supported agents (name:directory pairs)
ALL_AGENTS="claude copilot opencode codex"
agent_dir_claude="$HOME/.claude/skills"
agent_dir_copilot="$HOME/.copilot/skills"
agent_dir_opencode="$HOME/.config/opencode/skills"
agent_dir_codex="$HOME/.codex/skills"

# ── Colors ────────────────────────────────────────────────────────────────────

if [[ -t 1 ]]; then
    GREEN='\033[0;32m'
    YELLOW='\033[1;33m'
    BLUE='\033[0;34m'
    DIM='\033[2m'
    BOLD='\033[1m'
    NC='\033[0m'
else
    GREEN='' YELLOW='' BLUE='' DIM='' BOLD='' NC=''
fi

# ── Options ───────────────────────────────────────────────────────────────────

DRY_RUN=false
FILTER=""   # empty = all agents

for arg in "$@"; do
    case "$arg" in
        --dry-run)
            DRY_RUN=true
            ;;
        --help|-h)
            echo "Usage:"
            echo "  ./sync-skills.sh              sync all agents"
            echo "  ./sync-skills.sh --dry-run    preview changes without writing"
            echo "  ./sync-skills.sh <agent>      sync one agent (claude|copilot|opencode|codex)"
            exit 0
            ;;
        claude|copilot|opencode|codex)
            FILTER="$arg"
            ;;
        *)
            echo "Unknown argument: $arg" >&2
            echo "Valid agents: $ALL_AGENTS" >&2
            exit 1
            ;;
    esac
done

AGENTS_TO_RUN="${FILTER:-$ALL_AGENTS}"

# ── Helpers ───────────────────────────────────────────────────────────────────

# get_agent_dir <agent_name> → prints the target directory
get_agent_dir() {
    local agent="$1"
    case "$agent" in
        claude)   echo "$agent_dir_claude" ;;
        copilot)  echo "$agent_dir_copilot" ;;
        opencode) echo "$agent_dir_opencode" ;;
        codex)    echo "$agent_dir_codex" ;;
    esac
}

# sync_file <src> <dst> → prints "created", "updated", or "skipped"
sync_file() {
    local src="$1" dst="$2"

    if [[ ! -f "$dst" ]]; then
        if [[ "$DRY_RUN" == false ]]; then
            mkdir -p "$(dirname "$dst")"
            cp "$src" "$dst"
        fi
        echo "created"
    elif ! cmp -s "$src" "$dst"; then
        if [[ "$DRY_RUN" == false ]]; then
            cp "$src" "$dst"
        fi
        echo "updated"
    else
        echo "skipped"
    fi
}

# ── Main ──────────────────────────────────────────────────────────────────────

if [[ ! -d "$SOURCE_DIR" ]]; then
    echo "Skills directory not found: $SOURCE_DIR" >&2
    exit 1
fi

# Collect skills — directories that contain a SKILL.md
skills=""
while IFS= read -r skill_dir; do
    if [[ -f "$skill_dir/SKILL.md" ]]; then
        name="$(basename "$skill_dir")"
        skills="$skills $name"
    fi
done < <(find "$SOURCE_DIR" -mindepth 1 -maxdepth 1 -type d | sort)

skills="${skills# }"   # trim leading space

if [[ -z "$skills" ]]; then
    echo "No skills found in $SOURCE_DIR (each skill must have a SKILL.md)" >&2
    exit 0
fi

dry_label=""
[[ "$DRY_RUN" == true ]] && dry_label=" ${YELLOW}[dry run]${NC}"

echo -e "\n${BOLD}sync-skills${NC}${dry_label}"
echo -e "${DIM}source : $SOURCE_DIR${NC}"
echo -e "${DIM}skills : $skills${NC}\n"

total_created=0
total_updated=0
total_skipped=0

for agent in $AGENTS_TO_RUN; do
    target_base="$(get_agent_dir "$agent")"

    echo -e "${BOLD}[${agent}]${NC}  ${DIM}$target_base${NC}"

    agent_created=0
    agent_updated=0
    agent_skipped=0

    for skill in $skills; do
        src_skill_dir="$SOURCE_DIR/$skill"
        dst_skill_dir="$target_base/$skill"

        skill_created=0
        skill_updated=0
        skill_skipped=0

        # Walk every file in the source skill directory
        while IFS= read -r src_file; do
            rel="${src_file#"$src_skill_dir/"}"
            dst_file="$dst_skill_dir/$rel"

            result=$(sync_file "$src_file" "$dst_file")
            case "$result" in
                created) skill_created=$((skill_created + 1)) ;;
                updated) skill_updated=$((skill_updated + 1)) ;;
                skipped) skill_skipped=$((skill_skipped + 1)) ;;
            esac
        done < <(find "$src_skill_dir" -type f | sort)

        if [[ $skill_created -gt 0 || $skill_updated -gt 0 ]]; then
            parts=""
            [[ $skill_created -gt 0 ]] && parts="${skill_created} created"
            if [[ $skill_updated -gt 0 ]]; then
                [[ -n "$parts" ]] && parts="$parts, "
                parts="${parts}${skill_updated} updated"
            fi
            [[ -n "$parts" ]] && parts="$parts, "
            parts="${parts}${skill_skipped} unchanged"
            echo -e "  ${GREEN}✓${NC} $skill  ${DIM}($parts)${NC}"
        else
            echo -e "  ${BLUE}–${NC} $skill  ${DIM}(up to date)${NC}"
        fi

        agent_created=$((agent_created + skill_created))
        agent_updated=$((agent_updated + skill_updated))
        agent_skipped=$((agent_skipped + skill_skipped))
    done

    echo -e "  ${DIM}$agent_created created, $agent_updated updated, $agent_skipped unchanged${NC}\n"

    total_created=$((total_created + agent_created))
    total_updated=$((total_updated + agent_updated))
    total_skipped=$((total_skipped + agent_skipped))
done

if [[ "$DRY_RUN" == true ]]; then
    echo -e "${YELLOW}Dry run complete.${NC} Would create $total_created, update $total_updated, skip $total_skipped file(s)."
else
    echo -e "${GREEN}Done.${NC} $total_created created, $total_updated updated, $total_skipped unchanged."
fi
