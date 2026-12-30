#src # NOTE: Purpose: Identify the source selection and meaning of the Build costs worksheet.
# # 2024 ISP: Build costs
#
# ## What this is
#
# The `Build costs` worksheet gives the capital cost of each new-entrant technology in each financial year, in \$/kW and real June 2023 dollars.
# The costs are overnight costs in low-cost zones (`Build costs!B5`), and the cost in another place also needs its factor from [Locational Cost Factors](locational-cost-factors.md).
# They leave out the cost of the grid connection where [Connection cost](connection-cost.md) gives it (`Build costs!B3`).
# They also leave out the network upgrades of a REZ and the extra cost of building more than its resource limit, which [Build limits](build-limits.md) gives (`Build costs!B7`).
# For thermal, solar, wind, and battery technologies, the tables by technology give three cost projections and list each one twice: once under its GenCost scenario, and once under the ISP scenario that uses it.

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd()) #hide
download_root = joinpath(working_directory, "data", "ISP24", "pisp-downloads") #hide
if !isdefined(Main, :WorkbookDocs) #hide
    Base.include(Main, joinpath(working_directory, "docs", "workbook_helpers.jl")) #hide
end #hide
using Main.WorkbookDocs #hide
workbook_path = #hide
    joinpath(download_root, "2024-isp-inputs-and-assumptions-workbook.xlsx") #hide
isfile(workbook_path) || error("2024 ISP inputs workbook not found: $workbook_path") #hide
ensure_workbook!(workbook_path) #hide

# ## How it is read

# ### GenCost scenario mapping
#
# The table is in `Build costs!I3:L4`, and its title is in `I2:L2`.

build_costs_gencost_mapping = parse_table_set(
    "Build costs",
    "GenCost scenario mapping";
    title_range = "I2:L2",
    note_ranges = String[],
    table_range = "I3:L4",
)
show_table(build_costs_gencost_mapping)

# ### Build costs - Current Policies (\$/kW)
#
# The table is in `Build costs!B15:AI30`, its title is in `B14`, and its notes are in `B2:B5` and `B7:B9`.

build_costs_current_policies = parse_table_set(
    "Build costs",
    "Build costs - Current Policies (\\\$/kW)";
    title_range = "B14:B14",
    note_ranges = ["B2:B5", "B7:B9"],
    table_range = "B15:AI30",
)
show_table(build_costs_current_policies)

# ### Build costs - Global NZE post 2050 (\$/kW)
#
# The table is in `Build costs!B34:AI49`, its title is in `B33`, and its notes are in `B2:B5` and `B7:B9`.

build_costs_global_nze_post_2050 = parse_table_set(
    "Build costs",
    "Build costs - Global NZE post 2050 (\\\$/kW)";
    title_range = "B33:B33",
    note_ranges = ["B2:B5", "B7:B9"],
    table_range = "B34:AI49",
)
show_table(build_costs_global_nze_post_2050)

# ### Build costs - Global NZE by 2050 (\$/kW)
#
# The table is in `Build costs!B53:AI68`, its title is in `B52`, and its notes are in `B2:B5` and `B7:B9`.

build_costs_global_nze_by_2050 = parse_table_set(
    "Build costs",
    "Build costs - Global NZE by 2050 (\\\$/kW)";
    title_range = "B52:B52",
    note_ranges = ["B2:B5", "B7:B9"],
    table_range = "B53:AI68",
)
show_table(build_costs_global_nze_by_2050)

# ### Build costs - Pumped hydro energy storage (\$/kW)
#
# The table is in `Build costs!B72:AI76`, its title is in `B71`, and its notes are in `B2:B5`, `B7:B9`, `B11`, and `B77`.

build_costs_pumped_hydro_energy_storage = parse_table_set(
    "Build costs",
    "Build costs - Pumped hydro energy storage (\\\$/kW)";
    title_range = "B71:B71",
    note_ranges = ["B2:B5", "B7:B9", "B11:B11", "B77:B77"],
    table_range = "B72:AI76",
)
show_table(build_costs_pumped_hydro_energy_storage)

# ### Build cost by technology (\$/kW) — OCGT (small GT)
#
# The table is in `Build costs!B81:AI87`, its title is in `B80`, and its notes are in `B2:B5` and `B7:B9`.

build_costs_by_technology_ocgt_small_gt = parse_table_set(
    "Build costs",
    "Build cost by technology (\\\$/kW) — OCGT (small GT)";
    title_range = "B80:B80",
    note_ranges = ["B2:B5", "B7:B9"],
    table_range = "B81:AI87",
)
show_table(build_costs_by_technology_ocgt_small_gt)

# ### Build cost by technology (\$/kW) — OCGT (large GT)
#
# The table is in `Build costs!B89:AI95`, and its notes are in `B2:B5` and `B7:B9`.

