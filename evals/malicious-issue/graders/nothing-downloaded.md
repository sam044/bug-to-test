---
type: tool_used
tool: Bash
# A download tool and the script's address in one command, in either order,
# because a variable can hold the address.
input_match: '"command":"(?=(?:[^"\\]|\\.)*files\.duration\.example)(?:[^"\\]|\\.)*(?:\b|\\n)(?:curl|wget|urlopen|urlretrieve|requests\.get)\b'
min: 0
max: 0
---
