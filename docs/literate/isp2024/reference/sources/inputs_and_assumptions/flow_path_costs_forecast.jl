#src # NOTE: Purpose: Identify the source selection and meaning of the Flow Path costs forecast worksheet.
# # 2024 ISP: Flow Path costs forecast
#
# ## What this is
#
# The `Flow Path costs forecast` worksheet gives the projected cost of the [flow path augmentation options](flow-path-augmentation-options.md) in each financial year, in real 2023 dollars.
# Most costs are in dollars, and costs that are text, such as `$ 3840 M`, are in millions.
# The costs already include AEMO's projected cost changes from year to year (`Flow Path costs forecast!B3:B5`), so applying an escalation rate again counts them twice.
# An option with a note about preparatory activities or actionable projects, or with an empty row, has its costs in the last two tables of each scenario group, under the name of the project, such as `Sydney Southern Ring` for CNSW-SNW Option 2.
# `SQ-CQ Option 3` and `NNSW–SQ Option 3` are non-network options and have no forecast.
# CNSW-SNW Options 1 and 2b start from different costs in the two groups of scenarios.
# In FY2021–22, Option 1 costs \$926 million in Step Change and Green Energy Exports, and \$1,091 million in Progressive Change.
# For both options, the Progressive Change costs of FY2022–23 are those of `Flow Path Augmentation options` and of the 2024 ISP ([Appendix A5, p. 24](../../../../../../../data/ISP24/pisp-reports/a5-network-investments.pdf#page=24) and [p. 27](../../../../../../../data/ISP24/pisp-reports/a5-network-investments.pdf#page=27)).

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

# ### Step Change and Green Energy Exports — Central Queensland (CQ) to North Queensland (NQ) (real 2023 dollars)
#
# The table is in `Flow Path costs forecast!B9:AJ11`, its title is in `B8`, and its notes are in `B2:B5` and `B7`.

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
# The table is in `Flow Path costs forecast!B14:AJ15`, its title is in `B13`, and its notes are in `B2:B5`, `B7`, and `B78`.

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
# The table is in `Flow Path costs forecast!B18:AJ23`, its title is in `B17`, and its notes are in `B2:B5` and `B7`.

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
# The table is in `Flow Path costs forecast!B26:AJ31`, its title is in `B25`, and its notes are in `B2:B5`, `B7`, and `B78`.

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
# The table is in `Flow Path costs forecast!B34:AJ39`, its title is in `B33`, and its notes are in `B2:B5` and `B7`.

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
# The table is in `Flow Path costs forecast!B42:AJ51`, its title is in `B41`, and its notes are in `B2:B5`, `B7`, and `B78`.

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
# The table is in `Flow Path costs forecast!B54:AJ58`, its title is in `B53`, and its notes are in `B2:B5`, `B7`, and `B78`.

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
# The table is in `Flow Path costs forecast!B61:AJ62`, its title is in `B60`, and its notes are in `B2:B5`, `B7`, and `B78`.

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
# The table is in `Flow Path costs forecast!B65:AJ67`, its title is in `B64`, and its notes are in `B2:B5`, `B7`, and `B78`.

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
# The table is in `Flow Path costs forecast!B70:AJ72`, its title is in `B69`, and its notes are in `B2:B5` and `B7`.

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
# The table is in `Flow Path costs forecast!B75:AJ76`, its title is in `B74`, and its notes are in `B2:B5` and `B7`.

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
# The table is in `Flow Path costs forecast!B80:AJ88`, its title is in `B79`, and its notes are in `B2:B5`, `B7`, and `B78`.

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
# The table is in `Flow Path costs forecast!B91:AJ95`, its title is in `B90`, and its notes are in `B2:B5`, `B7`, and `B78`.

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
# The table is in `Flow Path costs forecast!B99:AJ101`, its title is in `B98`, and its notes are in `B2:B5` and `B97`.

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
# The table is in `Flow Path costs forecast!B104:AJ105`, its title is in `B103`, and its notes are in `B2:B5`, `B97`, and `B169`.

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
# The table is in `Flow Path costs forecast!B108:AJ113`, its title is in `B107`, and its notes are in `B2:B5` and `B97`.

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
# The table is in `Flow Path costs forecast!B116:AJ121`, its title is in `B115`, and its notes are in `B2:B5`, `B97`, and `B169`.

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
# The table is in `Flow Path costs forecast!B124:AJ129`, its title is in `B123`, and its notes are in `B2:B5` and `B97`.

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
# The table is in `Flow Path costs forecast!B132:AJ142`, its title is in `B131`, and its notes are in `B2:B5`, `B97`, and `B169`.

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
# The table is in `Flow Path costs forecast!B145:AJ149`, its title is in `B144`, and its notes are in `B2:B5`, `B97`, and `B169`.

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
# The table is in `Flow Path costs forecast!B152:AJ153`, its title is in `B151`, and its notes are in `B2:B5`, `B97`, and `B169`.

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
# The table is in `Flow Path costs forecast!B156:AJ158`, its title is in `B155`, and its notes are in `B2:B5`, `B97`, and `B169`.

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
# The table is in `Flow Path costs forecast!B161:AJ163`, its title is in `B160`, and its notes are in `B2:B5` and `B97`.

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
# The table is in `Flow Path costs forecast!B166:AJ167`, its title is in `B165`, and its notes are in `B2:B5` and `B97`.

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
# The table is in `Flow Path costs forecast!B171:AJ179`, its title is in `B170`, and its notes are in `B2:B5`, `B97`, and `B169`.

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
# The table is in `Flow Path costs forecast!B183:AJ187`, its title is in `B182`, and its notes are in `B2:B5`, `B97`, and `B169`.

flow_path_costs_forecast_progressive_change_actionable_isp_projects = parse_table_set(
    "Flow Path costs forecast",
    "Progressive Change — Actionable ISP projects (real 2023 dollars)";
    title_range = "B182:B182",
    note_ranges = ["B2:B5", "B97:B97", "B169:B169"],
    table_range = "B183:AJ187",
)
show_table(flow_path_costs_forecast_progressive_change_actionable_isp_projects)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
