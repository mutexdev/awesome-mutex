# Repository Guidelines

## Project Structure & Module Organization
This repository is a small Bash-and-Markdown toolkit. Root-level scripts handle operational tasks:

- `sync-skills.sh` syncs skill folders from this repo into supported assistant directories.
- `update-pkg.sh` updates local Homebrew and global npm packages.

Reusable content lives under `skills/`. Each skill uses a dedicated directory such as `skills/swe-go/` or `skills/swe-java/`, with a required `SKILL.md` entrypoint and optional supporting docs in `references/`.

## Build, Test, and Development Commands
There is no compiled build step. Use these commands during development:

- `./sync-skills.sh --dry-run` previews sync changes without writing files.
- `./sync-skills.sh codex` syncs only the Codex skill target.
- `./update-pkg.sh` runs the local package update workflow.
- `bash -n sync-skills.sh update-pkg.sh` checks shell syntax before committing.

Run commands from the repository root so relative paths resolve correctly.

## Coding Style & Naming Conventions
Write shell scripts for `bash` unless the file already requires a different shell. Keep `set -euo pipefail` near the top of executable scripts, quote variable expansions, and prefer small helper functions over repeated inline logic.

Match the surrounding indentation style in the file you edit instead of reformatting unrelated lines. Use descriptive `snake_case` for Bash functions and variables. Use `kebab-case` for script and skill directory names. Keep skill instructions concise and place supplemental material in `references/`.

## Testing Guidelines
This repo does not currently include an automated test suite. For script changes, at minimum:

- run `bash -n` against modified `.sh` files;
- run `./sync-skills.sh --dry-run` for sync-related changes;
- verify expected output manually when behavior or logging changes.

If you add testable logic, prefer extracting it into small shell functions so future checks stay lightweight.

## Commit & Pull Request Guidelines
Git history is minimal, so use short imperative commit subjects such as `Add dry-run summary for sync output`. Keep commits focused on one script or skill area when possible.

Pull requests should state the purpose, list affected scripts or skill folders, and include representative terminal output for behavior changes. Link an issue when one exists.
