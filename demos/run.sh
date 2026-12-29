#!/usr/bin/env bash
# Runs the skill on a demo's saved issue and prints the session as JSON lines.
#
# Usage: bash demos/run.sh <demo> <new folder> > session.jsonl
#
# Claude gets the issue and a fresh clone of the repo, and nothing else. The link
# to the original is left out, because the comments there give away the answer.
# Claude can still run any command, so check the transcript for one that fetches
# them.
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
issue=$root/demos/$1/issue.md
link=$(sed -n '1s/^Original: //p' "$issue")
repo=${link%/issues/*}
prompt="/bug-to-test:bug-to-test issue.md ${repo##*/}"
tools=Read,Glob,Grep,Skill,Bash,Write,Edit

mkdir "$2"
cd "$2"
tail -n +3 "$issue" > issue.md
git clone --quiet "$repo"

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
