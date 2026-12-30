# kane-testing-skills

Five agent skills that make a coding agent decide what "working" means before it writes a test, write the test in your repo's framework, report only results a runner produced, and say what it checked in the pull request.

They are plain Markdown ([Agent Skills](https://agentskills.io/specification) format). They work with Claude Code, Codex, Cursor, Gemini CLI and GitHub Copilot CLI. They work without an account. If [Kane CLI](https://github.com/LambdaTest/kane-cli) is installed, the agent can use it to run checks in a real browser; if not, it uses your existing runner (Playwright, Cypress, pytest, npm scripts).

The idea in one line: **the agent that wrote the code doesn't grade it.** You approve the criteria, the runner gives the verdict, and an optional second check is written from the criteria rather than from the test code.

Apache-2.0. Made by TestMu AI (formerly LambdaTest), the team behind Kane CLI.

> **Eval status: pending.** We are setting up a blind, three-arm eval (no guidance / the 22-line [AGENTS snippet](AGENTS-snippet.md) / the full pack) on 10 realistic PR tasks. Tasks, rubric and scoring procedure are in [`evals/`](evals/). Until [`evals/results/RESULTS.md`](evals/results/RESULTS.md) has real numbers, this README makes no claim that the pack measurably improves anything.

## Why

Coding agents are good at writing tests that pass. That is not the same as tests that prove the feature works. The common failure modes we kept seeing in agent-written PRs:

- Tests derived from the diff, so they check what the code does rather than what the ticket asked for.
- "All tests pass" when nothing ran, or after quietly rerunning until green.
- A failing test "fixed" by changing the expected value.
- A PR description that says "added tests" with no way for a reviewer to see what was verified.

Each skill targets one of those.

## The skills

| Skill | What it does | Needs |
|---|---|---|
| [`kane-test-intent`](skills/kane-test-intent/SKILL.md) | Turns a ticket, issue or diff into 3-7 acceptance criteria a user could observe, with exact values and the failure path. Asks you to approve them once. | Nothing |
| [`kane-write-e2e`](skills/kane-write-e2e/SKILL.md) | Writes one test per criterion in the framework your repo already uses, with user-facing locators and waiting assertions. Writes plain-English Kane objectives when that is the repo's convention. | Nothing |
| [`kane-run`](skills/kane-run/SKILL.md) | Runs the checks with Kane CLI if it is installed and signed in, otherwise with your repo's runner. Reports per criterion, from the exit code and artifacts only. | Your runner, or Kane CLI |
| [`kane-pr-evidence`](skills/kane-pr-evidence/SKILL.md) | Writes the "Tested" section of the PR: criteria, results, the exact command, where it ran, an evidence link a reviewer can open, and what is not covered. | Nothing |
| [`kane-failure-triage`](skills/kane-failure-triage/SKILL.md) | Classifies a failing or flaky test (environment, product bug, requirement changed, path changed, flaky, wrong test) before touching it. Repairs how a test reaches its target, never what it checks. | Nothing |

A full run through all five on one change: [`examples/sample-pr-description.md`](examples/sample-pr-description.md).

## Install (about 30 seconds)

Pick your agent. Every option copies the same five folders; nothing else is installed.

### Claude Code

As a plugin:

```text
/plugin marketplace add LambdaTest/kane-testing-skills
/plugin install kane-testing-skills@kane-testing-skills
```

Or as project skills (committed, so your team gets them):

```bash
git clone --depth 1 https://github.com/LambdaTest/kane-testing-skills /tmp/kts
sh /tmp/kts/scripts/install.sh --only claude      # writes .claude/skills/kane-*
```

### Codex, Cursor, Gemini CLI, GitHub Copilot CLI

All four read `.agents/skills/` in the project (and `~/.agents/skills/` for your user):

```bash
git clone --depth 1 https://github.com/LambdaTest/kane-testing-skills /tmp/kts
sh /tmp/kts/scripts/install.sh --only agents      # writes .agents/skills/kane-*
# add --global to install for your user instead of this project
```

Agent-specific alternatives:

- **Gemini CLI:** `gemini skills install https://github.com/LambdaTest/kane-testing-skills.git --path skills/kane-test-intent --scope workspace` (repeat per skill).
- **Copilot CLI:** `copilot skill add <path-to-skill-folder>`, then `/skills reload`. Copilot also reads `.github/skills/`.
- **Cursor:** also reads `.cursor/skills/`, `.claude/skills/` and `.codex/skills/`.

### Using several agents in one repo

`sh /tmp/kts/scripts/install.sh` (no flags) installs to both `.agents/skills/` and `.claude/skills/`. Cursor and Copilot CLI read both folders, so they may list each skill twice. That is harmless; use `--only agents` if you do not use Claude Code.

### Third-party installers

These work too. Both are third-party tools; read their docs for what they collect.

```bash
npx skills add LambdaTest/kane-testing-skills       # Vercel's skills CLI; set DISABLE_TELEMETRY=1 to opt out of its telemetry
npx agentskillsforall add https://github.com/LambdaTest/kane-testing-skills.git
```

### Agent does not load skills?

Paste [`AGENTS-snippet.md`](AGENTS-snippet.md) into your `AGENTS.md`, `CLAUDE.md` or `GEMINI.md`. It is a 22-line summary of the same rules. (If the eval shows the snippet does as well as the full pack, we will say so and recommend the snippet.)

## Using it

You do not call the skills by name. Ask for the work and the agent picks them up from their descriptions:

- "Implement #412 and test it."
- "Write E2E tests for the checkout change in this branch."
- "This Playwright test started failing on main, fix it."
- "Open a PR for this with what you tested."

To call one directly: `/kane-test-intent` in Claude Code (or `/kane-testing-skills:kane-test-intent` when installed as a plugin), `$kane-test-intent` in Codex.

## How the Kane CLI fallback works

`kane-run` checks for Kane CLI first and falls back to your runner:

1. `command -v kane-cli && kane-cli whoami`. Installed and signed in: Kane CLI runs Kane objectives and `_test.md` files.
2. Installed but not signed in: the agent tells you once (`kane-cli login --oauth`) and uses your runner. It never asks for an access key in chat.
3. Not installed: your runner. The agent does not install anything without your yes.
4. Playwright or Cypress files always run with their own runner, even when Kane CLI is present.

What Kane CLI adds when you use it:

- Tests are plain English. The first run works out the steps (author). Later runs replay the recording without the agent re-deciding the path (replay). The model comes back only when a replay can't find its target, when Kane CLI's adaptive healing re-authors the affected steps (heal). The skills report healed runs as "Passed after heal" so a reviewer can look, and a Kane CLI policy can fail CI on any heal.
- Assertions are checked against the page's DOM first, with a screenshot (vision) check as fallback by default (`--assertion-mode dom|visual`). Each check, and its result, is in the run's evidence pack.
- `kane-run` can offer an independent check: one Kane CLI objective per criterion, written from the criterion text, not from the test code. It is offered once and never installed without a yes.
- Every run seals an evidence pack (steps, screenshots, console and network logs, verdict) that you can open with `kane-cli evidence serve` or in CI via the official GitHub Action's `evidence-url`.

If you already use Kane CLI with an agent, install the official skill too: `npx @testmuai/kane-cli-skill`. It covers running, saved tests, suites, mobile and coverage in depth. This pack does not duplicate it; `kane-run` hands the run itself to that skill when it is installed.

### Kane CLI cost

Installing Kane CLI is free. Runs use KaneAI credits from a TestMu AI account; replays of unchanged steps cost less than authoring because the path is not worked out again. New accounts get a free trial of 1,000 credits, valid for 7 days and shared across KaneAI, Kane CLI, Agent Testing and Agent Assurance.

## What this does not do

- It is not a test runner and does not bundle Kane CLI or Playwright.
- It does not replace unit tests. `kane-test-intent` tags criteria that a unit or API test can prove, so the E2E suite stays small.
- It does not guarantee your criteria are complete. It makes them visible so a human can catch what is missing.
- It does not post anything on its own. The agent shows you the PR section before writing it.
- It cannot catch a change in meaning that keeps the same page structure (a button with the same label that now does something else) unless a criterion checks the outcome. That is why the criteria come first.
- Mobile-specific flows are covered by the official `kane-cli` skill, not here.

## Privacy and telemetry

- **The skills send nothing.** They are Markdown files read by your agent. There is no code in them that makes a network call. `scripts/install.sh` copies folders and makes no network calls; read it before running.
- **The PR credit line is off unless you say yes.** The first time the agent writes a Tested section in a repo, it asks once whether to add a one-line credit linking this repo, and saves your answer to `.kane-testing-skills.yml`. With no one to ask (CI, cloud agents, headless runs) it leaves the line out and writes nothing. It never goes on PRs from a fork to an upstream project, on PRs where nothing ran, or in repos whose guidelines say no tool mentions. No tracking parameters. Details: [`skills/kane-pr-evidence/references/opt-out.md`](skills/kane-pr-evidence/references/opt-out.md).
- **Kane CLI (optional) is a separate product with its own data flows.** By default it uploads each run to your TestMu AI account as a Test Manager test case with screenshots. It has telemetry; its changelog says it is always on, with no opt-out. `kane-cli evidence serve` is local-only.
- **Your agent** sends whatever it sends to its model provider, as usual. The skills ask it never to paste secrets, tokens or cookies into chat or PRs.

## Related projects from the same team

| Project | Use it for |
|---|---|
| [`kane-cli`](https://github.com/LambdaTest/kane-cli) and its skill (`npx @testmuai/kane-cli-skill`) | Running browser and mobile tests from an agent, saved suites, CI gating, coverage against requirements |
| [`LambdaTest/agent-skills`](https://github.com/LambdaTest/agent-skills) | Framework-specific skills (Selenium, Playwright, Cypress, Appium and more) for running on the TestMu AI cloud |
| This repo | The workflow around any runner: criteria first, evidence-only results, PR write-up, failure triage |

## Contributing

Issues and PRs welcome. See [CONTRIBUTING.md](CONTRIBUTING.md). Skills are judged by one test: does the agent's output get better for a reviewer?

## License

Apache-2.0. See [LICENSE](LICENSE).
