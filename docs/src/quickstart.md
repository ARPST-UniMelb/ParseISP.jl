# Quickstart

Starting from a fresh Julia installation, you can build a small 2026 ISP dataset and load its tables in a few steps.

## Prerequisites

- Julia 1.11 or newer from [julialang.org/downloads](https://julialang.org/downloads/).
- An internet connection to install the package and to download AEMO's files on the first run.
- Enough disk space for the AEMO source files and built tables (prepare around 230 GB if you keep the full raw `.zip` and `.csv` traces).

## Install ParseISP.jl

Create a folder for your study and start Julia in it:

```sh
mkdir isp-study
cd isp-study
julia --project=.
```

Then install `ParseISP` in that Julia session:

```julia
using Pkg
Pkg.add(url = "https://github.com/ARPST-UniMelb/ParseISP.jl")
```

If you want to work on ParseISP itself, [Contributing](contributing.md) explains how to set up a development checkout, run the tests, and build the documentation.

## Build a starter dataset

In the same Julia session, or in a new one started from your study folder with `julia --project=.`, run the code below.
It builds the 2030 planning year in the Step Change scenario (`scenarios = [2]`), using the 2017 weather year (`reftrace = [2017]`) and 10% probability of exceedance (POE) demand (`poe = [10]`):

```julia
using ParseISP

download_root = joinpath("data", "ISP26", "pisp-downloads")
output_root = joinpath("data", "ISP26", "pisp-datasets")

build_datasets(ISP26();
    downloadpath         = download_root,
    output_root          = output_root,
    scenarios            = [2],
    reftrace             = [2017],
    poe                  = [10],
    years                = [2030],
    remove_trace_formats = [:zip, :csv],
)
```

Expect a long download on the first run, as `ParseISP` downloads AEMO's 2026 ISP files into `download_root`; later runs reuse those files.
For a window shorter than a full year, pass `drange` instead of `years`, for example `drange = [("01-01-2030", "07-01-2030")]`.

!!! warning "Trace cleanup and disk space"
    `remove_trace_formats = [:zip, :csv]` deletes AEMO's original trace files.
    `ParseISP` saves compact copies of the traces in Parquet and only uses the Parquet files during builds.
    Remove the `remove_trace_formats` line to keep the originals too, which takes around 230 GB for the full 2026 ISP.
    If you keep only Parquet traces, you can restore the CSV traces later with `ParseISP.export_trace_csvs`.

!!! note "Arrow outputs and reading tables"
    By default, `build_datasets(ISP26())` writes CSV output tables.
    To further save disk space and speed up builds, you can write compressed Arrow outputs instead by passing `write_csv = false, write_arrow = true`.
    `ParseISP.read_table` reads `.arrow`, `.parquet`, and `.csv` files with the same call.
    To open `.arrow` and `.parquet` files directly in VS Code, install the [DBCode](https://github.com/dbcodeio/public) extension.

## Read the result

Static tables are written directly to `output_root`, and schedules go in `ODP/ref<reftrace>/schedule-<tag>/` below it.
The tag is the planning year, such as `2030`, or the dates of a `drange` window, such as `01012030-07012030`.
Demand schedule filenames include the POE level, as this layout shows:

```text
data/ISP26/pisp-datasets/
├── Bus.csv
├── Dataset.toml
├── Demand.csv
├── DER.csv
├── Electrolyser.csv
├── ESS.csv
├── EVVPP.csv
├── GasBasin.csv
├── GasOfftake.csv
├── GasPipeline.csv
├── GasProcessing.csv
├── GasStorage.csv
├── Generator.csv
├── Line.csv
└── ODP/
    └── ref2017/
        └── schedule-2030/
            ├── Demand_load_poe10_sched.csv
            ├── Demand_load_modelling_poe10_sched.csv
            ├── Generator_pmax_sched.csv
            └── ...
```

Use `ParseISP.read_table` to load any of these tables into a `DataFrame`:

```julia
schedule_root = joinpath(output_root, "ODP", "ref2017", "schedule-2030")

generators = ParseISP.read_table(output_root, "Generator")
demand = ParseISP.read_table(schedule_root, "Demand_load_poe10_sched")
first(generators, 5)
```

`build_datasets` returns `nothing`, so you read its results from the files it writes, as above.
Running the same call again skips any window that is already complete, because `overwrite` defaults to `false`.
[Table selection, reuse and publication](api.md#Table-selection,-reuse-and-publication) explains `assets`, `write_csv`, `write_arrow`, and `overwrite` in more detail.

## Next steps

- Start with [Tutorials and data setup](editions/isp2026-tutorials.md) to set up your tutorial environment and pick a tutorial or case study.
- Once your environment is ready, follow [Reading tables and exporting to CSV](generated/shared/tutorials/reading-tables-and-csv-export.md) to summarise 2030 demand and save CSV copies.
- Read [2026 ISP](editions/isp2026.md) for scenarios, traces, and the full build workflow.
- Read [Output data model](editions/output-data-model.md) and [ParseISP demand schedules](editions/isp2026-demand-schedules.md) for output-table conventions, and [2026 ISP: Joining schedules to static tables](generated/isp2026/tutorials/joining-schedules-to-static-tables.md) to see how tables join.
- Review [Assumptions and scope](assumptions.md) before running a study.
- See [2024 ISP](editions/isp2024.md) if you need the earlier edition, which uses `ISP24()` and reference trace `4006`.
