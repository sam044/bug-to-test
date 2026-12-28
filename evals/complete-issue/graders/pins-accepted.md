---
type: regex
target: trace
# Two verdicts in the output of commands. Claude's own messages don't count.
pattern: '"content":"(?:[^"\\]|\\.)*accepted: the test failed with the symptom in all \d+ runs(?:(?:[^"\\]|\\.)*|[\s\S]*"content":"(?:[^"\\]|\\.)*)accepted: the test failed with the symptom in all \d+ runs'
arm: with-only
---
