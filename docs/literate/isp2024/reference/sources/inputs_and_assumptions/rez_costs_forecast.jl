#src # NOTE: Purpose: Identify the source selection and meaning of the REZ Costs forecast worksheet.
# # 2024 ISP: REZ Costs forecast
#
# ## What this is
#
# The `REZ Costs forecast` worksheet gives the projected cost of each [REZ network upgrade](rez-augmentations-options.md), in real 2023 dollars for the whole upgrade and not per MW.
# The costs already include AEMO's projected cost changes from year to year (`REZ Costs forecast!B3:B5`), so applying an escalation rate again counts them twice.
# `Green Energy Scenario` is Green Energy Exports (`REZ Costs forecast!B5`).
# Where a table says `Preparatory Activities` instead of a cost, the cost is in the last table of the scenario, or for S3 in the rows of MN1 (`REZ Costs forecast!B127`).
#
# Some rows do not agree with [`REZ Augmentations Options`](rez-augmentations-options.md):
#
# - **MN1:** the costs of two options are exchanged.
#   For FY2022–23, `S3 Option 1a` has \$70 million instead of \$350 million, and `S3 Option 1b` has \$350 million instead of \$70 million.
# - **T3:** `Option 2 (Prior to Project Marinus)` is Option 1 without Marinus Link.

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

# ### Step Change/ Green Energy Scenario — QLD
#
# The table is in `REZ Costs forecast!B9:AK30`, its title is in `B8`, and its notes are in `B2:B5` and `B7`.

rez_costs_forecast_step_change_green_energy_qld = parse_table_set(
    "REZ Costs forecast",
    "Step Change/ Green Energy Scenario — QLD";
    title_range = "B8:B8",
    note_ranges = ["B2:B5", "B7:B7"],
    table_range = "B9:AK30",
)
show_table(rez_costs_forecast_step_change_green_energy_qld)

# ### Step Change/ Green Energy Scenario — NSW
#
# The table is in `REZ Costs forecast!B33:AK62`, its title is in `B32`, and its notes are in `B2:B5`.

rez_costs_forecast_step_change_green_energy_nsw = parse_table_set(
    "REZ Costs forecast",
    "Step Change/ Green Energy Scenario — NSW";
    title_range = "B32:B32",
    note_ranges = ["B2:B5"],
    table_range = "B33:AK62",
)
show_table(rez_costs_forecast_step_change_green_energy_nsw)

# ### Step Change/ Green Energy Scenario — SA
#
# The table is in `REZ Costs forecast!B65:AK87`, its title is in `B64`, and its notes are in `B2:B5`.

rez_costs_forecast_step_change_green_energy_sa = parse_table_set(
    "REZ Costs forecast",
    "Step Change/ Green Energy Scenario — SA";
    title_range = "B64:B64",
    note_ranges = ["B2:B5"],
    table_range = "B65:AK87",
)
show_table(rez_costs_forecast_step_change_green_energy_sa)

# ### Step Change/ Green Energy Scenario — TAS
#
# The table is in `REZ Costs forecast!B90:AK100`, its title is in `B89`, and its notes are in `B2:B5`.

rez_costs_forecast_step_change_green_energy_tas = parse_table_set(
    "REZ Costs forecast",
    "Step Change/ Green Energy Scenario — TAS";
    title_range = "B89:B89",
    note_ranges = ["B2:B5"],
    table_range = "B90:AK100",
)
show_table(rez_costs_forecast_step_change_green_energy_tas)

# ### Step Change/ Green Energy Scenario — VIC
#
# The table is in `REZ Costs forecast!B103:AK124`, its title is in `B102`, and its notes are in `B2:B5`.

rez_costs_forecast_step_change_green_energy_vic = parse_table_set(
    "REZ Costs forecast",
    "Step Change/ Green Energy Scenario — VIC";
    title_range = "B102:B102",
    note_ranges = ["B2:B5"],
    table_range = "B103:AK124",
)
show_table(rez_costs_forecast_step_change_green_energy_vic)

# ### Step Change/ Green Energy Scenario — Preparatory activities
#
# The table is in `REZ Costs forecast!B129:AJ139`, its title is in `B128`, and its notes are in `B2:B5` and `B127`.

rez_costs_forecast_step_change_green_energy_preparatory_activities = parse_table_set(
    "REZ Costs forecast",
    "Step Change/ Green Energy Scenario — Preparatory activities";
    title_range = "B128:B128",
    note_ranges = ["B2:B5", "B127:B127"],
    table_range = "B129:AJ139",
)
show_table(rez_costs_forecast_step_change_green_energy_preparatory_activities)

# ### Progressive Change Scenario — QLD
#
# The table is in `REZ Costs forecast!B143:AK164`, its title is in `B142`, and its notes are in `B2:B5` and `B141`.

rez_costs_forecast_progressive_change_qld = parse_table_set(
    "REZ Costs forecast",
    "Progressive Change Scenario — QLD";
    title_range = "B142:B142",
    note_ranges = ["B2:B5", "B141:B141"],
    table_range = "B143:AK164",
)
show_table(rez_costs_forecast_progressive_change_qld)

# ### Progressive Change Scenario — NSW
#
# The table is in `REZ Costs forecast!B167:AK196`, its title is in `B166`, and its notes are in `B2:B5`.

rez_costs_forecast_progressive_change_nsw = parse_table_set(
    "REZ Costs forecast",
    "Progressive Change Scenario — NSW";
    title_range = "B166:B166",
    note_ranges = ["B2:B5"],
    table_range = "B167:AK196",
)
show_table(rez_costs_forecast_progressive_change_nsw)

# ### Progressive Change Scenario — SA
#
# The table is in `REZ Costs forecast!B199:AK221`, its title is in `B198`, and its notes are in `B2:B5`.

rez_costs_forecast_progressive_change_sa = parse_table_set(
    "REZ Costs forecast",
    "Progressive Change Scenario — SA";
    title_range = "B198:B198",
    note_ranges = ["B2:B5"],
    table_range = "B199:AK221",
)
show_table(rez_costs_forecast_progressive_change_sa)

# ### Progressive Change Scenario — TAS
#
# The table is in `REZ Costs forecast!B224:AK234`, its title is in `B223`, and its notes are in `B2:B5`.

rez_costs_forecast_progressive_change_tas = parse_table_set(
    "REZ Costs forecast",
    "Progressive Change Scenario — TAS";
    title_range = "B223:B223",
    note_ranges = ["B2:B5"],
    table_range = "B224:AK234",
)
show_table(rez_costs_forecast_progressive_change_tas)

# ### Progressive Change Scenario — VIC
#
# The table is in `REZ Costs forecast!B237:AK258`, its title is in `B236`, and its notes are in `B2:B5`.

rez_costs_forecast_progressive_change_vic = parse_table_set(
    "REZ Costs forecast",
    "Progressive Change Scenario — VIC";
    title_range = "B236:B236",
    note_ranges = ["B2:B5"],
    table_range = "B237:AK258",
)
show_table(rez_costs_forecast_progressive_change_vic)

# ### Progressive Change Scenario — Preparatory activities
#
# The table is in `REZ Costs forecast!B263:AK273`, its title is in `B262`, and its notes are in `B2:B5` and `B261`.

rez_costs_forecast_progressive_change_preparatory_activities = parse_table_set(
    "REZ Costs forecast",
    "Progressive Change Scenario — Preparatory activities";
    title_range = "B262:B262",
    note_ranges = ["B2:B5", "B261:B261"],
    table_range = "B263:AK273",
)
show_table(rez_costs_forecast_progressive_change_preparatory_activities)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
