# Contributing

This guide is for contributors working from a local checkout of ParseISP.jl.
For package installation and a first dataset build, begin with the [Quickstart](quickstart.md).

## Set up a development workspace

ParseISP.jl requires Julia 1.11 or newer; install the latest release from [julialang.org/downloads](https://julialang.org/downloads/).
Clone the canonical repository, then instantiate the package and documentation environments separately:

```sh
git clone https://github.com/ARPST-UniMelb/ParseISP.jl.git
cd ParseISP.jl
julia --project=. -e 'using Pkg; Pkg.instantiate()'
julia --project=test -e 'using Pkg; Pkg.instantiate()'
julia --project=docs -e 'using Pkg; Pkg.instantiate()'
```

The root environment contains ParseISP and its runtime dependencies.
The `test/` environment contains the packages that the tests use, such as Aqua.
The `docs/` environment contains Documenter, Literate, and the packages used by the documentation workflow.
`docs/Project.toml` resolves ParseISP from the same checkout through `ParseISP = {path = ".."}`.

Local `Manifest.toml` files are ignored by Git.
After pulling commits that change dependencies in `Project.toml`, re-resolve your existing environments before running tests or building the documentation:

```sh
julia --project=. -e 'using Pkg; Pkg.resolve()'
julia --project=docs -e 'using Pkg; Pkg.resolve()'
```

## Data directory layout

Repository examples and data-backed documentation use one directory per edition, `data/ISP26/` and `data/ISP24/`.
The public APIs take the input and output paths as arguments, so this layout is a repository convention.

```text
data/
└── <edition>/
    ├── pisp-downloads/   # downloaded and extracted AEMO source data
    │   └── Auxiliary/    # ParseISP-made intermediates
    ├── pisp-datasets/    # ParseISP static tables and schedules
    └── pisp-reports/     # AEMO report PDFs
```

`Auxiliary/` contains tables that ParseISP derives from AEMO's files, such as the Core outlook in Parquet, and not AEMO publications.
Every dataset build replaces these tables, and `save_auxiliary_csv = true` also writes them as CSV.

## Optional `pre-commit` convenience

`pre-commit` formats the changed files before each commit, with JuliaFormatter for Julia files and Ruff for Python files.
It is not required to contribute or commit.
The Julia hook uses the default Julia environment, so JuliaFormatter must be installed there: `julia -e 'using Pkg; Pkg.add("JuliaFormatter")'`.
To install `pre-commit`, run these commands from the repository root:

```sh
uv venv
source .venv/bin/activate
uv pip install pip pre-commit
pre-commit install
```

To run the hooks manually on staged files, use:

```sh
pre-commit run
```

## Run contributor checks

Run these checks from the repository root:

| Check | Command |
| --- | --- |
| Package tests | `julia --project=. -e 'using Pkg; Pkg.test()'` |
| Documentation check | `julia --project=docs docs/check.jl` |

The documentation check is data-free.
Package tests that need AEMO's files skip when the files are absent.
The builder regressions also skip until you set both variables of their edition, such as `PARSEISP_RUN_BUILDER_2026_INTEGRATION=1` and `PARSEISP_2026_INPUT_ROOT` for the 2026 ISP, because they do not use the default folders below.
Julia counts a skipped test in the `Broken` column of the test summary, so `Broken` in a run's totals does not mean a test failed.
A few tests also skip when the `zip` or `unzip` command-line tool is missing.

The other tests read AEMO's files from `data/ISP24/pisp-downloads` and `data/ISP26/pisp-downloads`.
Set `PARSEISP_2024_INPUT_ROOT` or `PARSEISP_2026_INPUT_ROOT` to use files kept elsewhere.

Continuous integration uploads line coverage to Codecov.
`Pkg.test(; coverage=true)` writes `*.cov` files beside the sources, and `./scripts/test_coverage.sh` runs the tests with coverage and prints a per-file summary with [Coverage.jl](https://github.com/JuliaCI/Coverage.jl), which you install in your own environment.

## Check documentation changes

Use the workflow that matches the documentation source being changed.

### Maintained Markdown

For changes to maintained Markdown under `docs/src/`, build and open the site directly from the committed generated pages:

```sh
julia --project=docs docs/make.jl
open docs/build/index.html  # macOS; xdg-open on Linux, start on Windows
```

### Literate pages

For changes under `docs/literate/`, regenerate the affected pages before building the site:

```sh
julia --project=docs docs/render_changed.jl
julia --project=docs docs/make.jl
open docs/build/index.html  # macOS; xdg-open on Linux, start on Windows
```

Inspect the generated Markdown and figures after rendering.
Before committing regenerated published pages, run the complete render and rebuild the site:

```sh
julia --project=docs docs/render_literate.jl
julia --project=docs docs/make.jl
open docs/build/index.html  # macOS; xdg-open on Linux, start on Windows
```

Literate pages that read AEMO's files or ParseISP's datasets need them in the folders of the [data directory layout](#Data-directory-layout).
The maintainer guide in [`docs/README.md`](https://github.com/ARPST-UniMelb/ParseISP.jl/blob/main/docs/README.md) defines the detailed registry, data-preflight, render-selection, and publication workflow.
Its **Prepare local data for complete regeneration** section provides the downloads and exact 2024 ISP and 2026 ISP dataset configurations required to regenerate every published Literate page.
