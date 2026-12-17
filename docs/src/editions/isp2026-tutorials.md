# Tutorials and data setup

Each 2026 ISP tutorial works through one part of ParseISP's datasets or AEMO's source workbooks.
You don't need a full build to get started, so pick a tutorial below and build only the data it uses.

!!! tip "Viewing Julia code on collapsed pages"
    All tutorial pages display their Julia code directly on the page so you can copy and run each step in standard Julia.
    On pages whose code blocks are folded to keep figures and tables easy to scan, including the advanced analyses below, click **Show source code** above any output to view or copy the Julia code.

## Choose a tutorial

| Tutorial | Covers | Data required |
| --- | --- | --- |
| [Reading tables and exporting to CSV](../generated/isp2026/tutorials/reading-tables-and-csv-export.md) | Read tables with `ParseISP.read_table`, summarise 2030 peak demand, and write CSV files | Starter build (`scenarios = [2]`, `reftrace = [2017]`, `poe = [10]`, `years = [2030]`) |
| [Reading inputs workbook tables](../generated/isp2026/tutorials/reading-workbook-tables.md) | Open `2026-isp-inputs-and-assumptions-workbook.xlsm`, list table IDs, and read a `DataFrame` | Workbook download only (`download_isp2026_assets`) |
| [Building a problem table](../generated/isp2026/tutorials/building-problem-table.md) | Split planning years and date ranges into financial-year scenario blocks | None (runs in memory) |
| [Joining schedules to static tables](../generated/isp2026/tutorials/joining-schedules-to-static-tables.md) | Join half-hourly VRE and demand schedules to buses and NEM regions | Starter build (`scenarios = [2]`, `reftrace = [2017]`, `poe = [10]`, `years = [2030]`) |
| [Reading schedules](../generated/isp2026/tutorials/reading-schedules.md) | Expand step schedules onto time grids, sum corridor limits, and read one year alone | `scenarios = [1, 2]`, `reftrace = [2017]`, `years = [2030, 2035, 2040, 2042]` |
| [Fixed demand by bus](../generated/isp2026/tutorials/fixed-demand-by-bus.md) | Combine subregional POE50 demand, arc furnaces, and electrolyser baseload | `scenarios = [2]`, `reftrace = [2017]`, `poe = [50]`, `years = [2045]` |
| [Capacity, unit count, and seasonal pmax](../generated/isp2026/tutorials/capacity-unit-count-and-seasonal-pmax.md) | Combine `n`, `capacity`, and seasonal `pmax` schedules for thermal, solar, and storage assets | `scenarios = [1, 2, 3]`, `reftrace = [2017]`, `years = [2035, 2041, 2042]` |
| [Rooftop PV in the Generator tables](../generated/isp2026/tutorials/rooftop-pv-generators.md) | Trace static and scheduled rooftop PV values to the inputs workbook, Core outlooks, and traces | `scenarios = [1, 2, 3]`, `reftrace = [2017, 5000]`, `years = [2040, 2041]` |

## Environment setup

Start Julia from the folder that contains `data/ISP26/` — your study folder (such as `isp-study/`) if you installed `ParseISP` into a new project, or the repository root (`ParseISP.jl/`) if you cloned `ParseISP.jl`.

- **Study project**: activate your study folder with `julia --project=.` and add the packages a tutorial imports (such as `CSV`, `DataFrames`, or `Plots`) with `Pkg.add(...)`.
- **Cloned repository**: run `julia --project=docs` from the repository root (`ParseISP.jl/`). That loads `ParseISP` alongside the tutorial and plotting packages without changing the package's root `Project.toml`, while keeping `pwd()` at the repository root.

Each tutorial and analysis page starts with this line so the documentation build can locate its data:

```julia
working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
```

You do not need the `ParseISP_DOCS_REPO_ROOT` environment variable in your own Julia session.
When you copy and paste a page, replace that line with:

```julia
working_directory = pwd()                  # when Julia is started in your study folder or ParseISP.jl/
# working_directory = "/path/to/isp-study" # or set the folder path directly
```

Leaving the original line unchanged also falls back to `pwd()` when the variable is unset.
You can also skip `working_directory` and set `download_root` or `dataset_root` directly to the folders you passed to `download_isp2026_assets` or `build_ISP26_datasets`.

## Starter build

If you are new to ParseISP, start with a build of one scenario and one planning year.
This small dataset is all you need for [Reading tables and exporting to CSV](../generated/isp2026/tutorials/reading-tables-and-csv-export.md) and [Joining schedules to static tables](../generated/isp2026/tutorials/joining-schedules-to-static-tables.md):

```julia
using ParseISP

build_ISP26_datasets(
    downloadpath         = joinpath("data", "ISP26", "pisp-downloads"),
    output_root          = joinpath("data", "ISP26", "pisp-datasets"),
    scenarios            = [2],
    reftrace             = [2017],
    poe                  = [10],
    years                = [2030],
    remove_trace_formats = [:zip, :csv],
)
```

