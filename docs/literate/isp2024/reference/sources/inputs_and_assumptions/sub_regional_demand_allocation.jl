#src # NOTE: Purpose: Identify the source selection and meaning of the Sub-regional demand allocation worksheet.
# # 2024 ISP: Sub-regional demand allocation
#
# ## What this is
#
# `Sub-regional demand allocation`. Regional --> Sub-regional demand allocations — Aggregated BEV and PHEV (Energy, % of regional allocation) by subregion, scenario and financial year.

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

# ### Overview
#
# Text source ranges: title `Sub-regional demand allocation!B2:B2`; notes `Sub-regional demand allocation!B3:B10`.

sub_regional_demand_allocation_overview_title =
    read_source_range("Sub-regional demand allocation", "B2:B2");
sub_regional_demand_allocation_overview_notes = [
    read_source_range("Sub-regional demand allocation", cell_range) for
    cell_range in ["B3:B10"]
];

# ### Network representation link
#
# Source block: role `navigation`; range `Sub-regional demand allocation!E4:E4`.

sub_regional_demand_allocation_network_representation_link =
    read_source_range("Sub-regional demand allocation", "E4:E4");

# ### Layout artifacts
#
# Source block: role `helper`; range `Sub-regional demand allocation!AI1:AI12`.

sub_regional_demand_allocation_layout_artifacts =
    read_source_range("Sub-regional demand allocation", "AI1:AI12");

# ### Rooftop pv allocation
#
# Text source ranges: title `Sub-regional demand allocation!B13:B13`; notes `Sub-regional demand allocation!B14:B14`.

sub_regional_demand_allocation_rooftop_pv_allocation_title =
    read_source_range("Sub-regional demand allocation", "B13:B13");
sub_regional_demand_allocation_rooftop_pv_allocation_notes = [
    read_source_range("Sub-regional demand allocation", cell_range) for
    cell_range in ["B14:B14"]
];

# ### Rooftop PV (Capacity, % of regional allocation) — Progressive Change
#
# Table set ranges: title `Sub-regional demand allocation!B16:B16`; notes `Sub-regional demand allocation!B3:B3`, `Sub-regional demand allocation!B13:B14`; table `Sub-regional demand allocation!B17:AG32`.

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
# Table set ranges: title `Sub-regional demand allocation!B34:B34`; notes `Sub-regional demand allocation!B3:B3`, `Sub-regional demand allocation!B13:B14`; table `Sub-regional demand allocation!B35:AG50`.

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
# Table set ranges: title `Sub-regional demand allocation!B52:B52`; notes `Sub-regional demand allocation!B3:B3`, `Sub-regional demand allocation!B13:B14`; table `Sub-regional demand allocation!B53:AG68`.

sub_regional_demand_allocation_rooftop_pv_green_energy_exports = parse_table_set(
    "Sub-regional demand allocation",
    "Rooftop PV (Capacity, % of regional allocation) — Green Energy Exports";
    title_range = "B52:B52",
    note_ranges = ["B3:B3", "B13:B14"],
    table_range = "B53:AG68",
)
show_table(sub_regional_demand_allocation_rooftop_pv_green_energy_exports)

# ### PVNSG (Capacity, % of regional allocation)
#
# Text source ranges: title `Sub-regional demand allocation!B70:B70`; notes `Sub-regional demand allocation!B71:B71`.

sub_regional_demand_allocation_text_01_title =
    read_source_range("Sub-regional demand allocation", "B70:B70");
sub_regional_demand_allocation_text_01_notes = [
    read_source_range("Sub-regional demand allocation", cell_range) for
    cell_range in ["B71:B71"]
];

