#src # NOTE: Purpose: Identify the source selection and meaning of the Sub-regional demand allocation worksheet.
# # 2024 ISP: Sub-regional demand allocation
#
# ## What this is
#
# The `Sub-regional demand allocation` worksheet gives the share of each region's rooftop PV, PV non-scheduled generation (PVNSG), electric vehicles, and small-scale batteries that is in each subregion.
# The shares are fractions although the titles say `%`, so 0.16 is 16%.
# The `NSW`, `QLD`, and `SA` rows are the total of the region, and the shares of the subregions below them add up to 1.
# The shares do not apply to the rest of the demand, which AEMO divides between the subregions with other methods ([2023 ISP Methodology, pp. 14–16](../../../../../../../data/ISP24/pisp-reports/2023-isp-methodology.pdf#page=14); `Sub-regional demand allocation!B6`).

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

# ### Rooftop PV (Capacity, % of regional allocation) — Progressive Change
#
# The table is in `Sub-regional demand allocation!B17:AG32`, its title is in `B16`, and its notes are in `B3` and `B13:B14`.

sub_regional_demand_allocation_rooftop_pv_progressive_change = parse_table_set(
    "Sub-regional demand allocation",
    "Rooftop PV (Capacity, % of regional allocation) — Progressive Change";
    title_range = "B16:B16",
    note_ranges = ["B3:B3", "B13:B14"],
    table_range = "B17:AG32",
)
show_table(sub_regional_demand_allocation_rooftop_pv_progressive_change)

# ### Rooftop PV (Capacity, % of regional allocation) — Step Change
#
# The table is in `Sub-regional demand allocation!B35:AG50`, its title is in `B34`, and its notes are in `B3` and `B13:B14`.

sub_regional_demand_allocation_rooftop_pv_step_change = parse_table_set(
    "Sub-regional demand allocation",
    "Rooftop PV (Capacity, % of regional allocation) — Step Change";
    title_range = "B34:B34",
    note_ranges = ["B3:B3", "B13:B14"],
    table_range = "B35:AG50",
)
show_table(sub_regional_demand_allocation_rooftop_pv_step_change)

# ### Rooftop PV (Capacity, % of regional allocation) — Green Energy Exports
#
# The table is in `Sub-regional demand allocation!B53:AG68`, its title is in `B52`, and its notes are in `B3` and `B13:B14`.

sub_regional_demand_allocation_rooftop_pv_green_energy_exports = parse_table_set(
    "Sub-regional demand allocation",
    "Rooftop PV (Capacity, % of regional allocation) — Green Energy Exports";
    title_range = "B52:B52",
    note_ranges = ["B3:B3", "B13:B14"],
    table_range = "B53:AG68",
)
show_table(sub_regional_demand_allocation_rooftop_pv_green_energy_exports)

# ### PVNSG (Capacity, % of regional allocation) — Progressive Change
#
# The table is in `Sub-regional demand allocation!B74:AG89`, its title is in `B73`, and its notes are in `B3` and `B70:B71`.

sub_regional_demand_allocation_pvnsg_progressive_change = parse_table_set(
    "Sub-regional demand allocation",
    "PVNSG (Capacity, % of regional allocation) — Progressive Change";
    title_range = "B73:B73",
    note_ranges = ["B3:B3", "B70:B71"],
    table_range = "B74:AG89",
)
show_table(sub_regional_demand_allocation_pvnsg_progressive_change)

# ### PVNSG (Capacity, % of regional allocation) — Step Change
#
# The table is in `Sub-regional demand allocation!B92:AG107`, its title is in `B91`, and its notes are in `B3` and `B70:B71`.

sub_regional_demand_allocation_pvnsg_step_change = parse_table_set(
    "Sub-regional demand allocation",
    "PVNSG (Capacity, % of regional allocation) — Step Change";
    title_range = "B91:B91",
    note_ranges = ["B3:B3", "B70:B71"],
    table_range = "B92:AG107",
)
show_table(sub_regional_demand_allocation_pvnsg_step_change)

# ### PVNSG (Capacity, % of regional allocation) — Green Energy Exports
#
# The table is in `Sub-regional demand allocation!B110:AG125`, its title is in `B109`, and its notes are in `B3` and `B70:B71`.

