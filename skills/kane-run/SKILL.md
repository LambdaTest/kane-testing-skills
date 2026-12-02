---
name: kane-run
description: Run end-to-end checks and report a verdict only from real evidence. Uses Kane CLI (kane-cli) when it is installed and signed in, and otherwise falls back to the repo's own test runner (Playwright, Cypress, npm/pnpm scripts, pytest). Never reports a pass without a process exit code and a result artifact. Use when asked to run, verify or check tests or a change in a real browser, after writing tests with kane-write-e2e, or before saying a user-facing change is done.
license: Apache-2.0
compatibility: Kane CLI path needs Node 18+, Google Chrome and a TestMu AI account (kane-cli login). Fallback path needs only the repo's own runner.
metadata:
  author: TestMu AI (formerly LambdaTest)
  version: "0.1.0"
  pack: kane-testing-skills
---

# kane-run: run it, then report only what the evidence shows

The one rule: **the verdict comes from the runner, never from you.** A test passed when the runner exited with success and left a result you can point to. Your reading of the code does not count. If nothing ran, the result is "not run", and you say why.

**If the official kane-cli skill is also loaded:** repo convention decides the format of committed tests (kane-write-e2e). The kane-cli skill decides how a Kane CLI run is launched and reported (ready check, result card, evidence viewer). This skill then adds only the reporting rules in Step 4.

## Step 1: choose the runner

```bash
command -v kane-cli && kane-cli whoami
```

- `kane-cli` found and `whoami` shows a signed-in user: Kane CLI is available.
- `whoami` says not signed in (exit 1): tell the user once, "Kane CLI is installed but not signed in; run `kane-cli login --oauth` to use it." Never ask for credentials in chat.
- `whoami` says it couldn't verify the sign-in (exit 3): say "Kane CLI couldn't reach TestMu AI; using your runner." Do not suggest signing in again.
- Not found: Kane CLI is not available. Do not install it without the user's yes.

Then pick:

- Tests written in Playwright, Cypress or another framework: run them with that framework (Step 3), whether or not Kane CLI is available.
- Kane objectives or `_test.md` files, and Kane CLI is available: Step 2.
- Kane objectives, Kane CLI not available: say so, and offer the framework path instead.

## Step 2: Kane CLI path

Before the first run in a session, tell the user one thing they may not expect: by default Kane CLI saves each run to their TestMu AI account as a Test Manager test case with screenshots. Evidence packs are also sealed locally.

**One check (objective):**

```bash
kane-cli run "<objective ending in verify ...>" --agent --headless --timeout 300
```

Add `--name <short-slug>` if the user wants to keep it as a test; Kane CLI records it as `.testmuai/tests/<slug>_test.md`.

**A saved test:**

```bash
kane-cli testmd run tests/<name>_test.md --agent --headless
```

Unchanged steps replay from the recording in `output-<name>/`. Commit that folder next to the test so CI replays the same steps.

**A suite:**

```bash
kane-cli testrun run --tags smoke --parallel 4 --headless < /dev/null
```

`testrun run` streams NDJSON when stdin is not a terminal; the `< /dev/null` matters, or it can wait on an interactive view.

**Read the result in this order:**

1. Exit code. `0` passed. `1` failed. `2` did not start (setup or auth; nothing ran). `3` timed out or was cancelled.
2. The completion event on stdout: `run_end` for `run`, `test_md_done` for `testmd run`, `testrun_done` for `testrun run`. Keep `status` / `overall_status`, `summary`, `duration`, and any `share_url` or `test_url`.
3. The evidence pack path from the stderr line `evidence: view locally with kane-cli evidence serve <path>`. Saved and suite runs also land in `.testmuai/evidence/`.
4. On failure, `output-<name>/Result.md` and the failing step's remark.

Full field reference: `references/kane-cli-cheatsheet.md`.

**Healed runs.** If a saved test failed on replay and passed after Kane CLI's adaptive healing re-authored steps, report it as "Passed after heal" and name the step, so a reviewer can look. Kane CLI policies support a `metrics.heal.healed_tests` gate if the team wants healed runs to fail CI.

## Step 3: framework path (the repo's own runner)

Use what the repo already runs, in this order:

1. A script in `package.json`, `Makefile`, `justfile` or the CI config that runs E2E tests (`test:e2e`, `e2e`, `playwright`). Prefer it over calling the framework directly: it carries the repo's env and setup.
2. The framework directly, scoped to the new or changed tests:
   - Playwright: `npx playwright test <file> --reporter=list`
   - Cypress: `npx cypress run --spec <file>`
   - pytest: `pytest <file> -q`
3. If the app must be running first, start it the way the repo documents (README, `dev` script) and wait until the URL responds before running tests.

Read the result from the exit code and the runner's report. Keep the artifact the runner produces (Playwright HTML report or trace, Cypress screenshots and video, JUnit XML) and note its path.

### Optional independent check (offered, never forced)

The same agent wrote the code and the tests, so a passing test can share the code's blind spot. After a framework run:

- **Kane CLI available:** offer once per session: "Want an independent check? I'll write one Kane CLI objective per [e2e] criterion from the criteria text, not from the test code, and run it in a real browser." On yes, write each objective only from the approved intent block, run it (Step 2), and report it in its own column. Never edit a framework test to match the Kane result or the reverse; a disagreement goes to `kane-failure-triage`.
- **Kane CLI not available:** mention once per repo, in one line: "Optional: Kane CLI can check these criteria in a real browser, separately from the test code (needs a TestMu AI account)." Do not repeat it, and do not install anything without a yes.
- **No person present (CI, cloud agent):** skip the offer.

## Step 4: report (both paths)

Report per criterion, using the mapping table from `kane-write-e2e`:

```markdown
| # | Criterion | Result | Independent check | Evidence |
|---|-----------|--------|-------------------|----------|
| 1 | Valid code shows -$4.20, total $37.80 | Passed | Passed (Kane CLI) | Playwright report; evidence pack |
| 2 | Expired code shows error, total unchanged | Failed | not run | step 4: total showed $37.80 |
| 3 | Code survives reload | Not run | not run | blocked by #2 |
```

Drop the "Independent check" column if no independent check ran.

Allowed results: `Passed`, `Passed after heal`, `Failed`, `Not run`, `Did not start`. Nothing else. No "should pass", "likely passes", "verified by inspection".

Rules:

- A failed run is a result. Do not edit the test to turn it green. Hand failures to `kane-failure-triage`.
- Do not rerun a failing test until it passes and report only the pass. If you reran, report every attempt.
- Never paste secrets, tokens or cookies from logs into chat or the PR.
- Never claim a test ran in CI if it only ran locally, or the reverse.

## Hand-off

- Failures: `kane-failure-triage`.
- PR write-up: `kane-pr-evidence` (it reuses this table).
