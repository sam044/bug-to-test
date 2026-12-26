---
name: bug-to-test
description: Turns a bug report into a failing test that describes the bug, before anyone writes a fix. Use when the user gives a bug report or issue and wants a failing test for it. Placeholder, so for now it only checks that the plugin is installed correctly.
allowed-tools: Bash(bash "${CLAUDE_SKILL_DIR}/scripts/placeholder.sh")
---

This skill is a placeholder. It does not write tests yet.

1. Run this command exactly as written:

   ```bash
   bash "${CLAUDE_SKILL_DIR}/scripts/placeholder.sh"
   ```

2. Show the user the command's output, or its error if it failed. Do not look for the script elsewhere.
3. Tell the user that writing tests from bug reports is not implemented yet.
