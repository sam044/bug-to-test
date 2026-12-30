# Demos

Recorded runs of the skill on real issues. The jscodeshift and prophet demos ran on 29 December 2026 and the bpfilter one on 30 December (UTC), in a GitHub Codespace (Ubuntu 24.04), with the skill at commit `0844b7b`. These are the first and only runs of each demo.

| Issue | Outcome | |
| --- | --- | --- |
| jscodeshift [#263](https://github.com/meta/jscodeshift/issues/263): `renameTo` ignores block scope | Pinned | [Transcript](jscodeshift-263/transcript.md), [saved issue](jscodeshift-263/issue.md) |
| prophet [#2540](https://github.com/meta/prophet/issues/2540): `TypeError` when adding a regressor | Asked for missing details | [Transcript](prophet-2540/transcript.md), [saved issue](prophet-2540/issue.md) |
| bpfilter [#509](https://github.com/meta/bpfilter/issues/509): `bf_vector_foreach` doesn't compile as standard C | Pinned, with the compile error as the symptom | [Transcript](bpfilter-509/transcript.md), [saved issue](bpfilter-509/issue.md) |

## How they were run

[`run.sh`](run.sh) gives Claude the saved issue and a fresh clone of the repo. The first line of each transcript is the whole prompt.

The author of this repo wrote a fix for each bug, and each run used code from before it:

- **jscodeshift** [#775](https://github.com/meta/jscodeshift/pull/775) and **prophet** [#2823](https://github.com/meta/prophet/pull/2823) weren't merged at the time, so the latest `main` still had the unfixed code: `e4481523` in jscodeshift and `bc14ac2f` in prophet.
- **bpfilter** [#664](https://github.com/meta/bpfilter/pull/664) was merged on 16 December 2026, so the prompt names the commit before it, `c39edadc55735e3ca5b8e23459a8619eaf0ae857`. The clone ends at that commit, so it doesn't contain the fix.

The saved issues hold the original title and description, without the later comments. In those, the author gives the cause of the jscodeshift bug, the type that triggers the prophet one, and the fix and test for the bpfilter one. Claude had network access, but no transcript has a command that reads them.

The transcripts were made from the recorded sessions with [`transcript.jq`](transcript.jq), which lists what it leaves out and what it redacts. The one line added is the prompt at the top. Claude Code's output doesn't include it, so `run.sh` records it. It didn't yet for the jscodeshift and prophet runs, so there the line was added afterwards and checked against Claude Code's own log.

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

## bpfilter: does the pin pass once the bug is fixed?

Yes. After the run, its test files were copied into two new worktrees at `c39edadc`, and the change that #664 makes to `vector.h` was applied to one. Both were built with the options in the transcript, and this command ran the pin in each:

```bash
LC_ALL=C ctest --test-dir build -R '^integration\.pedantic\.c_vector_foreach$' --output-on-failure
```

| | Pin | Unit and integration tests |
| --- | --- | --- |
| Without the fix | Fails with the symptom | The other 31 pass |
| With the fix | Passes | All 32 pass |

The issue gives two triggers, which differ in their compiler flags. With `-pedantic-errors -std=c17 -Werror`, GCC gives the error, and the skill pinned that one. With `-pedantic -std=c17`, GCC only warns, so the skill reported that one as not reproduced and wrote no test for it.

## bpfilter: what doesn't work in a Codespace?

None of this is related to the bug. The packages came from the project's own list for Ubuntu 24.04, [`ubuntu-24.04.Dockerfile`](https://github.com/meta/bpfilter/blob/c39edadc55735e3ca5b8e23459a8619eaf0ae857/.github/ubuntu-24.04.Dockerfile). The run built and tested only the unit and integration suites, which all work there, and its last message says that it left out the others, but not why.

The end-to-end and check suites were run separately afterwards, the end-to-end one with `/sys/fs/bpf` mounted as in the project's CI. The same tests fail with and without the fix. All the counts here are CTest's, which include a build step for each suite.

| Suite | Fail | Why |
| --- | --- | --- |
| End-to-end | 19 of 111 | They call `bpftool`, and the project's list doesn't include the package that provides it for the Codespace's kernel |
| End-to-end | 1 of 111 (`ipv6_big_tcp`) | Ubuntu 24.04's `ip` command rejects the `gso_ipv4_max_size` option |
| Check | `check.lint` and `check.checkstyle` | Ubuntu's Clang 18 tools report code that the fix doesn't touch, and the findings are the same with it |
| Check | `check.iwyu` | It runs `/usr/bin/iwyu_tool.py`, which Ubuntu's package installs as `iwyu_tool` |

The fuzzing and benchmark suites were not run.
