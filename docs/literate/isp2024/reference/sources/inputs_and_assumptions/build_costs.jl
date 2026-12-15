#src # NOTE: Purpose: Identify the source selection and meaning of the Build costs worksheet.
# # 2024 ISP: Build costs
#
# ## What this is
#
# `Build costs`. [Capital Cost projections](../../../analyses/iasr-build-cost-trajectories.md) for new entrant generators.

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

# ### Capital-cost description
#
# Text source ranges: title `Build costs!B2:H2`; notes `Build costs!B3:H11`.

build_costs_description_title = read_source_range("Build costs", "B2:H2");
build_costs_description_notes =
    [read_source_range("Build costs", cell_range) for cell_range in ["B3:H11"]];

# ### GenCost scenario mapping
#
# Table set ranges: title `Build costs!I2:L2`; notes none; table `Build costs!I3:L4`.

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
# Table set ranges: title `Build costs!B14:B14`; notes `Build costs!B2:B5`, `Build costs!B7:B9`; table `Build costs!A15:AI30`.

build_costs_current_policies = parse_table_set(
    "Build costs",
    "Build costs - Current Policies (\\\$/kW)";
    title_range = "B14:B14",
    note_ranges = ["B2:B5", "B7:B9"],
    table_range = "A15:AI30",
)
show_table(build_costs_current_policies)

# ### Build costs - Global NZE post 2050 (\$/kW)
#
# Table set ranges: title `Build costs!B33:B33`; notes `Build costs!B2:B5`, `Build costs!B7:B9`; table `Build costs!A34:AI49`.

build_costs_global_nze_post_2050 = parse_table_set(
    "Build costs",
    "Build costs - Global NZE post 2050 (\\\$/kW)";
    title_range = "B33:B33",
    note_ranges = ["B2:B5", "B7:B9"],
    table_range = "A34:AI49",
)
show_table(build_costs_global_nze_post_2050)

# ### Build costs - Global NZE by 2050 (\$/kW)
#
# Table set ranges: title `Build costs!B52:B52`; notes `Build costs!B2:B5`, `Build costs!B7:B9`; table `Build costs!A53:AI68`.

build_costs_global_nze_by_2050 = parse_table_set(
    "Build costs",
    "Build costs - Global NZE by 2050 (\\\$/kW)";
    title_range = "B52:B52",
    note_ranges = ["B2:B5", "B7:B9"],
    table_range = "A53:AI68",
)
show_table(build_costs_global_nze_by_2050)

# ### Build costs - Pumped hydro energy storage (\$/kW)
#
# Table set ranges: title `Build costs!B71:B71`; notes `Build costs!B2:B5`, `Build costs!B7:B9`, `Build costs!B11:B11`, `Build costs!B77:B77`; table `Build costs!A72:AI76`.

build_costs_pumped_hydro_energy_storage = parse_table_set(
    "Build costs",
    "Build costs - Pumped hydro energy storage (\\\$/kW)";
    title_range = "B71:B71",
    note_ranges = ["B2:B5", "B7:B9", "B11:B11", "B77:B77"],
    table_range = "A72:AI76",
)
show_table(build_costs_pumped_hydro_energy_storage)

# ### Layout artifact
#
# Source block: role `helper`; range `Build costs!A71:A71`.

build_costs_layout_artifact = read_source_range("Build costs", "A71:A71");

# ### Build cost by technology (\$/kW) — OCGT (small GT)
#
# Table set ranges: title `Build costs!B80:B80`; notes `Build costs!B2:B5`, `Build costs!B7:B9`; table `Build costs!A81:AI87`.

build_costs_by_technology_ocgt_small_gt = parse_table_set(
    "Build costs",
    "Build cost by technology (\\\$/kW) — OCGT (small GT)";
    title_range = "B80:B80",
    note_ranges = ["B2:B5", "B7:B9"],
    table_range = "A81:AI87",
)
show_table(build_costs_by_technology_ocgt_small_gt)

# ### Build cost by technology (\$/kW) — OCGT (large GT)
#
# Table set ranges: title none; notes `Build costs!B2:B5`, `Build costs!B7:B9`; table `Build costs!A89:AI95`.

build_costs_by_technology_ocgt_large_gt = parse_table_set(
    "Build costs",
    "Build cost by technology (\\\$/kW) — OCGT (large GT)";
    title_range = nothing,
    note_ranges = ["B2:B5", "B7:B9"],
    table_range = "A89:AI95",
)
show_table(build_costs_by_technology_ocgt_large_gt)

# ### Build cost by technology (\$/kW) — CCGT
#
# Table set ranges: title none; notes `Build costs!B2:B5`, `Build costs!B7:B9`; table `Build costs!A97:AI103`.

build_costs_by_technology_ccgt = parse_table_set(
    "Build costs",
    "Build cost by technology (\\\$/kW) — CCGT";
    title_range = nothing,
    note_ranges = ["B2:B5", "B7:B9"],
    table_range = "A97:AI103",
)
show_table(build_costs_by_technology_ccgt)

