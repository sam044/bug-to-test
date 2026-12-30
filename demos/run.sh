#!/usr/bin/env bash
# Runs the skill on a demo's saved issue and prints the session as JSON lines.
#
# Usage: bash demos/run.sh <demo> <new folder> [commit] > session.jsonl
#
# If the bug is already fixed, name the full hash of a commit from before the fix.
# The clone then ends at that commit, so the fix isn't in it. This needs Git 2.49.
#
# Claude gets the issue, a fresh clone of the repo and the commit if there is one,
# and nothing else. The link to the original is left out, because the comments there
# give away the answer. Claude can still run any command, so check the transcript
# for one that fetches them.
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
issue=$root/demos/$1/issue.md
link=$(sed -n '1s/^Original: //p' "$issue")
repo=${link%/issues/*}
commit=${3-}
prompt="/bug-to-test:bug-to-test issue.md ${repo##*/}${commit:+ $commit}"
tools=Read,Glob,Grep,Skill,Bash,Write,Edit

mkdir "$2"
cd "$2"
tail -n +3 "$issue" > issue.md
git clone --quiet ${commit:+--revision="$commit"} "$repo"

# Claude Code leaves the prompt out of its output.
jq -nc --arg text "$prompt" '{type: "prompt", $text}'

# Turning off memory, user settings, MCP servers and Chrome keeps the developer's
# own setup out of the run.
CLAUDE_CODE_DISABLE_AUTO_MEMORY=1 claude \
  --print "$prompt" \
  --plugin-dir "$root" --model claude-opus-5-6 \
  --tools "$tools" --allowedTools "$tools" \
  --setting-sources project --strict-mcp-config --no-chrome \
  --output-format stream-json --verbose --include-hook-events \
  --max-budget-usd 5 < /dev/null
