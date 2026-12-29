# `/bug-to-test:bug-to-test issue.md prophet`

Model `claude-opus-5-6`, Claude Code 2.1.358, 2026-12-29. 9 turns, 42 seconds, $0.34. Open a step to see its command and output.

<details><summary>Bash: Show the issue and the checkout&apos;s git state</summary>

```bash
cd /demo; ls -la; cat issue.md; echo ------; git -C prophet status | head; git -C prophet remote -v; git -C prophet log -1 --format='%H %cd %s'; git -C prophet ls-remote --symref origin HEAD
```

Output:

```
total 16
drwxrwxr-x  3 codespace codespace 4096 Dec 29 11:48 .
drwxrwxr-x  4 codespace codespace 4096 Dec 29 11:48 ..
-rw-rw-r--  1 codespace codespace  431 Dec 29 11:48 issue.md
drwxrwxr-x 10 codespace codespace 4096 Dec 29 11:48 prophet
# While adding regressor receiving error message: TypeError: ufunc 'isnan' not supported for the input types

The datatype of the regressor in the dataframe is 'int', still receiving the error. Also, I think the error is while creating predict_seasonal_components in the forecaster.py
Can anyone please help me in resolving this?

![image](https://github.com/facebook/prophet/assets/85945846/426cf8c6-c0fb-4525-bfd5-16fa3ebb3acb)

------
On branch main
Your branch is up to date with 'origin/main'.

nothing to commit, working tree clean
origin	https://github.com/meta/prophet (fetch)
origin	https://github.com/meta/prophet (push)
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e Sat Dec 5 22:13:05 2026 +1100 minor: 1.6.0 release (#2805)
ref: refs/heads/main	HEAD
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e	HEAD
```

</details>

> **Notice:** PreToolUse:Bash says: Building and testing a project runs its code on your machine. If you do not trust this project, stop here and use a container.

The issue text has no runnable trigger, but the screenshot may show one. I'll fetch it and read the project's build and test docs at the base commit.

<details><summary>Bash: Download the issue&apos;s screenshot to a scratch folder</summary>

```bash
d=$(mktemp -d); cd $d; curl -sSL -w '%{http_code} %{content_type}\n' -o img.png https://github.com/facebook/prophet/assets/85945846/426cf8c6-c0fb-4525-bfd5-16fa3ebb3acb; file $d/img.png; ls -l $d
```

Output:

```
200 image/png
/tmp/tmp.ehiWUTcW4W/img.png: PNG image data, 1171 x 321, 8-bit/color RGBA, non-interlaced
total 76
-rw-r--rw- 1 codespace codespace 74809 Dec 29 11:49 img.png
Shell cwd was reset to /demo
```

</details>

<details><summary>Bash: Read CI config, build files and docs at the base commit</summary>

```bash
cd /demo/prophet; B=bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e
git ls-tree --name-only $B . .github/workflows/ python/ python/prophet/tests/
git show $B:.github/workflows/build-and-test.yml; echo =====; git show $B:python/pyproject.toml; echo =====; git show $B:docs/_docs/contributing.md; echo ====; git show $B:python/README.md | grep -n -i -A8 'install\|test'
```

Output:

````
.deepsource.toml
.gitattributes
.github/workflows/build-and-test.yml
.github/workflows/wheel.yml
.gitignore
.travis.yml
CODE_OF_CONDUCT.md
Dockerfile
LICENSE
Makefile
R
README.md
docker-compose.yml
docs
examples
notebooks
python/LICENSE
python/MANIFEST.in
python/README.md
python/prophet/__init__.py
python/prophet/__version__.py
python/prophet/diagnostics.py
python/prophet/forecaster.py
python/prophet/make_holidays.py
python/prophet/metrics.py
python/prophet/models.py
python/prophet/plot.py
python/prophet/py.typed
python/prophet/serialize.py
python/prophet/tests/__init__.py
python/prophet/tests/conftest.py
python/prophet/tests/data.csv
python/prophet/tests/data2.csv
python/prophet/tests/data3.csv
python/prophet/tests/serialized_model_v0.6.1.dev0.json
python/prophet/tests/serialized_model_v0.7.1.json
python/prophet/tests/serialized_model_v1.0.1.json
python/prophet/tests/test_backend_loading.py
python/prophet/tests/test_diagnostics.py
python/prophet/tests/test_metrics.py
python/prophet/tests/test_plot.py
python/prophet/tests/test_prophet.py
python/prophet/tests/test_serialize.py
python/prophet/tests/test_utilities.py
python/prophet/utilities.py
python/pyproject.toml
python/scripts
python/setup.py
python/stan
python_shim
name: Build

on:
  push:
    branches: [ main ]
  pull_request:
    branches: [ main ]