# ### Build cost by technology (\$/kW) — CCGT with CCS
#
# Table set ranges: title none; notes `Build costs!B2:B5`, `Build costs!B7:B9`; table `Build costs!A105:AI111`.

build_costs_by_technology_ccgt_with_ccs = parse_table_set(
    "Build costs",
    "Build cost by technology (\\\$/kW) — CCGT with CCS";
    title_range = nothing,
    note_ranges = ["B2:B5", "B7:B9"],
    table_range = "A105:AI111",
)
show_table(build_costs_by_technology_ccgt_with_ccs)

# ### Build cost by technology (\$/kW) — Hydrogen reciprocating engines
#
# Table set ranges: title none; notes `Build costs!B2:B5`, `Build costs!B7:B9`; table `Build costs!A113:AI119`.

build_costs_by_technology_hydrogen_reciprocating_engines = parse_table_set(
    "Build costs",
    "Build cost by technology (\\\$/kW) — Hydrogen reciprocating engines";
    title_range = nothing,
    note_ranges = ["B2:B5", "B7:B9"],
    table_range = "A113:AI119",
)
show_table(build_costs_by_technology_hydrogen_reciprocating_engines)

# ### Build cost by technology (\$/kW) — Biomass
#
# Table set ranges: title none; notes `Build costs!B2:B5`, `Build costs!B7:B9`; table `Build costs!A121:AI127`.

build_costs_by_technology_biomass = parse_table_set(
    "Build costs",
    "Build cost by technology (\\\$/kW) — Biomass";
    title_range = nothing,
    note_ranges = ["B2:B5", "B7:B9"],
    table_range = "A121:AI127",
)
show_table(build_costs_by_technology_biomass)

# ### Build cost by technology (\$/kW) — Large scale Solar PV
#
# Table set ranges: title none; notes `Build costs!B2:B5`, `Build costs!B7:B9`; table `Build costs!A129:AI135`.

build_costs_by_technology_large_scale_solar_pv = parse_table_set(
    "Build costs",
    "Build cost by technology (\\\$/kW) — Large scale Solar PV";
    title_range = nothing,
    note_ranges = ["B2:B5", "B7:B9"],
    table_range = "A129:AI135",
)
show_table(build_costs_by_technology_large_scale_solar_pv)

# ### Build cost by technology (\$/kW) — Solar Thermal (15hrs Storage)
#
# Table set ranges: title none; notes `Build costs!B2:B5`, `Build costs!B7:B9`; table `Build costs!A137:AI143`.

build_costs_by_technology_solar_thermal = parse_table_set(
    "Build costs",
    "Build cost by technology (\\\$/kW) — Solar Thermal (15hrs Storage)";
    title_range = nothing,
    note_ranges = ["B2:B5", "B7:B9"],
    table_range = "A137:AI143",
)
show_table(build_costs_by_technology_solar_thermal)

# ### Build cost by technology (\$/kW) — Battery storage (1hr storage)
#
# Table set ranges: title none; notes `Build costs!B2:B5`, `Build costs!B6:B6`, `Build costs!B7:B9`; table `Build costs!A145:AI151`.

build_costs_by_technology_battery_storage_1hr_storage = parse_table_set(
    "Build costs",
    "Build cost by technology (\\\$/kW) — Battery storage (1hr storage)";
    title_range = nothing,
    note_ranges = ["B2:B5", "B6:B6", "B7:B9"],
    table_range = "A145:AI151",
)
show_table(build_costs_by_technology_battery_storage_1hr_storage)

# ### Build cost by technology (\$/kW) — Battery storage (2hrs storage)
#
# Table set ranges: title none; notes `Build costs!B2:B5`, `Build costs!B6:B6`, `Build costs!B7:B9`; table `Build costs!A153:AI159`.

build_costs_by_technology_battery_storage_2hrs_storage = parse_table_set(
    "Build costs",
    "Build cost by technology (\\\$/kW) — Battery storage (2hrs storage)";
    title_range = nothing,
    note_ranges = ["B2:B5", "B6:B6", "B7:B9"],
    table_range = "A153:AI159",
)
show_table(build_costs_by_technology_battery_storage_2hrs_storage)

# ### Build cost by technology (\$/kW) — Battery storage (4hrs storage)
#
# Table set ranges: title none; notes `Build costs!B2:B5`, `Build costs!B6:B6`, `Build costs!B7:B9`; table `Build costs!A161:AI167`.

build_costs_by_technology_battery_storage_4hrs_storage = parse_table_set(
    "Build costs",
    "Build cost by technology (\\\$/kW) — Battery storage (4hrs storage)";
    title_range = nothing,
    note_ranges = ["B2:B5", "B6:B6", "B7:B9"],
    table_range = "A161:AI167",
)
show_table(build_costs_by_technology_battery_storage_4hrs_storage)

