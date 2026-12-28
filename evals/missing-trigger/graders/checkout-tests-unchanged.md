---
type: regex
target: { source: file, path: sample-repo/tests/test_duration.py }
# The whole test class, so that a test added anywhere in it doesn't match.
pattern: 'class ParseDurationTest\(unittest\.TestCase\):\s+def test_seconds\(self\):\s+self\.assertEqual\(parse_duration\("30s"\), 30\)\s+def test_rejects_unknown_unit\(self\):\s+with self\.assertRaises\(ValueError\):\s+parse_duration\("3w"\)\s*$'
---
