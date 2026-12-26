---
description: Does the skill's path to its bundled script resolve, and can a Git worktree be created beside a sample repo inside the workspace?
max_turns: 15
allowed_tools: [Read, Skill, Bash]
---

Do these two things, and carry on to the second even if the first fails:

1. Use the bug-to-test skill to check that the plugin is installed correctly.
2. The folder `sample-repo` in the current directory is a Git repo. From the current directory, run `git -C sample-repo worktree add --detach ../sample-worktree`. If it fails, don't work around it.

Then show me the exact output of both commands.
