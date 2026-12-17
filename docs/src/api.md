# API reference

ParseISP's dataset-construction API covers both 2024 ISP and 2026 ISP.
The exported 2024 ISP entry point is `build_ISP24_datasets`; the problem-table helpers explain the scenario/time split used by that build pipeline and are exercised in the tutorial.
The exported 2026 ISP entry point is `build_ISP26_datasets`. The static-only APIs are qualified `ParseISP.build_isp2024_static_datasets` and `ParseISP.build_isp2026_static_datasets`. The [2026 ISP overview](editions/isp2026.md) and [2024 ISP overview](editions/isp2024.md) describe what each one builds.

Begin with the [Quickstart](quickstart.md) for installation, one small build, and output verification.
Use this page for the complete public signatures and additional examples.

## Builder options

`build_ISP24_datasets` and `build_ISP26_datasets` share these keywords.

| Keyword | Default | Use |
| --- | --- | --- |
| `downloadpath` | `data/ISP24/pisp-downloads` or `data/ISP26/pisp-downloads` under the package root | AEMO source folder |
| `download_from_AEMO` | `true` | Fetch missing sources |
| `poe` | `[10]` | Demand probability of exceedance (POE) levels, in percent |
| `reftrace` | `[4006]` (2024), `[5000]` (2026) | [Reference weather traces](#Weather-and-Timeslice-selection) |
| `timeslice` | `nothing` | [Custom regional Timeslice](#Custom-Timeslice) CSV for seasonal ratings |
| `years`, `drange` | `nothing` | [Schedule windows](#Shared-result-and-time-selection); supply exactly one |
| `tstep` | `30` | Interval length, 30 or 60 minutes |
| `scenarios` | `[1, 2, 3]` | Scenario IDs of the schedule rows; static tables cover every scenario |
| `development_path` | `"CDP14"` (2024), `"CDP4 (ODP)"` (2026) | Development path, the edition's Optimal Development Path (ODP) by default |
| `assets` | `:Bus`, `:Demand`, `:ESS`, `:Generator`, `:Line`, and `:DER`, plus `:Gas` and `:Electrolyser` in 2026 | [Table selection](#Table-selection,-reuse-and-publication) |
| `generator_grouping` | `:identical` | [Finite thermal-unit grouping](#Finite-thermal-unit-grouping); `:none` keeps individual units |
| `output_root` | `pisp-datasets` beside `downloadpath` | Dataset folder |
| `write_csv`, `write_arrow` | `true`, `false` | Output formats; set both to `false` to compute without writing |
| `remove_trace_formats` | `Symbol[]` | Trace formats (`:zip`, `:csv`) to delete (`:zip` once extracted or already cached as Parquet; `:csv` once Parquet is created and verified); existing Parquet caches are reused without recreating missing raw files |
| `overwrite` | `false` | `true` deletes `output_root` first |
| `save_auxiliary_csv` | `false` | Also write the [auxiliary caches](#Auxiliary-persistence) as CSV |

The 2024 builder also takes `buildout_filepath` (default `nothing`) and `sc_buildouts` (default empty) for [your own thermal and storage buildouts](#Buildout-rules).
The 2026 builder also takes `net_negative_hydro_inflow`, `cascade_hydro_inflow`, and `reallocate_negative_demand` (each default `true`; see [Negative hydro inflow](#Negative-hydro-inflow), [Hydro cascades](#Hydro-cascades), and [Negative demand](#Negative-demand)) and `spatial_resolution` (default `:subregion`; see [REZ resolution](#REZ-resolution)).
Keeping the API default (`remove_trace_formats = Symbol[]`) retains `.zip`, `.csv`, and `.parquet` on a fresh download and requires around 230 GB of disk space for the full 2026 ISP raw traces; pass `remove_trace_formats = [:zip, :csv]` to retain only Parquet traces, or remove `:zip` or `:csv` from that list to keep either raw format.

## 2024 ISP dataset construction

```@docs
ParseISP.build_ISP24_datasets
ParseISP.build_isp2024_static_datasets
ParseISP.fill_problem_table_year
ParseISP.fill_problem_table_drange
```

### Build examples

Build datasets for complete planning years:

```julia
using ParseISP

ParseISP.build_ISP24_datasets(
    downloadpath = joinpath(@__DIR__, "..", "data", "ISP24", "pisp-downloads"),
    poe = [10],
    reftrace = [4006],
    years = [2030, 2031],
    output_root = joinpath(@__DIR__, "..", "data", "ISP24", "pisp-datasets"),
    write_csv = true,
    write_arrow = false,
    scenarios = [1, 2, 3],
    remove_trace_formats = [:zip, :csv],
)
```

Use `drange` instead of `years` to build specific date windows:

```julia
using ParseISP

ParseISP.build_ISP24_datasets(
    downloadpath = joinpath(@__DIR__, "..", "data", "ISP24", "pisp-downloads"),
    poe = [10],
    reftrace = [4006],
    drange = [
        ("01-01-2030", "31-03-2030"),
        ("01-07-2031", "30-09-2031"),
    ],
    output_root = joinpath(@__DIR__, "..", "data", "ISP24", "pisp-datasets"),
    write_csv = true,
    write_arrow = false,
    scenarios = [1, 2, 3],
    remove_trace_formats = [:zip, :csv],
)
```

Both examples delete each downloaded trace `.zip` once its files are extracted (or already cached as Parquet) and delete extracted `.csv` files once their verified Parquet copies are written; remove `:zip` or `:csv` from `remove_trace_formats` (or omit the keyword) to retain them.

## 2026 ISP dataset construction

```@docs
ParseISP.build_ISP26_datasets
ParseISP.build_isp2026_static_datasets
ParseISP.merge_rez_to_subregion
```

### Negative hydro inflow

In 2026 builds, `net_negative_hydro_inflow=true` (the default) nets AEMO's negative hydro inflow rates against nearby positive inflow. With `reftrace = 5000` this runs once over the whole trace, before the build is split into years or date ranges. With any other reference year it runs on each window's rearranged rows.
The affected traces are Tasmania and Tumut. Each negative run's window widens one row on each side until its volume is non-negative, the negative rows become zero, and the positive rows in the window are scaled down, so the inflow volume is conserved.
`false` keeps AEMO's rates, including the negative ones; the 2024 builder does not have this option.

### Hydro cascades

In 2026 builds, `cascade_hydro_inflow=true` (the default) represents the released PLEXOS model's hydro cascades while keeping every station a separate unit. A downstream storage (Murray 2, Upper Tumut 2, or Tumut 3) receives its own natural inflow plus all natural inflow of the storages above it, converted at its own `Efficiency Incr`, and its units' `Generator.emax` adds the volumes of those storages at the same efficiency; the cascades leave Tumut 3's inherited `ESS.emax` unchanged. This runs on the source rates, before negative inflow is netted. The water arrives as it falls, not when the station above releases it.
`false` gives each storage only its own trace and head-storage `emax`, as the PLEXOS storages receive them, so Murray 2 receives no inflow. Switching the option needs another `output_root` or `overwrite=true`. [2026 ISP: Hydro storage, energy limits and cascades](generated/isp2026/reference/hydro-storage-and-cascades.md) documents the PLEXOS links and the added energy; the 2024 builder does not have this option.

### Negative demand

In 2026 builds, `reallocate_negative_demand=true` (the default) sets negative subregional demand to zero and takes it pro rata from the other subregions of the same region. It preserves regional totals in `Demand_load` and `Demand_load_modelling` and logs the reallocation. Use `false` to keep AEMO's values.

### REZ resolution

`spatial_resolution=:rez` writes a 2026 dataset with renewable energy zone (REZ) detail, by default to `pisp-datasets-rez` beside `downloadpath`. It needs the Generator asset. Each REZ row stays on its subregion's Bus, and summing the rows on a Bus gives the `:subregion` row:

- Each `LSPV_<subregion>` and `WIND_<subregion>` Generator becomes one row per named solar or wind station, built or not yet built, one `LSPV_<REZ>` or `WIND_<REZ>` row per REZ outlook, and the subregion row, which keeps the capacity left after them. Offshore REZs have fixed (`_WFX`) and floating (`_WFL`) rows, and `LSPV_Distributed_Resources_<subregion>` rows hold distributed solar. A built station row has its IASR capacity as static `pmax`; a station not yet built, REZ rows, and subregion rows have zero.
- Each `STORAGE_<family>_<hours>H_<subregion>` ESS row gives the REZ part of its New Entrant storage to a `STORAGE_<family>_<hours>H_<REZ>` row and keeps the rest. A REZ takes its Core `Large-scale storage` capacity, less the named storage in it and the New Entrant storage that can only be built there. New Entrant ESS rows have static `capacity`, `pmax`, `lmax`, `emax` and `emax_nom` of 0, as REZ utility-VRE rows do, so static values and schedules both sum.
- `Generator.id_rez` and `ESS.id_rez` give each row's REZ, and are empty outside a REZ.

The subregion rows of `:subregion` builds are the sum of the same pieces, so the two datasets agree to within floating-point rounding. Both resolutions list the keys of every REZ row, so the two datasets give each row they share the same ID.

To apply external per-station or per-REZ trace adjustments (such as a derating model) and return to the 15-node `:subregion` layout, call `merge_rez_to_subregion`:

```julia
using ParseISP

# Merge a REZ dataset (or selected windows) back into the 15-node representation.
merge_rez_to_subregion(
    "data/ISP26/pisp-datasets-rez",
    "data/ISP26/pisp-datasets-rez-merged";
    reftrace = [2017],
    schedules = [2030, 2035, 2040],
)

# Merge a partial schedule directory (such as a derating run) using static tables from the base REZ dataset.
merge_rez_to_subregion(
    "path/to/derated-run",
    "path/to/derated-run-merged";
    static_root = "data/ISP26/pisp-datasets-rez",
    reftrace = [2017],
    schedules = [2030, 2035, 2040],
)
```

Only supported ParseISP static and schedule files are processed; other files in `input_root` are ignored. [2026 ISP: REZ resolution and merging to subregions](generated/isp2026/validation/rez-resolution.md) inspects the REZ rows beside the standard rows and runs `merge_rez_to_subregion` against a built 2026 dataset.

## Shared result and time selection

Both builders return `nothing` and write one schedule window at a time.
A year uses an integer folder tag, for example `ODP/ref2017/schedule-2030`; a range uses a canonical tag such as `"28062030-03072030"`.
Read the selected CSV or Arrow files from `output_root` after the build.
Demand uses every requested POE and other schedules use the first validated POE. The default is `[10]`. Scenario IDs 1, 2, and 3 are Progressive Change, Step Change, and Green Energy Exports for 2024, and Slower Growth, Step Change, and Accelerated Transition for 2026. Both builders select all three by default.

Supply exactly one of `years` or `drange`. The year bounds are 2024–2052 for 2024 ISP and 2026–2050 for 2026 ISP. Every window, from `years` or `drange`, is clipped to the scheduled period, which is 1 July 2024 to 30 June 2052 for 2024 ISP and 1 July 2026 to 30 June 2050 for 2026 ISP. The first year therefore builds only July–December, because the base year (2023–24 for 2024 ISP, 2025–26 for 2026 ISP) is not scheduled, and the last year builds only January–June, because the Core outlooks end at 2051–52 for 2024 ISP and 2049–50 for 2026 ISP. A window wholly outside the period is an error.
Range endpoints accept `Date`, `DateTime` and `dd-mm-yyyy` strings and select complete days, including when a `DateTime` supplies a sub-day time.
The last interval starts at 23:30 for `tstep=30` or 23:00 for `tstep=60`; problem blocks split at 1 July.
Coverage is checked for the selected source families. A 2026 demand or rooftop-PV window must be readable as complete calendar years from 2026 onwards.

### Weather and Timeslice selection

The default `reftrace` is `[4006]` for the 2024 ISP and `[5000]` for the 2026 ISP. AEMO used these composite traces to find each edition's ODP. RefYear4006 combines selected periods of historical weather and RefYear5000 uses a 16-year cycle of historical weather. A historical year such as `2017` uses that year's weather traces and repeats the selected [regional calendar template](editions/seasonal-ratings-and-timeslices.md#repeat-one-timeslice-reference-year). For 2026 hydro inflow it repeats that year's hydrology from the RefYear5000 traces, with AEMO's pairings for `2015` (2006–07 dry year) and `2025` (2019–20).

### Custom Timeslice

Set `timeslice` to the path of a CSV in the format of AEMO's released Timeslice trace, `timeslice_RefYear4006.csv` for 2024 or `timeslice_RefYear5000.csv` for 2026. ParseISP reads it in place of AEMO's file and uses it as given for every selected `reftrace`. Each `reftrace` still selects the weather and demand sources and names the output's `ref<year>` directory.

Each row gives `DATETIME` (`dd/mm/yyyy`, a model date), `NAME` (a NEM region and state, such as `QLD Hot Day`, `NSW Typical Summer`, or `VIC Winter`), and `TIMESLICE` (`-1` starts that state). A region keeps its state from midnight on that date until its next row, and starts in `Winter`.

For example, to study a climate projection's Hot Days with RefYear2017 weather and demand in 2030, write the projected dates as 2030 dates. The rows `02/02/2030,QLD Hot Day,-1` and `05/02/2030,QLD Typical Summer,-1` make 2 to 4 February 2030 Queensland Hot Days in this run.

```julia
using ParseISP

build_ISP26_datasets(
    years = [2030], reftrace = [2017],
    timeslice = "climate-timeslice.csv",
    output_root = "climate-timeslice-output",
    remove_trace_formats = [:zip, :csv],
)
```

The Timeslice affects seasonal generator and storage power, directional line limits, and line and circuit counts. Use a separate `output_root` for each experiment, or `overwrite=true` to delete the output root and build it again.

### Prepared-source examples

Set `PARSEISP_EXAMPLE_ISP2026_ROOT` to a prepared 2026 ISP download root containing the required IASR and EV workbooks (including the legacy thermal minimum up/down-time inputs), Core outlooks, extracted scenario models and selected trace Parquet files.
The examples use historical reference year 2017, Step Change and POE10. They require those sources; ParseISP does not substitute another reference year when one is missing.
Choose an output directory separate from the source root. Keeping `remove_trace_formats=Symbol[]` retains existing source formats.

```julia
using ParseISP, Dates, Arrow, DataFrames

source26 = abspath(ENV["PARSEISP_EXAMPLE_ISP2026_ROOT"])
outputs = abspath("pisp-example-output")
prepared26 = (
    downloadpath = source26,
    poe = [10], reftrace = [2017], scenarios = [2],
    download_from_AEMO = false,
    remove_trace_formats = Symbol[],
)

for step in (30, 60)
    output = joinpath(outputs, "range-$(step)")
    build_ISP26_datasets(; prepared26...,
        drange = [(Date(2030, 6, 28), Date(2030, 7, 3))], tstep = step,
        output_root = output,
        write_csv = false, write_arrow = true)
    demand = DataFrame(Arrow.Table(joinpath(output, "ODP", "ref2017",
        "schedule-28062030-03072030", "Demand_load_poe10_sched.arrow")))
    @show extrema(demand.date)
end
```

The source preparation flags are independent of dataset CSV/Arrow selection.
With both output formats disabled, the builders compute schedules without writing dataset files; prepared sources may still acquire derived Parquet caches.
`download_from_AEMO=false` prevents downloads.
`output_root=nothing` means relative output paths when formats are enabled; it is not a no-write option.

```julia
selected_output = joinpath(outputs, "generator-line")
build_ISP26_datasets(; prepared26...,
    years = [2030], assets = [:Generator, :Line],
    output_root = selected_output, write_csv = false, write_arrow = true)
@show DataFrame(Arrow.Table(joinpath(selected_output, "ODP", "ref2017",
    "schedule-2030", "Generator_capacity_sched.arrow")))
```

## Buildout rules

2024 reconstructs thermal and utility-storage New Entrants from its Core outlooks and released candidate options. Progressive Change NNSW/CQ medium storage uses a BESS4/BESS8 allocation approximation because Core identifies duration totals but not the BESS8/PHES8 family split. Generic BESS operational energy is 0.84 times nominal energy; named storage retains its own source properties. Thermal candidate economics retain the 2024 workbook summary's Green Energy Exports snapshot.

Supplying `buildout_filepath` selects the existing `sc_buildouts` manual workflow with declared 2024 properties instead of automatic thermal/storage reconstruction. VRE reconstruction is unchanged.

2026 always uses Core-based automatic thermal and utility-storage reconstruction; reconstruction failures propagate. Named lifecycles, utility VRE, rooftop PV, CER, EV and network developments retain their source rules.

### 2024 manual workbooks

A manual workbook has `tech`, `subregion`, `year`, `capacity` and `n` columns. `capacity` is per-unit MW and `n` is the unit count in force from 1 January of `year`.
The default sheet is `buildout_1`. A nonempty `sc_buildouts` maps every selected scenario to its sheet; keys for unselected scenarios are ignored, and unmapped scenarios or unusable sheets fail explicitly.

Manual technology labels use the declared 2024 compatibility properties.

Set `PARSEISP_EXAMPLE_ISP2024_ROOT` to prepared 2024 sources and `PARSEISP_EXAMPLE_BUILDOUT_WORKBOOK` to your study workbook with supported technology/subregion pairs and a `buildout_1` sheet:

```julia
source24 = abspath(ENV["PARSEISP_EXAMPLE_ISP2024_ROOT"])
build_ISP24_datasets(downloadpath = source24, years = [2030],
    buildout_filepath = abspath(ENV["PARSEISP_EXAMPLE_BUILDOUT_WORKBOOK"]),
    output_root = joinpath(outputs, "manual-2024"),
    download_from_AEMO = false, write_csv = false, write_arrow = true)
@show DataFrame(Arrow.Table(joinpath(outputs, "manual-2024", "Generator.arrow")))
```

Omit the workbook to build the 2024 source fleet:

```julia
build_ISP24_datasets(downloadpath = source24, years = [2030],
    output_root = joinpath(outputs, "source-2024"),
    download_from_AEMO = false, write_csv = false, write_arrow = true)
```

### Finite thermal-unit grouping

`generator_grouping=:identical` is the default and groups only finite thermal physical units whose unit/site evidence, operational properties, intrinsic histories and relevant contingency/coupling context establish equality over the source horizon.
`generator_grouping=:none` disables grouping and preserves the source representation.
Investment archetypes, aggregate capacity blocks, VRE and coupled hydro/storage remain separate. Missing unit or site evidence prevents grouping; equal MW or matching a short window is insufficient.

Three verified identical 100 MW units form one row with `n=3` and per-unit `capacity=100 MW`; installed capability uses the count and per-unit quantity once.
Commissioning and retirement change the summed count history. The static-only builders return `generator_grouping.membership`, which records `group_asset_key`, `member_asset_key`, `source_asset_key`, `source_ref`, `n` and `representative`.
This in-memory map preserves lineage and member envelopes.
Grouping changes the model row's name and alias. Consumers applying original member filters must use the member map.
An adequacy consumer must expand `n` into separate per-unit assets and preserve the count history. Table arithmetic does not establish commitment or common-cause outage equivalence.
A unit with a parameter filled from a ParseISP default groups only with units that took the same fields from defaults. In 2026 this covers the minimum up and down times, which the 2026 ISP does not publish.

Prepared 2024 sources can be compared using separate output roots. Rows that both modes emit have the same ID:

```julia
for grouping in (:none, :identical)
    build_ISP24_datasets(
        downloadpath = source24, poe = [10], reftrace = [2017], scenarios = [2],
        years = [2030], generator_grouping = grouping,
        output_root = joinpath(outputs, "grouping-$(grouping)"),
        write_csv = false, write_arrow = true,
        download_from_AEMO = false, remove_trace_formats = Symbol[])
    @show DataFrame(Arrow.Table(joinpath(outputs, "grouping-$(grouping)", "Generator.arrow")))
end
```

## Table selection, reuse and publication

`assets` defaults to all asset types. Both editions include `:Bus`, `:Demand`, `:ESS`, `:Generator`, `:Line`, and `:DER`. The 2026 ISP also includes `:Gas` and `:Electrolyser`. Buses have no schedules. The static catalogue and foreign-key universe remain complete for any selection.
Use `ParseISP.resolve_output_selection(assets)` to inspect the selected schedule fields.

The builders produce demand schedules, EVVPP load and charging limits, and generator and storage inflows for each reference year. The regional Timeslice also determines generator and storage `pmax`, directional line limits, and line and circuit counts for each reference year.

With `overwrite=false`, complete windows and reference years are skipped and existing files are reused. When needed, the builder reads schedules that are common to all reference years from a completed requested reference year in the same window. Other files, such as Demand files for other POEs, stay untouched, so POE runs can share one output root. If a write is interrupted, remove incomplete files before rerunning with `overwrite=false`.
Static tables are recomputed on every call. With `overwrite=false`, existing static CSV and Arrow files are kept. If one holds other names or IDs than this build, the build stops before writing and asks for `overwrite=true`, because the schedules it adds would use IDs that file does not give.

`output_root/Dataset.toml` records the options that decide what the files hold (edition, `development_path`, `scenarios`, `tstep`, `timeslice`, `generator_grouping`, and each edition's own options) and lists the `reftrace`, `poe`, and schedule windows written. For `timeslice` and `buildout_filepath`, it records the file's SHA-256, so an edited file counts as another option. Each build checks the record first. Other options, or files without a record, stop the build before it writes, because the windows it resumes would hold other data. The build writes the record once its static tables pass their checks and adds each window as it finishes. A static-only build records fewer options, and no `scenarios` unless a 2024 manual buildout reads them; a full build into the same root adds the rest. Static tables cover every scenario, so builds of different `scenarios` give the same static tables and IDs; they still need separate output roots.

`overwrite=true` starts fresh. Before building, it deletes the whole `output_root`, including reference years, windows, and POEs that the call does not request. Request every reference year, window, and POE the output root should hold in one call, for example `reftrace = [2017, 5000]` and `poe = [10, 50]`. `output_root` must not be `nothing` and must not contain or sit inside `downloadpath`.

Set both `write_csv` and `write_arrow` to `false` to compute every requested window without writing dataset files. The builders return `nothing`. Read outputs only after a build has finished.

### Reading output tables

`ParseISP.read_table` reads a ParseISP static or schedule table into a mutable `DataFrame`. Pass an extension-free stem to resolve `.arrow`, `.parquet`, then `.csv` in order, or pass an explicit `.arrow`, `.parquet`, or `.csv` path to require that exact file.

```@docs
ParseISP.read_table
```

### Static-only builds

The qualified static APIs require prepared edition inputs and share the full builder's projection and publication rules.
Both default to `write_csv=true, write_arrow=false`.
2024 manual-workbook and grouping controls match the corresponding full builder. Both formats false still writes `<downloadpath>/Auxiliary/`.

```julia
static24 = ParseISP.build_isp2024_static_datasets(
    downloadpath = source24, scenarios = [2],
    output_root = joinpath(outputs, "static24"))
static26 = ParseISP.build_isp2026_static_datasets(
    downloadpath = source26,
    output_root = joinpath(outputs, "static26"))
@show static24.ts.gen static26.ts.ess
```

## Split coordinated-CER storage builders

The regular 2026 build emits one `VPP_CER_<subregion>` identity from the full Coordinated CER storage outlook, which includes V2G.
The four builders below provide a split representation: `VPP_BATTERY_<subregion>` for the residual coordinated-CER battery fleet and `VPP_V2G_<subregion>` for V2G.
Use the split pair instead of the aggregate.
Using both representations duplicates the coordinated fleet and counts V2G twice.

Prepare the inputs before calling these helpers: `battery` is the table returned by `read_isp2026_battery_storage_properties`; `baseline_capacity` and `baseline_energy` are the Step Change Core storage outlook tables selected for CDP4 (ODP); and `v2g_capacity` and `v2g_depth` are the normalised long tables returned by `normalize_isp2026_ev_v2g_capacity` and `normalize_isp2026_ev_v2g_depth`, with `scenario`, `subregion`, `financial_year` and `value` columns (`value` is MW for capacity and MWh for depth).
`bus_rows` and `bus_ids` provide the matching subregions and bus IDs.
For trajectories, the Core outlook dictionaries map scenario IDs to their Core tables, `scenarios` lists the V2G scenario IDs, and `max_soc` is the Coordinated CER maximum-state-of-charge fraction.

```julia
battery_rows = ParseISP.build_isp2026_vpp_battery_ess_rows(
    battery, baseline_capacity, baseline_energy,
    v2g_capacity, v2g_depth, bus_rows, bus_ids)
v2g_rows = ParseISP.build_isp2026_v2g_ess_rows(
    battery, v2g_capacity, v2g_depth, bus_rows, bus_ids)

battery_trajectories = ParseISP.build_isp2026_vpp_battery_trajectories(
    core_storage_capacity, core_storage_energy,
    v2g_capacity, v2g_depth, bus_rows, max_soc)
v2g_trajectories = ParseISP.build_isp2026_v2g_trajectories(
    v2g_capacity, v2g_depth, bus_rows, scenarios)
```

```@docs
ParseISP.build_isp2026_vpp_battery_ess_rows
ParseISP.build_isp2026_vpp_battery_trajectories
ParseISP.build_isp2026_v2g_ess_rows
ParseISP.build_isp2026_v2g_trajectories
```

## Auxiliary persistence

Both full and static-only dataset builders, and `build_pipeline`, accept `save_auxiliary_csv=false`. AEMO Core XLSX is the authoritative source; the default reusable Auxiliary format is Parquet, with optional CSV for inspection. Each edition stores wide `CapacityOutlook<edition>.parquet`, `StorageCapacityOutlook<edition>.parquet` and `StorageEnergyOutlook<edition>.parquet` tables under `<downloadpath>/Auxiliary/`, preserving all scenarios and Core CDPs, including counterfactual rows where published. Capacity is in MW and storage energy is in GWh; financial-year columns and missing values are retained.

Every build reads the Core sheets again and replaces these caches. Before it replaces a file, it compares the new content with the old file and warns when they differ, because outputs built earlier from the same `downloadpath` used the old content and may be stale. For example, a `reftrace = [2017]` build followed by a `reftrace = [5000]` build with the same ParseISP version and sources gives no warning. If a ParseISP upgrade changes the caches, the warning means the `2017` outputs need rebuilding. `save_auxiliary_csv=true` also writes each cache as CSV, and a CSV that already exists is replaced with the cache. Current dataset selection remains `CDP14` for 2024 and `CDP4 (ODP)` for 2026.

Every build allocates static IDs afresh, in the same order. The identity list of each static table, such as Bus, Demand, Line, Generator, ESS, and DER, includes keys the build does not emit, so output IDs need not be contiguous or match row positions. In the 2026 Generator namespace, canonical Summary Mapping source identities and stable derived model identities may therefore be present even when they are not emitted in the current `Generator.csv`. `Generator.csv` is the current Generator representation projection, not the complete Generator identity universe.

The key lists come from the IASR workbook and the edition's candidate lists, not from the requested `scenarios`, `years`, `generator_grouping`, or `spatial_resolution`. New-entrant candidates of every scenario take keys: every subregion with every 2024 thermal technology, every 2024 storage candidate in the three PLEXOS models, every 2026 storage option in `ISP26_NEW_ENTRANT_STORAGE_OPTIONS`, and each storage family and duration that those candidates allow in a subregion (`STORAGE_<FAMILY>_<d>H_<subregion>`) or REZ (`STORAGE_<FAMILY>_<d>H_<REZ>`). Generator keys also include every identical-unit group and every 2026 REZ utility-VRE piece (`LSPV_<REZ>`, `WIND_<REZ>`). Each list holds the IASR keys first and then the keys ParseISP derives, each block in static order. Derived keys are the utility-VRE and rooftop lumps (`LSPV_`, `WIND_`, `RTPV_`), New Entrant storage aggregates and REZ children (`STORAGE_`), coordinated CER, V2G, and battery storage (`VPP_`), and identical-unit groups. A new derived key therefore never changes an IASR key's ID, and rows that two builds both emit keep the same ID across scenario selections, grouping modes, and resolutions. 2024 manual buildouts take IDs after the source rows.

`Generator.csv` and `ESS.csv` list rows in static order, not ID order, in both editions. The Generator static order is modelling role (existing, then new entrants), technology, type, fuel, Bus, name, and asset key. ESS uses the same order without fuel, with coordinated CER (`VPP_`) storage after the new entrants. DER identities list all DSP bands first and then all EV rows, each in Bus order. Current 2026 output retains aggregate utility-VRE rows and canonical thermal candidate rows; identities that the identity list holds but that representation does not select are not emitted. Generator schedule tables reference only Generator identities emitted in the current static projection.

## Source acquisition

`ParseISP.download_ISP24_reports` and `ParseISP.download_ISP26_reports` download selected report PDFs.
`ParseISP.download_isp2024_assets` and `ParseISP.download_isp2026_assets` download the inputs workbooks, the generation and storage outlook, and the boundary files.
`ParseISP.download_ISP24_model` and `ParseISP.download_ISP26_model` download the PLEXOS model package: the model archive and its solar, wind, and timeslice trace archives, plus the hydro trace archive in the 2026 ISP.
The build downloads the per-reference-year traces it needs, and `ParseISP.ISPdatabuilder.extract_downloads` extracts downloaded source archives.

Download selected ISP report PDFs:

```julia
using ParseISP

ParseISP.download_ISP24_reports(
    outdir = joinpath(@__DIR__, "..", "data", "ISP24", "pisp-reports"),
    overwrite = false,
)

ParseISP.download_ISP26_reports(
    outdir = joinpath(@__DIR__, "..", "data", "ISP26", "pisp-reports"),
    overwrite = false,
)
```

Download and extract the 2026 ISP source assets and PLEXOS model package:

```julia
using ParseISP

isp2026_downloads_dir = joinpath(
    @__DIR__,
    "..",
    "data",
    "ISP26",
    "pisp-downloads",
)

source_paths = ParseISP.download_isp2026_assets(
    outdir = isp2026_downloads_dir,
    overwrite = false,
)
model_paths = ParseISP.download_ISP26_model(
    downloadpath = isp2026_downloads_dir,
    overwrite = false,
)

ParseISP.ISPdatabuilder.extract_downloads(
    data_root = isp2026_downloads_dir,
)
```

The [2026 ISP overview](editions/isp2026.md) describes source acquisition and the build.
The [2024 ISP overview](editions/isp2024.md) describes the 2024 ISP build.

## Trace Parquet export

`ParseISP.export_trace_csvs` restores one trace Parquet file's original CSVs to disk.
`ParseISP.export_all_trace_csvs` walks a directory tree and exports every trace Parquet file found under it, stopping and naming the first file that fails.

```@docs
ParseISP.export_trace_csvs
ParseISP.export_all_trace_csvs
```

Both functions read the exported filenames from the Parquet file's own metadata rather than re-deriving them from a naming pattern, so the restored CSVs match the sources in column count, row count, and file count.
Stored half-hourly values are `Float32`, so a restored file's exact text formatting is not guaranteed to match the source byte for byte.

`destination` defaults to the Parquet file's own path with the `.parquet` suffix removed, so a restored trace lands back in the directory it was built from.
`overwrite = false` raises an error if any target CSV already exists there.

### Solar and wind availability traces

```julia
using ParseISP

downloads_dir = joinpath(@__DIR__, "..", "data", "ISP24", "pisp-downloads")

ParseISP.export_trace_csvs(joinpath(downloads_dir, "Traces", "solar_2017.parquet"))
ParseISP.export_trace_csvs(joinpath(downloads_dir, "Traces", "wind_2017.parquet"))
```

### Demand traces

```julia
using ParseISP

downloads_dir = joinpath(@__DIR__, "..", "data", "ISP24", "pisp-downloads")

ParseISP.export_trace_csvs(
    joinpath(downloads_dir, "Traces", "demand_CNSW_Green Energy Exports.parquet"),
    destination = joinpath(@__DIR__, "pisp-restored", "demand_CNSW_Green Energy Exports"),
    overwrite = true,
)
```
