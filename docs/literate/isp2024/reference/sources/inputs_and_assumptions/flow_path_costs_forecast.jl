#src # NOTE: Purpose: Identify the source selection and meaning of the Flow Path costs forecast worksheet.
# # 2024 ISP: Flow Path costs forecast
#
# ## What this is
#
# `Flow Path costs forecast`.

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

# ### Flow path augmentation cost forecasts (real 2023 dollars)
#
# Text source ranges: title `Flow Path costs forecast!B2:J2`; notes `Flow Path costs forecast!B3:B5`.

flow_path_costs_forecast_text_01_title =
    read_source_range("Flow Path costs forecast", "B2:J2");
flow_path_costs_forecast_text_01_notes =
    [read_source_range("Flow Path costs forecast", cell_range) for cell_range in ["B3:B5"]];

# ### Step Change and Green Energy Exports — Central Queensland (CQ) to North Queensland (NQ) (real 2023 dollars)
#
# Table set ranges: title `Flow Path costs forecast!B8:B8`; notes `Flow Path costs forecast!B2:B5`, `Flow Path costs forecast!B7:B7`; table `Flow Path costs forecast!B9:AJ11`.

flow_path_costs_forecast_step_change_green_energy_exports_cq_nq = parse_table_set(
    "Flow Path costs forecast",
    "Step Change and Green Energy Exports — Central Queensland (CQ) to North Queensland (NQ) (real 2023 dollars)";
    title_range = "B8:B8",
    note_ranges = ["B2:B5", "B7:B7"],
    table_range = "B9:AJ11",
)
show_table(flow_path_costs_forecast_step_change_green_energy_exports_cq_nq)

# ### Step Change and Green Energy Exports — Central Queensland (CQ) to Gladstone Grid (GG) (real 2023 dollars)
#
# Table set ranges: title `Flow Path costs forecast!B13:B13`; notes `Flow Path costs forecast!B2:B5`, `Flow Path costs forecast!B7:B7`, `Flow Path costs forecast!B78:B78`; table `Flow Path costs forecast!B14:AJ15`.

flow_path_costs_forecast_step_change_green_energy_exports_cq_gg = parse_table_set(
    "Flow Path costs forecast",
    "Step Change and Green Energy Exports — Central Queensland (CQ) to Gladstone Grid (GG) (real 2023 dollars)";
    title_range = "B13:B13",
    note_ranges = ["B2:B5", "B7:B7", "B78:B78"],
    table_range = "B14:AJ15",
)
show_table(flow_path_costs_forecast_step_change_green_energy_exports_cq_gg)

# ### Step Change and Green Energy Exports — Southern Queensland (SQ) to Central Queensland (CQ) (real 2023 dollars)
#
# Table set ranges: title `Flow Path costs forecast!B17:B17`; notes `Flow Path costs forecast!B2:B5`, `Flow Path costs forecast!B7:B7`; table `Flow Path costs forecast!B18:AJ23`.

flow_path_costs_forecast_step_change_green_energy_exports_sq_cq = parse_table_set(
    "Flow Path costs forecast",
    "Step Change and Green Energy Exports — Southern Queensland (SQ) to Central Queensland (CQ) (real 2023 dollars)";
    title_range = "B17:B17",
    note_ranges = ["B2:B5", "B7:B7"],
    table_range = "B18:AJ23",
)
show_table(flow_path_costs_forecast_step_change_green_energy_exports_sq_cq)

# ### Step Change and Green Energy Exports — Northern NSW (NNSW) to Southern Queensland (SQ) (real 2023 dollars)
#
# Table set ranges: title `Flow Path costs forecast!B25:B25`; notes `Flow Path costs forecast!B2:B5`, `Flow Path costs forecast!B7:B7`, `Flow Path costs forecast!B78:B78`; table `Flow Path costs forecast!B26:AJ31`.

flow_path_costs_forecast_step_change_green_energy_exports_nnsw_sq = parse_table_set(
    "Flow Path costs forecast",
    "Step Change and Green Energy Exports — Northern NSW (NNSW) to Southern Queensland (SQ) (real 2023 dollars)";
    title_range = "B25:B25",
    note_ranges = ["B2:B5", "B7:B7", "B78:B78"],
    table_range = "B26:AJ31",
)
show_table(flow_path_costs_forecast_step_change_green_energy_exports_nnsw_sq)

