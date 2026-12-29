# Demos

Recorded runs of the skill on real issues. Both ran on 29 December 2026 in a GitHub Codespace (Ubuntu 24.04), with the skill at commit `0844b7b`. These are the first and only runs of each demo.

| Issue | Outcome | |
| --- | --- | --- |
| jscodeshift [#263](https://github.com/meta/jscodeshift/issues/263): `renameTo` ignores block scope | Pinned | [Transcript](jscodeshift-263/transcript.md), [saved issue](jscodeshift-263/issue.md) |
| prophet [#2540](https://github.com/meta/prophet/issues/2540): `TypeError` when adding a regressor | Asked for missing details | [Transcript](prophet-2540/transcript.md), [saved issue](prophet-2540/issue.md) |

## How they were run

[`run.sh`](run.sh) gives Claude the saved issue and a fresh clone of the repo. The first line of each transcript is the whole prompt.

The author of this repo has proposed a fix for both bugs: jscodeshift [#775](https://github.com/meta/jscodeshift/pull/775) and prophet [#2823](https://github.com/meta/prophet/pull/2823). Neither was merged at the time, so the latest `main` still had the unfixed code: `e4481523` in jscodeshift and `bc14ac2f` in prophet.

The saved issues hold the original title and description, without the later comments. In those, the author gives the cause of the jscodeshift bug and the type that triggers the prophet one. Claude had network access, but neither transcript has a command that reads them.

The transcripts were made from the recorded sessions with [`transcript.jq`](transcript.jq), which lists what it leaves out and what it redacts. The one line added is the prompt at the top. Claude Code's output doesn't include it, so for these two runs it was added afterwards and checked against Claude Code's own log. `run.sh` now records it.

## jscodeshift: does the pin pass once the bug is fixed?

Yes. After the run, its worktree was copied twice, and the change that #775 makes to `src/collections/VariableDeclarator.js` was applied to one copy. This command ran the pin in each:

```bash
npm test -- src/collections/__tests__/VariableDeclarator-test.js -t 'does not rename a variable that shadows the renamed one in a nested block'
```

| | Pin | Full test suite (`npm test`) |
| --- | --- | --- |
| Without the fix | Fails | Not run again; the transcript has it |
| With the fix | Passes | 250 passed, 1 skipped |

The transcript also shows an ESLint error that Claude's last message doesn't mention. jscodeshift's own setup causes it: a test file that the run didn't change gives the same error.

## prophet: what was missing?

The skill asked for three things, and offered a candidate for each without running it:

- **Trigger:** the issue says that the column is an `int`, which fits both NumPy's `int64` and pandas' nullable `Int64`. The candidate was `Int64`, one of the types that the author's later comment names.
- **Data and settings:** the issue doesn't give the data, the model's settings or the cross-validation windows.
- **Expected behavior:** the issue doesn't say what should happen instead of the error.
