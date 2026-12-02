#!/bin/sh
# Install kane-testing-skills by copying skill folders into the directories
# coding agents read. No network calls, no telemetry. Read before running.
#
# Usage:
#   sh scripts/install.sh                  # this project: .agents/skills, plus .claude/skills if .claude/ exists
#   sh scripts/install.sh --global         # your user: ~/.agents/skills, plus ~/.claude/skills if ~/.claude exists
#   sh scripts/install.sh --only agents    # only .agents/skills (Codex, Cursor, Gemini CLI, Copilot CLI)
#   sh scripts/install.sh --only claude    # only .claude/skills (Claude Code)
#   sh scripts/install.sh --only both      # both folders, even if .claude/ does not exist yet
#   sh scripts/install.sh --uninstall      # remove the five skill folders from the same targets
#
# Why two directories: Claude Code reads .claude/skills; Codex, Cursor,
# Gemini CLI and Copilot CLI read .agents/skills. Cursor and Copilot CLI also
# read .claude/skills, so they may list each skill twice when both exist.

set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
SRC="$SCRIPT_DIR/../skills"
SKILLS="kane-test-intent kane-write-e2e kane-run kane-pr-evidence kane-failure-triage"

scope="project"
only="auto"
action="install"

while [ $# -gt 0 ]; do
  case "$1" in
    --global) scope="global" ;;
    --only)
      [ $# -ge 2 ] || { echo "--only needs agents|claude|both" >&2; exit 2; }
      shift; only="$1" ;;
    --uninstall) action="uninstall" ;;
    -h|--help) sed -n '2,15p' "$0"; exit 0 ;;
    *) echo "Unknown option: $1" >&2; exit 2 ;;
  esac
  shift
done

if [ "$scope" = "global" ]; then base="$HOME"; else base="$(pwd)"; fi

case "$only" in
  auto)
    targets="$base/.agents/skills"
    if [ -d "$base/.claude" ]; then targets="$targets $base/.claude/skills"; fi ;;
  both) targets="$base/.agents/skills $base/.claude/skills" ;;
  agents) targets="$base/.agents/skills" ;;
  claude) targets="$base/.claude/skills" ;;
  *) echo "--only must be agents, claude or both" >&2; exit 2 ;;
esac

for dir in $targets; do
  for s in $SKILLS; do
    if [ "$action" = "uninstall" ]; then
      if [ -d "$dir/$s" ]; then rm -rf "$dir/$s"; echo "removed  $dir/$s"; fi
    else
      mkdir -p "$dir"
      rm -rf "$dir/$s"
      cp -R "$SRC/$s" "$dir/$s"
      echo "installed $dir/$s"
    fi
  done
done

if [ "$action" = "install" ]; then
  echo
  echo "Done. Start a new agent session (or run /skills reload in Copilot CLI) so the skills are picked up."
  echo "Optional, for running checks in a real browser: npm install -g @testmuai/kane-cli && kane-cli login --oauth"
fi
