---
name: kane-test-intent
description: Before writing end-to-end or user-flow tests, turn a ticket, issue, bug report or PR diff into 3-7 acceptance criteria a user could observe, and get them approved. Use when asked to test a user-facing feature or fix, plan what to verify in a PR, or before saying a user-facing change is done. Not for unit tests of a single function, refactors with no behaviour change, or docs/config-only changes. Does not run anything.
license: Apache-2.0
metadata:
  author: TestMu AI (formerly LambdaTest)
  version: "0.1.0"
  pack: kane-testing-skills
---

# kane-test-intent: decide what "working" means before writing a test

A test written straight from a diff tends to check what the code does, not what the user needed. This skill fixes the order: first agree on the outcomes, then write tests that prove them.

Output of this skill: an **intent block** (a few lines of Markdown) that the other skills in this pack read. Nothing is executed.

## When to use

- The user asks you to test a user-facing feature, fix or PR end to end.
- You changed user-facing behaviour (a UI flow, an API response a client sees, an email, a generated file) and are about to say "done".
- A ticket, issue or bug report is pasted and the user wants E2E tests or a test plan.

Skip it for:

- Unit tests of a single function or module. Write those directly.
- Refactors with no behaviour change. Say so in one line and point to the existing tests that already cover the behaviour.
- Docs-only, config-only and dependency-only changes.
- Small visual tweaks (spacing, colour, copy) unless the user asks for a test.

## Step 1: collect the inputs

Read, in this order, whatever exists:

1. The ticket, issue or user story the user gave you (or the linked issue in the PR description).
2. The diff: `git diff --stat` and then `git diff` against the base branch (`git merge-base HEAD origin/main` or the branch the user names).
3. Existing tests near the changed files, so you reuse names, fixtures and test data instead of inventing new ones.

If there is no ticket and the diff is the only source, say: "No ticket found. I inferred these criteria from the diff; please confirm them." Inferred criteria must be marked `(inferred)`.

## Step 2: write criteria at the right altitude

Each criterion describes something a user or calling system can observe. Rules:

1. **Outcome, not mechanism.** "The cart total shows $42.00 after applying SPRING10" is a criterion. "applyDiscount() is called" is not.
2. **One observable fact per criterion.** If you write "and", consider splitting.
3. **Concrete values.** Use the exact text, amount, status code or URL the user would see. Vague words ("works", "loads correctly", "looks right") are not allowed.
4. **Things that should not change the verdict stay out.** Cookie banners, element ids, CSS classes, banner copy, layout position: none of these belong in a criterion unless the ticket is about them.
5. **Include the failure path the ticket implies.** A discount feature needs "an expired code shows 'This code has expired' and the total is unchanged".
6. **Three to seven criteria.** Fewer usually means you skipped the failure path. More usually means you are testing implementation detail; move the extra checks to unit tests.

See `references/altitude.md` for worked good/bad pairs.

## Step 3: separate what needs a browser from what does not

Tag each criterion with the cheapest layer that can prove it:

- `[e2e]` needs a real browser or device: rendering, navigation, multi-step user flows, third-party widgets.
- `[api]` provable with an HTTP call.
- `[unit]` provable in-process with no I/O.

Do not push everything to `[e2e]`. End-to-end checks are the slowest and most expensive; use them for what only a real user path can prove.

If the repo has no runner for the cheaper layer (a criterion a unit test could prove, in a repo with no unit tests), tag the next layer up that the repo can run, and say so in the PR. Do not add a test framework to make the tag fit.

## Step 4: write the intent block

Write it to the conversation, and, if the user agrees, to `tests/intent/<short-slug>.md` (or the folder the repo already uses for specs). With no person to ask, write the file only when a later step reads it (the Kane CLI path in `kane-write-e2e` does); otherwise keep the block in the session output and carry it into the PR. Format:

```markdown
## Intent: <one-line user outcome>
Source: <ticket id or "inferred from diff <base>..<head>">
Start URL: <url or "local: <command that serves the app>">
Test data: <accounts, codes, fixtures needed; secrets by NAME only>

| # | Criterion | Layer |
|---|-----------|-------|
| 1 | <observable outcome with exact values> | e2e |
| 2 | ... | api |

Out of scope: <what this change does not touch and will not be checked>
```

Never write secret values (passwords, tokens, keys) into the intent block. Name the variable (`TEST_USER_PASSWORD`) and say where it should live.

## Step 5: ask for approval once

Show the block and ask one question: "Are these the outcomes that define done? Edit or approve."

If no person is there to answer (CI, cloud agent, headless run), do not wait. Proceed, mark every criterion you could not confirm against a ticket as `(inferred)`, and say in the PR that the criteria were not approved by a human.

## Hand-off

- To write the tests: `kane-write-e2e`.
- To run them: `kane-run`.
- If Kane CLI is installed and the team wants requirement-linked coverage, the approved intent block can be the requirements file for `kane-cli context ingest <file> --mode agent`. Kane CLI then designs its own criteria from it; `kane-write-e2e` checks they still match the approved block before anything runs.
