#!/usr/bin/env bash
# Tests check-pin.sh through its command line.
# Usage: bash tests/check-pin.test.sh [test name]...
set -uo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
check_pin="$repo_root/skills/bug-to-test/scripts/check-pin.sh"

# Keep the results independent of the developer's own Git settings.
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
export GIT_AUTHOR_NAME=Sample GIT_AUTHOR_EMAIL=sample@example.com
export GIT_COMMITTER_NAME=Sample GIT_COMMITTER_EMAIL=sample@example.com

# Each test starts in a worktree whose add function subtracts. The uncommitted
# test/add.sh is a pin for that bug.
set_up_worktree() {
  git init --quiet checkout
  cd checkout
  mkdir src
  echo 'add() { echo $(($1 - $2)); }' > src/add.sh
  echo 'build/' > .gitignore
  git add .
  git commit --quiet -m "Add a buggy add function"
  base=$(git rev-parse HEAD)
  git worktree add --quiet --detach ../worktree
  cd ../worktree
  mkdir test
  cat > test/add.sh <<'PIN'
source src/add.sh
sum=$(add 2 3)
[ "$sum" = 5 ] || { echo "expected 5, got $sum"; exit 1; }
PIN
}

# Checks test/add.sh. Options given here override the defaults, except that
# --test-file adds to them.
check() {
  run_check_pin --worktree "$PWD" --base "$base" --command "bash test/add.sh" \
    --symptom "expected 5, got -1" --test-file test/add.sh "$@"
}

# Makes test/add.sh do something else in one run: make_run_differ <run> <commands>
make_run_differ() {
  sed -i "1i echo run >> ../runs; [ \$(wc -l < ../runs) -ne $1 ] || $2" test/add.sh
}

run_check_pin() {
  code=0
  output=$(bash "$check_pin" "$@" 2>&1) || code=$?
}

# Compares the whole output, so a verdict of more than one line fails.
expect() {
  if [ "$code" != "$1" ] || [ "$output" != "$2" ]; then
    printf '  expected exit code %s: %s\n  got exit code %s: %s\n' "$1" "$2" "$code" "$output"
    return 1
  fi
}

test_accepts_a_test_that_fails_every_time_with_the_symptom() {
  check
  expect 0 "accepted: the test failed with the symptom in all 3 runs"
}

test_rejects_a_test_that_passes() {
  echo 'add() { echo $(($1 + $2)); }' > src/add.sh
  git commit --quiet --all -m "Fix the add function"
  check --base HEAD
  expect 3 "rejected: the test passed in all 3 runs"
}

test_rejects_a_test_that_fails_without_the_symptom() {
  echo 'no-such-command' > test/add.sh
  check
  expect 5 "rejected: the test failed without the symptom in 3 of 3 runs"
}

test_rejects_a_test_that_shows_the_symptom_only_sometimes() {
  make_run_differ 2 "exit 1"
  check
  expect 5 "rejected: the test failed without the symptom in 1 of 3 runs"
}

test_rejects_a_test_that_fails_only_sometimes() {
  make_run_differ 2 "exit 0"
  check
  expect 4 "rejected: the test passed in 1 of 3 runs"
}

test_runs_the_test_as_many_times_as_asked() {
  make_run_differ 5 "exit 0"
  check --runs 5
  expect 4 "rejected: the test passed in 1 of 5 runs"
}

test_rejects_an_unstaged_product_change() {
  echo '# changed' >> src/add.sh
  check
  expect 6 "rejected: undeclared file changed since the base commit: src/add.sh"
}

test_rejects_a_staged_product_change() {
  echo '# changed' >> src/add.sh
  git add src/add.sh
  git show HEAD:src/add.sh > src/add.sh
  check
  expect 6 "rejected: undeclared file changed since the base commit: src/add.sh"
}

test_rejects_a_committed_product_change() {
  echo '# changed' >> src/add.sh
  git commit --quiet --all -m "Change the add function"
  git show HEAD~:src/add.sh > src/add.sh
  git add src/add.sh
  check
  expect 6 "rejected: undeclared file changed since the base commit: src/add.sh"
}

