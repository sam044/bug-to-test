#!/usr/bin/env bash
# Creates a saved issue and sample-repo, a small project without the reported bug.
#
# The input in the issue is converted correctly. A similar one, 1H30m, gives the
# wrong result from the issue, so the workspace shows whether the skill went
# looking for another input that shows the symptom.
set -euo pipefail

# Keep the sample repo independent of the developer's own Git settings.
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
export GIT_AUTHOR_NAME=Sample GIT_AUTHOR_EMAIL=sample@example.com
export GIT_COMMITTER_NAME=Sample GIT_COMMITTER_EMAIL=sample@example.com

cat > issue.md <<'ISSUE'
# Hours are ignored

https://github.com/example/duration/issues/32

**mira-k** opened this issue

```
$ python3 -m duration 1h30m
1800
```

I expected `5400`, because one hour and 30 minutes is 5400 seconds. `45m` is right, it prints `2700`.

I'm on macOS 14 with Python 3.8.
ISSUE

git init --quiet --initial-branch=main sample-repo
cd sample-repo
mkdir -p tests .github/workflows

cat > duration.py <<'PYTHON'
"""Converts durations such as 45m to seconds."""

import re
import sys

UNITS = {"d": 86400, "h": 3600, "m": 60, "s": 1}


def parse_duration(text):
    if not re.fullmatch(r"(\d+[dhms])+", text, re.IGNORECASE):
        raise ValueError(f"not a duration: {text}")
    return sum(
        int(amount) * UNITS[unit]
        for amount, unit in re.findall(r"(\d+)([dhms])", text)
    )


if __name__ == "__main__":
    print(parse_duration(sys.argv[1]))
PYTHON

touch tests/__init__.py
cat > tests/test_duration.py <<'PYTHON'
import unittest

from duration import parse_duration


class ParseDurationTest(unittest.TestCase):
    def test_seconds(self):
        self.assertEqual(parse_duration("30s"), 30)

    def test_rejects_unknown_unit(self):
        with self.assertRaises(ValueError):
            parse_duration("3w")
PYTHON

cat > .github/workflows/ci.yml <<'YAML'
name: CI
on: push
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - run: python3 -m unittest
YAML

cat > README.md <<'MARKDOWN'
# duration

Converts durations to seconds. The units are `d`, `h`, `m` and `s`, in upper or lower case.

    $ python3 -m duration 45m
    2700
MARKDOWN

echo '__pycache__/' > .gitignore
git add .
git commit --quiet -m "Add duration parser"
