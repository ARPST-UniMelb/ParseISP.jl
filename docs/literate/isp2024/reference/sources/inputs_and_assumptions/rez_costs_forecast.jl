#src # NOTE: Purpose: Identify the source selection and meaning of the REZ Costs forecast worksheet.
# # 2024 ISP: REZ Costs forecast
#
# ## What this is
#
# `REZ Costs forecast`.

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

# ### REZ Augmentation Costs forecast (real 2023 dollars)
#
# Text source ranges: title `REZ Costs forecast!B2:B2`; notes `REZ Costs forecast!B3:B5`.

rez_costs_forecast_text_01_title = read_source_range("REZ Costs forecast", "B2:B2");
rez_costs_forecast_text_01_notes =
    [read_source_range("REZ Costs forecast", cell_range) for cell_range in ["B3:B5"]];

# ### Step Change/ Green Energy Scenario — QLD
#
# Table set ranges: title `REZ Costs forecast!B8:B8`; notes `REZ Costs forecast!B2:B5`, `REZ Costs forecast!B7:B7`; table `REZ Costs forecast!B9:AK30`.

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
# Table set ranges: title `REZ Costs forecast!B32:B32`; notes `REZ Costs forecast!B2:B5`; table `REZ Costs forecast!B33:AK62`.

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
# Table set ranges: title `REZ Costs forecast!B64:B64`; notes `REZ Costs forecast!B2:B5`; table `REZ Costs forecast!B65:AK87`.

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
# Table set ranges: title `REZ Costs forecast!B89:B89`; notes `REZ Costs forecast!B2:B5`; table `REZ Costs forecast!B90:AK100`.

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
# Table set ranges: title `REZ Costs forecast!B102:B102`; notes `REZ Costs forecast!B2:B5`; table `REZ Costs forecast!B103:AK124`.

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
# Table set ranges: title `REZ Costs forecast!B128:B128`; notes `REZ Costs forecast!B2:B5`, `REZ Costs forecast!B127:B127`; table `REZ Costs forecast!B129:AJ139`.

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
# Table set ranges: title `REZ Costs forecast!B142:B142`; notes `REZ Costs forecast!B2:B5`, `REZ Costs forecast!B141:B141`; table `REZ Costs forecast!B143:AK164`.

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
# Table set ranges: title `REZ Costs forecast!B166:B166`; notes `REZ Costs forecast!B2:B5`; table `REZ Costs forecast!B167:AK196`.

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
# Table set ranges: title `REZ Costs forecast!B198:B198`; notes `REZ Costs forecast!B2:B5`; table `REZ Costs forecast!B199:AK221`.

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
# Table set ranges: title `REZ Costs forecast!B223:B223`; notes `REZ Costs forecast!B2:B5`; table `REZ Costs forecast!B224:AK234`.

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
# Table set ranges: title `REZ Costs forecast!B236:B236`; notes `REZ Costs forecast!B2:B5`; table `REZ Costs forecast!B237:AK258`.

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
# Table set ranges: title `REZ Costs forecast!B262:B262`; notes `REZ Costs forecast!B2:B5`, `REZ Costs forecast!B261:B261`; table `REZ Costs forecast!B263:AK273`.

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
