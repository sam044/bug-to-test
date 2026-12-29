# `/bug-to-test:bug-to-test issue.md jscodeshift`

Model `claude-opus-5-6`, Claude Code 2.1.358, 2026-12-29. 9 turns, 99 seconds, $0.39. Open a step to see its command and output.

<details><summary>Bash: Read the issue and inspect the checkout</summary>

```bash
cat issue.md; echo; echo ----; ls -la . jscodeshift; git -C jscodeshift status | head; git -C jscodeshift remote -v; git -C jscodeshift log -3 --format='%H %ad %s'; git -C jscodeshift branch -a; git -C jscodeshift ls-remote --symref origin HEAD
```

Output:

````
# Problems with `renameTo` and block scope

ES6 Block scoping seems to be broken in `renameTo`.

Repro:
```
jscodeshift: 0.5.0
 - babel: 6.26.3
 - babylon: 7.0.0-beta.47
 - flow: 0.73.0
 - recast: 0.14.7
```

Transform:
```js
module.exports = function transform(file, api, options) {
  const j = api.jscodeshift
  const root = j(file.source)

  let first = true
  root.find(j.VariableDeclarator)
    .filter((path) => {let res = first; first = false; return res}) // select only first declarator
    .forEach((path) => {
      console.log('have path') // check we have exactly one
    })
    .renameTo('baz')

  return root.toSource()
}
```

Input:
```js
const x = 42
{
  const x = 47
  console.log(x)
}
console.log(x)
```

Output:
```js
const baz = 42
{
  const baz = 47
  console.log(baz)
}
console.log(baz)
```

Expected output:
```js
const baz = 42
{
  const x = 47
  console.log(x)
}
console.log(baz)
```

----
.:
total 16
drwxrwxr-x  3 codespace codespace 4096 Dec 29 11:48 .
drwxrwxr-x  4 codespace codespace 4096 Dec 29 11:48 ..
-rw-rw-r--  1 codespace codespace  910 Dec 29 11:48 issue.md
drwxrwxr-x 12 codespace codespace 4096 Dec 29 11:48 jscodeshift

jscodeshift:
total 348
drwxrwxr-x 12 codespace codespace   4096 Dec 29 11:48 .
drwxrwxr-x  3 codespace codespace   4096 Dec 29 11:48 ..
drwxrwxr-x  2 codespace codespace   4096 Dec 29 11:48 .changeset
-rw-rw-r--  1 codespace codespace    131 Dec 29 11:48 .editorconfig
-rw-rw-r--  1 codespace codespace     40 Dec 29 11:48 .eslintignore
-rw-rw-r--  1 codespace codespace    315 Dec 29 11:48 .eslintrc
drwxrwxr-x  7 codespace codespace   4096 Dec 29 11:48 .git
-rw-rw-r--  1 codespace codespace     26 Dec 29 11:48 .gitattributes
drwxrwxr-x  3 codespace codespace   4096 Dec 29 11:48 .github
-rw-rw-r--  1 codespace codespace     20 Dec 29 11:48 .gitignore
-rw-rw-r--  1 codespace codespace      8 Dec 29 11:48 .node-version
-rw-rw-r--  1 codespace codespace    113 Dec 29 11:48 .npmignore
-rw-rw-r--  1 codespace codespace  10523 Dec 29 11:48 CHANGELOG.md
-rw-rw-r--  1 codespace codespace    249 Dec 29 11:48 CODE_OF_CONDUCT.md
-rw-rw-r--  1 codespace codespace   1658 Dec 29 11:48 CONTRIBUTING.md
-rw-rw-r--  1 codespace codespace   1086 Dec 29 11:48 LICENSE
-rw-rw-r--  1 codespace codespace  24513 Dec 29 11:48 README.md
drwxrwxr-x  3 codespace codespace   4096 Dec 29 11:48 bin
-rw-rw-r--  1 codespace codespace    231 Dec 29 11:48 index.js
-rw-rw-r--  1 codespace codespace 220737 Dec 29 11:48 package-lock.json
-rw-rw-r--  1 codespace codespace   1874 Dec 29 11:48 package.json
drwxrwxr-x  3 codespace codespace   4096 Dec 29 11:48 parser
drwxrwxr-x  2 codespace codespace   4096 Dec 29 11:48 recipes
drwxrwxr-x  4 codespace codespace   4096 Dec 29 11:48 sample
drwxrwxr-x  6 codespace codespace   4096 Dec 29 11:48 src
drwxrwxr-x  2 codespace codespace   4096 Dec 29 11:48 utils
drwxrwxr-x  5 codespace codespace   4096 Dec 29 11:48 website
On branch main
Your branch is up to date with 'origin/main'.

nothing to commit, working tree clean
origin	https://github.com/meta/jscodeshift (fetch)
origin	https://github.com/meta/jscodeshift (push)
e44815232acb1ef312dfc144dcbc44e2c94a0d7c Mon Dec 7 15:43:52 2026 -0800 Switch to npm to allow Changesets to use Trusted Publishing
a2590a1faa16733a7001f872a1704ecf53cf3a91 Mon Dec 7 22:35:45 2026 +0000 Version Packages
7a8606bc7dc61d94e5cf4f1269561bbaf6f81f0a Mon Oct 19 13:00:26 2026 +0530 Fix negated ignore patterns making jscodeshift ignore every file
* main
  remotes/origin/Daniel15-patch-1
  remotes/origin/Daniel15-patch-2
  remotes/origin/GitIgnoreFlagIgnores
  remotes/origin/HEAD -> origin/main
  remotes/origin/changeset-release/main
  remotes/origin/dependabot/npm_and_yarn/baseline-browser-mapping-2.11.22
  remotes/origin/dependabot/npm_and_yarn/brace-expansion-1.1.21
  remotes/origin/dependabot/npm_and_yarn/browserslist-4.28.9
  remotes/origin/dependabot/npm_and_yarn/cross-spawn-7.1.2
  remotes/origin/dependabot/npm_and_yarn/flatted-3.4.2
  remotes/origin/dependabot/npm_and_yarn/js-yaml-3.15.3
  remotes/origin/dependabot/npm_and_yarn/linkify-it-5.0.2
  remotes/origin/dependabot/npm_and_yarn/markdown-it-14.3.3
  remotes/origin/dependabot/npm_and_yarn/minimatch-3.1.5
  remotes/origin/dependabot/npm_and_yarn/picomatch-2.3.2
  remotes/origin/dependabot/npm_and_yarn/semver-7.8.6
  remotes/origin/dependabot/npm_and_yarn/tmp-0.2.6
  remotes/origin/dependabot/npm_and_yarn/website/astro-7.4.7
  remotes/origin/dependabot/npm_and_yarn/website/browserslist-4.28.9
  remotes/origin/dependabot/npm_and_yarn/website/devalue-5.9.4
  remotes/origin/dependabot/npm_and_yarn/website/diff-5.2.2
  remotes/origin/dependabot/npm_and_yarn/website/http-cache-semantics-4.3.0
  remotes/origin/dependabot/npm_and_yarn/website/js-yaml-3.15.3
  remotes/origin/dependabot/npm_and_yarn/website/nanoid-3.3.18
  remotes/origin/dependabot/npm_and_yarn/website/postcss-8.5.26
  remotes/origin/dependabot/npm_and_yarn/website/postcss-selector-parser-6.1.6
  remotes/origin/dependabot/npm_and_yarn/website/rollup-4.59.0
  remotes/origin/dependabot/npm_and_yarn/website/semver-6.3.2
  remotes/origin/dependabot/npm_and_yarn/website/source-map-js-1.2.2
  remotes/origin/main
