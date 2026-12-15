# Python scripts

Maintainer-facing Python tooling for ParseISP.jl. Same rule as `scripts/`'s Julia scripts: not part of the package API, not run by `Pkg.test()`, run manually.

Workbook tools:

- [`isp2024_workbook/`](isp2024_workbook/README.md) — workbook-first inspection of all 76 2024 ISP worksheets with exact populated-cell accounting, explicit semantic source reads, formula/link fidelity, and non-cell object inventory.
- [`isp2026_workbook/`](isp2026_workbook/README.md) — discovery and semantic parsing for the 2026 ISP Inputs and Assumptions workbook.

Trace investigations:

- [`rez_granularity/`](rez_granularity/README.md) — utility-VRE REZ coverage, general mapping rules, and Core bus-capacity reconciliation for the 2024 and 2026 ISP.
- [`ess_rez_granularity/`](ess_rez_granularity/README.md) — source-backed storage locations and REZ network memberships across both editions and all six scenario models, with an executed Jupytext notebook.
- [`isp2026_hydro/investigate_isp2026_hydro_reftrace5000_copies.py`](isp2026_hydro/investigate_isp2026_hydro_reftrace5000_copies.py) — compares the repeated hydrological years inside the 2026 ISP RefYear5000 hydro traces, with plots and assertions. Paired with its `.ipynb`; run it with `scripts/run_notebooks.sh`. Set `PARSEISP_2026_SCENARIO` to check another scenario.

## Setup

```sh
python3 -m venv .venv   # or reuse an existing ParseISP.jl Python environment
source .venv/bin/activate
pip install -r scripts/python/requirements.txt  # pru -r scripts/python/requirements.txt if pru installed
```

`requirements.txt` pins `openpyxl`/`pandas` to the tested versions. It requires Python 3.14+ but does not pin an exact Python version.

## Jupytext

```py
jupytext --set-formats "scripts/python/scratch//ipynb,scripts/python/scratch//py:percent" "scripts/python/scratch/*.ipynb"
jupytext --set-formats "scripts/python/scratch//ipynb,scripts/python/scratch//py:percent" "scripts/python/scratch/*.py"
```

These commands configure paired-file metadata. For ESS proof pairs, the `.py`
file is authoritative; use the proof runner below to update and execute its
`.ipynb` counterpart. Do not use bidirectional `jupytext --sync` for ESS proof
refreshes.

## Running the 2026 ISP workbook tool

```sh
python scripts/python/isp2026_workbook/assemble.py
python scripts/python/eda_isp2026_inputs_workbook_tables.py
python scripts/python/parse_isp2026_inputs_workbook_tables.py
```

`assemble.py` is the entry point that matters. The two files it writes (`eda_isp2026_inputs_workbook_tables.py`, `parse_isp2026_inputs_workbook_tables.py`) are generated output, not tracked in this repository. Run `assemble.py` after editing anything under `isp2026_workbook/discovery/` or `isp2026_workbook/parsing/`. Never hand-edit the two generated files — `assemble.py` overwrites them on its next run.

Both generated scripts read the real workbook via the `PARSEISP_2026_INPUTS_WORKBOOK` environment variable. It defaults to `data/ISP26/pisp-downloads/2026-isp-inputs-and-assumptions-workbook.xlsm`, the repo's existing local, gitignored 2026 ISP data cache. This repository does not contain or download that workbook. Point the env var at a different copy if needed:

```sh
PARSEISP_2026_INPUTS_WORKBOOK=/path/to/workbook.xlsm \
  python scripts/python/eda_isp2026_inputs_workbook_tables.py
```

## Running the 2024 ISP workbook tool

```sh
python scripts/python/isp2024_workbook/assemble.py
python scripts/python/eda_isp2024_inputs_workbook_tables.py
python scripts/python/parse_isp2024_inputs_workbook_tables.py
```

The generated 2024 ISP scripts use `PARSEISP_2024_INPUTS_WORKBOOK` and default to `data/ISP24/pisp-downloads/2024-isp-inputs-and-assumptions-workbook.xlsx`.

`parse_isp2024_inputs_workbook_tables.py` reads titles, notes, and physical tables as separate requests where the workbook supports that structure. It also keeps navigation cells, formula/helper regions, and mixed-layout content explicit so that complete cell coverage does not require assigning false table semantics.

## Running the ESS proof

The winter-timeslice proof uses Julia's `Parquet2` package. Set
`PARSEISP_2026_JULIA_PROJECT` to a configured ParseISP project when the active
checkout lacks `Manifest.toml`; proof inputs remain in the active checkout.

The TAS proof queries the 2026 candidate reader. Set
`PARSEISP_2026_CATALOGUE_PROJECT` to the ParseISP source to assess when the
active project lacks candidate-specific duration handling. The proof reports
the reader revision and whether that source contains uncommitted changes.

```sh
scripts/run_notebooks.sh \
  scripts/python/scratch/build_isp2026_ess_residuals_matrix.py \
  scripts/python/scratch/proof_isp2026_ess_shoalhaven_residual.py \
  scripts/python/scratch/proof_isp2026_ess_phoenix_residual.py \
  scripts/python/scratch/proof_isp2026_ess_nq_kidston_residual.py \
  scripts/python/scratch/proof_isp2026_ess_snw_eraring_bb2_residual.py \
  scripts/python/scratch/proof_isp2026_ess_winter_fy_mw.py \
  scripts/python/scratch/proof_isp2026_ess_sq_wivenhoe_residual.py \
  scripts/python/scratch/proof_isp2026_ess_named_core_vs_iasr_depth.py \
  scripts/python/scratch/proof_isp2026_ess_cnsw_shallow_residual.py \
  scripts/python/scratch/proof_isp2026_ess_nq_shallow_named_lifecycle.py \
  scripts/python/scratch/proof_isp2026_ess_plexos_buildability_gate.py \
  scripts/python/scratch/proof_isp2026_ess_snsw_shallow_small_named_storage.py \
  scripts/python/scratch/proof_isp2026_ess_tas_deep_continuous_build.py \
  scripts/python/scratch/proof_isp2026_ess_new_entrant_sequential_reconstruction.py \
  scripts/python/scratch/proof_isp2026_ess_dispatchable_built_retired.py \
  scripts/python/scratch/proof_isp2026_ess_new_entrant_rez_granularity.py
```

For paired notebooks, the `.py` Jupytext file is authoritative; the runner
updates the `.ipynb` from it before execution. Standalone `.py` proofs with no
paired notebook are run directly.
