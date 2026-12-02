---
name: kane-write-e2e
description: Write end-to-end tests from approved acceptance criteria, in whatever the repo already uses. If the repo has Playwright, Cypress or another E2E framework, write idiomatic tests there with resilient, user-facing locators and assertions on outcomes. If Kane CLI is installed, express the checks as plain-English Kane objectives or designed _test.md tests instead of hand-written scripts. Use after kane-test-intent, or when asked to add, write or generate E2E, UI, browser or end-to-end tests for a change.
license: Apache-2.0
metadata:
  author: TestMu AI (formerly LambdaTest)
  version: "0.1.0"
  pack: kane-testing-skills
---

# kane-write-e2e: write the test the repo will actually keep

Input: an approved intent block from `kane-test-intent`. If there is none, run that skill first; do not write a test without criteria.

The criteria are the contract. This skill only decides how to express them.

**If the official kane-cli skill is also loaded:** repo convention decides the format of committed tests (this skill). The kane-cli skill decides how a Kane CLI run is launched and reported.

## Step 1: pick the format (repo convention wins)

Check, in order, and use the first that applies:

1. **The repo already has Kane tests** (`*_test.md` files, or a `.testmuai/` folder): write Kane tests. Go to "Kane CLI path".
2. **The repo already has another E2E framework**: `playwright.config.*`, `cypress.config.*`, `wdio.conf.*`, a `tests/e2e` folder, or an `e2e` script in `package.json`. Write tests in that framework. Go to "Framework path".
3. **No E2E tests yet, Kane CLI is installed** (`command -v kane-cli` succeeds): offer Kane objectives. Go to "Kane CLI path".
4. **No E2E tests yet, no Kane CLI**: ask the user which they want: Playwright (free, scripts you maintain) or Kane CLI (plain-English tests, needs a TestMu AI account). Do not install anything without a yes.

Never mix two E2E frameworks in one PR. Never convert a team's existing tests to another framework unless asked.

## Kane CLI path

Kane CLI tests are plain English. There are no selectors to write.

**If the official `kane-cli` skill is installed** (a `kane-cli/SKILL.md` exists under `.claude/skills`, `.agents/skills`, `~/.claude/skills`, `~/.agents/skills` or `~/.gemini/skills`): follow it for authoring. It routes test-case creation through the assurance commands. The approved intent block from `kane-test-intent` is the requirements file it asks for:

```bash
kane-cli context ingest tests/intent/<slug>.md --mode agent
kane-cli design tests --use-case <use-case-ref> --mode agent
```

Take `<use-case-ref>` from the ingest/extract output; do not invent one. Kane CLI designs its own acceptance criteria from the file. After `design tests`, compare the designed criteria with the approved intent block, one to one. If Kane CLI added, dropped or reworded a criterion, or changed an expected value, show the difference to the user and wait for a yes before running. With no person to ask, run only the designed tests that match an approved criterion and list the rest as `not covered`.

**For a quick check without a saved suite**, turn each `[e2e]` criterion into one objective. Pattern: start URL, actions as intent, literal data, end on a check of what is on screen.

```text
Go to https://staging.example.com/cart, apply the promo code "SPRING10",
then verify the discount line shows "-$4.20" and the total shows "$37.80"
```

Rules for objectives (from the Kane CLI agent guide):

- Every objective needs a start URL, in the text or via `--url`.
- End every flow with a `verify` or `assert` on the resulting state. A check on a button that disappears on success fails exactly when the feature works.
- Use `store ... as 'name'` to capture a value; refer to it later in plain English ("the stored order_id value"), not `{{order_id}}`.
- Keep one objective under about 15 steps. Split longer flows.
- Put secrets in a variables file with `"secret": true`. Never inline them.

Hand the objectives to `kane-run`.

## Framework path (Playwright shown; same principles for Cypress and others)

Match the repo first: folder, file naming, fixtures, page objects, `baseURL`, test data helpers. Read two existing tests before writing one.

Then follow these rules. They are what keeps a test from breaking on every UI tweak:

1. **One test per criterion**, named after the criterion: `test('expired promo code shows an error and keeps the total', ...)`.
2. **User-facing locators**, in this order of preference: `getByRole` with an accessible name, `getByLabel`, `getByPlaceholder`, `getByText`, then `getByTestId` if the repo uses test ids. No CSS class or XPath selectors unless nothing else identifies the element.
3. **Web-first assertions that wait**: `await expect(locator).toHaveText(...)`, `toBeVisible()`, `toHaveURL(...)`. Never `page.waitForTimeout(...)` or fixed sleeps.
4. **Assert the outcome from the criterion**, with the exact values. Do not assert intermediate DOM details the criterion does not mention.
5. **Fresh data per run** for anything that must be unique (sign-up emails, order references). Use the repo's helper, or a timestamp suffix.
6. **Optional UI is optional**: handle a cookie banner with a guarded click, never as an assertion.
7. **No retries or longer timeouts to make a test pass.** If it only passes with retries, that is a finding for `kane-failure-triage`, not a fix.

See `references/playwright-patterns.md` for a full example built from an intent block.

## Step 2: map tests back to criteria

At the end, print a table the PR skill will reuse:

```markdown
| # | Criterion | Test |
|---|-----------|------|
| 1 | Valid code shows -$4.20 and total $37.80 | tests/e2e/promo.spec.ts › "valid code applies discount" |
| 2 | Expired code shows error, total unchanged | tests/e2e/promo.spec.ts › "expired promo code ..." |
```

Every criterion gets a row. A criterion with no test is listed with `not covered` and a reason. Do not hide gaps.

## Hand-off

Run them with `kane-run`. Do not claim they pass until `kane-run` reports a real result.