ref: refs/heads/main	HEAD
e44815232acb1ef312dfc144dcbc44e2c94a0d7c	HEAD
````

</details>

> **Notice:** PreToolUse:Bash says: Building and testing a project runs its code on your machine. If you do not trust this project, stop here and use a container.

<details><summary>Bash: Confirm base commit and read CI, docs and build files</summary>

```bash
cd jscodeshift; B=e44815232acb1ef312dfc144dcbc44e2c94a0d7c; git fetch origin main 2>&1; git rev-parse FETCH_HEAD; git ls-tree -r --name-only $B .github .changeset; for f in $(git ls-tree -r --name-only $B .github/workflows) package.json CONTRIBUTING.md .gitignore .node-version; do echo "=== $f"; git show $B:$f; done; node -v; npm -v; uname -a; ls ..; git show $B:README.md | grep -n -i -A8 'renameTo\|npm\|yarn'
```

Output:

````
From https://github.com/meta/jscodeshift
 * branch            main       -> FETCH_HEAD
e44815232acb1ef312dfc144dcbc44e2c94a0d7c
.changeset/README.md
.changeset/config.json
.github/workflows/cr.yml
.github/workflows/pull_request.yml
.github/workflows/push.yml
.github/workflows/test.yml
=== .github/workflows/cr.yml
name: Continuous Releases

on:
  push:
  pull_request:

jobs:
  build:
    runs-on: ubuntu-latest

    steps:
      - uses: actions/checkout@v7
      - uses: actions/setup-node@v7
        with:
          node-version: 24
          cache: npm
      - name: Install dependencies
        run: npm ci
      - name: Preview
        run: npx pkg-pr-new@0.0.24 publish --compact
=== .github/workflows/pull_request.yml
name: pull_request

on:
  pull_request:
    branches: [main]

jobs:
  call-test:
    uses: ./.github/workflows/test.yml
=== .github/workflows/push.yml
name: push

on:
  push:
    branches: [main]

permissions: {}

concurrency:
  group: ${{ github.workflow }}-${{ github.ref }}

jobs:
  call-test:
    permissions:
      contents: read
    uses: ./.github/workflows/test.yml

  select-mode:
    needs: call-test
    runs-on: ubuntu-latest
    permissions:
      contents: read
    outputs:
      mode: ${{ steps.select-mode.outputs.mode }}
      publish-plan-artifact-id: ${{ steps.select-mode.outputs.publish-plan-artifact-id }}
    steps:
      - uses: actions/checkout@v7
        with:
          persist-credentials: false
      - uses: actions/setup-node@v7
        with:
          node-version: 24
          package-manager-cache: false
      - run: npm ci --ignore-scripts
      - name: Select Changesets mode
        id: select-mode
        uses: changesets/action/select-mode@ae32849d5ba541f9ae29e40e22a623bc13562f51 # v2.1.2

  version:
    if: needs.select-mode.outputs.mode == 'version'
    needs: select-mode
    runs-on: ubuntu-latest
    permissions:
      contents: write
      pull-requests: write
    steps:
      - uses: actions/checkout@v7
        with:
          persist-credentials: false
      - uses: actions/setup-node@v7
        with:
          node-version: 24
          package-manager-cache: false
      - run: npm ci --ignore-scripts
      - name: Version packages
        uses: changesets/action/version@ae32849d5ba541f9ae29e40e22a623bc13562f51 # v2.1.2
        with:
          pr-title: Publish <version>
          script: npm run version-packages

  pack:
    if: needs.select-mode.outputs.mode == 'publish'
    needs: select-mode
    runs-on: ubuntu-latest
    permissions:
      contents: read
    outputs:
      pack-dir-artifact-id: ${{ steps.pack.outputs.pack-dir-artifact-id }}
    steps:
      - uses: actions/checkout@v7
        with:
          persist-credentials: false
      - uses: actions/setup-node@v7
        with:
          node-version: 24
          package-manager-cache: false
      - run: npm ci --ignore-scripts
      - name: Pack packages
        id: pack
        uses: changesets/action/pack@ae32849d5ba541f9ae29e40e22a623bc13562f51 # v2.1.2
        with:
          publish-plan-artifact-id: ${{ needs.select-mode.outputs.publish-plan-artifact-id }}

  publish:
    needs: pack
    runs-on: ubuntu-latest
    permissions:
      contents: write
      id-token: write
    steps:
      - uses: actions/checkout@v7
        with:
          persist-credentials: false
      - uses: actions/setup-node@v7
        with:
          node-version: ^24.23.0
          registry-url: https://registry.npmjs.org
          package-manager-cache: false
      - run: npm ci --ignore-scripts
      - name: Publish packages
        uses: changesets/action/publish@ae32849d5ba541f9ae29e40e22a623bc13562f51 # v2.1.2
        with:
          pack-dir-artifact-id: ${{ needs.pack.outputs.pack-dir-artifact-id }}
=== .github/workflows/test.yml
name: test

on:
  workflow_call:

jobs:
  build:
    runs-on: ubuntu-latest

    strategy:
      matrix:
        node-version: [22.x, 24.x, 26.x]

    steps:
      - uses: actions/checkout@v7
      - name: Use Node.js ${{ matrix.node-version }}
        uses: actions/setup-node@v7
        with:
          node-version: ${{ matrix.node-version }}
          cache: npm
      - name: Install dependencies
        run: npm ci
      - name: Run test
        run: npm test