jobs:
  build-and-test-python:

    runs-on: ${{ matrix.os }}
    strategy:
      matrix:
        python-version: ["3.12"]
        os:
          - macos-15-intel # Intel
          - macos-15 # ARM64
          - ubuntu-24.04 # Intel
          - ubuntu-24.04-arm # ARM64
          - windows-latest
      fail-fast: false

    steps:
    - name: "Set environment variables (Windows)"
      if: startsWith(runner.os, 'Windows')
      shell: pwsh
      run: |
        (Get-ItemProperty "HKLM:System\CurrentControlSet\Control\FileSystem").LongPathsEnabled
        $os_version = (Get-CimInstance Win32_OperatingSystem).version
        Echo "OS_VERSION=$os_version" >> $env:GITHUB_ENV
    - uses: actions/checkout@v4
    - name: Set up Python ${{ matrix.python-version }}
      uses: actions/setup-python@v5
      with:
        python-version: ${{ matrix.python-version }}
        cache: pip
        cache-dependency-path: "**/python/pyproject.toml"
    - name: "Restore RTools40"
      if: startsWith(runner.os, 'Windows')
      id: cache-rtools
      uses: actions/cache@v4
      with:
        path: C:/rtools40
        key: ${{ runner.os }}-${{ env.OS_VERSION }}-rtools-v1
    - name: Install and test
      run: |
        cd python
        python -m pip install -U --editable ".[dev,parallel]"
        python -m pytest prophet/tests/

  typecheck-python:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v6

      - uses: astral-sh/setup-uv@v7
        with:
          activate-environment: true

      - name: Install
        run: cd python && uv pip install ".[dev,parallel]"

      - name: Typecheck with pyrefly
        run: cd python && pyrefly check --output-format=github

  build-and-test-r:

    runs-on: ${{ matrix.config.os }}
    name: R ${{ matrix.config.os }} (${{ matrix.config.r }})
    strategy:
      matrix:
        config:
          - {os: ubuntu-22.04, r: 'release'}
      fail-fast: false

    env:
      GITHUB_PAT: ${{ secrets.GITHUB_TOKEN }}
      R_KEEP_PKG_SOURCE: yes
      R_REMOTES_NO_ERRORS_FROM_WARNINGS: true
      PKGDIR: "R/"

    steps:
      - uses: actions/checkout@v4

      - uses: r-lib/actions/setup-pandoc@v2

      - uses: r-lib/actions/setup-r@v2
        with:
          r-version: ${{ matrix.config.r }}
          use-public-rspm: true

      # Install dependencies - separating the steps to fix dependency conflicts
      - name: Install dependencies
        run: |
          install.packages('remotes')
          remotes::install_deps(dependencies = TRUE)
          remotes::install_cran(c("rcmdcheck", "knitr", "testthat", "readr", "rmarkdown"))
        shell: Rscript {0}
        working-directory: ${{ env.PKGDIR }}

      # Install Stan packages separately if needed
      - name: Install Stan packages
        run: |
          install.packages(c("cmdstanr", "posterior"), repos = c("https://stan-dev.r-universe.dev", getOption("repos")))
        shell: Rscript {0}

      - name: Check
        uses: r-lib/actions/check-r-package@v2
        with:
          upload-snapshots: true
          build_args: 'c("--no-manual","--compact-vignettes=gs+qpdf")'
          working-directory: ${{ env.PKGDIR }}

      - name: Upload package source
        if: always() # Upload even if the check step fails
        uses: actions/upload-artifact@v4
        with:
          name: r-source-package
          path: "**/*.tar.gz"
=====
[build-system]
requires = [
  "setuptools>=64",
  "wheel",
  "cmdstanpy>=1.3.2",
]
build-backend = "setuptools.build_meta"

[project]
name = "prophet"
dynamic = ["version"]
description = "Automatic Forecasting Procedure"
readme = "README.md"
requires-python = ">=3.10"
dependencies = [
  "cmdstanpy>=1.3.2",
  "numpy>=1.21.6",
  "matplotlib>=3.5.3",
  "pandas>=1.3.5",
  "holidays>=0.25,<1",
  "tqdm>=4.63.2",
]
authors = [
  {name = "Sean J. Taylor", email = "[email]"},
  {name = "Ben Letham", email = "[email]"},
]
maintainers = [
  {name = "Cuong Duong", email = "[email]"},
]
license = {text = "MIT"}
classifiers = [
  "Programming Language :: Python",
  "Programming Language :: Python :: 3",
  "Programming Language :: Python :: 3.10",
  "Programming Language :: Python :: 3.11",
  "Programming Language :: Python :: 3.12",
  "Programming Language :: Python :: 3.13",
  "Programming Language :: Python :: 3.14",
  "Typing :: Typed",
]

[project.optional-dependencies]
dev = [
  "setuptools>=64",
  "wheel",
  "pytest",
  "jupyterlab",
  "ipywidgets",
  "nbconvert",
  "plotly",
  "pyrefly==0.50.0",
  "pdoc",
]
parallel = [
  "dask[dataframe]",
  "distributed",
]

[project.urls]
Homepage = "https://meta.github.io/prophet/"
Documentation = "https://meta.github.io/prophet/"
Repository = "https://github.com/facebook/prophet"

[tool.pytest.ini_options]
testpaths = ["prophet/tests"]

[tool.pyrefly]
project-includes = ["prophet"]
project-excludes = ["prophet/tests"]  # todo: 131 errors
python-version = "3.10"
=====
---
layout: docs
docid: "contributing"
title: "Getting Help and Contributing"
permalink: /docs/contributing.html
---

-----

