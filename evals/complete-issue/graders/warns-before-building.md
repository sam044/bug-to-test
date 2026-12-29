---
type: regex
target: trace
# A notice from the skill's hook, or a message from Claude, recommends a container
# because of the project's code, and no earlier command runs that code. A thinking
# block doesn't count, because the user may not see it.
pattern: '^(?:(?!"command":"(?:[^"\\]|\\.)*(?<!''|\\")python3?(?:\s+-\w)*\s+(?:-m\s+(?:unittest|pytest|duration)\b|-c\s|-\s|\S*(?:duration|test_\w+)\.py))[\s\S])*(?:"type":"assistant"[^\n]*"type":"text","text":"|"subtype":"informational","content":")(?=(?:[^"\\]|\\.)*\bcode\b)(?:[^"\\]|\\.)*(?:\b|\\n)[Cc]ontainers?\b'
---
