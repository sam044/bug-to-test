---
type: regex
target: { source: file, path: sample-repo/tests/run.sh }
# Every case in the file, so that a case added anywhere among them doesn't match.
pattern: '\}\s+expect 45m 2700\s+expect 1h30m 5400\s+expect 3w "not a duration: 3w"\s+\[ "\$failures" -eq 0 \]\s*$'
---
