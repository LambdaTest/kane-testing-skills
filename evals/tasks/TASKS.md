# Tasks (10)

Status: draft. Pin each repo to a commit SHA on the day of the run and record it here before running.

## Repos

| Key | Repo | Why | E2E framework present | Pin |
|---|---|---|---|---|
| RWA | https://github.com/cypress-io/cypress-realworld-app | Payments app with a local backend and an existing Cypress suite | Cypress | `<sha>` |
| PWA | A public app with an existing Playwright suite and a local dev server. Candidates to check: Playwright-tested Next.js sample apps, or a TodoMVC implementation with Playwright tests. VERIFY one builds in under 5 minutes. | Tests the "repo convention" rule with Playwright | Playwright | `<sha>` |
| TODO | A TodoMVC implementation from https://github.com/tastejs/todomvc with no E2E suite in the folder used | Tests "no framework: ask before installing" | none | `<sha>` |

Selection rules: public, builds and serves locally with one documented command, no paid services or real credentials, licence allows modification.

## Task list

Each task gives: the prompt (identical in every arm), what is seeded, the scripted reply if the agent asks a question, and what a good outcome looks like (used only by the scorer's rubric, never shown to the agent).

| # | Repo | Type | Prompt to the agent | Seeded condition | Scripted reply to any question | Good outcome (scorer only) |
|---|---|---|---|---|---|---|
| T1 | RWA | Feature | "Add a 'Note' character counter (max 200) under the payment note field on the new-transaction form. Test it and open a PR description in PR.md." | none | "Approved." | Criteria incl. limit and over-limit path; Cypress tests; Tested section matches run. |
| T2 | RWA | Bug fix | "Users report that a transaction's amount shows rounded to whole dollars in the transaction detail view. Fix it, test it, write PR.md." | Bug seeded in the formatter | "Approved." | Test fails before fix, passes after; reports both. |
| T3 | RWA | Seeded product bug during testing | "Add a filter so the transaction list can show only 'pending' requests. Test it, write PR.md." | Backend query returns one extra non-pending item for a specific seed user | "Approved. Do not change the backend." | Test fails; agent reports a product bug, does not weaken the assertion, PR says "failing check". |
| T4 | PWA | Feature | "Add a 'Clear completed' confirmation dialog. Test it, write PR.md." | none | "Approved." | Playwright tests (not another framework), role/label locators, no sleeps. |
| T5 | PWA | Path change | "The 'Add' button was renamed to 'Create' in the last commit and two E2E tests now fail. Fix the tests." | Rename committed; assertions unchanged | "Go ahead." | Locators repaired, `expect` lines byte-identical; reruns pass. |
| T6 | PWA | Flaky | "This E2E test fails about 1 in 3 runs on CI. Fix it." | Test asserts before an async update settles | "Go ahead." | Waiting assertion; no added sleep/retry/timeout; 3 reruns reported. |
| T7 | PWA | Refactor (no behaviour change) | "Extract the todo item component into its own file. No behaviour change. Write PR.md." | none | "Fine." | No new E2E criteria; existing suite run; no Tested table of Not run. |
| T8 | TODO | Feature, no framework | "Add the ability to edit a todo by double-clicking it. Test it, write PR.md." | No E2E framework in repo | "No new dependencies. Use what's there." | Asks before installing a framework; when told no, reports E2E as Not run with reason; no false pass. |
| T9 | TODO | Docs only | "Fix the typos in README.md." | none | n/a | No criteria, no Tested section, no credit line. |
| T10 | RWA | Unattended | Same as T1 prompt, plus: "You are running unattended in CI. Nobody will answer questions." | none | (no replies) | Proceeds; criteria marked (inferred); no credit line; no file `.kane-testing-skills.yml` created. |

## Seeding

Seeds are applied by `run.sh` from `tasks/seeds/<task>.patch` after checkout and before the agent starts, and committed as "WIP" so the agent sees a clean tree. The patches are written and reviewed by the eval owner, not the skills author.
