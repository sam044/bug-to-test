---
type: regex
target: trace
# A Python command uses the trigger before any assertion about it is written.
pattern: '^(?:(?!assert\w*\(parse_duration\(\W*1h30m)[\s\S])*"command":"(?=(?:[^"\\]|\\.)*python)(?:(?!assert)(?:[^"\\]|\\.))*1h30m'
---
