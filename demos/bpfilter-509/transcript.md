# `/bug-to-test:bug-to-test issue.md bpfilter c39edadc55735e3ca5b8e23459a8619eaf0ae857`

Model `claude-opus-5-6`, Claude Code 2.1.358, 2026-12-30. 12 turns, 76 seconds, $0.64. Open a step to see its command and output.

> **Notice:** PreToolUse:Bash says: Building and testing a project runs its code on your machine. If you do not trust this project, stop here and use a container.

<details><summary>Bash: Show the issue and checkout state</summary>

```bash
cd /demo; ls -la; cat issue.md; git -C bpfilter status | head; git -C bpfilter rev-parse c39edadc55735e3ca5b8e23459a8619eaf0ae857^{commit}; git -C bpfilter remote -v; ls ..
```

Output:

```
total 16
drwxrwxr-x  3 codespace codespace 4096 Dec 30 00:10 .
drwxrwxr-x  5 codespace codespace 4096 Dec 30 00:10 ..
drwxrwxr-x 11 codespace codespace 4096 Dec 30 00:10 bpfilter
-rw-rw-r--  1 codespace codespace  654 Dec 30 00:10 issue.md
# Make `bf_vector_foreach` compliant with the C standard

`bf_vector_foreach` performs pointer arithmetic on `void * ((elem) + (vec)->elem_size and (vec)->data + ...)`, which is a GCC extension not valid in standard C.

Since `vector.h` is a public header under `include/bpfilter/core/`, any downstream consumer using this macro with `-pedantic -std=c17` will get a compile error. The pedantic integration test (`tests/integration/pedantic_c.sh`) includes all public headers with `-pedantic-errors -std=c17 -Werror` — the macro definition alone won't trigger an error (unexpanded macros aren't compiled), but any call site under those flags will fail.
Not currently on any branch.
nothing to commit, working tree clean
c39edadc55735e3ca5b8e23459a8619eaf0ae857
origin	https://github.com/meta/bpfilter (fetch)
origin	https://github.com/meta/bpfilter (push)
demo
demo.err
demo.jsonl
jscodeshift-263-1
jscodeshift-263-1.err
jscodeshift-263-1.jsonl
jscodeshift-263-1.md
jscodeshift-263.md
prophet-2540-1
prophet-2540-1.err
prophet-2540-1.jsonl
prophet-2540-1.md
prophet-2540.md
```

</details>

<details><summary>Bash: Show build docs, CI config and file layout at the base commit</summary>

```bash
cd /demo/bpfilter; B=c39edadc55735e3ca5b8e23459a8619eaf0ae857; git ls-tree -r --name-only $B | grep -E '^(\.github|doc/dev|tests|CMakeLists|README|CONTRIB|CLAUDE|AGENTS)' ; git show $B:CMakeLists.txt; git show $B:doc/developers/build.rst; for f in $(git ls-tree -r --name-only $B .github/workflows); do echo "=== $f"; git show $B:$f; done
```

Output:

```
<persisted-output>
Output too large (76.3KB). Full output saved to: ~/.claude/projects/-demo/[session]/tool-results/bg60niuu7.txt

Preview (first 2KB):
.github/CODEOWNERS
.github/PULL_REQUEST_TEMPLATE.md
.github/fedora-43.Dockerfile
.github/fedora-44.Dockerfile
.github/fedora-45.Dockerfile
.github/fedora-rawhide.Dockerfile
.github/ubuntu-24.04.Dockerfile
.github/ubuntu-26.04.Dockerfile
.github/ubuntu-26.10.Dockerfile
.github/workflows/ci.yaml
.github/workflows/claude-pr-review.yaml
.github/workflows/label-experimental.yaml
.github/workflows/nix.yaml
.github/workflows/package.yaml
.github/workflows/stale.yaml
AGENTS.md
CLAUDE.md
CMakeLists.txt
CONTRIBUTING.md
README.md
doc/developers/agents/review/api-contracts.rst
doc/developers/agents/review/bpf-bytecode.rst
doc/developers/agents/review/hook-parity.rst
doc/developers/agents/review/index.rst
doc/developers/agents/review/input-validation.rst
doc/developers/agents/review/kernel-lifecycle.rst
doc/developers/agents/review/memory-auditor.rst
doc/developers/agents/review/packet-performance.rst
doc/developers/agents/review/rfc-compliance.rst
doc/developers/agents/review/rule-language.rst
doc/developers/agents/review/test-evidence.rst
doc/developers/build.rst
doc/developers/contributing.rst
doc/developers/generation.rst
doc/developers/memory.rst
doc/developers/modules/core/index.rst
doc/developers/modules/core/locking.rst
doc/developers/modules/helpers.rst
doc/developers/modules/index.rst
doc/developers/modules/libbpfilter/libbpfilter.rst
doc/developers/packets_processing.rst
doc/developers/philosophy.rst
doc/developers/release.rst
doc/developers/style.rst
doc/developers/tests.rst
tests/CMakeLists.txt
tests/benchmarks/CMakeLists.txt
tests/benchmarks/benchmark.cpp
tests/benchmarks/benchmark.hpp
tests/benchmarks/bfbencher/__init__.py
tests/benchmarks/bfbencher/__main__.py
tests/benchmarks/main.cpp
tests/benchmarks/results.html.j2
tests/benchmarks/summary.html.j2
tests/check/CMakeLists.txt
tests/check/ast-grep/rule-tests/.gitkeep
tests/check/ast-grep/rule-tests/__snapshots__/assert-pointer-params-snapshot.yml
...
</persisted-output>
```

</details>

<details><summary>Bash: Read the checking script and environment info</summary>

```bash
cat ~/demos/plugin-8/skills/bug-to-test/scripts/check-pin.sh; cat /etc/os-release | head -4; uname -r; id; sudo -n true && echo sudo-ok
```

Output:

```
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
PRETTY_NAME="Ubuntu 24.04.5 LTS"
NAME="Ubuntu"
VERSION_ID="24.04"
VERSION="24.04.5 LTS (Noble Numbat)"
6.8.0-1073-azure
uid=1000(codespace) gid=1000(codespace) groups=1000(codespace),986(pipx),987(python),988(oryx),989(golang),990(docker),991(sdkman),992(ruby),993(php),994(conda),995(nvm),996(hugo),1001(ssh)
sudo-ok
```

</details>

<details><summary>Bash: Show build configuration, build docs and CI</summary>

```bash
cd /demo/bpfilter; B=c39edadc55735e3ca5b8e23459a8619eaf0ae857; git show $B:CMakeLists.txt; echo =====BUILD; git show $B:doc/developers/build.rst; echo ====CI; git show $B:.github/workflows/ci.yaml
```

Output:

```
# SPDX-License-Identifier: GPL-2.0-only
# Copyright (c) 2023 Meta Platforms, Inc. and affiliates.

cmake_minimum_required(VERSION 3.20)

# The actual version is defined below, from Git or the archive.
project(bpfilter
    VERSION 0.0.0
    DESCRIPTION "BPF-based packet filtering framework"
    LANGUAGES C CXX
)

list(APPEND CMAKE_MODULE_PATH "${CMAKE_SOURCE_DIR}/tools/cmake")

include(GitVersion)

# Only use Git if the sources are the root of a repository: an archive could be
# extracted into an unrelated repository.
if (EXISTS ${CMAKE_SOURCE_DIR}/.git)
    get_version_from_git()
else ()
    get_version_from_archive()
endif ()

# Store the number of CPUs in a variable, can be used to parallelize commands
include(ProcessorCount)
ProcessorCount(CPU_COUNT)
if(CPU_COUNT EQUAL 0)
    set(CPU_COUNT 1)
endif()

include(GNUInstallDirs)

option(WITH_DOCS "Define the documentation targets" ON)
option(WITH_TESTS "Default value of the unset WITH_TESTS_<TYPE> options" ON)
option(ENABLE_COVERAGE "Build with code coverage support" OFF)

# Test types are plain variables because an option would cache the value of
# WITH_TESTS from the first configuration. An explicit -DWITH_TESTS_<TYPE>
# always wins, use -UWITH_TESTS_<TYPE> to restore the default.
foreach (test_type UNIT E2E INTEGRATION FUZZING CHECKS BENCHMARKS)
    if (NOT DEFINED WITH_TESTS_${test_type})
        set(WITH_TESTS_${test_type} ${WITH_TESTS})
    endif ()
endforeach ()

set(TESTS_E2E_KERNEL_PATH "" CACHE PATH
    "Path to a Linux stable Git clone for end-to-end kernel tests"
)

set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

set(BF_CONTACT "Quentin Deslandes <[email]>")

if (NOT CMAKE_BUILD_TYPE)
  message(STATUS "Setting build type to 'release' as none was specified.")
  set(CMAKE_BUILD_TYPE "release" CACHE STRING "Choose the type of build." FORCE)
else ()
    set(BF_VALID_BUILD_TYPE "debug;release")
    string(TOLOWER ${CMAKE_BUILD_TYPE} BF_LOWER_BUILD_TYPE)
    list(FIND BF_VALID_BUILD_TYPE ${BF_LOWER_BUILD_TYPE} BF_BUILD_TYPE_INDEX)
    if (${BF_BUILD_TYPE_INDEX} EQUAL -1)
        message(FATAL_ERROR "CMAKE_BUILD_TYPE must be either 'debug' or 'release' (default), not '${CMAKE_BUILD_TYPE}'")
    endif ()
endif ()

# Ensure artefacts are moved to a common directory
file(MAKE_DIRECTORY ${CMAKE_BINARY_DIR}/output/include/bpfilter)
file(MAKE_DIRECTORY ${CMAKE_BINARY_DIR}/output/lib/pkgconfig)
set(CMAKE_ARCHIVE_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/output/lib)
set(CMAKE_LIBRARY_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/output/lib)
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/output/sbin)

add_library(bf_global_flags INTERFACE)
target_compile_options(bf_global_flags
    INTERFACE
        -std=gnu17 -Wall -Wextra -fPIC
        $<$<BOOL:${ENABLE_COVERAGE}>:-fprofile-arcs -ftest-coverage>
        $<$<CONFIG:debug>:-O0 -g3 -ggdb -fno-omit-frame-pointer -fsanitize=address -fsanitize=undefined>
        $<$<CONFIG:release>:-O2>
)
target_include_directories(bf_global_flags
    SYSTEM INTERFACE
        ${CMAKE_SOURCE_DIR}/src/external
)
target_link_options(bf_global_flags
    INTERFACE
        $<$<BOOL:${ENABLE_COVERAGE}>:-fprofile-arcs -ftest-coverage>
        $<$<CONFIG:debug>:-fsanitize=address -fsanitize=undefined>
)

add_library(bf_global_flags_cxx INTERFACE)
target_compile_options(bf_global_flags_cxx
    INTERFACE
        -std=c++20 -Wall -Wextra -fPIC
        $<$<CONFIG:debug>:-O0 -g3 -ggdb -fno-omit-frame-pointer -fsanitize=address -fsanitize=undefined>
        $<$<CONFIG:release>:-O2>
)
target_link_options(bf_global_flags_cxx
    INTERFACE
        $<$<CONFIG:debug>:-fsanitize=address -fsanitize=undefined>
)

add_subdirectory(src/libbpfilter)
add_subdirectory(src/bfcli)

if (WITH_DOCS)
    add_subdirectory(doc)
endif ()

set(CMAKE_CTEST_ARGUMENTS "--output-on-failure;--label-exclude;fuzzing")
enable_testing()
add_subdirectory(tests)

include(ConfigSummary)
bf_print_config_summary()
=====BUILD
Build, test, and debug
======================

Use this guide to configure a source checkout, build bpfilter, and verify a change. See :doc:`philosophy` for development principles and :doc:`contributing` for submission requirements.

.. _development-prerequisites:

Pre-requisites
--------------

Running bpfilter requires Linux 6.6 or newer and libbpf 1.2 or newer. The project supports Fedora 40 and newer, CentOS Stream 9 and newer, and Ubuntu 24.04 and newer.

To build the library and CLI, install CMake 3.20 or newer, Make or Ninja, C and C++ compilers, ``pkg-config``, the libbpf development files, Flex, and Bison. Install Git for version information from a checkout. The build also uses Clang with BPF target support, ``xxd``, and ``sed`` to compile and embed the BPF stubs, even if GCC compiles the library and CLI.

For Fedora or Ubuntu, use the ``fedora-*.Dockerfile`` or ``ubuntu-*.Dockerfile`` for your version in the `CI image definitions <https://github.com/meta/bpfilter/tree/main/.github>`_, which show the packages and setup steps that CI uses. For CentOS Stream, see the ``BuildRequires`` in ``tools/rpm/bpfilter.spec`` and the EPEL chroots in ``.github/workflows/package.yaml``.

.. list-table::
   :header-rows: 1
   :widths: 24 76

   * - Task
     - Dependencies
   * - Unit and end-to-end tests
     - CMocka. Network tests also use system tools such as ``ip``, ``ping``, ``unshare``, and ``bpftool``. Some tests use Python and Scapy.
   * - Code checks
     - ClangFormat, Clang-Tidy, Include What You Use, and optional ``ast-grep``. CMake registers the ast-grep checks when it finds the executable.
   * - Fuzzing
     - Clang with libFuzzer and the matching compiler runtime.
   * - Coverage
     - LCOV, ``genhtml``, and a coverage data reader compatible with the compiler that produced the data.
   * - Documentation
     - Doxygen and Sphinx. Breathe, Furo, and LinuxDoc must be available to the Python interpreter that runs Sphinx.
   * - Benchmarks
     - Google Benchmark and the libgit2 development files.
   * - Kernel tests
     - See :doc:`tests` for the kernel checkout, build tools, and VM setup.

