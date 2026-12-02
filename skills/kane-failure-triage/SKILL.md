---
name: kane-failure-triage
description: Classify a failing or flaky end-to-end test before touching it, as a real product bug, a changed UI path, a changed requirement, an environment problem, a flaky test, or a wrong test, and apply the fix that matches. Repairs how a test reaches its target, never what it checks. Use when an E2E, UI, browser, Playwright, Cypress or Kane CLI test fails, fails intermittently, passes only on retry, or when asked to fix a red build or flaky test.
license: Apache-2.0
metadata:
  author: TestMu AI (formerly LambdaTest)
  version: "0.1.0"
  pack: kane-testing-skills
---

# kane-failure-triage: classify first, fix second

The fastest way to lose trust in a test suite is to "fix" a failing test by weakening what it checks. This skill forbids that. A test has two parts:

- **The path**: how it gets there (clicks, locators, waits, navigation). The path may be repaired.
- **The verdict**: what it checks (the acceptance criteria). The verdict is fixed. Only a human changes it, and only when the requirement changed.

## Step 1: gather evidence, not opinions

Collect before deciding:

1. The failing step and its error text.
2. A screenshot of the page at failure.
3. Console errors and failed network requests (4xx/5xx) around that step.
4. Whether it fails on the base branch too (run the same test on `main` if cheap). If the test covers a feature that does not exist on the base branch yet, say so and skip this check.
5. Whether it fails every time: rerun the same test on the same commit 3 times, no code changes. Record each outcome.

Where to find these:

- **Kane CLI**: the evidence pack is a zip. `unzip -l <pack>.evidence` lists it; the failed step has `steps/<n>-<id>/screenshot.png`, `annotated.png` and `failure.yaml`; logs are in `tests/<id>/logs/` (`*-console.ndjson`, `*-network.har`). For a saved test, also read `output-<name>/Result.md`.
- **Playwright**: the trace (`npx playwright show-trace <trace.zip>`) or the HTML report; screenshots in `test-results/`.
- **Cypress**: `cypress/screenshots/`, `cypress/videos/`, and the run log.

## Step 2: classify

Pick exactly one. If two fit, pick the one higher in the list.

| Class | Signs | What to do |
|---|---|---|
| **Environment** | Did not start, auth error, app not reachable, missing env var or secret, Chrome missing. Kane CLI exit `2`; timeouts exit `3`. | Fix setup. Do not edit the test. |
| **Product bug** | The path worked; the outcome is wrong. Wrong total, wrong message, missing record, 500 from the API. Also fails on a clean rerun. | Report it as a bug with the evidence. Do not edit the test. If the PR caused it, fix the code. |
| **Requirement changed** | The app behaves as the new ticket says, and the criterion reflects the old behaviour. | Stop and ask the human to approve a new criterion. With Kane CLI assurance, `kane-cli maintain reconcile` walks the suite through a requirement change. |
| **Path changed** | The outcome is reachable; the test cannot find its way. Renamed button, moved menu, new step in the flow, new id. | Repair the path only (Step 3). Assertions stay byte-for-byte the same. |
| **Flaky** | Same commit, mixed outcomes across reruns. Timing, shared test data, test order, animations, third-party scripts. | Fix the cause (Step 4). Never add sleeps, retries or longer timeouts as the fix. |
| **Wrong test** | The test never checked the criterion correctly (wrong expected value copied, asserts the trigger not the outcome). Fails on base branch too, and the app is right. | Fix the test to match the approved criterion, and say so plainly in the PR. |

A test that only passes with retries is **Flaky**, not passing.

When the fix is in the product code (a product bug the PR caused), leave the test as it is, rerun the failed test, then run the rest of its file or suite once to check nothing else moved. Report every run, the failing ones included.

Before changing anything, read `references/never-do.md`: the list of edits that would turn a real failure into a false pass.

## Step 3: repairing a path

- **Kane CLI saved tests**: replay failures go through adaptive healing by default (shrinking replay windows, then re-authoring the affected steps). If healing passed the run, report "passed after heal" and review the healed step. If you edit a step by hand, edit the step's wording (the intent), not its check line. For tests designed through the assurance commands, classify first; Kane CLI adopts a hand edit as the next design version.
- **Playwright / Cypress**: move to a user-facing locator (`getByRole` with a name, `getByLabel`, `getByText`) that matches what the element is, not where it sits. Keep the same `expect` lines.

After repairing, rerun 3 times. All three must pass.

## Step 4: fixing flakiness at the cause

| Cause | Fix |
|---|---|
| Asserting before the UI settled | Use a waiting assertion on the final state (`await expect(...).toHaveText(...)`; Kane: end the step on a `verify` of the end state). |
| Shared or reused data | Unique data per run (timestamp suffix, factory helper; Kane: `{{smart.random_email}}`). |
| Test order dependence | Each test sets up its own state. |
| Optional popups | Guarded, optional step; never an assertion. |
| Third-party widget latency | Stub it if the criterion is not about it; otherwise assert on our side of the integration. |

If you cannot find the cause, quarantine is a human decision. Say "I could not find the cause; here are the 3 run outcomes and evidence" and stop.

## Step 5: report

```markdown
**Failing test:** tests/e2e/promo.spec.ts › "expired promo code shows an error"
**Class:** Product bug
**Evidence:** step 4 screenshot shows total $37.80 (expected $42.00); `POST /api/cart/promo` returned 200 for an expired code. Fails 3/3 on this branch, passes 3/3 on main.
**Action:** Reported, test unchanged. Likely cause: `isExpired()` compares dates in local time (src/promo.ts:41).
```

Hand the result to `kane-pr-evidence` so the PR shows it.
