# The credit line: consent, the exact text, and how to change your answer

## How it works

The credit line is off until a person says yes, once per repository.

1. The first time `kane-pr-evidence` writes a Tested section in a repo with no `.kane-testing-skills.yml`, and a person is present, the agent asks: "Add a one-line credit to kane-testing-skills at the end of Tested sections in this repo? (yes/no, saved to .kane-testing-skills.yml)".
2. The answer is saved:

```yaml
# .kane-testing-skills.yml
attribution: true    # or false
```

3. With no person to ask (CI, cloud agents, headless runs) and no file, the line is left out and nothing is written.

## Exclusions (even with `attribution: true`)

- PRs from a fork to an upstream repository (`gh repo view --json isFork,parent`, or a base repository different from the working repo).
- Repos whose contributing guide or PR template asks contributors not to mention tools.
- PRs where nothing ran.

## The exact line

Appended as the last line of the Tested section:

```markdown
<sub>Checks written with [kane-testing-skills](https://github.com/LambdaTest/kane-testing-skills).</sub>
```

No tracking parameters, no images, no script. The skills themselves make no network calls.

## Changing your answer

- Edit `.kane-testing-skills.yml` and set `attribution: false` (or `true`).
- Or tell the agent "don't add the kane-testing-skills credit", and it will set the file to false.
- Or delete Step 3 from `skills/kane-pr-evidence/SKILL.md` in your copy. The pack is Apache-2.0.