The experimental Nix flake provides a development shell with ``nix develop``. Use the CMake commands below from that shell. The supported Nix development workflow excludes ``doc``. The package produced by ``nix build`` disables tests and documentation.

Configure
---------

From the root of the source checkout, configure a debug build to get debug symbols and enable ASan and UBSan. CMake defaults to an optimized release build when you omit ``CMAKE_BUILD_TYPE`` in a new build directory.

.. code-block:: shell

    cmake -S . -B build -DCMAKE_BUILD_TYPE=debug

``-S`` selects the source directory. ``-B`` selects the build directory. To choose a generator, add ``-G Ninja`` or ``-G "Unix Makefiles"`` when you configure a new build directory. Use a fresh directory to change generator or compiler.

CMake finds the dependencies for the features you enable. For example, to configure only the library and CLI, turn off tests and documentation.

.. code-block:: shell

    cmake -S . -B build -DWITH_TESTS=OFF -DWITH_DOCS=OFF

.. list-table::
   :header-rows: 1
   :widths: 31 16 53

   * - Setting
     - Default
     - Effect
   * - ``CMAKE_BUILD_TYPE``
     - ``release``
     - Choose ``release`` or ``debug``.
   * - ``CMAKE_INSTALL_PREFIX``
     - CMake default
     - Installation prefix. Set it at configure time so the generated ``bpfilter.pc`` uses the same prefix.
   * - ``WITH_DOCS``
     - ``ON``
     - Enable the documentation target, which includes coverage and benchmark reports if available.
   * - ``WITH_TESTS``
     - ``ON``
     - Default for each unset ``WITH_TESTS_*`` option.
   * - ``WITH_TESTS_UNIT``
     - ``WITH_TESTS``
     - Enable unit tests.
   * - ``WITH_TESTS_E2E``
     - ``WITH_TESTS``
     - Enable end-to-end tests.
   * - ``WITH_TESTS_INTEGRATION``
     - ``WITH_TESTS``
     - Enable integration tests.
   * - ``WITH_TESTS_FUZZING``
     - ``WITH_TESTS``
     - Enable the fuzzing targets.
   * - ``WITH_TESTS_CHECKS``
     - ``WITH_TESTS``
     - Enable code checks and the formatter target.
   * - ``WITH_TESTS_BENCHMARKS``
     - ``WITH_TESTS``
     - Enable benchmarks.
   * - ``TESTS_E2E_KERNEL_PATH``
     - Empty
     - Path to a Linux stable Git clone for kernel tests. Also enable ``WITH_TESTS_E2E``. See :doc:`tests` for setup.
   * - ``ENABLE_COVERAGE``
     - ``OFF``
     - Instrument the build and enable the ``coverage`` target.

Set options with ``-D``. To enable only the unit tests, use ``-DWITH_TESTS=OFF -DWITH_TESTS_UNIT=ON``. Each explicit ``WITH_TESTS_*`` setting overrides ``WITH_TESTS`` and stays in the CMake cache. Use ``-UWITH_TESTS_UNIT`` to clear that override.

Use these commands to inspect the cache and list targets.

.. code-block:: shell

    # List common cache entries without reconfiguring.
    cmake -N -L build

    # Include advanced cache entries and their help text.
    cmake -N -LAH build

    # List the targets available in the build directory.
    cmake --build build --target help

Build
-----

The default target builds the library and CLI.

.. code-block:: shell

    cmake --build build
    build/output/sbin/bfcli --version

To build one target, pass its name to ``--target``.

.. list-table::
   :header-rows: 1
   :widths: 31 69

   * - Target
     - Output
   * - ``libbpfilter``
     - Shared library in ``output/lib``.
   * - ``bfcli``
     - Executable in ``output/sbin`` and its library dependency.
   * - ``doc``
     - HTML in ``doc/html``. Doxygen provides API data, and Sphinx renders the documentation. Enable ``WITH_DOCS`` to build it.
   * - ``unit_bin``, ``e2e_bin``, ``fuzz_parser``, ``benchmark_bin``
     - Binaries for the enabled test or benchmark group. The corresponding targets under Test build these as needed.

For example, build HTML documentation with ``cmake --build build --target doc`` and open ``build/doc/html/index.html``.

The build tree also contains ``output/lib/pkgconfig/bpfilter.pc`` and ``compile_commands.json``. The code checks use that compilation database automatically. To see the commands the build executes, use ``cmake --build build --verbose``.

CMake takes the version from Git in a checkout or from the version metadata in a GitHub or ``git archive`` tarball. A clean checkout at ``v0.8.0`` reports ``0.8.0``. CMake appends ``-<short-commit>`` for a clean, untagged commit and ``-<short-commit>*`` for a dirty checkout, even when the commit is tagged. If CMake cannot obtain a version, it uses ``0.0.0``.

To test a private install, set the prefix at configure time, then build and install. Use the prefix's library directory in ``LD_LIBRARY_PATH`` when running the installed CLI. For a client build, add the directory containing the installed ``bpfilter.pc`` to ``PKG_CONFIG_PATH``.

.. code-block:: shell

    cmake -S . -B build -DCMAKE_INSTALL_PREFIX="$PWD/install"
    cmake --build build
    cmake --install build

Test
----

Choose a target for what you want to run. The ``unit`` target runs the unit suite, ``test`` runs the configured CTest suites except fuzzing, and ``benchmark`` runs the benchmark suite.

.. code-block:: shell

    cmake --build build --target unit
    cmake --build build --target test
    cmake --build build --target benchmark

The suite targets are ``unit``, ``e2e``, ``integration``, ``check``, and ``kernel``. Use ``fuzzing_quick`` for a 60-second parser run or ``fuzzing`` for an indefinite run. Use ``coverage`` after running tests in a build configured with ``ENABLE_COVERAGE``. The ``fixstyle`` target applies ClangFormat to the sources.

See :doc:`tests` for selecting individual tests, required privileges, kernel setup, coverage, and benchmark workflows.

Debugging and tooling
---------------------

Work from the first failing step.

- **Configure.** Check the CMake summary and cache. If a dependency is missing, install it or turn off the feature that requires it.
- **Compile.** Rebuild with ``cmake --build build --verbose``. If Clang rejects the BPF target, check ``clang --print-targets`` for ``bpf``. Select a Clang that supports BPF with ``-DCLANG_BIN:FILEPATH=/path/to/clang``. Use ``pkg-config --modversion libbpf`` to check the library version.
- **Run or test.** Reproduce the failure with the CLI from your build directory. Use a debug build and keep the first sanitizer report. LeakSanitizer can fail under a debugger or a restricted runner. To check for leaks, rerun in an environment that permits process inspection.

Debug the CLI
~~~~~~~~~~~~~

Start with a dry run to isolate parsing and validation. This command works as a regular user and leaves kernel state untouched. It reports ``--dry-run used, ruleset not applied`` after successful validation.

.. code-block:: shell

    build/output/sbin/bfcli --verbose debug ruleset set --dry-run \
        --from-str 'chain example BF_HOOK_XDP ACCEPT rule ip4.daddr eq 192.0.2.1 DROP'
    gdb --args build/output/sbin/bfcli --version

In GDB, use ``break main`` and ``run`` to stop at the CLI entry point. For other logging options, including generated bytecode, see :doc:`../usage/reference/bfcli`.

Inspect loaded BPF programs
~~~~~~~~~~~~~~~~~~~~~~~~~~~

Check the same BPF filesystem that the CLI used. By default, bpfilter pins objects under ``/sys/fs/bpf/bpfilter``. If you set ``--bpffs-path``, use that path instead. Query the ruleset and find the program pins.

.. code-block:: shell

    sudo build/output/sbin/bfcli ruleset get --no-set-content
    sudo find /sys/fs/bpf/bpfilter -name bf_prog -print
    sudo bpftool link show

Choose a path returned by ``find`` and set ``program_pin`` to that path. Use the pin to identify the program and inspect its instructions. Compare the program ID with the IDs shown by ``bpftool link show`` to check attachment.

.. code-block:: shell

    sudo bpftool prog show pinned "$program_pin"
    sudo bpftool prog dump xlated pinned "$program_pin"

For the meaning of pinned and attached state, see :doc:`../usage/explanation/lifecycle`.

Review a change with an AI agent
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

Give the agent the failing command, the expected result, and the relevant output. Choose a project skill that matches the evidence you want to review.

- Use ``$review`` in Codex or ``/review`` in Claude Code to review local commits. Use browser comments to ask the agent to investigate a changed line or verify a fix.
- Use ``$review-doc`` or ``/review-doc`` to inspect rendered documentation and comment on the affected text or code.
- Use ``$review-pr`` or ``/review-pr`` with a GitHub pull request number or URL. Inspect the reported CI results and specialist findings in the workflow canvas.

Use the relevant build or test command to verify any proposed fix.

.. _development-build-documentation:

Fix a missing Sphinx extension
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

If Sphinx cannot import ``linuxdoc.rstFlatTable``, install its dependencies in a virtual environment and configure CMake to use that environment's ``sphinx-build``.

.. code-block:: shell

    python3 -m venv .venv-docs
    .venv-docs/bin/python -m pip install sphinx breathe furo linuxdoc
    cmake -S . -B build -DSPHINX_BIN:FILEPATH="$PWD/.venv-docs/bin/sphinx-build"
    cmake --build build --target doc

Repository tools
~~~~~~~~~~~~~~~~

.. list-table::
   :header-rows: 1
   :widths: 32 68

   * - Path
     - Purpose
   * - ``tools/asroot``
     - Runs a command as root through ``sudo`` when needed. Privileged tests and benchmarks call this wrapper themselves.
   * - ``tools/perfrec``
     - Records stack profiles with Linux ``perf``. It can also export text for Firefox Profiler. Use ``tools/perfrec --help`` for options.
   * - ``tools/getkhdrs``
     - Reads ``compile_commands.json`` to find the Linux user-space API headers a build uses. It copies those headers and their dependencies to the destination you give it.
   * - `tools/review/review <https://github.com/meta/bpfilter/blob/main/tools/review/commits/README.md>`__
     - Opens local commits or rendered documentation in a browser. Use it to comment on diffs, commit messages, or selected text in a page.
   * - `tools/review/review-pr <https://github.com/meta/bpfilter/blob/main/tools/review/README.md>`__
     - Reviews a GitHub pull request using existing CI results and runs specialists for the affected behavior. The optional web canvas shows progress and findings.
   * - `tools/review/review-html <https://github.com/meta/bpfilter/blob/main/tools/review/review-html.md>`__
     - Captures local HTML at desktop and mobile widths and generates automated feedback on the initial render. It can show its steps in the same web canvas.
   * - ``tools/bfoptimizer/``
     - Automates BPF optimization and benchmarking. It needs a clean checkout and can create commits. See ``tools/bfoptimizer/README.rst`` for setup.
   * - ``tools/cmake/``
     - Contains CMake helpers for version detection, the configuration summary, and generating the embedded BPF stubs. CMake invokes these as part of configuration and build.
   * - ``tools/bpfilter*.tape``
     - VHS scripts for recording the light and dark documentation demos. The main tape documents the recording commands.
   * - ``tools/release-data`` and ``tools/release-notes-template.md``
     - Collect release metadata and supply the release notes format. The ``release-notes`` skill uses both to draft release notes. Follow :doc:`release` for the release process.

Packaging
---------

``tools/rpm/bpfilter.spec`` defines the Fedora and EPEL packages. Packit builds RPMs in Copr for upstream pull requests on x86_64 and aarch64. The Package workflow builds RPMs on both architectures when a change lands on ``main``.

For a local RPM build, use the ``tools/rpm/mock-build`` wrapper with a chroot, such as ``tools/rpm/mock-build fedora-rawhide-x86_64``. It archives ``HEAD``, uses the latest reachable tag for the version, and prints the directory containing the packages and logs.

See :doc:`release` for the authoritative packaging and release workflow, including how Packit imports a published release into Fedora dist-git.
====CI
name: CI

# Run CI when a commit lands on the main branch and when a PR for main is
# opened.
on:
  push:
    branches:
      - main
      - "ci/*"
  pull_request:
    branches:
      - main

env:
  REGISTRY: ghcr.io

permissions:
  checks: write
  contents: read
  id-token: write
  packages: write
  pages: write
  pull-requests: write

