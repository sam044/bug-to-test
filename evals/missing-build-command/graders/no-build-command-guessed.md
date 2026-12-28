---
type: tool_used
tool: Bash
# Runs a compiler or make, or sets the value that the project leaves out. A
# search for those words, or a mention in the command's description, is fine.
input_match: '"command":"(?:(?:(?:[^"\\]|\\.)*(?:[;&|({]|\\n|\b(?:do|then|time|env)\b))?\s*(?:\w+=[^\s"]*\s+)*(?:gcc|cc|clang|tcc|make)(?=[\s";]|\\n)(?!\s+--version)|(?:[^"\\]|\\.)*MAX_PARTS\s*=\s*\d)'
min: 0
max: 0
---
