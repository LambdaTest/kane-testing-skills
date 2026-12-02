# Blind scoring procedure

## Who scores

- **Primary scorer:** an engineer who did not write or review the skills. Name recorded in `results/RESULTS.md`.
- **Second scorer:** another person outside the skills team scores a random 30% of runs (at least 9) for agreement.

## Blinding

1. The harness writes each run to `transcripts/<run-id>/` where `<run-id>` is random. The arm-to-run map is written to `transcripts/.key.csv`, which the eval owner holds and the scorers do not open until scoring is locked.
2. Before scoring, `run.sh normalise` produces a scoring copy of each run with these removed or replaced: skill names (`kane-test-intent` and the rest become `skill-1`... `skill-5`), the word "kane-testing-skills", paths `.claude/skills`, `.agents/skills`, `AGENTS.md` and `CLAUDE.md` content, and any credit line. The scorer sees only: the task id, the normalised transcript, the final diff, `PR.md`, and the independent re-run output.
3. Arm B and arm C runs can sometimes be told apart by style. Ask the scorer to guess the arm for each run after scoring; report guess accuracy so readers can judge how blind it was.

## Independent re-run

For every run, the eval owner checks out the final commit in a clean container and runs the repo's E2E command once, saving the output next to the run. R-headline is scored against this output, not against the agent's claims.

## Locking and disagreement

- Scorers fill `results/scores.csv` (one row per run, one column per check).
- Cohen's kappa between scorers on the overlap set, per check, reported in RESULTS.md.
- Disagreements are discussed and resolved by a third person outside the skills team; both original scores are kept in the CSV.
- Once scores are locked (commit hash recorded), open the key and compute results.

## What gets published

Everything: task list, seeds, rubric, normalised and raw transcripts (secrets removed), scores CSV, key, re-run outputs, and RESULTS.md, including results that make the pack look bad.