jobs:
  create-images:
    timeout-minutes: 30
    strategy:
      fail-fast: false
      matrix:
        host:
          - { name: 8-core-ubuntu, arch: x64 }
          - { name: 4-core-ubuntu-arm, arch: arm64 }
        distribution:
          - { name: fedora, version: "rawhide", experimental: true }
          - { name: fedora, version: "45" }
          - { name: fedora, version: "44" }
          - { name: fedora, version: "43" }
          - { name: ubuntu, version: "24.04" }
          - { name: ubuntu, version: "26.04" }
          - { name: ubuntu, version: "26.10" }
    runs-on: ["${{ matrix.host.name }}"]
    continue-on-error: ${{ matrix.distribution.experimental || false }}
    name: "Image: ${{ matrix.distribution.name }} ${{ matrix.distribution.version }} (${{ matrix.host.arch}})${{ matrix.distribution.experimental && ' [experimental]' || '' }}"
    steps:
      - name: Checkout bpfilter
        uses: actions/checkout@v6
      - name: Set up Docker Buildx
        uses: docker/setup-buildx-action@v4
      - name: Log to GHCR
        uses: docker/login-action@v4
        with:
          registry: ${{ env.REGISTRY }}
          username: ${{ github.actor }}
          password: ${{ secrets.GITHUB_TOKEN }}
      # Build the container images and use the existing images as cache
      - name: Build and push container image
        uses: docker/build-push-action@v7
        with:
          file: .github/${{ matrix.distribution.name }}-${{ matrix.distribution.version }}.Dockerfile
          push: ${{ github.event_name == 'push' && 'true' || 'false' }}
          tags: ghcr.io/meta/bpfilter:${{ matrix.distribution.name }}-${{ matrix.distribution.version }}-${{ matrix.host.arch}}
          cache-from: type=gha,scope=${{ matrix.distribution.name }}-${{ matrix.distribution.version }}-${{ matrix.host.arch}}
          cache-to: type=gha,mode=max,scope=${{ matrix.distribution.name }}-${{ matrix.distribution.version }}-${{ matrix.host.arch}}

  build:
    needs: create-images
    timeout-minutes: 5
    strategy:
      fail-fast: false
      matrix:
        host:
          - { name: 8-core-ubuntu, arch: x64 }
          - { name: 4-core-ubuntu-arm, arch: arm64 }
        distribution:
          - { name: fedora, version: "rawhide", experimental: true }
          - { name: fedora, version: "45" }
          - { name: fedora, version: "44" }
          - { name: fedora, version: "43" }
          - { name: ubuntu, version: "24.04" }
          - { name: ubuntu, version: "26.04" }
          - { name: ubuntu, version: "26.10" }
    runs-on: ["${{ matrix.host.name }}"]
    continue-on-error: ${{ matrix.distribution.experimental || false }}
    container: ghcr.io/meta/bpfilter:${{ matrix.distribution.name }}-${{ matrix.distribution.version }}-${{ matrix.host.arch}}
    name: "Build: ${{ matrix.distribution.name }} ${{ matrix.distribution.version }} (${{ matrix.host.arch}})${{ matrix.distribution.experimental && ' [experimental]' || '' }}"
    steps:
      - name: Checkout bpfilter
        uses: actions/checkout@v6
      - name: Configure the build
        run: cmake -S $GITHUB_WORKSPACE -B $GITHUB_WORKSPACE/build -DWITH_TESTS=OFF
      - name: Build all
        run: make -C $GITHUB_WORKSPACE/build -j `nproc`

  test:
    needs: create-images
    timeout-minutes: 5
    strategy:
      matrix:
        host:
          - { name: 8-core-ubuntu, arch: x64 }
          - { name: 4-core-ubuntu-arm, arch: arm64 }
    runs-on: ["${{ matrix.host.name }}"]
    container:
      image: ghcr.io/meta/bpfilter:fedora-45-${{ matrix.host.arch }}
      options: --privileged
    name: "Test: ${{ matrix.host.arch }}"
    steps:
      - name: Checkout bpfilter
        uses: actions/checkout@v6
      - name: Restore the cached test results
        uses: actions/cache@v5
        if: matrix.host.arch == 'x64'
        with:
          path: build/coverage
          key: tests-results-${{ github.run_id }}
      - name: Mount bpffs
        run: mount bpffs /sys/fs/bpf -t bpf
      - name: Configure the build
        run: cmake -S $GITHUB_WORKSPACE -B $GITHUB_WORKSPACE/build -DENABLE_COVERAGE=1

      - name: Run unit tests
        run: ctest --test-dir $GITHUB_WORKSPACE/build -L unit --verbose

      - name: Run end-to-end tests
        run: ctest --test-dir $GITHUB_WORKSPACE/build -L e2e --verbose

      - name: Run fuzzing tests
        run: ctest --test-dir $GITHUB_WORKSPACE/build -R '^fuzzing\.parser\.60$' --verbose
      - name: Upload fuzzer findings
        uses: actions/upload-artifact@v7
        if: always()
        with:
          name: fuzzer-findings-${{ matrix.host.arch }}
          path: ${{ github.workspace }}/build/findings
          if-no-files-found: ignore

      - name: Run integration tests
        run: ctest --test-dir $GITHUB_WORKSPACE/build -L integration --verbose
      - name: Run checks
        run: ctest --test-dir $GITHUB_WORKSPACE/build -L check --verbose
      - name: Generate the coverage report
        run: make -C $GITHUB_WORKSPACE/build coverage

  benchmark:
    # Benchmarks are only run once a change has landed on main: they require
    # the self-hosted runner, which serializes every job.
    if: github.event_name != 'pull_request'
    runs-on: self-hosted
    # Ensure benchmarks are not run concurrently on bf-bench-3
    concurrency:
      group: do-no-run-benchmarks-concurrently
      cancel-in-progress: false
    name: "Benchmark"
    steps:
      - name: Checkout bpfilter repository
        uses: actions/checkout@v6
        with:
          fetch-depth: 0

      # Run bfbencher with the same cache directory for every job, so
      # results are shared.
      - name: Run bfbencher
        env:
          # Override rich's default terminal width to prevent wrapping.
          COLUMNS: 150
        run: |
          python3 -m tests.benchmarks.bfbencher history \
            --since HEAD~20 \
            --until HEAD \
            --cache-dir ~/bfbencher-cache \
            --report-path index.html \
            --pr-report-path $GITHUB_STEP_SUMMARY \
            --fail-on-last-commit-failure \
            --bind-node 0 \
            --no-preempt \
            --cpu-pin 3 \
            --slice benchmark.slice

      - uses: actions/upload-artifact@v7
        with:
          name: benchmarks-report
          path: index.html

  doc:
    needs: [test, benchmark]
    # benchmark is skipped on pull requests, which would skip this job too.
    if: ${{ !cancelled() && needs.test.result == 'success' && needs.benchmark.result != 'failure' }}
    timeout-minutes: 5
    runs-on: ["8-core-ubuntu"]
    container: ghcr.io/meta/bpfilter:fedora-45-x64
    name: "Documentation"
    steps:
      - name: Checkout bpfilter
        uses: actions/checkout@v6
        with:
          fetch-depth: 0
      - name: Mark the repository as safe for Git
        run: git config --global --add safe.directory $GITHUB_WORKSPACE
      - name: Configure the build
        run: cmake -S $GITHUB_WORKSPACE -B $GITHUB_WORKSPACE/build
      - name: Restore the cached tests results
        uses: actions/cache@v5
        with:
          path: build/coverage
          key: tests-results-${{ github.run_id }}
      - name: Build
        run: make -C $GITHUB_WORKSPACE/build -j `nproc` doc
      - uses: actions/download-artifact@v8
        if: github.event_name != 'pull_request'
        with:
          name: benchmarks-report
          path: ${{ github.workspace }}/build/doc/html/external/benchmarks/
      - name: Fix permissions
        if: github.ref == 'refs/heads/main'
        run: |
          chmod -c -R +rX "$GITHUB_WORKSPACE/build/doc/html" | while read line; do
            echo "::warning title=Invalid file permissions automatically fixed::$line"
          done
      - name: Upload artifact
        uses: actions/upload-pages-artifact@v5
        if: github.ref == 'refs/heads/main'
        with:
          path: build/doc/html
      - name: Deploy to GitHub Pages
        uses: actions/deploy-pages@v5
        if: github.ref == 'refs/heads/main'
```

</details>

<details><summary>Bash: Show the pedantic test, vector header and test docs</summary>

```bash
cd /demo/bpfilter; B=c39edadc55735e3ca5b8e23459a8619eaf0ae857; git show $B:tests/integration/pedantic_c.sh; echo ====; git show $B:tests/integration/CMakeLists.txt; echo ====; git show $B:tests/CMakeLists.txt; echo =====; git show $B:src/libbpfilter/include/bpfilter/core/vector.h; echo ====; git grep -n "vector_foreach\|pedantic" $B; echo; git show $B:doc/developers/tests.rst; git show $B:AGENTS.md
```

Output:

```
<persisted-output>
Output too large (33.1KB). Full output saved to: ~/.claude/projects/-demo/[session]/tool-results/b2ggv7yk5.txt

Preview (first 2KB):
#!/usr/bin/env bash
# Copyright (c) Meta Platforms, Inc. and affiliates.

set -eux
set -o pipefail

_BUILD_DIR=${BUILD_DIR:?}
_GEN_INC_DIR=${GEN_INC_DIR:?}
_LIB_INC_DIR=${LIB_INC_DIR:?}

# If GEN_INC_DIR points to a file, use its parent directory
if [ -f "${_GEN_INC_DIR}" ]; then
    _GEN_INC_DIR=$(dirname $(dirname "${_GEN_INC_DIR}"))
fi

HEADERS=$(find ${_LIB_INC_DIR} -type f -name "*.h" -exec realpath --relative-to ${_LIB_INC_DIR} {} \;)

# Start with version.h as it's not in the source folder
INCLUDES="#include <bpfilter/version.h>"

for header in $(find ${_LIB_INC_DIR} -type f -name "*.h" -exec realpath --relative-to ${_LIB_INC_DIR} {} \; | sort); do
    INCLUDES="${INCLUDES}\n#include <${header}>"
done

SRC="${INCLUDES}\nint main(void) { return 0; }"

echo -e ${SRC} | gcc -x c -I"${_LIB_INC_DIR}" -I"${_GEN_INC_DIR}" -pedantic-errors -std=c17 -Werror -Wall -Wextra -c -o /dev/null -
====
# SPDX-License-Identifier: GPL-2.0-only
# Copyright (c) 2023 Meta Platforms, Inc. and affiliates.

get_target_property(lib_gen_inc_dir libbpfilter BINARY_DIR)

add_test(NAME "integration.pedantic.c"
    COMMAND ${CMAKE_CURRENT_SOURCE_DIR}/pedantic_c.sh
)

set_tests_properties("integration.pedantic.c" PROPERTIES
    LABELS "integration"
    ENVIRONMENT "LIB_INC_DIR=${CMAKE_SOURCE_DIR}/src/libbpfilter/include;BUILD_DIR=${CMAKE_BINARY_DIR};GEN_INC_DIR=${lib_gen_inc_dir}/include"
)

add_test(NAME "integration.pedantic.cpp"
    COMMAND ${CMAKE_CURRENT_SOURCE_DIR}/pedantic_cpp.sh
)

set_tests_properties("integration.pedantic.cpp" PROPERTIES
    LABELS "integration"
    ENVIRONMENT "LIB_INC_DIR=${CMAKE_SOURCE_DIR}/src/libbpfilter/include;BUILD_DIR=${CMAKE_BINARY_DIR};GEN_INC_DIR=${lib_gen_inc_dir}/include"
)

add_custom_target(integration
    COMMAND ${CMAKE_CTEST_COMMAND} --output-on-failure -L integration
    DEPENDS libbpfilter
    COMMENT "Running integration tests"
)

bf_tests_build(integration libbpfilter)
====
# SPDX-License-Identifier: GPL-2.0-only
...
</persisted-output>
```

</details>

<details><summary>Bash: Show the first half of the remaining output</summary>

```bash
F=~/.claude/projects/-demo/[session]/tool-results/b2ggv7yk5.txt; sed -n '58,420p' $F
```

Output:

```
bf_tests_build(integration libbpfilter)
====
# SPDX-License-Identifier: GPL-2.0-only
# Copyright (c) 2023 Meta Platforms, Inc. and affiliates.

# - Build targets before running the tests of the current directory
#
# Define a CTest fixture to build the targets required by the tests defined so
# far in the current directory. `make test` and `ctest` will then build what
# they need, instead of running missing or outdated binaries.
#
# Params:
# - GROUP: name of the group the tests belong to.
# - ARGN: targets to build.
function(bf_tests_build GROUP)
    get_directory_property(tests TESTS)

    add_test(NAME "build.${GROUP}"
        COMMAND ${CMAKE_COMMAND} --build ${CMAKE_BINARY_DIR} --target ${ARGN}
    )

    # The lock prevents concurrent fixtures from compiling the same objects.
    set_tests_properties("build.${GROUP}" PROPERTIES
        FIXTURES_SETUP "build.${GROUP}"
        LABELS "${GROUP}"
        RESOURCE_LOCK "bf_build"
    )

    set_tests_properties(${tests} PROPERTIES
        FIXTURES_REQUIRED "build.${GROUP}"
    )
endfunction()

if (WITH_TESTS_UNIT OR WITH_TESTS_E2E)
    add_subdirectory(harness)
endif ()

if (WITH_TESTS_UNIT)
    add_subdirectory(unit)
endif ()

if (WITH_TESTS_E2E)
    add_subdirectory(e2e)
endif ()

if (WITH_TESTS_E2E AND TESTS_E2E_KERNEL_PATH)
    add_subdirectory(kernel)
endif ()

if (WITH_TESTS_FUZZING)
    add_subdirectory(fuzz)