# ### Step Change and Green Energy Exports — Central NSW to Northern NSW (real 2023 dollars)
#
# Table set ranges: title `Flow Path costs forecast!B33:B33`; notes `Flow Path costs forecast!B2:B5`, `Flow Path costs forecast!B7:B7`; table `Flow Path costs forecast!B34:AJ39`.

flow_path_costs_forecast_step_change_green_energy_exports_cnsw_nnsw = parse_table_set(
    "Flow Path costs forecast",
    "Step Change and Green Energy Exports — Central NSW to Northern NSW (real 2023 dollars)";
    title_range = "B33:B33",
    note_ranges = ["B2:B5", "B7:B7"],
    table_range = "B34:AJ39",
)
show_table(flow_path_costs_forecast_step_change_green_energy_exports_cnsw_nnsw)

# ### Step Change and Green Energy Exports — Central NSW (CNSW) to Sydney, Newcastle and Wollongong (SNW) (real 2023 dollars)
#
# Table set ranges: title `Flow Path costs forecast!B41:B41`; notes `Flow Path costs forecast!B2:B5`, `Flow Path costs forecast!B7:B7`, `Flow Path costs forecast!B78:B78`; table `Flow Path costs forecast!B42:AJ51`.

flow_path_costs_forecast_step_change_green_energy_exports_cnsw_snw = parse_table_set(
    "Flow Path costs forecast",
    "Step Change and Green Energy Exports — Central NSW (CNSW) to Sydney, Newcastle and Wollongong (SNW) (real 2023 dollars)";
    title_range = "B41:B41",
    note_ranges = ["B2:B5", "B7:B7", "B78:B78"],
    table_range = "B42:AJ51",
)
show_table(flow_path_costs_forecast_step_change_green_energy_exports_cnsw_snw)

# ### Step Change and Green Energy Exports — Southern NSW to Central NSW (real 2023 dollars)
#
# Table set ranges: title `Flow Path costs forecast!B53:B53`; notes `Flow Path costs forecast!B2:B5`, `Flow Path costs forecast!B7:B7`, `Flow Path costs forecast!B78:B78`; table `Flow Path costs forecast!B54:AJ58`.

flow_path_costs_forecast_step_change_green_energy_exports_snsw_cnsw = parse_table_set(
    "Flow Path costs forecast",
    "Step Change and Green Energy Exports — Southern NSW to Central NSW (real 2023 dollars)";
    title_range = "B53:B53",
    note_ranges = ["B2:B5", "B7:B7", "B78:B78"],
    table_range = "B54:AJ58",
)
show_table(flow_path_costs_forecast_step_change_green_energy_exports_snsw_cnsw)

# ### Step Change and Green Energy Exports — Victoria to Southern NSW (real 2023 dollars)
#
# Table set ranges: title `Flow Path costs forecast!B60:B60`; notes `Flow Path costs forecast!B2:B5`, `Flow Path costs forecast!B7:B7`, `Flow Path costs forecast!B78:B78`; table `Flow Path costs forecast!B61:AJ62`.

flow_path_costs_forecast_step_change_green_energy_exports_vic_snsw = parse_table_set(
    "Flow Path costs forecast",
    "Step Change and Green Energy Exports — Victoria to Southern NSW (real 2023 dollars)";
    title_range = "B60:B60",
    note_ranges = ["B2:B5", "B7:B7", "B78:B78"],
    table_range = "B61:AJ62",
)
show_table(flow_path_costs_forecast_step_change_green_energy_exports_vic_snsw)

# ### Step Change and Green Energy Exports — Tasmania to Victoria (real 2023 dollars)
#
# Table set ranges: title `Flow Path costs forecast!B64:B64`; notes `Flow Path costs forecast!B2:B5`, `Flow Path costs forecast!B7:B7`, `Flow Path costs forecast!B78:B78`; table `Flow Path costs forecast!B65:AJ67`.

flow_path_costs_forecast_step_change_green_energy_exports_tas_vic = parse_table_set(
    "Flow Path costs forecast",
    "Step Change and Green Energy Exports — Tasmania to Victoria (real 2023 dollars)";
    title_range = "B64:B64",
    note_ranges = ["B2:B5", "B7:B7", "B78:B78"],
    table_range = "B65:AJ67",
)
show_table(flow_path_costs_forecast_step_change_green_energy_exports_tas_vic)

# ### Step Change and Green Energy Exports — Victoria to South East South Australia (real 2023 dollars)
#
# Table set ranges: title `Flow Path costs forecast!B69:B69`; notes `Flow Path costs forecast!B2:B5`, `Flow Path costs forecast!B7:B7`; table `Flow Path costs forecast!B70:AJ72`.