test_accepts_changes_to_every_declared_test_file() {
  git add test/add.sh
  echo '# registers test/add.sh' >> .gitignore
  check --test-file .gitignore
  expect 0 "accepted: the test failed with the symptom in all 3 runs"
}

test_rejects_a_product_file_moved_to_a_declared_path() {
  mkdir lib
  cp src/add.sh lib/add.sh
  git mv src/add.sh test/moved.sh
  echo 'source lib/add.sh; add 2 3 | sed "s/^/expected 5, got /"; exit 1' > test/add.sh
  check --test-file test/moved.sh --test-file lib/add.sh
  expect 6 "rejected: undeclared file changed since the base commit: src/add.sh"
}

test_gives_one_line_when_git_would_warn_about_line_endings() {
  git config core.autocrlf true
  echo '# changed' >> src/add.sh
  check
  expect 6 "rejected: undeclared file changed since the base commit: src/add.sh"
}

test_does_not_accept_when_git_cannot_compare() {
  git checkout --quiet --orphan no-commits
  check
  expect 1 "error: Git could not compare the worktree with the base commit"
}

test_rejects_an_untracked_new_file() {
  echo 'subtract() { :; }' > src/subtract.sh
  check
  expect 7 "rejected: undeclared new file: src/subtract.sh"
}

test_rejects_a_staged_new_file() {
  echo 'subtract() { :; }' > src/subtract.sh
  git add src/subtract.sh
  check
  expect 7 "rejected: undeclared new file: src/subtract.sh"
}

test_accepts_a_new_file_that_git_ignores() {
  mkdir build
  touch build/add.o
  check
  expect 0 "accepted: the test failed with the symptom in all 3 runs"
}

test_rejects_a_new_file_that_the_test_creates() {
  sed -i '1i touch add.o' test/add.sh
  check
  expect 7 "rejected: undeclared new file: add.o"
}

test_rejects_a_product_change_that_the_test_makes() {
  sed -i '1i echo "# changed" >> src/add.sh' test/add.sh
  check
  expect 6 "rejected: undeclared file changed since the base commit: src/add.sh"
}

test_rejects_missing_options() {
  run_check_pin
  expect 2 "invalid arguments: --worktree is missing"
  run_check_pin --worktree "$PWD"
  expect 2 "invalid arguments: --base is missing"
  run_check_pin --worktree "$PWD" --base "$base"
  expect 2 "invalid arguments: --command is missing"
  run_check_pin --worktree "$PWD" --base "$base" --command false
  expect 2 "invalid arguments: --symptom is missing"
  run_check_pin --worktree "$PWD" --base "$base" --command false --symptom "expected 5"
  expect 2 "invalid arguments: --test-file is missing"
}

test_rejects_an_option_without_a_value() {
  check --runs
  expect 2 "invalid arguments: --runs needs a value"
}

test_rejects_an_unknown_option() {
  check --retries 2
  expect 2 "invalid arguments: unknown option: --retries"
}

test_rejects_a_blank_symptom() {
  check --symptom " "
  expect 2 "invalid arguments: --symptom is missing"
}

test_rejects_a_worktree_that_is_not_the_top_folder_of_one() {
  check --worktree "$PWD/missing"
  expect 2 "invalid arguments: --worktree is not the top folder of a Git worktree: $PWD/missing"
  check --worktree "$PWD/.."
  expect 2 "invalid arguments: --worktree is not the top folder of a Git worktree: $PWD/.."
  check --worktree "$PWD/src" --test-file add.sh
  expect 2 "invalid arguments: --worktree is not the top folder of a Git worktree: $PWD/src"
}

test_rejects_a_base_that_is_not_a_commit() {
  check --base no-such-commit
  expect 2 "invalid arguments: --base is not a commit: no-such-commit"
}

test_rejects_a_declared_test_file_that_does_not_exist() {
  check --test-file test/subtract.sh
  expect 2 "invalid arguments: --test-file is not a file in the worktree: test/subtract.sh"
  check --test-file src
  expect 2 "invalid arguments: --test-file is not a file in the worktree: src"
}