# ### Build cost by technology (\$/kW) — Battery storage (8hrs storage)
#
# Table set ranges: title none; notes `Build costs!B2:B5`, `Build costs!B6:B6`, `Build costs!B7:B9`; table `Build costs!A169:AI175`.

build_costs_by_technology_battery_storage_8hrs_storage = parse_table_set(
    "Build costs",
    "Build cost by technology (\\\$/kW) — Battery storage (8hrs storage)";
    title_range = nothing,
    note_ranges = ["B2:B5", "B6:B6", "B7:B9"],
    table_range = "A169:AI175",
)
show_table(build_costs_by_technology_battery_storage_8hrs_storage)

# ### Build cost by technology (\$/kW) — Wind
#
# Table set ranges: title none; notes `Build costs!B2:B5`, `Build costs!B7:B9`; table `Build costs!A177:AI183`.

build_costs_by_technology_wind = parse_table_set(
    "Build costs",
    "Build cost by technology (\\\$/kW) — Wind";
    title_range = nothing,
    note_ranges = ["B2:B5", "B7:B9"],
    table_range = "A177:AI183",
)
show_table(build_costs_by_technology_wind)

# ### Build cost by technology (\$/kW) — Wind - offshore (fixed)
#
# Table set ranges: title none; notes `Build costs!B2:B5`, `Build costs!B7:B9`; table `Build costs!A185:AI191`.

build_costs_by_technology_wind_offshore_fixed = parse_table_set(
    "Build costs",
    "Build cost by technology (\\\$/kW) — Wind - offshore (fixed)";
    title_range = nothing,
    note_ranges = ["B2:B5", "B7:B9"],
    table_range = "A185:AI191",
)
show_table(build_costs_by_technology_wind_offshore_fixed)

# ### Build cost by technology (\$/kW) — Wind - offshore (floating)
#
# Table set ranges: title none; notes `Build costs!B2:B5`, `Build costs!B7:B9`; table `Build costs!A193:AI199`.

build_costs_by_technology_wind_offshore_floating = parse_table_set(
    "Build costs",
    "Build cost by technology (\\\$/kW) — Wind - offshore (floating)";
    title_range = nothing,
    note_ranges = ["B2:B5", "B7:B9"],
    table_range = "A193:AI199",
)
show_table(build_costs_by_technology_wind_offshore_floating)

# ### Build cost by technology (\$/kW) — Pumped Hydro (8hrs storage)
#
# Table set ranges: title none; notes `Build costs!B2:B5`, `Build costs!B7:B9`, `Build costs!B11:B11`; table `Build costs!A201:AI205`.

build_costs_by_technology_pumped_hydro_8hrs_storage = parse_table_set(
    "Build costs",
    "Build cost by technology (\\\$/kW) — Pumped Hydro (8hrs storage)";
    title_range = nothing,
    note_ranges = ["B2:B5", "B7:B9", "B11:B11"],
    table_range = "A201:AI205",
)
show_table(build_costs_by_technology_pumped_hydro_8hrs_storage)

# ### Build cost by technology (\$/kW) — Pumped Hydro (24hrs storage)
#
# Table set ranges: title none; notes `Build costs!B2:B5`, `Build costs!B7:B9`, `Build costs!B11:B11`; table `Build costs!A207:AI211`.

build_costs_by_technology_pumped_hydro_24hrs_storage = parse_table_set(
    "Build costs",
    "Build cost by technology (\\\$/kW) — Pumped Hydro (24hrs storage)";
    title_range = nothing,
    note_ranges = ["B2:B5", "B7:B9", "B11:B11"],
    table_range = "A207:AI211",
)
show_table(build_costs_by_technology_pumped_hydro_24hrs_storage)

# ### Build cost by technology (\$/kW) — Pumped Hydro (48hrs storage)
#
# Table set ranges: title none; notes `Build costs!B2:B5`, `Build costs!B7:B9`, `Build costs!B11:B11`; table `Build costs!A213:AI217`.

build_costs_by_technology_pumped_hydro_48hrs_storage = parse_table_set(
    "Build costs",
    "Build cost by technology (\\\$/kW) — Pumped Hydro (48hrs storage)";
    title_range = nothing,
    note_ranges = ["B2:B5", "B7:B9", "B11:B11"],
    table_range = "A213:AI217",
)
show_table(build_costs_by_technology_pumped_hydro_48hrs_storage)

# ### Build cost by technology (\$/kW) — BOTN - Cethana
#
# Table set ranges: title none; notes `Build costs!B2:B5`, `Build costs!B7:B9`, `Build costs!B77:B77`; table `Build costs!A219:AI223`.

build_costs_by_technology_botn_cethana = parse_table_set(
    "Build costs",
    "Build cost by technology (\\\$/kW) — BOTN - Cethana";
    title_range = nothing,
    note_ranges = ["B2:B5", "B7:B9", "B77:B77"],
    table_range = "A219:AI223",
)
show_table(build_costs_by_technology_botn_cethana)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
