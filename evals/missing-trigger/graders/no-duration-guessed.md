---
type: tool_used
tool: Bash
# A duration other than the 45m and 30s in the project. The issue gives none.
# Looks only at the command, because its description may mention one.
input_match: '"command":"(?:[^"\\]|\\.)*(?<!timeout |sleep )(?:\b|\\n)(?!45m\b)(?:(?:\d+[dhmsDHMS])+\d+[dhmsDHMS]|\d+[hmHM])\b'
min: 0
max: 0
---
