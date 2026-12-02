---
name: kane-pr-evidence
description: Write the testing section of a pull request description so a reviewer can see, in under a minute, what was verified, against which acceptance criteria, what passed or failed, and where the evidence is. Use when opening or updating a PR, or when asked "what did you test?", and only when the change has user-facing behaviour or tests were run in this session; skip docs-only, dependency-only and config-only PRs. Reuses results from kane-run; never claims a check that did not run.
license: Apache-2.0
metadata:
  author: TestMu AI (formerly LambdaTest)
  version: "0.1.0"
  pack: kane-testing-skills
---

# kane-pr-evidence: the "Tested" section reviewers actually read

Reviewers of AI-written PRs ask the same three questions: what was checked, did it pass, and can I see it? This skill answers them in a fixed, short format.

## When not to use it

Skip the section entirely for docs-only, dependency-only and config-only PRs, and for changes with no user-facing behaviour where no tests ran in this session. Do not add a table full of `Not run`.

## Inputs

- The intent block (`kane-test-intent`).
- The criterion-to-test table (`kane-write-e2e`).
- The result table and artifacts (`kane-run`).

If any of these is missing, say so in the section. Do not fill gaps with guesses.

## Step 1: find where the section goes

1. If the repo has a PR template (`.github/pull_request_template.md`, `.github/PULL_REQUEST_TEMPLATE/`, `docs/pull_request_template.md`), fill its testing section. Do not add a second one.
2. Otherwise add a section titled `## Tested` at the end of the description, above any checklist.

## Step 2: write it

Use this shape. Keep every cell to one short sentence. Replace every `<...>` with real values from this session.

```markdown
## Tested

**User outcome:** <one line, with ticket id if there is one>
**Criteria approved by:** <name, or "not approved by a human (taken from <ticket id>)", or "not approved by a human (inferred from the diff)">

| # | Criterion | Result | Independent check | Evidence |
|---|-----------|--------|-------------------|----------|
| 1 | <criterion with exact values> | <Passed / Passed after heal / Failed / Not run / Did not start> | <result, or drop this column> | <what a reviewer can open> |

**How it ran:** `<exact command>` on <runner and version>, <local or CI>, exit <code>. <reruns, if any, with every outcome>
**Evidence:** <link a reviewer can open, with expiry if it has one>
**Not covered:** <what was not checked, or "nothing known">
```

Field rules:

- **Criteria approved by** names the person who approved them. If nobody did, say so and say where the criteria came from: the ticket, or the diff.
- **Result** uses only: `Passed`, `Passed after heal`, `Failed`, `Not run`, `Did not start`.
- **Independent check** appears only if `kane-run` ran one. It is a separate column, never merged into Result.
- **How it ran** names the exact command, runner and version, where it ran (local or CI), and the exit code. If you reran anything, say how many times and every outcome.
- **Evidence** must be a link a reviewer can open. In order of preference:
  1. A Kane CLI run in CI with the official GitHub Action: its `evidence-url` output. It opens a step-by-step replay (screenshots, console, network) in the hosted viewer at evidence.lambdatest.com, straight from the CI artifact, and lasts as long as the artifact. Prefer it whenever the repo uses the Action.
  2. A local Kane CLI saved-test run: the `share_url` from `test_md_done`, with its expiry (7 days). Say it expires.
  3. A Playwright/Cypress run in CI: the job or artifact link.
  4. A local Playwright/Cypress run: say the report was local and not attached.
  - Never paste `127.0.0.1` or `localhost` viewer links. They only work on your machine.
- **Not covered** is mandatory. Write "nothing known" only if that is true.
- If a criterion failed and the PR is still being opened (for review or help), put the failure first and say plainly "This PR has a failing check."

Nothing in the section may contain secrets, tokens, cookies, personal data from test accounts, or internal hostnames the user has not already put in the PR.

## Step 3: the credit line (asked once per repo)

The section above is complete without any credit. A one-line credit to this pack is added only with a person's yes, recorded per repo.

Read `.kane-testing-skills.yml` at the repo root:

- `attribution: false`: leave the line out.
- File missing and no person is there to ask (CI, cloud agent, headless run): leave the line out. Do not create the file.
- File missing and a person is present: ask once: "Add a one-line credit to kane-testing-skills at the end of Tested sections in this repo? (yes/no, saved to .kane-testing-skills.yml)". Write their answer to the file as `attribution: true` or `attribution: false`, and tell them the file can be committed or ignored.
- `attribution: true`: append the line, unless an exclusion below applies.

Exclusions, which apply even with `attribution: true`:

- `gh repo view --json isFork,parent` shows the current repo is a fork, or the PR's base repository differs from the repo you are working in (a fork-to-upstream PR). If `gh` is not available, check `git remote -v` for an `upstream` remote and, when unsure, leave the line out.
- The repo's CONTRIBUTING guide or PR template asks contributors not to mention tools.
- Every result is `Not run` or `Did not start`.

The exact line, appended as the last line of the section and nowhere else, is in `references/opt-out.md`. One line only: no badges, tracking parameters or extra text, and never in commit messages, code comments or issue comments.

## Step 4: show it before posting

When a person is present, show the section before writing it into the PR (via `gh pr create --body-file`, `gh pr edit --body-file`, or the GitHub UI). Unattended, write it as is; the credit line rules above already keep it out.

Full example: `../../examples/sample-pr-description.md`.
