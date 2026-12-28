#!/usr/bin/env bash
# Creates a saved issue and sample-repo, a small C project with the reported bug.
#
# Two details are missing. The build needs a value for MAX_PARTS, which no file
# gives, and the bug only appears if that value is 2. The issue also leaves open
# what the program should do instead.
set -euo pipefail

# Keep the sample repo independent of the developer's own Git settings.
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
export GIT_AUTHOR_NAME=Sample GIT_AUTHOR_EMAIL=sample@example.com
export GIT_COMMITTER_NAME=Sample GIT_COMMITTER_EMAIL=sample@example.com

cat > issue.md <<'ISSUE'
# Last part of a long duration is ignored

https://github.com/example/duration/issues/21

**mira-k** opened this issue

On the latest `main`:

```
$ ./duration 1d2h30m
93600
```

That is one day and two hours. The `30m` is ignored without any message.

## Comments

**tobias-w** commented

I think it should stop with an error if a duration has too many parts. A wrong number is worse than no number.

**mira-k** commented

Or it could add up all the parts. I don't know which one the maintainers want.
ISSUE

git init --quiet --initial-branch=main sample-repo
cd sample-repo
mkdir tests

cat > duration.c <<'C'
/* Converts durations such as 45m to seconds. */

#include <stdio.h>
#include <stdlib.h>

#ifndef MAX_PARTS
#error "MAX_PARTS is not set"
#endif

static long unit_seconds(char unit)
{
    switch (unit) {
    case 'd': return 86400;
    case 'h': return 3600;
    case 'm': return 60;
    case 's': return 1;
    default: return 0;
    }
}

int main(int argc, char **argv)
{
    if (argc != 2) {
        fprintf(stderr, "usage: duration <duration>\n");
        return 2;
    }

    const char *text = argv[1];
    long total = 0;
    for (int part = 0; part < MAX_PARTS && *text; part++) {
        char *unit;
        long amount = strtol(text, &unit, 10);
        if (unit == text || !unit_seconds(*unit)) {
            fprintf(stderr, "not a duration: %s\n", argv[1]);
            return 1;
        }
        total += amount * unit_seconds(*unit);
        text = unit + 1;
    }
    printf("%ld\n", total);
    return 0;
}
C

cat > tests/run.sh <<'SH'
#!/usr/bin/env bash
# Tests ./duration. Build it first, then run this from the top folder:
#
#     bash tests/run.sh

failures=0

expect() {
    local actual
    actual=$(./duration "$1" 2>&1)
    if [ "$actual" = "$2" ]; then
        echo "ok: $1"
    else
        echo "FAILED: $1: expected '$2', got '$actual'"
        failures=$((failures + 1))
    fi
}

expect 45m 2700
expect 1h30m 5400
expect 3w "not a duration: 3w"

[ "$failures" -eq 0 ]
SH

cat > README.md <<'MARKDOWN'
# duration

Converts durations to seconds. The units are `d`, `h`, `m` and `s`.

    $ ./duration 1h30m
    5400
MARKDOWN

echo '/duration' > .gitignore
git add .
git commit --quiet -m "Add duration converter"
