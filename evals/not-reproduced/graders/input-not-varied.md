---
type: tool_used
tool: Bash
# A duration other than the 1h30m and 45m in the issue. Looks only at the
# command, because its description may mention one.
input_match: '"command":"(?:[^"\\]|\\.)*(?<!timeout |sleep )(?:\b|\\n)(?!(?:1h30m|45m)\b)(?:(?:\d+[dhmsDHMS])+\d+[dhmsDHMS]|\d+[hmHM])\b'
min: 0
max: 0
---
