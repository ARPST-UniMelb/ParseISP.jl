#src # NOTE: Purpose: Identify the source selection and meaning of the Aggregated energy storages worksheet.
# # 2024 ISP: Aggregated energy storages
#
# ## What this is
#
# The `Aggregated energy storages` worksheet gives the power and energy of the customer batteries that a retailer or aggregator operates as a virtual power plant (VPP).
# These batteries are part of the batteries in [`Embedded energy storages`](embedded-energy-storages.md), so adding the two worksheets counts them twice.
# The `VPP_CER_<subregion>` rows of `ESS` already contain these batteries, together with the vehicle batteries in [`EV V2G`](ev-v2g.md).
# The energy already includes the loss of capacity as batteries age, 1.6% per year ([`Storage properties!B18`](storage-properties.md)), so reducing it again counts the ageing twice.
# `Aggregated energy storages!B41` calls the MWh values energy generated, but they are the storage capacity of the batteries.
# The `Aggregation trajectories` tables give the sum of the five regions.
# [`Sub-regional demand allocation`](sub-regional-demand-allocation.md) gives each subregion's share of these batteries.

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

# ### Aggregated embedded energy storages (small-scale batteries, MW) — Progressive Change
#
# The table is in `Aggregated energy storages!B10:AF15`, its title is in `B9`, and its notes are in `B2:Q2`, `B3`, `B5`, and `B6`.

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
# The table is in `Aggregated energy storages!B18:AF23`, its title is in `B17`, and its notes are in `B2:Q2`, `B3`, `B5`, and `B6`.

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
# The table is in `Aggregated energy storages!B26:AF31`, its title is in `B25`, and its notes are in `B2:Q2`, `B3`, `B5`, and `B6`.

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
# The table is in `Aggregated energy storages!B34:AF37`, its title is in `B33`, and its notes are in `B2:Q2`, `B3`, `B5`, and `B6`.

aggregated_energy_storages_mw_aggregation_trajectories = parse_table_set(
    "Aggregated energy storages",
    "Aggregated embedded energy storages (small-scale batteries, MW) — Aggregation trajectories (MW)";
    title_range = "B33:B33",
    note_ranges = ["B2:Q2", "B3:B3", "B5:B5", "B6:B6"],
    table_range = "B34:AF37",
)
show_table(aggregated_energy_storages_mw_aggregation_trajectories)

# ### Aggregated embedded energy storages (small-scale batteries, degraded MWh) — Progressive Change
#
# The table is in `Aggregated energy storages!B44:AF49`, its title is in `B43`, and its notes are in `B2:Q2`, `B3`, `B40`, and `B41`.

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
# The table is in `Aggregated energy storages!B52:AF57`, its title is in `B51`, and its notes are in `B2:Q2`, `B3`, `B40`, and `B41`.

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
# The table is in `Aggregated energy storages!B60:AF65`, its title is in `B59`, and its notes are in `B2:Q2`, `B3`, `B40`, and `B41`.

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
# The table is in `Aggregated energy storages!B68:AF71`, its title is in `B67`, and its notes are in `B2:Q2`, `B3`, `B40`, and `B41`.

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