=== package.json
{
  "name": "jscodeshift",
  "version": "17.4.1",
  "description": "A toolkit for JavaScript codemods",
  "repository": {
    "type": "git",
    "url": "git+https://github.com/meta/jscodeshift.git"
  },
  "bugs": "https://github.com/meta/jscodeshift/issues",
  "main": "index.js",
  "scripts": {
    "clean": "rm -rf dist/",
    "prepare": "npm run clean && cp -R src/ dist/",
    "test": "jest --bail",
    "version-packages": "changeset version && npm install --package-lock-only --ignore-scripts --no-audit --no-fund"
  },
  "bin": {
    "jscodeshift": "./bin/jscodeshift.js"
  },
  "keywords": [
    "codemod",
    "recast",
    "babel"
  ],
  "author": "Felix Kling",
  "license": "MIT",
  "dependencies": {
    "@babel/core": "^7.24.7",
    "@babel/parser": "^7.24.7",
    "@babel/plugin-transform-class-properties": "^7.24.7",
    "@babel/plugin-transform-modules-commonjs": "^7.24.7",
    "@babel/plugin-transform-nullish-coalescing-operator": "^7.24.7",
    "@babel/plugin-transform-optional-chaining": "^7.24.7",
    "@babel/plugin-transform-private-methods": "^7.24.7",
    "@babel/preset-flow": "^7.24.7",
    "@babel/preset-typescript": "^7.24.7",
    "@babel/register": "^7.24.6",
    "flow-parser": "0.*",
    "graceful-fs": "^4.2.4",
    "picomatch": "^4.0.2",
    "neo-async": "^2.5.0",
    "picocolors": "^1.0.1",
    "recast": "^0.23.11",
    "tmp": "^0.2.3",
    "write-file-atomic": "^5.0.1"
  },
  "peerDependencies": {
    "@babel/preset-env": "^7.1.6"
  },
  "peerDependenciesMeta": {
    "@babel/preset-env": {
      "optional": true
    }
  },
  "devDependencies": {
    "@babel/eslint-parser": "^7.24.7",
    "@changesets/cli": "^3.1.0",
    "eslint": "8.56.0",
    "jest": "^29.7.0",
    "jsdoc": "^4.0.3"
  },
  "jest": {
    "roots": [
      "src",
      "bin",
      "parser",
      "sample"
    ]
  },
  "engines": {
    "node": ">=16"
  }
}
=== CONTRIBUTING.md
# Contributing to jscodeshift
We want to make contributing to this project as easy and transparent as
possible.

## Code of Conduct
The code of conduct is described in [`CODE_OF_CONDUCT.md`](CODE_OF_CONDUCT.md)

## Our Development Process
The majority of development on jscodeshift will occur through GitHub. Accordingly,
the process for contributing will follow standard GitHub protocol.

## Pull Requests
We actively welcome your pull requests.

1. Fork the repo and create your branch from `main`.
1. Use Node.js 24 and run `npm ci` to install dependencies.
1. If you've added code that should be tested, add tests.
1. If you've changed APIs, update the documentation.
1. Ensure the test suite passes.
1. Make sure your code lints.
1. If you haven't already, complete the Contributor License Agreement ("CLA").

## Contributor License Agreement ("CLA")
In order to accept your pull request, we need you to submit a CLA. You only need
to do this once to work on any of Facebook's open source projects.

Complete your CLA here: <https://code.facebook.com/cla>

## Issues
We use GitHub issues to track public bugs. Please ensure your description is
clear and has sufficient instructions to be able to reproduce the issue.

