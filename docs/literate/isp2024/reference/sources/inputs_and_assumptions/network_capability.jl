#src # NOTE: Purpose: Identify the source selection and meaning of the Network Capability worksheet.
# # 2024 ISP: Network Capability
#
# ## What this is
#
# The `Network Capability` worksheet gives how much power each [flow path](network-representation.md#Sub-regional-flow-path-representation) between two subregions can transfer in each direction.
# It also gives the committed and anticipated projects that change these limits.
# The limits are for AEMO's capacity outlook model, at reference temperatures in the region that receives the power (`Network Capability!B23:B24`).
# [Seasonal ratings and timeslices](../../../../../editions/seasonal-ratings-and-timeslices.md) explains which limit applies on each date.
# AEMO's time-sequential model uses constraint equations, in which the limits vary with generation, load, and weather (`Flow Path Augmentation options!B6`).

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

# ### Flow Path Transfer Capability (MW)
#
# The table is in `Network Capability!B6:J21`, its title is in `B2`, and its notes are in `B3:B4` and `B22:B34`.

network_capability_table_01 = parse_table_set(
    "Network Capability",
    "Flow Path Transfer Capability (MW)";
    title_range = "B2:B2",
    note_ranges = ["B3:B4", "B22:B34"],
    table_range = "B6:J21",
    header_rows = 2,
)
show_table(network_capability_table_01)

# Three flow-path names, `CQ – GG (Note 4)` and the `CNSW – SNW` Northern and Southern limits, contain an invisible soft hyphen (U+00AD) before the dash, so they do not equal the same names typed without it.
# Several capability cells are text rather than numbers, with the condition or note reference after the value, for example `685 (with QNI Minor)` and `4,490 (Note 6)(Note 7)`.
# The condition on Snowy 2.0 beside the forward limits of `SNSW – CNSW` and the reverse limits of `VIC – SNSW` applies only until HumeLink is in service (`Network Capability!B33`).
# AEMO says that the two limits from CNSW to SNW should not be used outside its capacity outlook model (`Network Capability!B28`).
# The 650 MW of `VIC – SESA` (Heywood) is its design limit, and it operated at 600 MW towards South Australia and 550 MW towards Victoria when AEMO published the workbook (`Network Capability!B31`).

# ### Interconnector Transfer Capability (MW)
#
# The table is in `Network Capability!B39:J46`, its title is in `B36`, and its notes are in `B37:J37` and `B47:J53`.
#
# AEMO includes this table for convenience and does not use it in the ISP (`Network Capability!B37`).

network_capability_interconnector_transfer_capability = parse_table_set(
    "Network Capability",
    "Interconnector Transfer Capability (MW)";
    title_range = "B36:B36",
    note_ranges = ["B37:J37", "B47:J53"],
    table_range = "B39:J46",
    header_rows = 2,
)
show_table(network_capability_interconnector_transfer_capability)

# ### Notional transfer capability uplift between the sub-regions for committed and anticipated projects
#
# The table is in `Network Capability!B57:H65`, its title is in `B55`, and its notes are in `B66:B72`.
#
# Each value adds to the limit of its flow path once the project is in service.
# The 910 MW from CNSW to SNW already includes the 250 MW of `Minor network augmentation`, so adding both counts 250 MW twice.
# The row `SNSW-CSA and VIC-SESA combined` is for the total flow of the two flow paths ([Network](../../../../../editions/isp2024.md#Network)).

network_capability_notional_transfer_capability_uplift = parse_table_set(
    "Network Capability",
    "Notional transfer capability uplift between the sub-regions for committed and anticipated projects";
    title_range = "B55:B55",
    note_ranges = ["B66:B72"],
    table_range = "B57:H65",
    header_rows = 2,
)
show_table(network_capability_notional_transfer_capability_uplift)

# ### Common reference temperature and summer typical temperature
#
# The table is in `Network Capability!B77:E82`, its title is in `B74`, and its notes are in `B75` and `B83`.
#
# Tasmania's demand peaks in cold weather, so its peak-demand temperature is 7.7 °C, and it has no typical summer temperature (`Network Capability!B83`).