!!! warning "Trace cleanup and disk space"
    The calls on this page set `remove_trace_formats = [:zip, :csv]`, which deletes the downloaded trace `.zip` files and the `.csv` files extracted from them.
    `ParseISP` always converts the traces to Parquet and reads only the Parquet copies during builds.
    To keep the `.zip` or `.csv` files, remove `:zip` or `:csv` from `remove_trace_formats`, or leave the keyword out to keep both.
    Keeping everything for the full 2026 ISP data takes around 230 GB of disk space.
    If you keep only Parquet traces, you can restore the CSV traces later with `ParseISP.export_trace_csvs`.

!!! note "Arrow outputs and reading tables"
    By default, `build_ISP26_datasets` writes CSV output tables.
    To save disk space and speed up builds, write compressed Arrow outputs instead by passing `write_csv = false, write_arrow = true`.
    `ParseISP.read_table` reads `.arrow`, `.parquet`, and `.csv` files with the same call.
    To open `.arrow` and `.parquet` files directly in VS Code, install the [DBCode](https://github.com/dbcodeio/public) extension.

## Workbook-only download

[Reading inputs workbook tables](../generated/isp2026/tutorials/reading-workbook-tables.md) reads AEMO's reference workbooks directly, so it needs neither the traces nor a dataset build.
This call downloads just the workbooks and the other files outside the PLEXOS model package:

```julia
using ParseISP

download_isp2026_assets(outdir = joinpath("data", "ISP26", "pisp-downloads"))
```

## Build data for all 2026 tutorials

To run every 2026 tutorial from one output folder, build this larger dataset instead:

```julia
using ParseISP

build_ISP26_datasets(
    downloadpath         = joinpath("data", "ISP26", "pisp-downloads"),
    output_root          = joinpath("data", "ISP26", "pisp-datasets"),
    scenarios            = [1, 2, 3],
    reftrace             = [2017, 5000],
    poe                  = [10, 50],
    years                = [2030, 2035, 2040, 2041, 2042, 2045],
    remove_trace_formats = [:zip, :csv],
)
```

Each output folder records the `scenarios` it was built with in `Dataset.toml`.
If a folder already holds the one-scenario starter dataset, choose a new `output_root` for this build or pass `overwrite = true` to rebuild it with all three scenarios.

## Advanced studies and analyses

Once you are comfortable reading tables and schedules, the **Analyses and case studies** pages show how to extract NEM insights from the 2026 ISP.
Each study leads with its figures and findings; click **Show source code** on any section to inspect or copy the Julia code behind it.

Some studies read built ParseISP outputs, some inspect AEMO's raw source files directly, and others combine both:

| Study | Covers | Input layer | Data required |
| --- | --- | --- | --- |
| [A winter week with little wind and sun](../generated/isp2026/analyses/winter-energy-limits.md) | Wind and solar drought, storage energy limits, and winter gas budgets across 2030–2045 (standalone copy-pasteable) | ParseISP outputs | Built `scenarios = [2]`, `reftrace = [2017]`, `poe = [10]`, `years = [2030, 2035, 2040, 2045]` |
| [REZ resolution and merging to subregions](../generated/isp2026/validation/rez-resolution.md) | Build with `spatial_resolution = :rez` and aggregate back with `merge_rez_to_subregion` | ParseISP outputs | Starter `:subregion` build plus matching `spatial_resolution = :rez` build |
| [How the demand schedules add up](../generated/isp2026/analyses/demand-schedule-sums.md) | Reconcile ParseISP's split demand and rooftop PV schedules against AEMO's regional traces | Mixed | Built 2035 Step Change `POE50` (`ref2017`) plus raw AEMO regional QLD traces |
| [REZ weather-grid points](../generated/isp2026/analyses/rez-weather-points.md) | Map ERA5 and CMIP6 grid points inside AEMO's indicative 2026 REZ polygons | Raw AEMO data | Workbook-only download (`indicative-rez-boundaries-2026-gis-data.kmz` and IASR workbook) |
| [Subregions and reference-node network](../generated/isp2026/analyses/network-map.md) | Plot the 15 NEM subregions, reference substations, and flow-path links | Raw AEMO data | Workbook-only download (`indicative-subregional-boundaries-2026-gis-data.kmz`) |
| [South Australian demand and the evening peak](../generated/isp2026/analyses/sa-demand-evening-peak.md) | How home batteries and EVs reshape South Australia's winter evening peak | Raw AEMO data | Regional SA demand traces (`POE50`, `ref2025`) |
| [South Australian negative demand](../generated/isp2026/analyses/negative-demand-reallocation.md) | Negative subregional demand in SESA and how `reallocate_negative_demand` preserves the regional total | Raw AEMO data | Subregional SA demand traces (`POE50`, `ref2017`) |
| [Hydro inflow by financial year](../generated/isp2026/analyses/hydro-inflow-by-financial-year.md) | Compare wet and dry hydrological years across AEMO's `RefYear5000` hydro traces | Raw AEMO data | 2026 ISP hydro trace archive and IASR workbook |
| [Minimum demand and synchronous units](../generated/isp2026/analyses/low-demand-and-synchronous-units.md) | Negative operational demand hours alongside AEMO's minimum synchronous unit assumptions | Raw AEMO data | Regional demand traces (`POE50`, `ref2017`) and IASR workbook |
