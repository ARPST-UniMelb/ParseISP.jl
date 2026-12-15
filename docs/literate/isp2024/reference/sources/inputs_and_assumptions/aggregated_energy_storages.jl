#src # NOTE: Purpose: Identify the source selection and meaning of the Aggregated energy storages worksheet.
# # 2024 ISP: Aggregated energy storages
#
# ## What this is
#
# `Aggregated energy storages`. The 'aggregated' share of embedded energy storages that is modelled like a Virtual Power Plant (VPP).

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

# ### Distributed Energy Resources: Aggregated embedded energy storage systems
#
# Text source ranges: title `Aggregated energy storages!B2:Q2`; notes `Aggregated energy storages!B3:B3`.

aggregated_energy_storages_text_01_title =
    read_source_range("Aggregated energy storages", "B2:Q2");
aggregated_energy_storages_text_01_notes = [
    read_source_range("Aggregated energy storages", cell_range) for cell_range in ["B3:B3"]
];

# ### Aggregated embedded energy storages (small-scale batteries, MW)
#
# Text source ranges: title `Aggregated energy storages!B5:B5`; notes `Aggregated energy storages!B6:B6`.

aggregated_energy_storages_text_02_title =
    read_source_range("Aggregated energy storages", "B5:B5");
aggregated_energy_storages_text_02_notes = [
    read_source_range("Aggregated energy storages", cell_range) for cell_range in ["B6:B6"]
];

# ### Aggregated embedded energy storages (small-scale batteries, MW) — Progressive Change
#
# Table set ranges: title `Aggregated energy storages!B9:B9`; notes `Aggregated energy storages!B2:Q2`, `Aggregated energy storages!B3:B3`, `Aggregated energy storages!B5:B5`, `Aggregated energy storages!B6:B6`; table `Aggregated energy storages!B10:AF15`.

aggregated_energy_storages_mw_progressive_change = parse_table_set(
    "Aggregated energy storages",
    "Aggregated embedded energy storages (small-scale batteries, MW) — Progressive Change";
    title_range = "B9:B9",
    note_ranges = ["B2:Q2", "B3:B3", "B5:B5", "B6:B6"],
    table_range = "B10:AF15",
)
show_table(aggregated_energy_storages_mw_progressive_change)

# ### Aggregated embedded energy storages (small-scale batteries, MW) — Step Change
#
# Table set ranges: title `Aggregated energy storages!B17:B17`; notes `Aggregated energy storages!B2:Q2`, `Aggregated energy storages!B3:B3`, `Aggregated energy storages!B5:B5`, `Aggregated energy storages!B6:B6`; table `Aggregated energy storages!B18:AF23`.

aggregated_energy_storages_mw_step_change = parse_table_set(
    "Aggregated energy storages",
    "Aggregated embedded energy storages (small-scale batteries, MW) — Step Change";
    title_range = "B17:B17",
    note_ranges = ["B2:Q2", "B3:B3", "B5:B5", "B6:B6"],
    table_range = "B18:AF23",
)
show_table(aggregated_energy_storages_mw_step_change)

# ### Aggregated embedded energy storages (small-scale batteries, MW) — Green Energy Exports
#
# Table set ranges: title `Aggregated energy storages!B25:B25`; notes `Aggregated energy storages!B2:Q2`, `Aggregated energy storages!B3:B3`, `Aggregated energy storages!B5:B5`, `Aggregated energy storages!B6:B6`; table `Aggregated energy storages!B26:AF31`.

aggregated_energy_storages_mw_green_energy_exports = parse_table_set(
    "Aggregated energy storages",
    "Aggregated embedded energy storages (small-scale batteries, MW) — Green Energy Exports";
    title_range = "B25:B25",
    note_ranges = ["B2:Q2", "B3:B3", "B5:B5", "B6:B6"],
    table_range = "B26:AF31",
)
show_table(aggregated_energy_storages_mw_green_energy_exports)

# ### Aggregated embedded energy storages (small-scale batteries, MW) — Aggregation trajectories (MW)
#
# Table set ranges: title `Aggregated energy storages!B33:B33`; notes `Aggregated energy storages!B2:Q2`, `Aggregated energy storages!B3:B3`, `Aggregated energy storages!B5:B5`, `Aggregated energy storages!B6:B6`; table `Aggregated energy storages!B34:AF37`.

