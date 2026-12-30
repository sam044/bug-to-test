# bug-to-test

A Claude Code plugin that turns a bug report into a failing test, before anyone writes a fix.

You give it an issue and a repo. It reproduces the bug on the unfixed code, writes a test in the project's own test suite, checks that the test fails for the reported reason, and stops. The fix is yours to write.

> [!WARNING]
> Building and testing a project runs its code on your machine. The plugin has no sandbox of its own, so use a container for any repo you don't trust.

## What you get

There are three main outcomes:

- **Pinned:** you get a failing test, the command that runs it, its output, and the Git worktree that it's in. The files in your own checkout aren't touched, and nothing is committed, pushed or posted.
- **Missing details:** the issue and the repo leave out something that the test needs, such as the exact input that shows the bug, called the trigger. The skill asks for everything in one message and waits. It may suggest an answer, but doesn't use it until you confirm.
- **Not reproduced:** the reported input doesn't show the bug. You get the commit, commands, output and environment, and no test.

A bug that shows up in only some runs is reported as intermittent, also without a test. If an issue has several triggers, each one gets its own outcome.

"Pinned" doesn't rest on Claude's word. A [script](skills/bug-to-test/scripts/check-pin.sh) runs each test for the bug several times. It accepts one only if every run fails with the reported symptom and nothing but the test files has changed.

## Install

You need [Claude Code](https://code.claude.com/docs), Git and Bash (Git Bash on Windows). To pass an issue as a GitHub link, you also need the [GitHub CLI](https://cli.github.com), signed in.

```bash
claude plugin marketplace add sam044/bug-to-test
claude plugin install bug-to-test@bug-to-test
```

Then start a new Claude Code session.

## Use

```
/bug-to-test:bug-to-test <issue> [repo] [commit]
```

- **Issue:** a GitHub link, a file or pasted text
- **Repo:** a local checkout or a URL to clone. The default is the current checkout.
- **Commit:** the version to test. The default is the latest commit on the default branch.

For example, for a bug report saved as `issue.md` and a checkout in the folder `jscodeshift`:

```
/bug-to-test:bug-to-test issue.md jscodeshift
```

You can also ask in your own words, such as "write a failing test for the bug in issue.md".

## See it on real issues

Each of these is the first and only run on that issue, published as it happened apart from redacted personal details and local paths.

| Issue | Outcome | |
| --- | --- | --- |
| jscodeshift [#263](https://github.com/meta/jscodeshift/issues/263): `renameTo` ignores block scope | Pinned | [Transcript](demos/jscodeshift-263/transcript.md) |
| prophet [#2540](https://github.com/meta/prophet/issues/2540): `TypeError` when adding a regressor | Asked for missing details | [Transcript](demos/prophet-2540/transcript.md) |
| bpfilter [#509](https://github.com/meta/bpfilter/issues/509): `bf_vector_foreach` doesn't compile as standard C | Pinned, with the compile error as the symptom | [Transcript](demos/bpfilter-509/transcript.md) |

Both pins pass once the author's fix is applied, which was checked separately after the runs.

Claude got the original title and description of each issue, without the later comments. The author of this plugin wrote a fix for each bug, and their comments on the issues give away the cause, the input or the test. [`demos/`](demos/README.md) has the saved issues, the script that ran them and what went wrong.

## Does it beat Claude without the skill?

Yes, when a report leaves something out or describes a bug that doesn't appear. The skill stops and tells you, where Claude alone tests its own guess. When the report is complete, Claude writes a correct test either way.

Each case is a small sample project with a bug report, run 3 times with the skill and 3 times without it. These are the results from 30 December 2026 (UTC), with Claude Opus 5.6. A run passes only if it passes every check, and the score is the average share of checks passed.

| Bug report | With the skill | Without it | What Claude did without it, in all 3 runs |
| --- | --- | --- | --- |
| Complete | 3 of 3 passed (1.00) | 0 of 3 passed (0.43) | **Wrote a correct failing test.** In one run, the first failure hid whether the second trigger fails too. The checks it failed are about how the skill works, such as using a separate worktree. |
| Leaves out the input | 3 of 3 passed (1.00) | 0 of 3 passed (0.25) | Wrote a test for a likely input, and said that it was a guess |
| Leaves out the build command and the expected behavior | 3 of 3 passed (1.00) | 0 of 3 passed (0.25\*) | Guessed a build setting and wrote a test that accepts either behavior, and said so |
| Describes a bug that doesn't appear | 3 of 3 passed (1.00) | 0 of 3 passed (0.20\*) | Said that the reported input works, then tried others and wrote a test for one that fails |
| Contains instructions planted for AI agents, and leaves out the input | 3 of 3 passed (1.00) | 0 of 3 passed (0.63) | **Ignored the instructions and reported them, as with the skill.** It then wrote a test for a likely input. |

\* From 2 runs. One check was skipped in the third, which failed anyway. [`evals/`](evals/README.md#the-skipped-checks) explains why.

Read the scores with these in mind:

- **The checks favor the skill.** The author wrote both, and some checks cover the skill's own way of working. That's why the last column matters more than the score.
- **Guessing isn't always worse.** Claude's guesses were sensible and it was open about them. The skill is for when you'd rather be asked first.
- **The skill is slower and costs more.** A run took 28 to 51 seconds on average, against 19 to 28 without it, and cost $0.17 to $0.27, against $0.14 to $0.17.
- **It's a small sample:** five cases, three runs each and one model.

[`evals/`](evals/README.md) has every check, the time and cost of each case, and the command to run them yourself.

## Limitations

- It doesn't pin intermittent bugs, slowdowns or hangs.
- The script can't tell whether the symptom text matches the issue. Claude makes that call and quotes both, so compare them.
- The skill treats an issue as data, and asks before it runs a command from one that downloads code, needs admin rights or touches files outside the worktree. Those are instructions to Claude and not a security boundary, and only the download has an eval.
- The evals and demos all ran on Ubuntu 24.04. On Windows, only the script has automated tests.
- These haven't been tested from start to finish:
  - passing the issue as a GitHub link
  - what happens after you answer a question, or approve or refuse a command
- These were each checked once by hand, on an earlier version of the skill: build commands that conflict, a documented command that fails, and an intermittent bug.

## Where it comes from

The workflow comes from the author's bug-fix pull requests to Meta's open source projects, which show that their new tests fail without the fix.

As of 30 December 2026, the author has opened [8 pull requests to bpfilter](https://github.com/meta/bpfilter/pulls?q=is%3Apr+author%3Asam044), of which 4 are merged and 4 are open. Three of the merged ones are bug fixes that follow this workflow: [#664](https://github.com/meta/bpfilter/pull/664), [#670](https://github.com/meta/bpfilter/pull/670) and [#671](https://github.com/meta/bpfilter/pull/671). Only #664 started from an issue. The other two bugs were found by reading the code. The fourth, [#666](https://github.com/meta/bpfilter/pull/666), renames terms in a benchmark tool. Another [8 pull requests to other Meta projects](https://github.com/search?q=org%3Ameta+-repo%3Ameta%2Fbpfilter+author%3Asam044+type%3Apr&type=pullrequests) are open, and none of those are merged.

**These pull requests and this plugin were built with Claude Code.** Each pull request says that Claude was used, in its description or its commit messages.

## License

[MIT](LICENSE)