sub_regional_demand_allocation_pvnsg_green_energy_exports = parse_table_set(
    "Sub-regional demand allocation",
    "PVNSG (Capacity, % of regional allocation) — Green Energy Exports";
    title_range = "B109:B109",
    note_ranges = ["B3:B3", "B70:B71"],
    table_range = "B110:AG125",
)
show_table(sub_regional_demand_allocation_pvnsg_green_energy_exports)

# ### Aggregated BEV and PHEV (Energy, % of regional allocation) — Progressive Change
#
# The table is in `Sub-regional demand allocation!B131:AG146`, and its title is in `B130`.

sub_regional_demand_allocation_table_08 = parse_table_set(
    "Sub-regional demand allocation",
    "Aggregated BEV and PHEV (Energy, % of regional allocation) — Progressive Change";
    title_range = "B130:B130",
    note_ranges = String[],
    table_range = "B131:AG146",
)
show_table(sub_regional_demand_allocation_table_08)

# ### Aggregated BEV and PHEV (Energy, % of regional allocation) — Step Change
#
# The table is in `Sub-regional demand allocation!B149:AG164`, and its title is in `B148`.

sub_regional_demand_allocation_table_09 = parse_table_set(
    "Sub-regional demand allocation",
    "Aggregated BEV and PHEV (Energy, % of regional allocation) — Step Change";
    title_range = "B148:B148",
    note_ranges = String[],
    table_range = "B149:AG164",
)
show_table(sub_regional_demand_allocation_table_09)

# ### Aggregated BEV and PHEV (Energy, % of regional allocation) — Green Energy Exports
#
# The table is in `Sub-regional demand allocation!B167:AG182`, and its title is in `B166`.

sub_regional_demand_allocation_table_10 = parse_table_set(
    "Sub-regional demand allocation",
    "Aggregated BEV and PHEV (Energy, % of regional allocation) — Green Energy Exports";
    title_range = "B166:B166",
    note_ranges = String[],
    table_range = "B167:AG182",
)
show_table(sub_regional_demand_allocation_table_10)

# ### FCEV (Uptake, % of regional allocation) — Progressive Change
#
# The table is in `Sub-regional demand allocation!B188:AG203`, its title is in `B187`, and its notes are in `B3` and `B184:B185`.

sub_regional_demand_allocation_fcev_progressive_change = parse_table_set(
    "Sub-regional demand allocation",
    "FCEV (Uptake, % of regional allocation) — Progressive Change";
    title_range = "B187:B187",
    note_ranges = ["B3:B3", "B184:B185"],
    table_range = "B188:AG203",
)
show_table(sub_regional_demand_allocation_fcev_progressive_change)

# ### FCEV (Uptake, % of regional allocation) — Step Change
#
# The table is in `Sub-regional demand allocation!B206:AG221`, its title is in `B205`, and its notes are in `B3` and `B184:B185`.

sub_regional_demand_allocation_fcev_step_change = parse_table_set(
    "Sub-regional demand allocation",
    "FCEV (Uptake, % of regional allocation) — Step Change";
    title_range = "B205:B205",
    note_ranges = ["B3:B3", "B184:B185"],
    table_range = "B206:AG221",
)
show_table(sub_regional_demand_allocation_fcev_step_change)

# ### FCEV (Uptake, % of regional allocation) — Green Energy Exports
#
# The table is in `Sub-regional demand allocation!B224:AG239`, its title is in `B223`, and its notes are in `B3` and `B184:B185`.

sub_regional_demand_allocation_fcev_green_energy_exports = parse_table_set(
    "Sub-regional demand allocation",
    "FCEV (Uptake, % of regional allocation) — Green Energy Exports";
    title_range = "B223:B223",
    note_ranges = ["B3:B3", "B184:B185"],
    table_range = "B224:AG239",
)
show_table(sub_regional_demand_allocation_fcev_green_energy_exports)

# ### Embedded energy storages (small-scale batteries, % of regional allocation) — Progressive Change
#
# The table is in `Sub-regional demand allocation!B245:AG260`, its title is in `B244`, and its notes are in `B3`, `B9`, and `B241:B242`.

sub_regional_demand_allocation_embedded_energy_storages_progressive_change =
    parse_table_set(
        "Sub-regional demand allocation",
        "Embedded energy storages (small-scale batteries, % of regional allocation) — Progressive Change";
        title_range = "B244:B244",
        note_ranges = ["B3:B3", "B9:B9", "B241:B242"],
        table_range = "B245:AG260",
    )
