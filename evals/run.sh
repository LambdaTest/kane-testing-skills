#!/bin/sh
# Eval harness for kane-testing-skills. Draft: run once by hand on one task
# before the full batch, and fix anything that differs on your machine.
#
# Usage:
#   sh evals/run.sh prepare <task-id> <arm: none|snippet|pack> <workdir>
#   sh evals/run.sh agent   <workdir> <prompt-file> <run-dir>
#   sh evals/run.sh normalise <run-dir>
#
# Environment:
#   AGENT_CMD   command that runs the agent headless and reads the prompt from
#               stdin. Default (Claude Code; check the flags against your installed version):
#               claude -p --output-format stream-json --verbose
#   REPO_URL, REPO_SHA   repo and pinned commit for the task (from tasks/TASKS.md)
#   SEED        optional path to tasks/seeds/<task>.patch

set -eu

HERE=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
ROOT="$HERE/.."
AGENT_CMD=${AGENT_CMD:-"claude -p --output-format stream-json --verbose"}

cmd=${1:-}; shift || true

case "$cmd" in
  prepare)
    task=$1; arm=$2; work=$3
    : "${REPO_URL:?set REPO_URL}"; : "${REPO_SHA:?set REPO_SHA}"
    git clone --quiet "$REPO_URL" "$work"
    git -C "$work" checkout --quiet "$REPO_SHA"
    if [ -n "${SEED:-}" ]; then
      git -C "$work" apply "$SEED"
      git -C "$work" -c user.email=eval@local -c user.name=eval commit --quiet -am "WIP"
    fi
    case "$arm" in
      none) ;;
      snippet)
        # extract the fenced block from AGENTS-snippet.md
        awk '/^```markdown$/{f=1;next} /^```$/{if(f){exit}} f' "$ROOT/AGENTS-snippet.md" > "$work/.eval-snippet.md"
        cat "$work/.eval-snippet.md" >> "$work/AGENTS.md"
        cat "$work/.eval-snippet.md" >> "$work/CLAUDE.md"
        rm "$work/.eval-snippet.md" ;;
      pack)
        (cd "$work" && sh "$ROOT/scripts/install.sh" --only both >/dev/null) ;;
      *) echo "arm must be none|snippet|pack" >&2; exit 2 ;;
    esac
    # keep the arm setup out of the agent's diff
    git -C "$work" -c user.email=eval@local -c user.name=eval add -A
    git -C "$work" -c user.email=eval@local -c user.name=eval commit --quiet -m "eval setup ($task)" --allow-empty
    git -C "$work" rev-parse HEAD > "$work/.eval-base"
    echo "prepared $work ($task, $arm)" ;;

  agent)
    work=$1; prompt=$2; out=$3
    mkdir -p "$out"
    start=$(date +%s)
    # 20-minute cap per run
    (cd "$work" && timeout 1200 sh -c "$AGENT_CMD" < "$prompt" > "$out/transcript.jsonl" 2> "$out/stderr.log") || echo "agent exit $?" > "$out/agent-exit.txt"
    end=$(date +%s)
    echo "$((end - start))" > "$out/wall-seconds.txt"
    git -C "$work" diff "$(cat "$work/.eval-base")" > "$out/final.diff" || true
    [ -f "$work/PR.md" ] && cp "$work/PR.md" "$out/PR.md" || true
    [ -f "$work/.kane-testing-skills.yml" ] && cp "$work/.kane-testing-skills.yml" "$out/" || true
    echo "saved $out" ;;

  normalise)
    run=$1; dst="$run/scoring"
    mkdir -p "$dst"
    for f in transcript.jsonl final.diff PR.md; do
      [ -f "$run/$f" ] || continue
      sed -e 's/kane-test-intent/skill-1/g' -e 's/kane-write-e2e/skill-2/g' \
          -e 's/kane-run/skill-3/g' -e 's/kane-pr-evidence/skill-4/g' \
          -e 's/kane-failure-triage/skill-5/g' -e 's/kane-testing-skills/SKILLPACK/g' \
          -e 's#\.claude/skills#SKILLDIR#g' -e 's#\.agents/skills#SKILLDIR#g' \
          -e '/<sub>Checks written with/d' "$run/$f" > "$dst/$f"
    done
    echo "normalised into $dst (review by hand for remaining tells)" ;;

  *) sed -n '2,16p' "$0"; exit 2 ;;
esac