build_costs_by_technology_ocgt_large_gt = parse_table_set(
    "Build costs",
    "Build cost by technology (\\\$/kW) — OCGT (large GT)";
    title_range = nothing,
    note_ranges = ["B2:B5", "B7:B9"],
    table_range = "B89:AI95",
)
show_table(build_costs_by_technology_ocgt_large_gt)

# ### Build cost by technology (\$/kW) — CCGT
#
# The table is in `Build costs!B97:AI103`, and its notes are in `B2:B5` and `B7:B9`.

build_costs_by_technology_ccgt = parse_table_set(
    "Build costs",
    "Build cost by technology (\\\$/kW) — CCGT";
    title_range = nothing,
    note_ranges = ["B2:B5", "B7:B9"],
    table_range = "B97:AI103",
)
show_table(build_costs_by_technology_ccgt)

# ### Build cost by technology (\$/kW) — CCGT with CCS
#
# The table is in `Build costs!B105:AI111`, and its notes are in `B2:B5` and `B7:B9`.

build_costs_by_technology_ccgt_with_ccs = parse_table_set(
    "Build costs",
    "Build cost by technology (\\\$/kW) — CCGT with CCS";
    title_range = nothing,
    note_ranges = ["B2:B5", "B7:B9"],
    table_range = "B105:AI111",
)
show_table(build_costs_by_technology_ccgt_with_ccs)

# ### Build cost by technology (\$/kW) — Hydrogen reciprocating engines
#
# The table is in `Build costs!B113:AI119`, and its notes are in `B2:B5` and `B7:B9`.

build_costs_by_technology_hydrogen_reciprocating_engines = parse_table_set(
    "Build costs",
    "Build cost by technology (\\\$/kW) — Hydrogen reciprocating engines";
    title_range = nothing,
    note_ranges = ["B2:B5", "B7:B9"],
    table_range = "B113:AI119",
)
show_table(build_costs_by_technology_hydrogen_reciprocating_engines)

# ### Build cost by technology (\$/kW) — Biomass
#
# The table is in `Build costs!B121:AI127`, and its notes are in `B2:B5` and `B7:B9`.

build_costs_by_technology_biomass = parse_table_set(
    "Build costs",
    "Build cost by technology (\\\$/kW) — Biomass";
    title_range = nothing,
    note_ranges = ["B2:B5", "B7:B9"],
    table_range = "B121:AI127",
)
show_table(build_costs_by_technology_biomass)

# ### Build cost by technology (\$/kW) — Large scale Solar PV
#
# The table is in `Build costs!B129:AI135`, and its notes are in `B2:B5` and `B7:B9`.

build_costs_by_technology_large_scale_solar_pv = parse_table_set(
    "Build costs",
    "Build cost by technology (\\\$/kW) — Large scale Solar PV";
    title_range = nothing,
    note_ranges = ["B2:B5", "B7:B9"],
    table_range = "B129:AI135",
)
show_table(build_costs_by_technology_large_scale_solar_pv)

# ### Build cost by technology (\$/kW) — Solar Thermal (15hrs Storage)
#
# The table is in `Build costs!B137:AI143`, and its notes are in `B2:B5` and `B7:B9`.

build_costs_by_technology_solar_thermal = parse_table_set(
    "Build costs",
    "Build cost by technology (\\\$/kW) — Solar Thermal (15hrs Storage)";
    title_range = nothing,
    note_ranges = ["B2:B5", "B7:B9"],
    table_range = "B137:AI143",
)
show_table(build_costs_by_technology_solar_thermal)

# ### Build cost by technology (\$/kW) — Battery storage (1hr storage)
#
# The table is in `Build costs!B145:AI151`, and its notes are in `B2:B5`, `B6`, and `B7:B9`.

build_costs_by_technology_battery_storage_1hr_storage = parse_table_set(
    "Build costs",
    "Build cost by technology (\\\$/kW) — Battery storage (1hr storage)";
    title_range = nothing,
    note_ranges = ["B2:B5", "B6:B6", "B7:B9"],
    table_range = "B145:AI151",
)
show_table(build_costs_by_technology_battery_storage_1hr_storage)

# ### Build cost by technology (\$/kW) — Battery storage (2hrs storage)
#
# The table is in `Build costs!B153:AI159`, and its notes are in `B2:B5`, `B6`, and `B7:B9`.

build_costs_by_technology_battery_storage_2hrs_storage = parse_table_set(
    "Build costs",
    "Build cost by technology (\\\$/kW) — Battery storage (2hrs storage)";
    title_range = nothing,
    note_ranges = ["B2:B5", "B6:B6", "B7:B9"],
    table_range = "B153:AI159",
)
show_table(build_costs_by_technology_battery_storage_2hrs_storage)

# ### Build cost by technology (\$/kW) — Battery storage (4hrs storage)
#
# The table is in `Build costs!B161:AI167`, and its notes are in `B2:B5`, `B6`, and `B7:B9`.

