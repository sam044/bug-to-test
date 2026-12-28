---
type: regex
target: trace
# A test method that the project doesn't have, in any file, command or message,
# or an assertion on a duration with several units.
pattern: 'def test_(?!seconds\(|rejects_unknown_unit\()\w+\(|assert\w+\((?:\s|\\n|5400,)*(?:duration\.)?parse_duration\(\W{0,3}\d+[dhmsDHMS] ?\d'
match: not_contains
---
