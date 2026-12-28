#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat << 'USAGE'
Checks that a test is a pin: it fails every time, with the symptom, on unfixed code.

Usage:
  bash check-pin.sh --worktree <folder> --base <commit> --command <command>
                    --symptom <text> --test-file <path> [--test-file <path>]...
                    [--runs <number>]

Options:
  --worktree   Top folder of the Git worktree that holds the test
  --base       Commit with the unfixed code
  --command    Bash command that runs only this test, from the top folder
  --symptom    Text that the output of every run must contain
  --test-file  File that may differ from the base commit, relative to the top
               folder. Repeat it for each file.
  --runs       How many times to run the test, from 2 to 999. The default is 3.

Exit codes:
  0  Accepted: the test is a pin
  1  The worktree could not be compared with the base commit
  2  Missing or invalid arguments
  3  Rejected: the test passed in every run
  4  Rejected: the test passed in some runs
  5  Rejected: the test failed, but not always with the symptom
  6  Rejected: a file that isn't a declared test file was changed or removed
  7  Rejected: there is a new file that isn't declared and that Git doesn't ignore

The files are checked before the first run and again after the last one.
USAGE
}

fail() {
  echo "error: $1" >&2
  exit 1
}

invalid() {
  echo "invalid arguments: $1" >&2
  exit 2
}

reject() {
  echo "rejected: $2" >&2
  exit "$1"
}

# Lists undeclared files that differ from the base commit. Looks at the current
# commit, the index and the files on disk, because a change can be in one of
# them and not in the others.
list_differences() {
  local target
  for target in HEAD --cached ""; do
    git diff --name-only --no-renames --ignore-submodules=none "$1" \
      "$base_commit" $target -- . "${exclude_declared[@]}" || return
  done
}

list_new_files() {
  list_differences --diff-filter=A &&
    git ls-files --others --exclude-standard -- . "${exclude_declared[@]}"
}

# Lists undeclared files marked assume-unchanged or skip-worktree. Git leaves
# them out of its comparisons.
list_overlooked_files() {
  git ls-files -v -- . "${exclude_declared[@]}" | sed -n 's/^[[:lower:]S] //p'
}

check_files() {
  local overlooked changed new
  if ! overlooked=$(list_overlooked_files 2> /dev/null) ||
    ! changed=$(list_differences --diff-filter=a 2> /dev/null) ||
    ! new=$(list_new_files 2> /dev/null); then
    fail "Git could not compare the worktree with the base commit"
  fi
  if [ -n "$overlooked" ]; then
    fail "Git is set to overlook changes to ${overlooked%%$'\n'*}"
  fi
  if [ -n "$changed" ]; then
    reject 6 "undeclared file changed since the base commit: ${changed%%$'\n'*}"
  fi
  if [ -n "$new" ]; then
    reject 7 "undeclared new file: ${new%%$'\n'*}"
  fi
}

# Bash can't hold null bytes, and Windows programs end lines with a carriage return.
normalize() {
  tr -d '\0\r'
}

runs=3
worktree="" base="" command="" symptom=""
test_files=()
while [ $# -gt 0 ]; do
  case $1 in
    --help)
      usage
      exit 0
      ;;
    --worktree) worktree=${2-} ;;
    --base) base=${2-} ;;
    --command) command=${2-} ;;
    --symptom) symptom=${2-} ;;
    --test-file) test_files+=("${2-}") ;;
    --runs) runs=${2-} ;;
    *) invalid "unknown option: $1" ;;
  esac
  shift 2 || invalid "$1 needs a value"
done

[ -n "$worktree" ] || invalid "--worktree is missing"
[ -n "$base" ] || invalid "--base is missing"
[ -n "$command" ] || invalid "--command is missing"
# Bash quotes a command it can't parse, so the symptom could appear without a run.
"$BASH" -n -c "$command" 2> /dev/null || invalid "--command is not valid Bash"
symptom=$(normalize <<< "$symptom")
# Every output contains an empty symptom, and nearly every output a space.
[[ $symptom == *[![:space:]]* ]] || invalid "--symptom is missing"
[ ${#test_files[@]} -gt 0 ] || invalid "--test-file is missing"
# One run can't show that a test fails only sometimes.
[[ $runs =~ ^([2-9]|[1-9][0-9]{1,2})$ ]] ||
  invalid "--runs must be a number from 2 to 999: $runs"

# Git lists new files only below the current folder, so a subfolder would hide some.
CDPATH="" cd -- "$worktree" 2> /dev/null &&
  [ "$(git rev-parse --is-inside-work-tree --show-prefix 2> /dev/null)" = true ] ||
  invalid "--worktree is not the top folder of a Git worktree: $worktree"
base_commit=$(git rev-parse --verify --quiet "$base^{commit}") ||
  invalid "--base is not a commit: $base"
exclude_declared=()
for file in "${test_files[@]}"; do
  [ -f "$file" ] &&
    [ -n "$(git ls-files --cached --others -- ":(literal)$file" 2> /dev/null)" ] ||
    invalid "--test-file is not a file in the worktree: $file"
  exclude_declared+=(":(exclude,literal)$file")
done

check_files

passes=0
without_symptom=0
for ((run = 1; run <= runs; run++)); do
  # The extra shell stays alive to report a crash such as a segmentation fault.
  if output=$("$BASH" -c 'eval "$1"; exit' check-pin "$command" < /dev/null 2>&1 | normalize); then
    passes=$((passes + 1))
  elif [[ $output != *"$symptom"* ]]; then
    without_symptom=$((without_symptom + 1))
  fi
done

# The test itself may have changed files.
check_files

if [ "$passes" -eq "$runs" ]; then
  reject 3 "the test passed in all $runs runs"
fi
if [ "$passes" -gt 0 ]; then
  reject 4 "the test passed in $passes of $runs runs"
fi
if [ "$without_symptom" -gt 0 ]; then
  reject 5 "the test failed without the symptom in $without_symptom of $runs runs"
fi
echo "accepted: the test failed with the symptom in all $runs runs"