network_capability_common_reference_temperature_and_summer_typical_temperature =
    parse_table_set(
        "Network Capability",
        "Common reference temperature and summer typical temperature";
        title_range = "B74:B74",
        note_ranges = ["B75:B75", "B83:B83"],
        table_range = "B77:E82",
    )
show_table(network_capability_common_reference_temperature_and_summer_typical_temperature)

# ### Transfer Capability - Dynamic - Temperature dependent — VIC – SA (Murraylink) (Note 1)
#
# The table is in `Network Capability!B89:D104`, its title is in `C88`, and its notes are in `B85:B86` and `B105:B106`.
#
# AEMO's time-sequential model limits Murraylink by the higher of the temperatures at Red Cliffs and Berri.
# The limit is 220 MW in each direction up to 38 °C, falls by 27.5 MW for each degree above 38 °C, and is zero from 46 °C.
# ParseISP uses the seasonal limits of the flow-path table instead: 220 MW towards South Australia, and 200 MW towards Victoria, or 100 MW at peak demand.
# A study of hourly heat limits therefore needs the temperatures at both places and this table.

network_capability_vic_sa_murraylink = parse_table_set(
    "Network Capability",
    "Transfer Capability - Dynamic - Temperature dependent — VIC – SA (Murraylink) (Note 1)";
    title_range = "C88:C88",
    note_ranges = ["B85:B86", "B105:B106"],
    table_range = "B89:D104",
)
show_table(network_capability_vic_sa_murraylink)

# ### Basslink Static Daily Energy Throughput Limit
#
# The table is in `Network Capability!B111:C123`, its title is in `B108`, and its notes are in `B109`.
#
# The limit covers flow in both directions, and AEMO applies it in its time-sequential model (`Network Capability!B109`).
# A full day at Basslink's maximum of 594 MW would be 14,256 MWh, so Basslink cannot run at its maximum all day.

network_capability_basslink_static_daily_energy_throughput_limit = parse_table_set(
    "Network Capability",
    "Basslink Static Daily Energy Throughput Limit";
    title_range = "B108:B108",
    note_ranges = ["B109:B109"],
    table_range = "B111:C123",
)
show_table(network_capability_basslink_static_daily_energy_throughput_limit)

# ### Committed and anticipated project timing
#
# The table is in `Network Capability!B128:C141`, its title is in `B125`, and its notes are in `B126` and `B142:B145`.
#
# Each date is when the capacity is released, or when the project enters service if AEMO gives no release date (`Network Capability!B144`).

network_capability_committed_and_anticipated_project_timing = parse_table_set(
    "Network Capability",
    "Committed and anticipated project timing";
    title_range = "B125:B125",
    note_ranges = ["B126:B126", "B142:B145"],
    table_range = "B128:C141",
)
show_table(network_capability_committed_and_anticipated_project_timing)

# ## How ParseISP uses it
#
# ParseISP writes the winter limits to `Line.fwcap` and `Line.rvcap`, and the limit on each date to `Line_fwcap_sched` and `Line_rvcap_sched`.
# Project EnergyConnect has its own line, with its final 800 MW in `Line.fwcap` and `Line.rvcap`, and AEMO's PLEXOS models give the dates and the MW of its three stages.
# From the service date of EnergyConnect Stage 2, the limits of Heywood (VIC-SESA) and SESA-CSA are 100 MW higher.
# The 910 MW of the Waratah Super Battery between CNSW and SNW raises the Northern limit by 660 MW and the Southern limit by 250 MW.
# The increases of this battery start on 1 July 2025, the date in AEMO's PLEXOS models, although the timing table gives 1 August 2025.
# The increases from the control scheme (SIPS) of this battery end on 1 July 2030, also the date in those models.
# The peak-demand limit from SNSW to VIC falls by 150 MW on 31 March 2032, when the VNI SIPS agreement ends (`Network Capability!B30`).

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