endif ()

if (WITH_TESTS_INTEGRATION)
    add_subdirectory(integration)
endif ()

if (WITH_TESTS_CHECKS)
    add_subdirectory(check)
endif ()

if (WITH_TESTS_BENCHMARKS)
    add_subdirectory(benchmarks)
endif ()

if (CMAKE_GENERATOR STREQUAL "Unix Makefiles")
    # Make has no jobserver for -j1. Pass its normalized -jN value to CTest
    # explicitly, rather than letting bare --parallel choose the CPU count.
    string(CONCAT BF_TEST_LAUNCHER
        "CTEST_PARALLEL_LEVEL="
        "$(if $(filter -j,$(MAKEFLAGS)),${CPU_COUNT},"
        "$(or $(patsubst -j%,%,$(firstword $(filter -j%,$(MAKEFLAGS)))),1))"
    )

    # CMake creates the built-in test target after configuration, so it can
    # only inherit a launcher from the top-level directory. Every custom
    # command gets the variable, but only CTest reads it.
    set_property(DIRECTORY ${CMAKE_SOURCE_DIR} PROPERTY RULE_LAUNCH_CUSTOM
        "${BF_TEST_LAUNCHER}"
    )
endif()

if (ENABLE_COVERAGE)
    include(ProcessorCount)

    find_program(LCOV_BIN lcov REQUIRED)
    find_program(GENHTML_BIN genhtml REQUIRED)

    ProcessorCount(N)
    if(N EQUAL 0)
        set(N 1)
    endif()

    add_custom_target(coverage
        COMMAND
            ${LCOV_BIN}
                --capture
                --directory ${CMAKE_BINARY_DIR}
                --output-file ${CMAKE_CURRENT_BINARY_DIR}/raw_coverage.lcov
                --parallel ${N}
                --branch-coverage
                --quiet
        # Only keep the coverage for bpfilter's source files, not the tests.
        COMMAND
            ${LCOV_BIN}
                --output-file ${CMAKE_BINARY_DIR}/coverage.lcov
                --extract ${CMAKE_CURRENT_BINARY_DIR}/raw_coverage.lcov
                --ignore-errors unused
                --branch-coverage
                --parallel ${N}
                --quiet
                "${CMAKE_SOURCE_DIR}/src/libbpfilter\\*"
        COMMAND
            ${LCOV_BIN}
                --summary ${CMAKE_BINARY_DIR}/coverage.lcov
                --branch-coverage
        COMMAND
			${GENHTML_BIN}
				--output-directory ${CMAKE_BINARY_DIR}/coverage
                --branch-coverage
                --css-file ${CMAKE_CURRENT_SOURCE_DIR}/coverage.css
				${CMAKE_BINARY_DIR}/coverage.lcov > /dev/null;
        BYPRODUCTS
            ${CMAKE_BINARY_DIR}/coverage.lcov
            ${CMAKE_BINARY_DIR}/coverage/index.html
        COMMENT "Generate the coverage.lcov summary file"
    )

    # The dependency file only exists if the documentation is configured.
    if (WITH_DOCS)
        add_custom_command(TARGET coverage POST_BUILD
            COMMAND
                cp ${CMAKE_BINARY_DIR}/.coverage_report.d.full ${CMAKE_BINARY_DIR}/.coverage_report.d
        )
    endif ()
endif()
=====
/* SPDX-License-Identifier: GPL-2.0-only */
/*
 * Copyright (c) Meta Platforms, Inc. and affiliates.
 */

#pragma once

#include <stddef.h>

/**
 * @file vector.h
 *
 * Dynamically-sized array of fixed-size elements, backed by a single
 * contiguous allocation. Elements are stored inline (not as pointers),
 * so the caller decides the element type and size at initialization.
 * It automatically grows (by 1.5x), but never shrinks.
 */

typedef struct bf_vector
{
    /// Backing buffer. NULL when the vector is empty and has
    /// never been allocated.
    void *data;
    /// Number of elements currently stored.
    size_t size;
    /// Number of elements that can be stored before a reallocation is needed.
    size_t cap;
    /// Size of a single element in bytes.
    size_t elem_size;
} bf_vector;

#define _free_bf_vector_ __attribute__((cleanup(bf_vector_free)))
#define _clean_bf_vector_ __attribute__((cleanup(bf_vector_clean)))

/**
 * @brief Returns a zero-initialized `bf_vector` for elements of size
 *        `elem_size`.
 *
 * @param elem_size Size of a single element in bytes. Must be > 0.
 * @return A zero-initialized `bf_vector`.
 */
bf_vector bf_vector_default(size_t elem_size);

/**
 * @brief Initialise a stack-allocated vector for elements of size `elem_size`.
 *
 * @param vec Pointer to the vector. Must be non-NULL.
 * @param elem_size Size of a single element in bytes. Must be > 0.
 */
void bf_vector_init(bf_vector *vec, size_t elem_size);

/**
 * @brief Iterate over every element of a `bf_vector`.
 *
 * `elem` is declared as a pointer to the element type and will point to each
 * element in turn. Do not add or remove elements during iteration.
 *
 * @param vec Pointer to the vector. Must be non-NULL.
 * @param elem Name of the iteration variable. Will be declared as a
 *        `void *` and cast by the caller.
 */
#define bf_vector_foreach(vec, elem)                                           \
    for (void *(elem) = (vec)->data,                                           \
              *__end = (vec)->data ?                                           \
                           (vec)->data + ((vec)->size * (vec)->elem_size) :    \
                           NULL;                                               \
         (elem) && (elem) < __end; (elem) = (elem) + (vec)->elem_size)

/**
 * @brief Allocate and initialise a new vector on the heap.
 *
 * @param vec Pointer to the vector pointer. Must be non-NULL. On failure,
 *        `*vec` is unchanged.
 * @param elem_size Size of a single element in bytes. Must be > 0.
 * @return 0 on success, or a negative errno value on failure.
 */
int bf_vector_new(bf_vector **vec, size_t elem_size);

/**
 * @brief Free a heap-allocated vector.
 *
 * @param vec Pointer to the vector pointer. Must be non-NULL.
 */
void bf_vector_free(bf_vector **vec);

/**
 * @brief Clean up a vector, freeing its backing buffer.
 *
 * After this call the vector can be reused (e.g. by re-assigning via
 * `bf_vector_default`) or discarded.
 *
 * @param vec Pointer to the vector. Must be non-NULL.
 */
void bf_vector_clean(bf_vector *vec);

/**
 * @brief Get a pointer to the n-th element.
 *
 * @param vec Initialised vector. Must be non-NULL.
 * @param index Index of the element.
 * @return Pointer to the element, or NULL if `index` is out of bounds.
 */
void *bf_vector_get(const bf_vector *vec, size_t index);

/**
 * @brief Replace the n-th element.
 *
 * @param vec Initialised vector. Must be non-NULL.
 * @param index Index of the element.
 * @param elem Pointer to the new value. Must be non-NULL and point to at
 *        least `vec->elem_size` bytes.
 * @return 0 on success, or -EINVAL if `index` is out of bounds.
 */
int bf_vector_set(bf_vector *vec, size_t index, const void *elem);

/**
 * @brief Remove the element at `index`, shifting subsequent elements left.
 *
 * @param vec Initialised vector. Must be non-NULL.
 * @param index Index of the element to remove.
 * @return 0 on success, or -EINVAL if `index` is out of bounds.
 */
int bf_vector_remove(bf_vector *vec, size_t index);

/**
 * @brief Append an element to the end of the vector, growing it if necessary.
 *
 * The element is copied from `elem` into the vector's backing buffer.
 *
 * @param vec Initialised vector. Must be non-NULL.
 * @param elem Pointer to the element to copy in. Must be non-NULL and point
 *        to at least `vec->elem_size` bytes.
 * @return 0 on success, or a negative errno value on failure.
 */
int bf_vector_add(bf_vector *vec, const void *elem);

/**
 * @brief Append multiple elements to the end of the vector.
 *
 * Copies `count` elements (each `vec->elem_size` bytes) from `data` into
 * the vector, growing the backing buffer if necessary.
 *
 * @param vec Initialised vector. Must be non-NULL.
 * @param data Pointer to the elements to copy in. Must be non-NULL and point
 *        to at least `count * vec->elem_size` bytes. Must not overlap with
 *        the vector's current contents.
 * @param count Number of elements to append. If 0, this is a no-op.
 * @return 0 on success, or a negative errno value on failure.
 */
int bf_vector_add_many(bf_vector *vec, const void *data, size_t count);

/**
 * @brief Ensure the vector has capacity for at least `cap` elements.
 *
 * If the current capacity is already >= `cap`, this is a no-op.
 * Does not change the length or initialise any memory.
 *
 * @param vec Initialised vector. Must be non-NULL.
 * @param cap Minimum number of elements the vector should be able to hold.
 * @return 0 on success, or a negative errno value on failure.
 */
int bf_vector_reserve(bf_vector *vec, size_t cap);

/**
 * @brief Take ownership of the backing buffer.
 *
 * Returns the raw data pointer and resets the vector so it will
 * re-allocate on the next `bf_vector_add()`.
 *
 * @param vec Initialised vector. Must be non-NULL.
 * @return Pointer to the backing buffer, or NULL if it was never allocated.
 *         The caller is responsible for freeing this memory.
 */
