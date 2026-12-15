# Scripts

Maintainer-facing tooling for ParseISP.jl.
These are not part of the package API and are not run by `Pkg.test()`.
Run them manually from the repo root.

| Script | Purpose |
| --- | --- |
| [`generate_isp_source_manifest.jl`](#generate_isp_source_manifestjl) | Regenerate one edition's shipped source manifest from a complete, freshly downloaded and verified AEMO source set. |
| [`generate_vre_rating_traces.jl`](#generate_vre_rating_tracesjl) | Regenerate one edition's committed wind and solar station trace table from its PLEXOS models. |
| [`audit_pipeline_regression_2024.jl`](#audit_pipeline_regression_2024jl) | Compare 2024 ISP builds of fixed cases on sliced AEMO sources against the committed baseline. |
| [`audit_pipeline_regression_2026.jl`](#audit_pipeline_regression_2026jl) | Run the released-source 2026 ISP builder regression against an already-populated local source tree. |
| [`audit_source_spec_equivalence.jl`](#audit_source_spec_equivalencejl) | Prove that `ParseISP`'s declarative `source_spec`-based reads return the same data as literal, hardcoded workbook/sheet/range reads. |
| [`audit_isp2026_distributed_solar.jl`](#audit_isp2026_distributed_solarjl) | Audit the full local 2026 ISP Core Distributed Resources solar census across every shared financial year and subregion. |
| [`audit_isp2026_rooftop_reftrace5000.jl`](#audit_isp2026_rooftop_reftrace5000jl) | Compare all generated 2026 ISP RTPV `RefYear5000` caches with the official model-side RTPV `RefYear5000` files and fingerprint historical source candidates. |
| [`test_coverage.sh`](#test_coveragesh) | Run the test suite with coverage instrumentation and print/write a coverage report. |
| [`clean_cov.sh`](#clean_covsh) | Delete stray `*.cov` files left behind by coverage runs. |

All Julia scripts expect to be run with the package environment active:

```sh
julia --project=. scripts/<script>.jl ...
```

## `audit_isp2026_distributed_solar.jl`

Reads an already-populated local 2026 ISP source tree and checks the three
released Core scenarios across every shared financial year and all 15
subregions. It verifies the positive ODR consumer set, representative
FY-specific project reconciliations, and fallback-average flags. The script
does not invoke a builder or downloader; a missing local source tree fails
immediately.

```sh
julia --project=. scripts/audit_isp2026_distributed_solar.jl \
  --data-root data/ISP26/pisp-downloads
```

## `audit_isp2026_rooftop_reftrace5000.jl`

Compares the generated RTPV `RefYear5000` cache with AEMO's official model-side
RTPV `RefYear5000` files for calendar years 2026–2050, all three Core
scenarios, and POE10. It also compares each official half-year against every
available historical RTPV candidate from `RefYear2011` through `RefYear2025`
for every half-year whose maximum difference exceeds 1.0 trace unit. All
smaller differences remain in the all-year comparison table; the threshold
only limits the expensive source-fingerprint sweep.
The script writes comparison, candidate-fingerprint, and 1 July boundary-jump
tables to the requested output directory. It requires the complete generated
RTPV cache first and fails before reading data if any expected cache file is
missing.
The comparison output labels January–June and July–December blocks with their
financial-year window; the official model-side product begins on 1 July 2026,
so the 2026 January–June block has no official rows to compare.

```sh
julia --project=. scripts/audit_isp2026_rooftop_reftrace5000.jl \
  data/ISP26/pisp-downloads \
  /path/to/rtpv-reftrace5000-study
```

The generated cache is Parquet, partitioned by scenario, POE, and calendar
year under `Traces/refyear5000/`; the official AEMO files remain separate.

## `python/`

Maintainer-facing Python tooling — same "not the package API, run manually" rule as the Julia scripts above. Python gives a shorter iteration loop than Julia for interactive spreadsheet forensics. See [`python/README.md`](python/README.md) for setup and [`python/isp2026_workbook/README.md`](python/isp2026_workbook/README.md) for what the 2026 ISP workbook-discovery/parsing toolkit does.

## `test/`

Tests for this directory's own tooling (the 2026 ISP builder regression and the source-manifest generator), not for `src/`, live here rather than under the package's `test/`. They are not run by `Pkg.test()`; run them directly:

```sh
julia --project=. scripts/test/runtests.jl
```

## `generate_isp_source_manifest.jl`

Regenerates the source contract used to recognize already-extracted ISP source archives and direct files. Run it for one edition at a time:

```sh
julia --project=. scripts/generate_isp_source_manifest.jl --edition 2024 --data-root data/ISP24/pisp-downloads
julia --project=. scripts/generate_isp_source_manifest.jl --edition 2026 --data-root data/ISP26/pisp-downloads
```

This script is the only supported way to update `src/source_manifests/ParseISP-<edition>-source-manifest.jl`; do not edit those generated files by hand. By default (`--refresh false`), it verifies each source directly against what's already on disk: a direct file must exist, and an archive must exist and be listable (`unzip -Z1`) — no network transfer of the sources themselves, no `unzip -o` write, and **no requirement that the archive has already been extracted**. An archive that's only been downloaded, never extracted, still generates a manifest entry from its own listing; whether it counts as "present" for a future download guard is decided at runtime (`manifest_entry_present`), not at generation time. The resulting manifest reflects whatever bytes happen to already be on disk, not necessarily a freshly-reacquired-from-AEMO copy, so it cannot detect that AEMO has since replaced a same-named archive's contents upstream. If a source is known to have changed upstream since the local copy was downloaded, a manifest built this way pins the old contents.

Pass `--refresh true` to force a full refresh instead: this downloads every known source for the selected edition with `overwrite = true` (even ones already on disk), extracts without deleting archives, verifies every archive member or direct file, checks duplicate identities and cross-archive path collisions, then round-trip-validates the generated Julia source before replacing the existing manifest. This is a real re-download and re-extraction of everything, every time, so it requires network access and enough free disk space for a fresh copy of every source — a deliberate "force" switch, not the default. Any incomplete source leaves the existing manifest untouched.

Review the complete `git diff` of the regenerated manifest before committing it. A manifest update changes ParseISP's declared source contract, including the source URLs and the exact extracted file set that can satisfy a future download guard.

## `generate_vre_rating_traces.jl`

Reads the three scenario PLEXOS models of one edition and writes `src/parameters/vre<edition>ISP.jl`, which maps each named wind and solar generator to the trace file its `Rating` names. AEMO has retracted the 2026 ISP PLEXOS models from its ISP publication, so ParseISP keeps this table in the package instead of reading the models when it builds ([PLEXOS model reads](../docs/src/maintainers/isp2026-pipeline.md#plexos-model-reads)). The script fails if the three scenario models name different files.

```sh
julia --project=. scripts/generate_vre_rating_traces.jl 2026 data/ISP26/pisp-downloads
```

## `audit_pipeline_regression_2024.jl`

Builds seven fixed 2024 ISP cases with `build_ISP24_datasets` from the sliced AEMO sources in `test/data/isp2024/pisp-downloads` and compares every output table with the Arrow baseline in `test/data/isp2024/pisp-baselines/<case>/tables/`. The cases cover all three scenarios, the financial-year boundary, a September to October window, a window starting on 2024-07-01, POE 50, reference years 4006, 2011, 2012, 2013, and 2014, a build without traces, and the Kurri Kurri commissioning date. Rows are matched by asset name, so renumbered ids alone are not a difference. Any added, removed, or changed row, or changed column type, is printed and the script exits 1. Run it from a checkout with Git LFS files present, or from the manual **Regression audit** workflow:

```sh
julia --project=. scripts/audit_pipeline_regression_2024.jl check
```

When a difference is intended, review every reported row, then rewrite the baseline and commit it with the change:

```sh
julia --project=. scripts/audit_pipeline_regression_2024.jl capture
```

`compare <a> <b>` prints the same report between two baseline folders, for example an older baseline and a new capture.

`slice` rebuilds the fixture from a complete local 2024 source tree. It keeps every file a 2024 build prepares, with AEMO's names and layout, trimmed to what the build reads: the read workbook sheets, the PLEXOS records of the read properties with their Node memberships, and the trace dates of each reference year's cases. Trace caches need each file's dates to be daily and contiguous, so each reference year is used by cases on one window only. The fixture also carries the composed RefYear4006 traces, which the build reuses instead of reading every reference year across the whole horizon:

```sh
julia --project=. scripts/audit_pipeline_regression_2024.jl slice data/ISP24/pisp-downloads
```

## `audit_pipeline_regression_2026.jl`

Runs the released-source 2026 ISP builder checks against an already-populated local source tree. It covers the positional wrapper, Core utility and rooftop schedule populations, static validation, CSV inventories, repeat-build idempotence, and failure cleanup for unavailable years. Every builder call passes `download_from_AEMO = false`; a missing local source tree fails before the builder is called.

```sh
julia --project=. scripts/audit_pipeline_regression_2026.jl \
  --data-root data/ISP26/pisp-downloads
```

`--trace-formats` controls which trace formats the builder is asked to ensure exist (`add_trace_formats`), and defaults to `parquet` only. A checkout that has already converted its raw zip/csv trace archives to the Parquet cache and deleted the raw formats to save disk space needs nothing more; requesting `csv` or `zip` on such a checkout regenerates the deleted raw data from Parquet for every trace archive in the source manifest, which can add up to tens of gigabytes. Pass a comma-separated list to request more, for example on a machine with disk space to spare:

```sh
julia --project=. scripts/audit_pipeline_regression_2026.jl \
  --data-root data/ISP26/pisp-downloads \
  --trace-formats zip,csv,parquet
```

The audit validates the five `Gas` static tables and decodes their CSV list columns against the runtime schema. It also checks the Demand-owned data-centre annual energy budget without averaging it as an hourly rate. Cold and repeat builds must give identical static tables.

`--reference-root` compares Arrow schemas, types and values with an earlier build. A pre-gas reference may omit exactly the five `Gas` tables and `GasOfftake_limit_sched`; every existing electricity table must remain identical, and all other inventory differences fail.

This is a manual high-risk regression check and is not part of `Pkg.test()`.

## `audit_source_spec_equivalence.jl`

`ParseISP` reads most workbook data through declarative `source_spec` definitions (workbook path + worksheet + cell range, keyed by a `source_id` symbol) rather than hardcoded literal reads scattered through the codebase. This script proves the two approaches agree, across the full case list covering core generator/network tables, DSP (Demand-Side Participation) tables per scenario/region/season, VPP capacity/energy outlooks, hydro scheme inflows, EV workbook sheets, and per-scenario `Core`/`Auxiliary` workbooks discovered from `--data-root`.

It has three modes:

```sh
# Read every case via literal, hardcoded workbook/sheet/range reads:
julia --project=. scripts/audit_source_spec_equivalence.jl legacy \
  --data-root /path/to/pisp-downloads \
  --output /path/to/legacy-manifest.toml

# Read every case via ParseISP's source_spec machinery instead:
julia --project=. scripts/audit_source_spec_equivalence.jl specs \
  --data-root /path/to/pisp-downloads \
  --output /path/to/specs-manifest.toml

# Compare two manifests (rows, columns, column names, SHA-256 of the
# CSV-serialized table) and report every mismatch:
julia --project=. scripts/audit_source_spec_equivalence.jl compare \
  --baseline /path/to/legacy-manifest.toml \
  --candidate /path/to/specs-manifest.toml
```

`legacy` and `specs` each write a manifest recording, per case: the workbook/worksheet/range read, row/column counts, column names, and a SHA-256 of the table's CSV serialization. Cases whose source workbook is missing from `--data-root`, or that error while reading, are recorded under `skips` with a reason instead of failing the whole run. `compare` exits non-zero if any case is present in only one manifest or differs on any tracked field.

Example:

```sh
julia --project=. scripts/audit_source_spec_equivalence.jl legacy \
  --data-root data/ISP24/pisp-downloads \
  --output /tmp/legacy-manifest.toml

julia --project=. scripts/audit_source_spec_equivalence.jl specs \
  --data-root data/ISP24/pisp-downloads \
  --output /tmp/specs-manifest.toml

julia --project=. scripts/audit_source_spec_equivalence.jl compare \
  --baseline /tmp/legacy-manifest.toml \
  --candidate /tmp/specs-manifest.toml
```

## `test_coverage.sh`

Runs the full test suite with Julia's coverage instrumentation enabled, then prints a per-file coverage summary and writes an LCOV report.

```sh
./scripts/test_coverage.sh
```

Steps:

1. Deletes stray `*.cov` files under `src/`, `test/`, `docs/` (same cleanup as `clean_cov.sh`).
2. Runs `Pkg.test(; coverage=true)`.
3. Processes the generated `.cov` files with `Coverage.jl`, prints per-file and overall coverage percentages, and writes `coverage-lcov.info` at the repo root.

## `clean_cov.sh`

Deletes stray `*.cov` files left under `src/`, `test/`, and `docs/` by prior coverage runs (e.g. after an interrupted `test_coverage.sh`, or before committing).

```sh
./scripts/clean_cov.sh
```
