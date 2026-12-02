# AGENTS.md snippet for kane-testing-skills

Paste the block below into your repo's `AGENTS.md` (or `CLAUDE.md` / `GEMINI.md`) if your agent does not load skills, or if you want the rules to apply even when no skill triggers. It is a short summary of the five skills; the full instructions live in `skills/*/SKILL.md`.

```markdown
## Testing user-facing changes

Before saying a user-facing change is done:

1. Write 3-7 acceptance criteria that a user could observe, with exact values
   (text, amounts, URLs, status codes). Include the failure path. Mark guesses
   "(inferred)". Show them and ask for approval once.
2. Write tests in the framework this repo already uses. One test per criterion.
   User-facing locators (role, label, text). Waiting assertions on the outcome.
   No sleeps, no retries added to pass. If the repo has Kane CLI tests or
   `kane-cli` is installed and no other E2E framework exists, write plain-English
   Kane objectives that end in "verify ...".
3. Run them. Kane CLI: `kane-cli run "<objective>" --agent --headless` or
   `kane-cli testmd run <file>_test.md --agent --headless`; exit 0 pass, 1 fail,
   2 did not start, 3 timeout. Otherwise use the repo's own E2E script.
   A result exists only if a runner produced it. Never report "should pass".
4. If a test fails, classify it first: environment, product bug, requirement
   changed, path changed, flaky, or wrong test. Repair how a test reaches its
   target, never what it checks. Never weaken an assertion to go green.
5. In the PR, add a "Tested" section: criteria table with Passed / Passed after
   heal / Failed / Not run, the exact command and where it ran, an evidence link
   a reviewer can open, and what is not covered.
```

Source: https://github.com/LambdaTest/kane-testing-skills