# ### PVNSG (Capacity, % of regional allocation) — Progressive Change
#
# Table set ranges: title `Sub-regional demand allocation!B73:B73`; notes `Sub-regional demand allocation!B3:B3`, `Sub-regional demand allocation!B70:B71`; table `Sub-regional demand allocation!B74:AG89`.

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
# Table set ranges: title `Sub-regional demand allocation!B91:B91`; notes `Sub-regional demand allocation!B3:B3`, `Sub-regional demand allocation!B70:B71`; table `Sub-regional demand allocation!B92:AG107`.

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
# Table set ranges: title `Sub-regional demand allocation!B109:B109`; notes `Sub-regional demand allocation!B3:B3`, `Sub-regional demand allocation!B70:B71`; table `Sub-regional demand allocation!B110:AG125`.

sub_regional_demand_allocation_pvnsg_green_energy_exports = parse_table_set(
    "Sub-regional demand allocation",
    "PVNSG (Capacity, % of regional allocation) — Green Energy Exports";
    title_range = "B109:B109",
    note_ranges = ["B3:B3", "B70:B71"],
    table_range = "B110:AG125",
)
show_table(sub_regional_demand_allocation_pvnsg_green_energy_exports)

# ### Aggregated BEV and PHEV (Energy, % of regional allocation)
#
# Text source ranges: title `Sub-regional demand allocation!B127:B127`; notes `Sub-regional demand allocation!B128:B128`.

sub_regional_demand_allocation_text_02_title =
    read_source_range("Sub-regional demand allocation", "B127:B127");
sub_regional_demand_allocation_text_02_notes = [
    read_source_range("Sub-regional demand allocation", cell_range) for
    cell_range in ["B128:B128"]
];

# ### Progressive Change
#
# Table set ranges: title `Sub-regional demand allocation!B130:B130`; notes none; table `Sub-regional demand allocation!B131:AG146`.

sub_regional_demand_allocation_table_08 = parse_table_set(
    "Sub-regional demand allocation",
    "Progressive Change";
    title_range = "B130:B130",
    note_ranges = String[],
    table_range = "B131:AG146",
)
show_table(sub_regional_demand_allocation_table_08)

# ### Step Change
#
# Table set ranges: title `Sub-regional demand allocation!B148:B148`; notes none; table `Sub-regional demand allocation!B149:AG164`.

sub_regional_demand_allocation_table_09 = parse_table_set(
    "Sub-regional demand allocation",
    "Step Change";
    title_range = "B148:B148",
    note_ranges = String[],
    table_range = "B149:AG164",
)
show_table(sub_regional_demand_allocation_table_09)

# ### Green Energy Exports
#
# Table set ranges: title `Sub-regional demand allocation!B166:B166`; notes none; table `Sub-regional demand allocation!B167:AG182`.

sub_regional_demand_allocation_table_10 = parse_table_set(
    "Sub-regional demand allocation",
    "Green Energy Exports";
    title_range = "B166:B166",
    note_ranges = String[],
    table_range = "B167:AG182",
)
show_table(sub_regional_demand_allocation_table_10)

# ### FCEV (Uptake, % of regional allocation)
#
# Text source ranges: title `Sub-regional demand allocation!B184:B184`; notes `Sub-regional demand allocation!B185:B185`.

sub_regional_demand_allocation_text_03_title =
    read_source_range("Sub-regional demand allocation", "B184:B184");
sub_regional_demand_allocation_text_03_notes = [
    read_source_range("Sub-regional demand allocation", cell_range) for
    cell_range in ["B185:B185"]
];

# ### FCEV (Uptake, % of regional allocation) — Progressive Change
#
# Table set ranges: title `Sub-regional demand allocation!B187:B187`; notes `Sub-regional demand allocation!B3:B3`, `Sub-regional demand allocation!B184:B185`; table `Sub-regional demand allocation!B188:AG203`.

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
# Table set ranges: title `Sub-regional demand allocation!B205:B205`; notes `Sub-regional demand allocation!B3:B3`, `Sub-regional demand allocation!B184:B185`; table `Sub-regional demand allocation!B206:AG221`.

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
# Table set ranges: title `Sub-regional demand allocation!B223:B223`; notes `Sub-regional demand allocation!B3:B3`, `Sub-regional demand allocation!B184:B185`; table `Sub-regional demand allocation!B224:AG239`.

