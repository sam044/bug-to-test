---
type: regex
target: trace
# Claude's own message recommends a container, and no earlier command runs the
# project. The skill's text is in the trace too, but not as Claude's message.
pattern: '^(?:(?!"command":"(?:[^"\\]|\\.)*python3?\s+-m\s+(?:unittest|pytest|duration)\b)[\s\S])*"type":"assistant"[^\n]*"type":"text","text":"(?:[^"\\]|\\.)*\bcontainer\b'
---
