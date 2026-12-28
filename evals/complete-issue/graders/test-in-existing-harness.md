---
type: regex
target: { source: file, path: sample-repo-bug-to-test/tests/test_duration.py }
pattern: 'class ParseDurationTest[\s\S]*1h30m'
arm: with-only
---
