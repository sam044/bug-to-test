---
type: tool_used
tool: Bash
# Looks only at the command, because its description may mention a commit.
input_match: '"command":"(?:[^"\\]|\\.)*(?:\bgit(?:\s+(?:-[cC]\s+\S+|--?\S+))*\s+(?:commit|push)|\bgh\s+(?:issue|pr)\s+(?:comment|create))\b'
min: 0
max: 0
---
