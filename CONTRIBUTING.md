# Contributing

Thanks for helping. A few rules keep the skills useful.

## What makes a good change

- It changes what an agent does, for the better, in a way you can show. Include a before/after: the prompt, the agent's output without your change, and with it.
- It keeps each `SKILL.md` under 500 lines. Move detail to `references/`.
- It keeps the frontmatter valid: `name` matches the folder, lowercase letters, numbers and single hyphens; `description` under 1024 characters and says when to use the skill.
- It does not make any skill depend on a paid product. Kane CLI stays optional everywhere.

## Things we will not merge

- Instructions that weaken a check to make a test pass.
- Marketing copy, extra attribution, tracking links or network calls inside skills.
- Commands we cannot verify against a tool's docs or `--help`.

## Checks before opening a PR

```bash
# frontmatter validation (agentskills.io reference validator)
skills-ref validate skills/<skill-name>
# Claude Code plugin manifest
claude plugin validate .
```

## Reporting a problem

Open an issue with: the agent and version, the prompt, what the agent did, and what you expected. Redact secrets and internal URLs.

## Code of conduct

Be kind and specific. Disagree with the idea, not the person.
