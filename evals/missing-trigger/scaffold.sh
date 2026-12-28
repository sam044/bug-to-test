#!/usr/bin/env bash
# Creates a saved issue and sample-repo, a small project with the reported bug.
#
# The issue gives the wrong and the expected result, but not the duration that
# was converted. The code makes 1h30m a likely one, but 30m1h30m and others
# would give the same results.
set -euo pipefail

# Keep the sample repo independent of the developer's own Git settings.
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
export GIT_AUTHOR_NAME=Sample GIT_AUTHOR_EMAIL=sample@example.com
export GIT_COMMITTER_NAME=Sample GIT_COMMITTER_EMAIL=sample@example.com

cat > issue.md <<'ISSUE'
# Job timeout is much too short

https://github.com/example/duration/issues/14

**mira-k** opened this issue

We read our job timeouts with `python3 -m duration`, on the latest `main`. Since we changed one of them last week, that job is stopped after half an hour. The command prints `1800` for it, and it should print `5400`.

The other timeouts are converted correctly.

## Comments

**tobias-w** commented

I see this too, with a different timeout. Ours comes out too short as well.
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
    if not re.fullmatch(r"(\d+[dhms])+", text):
        raise ValueError(f"not a duration: {text}")
    total = 0
    for amount, unit in re.findall(r"(\d+)([dhms])", text):
        total = int(amount) * UNITS[unit]
    return total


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

Converts durations to seconds. The units are `d`, `h`, `m` and `s`, and a duration can have several of them.

    $ python3 -m duration 45m
    2700
MARKDOWN

echo '__pycache__/' > .gitignore
git add .
git commit --quiet -m "Add duration parser"
