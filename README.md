# ParseISP.jl

[![Docs (stable)](https://img.shields.io/badge/docs-stable-blue.svg)](https://arpst-unimelb.github.io/ParseISP.jl/stable/)
[![Package tests](https://github.com/ARPST-UniMelb/ParseISP.jl/actions/workflows/tests.yml/badge.svg?branch=main)](https://github.com/ARPST-UniMelb/ParseISP.jl/actions/workflows/tests.yml?query=branch%3Amain)

**ParseISP.jl** turns AEMO's [Integrated System Plan (ISP)](https://www.aemo.com.au/energy-systems/major-publications/integrated-system-plan-isp/2026-integrated-system-plan-isp) into structured datasets of the National Electricity Market (NEM), ready for power-system modelling and analysis.
`ParseISP` currently supports both the **2026 ISP** and the **2024 ISP**.

[Read the documentation](https://arpst-unimelb.github.io/ParseISP.jl/stable/) for tutorials, data setup, output tables, modelling assumptions, and the API reference.

## Installation

1. Install Julia 1.11 or newer from [julialang.org/downloads](https://julialang.org/downloads/).
2. Create a folder for your study and install `ParseISP` into it:

```sh
mkdir isp-study
cd isp-study
julia --project=. -e 'using Pkg; Pkg.add(url = "https://github.com/ARPST-UniMelb/ParseISP.jl")'
```

## Quickstart

Start Julia from your study folder with `julia --project=.`, then run the code below.
It builds a starter 2026 ISP dataset for the 2030 planning year in the Step Change scenario, using the 2017 weather year and 10% probability of exceedance (POE) demand:

```julia
using ParseISP

build_ISP26_datasets(
    downloadpath = joinpath("data", "ISP26", "pisp-downloads"),
    output_root  = joinpath("data", "ISP26", "pisp-datasets"),
    scenarios    = [2],
    reftrace     = [2017],
    poe          = [10],
    years        = [2030],
    add_trace_formats = [:parquet], # Adds parquet files of traces
    remove_trace_formats = [:zip, :csv] # Keeps only parquet files of traces (reduces storage from around 230 GB to 50 GB)
)
```

Expect a long download on the first run, as `ParseISP` downloads AEMO's 2026 ISP files into `downloadpath` for reuse in future runs.
Static asset tables are written to `output_root`, and schedules go in `output_root/ODP/ref<reftrace>/schedule-<year>/`.

> [!NOTE]
> By default, `build_ISP26_datasets` writes CSV outputs and keeps every downloaded trace file (`.zip`, `.csv`, and `.parquet`).
> To save disk space, keep only the Parquet traces by passing `add_trace_formats = [:parquet], remove_trace_formats = [:zip, :csv]`, as `ParseISP` only uses the Parquet files during builds.
> Leave `remove_trace_formats` unset if you want to keep the raw archives (`.zip` and `.csv`), or call
[`ParseISP.export_trace_csvs`](https://arpst-unimelb.github.io/ParseISP.jl/stable/api/#Trace-Parquet-export) later to restore the CSV traces.
>
> To further save disk space and speed up builds, you can write compressed Arrow outputs instead by passing `write_csv = false, write_arrow = true`.
>
> `ParseISP.read_table` reads `.arrow`, `.parquet`, and `.csv` files with the same call.
> To open `.arrow` and `.parquet` files directly in VS Code, install the [DBCode](https://github.com/dbcodeio/public) extension.

Once the build finishes, load any output table into a `DataFrame` with `ParseISP.read_table`:

```julia
generators = ParseISP.read_table(joinpath("data", "ISP26", "pisp-datasets"), "Generator")
demand = ParseISP.read_table(
    joinpath("data", "ISP26", "pisp-datasets", "ODP", "ref2017", "schedule-2030"),
    "Demand_load_poe10_sched",
)
```

To keep going, start with [Tutorials and data setup](https://arpst-unimelb.github.io/ParseISP.jl/stable/editions/isp2026-tutorials/).
It explains how to set up your Julia environment, pick a tutorial or case study, and build only the data it needs.
For date windows (`drange`) and REZ resolution, see [Builder options](https://arpst-unimelb.github.io/ParseISP.jl/stable/api/#Builder-options).

## Other tools

- To read a table from `2026-isp-inputs-and-assumptions-workbook.xlsm` into a `DataFrame` without building a dataset, see [Reading inputs workbook tables](https://arpst-unimelb.github.io/ParseISP.jl/stable/generated/isp2026/tutorials/reading-workbook-tables/).
- To download AEMO's 2026 ISP report PDFs, run `download_ISP26_reports(outdir = joinpath("data", "ISP26", "pisp-reports"))`. [AEMO ISP source material](https://arpst-unimelb.github.io/ParseISP.jl/stable/editions/source-material/) describes each report.

## Further reading

| Page | Covers |
| --- | --- |
| [Quickstart](https://arpst-unimelb.github.io/ParseISP.jl/stable/quickstart/) | Installation, a starter build, and reading outputs |
| [Tutorials and data setup](https://arpst-unimelb.github.io/ParseISP.jl/stable/editions/isp2026-tutorials/) | Data recipes and step-by-step NEM studies |
| [2026 ISP overview](https://arpst-unimelb.github.io/ParseISP.jl/stable/editions/isp2026/) | Scenarios, traces, and the build workflow |
| [Output tables reference](https://arpst-unimelb.github.io/ParseISP.jl/stable/generated/isp2026/reference/output-tables/) | Tables, columns, units, and join keys |
| [AEMO ISP source material](https://arpst-unimelb.github.io/ParseISP.jl/stable/editions/source-material/) | AEMO publications and how ParseISP uses them |
| [Assumptions and scope](https://arpst-unimelb.github.io/ParseISP.jl/stable/assumptions/) | Modelling boundaries to review before a study |
| [API reference](https://arpst-unimelb.github.io/ParseISP.jl/stable/api/) | Builders, options, and helpers |
| [2024 ISP](https://arpst-unimelb.github.io/ParseISP.jl/stable/editions/isp2024/) | The earlier edition, built with `build_ISP24_datasets` |
| [Contributing](https://arpst-unimelb.github.io/ParseISP.jl/stable/contributing/) | Development checkout, tests, and building the documentation |

## Feedback

Please report bugs and send feedback through the [issue tracker](https://github.com/ARPST-UniMelb/ParseISP.jl/issues).