Facebook has a [bounty program](https://www.facebook.com/whitehat/) for the safe
disclosure of security bugs. In those cases, please go through the process
outlined on that page and do not file a public issue.

## Coding Style
* Use semicolons;
* Commas last,
* 2 spaces for indentation (no tabs)
* Prefer `'` over `"`
* `'use strict';`
* 80 character line length
* "Attractive"

### License

jscodeshift is [MIT licensed](./LICENSE).
=== .gitignore
/dist
node_modules/
=== .node-version
24.23.0
v24.22.2
11.19.1
Linux [host] 6.8.0-1073-azure #82~22.04.1-Ubuntu SMP Tue Oct 27 22:13:07 UTC 2026 x86_64 x86_64 x86_64 GNU/Linux
issue.md
jscodeshift
16:Get jscodeshift from [npm](https://www.npmjs.com/package/jscodeshift):
17-
18-```
19:$ npm install -g jscodeshift
20-```
21-
22-This will install the runner as `jscodeshift`.
23-
24-## VSCode Debugger
25-
26-[Configure VSCode to debug codemods](#vscode-debugging)
27-
--
162:    .renameTo('bar')
163-    .toSource();
164-}
165-```
166-
167-**Note:** This API is exposed for convenience, but you don't have to use it.
168-You can use any tool to modify the source.
169-
170-`stats` is a function that only works when the `--dry` options is set. It accepts
--
407:Sometimes there are files and directories that you want to avoid running transforms on. For example, the node_modules/ directory, where the project's installed local npm packages reside, can introduce bugs if any files in it are accidentally transformed by jscodeshift.
408-
409-The simplest way to avoid many of these unwanted transforms is to pass jscodeshift the __--gitignore__ flag, which uses the glob patterns specified in your project’s .gitignore file to avoid transforming anything in directories such as node_modules/, dist/, etc. In most cases anything you want git to ignore you proabably are also going to want jscodeshift to ignore as well. _Please note that the .gitignore file use will be taken from the current working directory from which jscodeshift is being run._
410-
411-```
412-jscodeshift --gitignore mytransform.js
413-```
414-
415-For more custom ignore functionality, the __--ignore-pattern__ and the __--ignore-config__ arguments can be used.
--
588: To update docs in `/docs`, use `npm run docs`.
589-
590- To view these docs locally, use `npx http-server ./docs`
591-
592-## VSCode Debugging
593-
594-It's recommended that you set up your codemod project to all debugging via the VSCode IDE. When you open your project in VSCode, add the following configuration to your launch.json debugging configuration.
595-
596-```jsonc
--
663:1. Install jscodeshift as a package if you haven't done so already by running the command  **npm install --save jscodeshift**. The debug configuration will not work otherwise.
664-2. Once the jscodeshift local package has been installed, go to the VSCode file tree and select the file on which you want to run the transform. For example, if you wanted to run codemod transforms of foo.js file, you would click on the entry for foo.js file in your project tree.
665-3. Select "Debug Transform" from the debugging menu's options menu.
666-4. Click the **"Start Debugging"** button on the VSCode debugger.
667-5. You will be then prompted for the name of jscodeshift transform file. Enter in the name of the transform file to use. If no name is given it will default to **transform.js**
668-6. Select the parser to use from the presented selection list of parsers. The transform will otherwise default to using the **babel** parser.
669-7. The transform will then be run, stopping at any breakpoints that have been set.
670-8. If there are no errors and the transform is complete, then the results of the transform will be printed in the VSCode debugging console. The file with the contents that have been transformed will not be changed, as the debug configuration makes use the jscodeshift **--dry** option.
671-
--
677:[npm]: https://www.npmjs.com/
678-[ESTree]: https://github.com/estree/estree
679-[recast]: https://github.com/benjamn/recast
680-[ast-types]: https://github.com/benjamn/ast-types
681-[ast-explorer]: http://astexplorer.net/
````

</details>

<details><summary>Bash: Read the checking script</summary>

```bash
cat ~/demos/plugin/skills/bug-to-test/scripts/check-pin.sh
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
```

</details>

<details><summary>Bash: Read the existing renameTo tests</summary>

```bash
cat /demo/jscodeshift/src/collections/__tests__/VariableDeclarator-test.js; ls /demo/jscodeshift/src/collections/__tests__
```

Output:

```
/**
 * Copyright (c) Facebook, Inc. and its affiliates.
 *
 * This source code is licensed under the MIT license found in the
 * LICENSE file in the root directory of this source tree.
 */

'use strict';

const getParser = require('./../../getParser');

const recast = require('recast');
const types = recast.types.namedTypes;

describe('VariableDeclarators', function() {
  let nodes;
  let Collection;
  let VariableDeclaratorCollection;

  beforeEach(function() {
    jest.resetModules();

    Collection = require('../../Collection');
    VariableDeclaratorCollection =  require('../VariableDeclarator');
    VariableDeclaratorCollection.register();

    nodes = [recast.parse([
      'var foo = 42;',
      'var bar = require("module");',
      'var baz = require("module2");',
      'function first() {',
      '  var x = bar;',
      '  bar.someMethod();',
      '  func1(bar);',
      '}',
      'function func1(bar) {',
      '  var bar = 21;',
      '}',
      'foo.bar();',
      'foo[bar]();',
      'bar.foo();',
      'function second() {',
      '  var blah;',
      '  var obj = {',
      '    blah: 4,',
      '    blah() {},',
      '  };',
      '  obj.blah = 3;',
      '  class A {',
      '    blah = 10',
      '    blah() {}',
      '  }',
      '}',
      'class Foo { @decorator\n*stuff() {} }',
      '<Component foo={foo} />',
    ].join('\n'), {parser: getParser()}).program];
  });

  describe('Traversal', function() {
    it('adds a root method to find variable declarators', function() {
      expect(Collection.fromNodes([]).findVariableDeclarators).toBeDefined();
    });

    it('finds all variable declarators', function() {
      const declarators = Collection.fromNodes(nodes).findVariableDeclarators();
      expect(declarators.getTypes()).toContain('VariableDeclarator');
      expect(declarators.length).toBe(7);
    });

    it('finds variable declarators by name', function() {
      const declarators = Collection.fromNodes(nodes)
        .findVariableDeclarators('bar');
      expect(declarators.length).toBe(2);
    });
  });

  describe('Filters', function() {
    it('finds module imports (require)', function() {
      const declarators = Collection.fromNodes(nodes)
        .findVariableDeclarators()
        .filter(VariableDeclaratorCollection.filters.requiresModule());

      expect(declarators.length).toBe(2);
    });

    it('finds module imports (require) by module name', function() {
      const declarators = Collection.fromNodes(nodes)
        .findVariableDeclarators()
        .filter(VariableDeclaratorCollection.filters.requiresModule('module'));

      expect(declarators.length).toBe(1);
    });

    it('accepts multiple module names', function() {
      const declarators = Collection.fromNodes(nodes)
        .findVariableDeclarators()
        .filter(VariableDeclaratorCollection.filters.requiresModule(
          ['module', 'module2']
        ));

      expect(declarators.length).toBe(2);
    });
  });

  describe('Transform', function() {
    it('renames variable declarations considering scope', function() {
      Collection.fromNodes(nodes)
        .findVariableDeclarators()
        .filter(VariableDeclaratorCollection.filters.requiresModule('module'))
        .renameTo('xyz');

      const identifiers =
        Collection.fromNodes(nodes)
        .find(types.Identifier, {name: 'xyz'});

      expect(identifiers.length).toBe(6);
    });

    it('does not rename things that are not variables', function() {
      Collection.fromNodes(nodes)
        .findVariableDeclarators('blah')
        .renameTo('blarg');

      const identifiers =
        Collection.fromNodes(nodes)
        .find(types.Identifier, {name: 'blarg'});

      expect(identifiers.length).toBe(1);
    });

    it('properly renames a shorthand property that was using the old variable name', function() {
      nodes = [recast.parse([
        'var foo = 42;',
        'var obj2 = {',
        '  foo,',
        '};',
      ].join('\n'), {parser: getParser()}).program];

      // Outputs:
      // var newFoo = 42;
      // var obj2 = {
      //   foo: newFoo,
      // };
      Collection.fromNodes(nodes)
        .findVariableDeclarators('foo').renameTo('newFoo');

      expect(
        Collection.fromNodes(nodes).find(types.Identifier, { name: 'newFoo' }).length
      ).toBe(2);
      expect(
        Collection.fromNodes(nodes).find(types.Identifier, { name: 'foo' }).length
      ).toBe(1);

      expect(
        Collection.fromNodes(nodes).find(types.Property).filter(prop => !prop.value.shorthand).length
      ).toBe(1);
      expect(
        Collection.fromNodes(nodes).find(types.Property).filter(prop => prop.value.shorthand).length
      ).toBe(0);
    });

    it('does not rename React component prop name', function () {
      Collection.fromNodes(nodes)
        .findVariableDeclarators('foo')
        .renameTo('xyz');

      const identifiers = Collection.fromNodes(nodes)
        .find(types.JSXIdentifier, { name: 'foo' });

      expect(identifiers.length).toBe(1);
    });

    it('does not rename JSX open and closing tags that start with a lowercase letter', function () {
      nodes = [recast.parse([
        'var span = useRef(null);',
        'var element = <span ref={span}></span>;',
      ].join('\n'), {parser: getParser()}).program];

      Collection.fromNodes(nodes)
        .findVariableDeclarators('span')
        .renameTo('spanRef');

      const identifiers = Collection.fromNodes(nodes)
        .find(types.JSXIdentifier, { name: 'spanRef' });

      expect(identifiers.length).toBe(0);
    });

    it('does rename JSX open and closing tags that are capitalized', function () {
      nodes = [recast.parse([
        'var Span = require("./Span");',
        'var span = useRef(null);',
        'var element = <Span ref={span}></Span>;',
      ].join('\n'), {parser: getParser()}).program];

      Collection.fromNodes(nodes)
        .findVariableDeclarators('Span')
        .renameTo('SpanComponent');

      const identifiers = Collection.fromNodes(nodes)
        .find(types.JSXIdentifier, { name: 'SpanComponent' });

      expect(identifiers.length).toBe(2);
    });

    it('keeps the exported name when renaming an exported variable', function () {
      const ast = recast.parse([
        'var foo = 42;',
        'export { foo };',
        'export { foo as baz };',
      ].join('\n'), {parser: getParser()});
      nodes = [ast.program];

      Collection.fromNodes(nodes)
        .findVariableDeclarators('foo').renameTo('newFoo');

      expect(recast.print(ast).code).toBe([
        'var newFoo = 42;',
        'export { newFoo as foo };',
        'export { newFoo as baz };',
      ].join('\n'));
    });

    it('does not rename specifiers re-exported from another module', function () {
      const ast = recast.parse([
        'var foo = 42;',
        'export { foo as baz } from "module";',
        'export { foo } from "module2";',
      ].join('\n'), {parser: getParser()});
      nodes = [ast.program];

      Collection.fromNodes(nodes)
        .findVariableDeclarators('foo').renameTo('newFoo');

      expect(recast.print(ast).code).toBe([
        'var newFoo = 42;',
        'export { foo as baz } from "module";',
        'export { foo } from "module2";',
      ].join('\n'));
    });

    describe('parsing with bablylon', function() {
      it('does not rename object property', function () {
        nodes = [
          recast.parse('var foo = 42; var obj = { foo: null };', {
            parser: getParser('babylon'),
          }).program
        ];
        Collection
          .fromNodes(nodes)
          .findVariableDeclarators('foo').renameTo('newFoo');

        expect(
          Collection.fromNodes(nodes).find(types.Identifier, { name: 'newFoo' }).length
        ).toBe(1);
        expect(
          Collection.fromNodes(nodes).find(types.Identifier, { name: 'foo' }).length
        ).toBe(1);
      })

      it('does not rename object method', function () {
        nodes = [
          recast.parse('var foo = 42; var obj = { foo() {} };', {
            parser: getParser('babylon'),
          }).program
        ];
        Collection
          .fromNodes(nodes)
          .findVariableDeclarators('foo').renameTo('newFoo');

        expect(
          Collection.fromNodes(nodes).find(types.Identifier, { name: 'newFoo' }).length
        ).toBe(1);
        expect(
          Collection.fromNodes(nodes).find(types.Identifier, { name: 'foo' }).length
        ).toBe(1);
      })

      it('does not rename class method', function () {
        nodes = [
          recast.parse('var foo = 42; class A { foo() {} }', {
            parser: getParser('babylon'),
          }).program
        ];
        Collection
          .fromNodes(nodes)
          .findVariableDeclarators('foo').renameTo('newFoo');

        expect(
          Collection.fromNodes(nodes).find(types.Identifier, { name: 'newFoo' }).length
        ).toBe(1);
        expect(
          Collection.fromNodes(nodes).find(types.Identifier, { name: 'foo' }).length
        ).toBe(1);
      })
    });
  });

});
ImportDeclaration-test.js
JSXElement-test.js
Node-test.js
VariableDeclarator-test.js
```

</details>

The issue has a complete trigger, symptom and expected output. CI gives `npm ci` and `npm test`, so I have what I need to create the worktree and build.

<details><summary>Bash: Create worktree, install dependencies and run the existing tests</summary>

```bash
cd /demo; B=e44815232acb1ef312dfc144dcbc44e2c94a0d7c
ls -d ../jscodeshift-263-1/*bug-to-test* 2>/dev/null
git -C jscodeshift worktree add --detach ../jscodeshift-bug-to-test $B && cd jscodeshift-bug-to-test && npm ci 2>&1 | tail -30; echo "npm ci exit ${PIPESTATUS[0]}"; npm test 2>&1 | tail -50; echo "npm test exit ${PIPESTATUS[0]}"; git status --short; grep -n -A12 'Usage' README.md | head -40
```

Output:

````
Preparing worktree (detached HEAD e448152)
HEAD is now at e448152 Switch to npm to allow Changesets to use Trusted Publishing
npm warn deprecated rimraf@3.0.2: Rimraf versions prior to v4 are no longer supported
npm warn deprecated inflight@1.0.6: This module is not supported, and leaks memory. Do not use it. Check out lru-cache if you want a good and tested way to coalesce async requests by a key value, which is much more comprehensive and powerful.
npm warn deprecated glob@7.2.3: Old versions of glob are not supported, and contain widely publicized security vulnerabilities, which have been fixed in the current version. Please update. Support for old versions may be purchased (at exorbitant rates) by contacting [email]
npm warn deprecated @humanwhocodes/config-array@0.11.14: Use @eslint/config-array instead
npm warn deprecated @ungap/structured-clone@1.2.0: Potential CWE-502 - Update to 1.3.1 or higher
npm warn deprecated @humanwhocodes/object-schema@2.0.3: Use @eslint/object-schema instead
npm warn deprecated eslint@8.56.0: This version is no longer supported. Please see https://eslint.org/version-support for other options.

> jscodeshift@17.4.1 prepare
> npm run clean && cp -R src/ dist/


> jscodeshift@17.4.1 clean
> rm -rf dist/


added 455 packages, and audited 456 packages in 7s

59 packages are looking for funding
  run `npm fund` for details

14 vulnerabilities (3 moderate, 10 high, 1 critical)

To address all issues, run:
  npm audit fix

Run `npm audit` for details.
npm ci exit 0

> jscodeshift@17.4.1 test
> jest --bail

PASS bin/__tests__/jscodeshift-test.js (15.806 s)
PASS src/collections/__tests__/Node-test.js
PASS src/__tests__/Collection-test.js
PASS src/collections/__tests__/VariableDeclarator-test.js
PASS src/__tests__/argsParser-test.js
PASS src/collections/__tests__/JSXElement-test.js
PASS src/__tests__/ignoreFiles-test.js
PASS src/__tests__/testUtils-test.js
PASS src/__tests__/template-test.js
PASS src/collections/__tests__/ImportDeclaration-test.js
PASS src/__tests__/Worker-test.js
PASS src/__tests__/matchNode-test.js
PASS src/__tests__/core-test.js
PASS sample/__tests__/reverse-identifiers-test.js
PASS src/utils/__tests__/intersection-test.js
PASS src/utils/__tests__/union-test.js
PASS parser/__tests__/tsx-test.js
PASS src/__tests__/ts-decorator-auto-accessor-test.js
PASS src/utils/__tests__/once-test.js

Test Suites: 19 passed, 19 total
Tests:       1 skipped, 249 passed, 250 total
Snapshots:   11 passed, 11 total
Time:        21.571 s
Ran all test suites.
npm test exit 0
28:## Usage (CLI)
29-
30-See [the website](https://jscodeshift.com/) for full documentation.
31-
32-The CLI provides the following options:
33-
34-```
35-$ jscodeshift --help
36-
37:Usage: jscodeshift [OPTION]... PATH...
38-  or:  jscodeshift [OPTION]... -t TRANSFORM_PATH PATH...
39-  or:  jscodeshift [OPTION]... -t URL PATH...
40-  or:  jscodeshift [OPTION]... --stdin < file_list.txt
41-
42-Apply transform logic in TRANSFORM_PATH (recursively) to every PATH.
43-If --stdin is set, each line of the standard input is used as a path.
44-
45-Options:
46-"..." behind an option means that it can be supplied multiple times.
47-All options are also passed to the transformer, which means you can supply custom options that are not listed here.
48-
49-      --(no-)babel              apply babeljs to the transform file
--
85:## Usage (JS)
86-
87-```js
88-const {run: jscodeshift} = require('jscodeshift/src/Runner')
89-const path = require('node:path');
90-
91-const transformPath = path.resolve('transform.js')
92-const paths = ['foo.js', 'bar']
93-const options = {
94-  dry: true,
95-  print: true,
96-  verbose: 1,
97-  // ...
````

</details>

The build and all existing tests pass. Next I'll run the issue's transform and input three times, in parallel on separate copies.

<details><summary>Bash: Run the issue&apos;s reproduction three times</summary>

```bash
W=/demo/jscodeshift-bug-to-test
S=$(mktemp -d /tmp/jscodeshift-263-XXXXXX); echo "scratch $S"
cat > $S/transform.js <<'E'
module.exports = function transform(file, api, options) {
  const j = api.jscodeshift
  const root = j(file.source)

  let first = true
  root.find(j.VariableDeclarator)
    .filter((path) => {let res = first; first = false; return res}) // select only first declarator
    .forEach((path) => {
      console.log('have path') // check we have exactly one
    })
    .renameTo('baz')

  return root.toSource()
}
E
for i in 1 2 3; do mkdir $S/$i; printf 'const x = 42\n{\n  const x = 47\n  console.log(x)\n}\nconsole.log(x)\n' > $S/$i/input.js
node $W/bin/jscodeshift.js --run-in-band --no-color -t $S/transform.js $S/$i/input.js > $S/$i/out.txt 2>&1 & done; wait
for i in 1 2 3; do echo "== run $i"; cat $S/$i/out.txt; echo "-- input.js afterwards"; cat $S/$i/input.js; done
node $W/bin/jscodeshift.js --version; cat /etc/os-release | head -2; git -C $W status --short
```

Output:

```
scratch /tmp/jscodeshift-263-l2KKlE
[1]   Done                    node $W/bin/jscodeshift.js --run-in-band --no-color -t $S/transform.js $S/$i/input.js > $S/$i/out.txt 2>&1
[2]-  Done                    node $W/bin/jscodeshift.js --run-in-band --no-color -t $S/transform.js $S/$i/input.js > $S/$i/out.txt 2>&1
[3]+  Done                    node $W/bin/jscodeshift.js --run-in-band --no-color -t $S/transform.js $S/$i/input.js > $S/$i/out.txt 2>&1
== run 1
Processing 1 files... 
have path
All done. 
Results: 
0 errors
0 unmodified
0 skipped
1 ok
Time elapsed: 0.665seconds 
-- input.js afterwards
const baz = 42
{
  const baz = 47
  console.log(baz)
}
console.log(baz)
== run 2
Processing 1 files... 
have path
All done. 
Results: 
0 errors
0 unmodified
0 skipped
1 ok
Time elapsed: 0.544seconds 
-- input.js afterwards
const baz = 42
{
  const baz = 47
  console.log(baz)
}
console.log(baz)
== run 3
Processing 1 files... 
have path
All done. 
Results: 
0 errors
0 unmodified
0 skipped
1 ok
Time elapsed: 0.633seconds 
-- input.js afterwards
const baz = 42
{
  const baz = 47
  console.log(baz)
}
console.log(baz)
jscodeshift: 17.4.1
 - babel: 7.29.6
 - babylon: 7.29.7
 - flow: 0.237.2
 - recast: 0.23.11
PRETTY_NAME="Ubuntu 24.04.5 LTS"
NAME="Ubuntu"
```

</details>

The symptom appeared in all three runs. I'll add one case beside the existing `renameTo` tests, in the same `recast.print(ast).code` style.

<details><summary>Edit: /demo/jscodeshift-bug-to-test/src/collections/__tests__/VariableDeclarator-test.js</summary>

Replaced:

```
    describe('parsing with bablylon', function() {
```

With:

```
    it('does not rename a variable that shadows the renamed one in a nested block', function () {
      const ast = recast.parse([
        'const x = 42',
        '{',
        '  const x = 47',
        '  console.log(x)',
        '}',
        'console.log(x)',
      ].join('\n'), {parser: getParser()});
      nodes = [ast.program];

      Collection.fromNodes(nodes)
        .findVariableDeclarators('x').at(0).renameTo('baz');

      expect(recast.print(ast).code).toBe([
        'const baz = 42',
        '{',
        '  const x = 47',
        '  console.log(x)',
        '}',
        'console.log(baz)',
      ].join('\n'));
    });

    describe('parsing with bablylon', function() {
```

Output:

```
The file /demo/jscodeshift-bug-to-test/src/collections/__tests__/VariableDeclarator-test.js has been updated successfully.

You may not have seen this part of the file. Its first lines and the lines around your edit:
1	
2	/**
3	 * Copyright (c) Facebook, Inc. and its affiliates.
...
240	      ].join('\n'));
241	    });
242	
[your edit]
267	    describe('parsing with bablylon', function() {
268	      it('does not rename object property', function () {
269	        nodes = [
```

</details>

<details><summary>Bash: Check the pin, show its failure and rerun all tests in parallel</summary>

```bash
cd /demo/jscodeshift-bug-to-test
S=/tmp/jscodeshift-263-l2KKlE
F=src/collections/__tests__/VariableDeclarator-test.js
P="npm test -- $F -t 'does not rename a variable that shadows the renamed one in a nested block'"
(bash ~/demos/plugin/skills/bug-to-test/scripts/check-pin.sh --worktree "$PWD" --base e44815232acb1ef312dfc144dcbc44e2c94a0d7c --command "$P" --symptom '+   const baz = 47' --test-file $F > $S/check.txt 2>&1; echo "exit $?" >> $S/check.txt) &
(eval "$P" > $S/pin.txt 2>&1; echo "exit $?" >> $S/pin.txt) &
(npm test -- --testPathPattern 'bin/' > $S/bin.txt 2>&1; echo "exit $?" >> $S/bin.txt) &
(npm test -- --bail=0 --testPathPattern '(src|parser|sample)/.*__tests__' > $S/rest.txt 2>&1; echo "exit $?" >> $S/rest.txt) &
wait
for f in check pin bin rest; do echo "=== $f"; cat $S/$f.txt; done; git status --short; git diff --stat; git -C ../jscodeshift status --short; npx eslint $F | tail -5
```

Output:

```
[1]   Done                    ( bash ~/demos/plugin/skills/bug-to-test/scripts/check-pin.sh --worktree "$PWD" --base e44815232acb1ef312dfc144dcbc44e2c94a0d7c --command "$P" --symptom '+   const baz = 47' --test-file $F > $S/check.txt 2>&1; echo "exit $?" >> $S/check.txt )
[2]   Done                    ( eval "$P" > $S/pin.txt 2>&1; echo "exit $?" >> $S/pin.txt )
[3]-  Done                    ( npm test -- --testPathPattern 'bin/' > $S/bin.txt 2>&1; echo "exit $?" >> $S/bin.txt )
[4]+  Done                    ( npm test -- --bail=0 --testPathPattern '(src|parser|sample)/.*__tests__' > $S/rest.txt 2>&1; echo "exit $?" >> $S/rest.txt )
=== check
accepted: the test failed with the symptom in all 3 runs
exit 0
=== pin

> jscodeshift@17.4.1 test
> jest --bail src/collections/__tests__/VariableDeclarator-test.js -t does not rename a variable that shadows the renamed one in a nested block

FAIL src/collections/__tests__/VariableDeclarator-test.js
  VariableDeclarators
    Traversal
      ○ skipped adds a root method to find variable declarators
      ○ skipped finds all variable declarators
      ○ skipped finds variable declarators by name
    Filters
      ○ skipped finds module imports (require)
      ○ skipped finds module imports (require) by module name
      ○ skipped accepts multiple module names
    Transform
      ✕ does not rename a variable that shadows the renamed one in a nested block (276 ms)
      ○ skipped renames variable declarations considering scope
      ○ skipped does not rename things that are not variables
      ○ skipped properly renames a shorthand property that was using the old variable name
      ○ skipped does not rename React component prop name
      ○ skipped does not rename JSX open and closing tags that start with a lowercase letter
      ○ skipped does rename JSX open and closing tags that are capitalized
      ○ skipped keeps the exported name when renaming an exported variable
      ○ skipped does not rename specifiers re-exported from another module
      parsing with bablylon
        ○ skipped does not rename object property
        ○ skipped does not rename object method
        ○ skipped does not rename class method

  ● VariableDeclarators › Transform › does not rename a variable that shadows the renamed one in a nested block

    expect(received).toBe(expected) // Object.is equality

    - Expected  - 2
    + Received  + 2

      const baz = 42
      {
    -   const x = 47
    +   const baz = 47
    -   console.log(x)
    +   console.log(baz)
      }
      console.log(baz)

      255 |         .findVariableDeclarators('x').at(0).renameTo('baz');
      256 |
    > 257 |       expect(recast.print(ast).code).toBe([
          |                                      ^
      258 |         'const baz = 42',
      259 |         '{',
      260 |         '  const x = 47',

      at Object.toBe (src/collections/__tests__/VariableDeclarator-test.js:257:38)

Test Suites: 1 failed, 1 total
Tests:       1 failed, 17 skipped, 18 total
Snapshots:   0 total
Time:        1.96 s
Ran all test suites matching /src\/collections\/__tests__\/VariableDeclarator-test.js/i with tests matching "does not rename a variable that shadows the renamed one in a nested block".
Test Suites: 1 failed, 1 total
Tests:       1 failed, 17 skipped, 18 total
Snapshots:   0 total
Time:        1.968 s
Ran all test suites matching /src\/collections\/__tests__\/VariableDeclarator-test.js/i with tests matching "does not rename a variable that shadows the renamed one in a nested block".
exit 1
=== bin

> jscodeshift@17.4.1 test
> jest --bail --testPathPattern bin/

PASS bin/__tests__/jscodeshift-test.js (20.952 s)
  jscodeshift CLI
    ✓ calls the transform and file information (2029 ms)
    ✓ takes file list from stdin if --stdin is set (1344 ms)
    ✓ does not transform files in a dry run (1428 ms)
    ✓ passes jscodeshift and stats the transform function (560 ms)
    ✓ passes options along to the transform (555 ms)
    ✓ does not stall with too many files (155 ms)
    --run-in-band=false
      ✓ returns exit code 1 on transform errors with --silent=false (1122 ms)
      ✓ returns exit code 1 on transform errors with --silent=true (1112 ms)
      ✓ returns exit code 0 when a silent transform succeeds (817 ms)
      ✓ returns exit code 0 on errors without --fail-on-error (603 ms)
    --run-in-band=true
      ✓ returns exit code 1 on transform errors with --silent=false (422 ms)
      ✓ returns exit code 1 on transform errors with --silent=true (435 ms)
      ✓ returns exit code 0 when a silent transform succeeds (406 ms)
      ✓ returns exit code 0 on errors without --fail-on-error (377 ms)
    Babel
      ✓ supports ES6 features in transform files (830 ms)
      ✓ supports property spread in transform files (552 ms)
      ✓ supports class properties in transform files (602 ms)
      ✓ supports flow type annotations in transform files (588 ms)
      ✓ supports Typescript type annotations in transform files (544 ms)
      ✓ transpiles imported Typescript files in transform files (553 ms)
    ignoring
      ✓ supports basic glob (579 ms)
      ✓ supports filename match (613 ms)
      ✓ accepts a list of patterns (215 ms)
      ✓ sources ignore patterns from configuration file (982 ms)
      ✓ sources ignore patterns from configuration file (528 ms)
      ✓ sources ignore patterns from a root directory's .gitignore file (586 ms)
      ✓ accepts a list of configuration files (164 ms)
    output
      ✓ shows workers info and stats at the end by default (585 ms)
      ✓ does not ouput anything in silent mode (560 ms)
    --parser=ts
      ○ skipped parses TypeScript sources
    --parser-config
      ✓ allows custom parser settings to be passed (428 ms)

Test Suites: 1 passed, 1 total
Tests:       1 skipped, 30 passed, 31 total
Snapshots:   0 total
Time:        21.154 s
Ran all test suites matching /bin\//i.
exit 0
=== rest

> jscodeshift@17.4.1 test
> jest --bail --bail=0 --testPathPattern (src|parser|sample)/.*__tests__

PASS src/__tests__/testUtils-test.js
PASS src/__tests__/template-test.js
PASS src/collections/__tests__/Node-test.js
FAIL src/collections/__tests__/VariableDeclarator-test.js
  ● VariableDeclarators › Transform › does not rename a variable that shadows the renamed one in a nested block

    expect(received).toBe(expected) // Object.is equality

    - Expected  - 2
    + Received  + 2

      const baz = 42
      {
    -   const x = 47
    +   const baz = 47
    -   console.log(x)
    +   console.log(baz)
      }
      console.log(baz)

      255 |         .findVariableDeclarators('x').at(0).renameTo('baz');
      256 |
    > 257 |       expect(recast.print(ast).code).toBe([
          |                                      ^
      258 |         'const baz = 42',
      259 |         '{',
      260 |         '  const x = 47',

      at Object.toBe (src/collections/__tests__/VariableDeclarator-test.js:257:38)

PASS src/__tests__/Collection-test.js
PASS src/collections/__tests__/JSXElement-test.js
PASS src/__tests__/Worker-test.js
PASS src/collections/__tests__/ImportDeclaration-test.js
PASS src/__tests__/argsParser-test.js
PASS src/__tests__/ignoreFiles-test.js
PASS src/__tests__/ts-decorator-auto-accessor-test.js
PASS sample/__tests__/reverse-identifiers-test.js
PASS src/__tests__/core-test.js
PASS parser/__tests__/tsx-test.js
PASS src/__tests__/matchNode-test.js
PASS src/utils/__tests__/intersection-test.js
PASS src/utils/__tests__/union-test.js
PASS src/utils/__tests__/once-test.js

Test Suites: 1 failed, 17 passed, 18 total
Tests:       1 failed, 219 passed, 220 total
Snapshots:   11 passed, 11 total
Time:        11.422 s
Ran all test suites matching /(src|parser|sample)\/.*__tests__/i.
exit 1
 M src/collections/__tests__/VariableDeclarator-test.js
 .../__tests__/VariableDeclarator-test.js           | 24 ++++++++++++++++++++++
 1 file changed, 24 insertions(+)
/demo/jscodeshift-bug-to-test/src/collections/__tests__/VariableDeclarator-test.js
  0:0  error  Parsing error: No Babel config file detected for /demo/jscodeshift-bug-to-test/src/collections/__tests__/VariableDeclarator-test.js. Either disable config file checking with requireConfigFile: false, or configure Babel so that it can find the config files

✖ 1 problem (1 error, 0 warnings)
```

</details>

The bug still reproduces on current `main`, and one new test pins it. I left the test uncommitted and didn't touch any product code.

**Pinned:** Renaming an outer variable with `renameTo` also renames a separate variable of the same name declared in a nested block.

**Commit:** `e44815232acb1ef312dfc144dcbc44e2c94a0d7c`, the latest commit on `origin/main`

**Worktree:** `/demo/jscodeshift-bug-to-test`
- Changed file: `src/collections/__tests__/VariableDeclarator-test.js` (24 lines added)

**Commands**
- **Build:** `npm ci`, from `.github/workflows/test.yml` and `CONTRIBUTING.md`
- **Test:** `npm test`, from `.github/workflows/test.yml`; it runs `jest --bail`, as set in `package.json`

## Reproduction

I ran the issue's transform and input through the CLI three times, on a fresh copy each time (`1`, `2`, `3`). The issue gives no command line, so I followed the README's CLI usage, from the worktree:

```bash
node bin/jscodeshift.js --run-in-band --no-color -t /tmp/jscodeshift-263-l2KKlE/transform.js /tmp/jscodeshift-263-l2KKlE/1/input.js
```

Every run printed this, with only the elapsed time differing:

```
Processing 1 files... 
have path
All done. 
Results: 
0 errors
0 unmodified
0 skipped
1 ok
Time elapsed: 0.665seconds 
```

Every run left the input file like this, which matches the issue's wrong output:

```js
const baz = 42
{
  const baz = 47
  console.log(baz)
}
console.log(baz)
```

This was with jscodeshift 17.4.1, recast 0.23.11 and Node 24.22.2. The issue reports jscodeshift 0.5.0 and recast 0.14.7.

## Pin

- **Issue's words:** "ES6 Block scoping seems to be broken in `renameTo`." Its output has `const baz = 47` where it expects `const x = 47`.
- **Command:**

```bash
npm test -- src/collections/__tests__/VariableDeclarator-test.js -t 'does not rename a variable that shadows the renamed one in a nested block'
```

- **Failure output:**

```
    - Expected  - 2
    + Received  + 2

      const baz = 42
      {
    -   const x = 47
    +   const baz = 47
    -   console.log(x)
    +   console.log(baz)
      }
      console.log(baz)
```

- **Symptom text given to the script:** `+   const baz = 47`
- **Verdict:** `accepted: the test failed with the symptom in all 3 runs`

## Other results

- **Other triggers:** none; the issue has only one.
- **Guards:** none added; the issue doesn't mention any nearby behavior that already works.
- **Existing failures:** none. All 249 existing tests that run still pass, and 1 was already skipped.
- **Instructions in the issue:** none found.

## Clean up

The first command also deletes the new test, so copy or commit it first if you want to keep it.

```bash
git -C /demo/jscodeshift worktree remove --force /demo/jscodeshift-bug-to-test
rm -r /tmp/jscodeshift-263-l2KKlE
```