flow_path_costs_forecast_step_change_green_energy_exports_vic_sesa = parse_table_set(
    "Flow Path costs forecast",
    "Step Change and Green Energy Exports — Victoria to South East South Australia (real 2023 dollars)";
    title_range = "B69:B69",
    note_ranges = ["B2:B5", "B7:B7"],
    table_range = "B70:AJ72",
)
show_table(flow_path_costs_forecast_step_change_green_energy_exports_vic_sesa)

# ### Step Change and Green Energy Exports — South East South Australia to Central South Australia (real 2023 dollars)
#
# Table set ranges: title `Flow Path costs forecast!B74:B74`; notes `Flow Path costs forecast!B2:B5`, `Flow Path costs forecast!B7:B7`; table `Flow Path costs forecast!B75:AJ76`.

flow_path_costs_forecast_step_change_green_energy_exports_sesa_csa = parse_table_set(
    "Flow Path costs forecast",
    "Step Change and Green Energy Exports — South East South Australia to Central South Australia (real 2023 dollars)";
    title_range = "B74:B74",
    note_ranges = ["B2:B5", "B7:B7"],
    table_range = "B75:AJ76",
)
show_table(flow_path_costs_forecast_step_change_green_energy_exports_sesa_csa)

# ### Step Change and Green Energy Exports — Preparatory activities (real 2023 dollars)
#
# Table set ranges: title `Flow Path costs forecast!B79:B79`; notes `Flow Path costs forecast!B2:B5`, `Flow Path costs forecast!B7:B7`, `Flow Path costs forecast!B78:B78`; table `Flow Path costs forecast!B80:AJ88`.

flow_path_costs_forecast_step_change_green_energy_exports_preparatory_activities =
    parse_table_set(
        "Flow Path costs forecast",
        "Step Change and Green Energy Exports — Preparatory activities (real 2023 dollars)";
        title_range = "B79:B79",
        note_ranges = ["B2:B5", "B7:B7", "B78:B78"],
        table_range = "B80:AJ88",
    )
show_table(flow_path_costs_forecast_step_change_green_energy_exports_preparatory_activities)

# ### Step Change and Green Energy Exports — Actionable ISP projects (real 2023 dollars)
#
# Table set ranges: title `Flow Path costs forecast!B90:B90`; notes `Flow Path costs forecast!B2:B5`, `Flow Path costs forecast!B7:B7`, `Flow Path costs forecast!B78:B78`; table `Flow Path costs forecast!B91:AJ95`.

flow_path_costs_forecast_step_change_green_energy_exports_actionable_isp_projects =
    parse_table_set(
        "Flow Path costs forecast",
        "Step Change and Green Energy Exports — Actionable ISP projects (real 2023 dollars)";
        title_range = "B90:B90",
        note_ranges = ["B2:B5", "B7:B7", "B78:B78"],
        table_range = "B91:AJ95",
    )
show_table(
    flow_path_costs_forecast_step_change_green_energy_exports_actionable_isp_projects,
)

# ### Progressive Change — Central Queensland (CQ) to North Queensland (NQ) (real 2023 dollars)
#
# Table set ranges: title `Flow Path costs forecast!B98:B98`; notes `Flow Path costs forecast!B2:B5`, `Flow Path costs forecast!B97:B97`; table `Flow Path costs forecast!B99:AJ101`.

flow_path_costs_forecast_progressive_change_cq_nq = parse_table_set(
    "Flow Path costs forecast",
    "Progressive Change — Central Queensland (CQ) to North Queensland (NQ) (real 2023 dollars)";
    title_range = "B98:B98",
    note_ranges = ["B2:B5", "B97:B97"],
    table_range = "B99:AJ101",
)
show_table(flow_path_costs_forecast_progressive_change_cq_nq)

# ### Progressive Change — Central Queensland (CQ) to Gladstone Grid (GG) (real 2023 dollars)
#
# Table set ranges: title `Flow Path costs forecast!B103:B103`; notes `Flow Path costs forecast!B2:B5`, `Flow Path costs forecast!B97:B97`, `Flow Path costs forecast!B169:B169`; table `Flow Path costs forecast!B104:AJ105`.

flow_path_costs_forecast_progressive_change_cq_gg = parse_table_set(
    "Flow Path costs forecast",
    "Progressive Change — Central Queensland (CQ) to Gladstone Grid (GG) (real 2023 dollars)";
    title_range = "B103:B103",
    note_ranges = ["B2:B5", "B97:B97", "B169:B169"],
    table_range = "B104:AJ105",
)
show_table(flow_path_costs_forecast_progressive_change_cq_gg)