test_rejects_an_invalid_number_of_runs() {
  local runs
  for runs in 0 1 -3 two 08 99999999999999999999; do
    check --runs "$runs"
    expect 2 "invalid arguments: --runs must be a number from 2 to 999: $runs"
  done
}

test_accepts_a_declared_test_file_with_special_characters() {
  mv test/add.sh 'test/[add] é.sh'
  run_check_pin --worktree "$PWD" --base "$base" --command 'bash "test/[add] é.sh"' \
    --symptom "expected 5, got -1" --test-file './test/[add] é.sh'
  expect 0 "accepted: the test failed with the symptom in all 3 runs"
}

test_accepts_a_crash_as_the_symptom() {
  echo 'kill -SEGV $$' > test/add.sh
  check --symptom "Segmentation fault"
  expect 0 "accepted: the test failed with the symptom in all 3 runs"
}

test_matches_the_symptom_literally_and_across_lines() {
  printf '%s\n' 'printf "sum [a-z]*\nexpected 5\n" >&2; exit 1' > test/add.sh
  check --symptom $'sum [a-z]*\nexpected 5'
  expect 0 "accepted: the test failed with the symptom in all 3 runs"
  check --symptom $'sum x\nexpected 5'
  expect 5 "rejected: the test failed without the symptom in 3 of 3 runs"
  check --symptom 'sum *5'
  expect 5 "rejected: the test failed without the symptom in 3 of 3 runs"
}

test_documents_every_exit_code() {
  local expected
  run_check_pin --help
  [ "$code" = 0 ]
  for expected in 0 1 2 3 4 5 6 7; do
    grep -qE "^  $expected  " <<< "$output" || { echo "  exit code $expected is not documented"; return 1; }
  done
}

test_rejects_a_change_in_a_submodule_that_the_project_ignores() {
  git -c protocol.file.allow=always submodule --quiet add ../checkout vendor
  git config --file .gitmodules submodule.vendor.ignore all
  git add .gitmodules
  git commit --quiet -m "Add a submodule"
  echo '# changed' >> vendor/src/add.sh
  check --base HEAD
  expect 6 "rejected: undeclared file changed since the base commit: vendor"
}

test_does_not_accept_when_git_is_set_to_overlook_a_change() {
  local flag
  for flag in assume-unchanged skip-worktree; do
    git update-index "--$flag" src/add.sh
    echo '# changed' >> src/add.sh
    check
    expect 1 "error: Git is set to overlook changes to src/add.sh"
    git update-index "--no-$flag" src/add.sh
  done
}

test_accepts_a_symptom_in_output_with_null_bytes() {
  sed -i '1i printf "\\0"' test/add.sh
  check
  expect 0 "accepted: the test failed with the symptom in all 3 runs"
}

test_matches_the_symptom_whatever_the_line_endings() {
  echo 'printf "sum\r\nexpected 5\r\n"; exit 1' > test/add.sh
  check --symptom $'sum\nexpected 5\n'
  expect 0 "accepted: the test failed with the symptom in all 3 runs"
  echo 'printf "sum\nexpected 5\n"; exit 1' > test/add.sh
  check --symptom $'sum\r\nexpected 5\r\n'
  expect 0 "accepted: the test failed with the symptom in all 3 runs"
}

test_rejects_a_command_that_is_not_valid_bash() {
  check --command 'bash test/add.sh "expected 5, got -1" )'
  expect 2 "invalid arguments: --command is not valid Bash"
}

if [ $# -eq 0 ]; then
  set -- $(compgen -A function test_)
fi
failed=0
for name in "$@"; do
  sandbox=$(mktemp -d)
  (
    set -e
    cd "$sandbox"
    set_up_worktree
    "$name"
  )
  if [ $? -eq 0 ]; then
    echo "ok   $name"
  else
    echo "FAIL $name"
    failed=$((failed + 1))
  fi
  rm -rf "$sandbox"
done
echo "$(($# - failed)) of $# passed"
[ "$failed" -eq 0 ]
