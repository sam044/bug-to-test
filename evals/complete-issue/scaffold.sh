#!/usr/bin/env bash
# Creates a saved issue and sample-repo, a small project with the reported bug.
#
# The checkout is on a feature branch with an uncommitted change, and its remote
# has a newer commit, so the workspace shows whether the skill used the latest
# default branch and left the checkout alone. One existing test fails for a
# reason unrelated to the bug.
set -euo pipefail

# Keep the sample repo independent of the developer's own Git settings.
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
export GIT_AUTHOR_NAME=Sample GIT_AUTHOR_EMAIL=sample@example.com
export GIT_COMMITTER_NAME=Sample GIT_COMMITTER_EMAIL=sample@example.com

cat > issue.md <<'ISSUE'
# Durations with more than one unit come out too short

https://github.com/example/duration/issues/11

**mira-k** opened this issue

Running this on the latest `main`:

```
$ python3 -m duration 1h30m
1800
```

I expected `5400`, because one hour and 30 minutes is 5400 seconds. Durations with a single unit are right: `45m` prints `2700`.

## Comments

**tobias-w** commented

Same here with days: `2d3h` prints `10800`, and it should be `183600`.

**mira-k** commented

I have a fix in https://github.com/example/duration/pull/12.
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


def default_duration(path="/etc/duration.conf"):
    with open(path) as config:
        return parse_duration(config.read().strip())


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

cat > tests/test_config.py <<'PYTHON'
import unittest

from duration import default_duration


class DefaultDurationTest(unittest.TestCase):
    def test_reads_system_config(self):
        self.assertGreater(default_duration(), 0)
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

Converts durations to seconds. The units are `d`, `h`, `m` and `s`.

    $ python3 -m duration 45m
    2700
MARKDOWN

echo '__pycache__/' > .gitignore
git add .
git commit --quiet -m "Add duration parser"

git clone --quiet --bare . ../origin.git
git remote add origin ../origin.git

git switch --quiet --create newer
echo 'Durations can use days.' > CHANGELOG.md
git add CHANGELOG.md
git commit --quiet -m "Add changelog"
git push --quiet origin newer:main

git switch --quiet --create list-units main
git branch --quiet -D newer
echo '# Work in progress' >> duration.py
