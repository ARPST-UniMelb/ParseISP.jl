#src # NOTE: Purpose: Identify the source selection and meaning of the Network Capability worksheet.
# # 2024 ISP: Network Capability
#
# ## What this is
#
# `Network Capability`. Flow Path Transfer Capability (MW) (forward and reverse peak, summer-typical and winter-reference transfer capabilities for ISP flow paths).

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
# Table set ranges: title `Network Capability!B2:B2`; notes `Network Capability!B3:B4`, `Network Capability!B22:B34`; table `Network Capability!B6:J21`.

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

# ### Interconnector Transfer Capability (MW)
#
# Table set ranges: title `Network Capability!B36:B36`; notes `Network Capability!B37:J37`, `Network Capability!B47:J53`; table `Network Capability!B39:J46`.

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
# Table set ranges: title `Network Capability!B55:B55`; notes `Network Capability!B66:B72`; table `Network Capability!B57:H65`.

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
# Table set ranges: title `Network Capability!B74:B74`; notes `Network Capability!B75:B75`, `Network Capability!B83:B83`; table `Network Capability!B77:E82`.

network_capability_common_reference_temperature_and_summer_typical_temperature =
    parse_table_set(
        "Network Capability",
        "Common reference temperature and summer typical temperature";
        title_range = "B74:B74",
        note_ranges = ["B75:B75", "B83:B83"],
        table_range = "B77:E82",
    )
show_table(network_capability_common_reference_temperature_and_summer_typical_temperature)

# ### Transfer Capability - Dynamic - Temperature dependent
#
# Text source ranges: title `Network Capability!B85:B85`; notes `Network Capability!B86:B86`.

network_capability_text_01_title = read_source_range("Network Capability", "B85:B85");
network_capability_text_01_notes =
    [read_source_range("Network Capability", cell_range) for cell_range in ["B86:B86"]];

# ### Transfer Capability - Dynamic - Temperature dependent — VIC – SA (Murraylink) (Note 1)
#
# Table set ranges: title `Network Capability!C88:C88`; notes `Network Capability!B85:B86`, `Network Capability!B105:B106`; table `Network Capability!B89:D104`.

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
# Table set ranges: title `Network Capability!B108:B108`; notes `Network Capability!B109:B109`; table `Network Capability!B111:C123`.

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
# Table set ranges: title `Network Capability!B125:B125`; notes `Network Capability!B126:B126`, `Network Capability!B142:B145`; table `Network Capability!B128:C141`.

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
# `static`. Read by `network_capability`.

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
