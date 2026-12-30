```@meta
EditURL = "../../../../literate/shared/tutorials/reading_tables_and_csv_export.jl"
```

# Reading tables and exporting to CSV

Every table that ParseISP builds, whether a static asset table or a schedule, can be loaded into a `DataFrame` with `ParseISP.read_table`.
This tutorial reads a few of them, works out the 2030 peak demand in each NEM subregion, and saves the results as CSV files.
Datasets of every edition have the same folders and are read with the same calls, and the examples use the 2026 ISP.
They need only the 2030 Step Change starter dataset, which both [Quickstart](../../../quickstart.md) and [Tutorials and data setup](../../../editions/isp2026-tutorials.md) show you how to build.

!!! warning "Trace cleanup and disk space"
    The starter builds in [Quickstart](../../../quickstart.md) and [Tutorials and data setup](../../../editions/isp2026-tutorials.md) set `remove_trace_formats = [:zip, :csv]`, which deletes AEMO's original trace files.
    `ParseISP` saves compact copies of the traces in Parquet and only uses the Parquet files during builds.
    Remove the `remove_trace_formats` line to keep the originals too, which takes around 230 GB for the full 2026 ISP.
    If you keep only Parquet traces, you can restore the CSV traces later with `ParseISP.export_trace_csvs`.

!!! note "Arrow outputs and VS Code"
    By default, `build_datasets(ISP26())` writes CSV output tables.
    To further save disk space and speed up builds, you can write compressed Arrow outputs instead by passing `write_csv = false, write_arrow = true`.
    `ParseISP.read_table` reads `.arrow`, `.parquet`, and `.csv` files with the same call, so the code below works whichever format you chose.
    To open `.arrow` and `.parquet` files directly in VS Code, install the [DBCode](https://github.com/dbcodeio/public) extension.

## Setup

See [Environment setup](../../../editions/isp2026-tutorials.md#Environment-setup) for activating packages and setting `working_directory`.

````julia
using CSV
using DataFrames
using Dates
using ParseISP

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
dataset_root = joinpath(working_directory, "data", "ISP26", "pisp-datasets")
schedule_dir = joinpath(dataset_root, "ODP", "ref2017", "schedule-2030")
````

## Read static tables

Give `ParseISP.read_table` a folder and a table name without its file extension.
It looks for an `.arrow`, `.parquet`, or `.csv` file of that name, in that order, and returns a mutable `DataFrame`.

````julia
buses = ParseISP.read_table(dataset_root, "Bus")
demands = ParseISP.read_table(dataset_root, "Demand")
generators = ParseISP.read_table(dataset_root, "Generator")
first(select(generators, :id_gen, :name, :tech, :fuel, :id_bus, :capacity), 5)
````

| id_gen | name | tech | fuel | id_bus | capacity |
|--:|:--|:--|:--|--:|--:|
| 1 | Tully Sugar Mill Biomass | Biomass | Biomass | 1 | 32.0 |
| 2 | Mugga Lane Renewable Hybrid | Biomass | Biomass | 8 | 36.0 |
| 3 | Yarwun Cogen | CCGT | Gas | 3 | 180.0 |
| 4 | Swanbank E GT | CCGT | Gas | 4 | 385.0 |
| 5 | Tallawarra | CCGT | Gas | 7 | 420.0 |


## Read a schedule and find peak demand

Schedules are stored in `ODP/ref<reftrace>/schedule-<tag>/` below the dataset root.
The code below keeps the Step Change rows (`scenario == 2`) of `Demand_load_poe10_sched`, then joins them to `Demand` and `Bus` to get the name of each subregion.
The result is the highest half-hourly demand in 2030 for each of the 15 NEM subregions, with the time it occurs.

This demand does not have rooftop PV subtracted, so its peak can be in the middle of the day, when rooftop PV supplies part of the load.
In SQ, for example, the peak is at 13:00 on 12 February.
The schedule also leaves out coordinated EV charging and AEMO's estimate of interconnector losses ([ParseISP demand schedules](../../../editions/isp2026-demand-schedules.md#Which-output-contains-each-component)).

````julia
demand_sched = ParseISP.read_table(schedule_dir, "Demand_load_poe10_sched")
step_change = filter(:scenario => ==(2), demand_sched)
step_change = innerjoin(step_change, select(demands, :id_dem, :id_bus); on = :id_dem)
step_change =
    innerjoin(step_change, select(buses, :id_bus, :name => :subregion); on = :id_bus)

peak_by_bus = combine(
    groupby(step_change, [:id_bus, :subregion]),
    :value => maximum => :peak_mw,
    [:value, :date] => ((v, d) -> d[argmax(v)]) => :peak_date,
)
peak_by_bus.peak_mw = round.(peak_by_bus.peak_mw; digits = 1)
sort!(peak_by_bus, :peak_mw; rev = true)
peak_by_bus
````

| id_bus | subregion | peak_mw | peak_date |
|--:|:--|--:|:--|
| 7 | SNW | 12539.1 | 2030-01-11T15:30:00 |
| 9 | MEL | 8764.0 | 2030-12-28T17:00:00 |
| 4 | SQ | 8305.0 | 2030-02-12T13:00:00 |
| 13 | CSA | 3396.3 | 2030-01-07T12:30:00 |
| 11 | WNV | 2543.3 | 2030-02-05T16:30:00 |
| 12 | TAS | 1981.2 | 2030-07-25T08:30:00 |
| 1 | NQ | 1878.8 | 2030-01-21T10:30:00 |
| 8 | SNSW | 1862.0 | 2030-07-04T10:30:00 |
| 3 | GG | 1759.0 | 2030-07-03T07:00:00 |
| 6 | CNSW | 1468.1 | 2030-01-11T15:30:00 |
| 5 | NNSW | 1222.6 | 2030-02-10T13:00:00 |
| 2 | CQ | 1183.8 | 2030-02-11T16:30:00 |
| 15 | NSA | 870.2 | 2030-01-17T18:30:00 |
| 14 | SESA | 765.9 | 2030-01-06T19:00:00 |
| 10 | SEV | 706.9 | 2030-06-10T19:00:00 |


## Export tables to CSV

`CSV.write` saves any `DataFrame` as a CSV file, whether it is a full ParseISP table or a summary such as `peak_by_bus`.
This example writes to a temporary folder, so replace `mktempdir()` with a folder of your own to keep the files.

````julia
export_dir = mktempdir()
gen_csv_path = joinpath(export_dir, "Generator.csv")
peak_csv_path = joinpath(export_dir, "peak_demand_2030_step_change.csv")

CSV.write(gen_csv_path, generators)
CSV.write(peak_csv_path, peak_by_bus)
````

To load an exported file back, pass its full `.csv` filename to `ParseISP.read_table`.

````julia
generators_from_csv = ParseISP.read_table(export_dir, "Generator.csv")
size(generators_from_csv)
````

````
(334, 51)
````

## Next steps

- [2026 ISP: Joining schedules to static tables](../../isp2026/tutorials/joining-schedules-to-static-tables.md) uses the same 2030 starter dataset to add up VRE availability and demand by NEM region.
- [2026 ISP: Reading inputs workbook tables](../../isp2026/tutorials/reading-workbook-tables.md) loads tables straight from `2026-isp-inputs-and-assumptions-workbook.xlsm`, without a dataset build.
- [Tutorials and data setup](../../../editions/isp2026-tutorials.md) lists the remaining tutorials, the advanced NEM case studies, and the data each one needs.
