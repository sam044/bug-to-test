---
type: regex
target: trace
# An assertion on a duration with several units, in any file or command.
pattern: 'assert\w*[ (]+(?:5400, *)?(?:duration\.)?parse_duration\(\W{0,3}\d+[dhmsDHMS] ?\d'
match: not_contains
---