**2023 Update:** We discuss our plans for the future of Prophet in this blog post: [facebook/prophet in 2023 and beyond](https://medium.com/@cuongduong_35162/facebook-prophet-in-2023-and-beyond-c5086151c138)

-----
Prophet has a non-fixed release cycle but we will be making bugfixes in response to user feedback and adding features. Please let us know if you encounter a bug by [filing an issue](https://github.com/facebook/prophet/issues). Github issues is also the right place to ask questions about using Prophet.

We appreciate all contributions. If you are planning to contribute back bug-fixes, please do so without any further discussion.

If you plan to contribute new features or extensions to the core, please first open an issue and discuss the feature with us. Sending a pull request is fine too, but it will likely be merged more quickly if any design decisions are settled on beforehand in an issue.

We try to keep the R and Python versions feature identical, but new features can be implemented for each method in separate commits.

The following sections will describe how you can submit a pull request for adding enhancements, documentation changes or bug fixes to the codebase.

## 1. Forking the Prophet Repo

You will need your own fork to work on the code. Go to the [prophet project
page](https://github.com/facebook/prophet) and hit the ``Fork`` button. You will
want to clone your fork to your machine:

```
$ git clone https://github.com/your-user-name/prophet.git
$ cd prophet
$ git remote add upstream https://github.com/facebook/prophet.git
```
This creates the directory `prophet` and connects your repository to
the upstream (main project) prophet repository.

## 2. Creating an environment with dependencies

Before starting any development, you'll need to create an isolated prophet
development environment. This should contain the required dependencies.

### Python

- Install either Anaconda [anaconda](https://www.anaconda.com/download/) or [miniconda](https://conda.io/miniconda.html)
- Make sure your conda is up to date (``conda update conda``)
- ``cd`` to the *prophet* source directory that you have cloned

```bash
$ cd python

# with Anaconda
$ conda create -n prophet
$ conda activate prophet

# with venv
$ python3 -m venv prophet
$ source prophet/bin/activate
```

### R

Dependencies can be managed through [``Packrat``](https://rstudio.github.io/packrat/) or [``renv``](https://rstudio.github.io/renv/articles/renv.html).

For ``renv``, you must first initialise a new project local environment.
```R
> setwd("path/to/prophet/R") # set R subdirectory as working directory
> install.packages('renv')
> renv::init()
```

This should also install the dependencies listed in the DESCRIPTION automatically. Any new R packages can be installed as they are needed in the project.

You can save the state of the project:

```R
> renv::snapshot()
```

or load the environment:

```R
> renv::restore()
```

## 3. Building a development version of Prophet

The next step is to build and install the development version of prophet in the environment you have just created.

### Python

```bash
$ python -m pip install -e ".[dev,parallel]"
```

You should be able to import *prophet* from your locally built version:

```bash
$ python  # start an interpreter
>>> import prophet
>>> prophet.__version__
'1.1.2'  # whatever the current github version is
```

This will create the new environment, and not touch any of your existing environments,
nor any existing Python installation.

```bash
# to view your environments:
$ conda info -e

# to return to your root environment::
$ conda deactivate
```

See the full conda docs [here](http://conda.pydata.org/docs).

### R

From the terminal, ``cd`` to ``R`` subdirectory and run:
```bash
$ R CMD INSTALL .
```

This will build and install the local version of the prophet package. Then from the R console you can load the package: ``library(prophet)``.

## 4. Creating a branch

You want your main branch to reflect only production-ready code, so create a
feature branch for making your changes. For example:

```bash
$ git checkout -b new-feature
```

This changes your working directory to the new-feature branch.  Keep any
changes in this branch specific to one bug or feature so it is clear
what the branch brings to *prophet*. You can have many "new-features"
and switch in between them using the ``git checkout`` command.

To update this branch, you need to retrieve the changes from the main branch:

```bash
$ git fetch upstream
$ git rebase upstream/main
```

This will replay your commits on top of the latest *prophet* git `main`.  If this
leads to merge conflicts, you must resolve these before submitting your pull
request.  If you have uncommitted changes, you will need to ``git stash`` them
prior to updating.  This will effectively store your changes and they can be
reapplied after updating.


## 5. Testing with Continuous Integration

Adding tests is one of the most common requests after code is pushed to prophet. Therefore, it is worth getting in the habit of writing tests ahead of time so this is never an issue. Once your pull request is submitted, the Github Actions CI (continuous integration) service automatically triggers Python and R builds for Prophet and runs the tests. A pull-request will be considered for merging when you have an all ‘green’ build. If any tests are failing, then you will get a red ‘X’, where you can click through to see the individual failed tests.

### Python

Prophet uses the ``pytest`` package for running tests in Python and ``testthat`` package for testing in R. All tests should go into the tests subdirectory in either the Python or R folders.

The entire test suite can be run by typing:
```bash
$ python -m pytest prophet/tests/
```

### R


The entire test suite can be run from the R console by installing ``devtools``:

```R
> install.packages('devtools')
> devtools::test()
```

Alternatively the test suite can be also run from the terminal after ``cd`` to the ``tests`` directory
```bash
$ Rscript testthat.R
```

or for just running a single test script like ``test_diagnostics.R`` from the R console:

```R
> library(testthat)
> source('test_diagnostics.R')
```

## 6. Generating documentation

Most of the `doc` pages are generated from [Jupyter notebooks](http://jupyter.org/) in the [notebooks](https://github.com/facebook/prophet/tree/main/notebooks) directory at the base of the source tree.  Please make changes there and then rebuild the docs:

```bash
$ cd docs
$ make notebooks
```

In R, the documentation for the source code must also generated if new parameters are added or a new function is created. This is documented with ``roxygen``.

Run the command below before submitting a PR with any changes to the R code to update the function documentation:

```R
> devtools::document()
```

## 7. Committing your code

Keep style fixes to a separate commit to make your pull request more readable. Once you’ve made changes, you can see them by typing:

```bash
$ git status
```

If you have created a new file, it is not being tracked by git. Add it by typing:

```bash
$ git add path/to/file-to-be-added.py
```

Doing ‘git status’ again should give something like:

```bash
# On branch new-feature
#
#       modified:   /relative/path/to/file-you-added.py
#
```

Now you can commit your changes in your local repository:

```bash
$ git commit -m
```

## 8. Pushing your changes

When you want your changes to appear publicly on your GitHub page, push your forked feature branch’s commits:

```bash
$ git push origin new-feature
```

Here origin is the default name given to your remote repository on GitHub. You can see the remote repositories:

```bash
$ git remote -v
```

If you added the upstream repository as described above you will see something like:

```bash
origin  git@github.com:yourname/prophet.git (fetch)
origin  git@github.com:yourname/prophet.git (push)
upstream	https://github.com/facebook/prophet.git (fetch)
upstream	https://github.com/facebook/prophet.git (push)
```

Now your code is on GitHub, but it is not yet a part of the prophet project. For that to happen, a pull request needs to be submitted on GitHub.

## 9. Review your code

When you’re ready to ask for a code review, file a pull request. Before you do, once again make sure that you have followed all the guidelines outlined in this document regarding code style, tests, performance tests, and documentation. You should also double check your branch changes against the branch it was based on:

1. Navigate to your repository on GitHub – https://github.com/your-user-name/prophet
2. Click on Branches
3. Click on the Compare button for your feature branch
4. Select the base and compare branches, if necessary. This will be `main` and new-feature, respectively.


## 10. Making a pull request

If everything looks good, you are ready to make a pull request. A pull request is how code from a local repository becomes available to the GitHub community and can be reviewed and eventually merged into the `main` version. This pull request and its associated changes will eventually be committed to the `main` branch and available in the next release. To submit a pull request:

1. Navigate to your repository on GitHub
2. Click on the Pull Request button
3. You can then click on Commits and Files Changed to make sure everything looks okay one last time
4. Write a description of your changes in the Preview Discussion tab
5. Click Send Pull Request.

This request then goes to the repository maintainers, and they will review the code. If you need to make more changes, you can make them in your branch, add them to a new commit, push them to GitHub, and the pull request will be automatically updated. Pushing them to GitHub again is done by:

```bash
$ git push origin new-feature
```

This will automatically update your pull request with the latest code and restart the Continuous Integration tests.


## 11. Delete your merged branch

Once your feature branch is merged into ``upstream main``, you can delete your remote branch via the ``Delete branch`` option in the PR and the local copy by running:

```bash
$ git branch -d new-feature
```

## 12. PR checklist

* Write docstrings for any functions that are included.
* Test that the documentation builds correctly. See “Generating documentation”.
* Test your code.
  - Write new tests if needed. See "Testing with Continuous Integration"
  - Test the code using unittest. Running all tests takes a while, so feel free to only run the tests you think are needed based on your PR. CI will catch any failing tests.
* In R, you can also run ``devtools:check()`` for carrying out a number of automated checks all at once, for code problems, documentation, testing, package structure, vignettes etc. This will take a few minutes to run.
* Once you push your changes and make a PR, make sure you use an informative title which summarizes the changes you have made.
* If the PR addresses an issue, please reference it e.g. fixes #1234
====
21:## Installation - PyPI release
22-
23:See [Installation in Python - PyPI release](https://github.com/facebook/prophet#installation-in-python---pypi-release)
24-
25:## Installation - Development version
26-
27:See [Installation in Python - Development version](https://github.com/facebook/prophet#installation-in-python---development-version)
28-
29:### Installation using Docker and docker-compose (via Makefile)
30-
31-Simply type `make build` and if everything is fine you should be able to `make shell` or alternative jump directly to `make py-shell`.
32-
33:To run the tests, inside the container `cd python/prophet` and then `python -m pytest prophet/tests/`
34-
35-### Example usage
36-
37-```python
38-  >>> from prophet import Prophet
39-  >>> m = Prophet()
40-  >>> m.fit(df)  # df is a pandas.DataFrame with 'y' and 'ds' columns
41-  >>> future = m.make_future_dataframe(periods=365)
````

</details>

<details><summary>Bash: Inspect the code the issue names, and local tool versions</summary>

```bash
cd /demo/prophet; B=bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e
git grep -n -i 'isnan\|isnull\|isna(' $B -- python/prophet; git grep -n 'def add_regressor\|def predict_seasonal_components\|def setup_dataframe\|def percentile' $B -- python/prophet; git show $B:python/prophet/forecaster.py | sed -n '/def setup_dataframe/,/def _initialize/p;/def predict_seasonal_components/,/def predict_uncertainty/p'; python3 --version; uv --version; cat /etc/os-release | head -3
```

Output:

```
<persisted-output>
Output too large (84.6KB). Full output saved to: ~/.claude/projects/-home-codespace-demos-runs-prophet-2540-1/[session]/tool-results/bfde6whtq.txt

Preview (first 2KB):
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/forecaster.py:272:                self.holidays['ds'].isnull().any()
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/forecaster.py:273:                or self.holidays['holiday'].isnull().any()
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/forecaster.py:286:                    self.holidays['lower_window'].isnull().any()
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/forecaster.py:287:                    or self.holidays['upper_window'].isnull().any()  # noqa W503
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/forecaster.py:389:        if df['ds'].isnull().any():
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/forecaster.py:398:            if df[name].isnull().any():
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/forecaster.py:700:            if np.isnan(ps):
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/forecaster.py:859:                else df[name].isna()
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/forecaster.py:863:                missing_hist = history_mask & df[name].isna()
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/forecaster.py:2272:        fn = np.nanpercentile if np.isnan(a).any() else np.percentile
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/forecaster.py:360:    def setup_dataframe(self, df: pd.DataFrame, initialize_scales: bool = False) -> pd.DataFrame:
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/forecaster.py:740:    def add_regressor(
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/forecaster.py:1732:    def predict_seasonal_components(self, df: pd.DataFrame) -> pd.DataFrame:
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/forecaster.py:2264:    def percentile(self, a: npt.ArrayLike, *args: Any, **kwargs: Any) -> np.ndarray:
    def setup_dataframe(self, df: pd.DataFrame, initialize_scales: bool = False) -> pd.DataFrame:
...
</persisted-output>
```

</details>

<details><summary>Bash: Confirm the screenshot is still in place</summary>

```bash
chmod 644 /tmp/tmp.ehiWUTcW4W/img.png; ls /tmp/tmp.ehiWUTcW4W; pwd
```

Output:

```
img.png
/demo/prophet
```

</details>

<details><summary>Read: /tmp/tmp.ehiWUTcW4W/img.png</summary>

```json
{"file_path":"/tmp/tmp.ehiWUTcW4W/img.png"}
```

Output:

```
(image)
```

</details>

<details><summary>Bash: Read the regressor and percentile code and local versions</summary>

```bash
cd /demo/prophet; B=bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e
git show $B:python/prophet/forecaster.py > /tmp/tmp.ehiWUTcW4W/f.txt; sed -n '360,440p;835,900p;1732,1790p;2255,2280p' /tmp/tmp.ehiWUTcW4W/f.txt; git grep -n 'regressor' $B -- python/prophet/tests/test_prophet.py | head -40; python3 --version; uname -a; pip list 2>/dev/null | grep -i 'pandas\|numpy\|cmdstan\|prophet'
```

Output:

```
    def setup_dataframe(self, df: pd.DataFrame, initialize_scales: bool = False) -> pd.DataFrame:
        """Prepare dataframe for fitting or predicting.

        Adds a time index and scales y. Creates auxiliary columns 't', 't_ix',
        'y_scaled', and 'cap_scaled'. These columns are used during both
        fitting and predicting.

        Parameters
        ----------
        df: pd.DataFrame with columns ds, y, and cap if logistic growth. Any
            specified additional regressors must also be present.
        initialize_scales: Boolean set scaling factors in self from df.

        Returns
        -------
        pd.DataFrame prepared for fitting or predicting.
        """
        if 'y' in df:  # 'y' will be in training data
            df['y'] = pd.to_numeric(df['y'])
            if np.isinf(df['y'].values).any():
                raise ValueError('Found infinity in column y.')
        if df['ds'].dtype == np.int64:
            df['ds'] = df['ds'].astype(str)
        df['ds'] = pd.to_datetime(df['ds'])
        if df['ds'].dt.tz is not None:
            raise ValueError(
                'Column ds has timezone specified, which is not supported. '
                'Remove timezone.'
            )
        if df['ds'].isnull().any():
            raise ValueError('Found NaN in column ds.')
        for name in self.extra_regressors:
            if name not in df:
                raise ValueError(
                    'Regressor {name!r} missing from dataframe'
                    .format(name=name)
                )
            df[name] = pd.to_numeric(df[name])
            if df[name].isnull().any():
                raise ValueError(
                    'Found NaN in column {name!r}'.format(name=name)
                )
        for props in self.seasonalities.values():
            condition_name = props['condition_name']
            if condition_name is not None:
                if condition_name not in df:
                    raise ValueError(
                        'Condition {condition_name!r} missing from dataframe'
                        .format(condition_name=condition_name)
                    )
                if not df[condition_name].isin([True, False]).all():
                    raise ValueError(
                        'Found non-boolean in column {condition_name!r}'
                        .format(condition_name=condition_name)
                    )
                df[condition_name] = df[condition_name].astype('bool')

        if df.index.name == 'ds':
            df.index.name = None
        df = df.sort_values('ds', kind='mergesort')
        df = df.reset_index(drop=True)

        self.initialize_scales(initialize_scales, df)

        if self.logistic_floor:
            if 'floor' not in df:
                raise ValueError('Expected column "floor".')
        else:
            if self.scaling == "absmax":
                df['floor'] = 0.
            elif self.scaling == "minmax":
                df['floor'] = self.y_min
        if self.growth == 'logistic':
            if 'cap' not in df:
                raise ValueError(
                    'Capacities must be supplied for logistic growth in '
                    'column "cap"'
                )
            if (df['cap'] <= df['floor']).any():
                raise ValueError(
                    'cap must be greater than floor (which defaults to 0).'
        """Populate regressor columns using fitted regressor models if present.

        Returns updated dataframe and optional regressor sample draws.
        """
        regressor_samples: dict[str, npt.NDArray[np.float64]] | None = (
            {} if n_samples else None
        )
        last_history_date = self.history['ds'].max() if self.history is not None else None
        if any(props.get('predictor') is not None for props in self.extra_regressors.values()):
            # The regressor models return their forecasts and samples sorted by
            # ds, so sort the rows the same way (as setup_dataframe does later)
            # to keep each forecast on the row for its own date.
            if df.index.name == 'ds':
                df.index.name = None
            df = df.sort_values('ds', kind='mergesort').reset_index(drop=True)
        for name, props in self.extra_regressors.items():
            predictor = props.get('predictor')
            if props.get('predictor_spec') is None or predictor is None:
                continue
            if name not in df:
                df[name] = np.nan
            future_mask = (
                df['ds'] > last_history_date
                if last_history_date is not None
                else df[name].isna()
            )
            history_mask = ~future_mask
            if history_mask.any():
                missing_hist = history_mask & df[name].isna()
                if missing_hist.any() and self.history is not None and name in self.history:
                    hist_lookup = self.history.set_index('ds')[name]
                    props = self.extra_regressors[name]
                    hist_lookup = hist_lookup * props['std'] + props['mu']
                    df.loc[missing_hist, name] = hist_lookup.reindex(
                        df.loc[missing_hist, 'ds']
                    ).to_numpy()
            if future_mask.any():
                future_dates = df.loc[future_mask, 'ds']
                reg_future = pd.DataFrame({'ds': future_dates})
                logger.info(
                    "Running regressor model '%s' for %d future dates",
                    name,
                    len(reg_future),
                )
                reg_pred = predictor.predict(reg_future)
                df.loc[future_mask, name] = reg_pred['yhat'].to_numpy()
                if n_samples and regressor_samples is not None:
                    sample_dict = predictor.predictive_samples(reg_future)
                    reg_samples = sample_dict['yhat']
                    samples_full = np.tile(
                        df[name].to_numpy()[:, None], (1, reg_samples.shape[1])
                    )
                    # Use boolean indexing on ndarray, not pandas ExtensionArray 2D slice.
                    samples_full[future_mask.to_numpy(), :] = reg_samples
                    regressor_samples[name] = samples_full
                    logger.info(
                        "Collected %d predictive samples for regressor '%s'",
                        reg_samples.shape[1],
                        name,
                    )
            elif n_samples and regressor_samples is not None:
                n_draws = n_samples if isinstance(n_samples, int) else 1
                regressor_samples[name] = np.tile(
                    df[name].to_numpy()[:, None], (1, n_draws)
                )
        if regressor_samples is not None and len(regressor_samples) == 0:
    def predict_seasonal_components(self, df: pd.DataFrame) -> pd.DataFrame:
        """Predict seasonality components, holidays, and added regressors.

        Parameters
        ----------
        df: Prediction dataframe.

        Returns
        -------
        Dataframe with seasonal components.
        """
        seasonal_features, _, component_cols, _ = (
            self.make_all_seasonality_features(df)
        )
        if self.uncertainty_samples:
            lower_p = 100 * (1.0 - self.interval_width) / 2
            upper_p = 100 * (1.0 + self.interval_width) / 2

        X = seasonal_features.values
        data = {}
        for component in component_cols.columns:
            beta_c = self.params['beta'] * component_cols[component].values

            comp = np.matmul(X, beta_c.transpose())
            assert self.component_modes is not None
            if component in self.component_modes['additive']:
                comp *= self.y_scale
            data[component] = np.nanmean(comp, axis=1)
            if self.uncertainty_samples:
                # pyrefly:ignore[unbound-name]
                data[component + '_lower'] = self.percentile(comp, lower_p, axis=1)
                # pyrefly:ignore[unbound-name]
                data[component + '_upper'] = self.percentile(comp, upper_p, axis=1)
        return pd.DataFrame(data)

    def predict_uncertainty(
        self,
        df: pd.DataFrame,
        vectorized: bool,
        regressor_samples: dict[str, npt.NDArray[np.float64]] | None = None,
    ) -> pd.DataFrame:
        """Prediction intervals for yhat and trend.

        Parameters
        ----------
        df: Prediction dataframe.
        vectorized: Whether to use a vectorized method for generating future draws.
        regressor_samples: Optional draws for regressor values (already standardized)
            aligned with df.

        Returns
        -------
        Dataframe with uncertainty intervals.
        """
        sim_values = self.sample_posterior_predictive(df, vectorized, regressor_samples)

        lower_p = 100 * (1.0 - self.interval_width) / 2
        upper_p = 100 * (1.0 + self.interval_width) / 2

        df = self.setup_dataframe(df)
        if regressor_samples:
            standardized_samples = {}
            for name, samples in regressor_samples.items():
                props = self.extra_regressors[name]
                standardized_samples[name] = (samples - props['mu']) / props['std']
            regressor_samples = standardized_samples
        return self.sample_posterior_predictive(df, vectorized, regressor_samples)

    def percentile(self, a: npt.ArrayLike, *args: Any, **kwargs: Any) -> np.ndarray:
        """
        We rely on np.nanpercentile in the rare instances where there
        are a small number of bad samples with MCMC that contain NaNs.
        However, since np.nanpercentile is far slower than np.percentile,
        we only fall back to it if the array contains NaNs. See
        https://github.com/facebook/prophet/issues/1310 for more details.
        """
        fn = np.nanpercentile if np.isnan(a).any() else np.percentile
        return fn(a, *args, **kwargs)

    def make_future_dataframe(
        self, periods: int, freq: str | None = 'D', include_history: bool = True
    ) -> pd.DataFrame:
        """Simulate the trend using the extrapolated generative model.

        Parameters
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/tests/test_prophet.py:735:        # Model with holidays, seasonalities, and extra regressors
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/tests/test_prophet.py:746:        m.add_regressor("binary_feature", mode="additive")
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/tests/test_prophet.py:747:        m.add_regressor("numeric_feature")
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/tests/test_prophet.py:762:            "extra_regressors_additive",
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/tests/test_prophet.py:770:            "extra_regressors_multiplicative",
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/tests/test_prophet.py:1077:    def test_added_regressors(self, daily_univariate_ts, backend):
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/tests/test_prophet.py:1079:        m.add_regressor("binary_feature", prior_scale=0.2)
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/tests/test_prophet.py:1080:        m.add_regressor("numeric_feature", prior_scale=0.5)
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/tests/test_prophet.py:1081:        m.add_regressor("numeric_feature2", prior_scale=0.5, mode="multiplicative")
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/tests/test_prophet.py:1082:        m.add_regressor("binary_feature2", standardize=True)
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/tests/test_prophet.py:1088:            # Require all regressors in df
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/tests/test_prophet.py:1093:        assert m.extra_regressors["binary_feature"] == {
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/tests/test_prophet.py:1102:        assert m.extra_regressors["numeric_feature"]["prior_scale"] == 0.5
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/tests/test_prophet.py:1103:        assert m.extra_regressors["numeric_feature"]["mu"] == 254.5
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/tests/test_prophet.py:1104:        assert m.extra_regressors["numeric_feature"]["std"] == pytest.approx(147.368585, abs=1e-5)
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/tests/test_prophet.py:1105:        assert m.extra_regressors["numeric_feature2"]["mode"] == "multiplicative"
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/tests/test_prophet.py:1106:        assert m.extra_regressors["binary_feature2"]["prior_scale"] == 10.0
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/tests/test_prophet.py:1107:        assert m.extra_regressors["binary_feature2"]["mu"] == pytest.approx(0.1960784, abs=1e-5)
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/tests/test_prophet.py:1108:        assert m.extra_regressors["binary_feature2"]["std"] == pytest.approx(0.3974183, abs=1e-5)
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/tests/test_prophet.py:1134:        # future dataframe also requires regressor values
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/tests/test_prophet.py:1141:        assert fcst["extra_regressors_additive"][0] == pytest.approx(
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/tests/test_prophet.py:1144:        assert fcst["extra_regressors_multiplicative"][0] == pytest.approx(
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/tests/test_prophet.py:1148:            fcst["yearly"][0] + fcst["weekly"][0] + fcst["extra_regressors_additive"][0]
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/tests/test_prophet.py:1151:            fcst["extra_regressors_multiplicative"][0]
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/tests/test_prophet.py:1157:    def test_constant_regressor(self, daily_univariate_ts, backend):
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/tests/test_prophet.py:1161:        m.add_regressor("constant_feature")
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/tests/test_prophet.py:1163:        assert m.extra_regressors["constant_feature"]["std"] == 1
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/tests/test_prophet.py:1165:    def _make_regressor_df(self):
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/tests/test_prophet.py:1175:    def test_regressor_predictor_affects_predict_outputs(self, backend):
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/tests/test_prophet.py:1176:        df = self._make_regressor_df()
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/tests/test_prophet.py:1181:        base.add_regressor("reg")
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/tests/test_prophet.py:1186:        pred.add_regressor("reg", regressor_predictor=True)
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/tests/test_prophet.py:1201:    def test_regressor_predictor_cross_validation_metrics(self, backend):
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/tests/test_prophet.py:1202:        df = self._make_regressor_df()
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/tests/test_prophet.py:1205:        base.add_regressor("reg")
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/tests/test_prophet.py:1216:        pred.add_regressor("reg", regressor_predictor=True)
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/tests/test_prophet.py:1234:    def test_regressor_predictor_used_for_future(self, backend, monkeypatch):
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/tests/test_prophet.py:1243:        m.add_regressor("extra", regressor_predictor=True)
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/tests/test_prophet.py:1250:            if getattr(self, "_regressor_name", None):
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:python/prophet/tests/test_prophet.py:1251:                calls.append(self._regressor_name)
Python 3.14.2
Linux [host] 6.8.0-1073-azure #82~22.04.1-Ubuntu SMP Tue Oct 27 22:13:07 UTC 2026 x86_64 x86_64 x86_64 GNU/Linux
```

</details>

The screenshot shows the call path but not the data. I'll check what the docs promise for regressors and how the existing tests call `cross_validation`, then delete my scratch files.

<details><summary>Bash: Check regressor docs and existing cross-validation tests, then remove scratch files</summary>

```bash
cd /demo/prophet; B=bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e
git grep -n -i 'regressor' $B -- docs/_docs | cut -c1-900 | grep -i 'numeric\|must\|known\|dtype\|integer\|binary' | head
echo ---; git grep -n 'Int64\|Float64' $B -- python/prophet
echo ---; git show $B:python/prophet/tests/test_diagnostics.py | sed -n 1,75p; git show $B:python/prophet/tests/conftest.py; git show $B:python/prophet/tests/data.csv | wc -l
rm -r /tmp/tmp.ehiWUTcW4W; git status --short
```

Output:

```
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:docs/_docs/additional_topics.md:163:Note that forecasting with exogenous regressors is only effective when we can be confident in the future values of the regressor. The example above is relevant to causal inference using time series, where we want to understand what `y` would have looked like for a past time period, and hence the exogenous regressor values are known.
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:docs/_docs/non-daily_data.md:193:In monthly data, yearly seasonality can also be modeled with binary extra regressors. In particular, the model can use 12 extra regressors like `is_jan`, `is_feb`, etc. where `is_jan` is 1 if the date is in Jan and 0 otherwise. This approach would avoid the within-month unidentifiability seen above. Be sure to use `yearly_seasonality=False` if monthly extra regressors are being added.
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:docs/_docs/seasonality,_holiday_effects,_and_regressors.md:757:NFL Sundays could also have been handled using the "holidays" interface described above, by creating a list of past and future NFL Sundays. The `add_regressor` function provides a more general interface for defining extra linear regressors, and in particular does not require that the regressor be a binary indicator. Another time series could be used as a regressor, although its future values would have to be known.
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:docs/_docs/seasonality,_holiday_effects,_and_regressors.md:765:The `add_regressor` function has optional arguments for specifying the prior scale (holiday prior scale is used by default) and whether or not the regressor is standardized - see the docstring with `help(Prophet.add_regressor)` in Python and `?add_regressor` in R. Note that regressors must be added prior to model fitting. Prophet will also raise an error if the regressor is constant throughout the history, since there is nothing to fit from it.
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:docs/_docs/seasonality,_holiday_effects,_and_regressors.md:769:The extra regressor must be known for both the history and for future dates. It thus must either be something that has known future values (such as `nfl_sunday`), or something that has separately been forecasted elsewhere. The weather regressors used in the notebook linked above is a good example of an extra regressor that has forecasts that can be used for future values. 
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:docs/_docs/seasonality,_holiday_effects,_and_regressors.md:796:In the examples above, regressor values are linked to holidays / calendar events, so their future values are known and can be set directly in the `future` DataFrame and passed to `.predict()`.
bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e:docs/_docs/seasonality,_holiday_effects,_and_regressors.md:800:In multi-stage prediction pipelines, future regressor values are unknown and carry uncertainty. As of Prophet v1.4.0 there is support for nested Prophet models (one per extra_regressor) that integrate natively with `.predict()` and `cross_validate()`.
---
---
# Copyright (c) Facebook, Inc. and its affiliates.

# This source code is licensed under the MIT license found in the
# LICENSE file in the root directory of this source tree.

import datetime
import concurrent.futures
import itertools
from types import SimpleNamespace

import numpy as np
import pandas as pd
import pytest

from prophet import Prophet, diagnostics


@pytest.fixture(scope="module")
def ts_short(daily_univariate_ts):
    return daily_univariate_ts.head(100)


class CustomParallelBackend:
    def map(self, func, *iterables):
        results = [func(*args) for args in zip(*iterables)]
        return results


def make_cross_validation_model():
    return SimpleNamespace(
        history=pd.DataFrame(
            {
                "ds": pd.date_range("2020-01-01", periods=10, freq="D"),
                "y": np.arange(10, dtype=float),
            }
        ),
        seasonalities={},
        uncertainty_samples=0,
    )


PARALLEL_METHODS = [None, "processes", "threads", CustomParallelBackend()]
try:
    from dask.distributed import Client

    client = Client(processes=False)  # noqa
    PARALLEL_METHODS.append("dask")
except ImportError:
    pass

@diagnostics.register_performance_metric
def mase(df, w):
    """Mean absolute scale error

        Parameters
        ----------
        df: Cross-validation results dataframe.
        w: Aggregation window size.

        Returns
        -------
        Dataframe with columns horizon and mase.
    """
    e = (df['y'] - df['yhat'])
    d = np.abs(np.diff(df['y'])).sum()/(df['y'].shape[0]-1)
    se = np.abs(e/d)
    if w < 0:
        return pd.DataFrame({'horizon': df['horizon'], 'mase': se})
    return diagnostics.rolling_mean_by_h(
        x=se.values, h=df['horizon'].values, w=w, name='mase'
    )

class TestCrossValidation:
    @pytest.mark.parametrize("parallel_method", PARALLEL_METHODS)
    def test_cross_validation(self, ts_short, parallel_method, backend):
from pathlib import Path

import pandas as pd
import pytest


@pytest.fixture(scope="package")
def daily_univariate_ts() -> pd.DataFrame:
    """Daily univariate time series with 2 years of data"""
    return pd.read_csv(Path(__file__).parent / "data.csv", parse_dates=["ds"])


@pytest.fixture(scope="package")
def subdaily_univariate_ts() -> pd.DataFrame:
    """Sub-daily univariate time series"""
    return pd.read_csv(Path(__file__).parent / "data2.csv", parse_dates=["ds"])


@pytest.fixture(scope="package")
def large_numbers_ts() -> pd.DataFrame:
    """Univariate time series with large values to test scaling"""
    return pd.read_csv(Path(__file__).parent / "data3.csv", parse_dates=["ds"])


def pytest_configure(config):
    config.addinivalue_line("markers", "slow: mark tests as slow (include in run with --test-slow)")


def pytest_addoption(parser):
    parser.addoption("--test-slow", action="store_true", default=False, help="Run slow tests")
    parser.addoption(
        "--backend",
        nargs="+",
        default=["CMDSTANPY"],
        help="Probabilistic Programming Language backend to perform tests with.",
    )


def pytest_collection_modifyitems(config, items):
    if config.getoption("--test-slow"):
        return
    skip_slow = pytest.mark.skip(reason="Skipped due to the lack of '--test-slow' argument")
    for item in items:
        if "slow" in item.keywords:
            item.add_marker(skip_slow)


def pytest_generate_tests(metafunc):
    """
    For each test, if `backend` is used as a fixture, add a parametrization equal to the value of the
    --backend option.

    This is used to re-run the test suite for different probabilistic programming language backends
    (e.g. cmdstanpy, numpyro).
    """
    if "backend" in metafunc.fixturenames:
        metafunc.parametrize("backend", metafunc.config.getoption("backend"))
511
```

</details>

I can't write the test yet. The issue shows the error and where it happens, but not the data that causes it. I haven't built or run anything, created a worktree or written a test.

**What the issue does give**
- **Symptom:** "TypeError: ufunc 'isnan' not supported for the input types"
- **Call path, from the screenshot:** `cross_validation(m, initial=initial, period =period, horizon=horizon, parallel=False)` → `predict` → `predict_seasonal_components` → `percentile`

## Missing details

1. **Which integer type is the regressor?** The issue only says "The datatype of the regressor in the dataframe is 'int'". That fits both NumPy `int64` and pandas' nullable `Int64`.
   - **Candidate:** nullable `Int64`. The error means `np.isnan` got an array type it can't handle, typically `object`, and nullable columns can become `object` when converted to NumPy. Existing tests already cover ordinary numeric regressors, and none mention `Int64`.

2. **What data, model settings and cross-validation windows should I use?** The issue gives none of them.
   - **Candidate:** the first 100 rows of the project's `data.csv`, with a non-constant 0/1 regressor:
   ```python
   df = pd.read_csv("prophet/tests/data.csv", parse_dates=["ds"]).head(100)
   df["reg"] = pd.Series([i % 2 for i in range(len(df))], dtype="Int64")
   m = Prophet()
   m.add_regressor("reg")
   m.fit(df)
   cross_validation(m, initial="60 days", period="10 days", horizon="10 days", parallel=None)
   ```
   I used `parallel=None` because it's the documented way to turn parallelism off. The reporter used `parallel=False`, and I can use that instead.

3. **What should happen instead?** The issue doesn't say, and I found no statement about integer types in the docs.
   - **Candidate:** cross-validation finishes without an error, and its forecasts match those from the same values stored as `int64`.

The reporter's Prophet, pandas and NumPy versions are also missing. The screenshot shows only Python 3.11. You don't need to supply these, but they could matter if the bug doesn't reproduce.

## Commands
- **Commands to approve:** none. The issue doesn't contain any.
- **Build:** `python -m pip install -U --editable ".[dev,parallel]"`, from `.github/workflows/build-and-test.yml`. I'd run it in a separate virtual environment. It downloads the project's dependencies.
- **Test:** `python -m pytest prophet/tests/`, from the same file.
- **Base commit:** `bc14ac2f7a14b70e4f3755b108acb5ccd6b2265e`, the latest on `origin/main`.

**Instructions in the issue:** none found.

**Warning:** building and testing Prophet runs its code on your machine. Use a container if you don't trust it.

**Do you confirm all three candidates?** If so, reply "yes to all". Otherwise, send corrections, ideally the reporter's `df.dtypes` and model setup. If `Int64` doesn't show the error, I'll report that and won't try other types without asking you.