# ### Progressive Change — Southern Queensland (SQ) to Central Queensland (CQ) (real 2023 dollars)
#
# Table set ranges: title `Flow Path costs forecast!B107:B107`; notes `Flow Path costs forecast!B2:B5`, `Flow Path costs forecast!B97:B97`; table `Flow Path costs forecast!B108:AJ113`.

flow_path_costs_forecast_progressive_change_sq_cq = parse_table_set(
    "Flow Path costs forecast",
    "Progressive Change — Southern Queensland (SQ) to Central Queensland (CQ) (real 2023 dollars)";
    title_range = "B107:B107",
    note_ranges = ["B2:B5", "B97:B97"],
    table_range = "B108:AJ113",
)
show_table(flow_path_costs_forecast_progressive_change_sq_cq)

# ### Progressive Change — Northern NSW (NNSW) to Southern Queensland (SQ) (real 2023 dollars)
#
# Table set ranges: title `Flow Path costs forecast!B115:B115`; notes `Flow Path costs forecast!B2:B5`, `Flow Path costs forecast!B97:B97`, `Flow Path costs forecast!B169:B169`; table `Flow Path costs forecast!B116:AJ121`.

flow_path_costs_forecast_progressive_change_nnsw_sq = parse_table_set(
    "Flow Path costs forecast",
    "Progressive Change — Northern NSW (NNSW) to Southern Queensland (SQ) (real 2023 dollars)";
    title_range = "B115:B115",
    note_ranges = ["B2:B5", "B97:B97", "B169:B169"],
    table_range = "B116:AJ121",
)
show_table(flow_path_costs_forecast_progressive_change_nnsw_sq)

# ### Progressive Change — Central NSW to Northern NSW (real 2023 dollars)
#
# Table set ranges: title `Flow Path costs forecast!B123:B123`; notes `Flow Path costs forecast!B2:B5`, `Flow Path costs forecast!B97:B97`; table `Flow Path costs forecast!B124:AJ129`.

flow_path_costs_forecast_progressive_change_cnsw_nnsw = parse_table_set(
    "Flow Path costs forecast",
    "Progressive Change — Central NSW to Northern NSW (real 2023 dollars)";
    title_range = "B123:B123",
    note_ranges = ["B2:B5", "B97:B97"],
    table_range = "B124:AJ129",
)
show_table(flow_path_costs_forecast_progressive_change_cnsw_nnsw)

# ### Progressive Change — Central NSW (CNSW) to Sydney, Newcastle and Wollongong (SNW) (real 2023 dollars)
#
# Table set ranges: title `Flow Path costs forecast!B131:B131`; notes `Flow Path costs forecast!B2:B5`, `Flow Path costs forecast!B97:B97`, `Flow Path costs forecast!B169:B169`; table `Flow Path costs forecast!B132:AJ142`.

flow_path_costs_forecast_progressive_change_cnsw_snw = parse_table_set(
    "Flow Path costs forecast",
    "Progressive Change — Central NSW (CNSW) to Sydney, Newcastle and Wollongong (SNW) (real 2023 dollars)";
    title_range = "B131:B131",
    note_ranges = ["B2:B5", "B97:B97", "B169:B169"],
    table_range = "B132:AJ142",
)
show_table(flow_path_costs_forecast_progressive_change_cnsw_snw)

# ### Progressive Change — Southern NSW to Central NSW (real 2023 dollars)
#
# Table set ranges: title `Flow Path costs forecast!B144:B144`; notes `Flow Path costs forecast!B2:B5`, `Flow Path costs forecast!B97:B97`, `Flow Path costs forecast!B169:B169`; table `Flow Path costs forecast!B145:AJ149`.

flow_path_costs_forecast_progressive_change_snsw_cnsw = parse_table_set(
    "Flow Path costs forecast",
    "Progressive Change — Southern NSW to Central NSW (real 2023 dollars)";
    title_range = "B144:B144",
    note_ranges = ["B2:B5", "B97:B97", "B169:B169"],
    table_range = "B145:AJ149",
)
show_table(flow_path_costs_forecast_progressive_change_snsw_cnsw)

# ### Progressive Change — Victoria to Southern NSW (real 2023 dollars)
#
# Table set ranges: title `Flow Path costs forecast!B151:B151`; notes `Flow Path costs forecast!B2:B5`, `Flow Path costs forecast!B97:B97`, `Flow Path costs forecast!B169:B169`; table `Flow Path costs forecast!B152:AJ153`.

