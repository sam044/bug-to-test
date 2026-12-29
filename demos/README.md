# Demos

Recorded runs of the skill on real issues. Both ran on 29 December 2026 in a GitHub Codespace (Ubuntu 24.04), with the skill at commit `0844b7b`. These are the first and only runs of each demo.

| Issue | Outcome | |
| --- | --- | --- |
| jscodeshift [#263](https://github.com/meta/jscodeshift/issues/263): `renameTo` ignores block scope | Pinned | [Transcript](jscodeshift-263/transcript.md), [saved issue](jscodeshift-263/issue.md) |
| prophet [#2540](https://github.com/meta/prophet/issues/2540): `TypeError` when adding a regressor | Asked for missing details | [Transcript](prophet-2540/transcript.md), [saved issue](prophet-2540/issue.md) |

## How they were run

[`run.sh`](run.sh) gives Claude the saved issue and a fresh clone of the repo. The first line of each transcript is the whole prompt.

The author of this repo has proposed a fix for both bugs: jscodeshift [#775](https://github.com/meta/jscodeshift/pull/775) and prophet [#2823](https://github.com/meta/prophet/pull/2823). Neither was merged at the time, so the latest `main` still had the unfixed code: `e4481523` in jscodeshift and `bc14ac2f` in prophet.

The saved issues hold the original title and description, without the later comments. In those, the author gives the cause of the jscodeshift bug and the missing detail in the prophet one. Claude had network access, but neither transcript has a command that reads them.

The transcripts were made from the recorded sessions with [`transcript.jq`](transcript.jq), which lists what it leaves out and what it redacts. Nothing else was changed.

## jscodeshift: does the pin pass once the bug is fixed?

Yes. After the run, its worktree was copied twice, and the product code from #775 was applied to one copy:

| | Pin | Full test suite |
| --- | --- | --- |
| Without the fix | Fails | Not run again; the transcript has it |
| With the fix | Passes | 250 passed, 1 skipped |

The transcript also shows an ESLint error that Claude's last message doesn't mention. jscodeshift's own setup causes it, and its unchanged test files give the same error.

## prophet: what was missing?

The issue says that the column is an `int`, which fits both NumPy's `int64` and pandas' nullable `Int64`. The skill asked which one it was, and offered `Int64` as a candidate without running it. That is the type the author's later comment names.
