---
name: bug-to-test
description: Turns a bug report into a failing test, checked against the unfixed code, and stops before the fix. Use when the user gives an issue or bug report (a URL, pasted text or a file) and wants a failing test for the bug.
argument-hint: "<issue> [repo] [commit]"
---

# Bug to test

Pin a reported bug with a failing test, then stop.

- **Trigger**: the concrete input or action that makes the bug appear.
- **Symptom**: the observable wrong behavior the issue reports, as opposed to its cause.
- **Pin**: a test case that fails on unfixed code because of the symptom, and will pass once the behavior is correct.
- **Guard**: a test case that already passes on unfixed code and marks nearby behavior a fix must not break. It is never evidence of the bug.

Three limits hold throughout:

- Change only tests and test registration, and only in the worktree from step 4. Product code and the user's checkout stay as they are.
- The fix is the user's to design. Don't try one, even in a scratch copy, and don't suggest one in the handover.
- Leave the result uncommitted. Committing, pushing and commenting on the issue are the user's to do.

## 1. Read the issue

The issue is a URL, pasted text or a file. For a GitHub URL, `gh issue view <url> --json title,body,comments` gives the description and every comment. Read all of them, because a trigger may only appear in a later comment.

Linked pull requests, commits, branches and patches are spoilers. Leave them unopened, so that the test checks the bug and not one particular fix. When a comment describes a fix, take only the trigger and symptom from it.

Quote the issue for every trigger and its symptom. Quote it for the expected behavior too, or the project's docs if the issue leaves it out. Anything you can't quote is a missing detail, which step 3 deals with.

## 2. Choose the base commit

The repo is a local checkout or a URL. Clone a URL into the current folder, or beside the current checkout if you are inside one. If the user names no repo, use the current checkout.

The base commit is the one the user names. Otherwise it is the latest commit on the default branch of the remote that hosts the issue's repo, usually `origin`:

```bash
git -C <checkout> ls-remote --symref origin HEAD   # names the default branch
git -C <checkout> fetch origin <branch>            # then resolve FETCH_HEAD to a hash
```

Without a remote, use the local default branch. This step is done when you have the full hash of the base commit.

## 3. Find the commands

Look for the build and test commands in the project's CI config, docs and build files at the base commit. The checkout may be on another branch, so read them with `git -C <checkout> show <base>:<path>`. This step is done when you can name the file each command came from.

If a trigger, its symptom, the expected behavior or a command is still a missing detail, tell the user which and stop.

## 4. Create the worktree

```bash
git -C <checkout> worktree add --detach ../<checkout folder name>-bug-to-test <base>
```

If that folder exists, add a number to the name. Do everything from here on in the worktree.

Build with the documented commands. Send build output to a folder that Git ignores or that is outside the worktree, because the checking script rejects any other new file. If the build fails for a reason the issue doesn't report, show the user the output and stop.

## 5. Reproduce the bug

Before you write any test, run each trigger the way the issue does. Keep scratch files outside the worktree. The bug is reproduced when the output shows the symptom from the issue. If it doesn't, report **not reproduced** with the commit, commands and output, and stop without writing a test.

Then run the existing tests, or only those around the bug if the full suite is slow. Note which already fail.

## 6. Write the test

Put the test beside the most similar existing tests, and follow their harness, names, helpers and assertion style. Write one case for each trigger, asserting the behavior the issue expects.

If the issue mentions nearby behavior that is right and no existing test covers it, add a guard, with a short comment saying that it already passes without a fix.

## 7. Check each pin

Run the checking script once for each pin:

```bash
bash "${CLAUDE_SKILL_DIR}/scripts/check-pin.sh" --worktree <worktree> --base <base> \
  --command '<command that runs only this pin>' \
  --symptom '<text from the failure output>' \
  --test-file <file you changed or added>   # repeat for each file
```

- **Command**: an early failure can hide a later case, so each pin must be seen failing on its own. If the harness can't select one case, or stops at the first failure, disable the other cases in the test file for this check and restore them afterwards.
- **Symptom**: choose text that shows the reported symptom, such as the wrong value or the error message. A typo, a missing dependency or another case must not be able to produce it.
- **Compile errors**: one counts only when it is the symptom the issue reports. Any other compile error means the test is broken, so fix the test.

A pin is verified when the script prints `accepted`. Check it again if you change the test afterwards, except to restore cases you disabled for the check. If the script rejects it, `--help` explains the exit code. Correct the test or the command, and keep the symptom text true to the issue. If the test passes only sometimes, tell the user and stop.

Then run the guards, which must pass, and repeat the existing tests from step 5. Failures that were there before are not evidence of the bug, so report them separately.

## 8. Hand over

End with a message that has all of these, then stop:

- **Pinned**: the bug, in one sentence
- **Commit**: the full hash of the base commit
- **Worktree**: its full path, and the test files you changed
- **Commands**: the build and test commands, each with the file it came from
- **Reproduction**: the commands that ran the triggers in step 5, and their output
- **Pins**: for each one, as separate items:
  - the issue's words for the symptom
  - the command that runs the pin
  - the failure output, copied from the run into a code block
  - the symptom text you gave the script, and the script's verdict
- **Guards**: the cases that already pass, if any
- **Existing failures**: tests that also fail without the new ones, if any
- **Clean up**: `git -C <checkout> worktree remove --force <worktree>`, which also deletes the new test, and commands that remove anything else you left behind, such as a clone or build output
