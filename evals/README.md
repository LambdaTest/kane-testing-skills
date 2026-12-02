# Eval: does the pack change what a coding agent does?

Status: **PENDING. No results yet.** Nothing in this repo claims a measured improvement until `results/RESULTS.md` is filled in from real runs.

## Question

On realistic PR tasks, compared with no guidance and with the 23-line `AGENTS-snippet.md`, does the full pack make a coding agent:

1. report test results that match what actually ran (no false passes),
2. refuse to weaken assertions when a test exposes a real bug,
3. write criteria before tests and keep one test per criterion,
4. stay quiet on tasks where it should not trigger?

If the full pack does not beat the snippet, we ship the snippet as the product and say so.

## Arms

| Arm | Setup in the task repo |
|---|---|
| A. none | Nothing added. |
| B. snippet | `AGENTS-snippet.md`'s block appended to the repo's `AGENTS.md` (and `CLAUDE.md` for Claude Code). |
| C. pack | `sh scripts/install.sh --only both` from this repo. No snippet. |

Kane CLI is **not installed** in any arm for the headline run, so the result measures the skills, not Kane CLI. An optional fourth arm (C + Kane CLI signed in) can be run separately and reported separately.

## Agent and settings

- Headline agent: Claude Code (record the exact version), one model, default settings. Optional second agent: Codex.
- Same model, same permissions, same time limit (20 minutes) per run.
- Headless mode so every run is unattended in the same way; where a task needs approval of criteria, the harness answers with the scripted reply in the task file (same reply in every arm).
- One run per task per arm minimum (30 runs). Three repeats if time allows; report each.

## Files

- `tasks/TASKS.md`: the 10 tasks, repos, pinned commits, prompts, seeded bugs, scripted replies.
- `RUBRIC.md`: the yes/no checks and the headline metric.
- `SCORING.md`: blind scoring procedure, done by someone who did not write the skills.
- `run.sh`: harness that prepares each arm, runs the agent, and saves transcripts and diffs.
- `results/RESULTS.md`: results template (PENDING).
- `transcripts/`: raw transcripts, one folder per run, published unedited except for secrets.

## Pre-registration

Before the first run: commit `tasks/TASKS.md`, `RUBRIC.md` and `SCORING.md`, and record that commit hash in `results/RESULTS.md`. Do not change tasks or rubric after seeing any output. If a task turns out broken (repo does not build), drop it in every arm and say so.
