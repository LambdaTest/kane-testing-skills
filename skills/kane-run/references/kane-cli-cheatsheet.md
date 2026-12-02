# Kane CLI cheat sheet (for this pack)

Everything here is taken from Kane CLI's public README, user guide and AGENTS.md (github.com/LambdaTest/kane-cli, testmuai.com/kane-cli-agent/AGENTS.md). Check `kane-cli <command> --help` for your installed version; flags change between releases.

## Install and sign in

```bash
npm install -g @testmuai/kane-cli        # Node 18+; or: brew install LambdaTest/kane/kane-cli
kane-cli login --oauth                    # opens a browser; never paste keys into chat
kane-cli whoami                           # who is signed in
kane-cli balance                          # credits left
```

CI (no browser): pass credentials from the secret store, for example
`kane-cli login --username "$LT_USERNAME" --access-key "$LT_ACCESS_KEY"`.

Kane CLI needs Google Chrome (stable). Set `KANE_CLI_CHROME_PATH` for a non-standard location.

## Commands this pack uses

| Purpose | Command |
|---|---|
| One-off check | `kane-cli run "<objective>" --agent --headless --timeout 300` |
| Keep a one-off as a test | add `--name <slug>` (writes `.testmuai/tests/<slug>_test.md`) |
| Run a saved test | `kane-cli testmd run <file>_test.md --agent --headless` |
| Run a suite | `kane-cli testrun run --tags <tag> --parallel 4 --headless < /dev/null` |
| Open evidence locally | `kane-cli evidence serve <pack.evidence>` (local server; nothing uploads) |
| Check a pack is intact | `kane-cli evidence validate <id-or-path> --json` |
| Requirements to tests | `kane-cli context ingest <file> --mode agent`, then `kane-cli design tests --use-case <ref> --mode agent` |
| Coverage per criterion | `kane-cli cover` |

Assurance commands (`context`, `design`, `cover`, `maintain`) take `--mode agent`, not `--agent`.

## Exit codes

| Code | `run` / `testmd run` | `testrun run` |
|---|---|---|
| 0 | passed | all passed |
| 1 | failed | a test failed |
| 2 | did not start (setup/auth; no credits used) | nothing ran |
| 3 | timeout or cancelled | cancelled |

## Completion events (stdout NDJSON)

- `run`: `run_end` with `status`, `summary`, `one_liner`, `duration`, `credits_consumed`, `final_state`, `test_url`.
- `testmd run`: `test_md_done` with `overall_status`, `duration_s`, `session_id`, optional `share_url` (a no-login link valid for 7 days; absent on a pure replay).
- `testrun run`: `testrun_done`.

Ignore event types and fields you do not recognise; new ones appear between releases.

## Where things land

- Evidence packs: `.testmuai/evidence/` for saved and suite runs; for one-off runs, the session directory named in the stderr hint.
- Saved test results: `output-<name>/Result.md` next to the test. Commit `output-<name>/` so CI replays the same recording.

## Data that leaves the machine

- By default each run is uploaded to the signed-in TestMu AI account as a Test Manager test case (screenshots and run details).
- Kane CLI has its own telemetry. Its changelog says it is always on, with no opt-out.
- `kane-cli evidence serve` is local-only: the hosted viewer page reads the pack from your machine.

## CI

The official GitHub Action `LambdaTest/kane-cli/integrations/github-action/kane-cli-browser-run@main` installs Chrome and Kane CLI, runs an objective or a glob of `_test.md` files, uploads the evidence pack as an artifact, posts a verdict comment on the PR, and exposes an `evidence-url` output. Use that link in the PR write-up; it lasts as long as the artifact.