show_table(sub_regional_demand_allocation_embedded_energy_storages_progressive_change)

# ### Embedded energy storages (small-scale batteries, % of regional allocation) — Step Change
#
# The table is in `Sub-regional demand allocation!B263:AG278`, its title is in `B262`, and its notes are in `B3`, `B9`, and `B241:B242`.

sub_regional_demand_allocation_embedded_energy_storages_step_change = parse_table_set(
    "Sub-regional demand allocation",
    "Embedded energy storages (small-scale batteries, % of regional allocation) — Step Change";
    title_range = "B262:B262",
    note_ranges = ["B3:B3", "B9:B9", "B241:B242"],
    table_range = "B263:AG278",
)
show_table(sub_regional_demand_allocation_embedded_energy_storages_step_change)

# ### Embedded energy storages (small-scale batteries, % of regional allocation) — Green Energy Exports
#
# The table is in `Sub-regional demand allocation!B281:AG296`, its title is in `B280`, and its notes are in `B3`, `B9`, and `B241:B242`.

sub_regional_demand_allocation_embedded_energy_storages_green_energy_exports =
    parse_table_set(
        "Sub-regional demand allocation",
        "Embedded energy storages (small-scale batteries, % of regional allocation) — Green Energy Exports";
        title_range = "B280:B280",
        note_ranges = ["B3:B3", "B9:B9", "B241:B242"],
        table_range = "B281:AG296",
    )
show_table(sub_regional_demand_allocation_embedded_energy_storages_green_energy_exports)

# ### Aggregated embedded energy storages (small-scale batteries, % of regional allocation) — Progressive Change
#
# The table is in `Sub-regional demand allocation!B302:AG317`, its title is in `B301`, and its notes are in `B3`, `B9`, and `B298:B299`.

sub_regional_demand_allocation_aggregated_energy_storages_progressive_change =
    parse_table_set(
        "Sub-regional demand allocation",
        "Aggregated embedded energy storages (small-scale batteries, % of regional allocation) — Progressive Change";
        title_range = "B301:B301",
        note_ranges = ["B3:B3", "B9:B9", "B298:B299"],
        table_range = "B302:AG317",
    )
show_table(sub_regional_demand_allocation_aggregated_energy_storages_progressive_change)

# ### Aggregated embedded energy storages (small-scale batteries, % of regional allocation) — Step Change
#
# The table is in `Sub-regional demand allocation!B320:AG335`, its title is in `B319`, and its notes are in `B3`, `B9`, and `B298:B299`.

sub_regional_demand_allocation_aggregated_energy_storages_step_change = parse_table_set(
    "Sub-regional demand allocation",
    "Aggregated embedded energy storages (small-scale batteries, % of regional allocation) — Step Change";
    title_range = "B319:B319",
    note_ranges = ["B3:B3", "B9:B9", "B298:B299"],
    table_range = "B320:AG335",
)
show_table(sub_regional_demand_allocation_aggregated_energy_storages_step_change)

# ### Aggregated embedded energy storages (small-scale batteries, % of regional allocation) — Green Energy Exports
#
# The table is in `Sub-regional demand allocation!B338:AG353`, its title is in `B337`, and its notes are in `B3`, `B9`, and `B298:B299`.

sub_regional_demand_allocation_aggregated_energy_storages_green_energy_exports =
    parse_table_set(
        "Sub-regional demand allocation",
        "Aggregated embedded energy storages (small-scale batteries, % of regional allocation) — Green Energy Exports";
        title_range = "B337:B337",
        note_ranges = ["B3:B3", "B9:B9", "B298:B299"],
        table_range = "B338:AG353",
    )
show_table(sub_regional_demand_allocation_aggregated_energy_storages_green_energy_exports)

# ## How ParseISP uses it
#
# ParseISP uses the shares of BEV and PHEV energy to divide each region's EV charging on static profiles between the `DEM_<subregion>_EV` rows of `DER`.
# `DER_pred_sched` gives the resulting MW ([Demand-side participation, EVs, and rooftop PV](../../../../../editions/isp2024.md#Demand-side-participation,-EVs,-and-rooftop-PV)).

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