sub_regional_demand_allocation_fcev_green_energy_exports = parse_table_set(
    "Sub-regional demand allocation",
    "FCEV (Uptake, % of regional allocation) — Green Energy Exports";
    title_range = "B223:B223",
    note_ranges = ["B3:B3", "B184:B185"],
    table_range = "B224:AG239",
)
show_table(sub_regional_demand_allocation_fcev_green_energy_exports)

# ### Embedded energy storages (small-scale batteries, % of regional allocation)
#
# Text source ranges: title `Sub-regional demand allocation!B241:B241`; notes `Sub-regional demand allocation!B242:B242`.

sub_regional_demand_allocation_text_04_title =
    read_source_range("Sub-regional demand allocation", "B241:B241");
sub_regional_demand_allocation_text_04_notes = [
    read_source_range("Sub-regional demand allocation", cell_range) for
    cell_range in ["B242:B242"]
];

# ### Embedded energy storages (small-scale batteries, % of regional allocation) — Progressive Change
#
# Table set ranges: title `Sub-regional demand allocation!B244:B244`; notes `Sub-regional demand allocation!B3:B3`, `Sub-regional demand allocation!B9:B9`, `Sub-regional demand allocation!B241:B242`; table `Sub-regional demand allocation!B245:AG260`.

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
# Table set ranges: title `Sub-regional demand allocation!B262:B262`; notes `Sub-regional demand allocation!B3:B3`, `Sub-regional demand allocation!B9:B9`, `Sub-regional demand allocation!B241:B242`; table `Sub-regional demand allocation!B263:AG278`.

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
# Table set ranges: title `Sub-regional demand allocation!B280:B280`; notes `Sub-regional demand allocation!B3:B3`, `Sub-regional demand allocation!B9:B9`, `Sub-regional demand allocation!B241:B242`; table `Sub-regional demand allocation!B281:AG296`.

sub_regional_demand_allocation_embedded_energy_storages_green_energy_exports =
    parse_table_set(
        "Sub-regional demand allocation",
        "Embedded energy storages (small-scale batteries, % of regional allocation) — Green Energy Exports";
        title_range = "B280:B280",
        note_ranges = ["B3:B3", "B9:B9", "B241:B242"],
        table_range = "B281:AG296",
    )
show_table(sub_regional_demand_allocation_embedded_energy_storages_green_energy_exports)

# ### Aggregated embedded energy storages (small-scale batteries, % of regional allocation)
#
# Text source ranges: title `Sub-regional demand allocation!B298:B298`; notes `Sub-regional demand allocation!B299:B299`.

sub_regional_demand_allocation_text_05_title =
    read_source_range("Sub-regional demand allocation", "B298:B298");
sub_regional_demand_allocation_text_05_notes = [
    read_source_range("Sub-regional demand allocation", cell_range) for
    cell_range in ["B299:B299"]
];

# ### Aggregated embedded energy storages (small-scale batteries, % of regional allocation) — Progressive Change
#
# Table set ranges: title `Sub-regional demand allocation!B301:B301`; notes `Sub-regional demand allocation!B3:B3`, `Sub-regional demand allocation!B9:B9`, `Sub-regional demand allocation!B298:B299`; table `Sub-regional demand allocation!B302:AG317`.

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
# Table set ranges: title `Sub-regional demand allocation!B319:B319`; notes `Sub-regional demand allocation!B3:B3`, `Sub-regional demand allocation!B9:B9`, `Sub-regional demand allocation!B298:B299`; table `Sub-regional demand allocation!B320:AG335`.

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
# Table set ranges: title `Sub-regional demand allocation!B337:B337`; notes `Sub-regional demand allocation!B3:B3`, `Sub-regional demand allocation!B9:B9`, `Sub-regional demand allocation!B298:B299`; table `Sub-regional demand allocation!B338:AG353`.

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
# `schedule`. Read by `ev_subregional_demand_allocation`.

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
