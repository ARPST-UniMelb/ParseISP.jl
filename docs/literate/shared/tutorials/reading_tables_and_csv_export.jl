#src # NOTE: Purpose: Show how to read built ParseISP static and schedule tables with read_table, summarise 2030 peak demand by subregion, and export any table to CSV.
# # Reading tables and exporting to CSV
#
# Every table that ParseISP builds, whether a static asset table or a schedule, can be loaded into a `DataFrame` with `ParseISP.read_table`.
# This tutorial reads a few of them, works out the 2030 peak demand in each NEM subregion, and saves the results as CSV files.
# Datasets of every edition have the same folders and are read with the same calls, and the examples use the 2026 ISP.
# They need only the 2030 Step Change starter dataset, which both [Quickstart](../../../quickstart.md) and [Tutorials and data setup](../../../editions/isp2026-tutorials.md) show you how to build.
#
# !!! warning "Trace cleanup and disk space"
#     The starter builds in [Quickstart](../../../quickstart.md) and [Tutorials and data setup](../../../editions/isp2026-tutorials.md) set `remove_trace_formats = [:zip, :csv]`, which deletes AEMO's original trace files.
#     `ParseISP` saves compact copies of the traces in Parquet and only uses the Parquet files during builds.
#     Remove the `remove_trace_formats` line to keep the originals too, which takes around 230 GB for the full 2026 ISP.
#     If you keep only Parquet traces, you can restore the CSV traces later with `ParseISP.export_trace_csvs`.
#
# !!! note "Arrow outputs and VS Code"
#     By default, `build_datasets(ISP26())` writes CSV output tables.
#     To further save disk space and speed up builds, you can write compressed Arrow outputs instead by passing `write_csv = false, write_arrow = true`.
#     `ParseISP.read_table` reads `.arrow`, `.parquet`, and `.csv` files with the same call, so the code below works whichever format you chose.
#     To open `.arrow` and `.parquet` files directly in VS Code, install the [DBCode](https://github.com/dbcodeio/public) extension.
#
# ## Setup
#
# See [Environment setup](../../../editions/isp2026-tutorials.md#Environment-setup) for activating packages and setting `working_directory`.

using CSV
using DataFrames
using Dates
using ParseISP

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
dataset_root = joinpath(working_directory, "data", "ISP26", "pisp-datasets")
schedule_dir = joinpath(dataset_root, "ODP", "ref2017", "schedule-2030")
nothing #hide

# ## Read static tables
#
# Give `ParseISP.read_table` a folder and a table name without its file extension.
# It looks for an `.arrow`, `.parquet`, or `.csv` file of that name, in that order, and returns a mutable `DataFrame`.

buses = ParseISP.read_table(dataset_root, "Bus")
demands = ParseISP.read_table(dataset_root, "Demand")
generators = ParseISP.read_table(dataset_root, "Generator")
@assert nrow(buses) == 15 #hide
@assert nrow(demands) == 15 #hide
@assert nrow(generators) > 0 #hide
first(select(generators, :id_gen, :name, :tech, :fuel, :id_bus, :capacity), 5)

# ## Read a schedule and find peak demand
#
# Schedules are stored in `ODP/ref<reftrace>/schedule-<tag>/` below the dataset root.
# The code below keeps the Step Change rows (`scenario == 2`) of `Demand_load_poe10_sched`, then joins them to `Demand` and `Bus` to get the name of each subregion.
# The result is the highest half-hourly demand in 2030 for each of the 15 NEM subregions, with the time it occurs.
#
# This demand does not have rooftop PV subtracted, so its peak can be in the middle of the day, when rooftop PV supplies part of the load.
# In SQ, for example, the peak is at 13:00 on 12 February.
# The schedule also leaves out coordinated EV charging and AEMO's estimate of interconnector losses ([ParseISP demand schedules](../../../editions/isp2026-demand-schedules.md#Which-output-contains-each-component)).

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
@assert nrow(peak_by_bus) == 15 #hide
@assert all(>(0), peak_by_bus.peak_mw) #hide
peak_by_bus

# ## Export tables to CSV
#
# `CSV.write` saves any `DataFrame` as a CSV file, whether it is a full ParseISP table or a summary such as `peak_by_bus`.
# This example writes to a temporary folder, so replace `mktempdir()` with a folder of your own to keep the files.

export_dir = mktempdir()
gen_csv_path = joinpath(export_dir, "Generator.csv")
peak_csv_path = joinpath(export_dir, "peak_demand_2030_step_change.csv")

CSV.write(gen_csv_path, generators)
CSV.write(peak_csv_path, peak_by_bus)
nothing #hide

# To load an exported file back, pass its full `.csv` filename to `ParseISP.read_table`.

generators_from_csv = ParseISP.read_table(export_dir, "Generator.csv")
@assert size(generators_from_csv) == size(generators) #hide
@assert names(generators_from_csv) == names(generators) #hide
size(generators_from_csv)

# ## Next steps
#
# - [2026 ISP: Joining schedules to static tables](../../isp2026/tutorials/joining-schedules-to-static-tables.md) uses the same 2030 starter dataset to add up VRE availability and demand by NEM region.
# - [2026 ISP: Reading inputs workbook tables](../../isp2026/tutorials/reading-workbook-tables.md) loads tables straight from `2026-isp-inputs-and-assumptions-workbook.xlsm`, without a dataset build.
# - [Tutorials and data setup](../../../editions/isp2026-tutorials.md) lists the remaining tutorials, the advanced NEM case studies, and the data each one needs.