aggregated_energy_storages_mw_aggregation_trajectories = parse_table_set(
    "Aggregated energy storages",
    "Aggregated embedded energy storages (small-scale batteries, MW) — Aggregation trajectories (MW)";
    title_range = "B33:B33",
    note_ranges = ["B2:Q2", "B3:B3", "B5:B5", "B6:B6"],
    table_range = "B34:AF37",
)
show_table(aggregated_energy_storages_mw_aggregation_trajectories)

# ### Aggregated embedded energy storages (small-scale batteries, degraded MWh)
#
# Text source ranges: title `Aggregated energy storages!B40:B40`; notes `Aggregated energy storages!B41:B41`.

aggregated_energy_storages_text_03_title =
    read_source_range("Aggregated energy storages", "B40:B40");
aggregated_energy_storages_text_03_notes = [
    read_source_range("Aggregated energy storages", cell_range) for
    cell_range in ["B41:B41"]
];

# ### Aggregated embedded energy storages (small-scale batteries, degraded MWh) — Progressive Change
#
# Table set ranges: title `Aggregated energy storages!B43:B43`; notes `Aggregated energy storages!B2:Q2`, `Aggregated energy storages!B3:B3`, `Aggregated energy storages!B40:B40`, `Aggregated energy storages!B41:B41`; table `Aggregated energy storages!B44:AF49`.

aggregated_energy_storages_degraded_mwh_progressive_change = parse_table_set(
    "Aggregated energy storages",
    "Aggregated embedded energy storages (small-scale batteries, degraded MWh) — Progressive Change";
    title_range = "B43:B43",
    note_ranges = ["B2:Q2", "B3:B3", "B40:B40", "B41:B41"],
    table_range = "B44:AF49",
)
show_table(aggregated_energy_storages_degraded_mwh_progressive_change)

# ### Aggregated embedded energy storages (small-scale batteries, degraded MWh) — Step Change
#
# Table set ranges: title `Aggregated energy storages!B51:B51`; notes `Aggregated energy storages!B2:Q2`, `Aggregated energy storages!B3:B3`, `Aggregated energy storages!B40:B40`, `Aggregated energy storages!B41:B41`; table `Aggregated energy storages!B52:AF57`.

aggregated_energy_storages_degraded_mwh_step_change = parse_table_set(
    "Aggregated energy storages",
    "Aggregated embedded energy storages (small-scale batteries, degraded MWh) — Step Change";
    title_range = "B51:B51",
    note_ranges = ["B2:Q2", "B3:B3", "B40:B40", "B41:B41"],
    table_range = "B52:AF57",
)
show_table(aggregated_energy_storages_degraded_mwh_step_change)

# ### Aggregated embedded energy storages (small-scale batteries, degraded MWh) — Green Energy Exports
#
# Table set ranges: title `Aggregated energy storages!B59:B59`; notes `Aggregated energy storages!B2:Q2`, `Aggregated energy storages!B3:B3`, `Aggregated energy storages!B40:B40`, `Aggregated energy storages!B41:B41`; table `Aggregated energy storages!B60:AF65`.

aggregated_energy_storages_degraded_mwh_green_energy_exports = parse_table_set(
    "Aggregated energy storages",
    "Aggregated embedded energy storages (small-scale batteries, degraded MWh) — Green Energy Exports";
    title_range = "B59:B59",
    note_ranges = ["B2:Q2", "B3:B3", "B40:B40", "B41:B41"],
    table_range = "B60:AF65",
)
show_table(aggregated_energy_storages_degraded_mwh_green_energy_exports)

# ### Aggregated embedded energy storages (small-scale batteries, degraded MWh) — Aggregation trajectories (MWh)
#
# Table set ranges: title `Aggregated energy storages!B67:B67`; notes `Aggregated energy storages!B2:Q2`, `Aggregated energy storages!B3:B3`, `Aggregated energy storages!B40:B40`, `Aggregated energy storages!B41:B41`; table `Aggregated energy storages!B68:AF71`.

aggregated_energy_storages_degraded_mwh_aggregation_trajectories = parse_table_set(
    "Aggregated energy storages",
    "Aggregated embedded energy storages (small-scale batteries, degraded MWh) — Aggregation trajectories (MWh)";
    title_range = "B67:B67",
    note_ranges = ["B2:Q2", "B3:B3", "B40:B40", "B41:B41"],
    table_range = "B68:AF71",
)
show_table(aggregated_energy_storages_degraded_mwh_aggregation_trajectories)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