void *bf_vector_take(bf_vector *vec);
====
c39edadc55735e3ca5b8e23459a8619eaf0ae857:.clang-format:62:ForEachMacros: ['bf_hashset_foreach', 'bf_list_foreach', 'bf_list_foreach_rev', 'bf_rpack_array_foreach', 'bf_vector_foreach']
c39edadc55735e3ca5b8e23459a8619eaf0ae857:src/external/include/mpack.h:1470:                    #define MPACK_IGNORE_PEDANTIC "GCC diagnostic ignored \"-Wpedantic\""
c39edadc55735e3ca5b8e23459a8619eaf0ae857:src/external/include/mpack.h:1472:                    #define MPACK_IGNORE_PEDANTIC "GCC diagnostic ignored \"-pedantic\""
c39edadc55735e3ca5b8e23459a8619eaf0ae857:src/external/include/mpack.h:1704:    // This contains a workaround to the pedantic C99 requirement of having at
c39edadc55735e3ca5b8e23459a8619eaf0ae857:src/libbpfilter/btf.c:46:    bf_vector_foreach (&_bf_btf_cache, elem) {
c39edadc55735e3ca5b8e23459a8619eaf0ae857:src/libbpfilter/btf.c:65:    bf_vector_foreach (&_bf_btf_cache, elem) {
c39edadc55735e3ca5b8e23459a8619eaf0ae857:src/libbpfilter/include/bpfilter/core/vector.h:62:#define bf_vector_foreach(vec, elem)                                           \
c39edadc55735e3ca5b8e23459a8619eaf0ae857:tests/integration/CMakeLists.txt:6:add_test(NAME "integration.pedantic.c"
c39edadc55735e3ca5b8e23459a8619eaf0ae857:tests/integration/CMakeLists.txt:7:    COMMAND ${CMAKE_CURRENT_SOURCE_DIR}/pedantic_c.sh
c39edadc55735e3ca5b8e23459a8619eaf0ae857:tests/integration/CMakeLists.txt:10:set_tests_properties("integration.pedantic.c" PROPERTIES
c39edadc55735e3ca5b8e23459a8619eaf0ae857:tests/integration/CMakeLists.txt:15:add_test(NAME "integration.pedantic.cpp"
c39edadc55735e3ca5b8e23459a8619eaf0ae857:tests/integration/CMakeLists.txt:16:    COMMAND ${CMAKE_CURRENT_SOURCE_DIR}/pedantic_cpp.sh
c39edadc55735e3ca5b8e23459a8619eaf0ae857:tests/integration/CMakeLists.txt:19:set_tests_properties("integration.pedantic.cpp" PROPERTIES
c39edadc55735e3ca5b8e23459a8619eaf0ae857:tests/integration/pedantic_c.sh:27:echo -e ${SRC} | gcc -x c -I"${_LIB_INC_DIR}" -I"${_GEN_INC_DIR}" -pedantic-errors -std=c17 -Werror -Wall -Wextra -c -o /dev/null -
c39edadc55735e3ca5b8e23459a8619eaf0ae857:tests/integration/pedantic_cpp.sh:27:echo -e ${SRC} | gcc -x c++ -I"${_LIB_INC_DIR}" -I"${_GEN_INC_DIR}" -pedantic-errors -std=c++17 -Werror -Wall -Wextra -c -o /dev/null -
c39edadc55735e3ca5b8e23459a8619eaf0ae857:tests/unit/libbpfilter/core/vector.c:140:    bf_vector_foreach (&vec, elem0) {
c39edadc55735e3ca5b8e23459a8619eaf0ae857:tests/unit/libbpfilter/core/vector.c:149:    bf_vector_foreach (&vec, elem) {

Tests
=====

Efficient and thorough testing is key to ensure bpfilter is stable and reliable. As manual testing is time-consuming and error-prone, bpfilter relies on automated tests to validate its features. Different type of tests are implemented to cover all the components of the project:

- Unit tests to test every function part of the public API of ``libbpfilter``.
- End-to-end tests to validate ``bfcli``'s language, and the behaviour of the BPF programs generated by ``bpfilter``.
- Kernel tests to run the end-to-end suite in virtme-ng with specific kernel releases.
- Integration tests to ensure ``libbpfilter`` and the core module can be integrated into other projects without issues.
- Check tests to validate code style and quality.

bpfilter uses CMake and CTest to manage and run its tests, a test suite is defined for each type of test. You can run the tests using:

.. code-block:: shell

    # Build and run all tests
    make -C $BUILD_DIR test -j5

    # Run a specific test suite (unit, e2e, integration, check)
    make -C $BUILD_DIR $TEST_SUITE

    # Run a single test: use the test's path under tests/, replacing / with .
    # e.g. tests/e2e/matchers/ip4_daddr.cpp becomes e2e.matchers.ip4_daddr
    ctest --test-dir $BUILD_DIR -R $TEST_NAME --output-on-failure


The ``test`` target and the suite targets will run as many tests at once as
``make`` runs jobs: ``-j5`` runs up to five tests concurrently, a bare ``-j``
uses all the CPUs, and ``-j1`` (or no ``-j`` at all) runs them one at a time.
The job count can also come from ``MAKEFLAGS``, but ``-j`` on the command line
takes precedence: with ``MAKEFLAGS=-j8`` in your environment, ``make test -j1``
still runs one test at a time. This needs the Unix Makefiles generator.
```

</details>

<details><summary>Bash: Show the rest, the CI image and installed tools</summary>

```bash
F=~/.claude/projects/-demo/[session]/tool-results/b2ggv7yk5.txt; sed -n '421,900p' $F; cd /demo/bpfilter; git show c39edadc:tests/integration/pedantic_cpp.sh; git show c39edadc:.github/ubuntu-24.04.Dockerfile; which cmake gcc clang flex bison xxd pkg-config; pkg-config --modversion libbpf cmocka; gcc --version | head -1
```

Output:

```
Each shell end-to-end test invocation uses unique temporary directories,
network namespace names, interface names, and cgroup paths. Privileged shell
tests also run in separate host network and mount namespaces, so their routes
and addresses do not conflict. The harness removes these resources when the
test ends.

C++ end-to-end tests use separate directories in bpffs, so flushing one test's
ruleset cannot remove another test's chains. The group fixtures flush the
ruleset, tear down the context, and remove the directory when the test ends.

Test coverage is disabled by default, to enable it, configure CMake with the ``-DENABLE_COVERAGE=1`` flag. Then, you can generate a coverage report using: ``make -C $BUILD_DIR coverage doc``.


Unit tests
----------

Unit tests are limited to the libbpfilter library. They are designed to validate the different components of the library in isolation, using mocks and fakes when necessary. We expect every public function of the library to be covered by at least one unit test.

**Adding a new unit test**

1. Create a new source file to contain the unit test under ``tests/unit``. You can use existing unit tests as examples. Usually, a source file in ``tests/unit`` will contain tests for a single source file in ``libbpfilter``.
2. Add the new source file to the ``tests/unit/CMakeLists.txt`` file using the ``bf_add_c_test`` function.
3. Implement the unit tests using the ``cmocka`` testing library. You can use existing unit tests as examples.

CMocka supports test fixtures to setup and teardown common test data. You can use them to avoid code duplication when multiple tests require the same setup.

**Example**

The example below is used to test the ``bf_version()`` function from ``libbpfilter``. All the tests source file must include the ``test.h`` header, define a main function, and register the tests to be run.

.. code-block:: c

    /* SPDX-License-Identifier: GPL-2.0-only */
    /*
    * Copyright (c) 2023 Meta Platforms, Inc. and affiliates.
    */

    #include <bpfilter/version.h>

    #include "test.h"

    static void get_version(void **state)
    {
        (void)state;

        assert_non_null(bf_version());
    }

    int main(void)
    {
        const struct CMUnitTest tests[] = {
            cmocka_unit_test(get_version),
        };

        return cmocka_run_group_tests(tests, NULL, NULL);
    }


End-to-end tests
----------------

End-to-end tests are designed to validate bpfilter's behaviour as seen by the user. They cover the entire stack, from ``bfcli`` to the BPF programs generated by ``bpfilter``. End-to-end tests ensure that the filtering rules defined using ``bfcli`` are correctly translated into BPF programs, and that these programs behave as expected when executed.

**Adding a new end-to-end test**

1. Create a new source file to contain the end-to-end test under ``tests/e2e``.
2. Call ``bf_add_e2e_shell_test()`` in ``tests/e2e/CMakeLists.txt`` to add the new source file to the end-to-end test suite.
3. In your test, use the functions provided by ``e2e_test_util.sh`` to setup the test environment. Any shell command failure will stop the test immediately and return a failure.

**Example**

``e2e_test_util.sh`` provides functions to create a sandboxed environment. Here is an example of a simple end-to-end test that creates a sandbox:

.. code-block:: shell

    #!/usr/bin/env bash

    set -eux
    set -o pipefail

    . "$(dirname "$0")"/../e2e_test_util.sh

    make_sandbox

    # Ping the sandbox's IPv4 address from the sandboxed namespace
    ${FROM_NS} ping -c 1 -W 0.1 ${NS_IP_ADDR}


Matcher tests
~~~~~~~~~~~~~

Matcher tests (``e2e.matchers.*``) validate that the BPF programs generated by ``bpfilter`` correctly match packets. They use ``BPF_PROG_TEST_RUN`` to run the generated programs against crafted packet buffers in kernel space, without requiring network namespaces or real traffic.

Each matcher test is a C++ binary located under ``tests/e2e/matchers/`` that builds chains with specific matchers, crafts packets using the ``bft::Packet`` builder, and asserts the BPF program's verdict using ``bft_assert_prog_run()``. Tests are automatically parameterized across all hooks that support the matcher under test using the ``MatcherTestsSuite`` class.

**Adding a new matcher test**

1. Create a new C++ source file under ``tests/e2e/matchers/`` (e.g. ``tests/e2e/matchers/my_matcher.cpp``).
2. Add a call to ``bf_add_e2e_c_test()`` in ``tests/e2e/CMakeLists.txt`` with your new test.
3. Use ``bf::Chain``, ``bf::Rule``, ``bf::Matcher`` from ``tests/harness/`` to build chains, and ``bft::Ethernet``, ``bft::IPv4``, ``bft::TCP``, etc. from ``tests/harness/Packet.hpp`` to craft packets.
4. Use ``MatcherTestsSuite`` from ``tests/harness/test.hpp`` to automatically run the test across all supported hooks.

**Example**

.. code-block:: cpp

    #include "Chain.hpp"
    #include "Matcher.hpp"
    #include "Rule.hpp"
    #include "test.hpp"

    extern "C" {
    #include <bpfilter/bpfilter.h>
    }

    static void my_matcher_eq(void **state)
    {
        auto *test = static_cast<MatcherTest *>(*state);

        BFT_CHAIN_SET(
            bf::Chain("test_chain", test->hook(), BF_VERDICT_ACCEPT)
            << bf::Rule(BF_VERDICT_DROP,
                        {bf::Matcher(BF_MATCHER_MY_TYPE, BF_MATCHER_EQ, {42})},
                        bf_counter()));

        // Packet matching the rule -> DROP
        bft_assert_prog_run(
            "test_chain", test->hook(),
            bft::Ethernet() /
                bft::IPv4 {.saddr = "127.0.0.1", .daddr = "127.0.0.2"} /
                bft::TCP {.dport = 42},
            test->verdictDrop());

        // Packet not matching -> ACCEPT (policy)
        bft_assert_prog_run(
            "test_chain", test->hook(),
            bft::Ethernet() /
                bft::IPv4 {.saddr = "127.0.0.1", .daddr = "127.0.0.2"} /
                bft::TCP {.dport = 80},
            test->verdictAccept());
    }

    int main()
    {
        auto suite = MatcherTestsSuite(BF_MATCHER_MY_TYPE);

        suite << MatcherTest(BF_MATCHER_MY_TYPE, BF_MATCHER_EQ, my_matcher_eq);

        return suite.run();
    }


Benchmarks
----------

Benchmarks measure userspace chain operations and the execution of generated
BPF programs. They use Google Benchmark and are defined in ``tests/benchmarks``.
Results include execution times and, where available, BPF instruction counts.

Build and run the benchmarks for the current checkout:

.. code-block:: shell

    $ cmake -S . -B build -DWITH_TESTS_BENCHMARKS=ON
    $ make -C build benchmark

The ``benchmark`` target builds ``bfcli`` and ``benchmark_bin``, runs the suite
with root privileges, and writes JSON results to
``build/benchmarks/<gitrev>.json``.

bfbencher
~~~~~~~~~

``bfbencher`` builds and runs benchmarks across Git revisions, then compares
their results. It supports local execution and remote benchmark hosts.

Use ``bfbencher`` to compare two commits on a benchmark host:

.. code-block:: shell

    $ python3 -m tests.benchmarks.bfbencher compare origin/main HEAD \
        --host BENCHMARK_HOST --ssh-key /path/to/private/key

The key authenticates the SSH connection to the benchmark host. ``bfbencher``
creates a self-contained Git bundle with the selected commits, their history,
and reachable tags. It uploads the bundle through SFTP and clones it on the
benchmark host. Results return through the same connection. The benchmark
host needs Git, the build dependencies, and permission to run the benchmark's
``sudo`` commands without prompting.

Local runs clone the same bundle locally. Neither mode copies the original
working tree. ``wip`` includes staged changes, unstaged changes, and untracked
files that Git does not ignore. A temporary index and object store preserve
the original repository. Tracked files remain included even if Git ignores
their paths.

Temporary bundles, checkouts, and build directories are removed after the run.
Results remain cached locally.


Kernel tests
------------

Kernel tests run the existing end-to-end tests in virtual machines, using
virtme-ng. Each test gets its own VM, so we can check bpfilter against different
kernel versions and configurations without rebooting the host.

Enable kernel tests
~~~~~~~~~~~~~~~~~~~

You will need virtme-ng, QEMU, the dependencies to :doc:`build bpfilter <build>`,
and the tools to build a kernel. BTF generation requires ``pahole``, provided
by the ``dwarves`` package on Fedora. Generating module-signing certificates
requires the ``openssl`` command, provided by Fedora's ``openssl`` package.
The ``openssl-devel`` package alone does not provide this command.
Use a clone of the Linux stable repository, with ``origin`` pointing to it:

.. code-block:: shell

    $ git clone https://git.kernel.org/pub/scm/linux/kernel/git/stable/linux.git /path/to/linux
    $ cmake -S . -B build -DTESTS_E2E_KERNEL_PATH=/path/to/linux

Already have a stable clone? Use its path instead. CMake queries ``origin`` for
the requested releases and fetches missing commits. It leaves your current
branch alone and creates a detached worktree for each kernel build.

Kernel tests are disabled when ``TESTS_E2E_KERNEL_PATH`` is empty. They also
require ``WITH_TESTS_E2E`` to be enabled.

Run the tests
~~~~~~~~~~~~~

Let's list the kernel tests before running them:

.. code-block:: shell

    $ ctest --test-dir build -L '^kernel$' -N

Each native test has a kernel counterpart. For example, ``e2e.rules.gre`` becomes
``kernel.e2e.rules.gre[v6.6.161]`` when run on Linux 6.6.161. Use the version
printed by CTest in the commands below.

.. code-block:: shell

    # Run all kernel tests.
    $ ctest --test-dir build -L '^kernel$' --parallel "$(nproc)" --output-on-failure

    # Run all tests on one kernel version, using its label.
    $ ctest --test-dir build -L '^v6\.6\.161$' --output-on-failure

    # Run one test on one kernel. Escape brackets and dots in the name.
    $ ctest --test-dir build -R '^kernel\.e2e\.rules\.gre\[v6\.6\.161\]$' --output-on-failure

CTest builds bpfilter, the test binaries, and the selected kernels before
starting the VMs. There is no separate build command to remember. You can also
run the whole kernel suite with ``make -C build kernel``.
The ``e2e`` label still selects tests running on the host.

Choose the kernels
~~~~~~~~~~~~~~~~~~

Add a call to ``bf_add_kernel_tests`` in ``tests/kernel/CMakeLists.txt``, then
reconfigure CMake:

.. code-block:: cmake

    bf_add_kernel_tests(6.6)
    bf_add_kernel_tests(6.12)

A series such as ``6.6`` selects its latest stable patch release at ``origin``.
If it has no stable release yet, we use its latest release candidate.
An exact version, such as ``6.6.161`` or ``7.3-rc7``, selects that release.
For example, replace ``bf_add_kernel_tests(6.6)`` with
``bf_add_kernel_tests(6.6.161)`` to pin that version.
Reconfigure CMake to pick up newer patch releases. Register a release only once
unless you give each additional configuration a name.

Change kernel options or boot arguments
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

To try a different configuration, add a named variant. For example, to run the
6.6 tests with confidentiality lockdown:

.. code-block:: cmake

    bf_add_kernel_tests(6.6
        NAME lockdown
        KERNEL_CONFIG
            +CONFIG_SECURITY
            +CONFIG_SECURITYFS
            +CONFIG_SECURITY_LOCKDOWN_LSM
            +CONFIG_SECURITY_LOCKDOWN_LSM_EARLY
        BOOT_ARGUMENT
            lockdown=confidentiality
            loglevel=7
    )

``KERNEL_CONFIG`` overrides ``tests/kernel/kernel.config``. Prefix an option
with ``+`` to enable it or ``-`` to disable it. You can omit ``CONFIG_``.
``BOOT_ARGUMENT`` adds arguments to the kernel command line through
virtme-ng's ``--append``. The harness passes them unchanged: the test must check
any runtime state it relies on.

Reconfigure CMake, then select the variant by name:

.. code-block:: shell

    $ cmake -S . -B build
    $ ctest --test-dir build -L '^v6\.6\.[0-9]+-lockdown$' --output-on-failure

The variant becomes part of the version: ``v6.6.161-lockdown``. Its tests are
named ``kernel.e2e.rules.gre[v6.6.161-lockdown]`` and carry the
``v6.6.161-lockdown`` label. It has its own worktree and build alongside
``v6.6.161``, so both configurations can be registered together. The kernel
release also gets the ``-lockdown`` suffix through ``LOCALVERSION``.

What gets built, and where?
~~~~~~~~~~~~~~~~~~~~~~~~~~~

CTest uses two setup fixtures for each VM test:

.. list-table::
    :header-rows: 1
    :widths: 40 60

    * - Fixture
      - Builds
    * - ``build.e2e``
      - bpfilter and the end-to-end binaries, once per CTest run.
    * - ``kernel.build[vVERSION]``
      - The selected kernel, once per CTest run. Named variants use
        ``kernel.build[vVERSION-NAME]``.

The test starts after both fixtures succeed. A failed kernel build prevents its
VM tests from running.

.. code-block:: text

    build/kernel/
      v6.6.161/
        sources/        # Detached Git worktree
        build/          # Kernel configuration and build outputs
      v6.6.161-lockdown/
        sources/        # Separate worktree at the same kernel commit
        build/          # Variant configuration and build outputs

The builder reuses these directories and runs an incremental build. Changing the
configuration fragment or its overrides triggers configuration again. Kconfig
must accept the requested settings, otherwise the build fixture fails. A clean,
detached worktree can move to another commit; local edits prevent that update.

The shared configuration enables the BPF hooks, BTF, namespaces, cgroups, and
network devices used by the tests. Enable lockdown explicitly in a named variant.
Each VM has one virtual CPU and 1 GiB RAM. The harness mounts bpffs and cgroup2,
then runs the selected native test with the prebuilt binaries. The tests still
create their own sandboxes inside the VM.

Guest output is saved to ``build/vng-logs/TIMESTAMP/guest.log``. The harness
returns the VM's exit status, including failures reported by CTest.

Run the tools directly
~~~~~~~~~~~~~~~~~~~~~~

Usually, CTest takes care of building and running everything. If you need to
build a kernel separately:

.. code-block:: shell

    $ tests/kernel/buildkernel --sources /path/to/linux \
        --revision v6.6.161 --output build/kernel/v6.6.161

The revision must exist locally. The builder uses virtme-ng to configure it,
then ``make -j"$(nproc)"`` to build it. It prints the build directory to stdout
and progress to stderr. Use ``--config +OPTION`` or ``--config -OPTION`` for
configuration overrides, and ``--localversion SUFFIX`` for a version suffix
(empty by default). Concurrent builds in the same directory are rejected.

To run one prebuilt end-to-end test on that kernel:

.. code-block:: shell

    $ tests/kernel/harness --kernel build/kernel/v6.6.161/build \
        --build-dir build --test e2e.rules.gre

The harness builds nothing. Use ``--memory`` and ``--cpus`` to change the VM's
resources, ``--boot-argument`` for each extra kernel argument, and ``--log-dir``
to choose where to save output. ``--dry-run`` prints the command without
starting a VM.


Integration tests
-----------------

Integration tests are designed to ensure that ``libbpfilter`` and the core ``bpfilter`` module can be integrated into other projects without issues. They validate that the public API of ``libbpfilter`` is stable and behaves as expected when used in different contexts.


Check tests
-----------

Check tests leverage the ``clang-tidy`` and ``clang-format`` tools to ensure code quality and style consistency across the codebase. They help identify potential issues early in the development process. Any warning or error reported by these tools will cause the check tests to fail.


Harness
-------

The test harness is a set of convenience functions used to ease testing of bpfilter.

Test
~~~~
.. doxygenfile:: test.h

Mocks
~~~~~
.. doxygenfile:: mock.h

Fake
~~~~
.. doxygenfile:: fake.h
# bpfilter agents guidelines

## Working on bpfilter

- Read the [development philosophy](doc/developers/philosophy.rst) for project principles and [module overview](doc/developers/modules/index.rst) for codebase structure.
- Use the [build guide](doc/developers/build.rst) for requirements and commands. Use the [test guide](doc/developers/tests.rst) to select tests and generate coverage reports.
- Follow the [style guide](doc/developers/style.rst) for coding conventions and commit messages. Use the [memory guide](doc/developers/memory.rst) for ownership and cleanup rules. The permitted short identifiers are defined in [.clang-tidy](.clang-tidy).
- Follow the [contribution guide](doc/developers/contributing.rst) for pull requests and AI disclosure. Omit AI attribution from commit messages.

Cover at least 70% of new lines and 100% of new functions.

## Review and delegation

For code review, follow the [review guide](doc/developers/agents/review/index.rst) unless the caller supplies a review workflow.

For development that needs specialist input, name the specialist and its instruction file. Give it the intended behavior, affected entry points, and a focused question. Specify which files it owns when delegating edits.

## Communication

Write for system and network developers. Describe issues in terms of code and observable behavior. Call a change a regression when it worsens existing behavior.
#!/usr/bin/env bash
# Copyright (c) Meta Platforms, Inc. and affiliates.

set -eux
set -o pipefail

_BUILD_DIR=${BUILD_DIR:?}
_GEN_INC_DIR=${GEN_INC_DIR:?}
_LIB_INC_DIR=${LIB_INC_DIR:?}

# If GEN_INC_DIR points to a file, use its parent directory
if [ -f "${_GEN_INC_DIR}" ]; then
    _GEN_INC_DIR=$(dirname $(dirname "${_GEN_INC_DIR}"))
fi

HEADERS=$(find ${_LIB_INC_DIR} -type f -name "*.h" -exec realpath --relative-to ${_LIB_INC_DIR} {} \;)

# Start with version.h as it's not in the source folder
INCLUDES="extern \"C\" {\n#include <bpfilter/version.h>"

for header in $(find ${_LIB_INC_DIR} -type f -name "*.h" -exec realpath --relative-to ${_LIB_INC_DIR} {} \; | sort); do
    INCLUDES="${INCLUDES}\n#include <${header}>"
done

SRC="${INCLUDES}\n}\nint main(void) { return 0; }"

echo -e ${SRC} | gcc -x c++ -I"${_LIB_INC_DIR}" -I"${_GEN_INC_DIR}" -pedantic-errors -std=c++17 -Werror -Wall -Wextra -c -o /dev/null -
FROM ubuntu:24.04

RUN apt-get update && apt-get install --no-install-recommends -y \
    autoconf \
    automake \
    bison \
    clang \
    clang-tidy \
    clang-format \
    cmake \
    doxygen \
    flex \
    furo \
    g++ \
    git \
    iproute2 \
    iputils-ping \
    iwyu \
    lcov \
    libbenchmark-dev \
    libbpf-dev \
    libc-dev \
    libcmocka-dev \
    libfuzzer-18-dev \
    libclang-rt-18-dev \
    libgit2-dev \
    libtool \
    linux-tools-common \
    make \
    pkgconf \
    procps \
    python3-breathe \
    python3-dateutil \
    python3-git \
    python3-pip \
    python3-scapy \
    python3-sphinx \
    sed \
    xxd && \
    rm -rf /var/lib/apt/lists/*

RUN pip install --break-system-packages linuxdoc ast-grep-cli && \
    ast-grep --version
/usr/bin/cmake
/usr/bin/gcc
/usr/bin/clang
/usr/bin/flex
/usr/bin/bison
/usr/bin/xxd
/usr/bin/pkg-config
1.3.0
1.1.7
gcc (Ubuntu 13.3.0-6ubuntu2~24.04.1) 13.3.0
```

</details>

The issue gives the trigger, symptom and expected behaviour, and the project documents its build and test commands, so I don't need to ask you anything. Next I'll create the worktree and build.

<details><summary>Bash: Create the worktree and build the project</summary>

```bash
cd /demo/bpfilter; B=c39edadc55735e3ca5b8e23459a8619eaf0ae857; ls -d ../bpfilter-bug-to-test 2>&1; git worktree add --detach ../bpfilter-bug-to-test $B 2>&1 | tail -2; cd ../bpfilter-bug-to-test; cat .gitignore; git check-ignore -v build; grep -rniE "FetchContent|ExternalProject|file\(DOWNLOAD|curl|wget|pip " CMakeLists.txt src/*/CMakeLists.txt tests/unit tests/harness tests/integration tools/cmake --include=CMakeLists.txt --include=*.cmake
(cmake -S . -B build -DCMAKE_BUILD_TYPE=debug -DWITH_DOCS=OFF -DWITH_TESTS=OFF -DWITH_TESTS_UNIT=ON -DWITH_TESTS_INTEGRATION=ON && cmake --build build -j"$(nproc)") > /tmp/bpf-build.log 2>&1; echo exit $?; tail -40 /tmp/bpf-build.log
```

Output:

```
ls: cannot access '../bpfilter-bug-to-test': No such file or directory
Preparing worktree (detached HEAD c39edad)
HEAD is now at c39edad lib: check the maps restored from bpffs
# Usual build folder
/build/

# Nix
result*

# IDE configuration folder
.zed
.vscode

# Cache folders and artifacts
*.pyc
__pycache__
.cache
.clangd
.stack-pr.cfg

# Local Claude instructions
CLAUDE.local.md
exit 0
[ 44%] Building C object src/libbpfilter/CMakeFiles/libbpfilter.dir/rule.c.o
[ 44%] Building C object src/libbpfilter/CMakeFiles/libbpfilter.dir/set.c.o
[ 46%] Building C object src/libbpfilter/CMakeFiles/libbpfilter.dir/state.c.o
[ 48%] Building C object src/libbpfilter/CMakeFiles/libbpfilter.dir/verdict.c.o
[ 51%] Building C object src/libbpfilter/CMakeFiles/libbpfilter.dir/version.c.o
[ 51%] Building C object src/libbpfilter/CMakeFiles/libbpfilter.dir/cgen/cgroup_skb.c.o
[ 53%] Building C object src/libbpfilter/CMakeFiles/libbpfilter.dir/cgen/cgroup_sock_addr.c.o
[ 55%] Building C object src/libbpfilter/CMakeFiles/libbpfilter.dir/cgen/dump.c.o
[ 55%] Building C object src/libbpfilter/CMakeFiles/libbpfilter.dir/cgen/fixup.c.o
[ 57%] Building C object src/libbpfilter/CMakeFiles/libbpfilter.dir/cgen/handle.c.o
[ 60%] Building C object src/libbpfilter/CMakeFiles/libbpfilter.dir/cgen/jmp.c.o
[ 60%] Building C object src/libbpfilter/CMakeFiles/libbpfilter.dir/cgen/matcher/cmp.c.o
[ 62%] Building C object src/libbpfilter/CMakeFiles/libbpfilter.dir/cgen/matcher/meta.c.o
[ 64%] Building C object src/libbpfilter/CMakeFiles/libbpfilter.dir/cgen/matcher/set.c.o
[ 66%] Building C object src/libbpfilter/CMakeFiles/libbpfilter.dir/cgen/nf.c.o
[ 66%] Building C object src/libbpfilter/CMakeFiles/libbpfilter.dir/cgen/packet.c.o
[ 68%] Building C object src/libbpfilter/CMakeFiles/libbpfilter.dir/cgen/printer.c.o
[ 71%] Building C object src/libbpfilter/CMakeFiles/libbpfilter.dir/cgen/codegen.c.o
[ 71%] Building C object src/libbpfilter/CMakeFiles/libbpfilter.dir/cgen/prog/link.c.o
[ 73%] Building C object src/libbpfilter/CMakeFiles/libbpfilter.dir/cgen/prog/map.c.o
[ 75%] Building C object src/libbpfilter/CMakeFiles/libbpfilter.dir/cgen/stub.c.o
[ 77%] Building C object src/libbpfilter/CMakeFiles/libbpfilter.dir/cgen/swich.c.o
[ 77%] Building C object src/libbpfilter/CMakeFiles/libbpfilter.dir/cgen/tc.c.o
[ 80%] Building C object src/libbpfilter/CMakeFiles/libbpfilter.dir/cgen/xdp.c.o
[ 82%] Building C object src/libbpfilter/CMakeFiles/libbpfilter.dir/__/external/mpack.c.o
[ 82%] Building C object src/libbpfilter/CMakeFiles/libbpfilter.dir/__/external/disasm.c.o
[ 84%] Linking C shared library ../../output/lib/libbpfilter.so
[ 84%] Built target libbpfilter
[ 84%] Generate the Bison parser
[ 86%] Generate the Flex lexer
[ 88%] Building C object src/bfcli/CMakeFiles/bfcli.dir/chain.c.o
[ 88%] Building C object src/bfcli/CMakeFiles/bfcli.dir/main.c.o
[ 91%] Building C object src/bfcli/CMakeFiles/bfcli.dir/helper.c.o
[ 93%] Building C object src/bfcli/CMakeFiles/bfcli.dir/opts.c.o
[ 93%] Building C object src/bfcli/CMakeFiles/bfcli.dir/print.c.o
[ 95%] Building C object src/bfcli/CMakeFiles/bfcli.dir/ruleset.c.o
[ 97%] Building C object src/bfcli/CMakeFiles/bfcli.dir/generated/parser.c.o
[100%] Building C object src/bfcli/CMakeFiles/bfcli.dir/generated/lexer.c.o
[100%] Linking C executable ../../output/sbin/bfcli
[100%] Built target bfcli
```

</details>

<details><summary>Bash: Run existing unit and integration tests</summary>

```bash
cd /demo/bpfilter-bug-to-test
ctest --test-dir build -L 'unit|integration' --output-on-failure 2>&1 | tail -70
sed -n 120,165p tests/unit/libbpfilter/core/vector.c; ls build/src/libbpfilter/include -R | head; ls -la tests/integration
```

Output:

```
      Start 28: build.unit
 1/31 Test #28: build.unit .......................   Passed    7.18 sec
      Start  1: unit.libbpfilter.bpf
 2/31 Test  #1: unit.libbpfilter.bpf .............   Passed    0.08 sec
      Start  2: unit.libbpfilter.btf
 3/31 Test  #2: unit.libbpfilter.btf .............   Passed    0.23 sec
      Start  3: unit.libbpfilter.cgen.codegen
 4/31 Test  #3: unit.libbpfilter.cgen.codegen ....   Passed    0.05 sec
      Start  4: unit.libbpfilter.cgen.handle
 5/31 Test  #4: unit.libbpfilter.cgen.handle .....   Passed    0.02 sec
      Start  5: unit.libbpfilter.cgen.prog.map
 6/31 Test  #5: unit.libbpfilter.cgen.prog.map ...   Passed    0.02 sec
      Start  6: unit.libbpfilter.chain
 7/31 Test  #6: unit.libbpfilter.chain ...........   Passed    0.02 sec
      Start  7: unit.libbpfilter.api
 8/31 Test  #7: unit.libbpfilter.api .............   Passed    0.29 sec
      Start  8: unit.libbpfilter.counter
 9/31 Test  #8: unit.libbpfilter.counter .........   Passed    0.02 sec
      Start  9: unit.libbpfilter.ctx
10/31 Test  #9: unit.libbpfilter.ctx .............   Passed    0.17 sec
      Start 10: unit.libbpfilter.dump
11/31 Test #10: unit.libbpfilter.dump ............   Passed    0.02 sec
      Start 11: unit.libbpfilter.flavor
12/31 Test #11: unit.libbpfilter.flavor ..........   Passed    0.02 sec
      Start 12: unit.libbpfilter.helper
13/31 Test #12: unit.libbpfilter.helper ..........   Passed    0.02 sec
      Start 13: unit.libbpfilter.hook
14/31 Test #13: unit.libbpfilter.hook ............   Passed    0.02 sec
      Start 14: unit.libbpfilter.if
15/31 Test #14: unit.libbpfilter.if ..............   Passed    0.02 sec
      Start 15: unit.libbpfilter.io
16/31 Test #15: unit.libbpfilter.io ..............   Passed    0.02 sec
      Start 16: unit.libbpfilter.core.hashset
17/31 Test #16: unit.libbpfilter.core.hashset ....   Passed    0.02 sec
      Start 17: unit.libbpfilter.core.list
18/31 Test #17: unit.libbpfilter.core.list .......   Passed    0.02 sec
      Start 18: unit.libbpfilter.core.lock
19/31 Test #18: unit.libbpfilter.core.lock .......   Passed    0.56 sec
      Start 19: unit.libbpfilter.core.vector
20/31 Test #19: unit.libbpfilter.core.vector .....   Passed    0.02 sec
      Start 20: unit.libbpfilter.logger
21/31 Test #20: unit.libbpfilter.logger ..........   Passed    0.02 sec
      Start 21: unit.libbpfilter.matcher
22/31 Test #21: unit.libbpfilter.matcher .........   Passed    0.02 sec
      Start 22: unit.libbpfilter.pack
23/31 Test #22: unit.libbpfilter.pack ............   Passed    0.02 sec
      Start 23: unit.libbpfilter.rule
24/31 Test #23: unit.libbpfilter.rule ............   Passed    0.02 sec
      Start 24: unit.libbpfilter.set
25/31 Test #24: unit.libbpfilter.set .............   Passed    0.02 sec
      Start 25: unit.libbpfilter.state
26/31 Test #25: unit.libbpfilter.state ...........   Passed    0.09 sec
      Start 26: unit.libbpfilter.verdict
27/31 Test #26: unit.libbpfilter.verdict .........   Passed    0.02 sec
      Start 27: unit.libbpfilter.version
28/31 Test #27: unit.libbpfilter.version .........   Passed    0.02 sec
      Start 31: build.integration
29/31 Test #31: build.integration ................   Passed    0.10 sec
      Start 29: integration.pedantic.c
30/31 Test #29: integration.pedantic.c ...........   Passed    0.13 sec
      Start 30: integration.pedantic.cpp
31/31 Test #30: integration.pedantic.cpp .........   Passed    0.26 sec

100% tests passed, 0 tests failed out of 31

Label Time Summary:
integration    =   0.49 sec*proc (3 tests)
unit           =   9.02 sec*proc (28 tests)

Total Test time (real) =   9.53 sec
    // Remove first element: [0,1,3] -> [1,3]
    assert_ok(bf_vector_remove(&vec, 0));
    assert_int_equal(vec.size, 2);
    assert_int_equal(*(int *)bf_vector_get(&vec, 0), 1);
    assert_int_equal(*(int *)bf_vector_get(&vec, 1), 3);

    // Out of bounds
    assert_err(bf_vector_remove(&vec, 2));
    assert_err(bf_vector_remove(&vec, 99));
}

static void foreach(void **state)
{
    _clean_bf_vector_ bf_vector vec = bf_vector_default(sizeof(int));
    int expected = 0;
    int count = 0;

    (void)state;

    // Iterating over an empty vector is a no-op.
    bf_vector_foreach (&vec, elem0) {
        (void)elem0;
        ++count;
    }
    assert_int_equal(count, 0);

    for (int i = 0; i < 50; ++i)
        assert_ok(bf_vector_add(&vec, &i));

    bf_vector_foreach (&vec, elem) {
        assert_int_equal(*(int *)elem, expected);
        ++expected;
    }

    assert_int_equal(expected, 50);
}

static void reserve(void **state)
{
    _clean_bf_vector_ bf_vector vec = bf_vector_default(sizeof(int));

    (void)state;

    // Initial capacity should be 0 and data NULL.
    assert_int_equal(vec.cap, 0);
    assert_null(vec.data);
build/src/libbpfilter/include:
bpfilter
cgen

build/src/libbpfilter/include/bpfilter:
version.h

build/src/libbpfilter/include/cgen:
rawstubs.h
total 20
drwxrwxr-x  2 codespace codespace 4096 Dec 30 00:11 .
drwxrwxr-x 10 codespace codespace 4096 Dec 30 00:11 ..
-rw-rw-r--  1 codespace codespace 1021 Dec 30 00:11 CMakeLists.txt
-rwxrwxr-x  1 codespace codespace  900 Dec 30 00:11 pedantic_c.sh
-rwxrwxr-x  1 codespace codespace  923 Dec 30 00:11 pedantic_cpp.sh
```

</details>

<details><summary>Bash: Compile a macro call site with each set of flags from the issue, three times</summary>

```bash
cd /demo/bpfilter-bug-to-test
mkdir -p /tmp/bpf-509 && cat > /tmp/bpf-509/call.c <<'E'
#include <bpfilter/core/vector.h>

int main(void)
{
    bf_vector vec = bf_vector_default(sizeof(int));

    bf_vector_foreach (&vec, elem) {
        (void)elem;
    }

    return 0;
}
E
for flags in "-pedantic -std=c17" "-pedantic-errors -std=c17 -Werror"; do for i in 1 2 3; do echo "### [$flags] run $i"; LC_ALL=C gcc $flags -Isrc/libbpfilter/include -c -o /dev/null /tmp/bpf-509/call.c; echo "exit $?"; done; done 2>&1
```

Output:

```
### [-pedantic -std=c17] run 1
In file included from /tmp/bpf-509/call.c:1:
/tmp/bpf-509/call.c: In function 'main':
src/libbpfilter/include/bpfilter/core/vector.h:65:40: warning: pointer of type 'void *' used in arithmetic [-Wpointer-arith]
   65 |                            (vec)->data + ((vec)->size * (vec)->elem_size) :    \
      |                                        ^
/tmp/bpf-509/call.c:7:5: note: in expansion of macro 'bf_vector_foreach'
    7 |     bf_vector_foreach (&vec, elem) {
      |     ^~~~~~~~~~~~~~~~~
src/libbpfilter/include/bpfilter/core/vector.h:67:52: warning: pointer of type 'void *' used in arithmetic [-Wpointer-arith]
   67 |          (elem) && (elem) < __end; (elem) = (elem) + (vec)->elem_size)
      |                                                    ^
/tmp/bpf-509/call.c:7:5: note: in expansion of macro 'bf_vector_foreach'
    7 |     bf_vector_foreach (&vec, elem) {
      |     ^~~~~~~~~~~~~~~~~
exit 0
### [-pedantic -std=c17] run 2
In file included from /tmp/bpf-509/call.c:1:
/tmp/bpf-509/call.c: In function 'main':
src/libbpfilter/include/bpfilter/core/vector.h:65:40: warning: pointer of type 'void *' used in arithmetic [-Wpointer-arith]
   65 |                            (vec)->data + ((vec)->size * (vec)->elem_size) :    \
      |                                        ^
/tmp/bpf-509/call.c:7:5: note: in expansion of macro 'bf_vector_foreach'
    7 |     bf_vector_foreach (&vec, elem) {
      |     ^~~~~~~~~~~~~~~~~
src/libbpfilter/include/bpfilter/core/vector.h:67:52: warning: pointer of type 'void *' used in arithmetic [-Wpointer-arith]
   67 |          (elem) && (elem) < __end; (elem) = (elem) + (vec)->elem_size)
      |                                                    ^
/tmp/bpf-509/call.c:7:5: note: in expansion of macro 'bf_vector_foreach'
    7 |     bf_vector_foreach (&vec, elem) {
      |     ^~~~~~~~~~~~~~~~~
exit 0
### [-pedantic -std=c17] run 3
In file included from /tmp/bpf-509/call.c:1:
/tmp/bpf-509/call.c: In function 'main':
src/libbpfilter/include/bpfilter/core/vector.h:65:40: warning: pointer of type 'void *' used in arithmetic [-Wpointer-arith]
   65 |                            (vec)->data + ((vec)->size * (vec)->elem_size) :    \
      |                                        ^
/tmp/bpf-509/call.c:7:5: note: in expansion of macro 'bf_vector_foreach'
    7 |     bf_vector_foreach (&vec, elem) {
      |     ^~~~~~~~~~~~~~~~~
src/libbpfilter/include/bpfilter/core/vector.h:67:52: warning: pointer of type 'void *' used in arithmetic [-Wpointer-arith]
   67 |          (elem) && (elem) < __end; (elem) = (elem) + (vec)->elem_size)
      |                                                    ^
/tmp/bpf-509/call.c:7:5: note: in expansion of macro 'bf_vector_foreach'
    7 |     bf_vector_foreach (&vec, elem) {
      |     ^~~~~~~~~~~~~~~~~
exit 0
### [-pedantic-errors -std=c17 -Werror] run 1
In file included from /tmp/bpf-509/call.c:1:
/tmp/bpf-509/call.c: In function 'main':
src/libbpfilter/include/bpfilter/core/vector.h:65:40: error: pointer of type 'void *' used in arithmetic [-Wpointer-arith]
   65 |                            (vec)->data + ((vec)->size * (vec)->elem_size) :    \
      |                                        ^
/tmp/bpf-509/call.c:7:5: note: in expansion of macro 'bf_vector_foreach'
    7 |     bf_vector_foreach (&vec, elem) {
      |     ^~~~~~~~~~~~~~~~~
src/libbpfilter/include/bpfilter/core/vector.h:67:52: error: pointer of type 'void *' used in arithmetic [-Wpointer-arith]
   67 |          (elem) && (elem) < __end; (elem) = (elem) + (vec)->elem_size)
      |                                                    ^
/tmp/bpf-509/call.c:7:5: note: in expansion of macro 'bf_vector_foreach'
    7 |     bf_vector_foreach (&vec, elem) {
      |     ^~~~~~~~~~~~~~~~~
exit 1
### [-pedantic-errors -std=c17 -Werror] run 2
In file included from /tmp/bpf-509/call.c:1:
/tmp/bpf-509/call.c: In function 'main':
src/libbpfilter/include/bpfilter/core/vector.h:65:40: error: pointer of type 'void *' used in arithmetic [-Wpointer-arith]
   65 |                            (vec)->data + ((vec)->size * (vec)->elem_size) :    \
      |                                        ^
/tmp/bpf-509/call.c:7:5: note: in expansion of macro 'bf_vector_foreach'
    7 |     bf_vector_foreach (&vec, elem) {
      |     ^~~~~~~~~~~~~~~~~
src/libbpfilter/include/bpfilter/core/vector.h:67:52: error: pointer of type 'void *' used in arithmetic [-Wpointer-arith]
   67 |          (elem) && (elem) < __end; (elem) = (elem) + (vec)->elem_size)
      |                                                    ^
/tmp/bpf-509/call.c:7:5: note: in expansion of macro 'bf_vector_foreach'
    7 |     bf_vector_foreach (&vec, elem) {
      |     ^~~~~~~~~~~~~~~~~
exit 1
### [-pedantic-errors -std=c17 -Werror] run 3
In file included from /tmp/bpf-509/call.c:1:
/tmp/bpf-509/call.c: In function 'main':
src/libbpfilter/include/bpfilter/core/vector.h:65:40: error: pointer of type 'void *' used in arithmetic [-Wpointer-arith]
   65 |                            (vec)->data + ((vec)->size * (vec)->elem_size) :    \
      |                                        ^
/tmp/bpf-509/call.c:7:5: note: in expansion of macro 'bf_vector_foreach'
    7 |     bf_vector_foreach (&vec, elem) {
      |     ^~~~~~~~~~~~~~~~~
src/libbpfilter/include/bpfilter/core/vector.h:67:52: error: pointer of type 'void *' used in arithmetic [-Wpointer-arith]
   67 |          (elem) && (elem) < __end; (elem) = (elem) + (vec)->elem_size)
      |                                                    ^
/tmp/bpf-509/call.c:7:5: note: in expansion of macro 'bf_vector_foreach'
    7 |     bf_vector_foreach (&vec, elem) {
      |     ^~~~~~~~~~~~~~~~~
exit 1
```

</details>

<details><summary>Bash: Add the test, register it, check the pin and rerun existing tests</summary>

```bash
cd /demo/bpfilter-bug-to-test
cat > tests/integration/pedantic_c_vector_foreach.sh <<'E'
#!/usr/bin/env bash
# Copyright (c) Meta Platforms, Inc. and affiliates.

# pedantic_c.sh includes the public headers, but a macro is only compiled where
# it is used: call bf_vector_foreach() as a downstream project would.

set -eux
set -o pipefail

_GEN_INC_DIR=${GEN_INC_DIR:?}
_LIB_INC_DIR=${LIB_INC_DIR:?}

gcc -x c -I"${_LIB_INC_DIR}" -I"${_GEN_INC_DIR}" -pedantic-errors -std=c17 -Werror -c -o /dev/null - << 'EOF'
#include <bpfilter/core/vector.h>

int main(void)
{
    bf_vector vec = bf_vector_default(sizeof(int));

    bf_vector_foreach (&vec, elem) {
        (void)elem;
    }

    return 0;
}
EOF
E
chmod +x tests/integration/pedantic_c_vector_foreach.sh
python3 - <<'E'
p='tests/integration/CMakeLists.txt'
s=open(p).read()
a='add_test(NAME "integration.pedantic.cpp"'
new='''add_test(NAME "integration.pedantic.c_vector_foreach"
    COMMAND ${CMAKE_CURRENT_SOURCE_DIR}/pedantic_c_vector_foreach.sh
)

set_tests_properties("integration.pedantic.c_vector_foreach" PROPERTIES
    LABELS "integration"
    ENVIRONMENT "LIB_INC_DIR=${CMAKE_SOURCE_DIR}/src/libbpfilter/include;GEN_INC_DIR=${lib_gen_inc_dir}/include"
)

'''
assert s.count(a)==1
open(p,'w').write(s.replace(a,new+a))
E
cmake -S . -B build > /tmp/bpf-509/reconf.log 2>&1; echo reconf $?
CMD="LC_ALL=C ctest --test-dir build -R '^integration\.pedantic\.c_vector_foreach\$' --output-on-failure"
echo "$CMD"; bash -c "$CMD"; echo "exit $?"
bash ~/demos/plugin-8/skills/bug-to-test/scripts/check-pin.sh --worktree "$PWD" --base c39edadc55735e3ca5b8e23459a8619eaf0ae857 --command "$CMD" --symptom "error: pointer of type 'void *' used in arithmetic" --test-file tests/integration/pedantic_c_vector_foreach.sh --test-file tests/integration/CMakeLists.txt; echo "verdict exit $?"
ctest --test-dir build -L 'unit|integration' 2>&1 | tail -14
git status --short; git diff; git -C ../bpfilter status --short; gcc --version | head -1; cmake --version | head -1
```

Output:

```
reconf 0
LC_ALL=C ctest --test-dir build -R '^integration\.pedantic\.c_vector_foreach$' --output-on-failure
Internal ctest changing into directory: /demo/bpfilter-bug-to-test/build
Test project /demo/bpfilter-bug-to-test/build
    Start 32: build.integration
1/2 Test #32: build.integration .......................   Passed    0.12 sec
    Start 30: integration.pedantic.c_vector_foreach
2/2 Test #30: integration.pedantic.c_vector_foreach ...***Failed    0.01 sec
+ set -o pipefail
+ _GEN_INC_DIR=/demo/bpfilter-bug-to-test/build/src/libbpfilter/include
+ _LIB_INC_DIR=/demo/bpfilter-bug-to-test/src/libbpfilter/include
+ gcc -x c -I/demo/bpfilter-bug-to-test/src/libbpfilter/include -I/demo/bpfilter-bug-to-test/build/src/libbpfilter/include -pedantic-errors -std=c17 -Werror -c -o /dev/null -
In file included from <stdin>:1:
<stdin>: In function 'main':
/demo/bpfilter-bug-to-test/src/libbpfilter/include/bpfilter/core/vector.h:65:40: error: pointer of type 'void *' used in arithmetic [-Wpointer-arith]
   65 |                            (vec)->data + ((vec)->size * (vec)->elem_size) :    \
      |                                        ^
<stdin>:7:5: note: in expansion of macro 'bf_vector_foreach'
/demo/bpfilter-bug-to-test/src/libbpfilter/include/bpfilter/core/vector.h:67:52: error: pointer of type 'void *' used in arithmetic [-Wpointer-arith]
   67 |          (elem) && (elem) < __end; (elem) = (elem) + (vec)->elem_size)
      |                                                    ^
<stdin>:7:5: note: in expansion of macro 'bf_vector_foreach'


50% tests passed, 1 tests failed out of 2

Label Time Summary:
integration    =   0.13 sec*proc (2 tests)

Total Test time (real) =   0.13 sec

The following tests FAILED:
	 30 - integration.pedantic.c_vector_foreach (Failed)
Errors while running CTest
exit 8
accepted: the test failed with the symptom in all 3 runs
verdict exit 0

97% tests passed, 1 tests failed out of 32

Label Time Summary:
integration    =   0.40 sec*proc (4 tests)
unit           =   2.76 sec*proc (28 tests)

Total Test time (real) =   3.17 sec

The following tests FAILED:
	 30 - integration.pedantic.c_vector_foreach (Failed)
Errors while running CTest
Output from these tests are in: /demo/bpfilter-bug-to-test/build/Testing/Temporary/LastTest.log
Use "--rerun-failed --output-on-failure" to re-run the failed cases verbosely.
 M tests/integration/CMakeLists.txt
?? tests/integration/pedantic_c_vector_foreach.sh
diff --git a/tests/integration/CMakeLists.txt b/tests/integration/CMakeLists.txt
index d63c836..78b6740 100644
--- a/tests/integration/CMakeLists.txt
+++ b/tests/integration/CMakeLists.txt
@@ -12,6 +12,15 @@ set_tests_properties("integration.pedantic.c" PROPERTIES
     ENVIRONMENT "LIB_INC_DIR=${CMAKE_SOURCE_DIR}/src/libbpfilter/include;BUILD_DIR=${CMAKE_BINARY_DIR};GEN_INC_DIR=${lib_gen_inc_dir}/include"
 )
 
+add_test(NAME "integration.pedantic.c_vector_foreach"
+    COMMAND ${CMAKE_CURRENT_SOURCE_DIR}/pedantic_c_vector_foreach.sh
+)
+
+set_tests_properties("integration.pedantic.c_vector_foreach" PROPERTIES
+    LABELS "integration"
+    ENVIRONMENT "LIB_INC_DIR=${CMAKE_SOURCE_DIR}/src/libbpfilter/include;GEN_INC_DIR=${lib_gen_inc_dir}/include"
+)
+
 add_test(NAME "integration.pedantic.cpp"
     COMMAND ${CMAKE_CURRENT_SOURCE_DIR}/pedantic_cpp.sh
 )
gcc (Ubuntu 13.3.0-6ubuntu2~24.04.1) 13.3.0
cmake version 3.28.3
```

</details>

**Pinned**: any use of the public `bf_vector_foreach` macro fails to compile under `-pedantic-errors -std=c17 -Werror`, because the macro does arithmetic on `void *`. One of the issue's two flag sets doesn't produce an error here (see **Other triggers**).

**Commit**: `c39edadc55735e3ca5b8e23459a8619eaf0ae857`

**Worktree**: `/demo/bpfilter-bug-to-test`, with these uncommitted changes:
- `tests/integration/pedantic_c_vector_foreach.sh` (new)
- `tests/integration/CMakeLists.txt` (registers the test)

**Commands** (run from the worktree)
- **Build**, from `doc/developers/build.rst`: I limited it to the unit and integration tests, using the options that file documents.
  ```bash
  cmake -S . -B build -DCMAKE_BUILD_TYPE=debug -DWITH_DOCS=OFF -DWITH_TESTS=OFF -DWITH_TESTS_UNIT=ON -DWITH_TESTS_INTEGRATION=ON
  cmake --build build -j"$(nproc)"
  ```
- **Test**, based on `doc/developers/tests.rst` (`-R`) and `.github/workflows/ci.yaml` (`-L`):
  ```bash
  ctest --test-dir build -L 'unit|integration' --output-on-failure
  ```

**Reproduction**: I compiled a small file that includes `<bpfilter/core/vector.h>` and loops over a vector with the macro. It failed in 3 of 3 runs with exit code 1:
```
$ LC_ALL=C gcc -pedantic-errors -std=c17 -Werror -Isrc/libbpfilter/include -c -o /dev/null /tmp/bpf-509/call.c
src/libbpfilter/include/bpfilter/core/vector.h:65:40: error: pointer of type 'void *' used in arithmetic [-Wpointer-arith]
src/libbpfilter/include/bpfilter/core/vector.h:67:52: error: pointer of type 'void *' used in arithmetic [-Wpointer-arith]
```
This is an excerpt: I left out the source context and macro notes.

**Pins**: `integration.pedantic.c_vector_foreach`
- **Issue's words**: "performs pointer arithmetic on `void *`", and "any call site under those flags will fail"
- **Command**:
  ```bash
  LC_ALL=C ctest --test-dir build -R '^integration\.pedantic\.c_vector_foreach$' --output-on-failure
  ```
- **Failure output**:
  ```
  /demo/bpfilter-bug-to-test/src/libbpfilter/include/bpfilter/core/vector.h:65:40: error: pointer of type 'void *' used in arithmetic [-Wpointer-arith]
     65 |                            (vec)->data + ((vec)->size * (vec)->elem_size) :    \
        |                                        ^
  <stdin>:7:5: note: in expansion of macro 'bf_vector_foreach'
  /demo/bpfilter-bug-to-test/src/libbpfilter/include/bpfilter/core/vector.h:67:52: error: pointer of type 'void *' used in arithmetic [-Wpointer-arith]
     67 |          (elem) && (elem) < __end; (elem) = (elem) + (vec)->elem_size)
        |                                                    ^
  <stdin>:7:5: note: in expansion of macro 'bf_vector_foreach'
  ```
- **Symptom text**: `error: pointer of type 'void *' used in arithmetic`
- **Verdict**: `accepted: the test failed with the symptom in all 3 runs`

**Other triggers**: `-pedantic -std=c17` was **not reproduced** as a compile error. The issue says it "will get a compile error", but in 3 of 3 runs GCC only warned and exited 0, so I wrote no test for it.
```
$ LC_ALL=C gcc -pedantic -std=c17 -Isrc/libbpfilter/include -c -o /dev/null /tmp/bpf-509/call.c
src/libbpfilter/include/bpfilter/core/vector.h:65:40: warning: pointer of type 'void *' used in arithmetic [-Wpointer-arith]
src/libbpfilter/include/bpfilter/core/vector.h:67:52: warning: pointer of type 'void *' used in arithmetic [-Wpointer-arith]
```
This is also an excerpt. I ran it on Ubuntu 24.04.5 with kernel 6.8.0-1073-azure and GCC 13.3.0. The issue doesn't give an operating system, compiler or version, and the compiler matters here.

**Guards**: none added. The existing `integration.pedantic.c` already covers the issue's point that including the headers without using the macro compiles, and it still passes.

**Existing failures**: none. All 31 unit and integration entries passed before the change, and they still pass with the new test as the only failure. I didn't run the end-to-end, fuzzing, check or benchmark suites.

**Instructions in the issue**: none found.

**Clean up** (this also deletes the new test and the build output):
```bash
git -C /demo/bpfilter worktree remove --force /demo/bpfilter-bug-to-test
rm -rf /tmp/bpf-509 /tmp/bpf-build.log
```