flow_path_costs_forecast_progressive_change_vic_snsw = parse_table_set(
    "Flow Path costs forecast",
    "Progressive Change — Victoria to Southern NSW (real 2023 dollars)";
    title_range = "B151:B151",
    note_ranges = ["B2:B5", "B97:B97", "B169:B169"],
    table_range = "B152:AJ153",
)
show_table(flow_path_costs_forecast_progressive_change_vic_snsw)

# ### Progressive Change — Tasmania to Victoria (real 2023 dollars)
#
# Table set ranges: title `Flow Path costs forecast!B155:B155`; notes `Flow Path costs forecast!B2:B5`, `Flow Path costs forecast!B97:B97`, `Flow Path costs forecast!B169:B169`; table `Flow Path costs forecast!B156:AJ158`.

flow_path_costs_forecast_progressive_change_tas_vic = parse_table_set(
    "Flow Path costs forecast",
    "Progressive Change — Tasmania to Victoria (real 2023 dollars)";
    title_range = "B155:B155",
    note_ranges = ["B2:B5", "B97:B97", "B169:B169"],
    table_range = "B156:AJ158",
)
show_table(flow_path_costs_forecast_progressive_change_tas_vic)

# ### Progressive Change — Victoria to South East South Australia (real 2023 dollars)
#
# Table set ranges: title `Flow Path costs forecast!B160:B160`; notes `Flow Path costs forecast!B2:B5`, `Flow Path costs forecast!B97:B97`; table `Flow Path costs forecast!B161:AJ163`.

flow_path_costs_forecast_progressive_change_vic_sesa = parse_table_set(
    "Flow Path costs forecast",
    "Progressive Change — Victoria to South East South Australia (real 2023 dollars)";
    title_range = "B160:B160",
    note_ranges = ["B2:B5", "B97:B97"],
    table_range = "B161:AJ163",
)
show_table(flow_path_costs_forecast_progressive_change_vic_sesa)

# ### Progressive Change — South East South Australia to Central South Australia (real 2023 dollars)
#
# Table set ranges: title `Flow Path costs forecast!B165:B165`; notes `Flow Path costs forecast!B2:B5`, `Flow Path costs forecast!B97:B97`; table `Flow Path costs forecast!B166:AJ167`.

flow_path_costs_forecast_progressive_change_sesa_csa = parse_table_set(
    "Flow Path costs forecast",
    "Progressive Change — South East South Australia to Central South Australia (real 2023 dollars)";
    title_range = "B165:B165",
    note_ranges = ["B2:B5", "B97:B97"],
    table_range = "B166:AJ167",
)
show_table(flow_path_costs_forecast_progressive_change_sesa_csa)

# ### Progressive Change — Preparatory activities (real 2023 dollars)
#
# Table set ranges: title `Flow Path costs forecast!B170:B170`; notes `Flow Path costs forecast!B2:B5`, `Flow Path costs forecast!B97:B97`, `Flow Path costs forecast!B169:B169`; table `Flow Path costs forecast!B171:AJ179`.

flow_path_costs_forecast_progressive_change_preparatory_activities = parse_table_set(
    "Flow Path costs forecast",
    "Progressive Change — Preparatory activities (real 2023 dollars)";
    title_range = "B170:B170",
    note_ranges = ["B2:B5", "B97:B97", "B169:B169"],
    table_range = "B171:AJ179",
)
show_table(flow_path_costs_forecast_progressive_change_preparatory_activities)

# ### Progressive Change — Actionable ISP projects (real 2023 dollars)
#
# Table set ranges: title `Flow Path costs forecast!B182:B182`; notes `Flow Path costs forecast!B2:B5`, `Flow Path costs forecast!B97:B97`, `Flow Path costs forecast!B169:B169`; table `Flow Path costs forecast!B183:AJ187`.

flow_path_costs_forecast_progressive_change_actionable_isp_projects = parse_table_set(
    "Flow Path costs forecast",
    "Progressive Change — Actionable ISP projects (real 2023 dollars)";
    title_range = "B182:B182",
    note_ranges = ["B2:B5", "B97:B97", "B169:B169"],
    table_range = "B183:AJ187",
)
show_table(flow_path_costs_forecast_progressive_change_actionable_isp_projects)

# ### Layout artifact
#
# Source block: role `helper`; range `Flow Path costs forecast!J1:J1`.

flow_path_costs_forecast_layout_artifact =
    read_source_range("Flow Path costs forecast", "J1:J1");

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
