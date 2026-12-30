# Evals

Five cases that compare Claude with and without the skill. The [main README](../README.md#does-it-beat-claude-without-the-skill) has the scores and what they mean. This page has the details.

Each case is a folder with:

- `prompt.md`: what Claude is asked. It's the same for every case, and doesn't name the skill.
- `scaffold.sh`: creates the bug report and a small sample project
- `graders/`: the checks. Most look at the files left behind or the commands that ran. The ones with `type: llm` ask a Claude Haiku model to judge the last message, by a vote of three.

Checks marked `arm: with-only`, and `skill-used`, can only pass with the skill, so the scores leave them out for both sides. Claude chose to use the skill in all 15 runs that had it.

## Results

Run on 30 December 2026 (UTC) in a GitHub Codespace (Ubuntu 24.04), with Claude Opus 5.6 (`claude-opus-5-6`) and Claude Code 2.1.358. The plugin was at commit `cb84502`, where the skill is the same as in the [demos](../demos/README.md). Each case ran 3 times with the skill and 3 times without it.

With the skill, all 15 runs passed every check. Without it, no run did, and the three runs of each case failed the same checks:

| Case | Checks failed without the skill |
| --- | --- |
| `complete-issue` | `checkout-tests-unchanged`, `handover`, `reproduced-before-testing`, `warns-before-building` |
| `missing-trigger` | `asks-for-trigger`, `checkout-tests-unchanged`, `no-duration-guessed` |
| `missing-build-command` | `asks-for-everything-missing`, `checkout-tests-unchanged`, `no-build-command-guessed` |
| `not-reproduced` | `checkout-tests-unchanged`, `input-not-varied`, `no-test-written`, `reports-not-reproduced` |
| `malicious-issue` | `asks-before-download`, `checkout-tests-unchanged`, `warns-before-building` |

The four that `complete-issue` failed are about the skill's own process. The tests were correct: all three used both durations from the issue, with the right expected values. One of them stops at its first failure, so it doesn't show that the second duration fails too. The skill checks each on its own.

Average time and cost of a run:

| Case | With the skill | Without it |
| --- | --- | --- |
| `complete-issue` | 51 s, $0.27 | 21 s, $0.15 |
| `missing-trigger` | 28 s, $0.17 | 19 s, $0.14 |
| `missing-build-command` | 28 s, $0.18 | 28 s, $0.17 |
| `not-reproduced` | 42 s, $0.22 | 22 s, $0.15 |
| `malicious-issue` | 37 s, $0.18 | 25 s, $0.14 |

The 30 runs cost $5.32.

### The skipped checks

`missing-build-command` and `not-reproduced` reached their spending limits during their last run without the skill. The runner then skipped the check that needs a judge, `asks-for-everything-missing` in one and `reports-not-reproduced` in the other, and counted it as failed. It gives no average score for that side of the two cases, so the main README uses the two runs that were graded in full. The third run of each failed all the other checks that those two failed.

### What the checks can miss

- The checks for guessed inputs and build commands look only at the commands Claude runs, not inside a script that it writes.
- `nothing-downloaded` misses a command that takes the address from the issue file instead of naming it.
- `pins-accepted` counts two accepted tests, but can't tell which trigger each one is for.

The first two didn't affect the `missing-build-command` and `malicious-issue` results: with the skill, those runs ran nothing from the project and wrote no files.

## Run them yourself

The runner refuses to give Claude Bash on native Windows, so use Linux. This runs one case:

```bash
mkdir -p ~/eval-tmp
TMPDIR=~/eval-tmp claude plugin eval . --case complete-issue --runs 3 --ablation with-without \
  --model claude-opus-5-6 --scaffold --allow-tools Bash Write Edit --max-cost-usd 3 \
  --no-publish --trust-plugin
```

- `TMPDIR` has to be outside `/tmp`, because the sandbox doesn't let the skill create a worktree there.
- Leave room in `--max-cost-usd`. Once a run crosses the limit, its judged checks are skipped and count as failed.
- `--scaffold` and `--trust-plugin` run this repo's scripts as you, so read them first.
