# Tutorials and data setup

Each 2026 ISP tutorial works through one part of ParseISP's datasets or AEMO's source workbooks.
You don't need a full build to get started, so pick a tutorial below and build only the data it uses.

!!! tip "Viewing Julia code on collapsed pages"
    The tutorials show their Julia code on the page, so you can copy and run each step.
    The studies in [Advanced studies and analyses](#Advanced-studies-and-analyses) fold their code, so that the figures and tables are easy to scan.
    Click **Show source code** above a figure or table to see and copy its code.

## Choose a tutorial

For a tutorial that needs a build, the last column gives the values to use in the [starter build](#Starter-build) call.

| Tutorial | Covers | Data required |
| --- | --- | --- |
| [Reading tables and exporting to CSV](../generated/shared/tutorials/reading-tables-and-csv-export.md) | Read tables with `ParseISP.read_table`, summarise 2030 peak demand, and write CSV files | Starter build (`scenarios = [2]`, `reftrace = [2017]`, `poe = [10]`, `years = [2030]`) |
| [Reading inputs workbook tables](../generated/isp2026/tutorials/reading-workbook-tables.md) | Open `2026-isp-inputs-and-assumptions-workbook.xlsm`, list table IDs, and read a `DataFrame` | [Workbook-only download](#Workbook-only-download) |
| [Building a problem table](../generated/isp2026/tutorials/building-problem-table.md) | See how a build divides planning years and date ranges into financial-year blocks for each scenario | None (runs in memory) |
| [Joining schedules to static tables](../generated/isp2026/tutorials/joining-schedules-to-static-tables.md) | Join half-hourly solar, wind, and demand schedules to buses and NEM regions, and find the half-hours when demand is furthest above solar and wind | Starter build (`scenarios = [2]`, `reftrace = [2017]`, `poe = [10]`, `years = [2030]`) |
| [Reading schedules](../generated/isp2026/tutorials/reading-schedules.md) | Fill in the dates between the rows of a schedule, add up the limits of a corridor, and read one year alone | `scenarios = [1, 2]`, `reftrace = [2017]`, `years = [2030, 2035, 2040, 2042]` |
| [Fixed demand by bus](../generated/isp2026/tutorials/fixed-demand-by-bus.md) | Combine subregional POE50 demand, arc furnaces, and electrolyser baseload | `scenarios = [2]`, `reftrace = [2017]`, `poe = [50]`, `years = [2045]` |
| [Capacity, unit count, and seasonal pmax](../generated/isp2026/tutorials/capacity-unit-count-and-seasonal-pmax.md) | Combine `n`, `capacity`, and seasonal `pmax` schedules for thermal, solar, and storage assets | `scenarios = [1, 2, 3]`, `reftrace = [2017]`, `years = [2035, 2041, 2042]` |
| [Operating cost from generated and sent-out energy](../generated/isp2026/tutorials/operating-cost.md) | Calculate fuel use, emissions, and variable cost for one liquid fuel unit, with the IASR source cell of each `Generator` column | Any build, such as the starter build |
| [Rooftop PV in the Generator tables](../generated/isp2026/tutorials/rooftop-pv-generators.md) | Trace static and scheduled rooftop PV values to the inputs workbook, Core outlooks, and traces | `scenarios = [1, 2, 3]`, `reftrace = [2017, 5000]`, `years = [2040, 2041]` |

## Environment setup

Start Julia from the folder that contains `data/ISP26/`.
This is your study folder, such as `isp-study/`, if you installed `ParseISP` into a new project, or the repository root, `ParseISP.jl/`, if you cloned `ParseISP.jl`.

- **Study project**: activate your study folder with `julia --project=.` and add the packages a tutorial imports (such as `CSV`, `DataFrames`, or `Plots`) with `Pkg.add(...)`.
- **Cloned repository**: run `julia --project=docs` from the repository root (`ParseISP.jl/`). The `docs` environment contains `ParseISP` and the packages that the tutorials import, and [Contributing](../contributing.md#Set-up-a-development-workspace) shows how to install it.

The tutorials and analyses look for `data/ISP26/` under `working_directory`.

```julia
working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
```

You can copy this line unchanged.
Unless you set `ParseISP_DOCS_REPO_ROOT`, Julia uses the current folder, `pwd()`.
If your data is elsewhere, set `working_directory` to the folder that contains `data/ISP26/`.

```julia
working_directory = pwd()                  # when Julia is started in your study folder or ParseISP.jl/
# working_directory = "/path/to/isp-study" # or set the folder path directly
```

You can also skip `working_directory` and set `download_root` or `dataset_root` directly to the folders you passed to `download_assets` or `build_datasets`.

## Starter build

If you are new to ParseISP, start with a build of one scenario and one planning year.
This small dataset is all you need for [Reading tables and exporting to CSV](../generated/shared/tutorials/reading-tables-and-csv-export.md) and [Joining schedules to static tables](../generated/isp2026/tutorials/joining-schedules-to-static-tables.md):

```julia
using ParseISP

build_datasets(ISP26();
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
    The calls on this page set `remove_trace_formats = [:zip, :csv]`, which deletes AEMO's original trace files.
    `ParseISP` saves compact copies of the traces in Parquet and only uses the Parquet files during builds.
    Remove the `remove_trace_formats` line to keep the originals too, which takes around 230 GB for the full 2026 ISP.
    If you keep only Parquet traces, you can restore the CSV traces later with `ParseISP.export_trace_csvs`.

!!! note "Arrow outputs and reading tables"
    By default, `build_datasets(ISP26())` writes CSV output tables.
    To further save disk space and speed up builds, you can write compressed Arrow outputs instead by passing `write_csv = false, write_arrow = true`.
    `ParseISP.read_table` reads `.arrow`, `.parquet`, and `.csv` files with the same call.
    To open `.arrow` and `.parquet` files directly in VS Code, install the [DBCode](https://github.com/dbcodeio/public) extension.

## Workbook-only download

[Reading inputs workbook tables](../generated/isp2026/tutorials/reading-workbook-tables.md) reads AEMO's reference workbooks directly, so it needs neither the traces nor a dataset build.
This call downloads the workbooks, the generation and storage outlook, and the boundary files:

```julia
using ParseISP

download_assets(ISP26(); outdir = joinpath("data", "ISP26", "pisp-downloads"))
```

## Build data for all 2026 tutorials

To run every 2026 tutorial from one output folder, build this larger dataset instead:

```julia
using ParseISP

build_datasets(ISP26();
    downloadpath         = joinpath("data", "ISP26", "pisp-downloads"),
    output_root          = joinpath("data", "ISP26", "pisp-datasets"),
    scenarios            = [1, 2, 3],
    reftrace             = [2017, 5000],
    poe                  = [10, 50],
    years                = [2030, 2035, 2040, 2041, 2042, 2045],
    remove_trace_formats = [:zip, :csv],
)
```

`Dataset.toml` in each output folder records the `scenarios` of the build, and a later build into the same folder with different scenarios stops with an error.
If your folder already contains the one-scenario starter dataset, choose a new `output_root` for this build, or pass `overwrite = true` to delete the folder and build it again with all three scenarios.

## Advanced studies and analyses

The **Analyses and case studies** pages use the 2026 ISP data to study the NEM.
The **Input layer** column shows whether a study reads ParseISP outputs, AEMO's own files, or both, and the **Data required** column gives the build or the files that it needs.

| Study | Covers | Input layer | Data required |
| --- | --- | --- | --- |
| [A winter week with little wind and sun](../generated/isp2026/analyses/winter-energy-limits.md) | Wind and solar drought, storage energy limits, and winter gas budgets across 2030–2045 | ParseISP outputs | Built `scenarios = [2]`, `reftrace = [2017]`, `poe = [10]`, `years = [2030, 2035, 2040, 2045]` |
| [REZ resolution and merging to subregions](../generated/isp2026/validation/rez-resolution.md) | Build with `spatial_resolution = :rez` and aggregate back with `merge_rez_to_subregion` | ParseISP outputs | Built `scenarios = [2]`, `reftrace = [2017]`, `poe = [10]`, `years = [2045]`, once with the default resolution and once with `spatial_resolution = :rez` |
| [Hydro climate factor](../generated/isp2026/validation/hydro-climate-factor.md) | Build with `climate_factor_hydro_inflow = true` and compare inflow by area, scenario, and year | ParseISP outputs and raw AEMO data | Three-scenario build of 2030 and 2045 (`reftrace = [2017]`, `poe = [10]`) plus matching `climate_factor_hydro_inflow = true` build |
| [Calendar and growth of the demand traces](../generated/isp2026/analyses/demand-trace-calendar.md) | How AEMO calculates demand from weather and the day of the week, what future warming changes, public holidays, and growth | Raw AEMO data | Regional demand traces (`POE50`, `ref2003`–`ref2025`) and utility solar and wind traces |
| [Solar and wind by reference year](../generated/isp2026/analyses/solar-and-wind-by-reference-year.md) | How much solar and wind output changes between weather years, how low it falls for several days in a row, and how Hot Days differ from Typical Summer days | Raw AEMO data | Starter build, which also downloads the Timeslice trace, and the utility solar and wind traces of every reference year |
| [REZ weather-grid points](../generated/isp2026/analyses/rez-weather-points.md) | Map ERA5 and CMIP6 grid points inside AEMO's indicative 2026 REZ polygons | Raw AEMO data | Workbook-only download (`indicative-rez-boundaries-2026-gis-data.kmz` and IASR workbook) |
| [Subregions and reference-node network](../generated/isp2026/analyses/network-map.md) | Plot the 15 NEM subregions, reference substations, and flow-path links | Raw AEMO data | Workbook-only download (`indicative-subregional-boundaries-2026-gis-data.kmz`) |
| [South Australian demand and the evening peak](../generated/isp2026/analyses/sa-demand-evening-peak.md) | How home batteries and EVs reshape South Australia's winter evening peak | Raw AEMO data | Regional SA demand traces (`POE50`, `ref2025`) |
| [South Australian negative demand](../generated/isp2026/analyses/negative-demand-reallocation.md) | Negative subregional demand in SESA and how `reallocate_negative_demand` preserves the regional total | Raw AEMO data | Subregional SA demand traces (`POE50`, `ref2017`) |
| [Hydro inflow by financial year](../generated/isp2026/analyses/hydro-inflow-by-financial-year.md) | Compare wet and dry hydrological years across AEMO's `RefYear5000` hydro traces | ParseISP outputs and raw AEMO data | Any build with the default `assets`, such as the starter build, which also downloads the hydro traces and the IASR workbook |
| [Minimum demand and synchronous units](../generated/isp2026/analyses/low-demand-and-synchronous-units.md) | Negative operational demand hours alongside AEMO's minimum synchronous unit assumptions | Raw AEMO data | Regional demand traces (`POE50`, `ref2017`) and IASR workbook |

Four of these studies read more traces than the starter build unpacks.
From AEMO's regional demand traces, a build uses only the `EVVPP`, `ICL`, and `EV` components, and it unpacks the solar and wind traces only of the reference years that it needs.
The call below adds the regional demand traces for Step Change and POE50, and the solar and wind traces of every reference year.
ParseISP keeps them in Parquet, in about 13 GB:

```julia
using ParseISP

study_traces = filter(ParseISP.ISP26_SOURCE_MANIFEST) do entry
    occursin(r"demand-traces-(nsw|qld|vic|sa|tas)-step-change-poe50", entry.key) ||
        occursin(r"(solar|wind)-traces-r20", entry.key)
end

ParseISP.ISPdatabuilder.extract_downloads(
    data_root            = joinpath("data", "ISP26", "pisp-downloads"),
    manifest             = study_traces,
    download_from_AEMO   = true,
    remove_trace_formats = [:zip, :csv],
)
```