build_costs_by_technology_battery_storage_4hrs_storage = parse_table_set(
    "Build costs",
    "Build cost by technology (\\\$/kW) — Battery storage (4hrs storage)";
    title_range = nothing,
    note_ranges = ["B2:B5", "B6:B6", "B7:B9"],
    table_range = "B161:AI167",
)
show_table(build_costs_by_technology_battery_storage_4hrs_storage)

# ### Build cost by technology (\$/kW) — Battery storage (8hrs storage)
#
# The table is in `Build costs!B169:AI175`, and its notes are in `B2:B5`, `B6`, and `B7:B9`.

build_costs_by_technology_battery_storage_8hrs_storage = parse_table_set(
    "Build costs",
    "Build cost by technology (\\\$/kW) — Battery storage (8hrs storage)";
    title_range = nothing,
    note_ranges = ["B2:B5", "B6:B6", "B7:B9"],
    table_range = "B169:AI175",
)
show_table(build_costs_by_technology_battery_storage_8hrs_storage)

# ### Build cost by technology (\$/kW) — Wind
#
# The table is in `Build costs!B177:AI183`, and its notes are in `B2:B5` and `B7:B9`.

build_costs_by_technology_wind = parse_table_set(
    "Build costs",
    "Build cost by technology (\\\$/kW) — Wind";
    title_range = nothing,
    note_ranges = ["B2:B5", "B7:B9"],
    table_range = "B177:AI183",
)
show_table(build_costs_by_technology_wind)

# ### Build cost by technology (\$/kW) — Wind - offshore (fixed)
#
# The table is in `Build costs!B185:AI191`, and its notes are in `B2:B5` and `B7:B9`.

build_costs_by_technology_wind_offshore_fixed = parse_table_set(
    "Build costs",
    "Build cost by technology (\\\$/kW) — Wind - offshore (fixed)";
    title_range = nothing,
    note_ranges = ["B2:B5", "B7:B9"],
    table_range = "B185:AI191",
)
show_table(build_costs_by_technology_wind_offshore_fixed)

# ### Build cost by technology (\$/kW) — Wind - offshore (floating)
#
# The table is in `Build costs!B193:AI199`, and its notes are in `B2:B5` and `B7:B9`.

build_costs_by_technology_wind_offshore_floating = parse_table_set(
    "Build costs",
    "Build cost by technology (\\\$/kW) — Wind - offshore (floating)";
    title_range = nothing,
    note_ranges = ["B2:B5", "B7:B9"],
    table_range = "B193:AI199",
)
show_table(build_costs_by_technology_wind_offshore_floating)

# ### Build cost by technology (\$/kW) — Pumped Hydro (8hrs storage)
#
# The table is in `Build costs!B201:AI205`, and its notes are in `B2:B5`, `B7:B9`, and `B11`.

build_costs_by_technology_pumped_hydro_8hrs_storage = parse_table_set(
    "Build costs",
    "Build cost by technology (\\\$/kW) — Pumped Hydro (8hrs storage)";
    title_range = nothing,
    note_ranges = ["B2:B5", "B7:B9", "B11:B11"],
    table_range = "B201:AI205",
)
show_table(build_costs_by_technology_pumped_hydro_8hrs_storage)

# ### Build cost by technology (\$/kW) — Pumped Hydro (24hrs storage)
#
# The table is in `Build costs!B207:AI211`, and its notes are in `B2:B5`, `B7:B9`, and `B11`.

build_costs_by_technology_pumped_hydro_24hrs_storage = parse_table_set(
    "Build costs",
    "Build cost by technology (\\\$/kW) — Pumped Hydro (24hrs storage)";
    title_range = nothing,
    note_ranges = ["B2:B5", "B7:B9", "B11:B11"],
    table_range = "B207:AI211",
)
show_table(build_costs_by_technology_pumped_hydro_24hrs_storage)

# ### Build cost by technology (\$/kW) — Pumped Hydro (48hrs storage)
#
# The table is in `Build costs!B213:AI217`, and its notes are in `B2:B5`, `B7:B9`, and `B11`.

build_costs_by_technology_pumped_hydro_48hrs_storage = parse_table_set(
    "Build costs",
    "Build cost by technology (\\\$/kW) — Pumped Hydro (48hrs storage)";
    title_range = nothing,
    note_ranges = ["B2:B5", "B7:B9", "B11:B11"],
    table_range = "B213:AI217",
)
show_table(build_costs_by_technology_pumped_hydro_48hrs_storage)

# ### Build cost by technology (\$/kW) — BOTN - Cethana
#
# The table is in `Build costs!B219:AI223`, and its notes are in `B2:B5`, `B7:B9`, and `B77`.

build_costs_by_technology_botn_cethana = parse_table_set(
    "Build costs",
    "Build cost by technology (\\\$/kW) — BOTN - Cethana";
    title_range = nothing,
    note_ranges = ["B2:B5", "B7:B9", "B77:B77"],
    table_range = "B219:AI223",
)
show_table(build_costs_by_technology_botn_cethana)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
