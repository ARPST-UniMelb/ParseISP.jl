# API reference

`build_datasets` downloads AEMO's files and writes the static tables and schedules of one ISP edition: `ISP24()`, `ISP26()`, or `ISPLatest()` for the newest edition.
`ParseISP.build_static_datasets` writes only the static tables.
The [2026 ISP overview](editions/isp2026.md) and [2024 ISP overview](editions/isp2024.md) describe what each edition builds, and the [Quickstart](quickstart.md) shows the installation and a small first build.

## Builder options

`download_root` is the folder for AEMO's files, as in the [Quickstart](quickstart.md), and each edition has its own folder by default.
A study that moves to another edition therefore changes `edition`, `download_root`, and the edition-only keywords below.

```julia
edition = ISP26()
download_model(edition; downloadpath = download_root)
build_datasets(edition; downloadpath = download_root, years = [2030], poe = [10])
```

Both editions take these keywords.

| Keyword | Default | Use |
| --- | --- | --- |
| `downloadpath` | `data/ISP24/pisp-downloads` or `data/ISP26/pisp-downloads` under the package root | AEMO source folder |
| `download_from_AEMO` | `true` | Fetch missing sources |
| `poe` | `[10]` | Demand probability of exceedance (POE) levels, in percent |
| `reftrace` | `[4006]` (2024), `[5000]` (2026) | [Reference weather traces](#Weather-and-Timeslice-selection) |
| `timeslice` | `nothing` | [Custom regional Timeslice](#Custom-Timeslice) CSV for seasonal ratings |
| `years`, `drange` | `nothing` | [Planning years or date ranges](#Planning-years,-date-ranges,-scenarios,-and-POE) of the schedules. A build needs one of the two, and not both |
| `tstep` | `30` | Interval length, 30 or 60 minutes. An hourly value is the mean of two half-hours |
| `scenarios` | `[1, 2, 3]` | Scenario IDs of the schedule rows; static tables cover every scenario |
| `development_path` | `"CDP14"` (2024), `"CDP4 (ODP)"` (2026) | Development path. Only the edition's Optimal Development Path (ODP) is accepted |
| `assets` | `:Bus`, `:Demand`, `:ESS`, `:Generator`, `:Line`, and `:DER`, plus `:Gas` and `:Electrolyser` in 2026 | [Table selection](#Table-selection,-reuse-and-publication) |
| `climate_factor_hydro_inflow` | `true` (2024), `false` (2026) | [Hydro climate factor](#Hydro-climate-factor) in inflow and annual energy limits |
| `generator_grouping` | `:identical` | [Identical thermal units in one row](#Identical-thermal-units-in-one-row); `:none` keeps individual units |
| `output_root` | `pisp-datasets` beside `downloadpath` | Dataset folder |
| `write_csv`, `write_arrow` | `true`, `false` | File formats of the dataset. With both `false`, a build writes no dataset files, but still updates the copies of AEMO's data in `downloadpath` |
| `remove_trace_formats` | `Symbol[]` | AEMO's trace files to delete: `:zip` deletes an archive once its files are extracted or already have Parquet copies, and `:csv` deletes the CSV files once their Parquet copies exist. ParseISP verifies a Parquet file against the CSV files only when creating it, and reuses existing Parquet files without re-checking them |
| `overwrite` | `false` | `true` deletes `output_root` first, even with both output formats disabled |
| `save_auxiliary_csv` | `false` | `true` also writes the [auxiliary files](#Copies-of-the-Core-outlook) as CSV. A CSV copy that already exists is updated in every build |

With `ISP24()`, `build_datasets` also takes `buildout_filepath` (default `nothing`) and `sc_buildouts` (default empty) for [your own thermal and storage buildouts](#Buildout-rules).
With `ISP26()`, it also takes these keywords:

| Keyword | Default | Use |
| --- | --- | --- |
| `net_negative_hydro_inflow` | `true` | Offset [negative hydro inflow](#Negative-hydro-inflow) with the positive inflow around it |
| `cascade_hydro_inflow` | `true` | Give the lower stations of [hydro cascades](#Hydro-cascades) the inflow of the storages above them |
| `reallocate_negative_demand` | `true` | Move [negative demand](#Negative-demand) of a subregion to the rest of its region |
| `spatial_resolution` | `:subregion` | `:rez` gives separate rows for renewable energy zones and named farms ([REZ resolution](#REZ-resolution)) |

By default, a build keeps AEMO's trace archives and CSV files as well as the Parquet copies, which takes around 230 GB for the full 2026 ISP.
`remove_trace_formats = [:zip, :csv]` keeps only the Parquet copies, and `[:zip]` or `[:csv]` alone deletes only that format.

```@docs
ParseISP.build_datasets
ParseISP.build_static_datasets
ParseISP.ISP24
ParseISP.ISP26
ParseISP.ISPLatest
```

## 2024 ISP dataset construction

A build divides its planning years or date ranges into blocks for each scenario, with a new block at each 1 July.
The two functions below create these blocks for either edition without clipping them to the [scheduled period](#Planning-years,-date-ranges,-scenarios,-and-POE) (1 July 2026 to 30 June 2050 for the 2026 ISP).
For the planning year 2026, `fill_problem_table_year` therefore gives two blocks for each scenario, and a 2026 ISP build has only July–December.
The tutorials for the [2026 ISP](generated/isp2026/tutorials/building-problem-table.md) and the [2024 ISP](generated/isp2024/tutorials/building-problem-table.md) show the blocks.

```@docs
ParseISP.fill_problem_table_year
ParseISP.fill_problem_table_drange
```

### Build examples

Build datasets for complete planning years:

```julia
using ParseISP

ParseISP.build_datasets(ISP24();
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

ParseISP.build_datasets(ISP24();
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

Both examples delete AEMO's trace archives and CSV files, and keep the Parquet copies.
Without `remove_trace_formats`, a build keeps all three ([Builder options](#Builder-options)).

## 2026 ISP dataset construction

```@docs
ParseISP.merge_rez_to_subregion
```

### Negative hydro inflow

AEMO's 2026 ISP inflow traces for Tasmania and Tumut contain negative values, for example on every day of January 2035 in Tasmania.
With `net_negative_hydro_inflow = true`, the default, ParseISP sets the negative values to zero and lowers the positive inflow around them, so that the total volume stays the same.
`false` keeps AEMO's negative values.

The result depends on the reference year:

- **`reftrace = [5000]`:** ParseISP offsets the negative values over the whole trace, so a date has the same inflow whichever years or date ranges a build covers.
- **A historical `reftrace`:** ParseISP offsets them within each planning year or date range, so the inflow on a date can depend on the length of the range. A range in which a storage has more negative than positive inflow stops the build with an error, and a longer range can avoid this.

### Hydro cascades

In AEMO's PLEXOS model, water released from some storages flows to the storage of a station below and generates there again.
ParseISP has no links between stations.
Instead, with `cascade_hydro_inflow = true`, the default, it adds the natural inflow of all the storages above Murray 2, Upper Tumut 2, and Tumut 3 to the inflow of these stations, converted to MW at the `Efficiency Incr` of the lower storage.

A model can use this water as soon as it flows into the upper storage, and not only when the station above releases it.
`Generator.emax` of Murray 2 and Upper Tumut 2 therefore also includes the volume of the storages above, so that a model can keep the water for as long as the upper storage could.
`ESS.emax` of Tumut 3 does not change.

With `false`, each storage has only its own natural inflow and volume, as in the PLEXOS model.
AEMO publishes no natural inflow for Murray 2, so Murray 2 then has no inflow.
A model that passes water from one station to the next needs `cascade_hydro_inflow = false`, so that it does not count the water twice.
Changing this setting requires a different `output_root`, or `overwrite = true`, which deletes the existing dataset.
[2026 ISP: Hydro storage, energy limits, and cascades](generated/isp2026/reference/hydro-storage-and-cascades.md) gives the PLEXOS links and the added energy.

### Negative demand

In some half-hours, AEMO's traces give a subregion a negative demand, as in South East South Australia (SESA).
With `reallocate_negative_demand = true`, the default, ParseISP sets this demand to zero and lowers the demand of the other subregions in the region, in proportion to their demand.
The regional totals of `Demand_load` and `Demand_load_modelling` stay the same, and the build log lists the changes.
`false` keeps AEMO's values.
[2026 ISP: South Australian negative demand](generated/isp2026/analyses/negative-demand-reallocation.md) compares three days with and without this change.

### REZ resolution

With `spatial_resolution = :rez`, the solar, wind, and new storage of a subregion are divided between its renewable energy zones (REZs) and named farms, so a study can change the trace of one zone or farm.
ParseISP writes this dataset to `pisp-datasets-rez` beside `downloadpath` by default, and `assets` must include `:Generator`.
Each new row stays on the bus of its subregion, and together they add up to the row of a `:subregion` build:

- **Solar and wind:** each `LSPV_<subregion>` and `WIND_<subregion>` row is divided into one row for each named farm, built or not yet built, one `LSPV_<REZ>` or `WIND_<REZ>` row for the other capacity in each REZ, and the subregion row, which keeps the rest. Offshore REZs have one row for fixed (`_WFX`) and one for floating (`_WFL`) wind farms, and the `LSPV_Distributed_Resources_<subregion>` rows are distributed solar.
- **New storage:** the storage in a REZ moves from `STORAGE_<family>_<hours>H_<subregion>` to `STORAGE_<family>_<hours>H_<REZ>`. The amount is the `Large-scale storage` of the REZ in the Core outlook, minus the named storage in the REZ and the New Entrant storage that can only be built there.
- **Static values:** of the utility-scale solar and wind rows, only the farms that are already built have a static `pmax` above zero, which is their IASR capacity. New Entrant storage has zero for `capacity`, `pmax`, `lmax`, and `emax`, and its `emax_nom` is zero for batteries and empty for pumped hydro. The schedules give the MW and MWh.
- **Zones:** `Generator.id_rez` and `ESS.id_rez` give the REZ of each row, and are empty for a row that is not in a REZ.

An asset that is in both datasets has the same ID in both.

After a study changes the traces of single farms or zones, for example with a derating model, `merge_rez_to_subregion` aggregates the rows back into the 15-subregion layout:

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

The function reads only ParseISP's static tables and schedules, and ignores the other files in `input_root`.
[2026 ISP: REZ resolution and merging to subregions](generated/isp2026/validation/rez-resolution.md) compares the REZ rows with the standard rows, and a merged dataset with a standard build.

## Planning years, date ranges, scenarios, and POE

`build_datasets` returns `nothing`, because it writes the schedules of one planning year or date range at a time to files.
With `reftrace = [2017]`, the schedules of 2030 are in `ODP/ref2017/schedule-2030` below `output_root`, and those of a date range in a folder such as `schedule-28062030-03072030`.

A build needs either `years` or `drange`, and not both.
ParseISP clips each planning year and date range to the scheduled period below:

| | 2024 ISP | 2026 ISP |
| --- | --- | --- |
| Values of `years` | 2024–2052 | 2026–2050 |
| Period of the schedules | 1 July 2024 to 30 June 2052 | 1 July 2026 to 30 June 2050 |
| Base year, without schedules | FY2023–24 | FY2025–26 |
| Last year of the Core outlook | FY2051–52 | FY2049–50 |
| Scenario IDs 1, 2, and 3 | Progressive Change, Step Change, and Green Energy Exports | Slower Growth, Step Change, and Accelerated Transition |

The first planning year therefore has only July–December, and the last one only January–June.
A year or range completely outside the period is an error.

A date range takes `Date`, `DateTime`, or `dd-mm-yyyy` strings, and always covers complete days, even when a `DateTime` includes a time.
Each time in a schedule is the start of an interval, so the last interval of each day starts at 23:30 with `tstep = 30` and 23:00 with `tstep = 60`.

`Demand_load` has one file for each value of `poe`, and in the 2026 ISP so do `Demand_load_modelling`, `Demand_icl`, and `EVVPP_load`.
Of these four schedules, POE90 writes only `Demand_load_modelling`, because AEMO publishes no POE90 traces of `EVVPP` or `ICL`.
With `poe = [90]` alone, a 2026 ISP build also writes no `EVVPP_energy` or `EVVPP_lmax`.
Every other schedule has one file, and `Generator_pmax_sched` uses the rooftop PV traces of the first value of `poe`.

### Weather and Timeslice selection

The default `reftrace` is `[4006]` for the 2024 ISP and `[5000]` for the 2026 ISP, the composite traces that AEMO used to find the ODP of each edition.
`4006` repeats a sequence of 14 historical weather years, and `5000` a sequence of 16.

A historical year, such as `2017`, gives every financial year the weather of that one year, and repeats its [regional calendar](editions/seasonal-ratings-and-timeslices.md#Repeat-one-Timeslice-reference-year) of hot days, summer, and winter.
The hydro inflow also repeats the hydrology of that year, which ParseISP takes from the RefYear5000 traces in the 2026 ISP.
AEMO pairs `2015` with the hydrology of the dry year FY2006–07 instead, and in the 2026 ISP also `2025` with that of FY2019–20.

### Custom Timeslice

Set `timeslice` to the path of a CSV in the format of AEMO's released Timeslice trace, `timeslice_RefYear4006.csv` for 2024 or `timeslice_RefYear5000.csv` for 2026. ParseISP reads it in place of AEMO's file and uses it as given for every selected `reftrace`. Each `reftrace` still selects the weather and demand sources and names the output's `ref<year>` directory.

Each row gives `DATETIME` (`dd/mm/yyyy`, a model date), `NAME` (a NEM region and state, such as `QLD Hot Day`, `NSW Typical Summer`, or `VIC Winter`), and `TIMESLICE` (`-1` starts that state). A region keeps its state from midnight on that date until its next row, and starts in `Winter`.

For example, to study a climate projection's Hot Days with RefYear2017 weather and demand in 2030, write the projected dates as 2030 dates. The rows `02/02/2030,QLD Hot Day,-1` and `05/02/2030,QLD Typical Summer,-1` make 2 to 4 February 2030 Queensland Hot Days in this run.

```julia
using ParseISP

build_datasets(ISP26();
    years = [2030], reftrace = [2017],
    timeslice = "climate-timeslice.csv",
    output_root = "climate-timeslice-output",
    remove_trace_formats = [:zip, :csv],
)
```

The Timeslice affects seasonal generator and storage power, and directional line limits. Changing the calendar requires a different `output_root`, or `overwrite = true`, which deletes the existing dataset.

### Hydro climate factor

AEMO's 2024 ISP lowers hydro inflow for climate change. The [Hydro Climate Factor](generated/isp2024/reference/sources/inputs_and_assumptions/hydro-climate-factor.md) worksheet gives the change for each area, scenario, and financial year. In the scheduled years it is 3% to 7% in southern Queensland, New South Wales, and Victoria, up to about 2% in Tasmania, and zero in North Queensland.

`climate_factor_hydro_inflow` sets whether inflow and annual energy limits include it:

| Edition | `true` | `false` |
| --- | --- | --- |
| 2024 ISP | Default. AEMO's traces, which include the factor, and the Snowy inflow times the factor | Inflow without the factor |
| 2026 ISP | AEMO's 2026 traces times the 2024 factor of the same scenario ID | Default. AEMO's traces, which have no factor |

AEMO removed the factor from the 2026 ISP, so `true` is a sensitivity on that edition, and [2026 ISP: Hydro climate factor](generated/isp2026/validation/hydro-climate-factor.md) shows its effect. The [scenario IDs](#Planning-years,-date-ranges,-scenarios,-and-POE) of the two editions match by emissions pathway.

```julia
using ParseISP

build_datasets(ISP26();
    years = [2030],
    climate_factor_hydro_inflow = true,
    output_root = "hydro-climate-output",
    remove_trace_formats = [:zip, :csv],
)
```

Inflow takes the factor of its own financial year.
Annual energy limits, and the Snowy inflow of FY2022–23 in the 2024 ISP, take the factor of the next financial year, as in AEMO's 2024 files ([evidence](generated/isp2024/reference/hydro-parameters-and-constants.md#Climate-factor-in-the-published-inflow)).
With a historical `reftrace`, every financial year has the same hydrology, so only the factor changes.
`Generator.emax` and `ESS.emax` do not change.
Changing this setting requires a different `output_root`, or `overwrite = true`, which deletes the existing dataset.

### Prepared-source examples

The examples below build from AEMO files that are already downloaded and extracted, for reference year 2017, Step Change, and POE10.
The environment variable `PARSEISP_EXAMPLE_ISP2026_ROOT` gives the path of the folder with these files: the IASR and EV workbooks, AEMO's 2024 and 2019 workbooks with the minimum up and down times, the Core outlooks, the PLEXOS models of the scenarios, and the Parquet traces.
A build stops when a trace of the selected reference year is missing, and does not use another year instead.
The dataset goes to a separate folder, and `remove_trace_formats = Symbol[]` keeps the source files.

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
    build_datasets(ISP26(); prepared26...,
        drange = [(Date(2030, 6, 28), Date(2030, 7, 3))], tstep = step,
        output_root = output,
        write_csv = false, write_arrow = true)
    demand = DataFrame(Arrow.Table(joinpath(output, "ODP", "ref2017",
        "schedule-28062030-03072030", "Demand_load_poe10_sched.arrow")))
    @show extrema(demand.date)
end
```

With `write_csv = false` and `write_arrow = false`, `build_datasets` calculates the schedules without writing them, and it can still create Parquet copies of the traces in `downloadpath`.
`output_root = nothing` does not turn off writing: it writes the dataset to the working directory.

The next call builds only the schedules of generators and lines:

```julia
selected_output = joinpath(outputs, "generator-line")
build_datasets(ISP26(); prepared26...,
    years = [2030], assets = [:Generator, :Line],
    output_root = selected_output, write_csv = false, write_arrow = true)
@show DataFrame(Arrow.Table(joinpath(selected_output, "ODP", "ref2017",
    "schedule-2030", "Generator_capacity_sched.arrow")))
```

## Buildout rules

By default, ParseISP takes new thermal generators and utility-scale storage from the Core outlook of AEMO's development path.
[2026 ISP: Build-out defaults](generated/isp2026/reference/buildout-defaults.md) gives the sources and rules of the 2026 ISP, and the [2024 ISP preprocessing workflow](editions/isp2024-preprocessing.md#New-entrants) those of the 2024 ISP.

Supplying `buildout_filepath` selects the existing `sc_buildouts` manual workflow with declared 2024 properties instead of automatic thermal/storage reconstruction. VRE reconstruction is unchanged.

In the 2026 ISP, ParseISP always takes new thermal generators and utility-scale storage from the Core outlook.

### 2024 manual workbooks

A manual workbook has `tech`, `subregion`, `year`, `capacity` and `n` columns. `capacity` is per-unit MW and `n` is the unit count in force from 1 January of `year`.
The default sheet is `buildout_1`. A nonempty `sc_buildouts` maps every selected scenario to its sheet; keys for unselected scenarios are ignored, and unmapped scenarios or unusable sheets fail explicitly.

Manual technology labels use the declared 2024 compatibility properties.

Set `PARSEISP_EXAMPLE_ISP2024_ROOT` to prepared 2024 sources and `PARSEISP_EXAMPLE_BUILDOUT_WORKBOOK` to your study workbook with supported technology/subregion pairs and a `buildout_1` sheet:

```julia
source24 = abspath(ENV["PARSEISP_EXAMPLE_ISP2024_ROOT"])
build_datasets(ISP24(); downloadpath = source24, years = [2030],
    buildout_filepath = abspath(ENV["PARSEISP_EXAMPLE_BUILDOUT_WORKBOOK"]),
    output_root = joinpath(outputs, "manual-2024"),
    download_from_AEMO = false, write_csv = false, write_arrow = true)
@show DataFrame(Arrow.Table(joinpath(outputs, "manual-2024", "Generator.arrow")))
```

Omit the workbook to build the 2024 source fleet:

```julia
build_datasets(ISP24(); downloadpath = source24, years = [2030],
    output_root = joinpath(outputs, "source-2024"),
    download_from_AEMO = false, write_csv = false, write_arrow = true)
```

### Identical thermal units in one row

Many thermal stations have several identical units.
With `generator_grouping = :identical`, the default, such units share one row of `Generator`, where `n` is the number of units and `capacity` is the MW of one unit.
Eraring in the 2026 ISP has `n = 4` and `capacity = 720`, so the station has 2,880 MW.
With `:none`, each of these units has its own row.

Units share a row only when they have the same station, unit size, parameters, and seasonal ratings.
Bayswater has two rows, because `BW01` has 660 MW and the other three units have 685 MW each.
Hydro, storage, solar, wind, and New Entrant rows are not grouped.

A grouped row affects a model in three ways:

- **Names:** the `alias` contains all the units, such as `ER01;ER02;ER03;ER04`, so an exact match on `ER01` finds no row. `build_static_datasets` returns `generator_grouping.membership`, which gives the key of the row (`group_asset_key`) for each unit (`member_asset_key`), and `artifacts.generator_ids`, which gives the `id_gen` for each row key.
- **Outages:** an outage can affect one unit and not the whole row, so an adequacy model has to divide the row into `n` units. `Generator_n_sched` gives the number of units in service on each date, because units of one row can start or retire on different dates.
- **Unit commitment:** each unit starts and stops on its own, so one on/off state for the whole row is not enough.

The loop below writes two 2024 ISP datasets to separate folders, one with individual units and one with identical units grouped together.
Generators that remain ungrouped keep the same `id_gen` in both datasets.

```julia
for grouping in (:none, :identical)
    build_datasets(ISP24();
        downloadpath = source24, poe = [10], reftrace = [2017], scenarios = [2],
        years = [2030], generator_grouping = grouping,
        output_root = joinpath(outputs, "grouping-$(grouping)"),
        write_csv = false, write_arrow = true,
        download_from_AEMO = false, remove_trace_formats = Symbol[])
    @show DataFrame(Arrow.Table(joinpath(outputs, "grouping-$(grouping)", "Generator.arrow")))
end
```

## Table selection, reuse and publication

`assets` selects the schedules that a build writes, and [Builder options](#Builder-options) lists its values.
A build always writes all static tables, whichever assets are selected.
`:Bus` has no schedules, and `:Demand` also selects the `EVVPP` and `DataCentre_energy` schedules of the 2026 ISP.

Each `ref<reftrace>` folder contains all the selected schedules.
The schedules of demand (except `Demand_furnace_sched`), coordinated EV charging (`EVVPP_load` and `EVVPP_lmax`), inflow, available power (`pmax`), and line limits (`fwcap` and `rvcap`) can change with the reference year.
The other schedules, such as `Generator_capacity_sched`, are the same for every reference year.

### Adding to a dataset

With `overwrite = false`, the default, a build keeps the files in `output_root` and writes only what is missing.
A later build can therefore add planning years, reference years, or POE levels to the same folder.
After an interrupted build, the incomplete files have to be deleted first, because the next build keeps every file that exists, even an incomplete one.

`output_root/Dataset.toml` records the edition, `development_path`, `scenarios`, `tstep`, `timeslice`, `generator_grouping`, and edition-specific options, and lists the `reftrace`, `poe`, and planning years or date ranges written.
For `timeslice` and `buildout_filepath`, it records the file's SHA-256, so editing either file changes the recorded option.
A build stops with an error in three cases:

- **Changed option:** an option differs from the record. Builds with different `scenarios`, for example, need separate folders, even though their static tables and IDs are the same.
- **No record:** the folder contains files, but no `Dataset.toml`.
- **Changed assets:** a static table in the folder has different names or IDs from the new build, so the new schedules would refer to different assets.

A static-only build records fewer options and includes `scenarios` only for manual 2024 buildouts.
A later full build adds the remaining options.

### Starting again

`overwrite = true` deletes the whole `output_root` before the build, including reference years, planning years, and POE levels that the call does not request.
One call therefore has to request everything that the folder should contain, for example `reftrace = [2017, 5000]` and `poe = [10, 50]`.
`output_root` cannot be `nothing` in this case, and neither `output_root` nor `downloadpath` can be inside the other.

**`overwrite = true` deletes the folder even with `write_csv = false` and `write_arrow = false`.**
With both formats off, a build calculates every requested planning year or date range, and does not read or write `Dataset.toml`.

### Reading output tables

`ParseISP.read_table` reads a static table or schedule into a `DataFrame`.
For a name without an extension, it looks for `.arrow` first, then `.parquet`, and then `.csv`, so a folder with both CSV and Arrow files gives the Arrow table.

```@docs
ParseISP.read_table
```

### Static-only builds

`ParseISP.build_static_datasets` does not download AEMO's files, so `downloadpath` must already contain them, downloaded and extracted.
The function returns the static tables and writes them to disk as CSV by default.
In the example below, `static24.ts.gen` contains the 2024 ISP generator table.
`output_root`, `overwrite`, `generator_grouping`, and `Dataset.toml` work as in `build_datasets`.
With `ISP24()`, the function also takes `buildout_filepath` and `sc_buildouts` for manual buildouts.
With `write_csv = false` and `write_arrow = false`, it writes no dataset, but still updates the files in `<downloadpath>/Auxiliary/`.

```julia
static24 = ParseISP.build_static_datasets(ISP24();
    downloadpath = source24, scenarios = [2],
    output_root = joinpath(outputs, "static24"))
static26 = ParseISP.build_static_datasets(ISP26();
    downloadpath = source26,
    output_root = joinpath(outputs, "static26"))
@show static24.ts.gen static26.ts.ess
```

## Split coordinated-CER storage builders

In a 2026 ISP build, `VPP_CER_<subregion>` combines coordinated customer batteries and vehicle-to-grid (V2G) EVs in one row per subregion.
The four functions below separate V2G (`VPP_V2G_<subregion>`) from customer batteries (`VPP_BATTERY_<subregion>`).
They return the static rows and the power and energy limits for each financial year.
The functions leave the original rows in place, so a model that uses the separate rows must remove `VPP_CER_<subregion>` to avoid counting the same storage twice.

| Argument | Content |
| --- | --- |
| `battery` | Table from `read_isp2026_battery_storage_properties` |
| `baseline_capacity`, `baseline_energy` | Storage capacity and storage energy in the Step Change Core outlook, for CDP4 (ODP) |
| `core_storage_capacity`, `core_storage_energy` | The same two tables for each scenario, as dictionaries with the scenario ID as key |
| `v2g_capacity`, `v2g_depth` | Tables from `normalize_isp2026_ev_v2g_capacity` and `normalize_isp2026_ev_v2g_depth`, with the columns `scenario`, `subregion`, `financial_year`, and `value` (MW for capacity, and MWh for depth) |
| `bus_rows`, `bus_ids` | The subregions and their bus IDs |
| `scenarios` | Scenario IDs for the V2G rows |
| `max_soc` | Maximum state of charge of coordinated customer storage, as a fraction |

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

## Copies of the Core outlook

Every build reads the Core outlook workbooks and saves their tables as Parquet files in `<downloadpath>/Auxiliary/`.
`CapacityOutlook2026.parquet`, for example, gives the capacity in MW for all scenarios and all of AEMO's candidate development paths, including the counterfactual, and `StorageEnergyOutlook2026.parquet` gives the storage energy in GWh.
A study can use these files to compare development paths, because a ParseISP dataset contains only the ODP.
`Retirements2026.parquet` gives the retirement dates of the ODP only, so a study cannot use it for this comparison.
`save_auxiliary_csv = true` also writes the files as CSV, and a build updates every CSV copy that already exists.

Every build replaces these files and warns when the new content is different.
The warning means that datasets built earlier from the same `downloadpath` can be out of date and need a rebuild, for example after a ParseISP upgrade that changes the files.
A build with another `reftrace` gives no warning, because the files do not depend on the reference year.

## IDs in the static tables

A model has to join tables on the ID columns, and not on row numbers, because the rows of `Generator` and `ESS` are not in ID order, and some IDs are skipped.
In a default 2026 ISP build, `Generator` has 334 rows with IDs from 1 to 1,230.

ParseISP assigns an ID to every asset that a build can contain, such as single units and their groups, the New Entrants of every scenario, and the rows of each REZ, and writes only the assets in the selected build.
The same asset therefore has the same ID in builds with other `scenarios`, `years`, `generator_grouping`, or `spatial_resolution`, so their results can be compared by ID.
2024 manual buildouts take IDs after the source rows.

## Source acquisition

`download_reports` downloads the selected report PDFs of `edition`.
`download_assets` downloads its inputs workbooks, the generation and storage outlook, and the boundary files.
`download_model` downloads its PLEXOS model package: the model archive and its solar, wind, and timeslice trace archives, plus the hydro trace archive in the 2026 ISP.
None of these functions downloads the historical reference-year demand, solar, and wind traces; `build_datasets` downloads the traces each build requires.
`ParseISP.ISPdatabuilder.extract_downloads` extracts the downloaded archives.

Download selected ISP report PDFs:

```julia
using ParseISP

ParseISP.download_reports(ISP24();
    outdir = joinpath(@__DIR__, "..", "data", "ISP24", "pisp-reports"),
    overwrite = false,
)

ParseISP.download_reports(ISP26();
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

source_paths = ParseISP.download_assets(ISP26();
    outdir = isp2026_downloads_dir,
    overwrite = false,
)
model_paths = ParseISP.download_model(ISP26();
    downloadpath = isp2026_downloads_dir,
    overwrite = false,
)

ParseISP.ISPdatabuilder.extract_downloads(
    data_root = isp2026_downloads_dir,
)
```

## Trace Parquet export

`ParseISP.export_trace_csvs` restores one trace Parquet file's original CSVs to disk.
`ParseISP.export_all_trace_csvs` walks a directory tree and exports every trace Parquet file found under it, stopping and naming the first file that fails.

```@docs
ParseISP.export_trace_csvs
ParseISP.export_all_trace_csvs
```

The restored files have the same names and the same number of rows and columns as AEMO's files.
ParseISP stores the values of subregional demand, solar, and wind as `Float32`, so the last digits of a value can differ from AEMO's file.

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
