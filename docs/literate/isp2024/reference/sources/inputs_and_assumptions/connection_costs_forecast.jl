#src # NOTE: Purpose: Identify the source selection and meaning of the Connection Costs forecast worksheet.
# # 2024 ISP: Connection Costs forecast
#
# ## What this is
#
# `Connection Costs forecast`.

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

# ### Connection costs forecast per REZ (real 2023 dollars)
#
# Text source ranges: title `Connection Costs forecast!B2:B2`; notes `Connection Costs forecast!B3:B6`.

connection_costs_forecast_text_01_title =
    read_source_range("Connection Costs forecast", "B2:B2");
connection_costs_forecast_text_01_notes =
    [read_source_range("Connection Costs forecast", cell_range) for cell_range in ["B3:B6"]];

# ### Step Change/ Green Energy Scenario — Connection Costs for Wind and Solar
#
# Table set ranges: title `Connection Costs forecast!B9:B9`; notes `Connection Costs forecast!B2:B6`, `Connection Costs forecast!B8:B8`, `Connection Costs forecast!B56:B59`; table `Connection Costs forecast!B10:AM54`.

connection_costs_forecast_step_change_green_energy_wind_and_solar = parse_table_set(
    "Connection Costs forecast",
    "Step Change/ Green Energy Scenario — Connection Costs for Wind and Solar";
    title_range = "B9:B9",
    note_ranges = ["B2:B6", "B8:B8", "B56:B59"],
    table_range = "B10:AM54",
)
show_table(connection_costs_forecast_step_change_green_energy_wind_and_solar)

# ### Source notes 2
#
# Text source ranges: title `Connection Costs forecast!B56:B56`; notes `Connection Costs forecast!B57:B59`.

connection_costs_forecast_text_02_title =
    read_source_range("Connection Costs forecast", "B56:B56");
connection_costs_forecast_text_02_notes = [
    read_source_range("Connection Costs forecast", cell_range) for cell_range in ["B57:B59"]
];

# ### Step Change/ Green Energy Scenario — System strength services cost options
#
# Table set ranges: title `Connection Costs forecast!B62:B62`; notes `Connection Costs forecast!B3:B4`, `Connection Costs forecast!B6:B6`, `Connection Costs forecast!B8:B8`; table `Connection Costs forecast!B63:AM67`.

connection_costs_forecast_step_change_green_energy_system_strength_services =
    parse_table_set(
        "Connection Costs forecast",
        "Step Change/ Green Energy Scenario — System strength services cost options";
        title_range = "B62:B62",
        note_ranges = ["B3:B4", "B6:B6", "B8:B8"],
        table_range = "B63:AM67",
    )
show_table(connection_costs_forecast_step_change_green_energy_system_strength_services)

# ### Step Change/ Green Energy Scenario — Non-REZ connection costs
#
# Table set ranges: title `Connection Costs forecast!B70:B70`; notes `Connection Costs forecast!B3:B4`, `Connection Costs forecast!B6:B6`, `Connection Costs forecast!B8:B8`, `Connection Costs forecast!B75:B77`; table `Connection Costs forecast!B71:AM73`.

connection_costs_forecast_step_change_green_energy_non_rez = parse_table_set(
    "Connection Costs forecast",
    "Step Change/ Green Energy Scenario — Non-REZ connection costs";
    title_range = "B70:B70",
    note_ranges = ["B3:B4", "B6:B6", "B8:B8", "B75:B77"],
    table_range = "B71:AM73",
)
show_table(connection_costs_forecast_step_change_green_energy_non_rez)

# ### Source notes 3
#
# Text source ranges: title `Connection Costs forecast!B75:B75`; notes `Connection Costs forecast!B76:B77`.

connection_costs_forecast_text_03_title =
    read_source_range("Connection Costs forecast", "B75:B75");
connection_costs_forecast_text_03_notes = [
    read_source_range("Connection Costs forecast", cell_range) for cell_range in ["B76:B77"]
];

# ### Progressive Change Scenario — Connection Costs for Wind and Solar
#
# Table set ranges: title `Connection Costs forecast!B81:B81`; notes `Connection Costs forecast!B2:B6`, `Connection Costs forecast!B80:B80`, `Connection Costs forecast!B128:B131`; table `Connection Costs forecast!B82:AM126`.

connection_costs_forecast_progressive_change_wind_and_solar = parse_table_set(
    "Connection Costs forecast",
    "Progressive Change Scenario — Connection Costs for Wind and Solar";
    title_range = "B81:B81",
    note_ranges = ["B2:B6", "B80:B80", "B128:B131"],
    table_range = "B82:AM126",
)
show_table(connection_costs_forecast_progressive_change_wind_and_solar)

# ### Source notes 4
#
# Text source ranges: title `Connection Costs forecast!B128:B128`; notes `Connection Costs forecast!B129:B131`.

connection_costs_forecast_text_04_title =
    read_source_range("Connection Costs forecast", "B128:B128");
connection_costs_forecast_text_04_notes = [
    read_source_range("Connection Costs forecast", cell_range) for
    cell_range in ["B129:B131"]
];

# ### Progressive Change Scenario — System strength services cost options
#
# Table set ranges: title `Connection Costs forecast!B134:B134`; notes `Connection Costs forecast!B3:B4`, `Connection Costs forecast!B6:B6`, `Connection Costs forecast!B80:B80`; table `Connection Costs forecast!B135:AM139`.

connection_costs_forecast_progressive_change_system_strength_services = parse_table_set(
    "Connection Costs forecast",
    "Progressive Change Scenario — System strength services cost options";
    title_range = "B134:B134",
    note_ranges = ["B3:B4", "B6:B6", "B80:B80"],
    table_range = "B135:AM139",
)
show_table(connection_costs_forecast_progressive_change_system_strength_services)

# ### Progressive Change Scenario — Non-REZ connection costs
#
# Table set ranges: title `Connection Costs forecast!B142:B142`; notes `Connection Costs forecast!B3:B4`, `Connection Costs forecast!B6:B6`, `Connection Costs forecast!B80:B80`, `Connection Costs forecast!B147:B149`; table `Connection Costs forecast!B143:AM145`.

connection_costs_forecast_progressive_change_non_rez = parse_table_set(
    "Connection Costs forecast",
    "Progressive Change Scenario — Non-REZ connection costs";
    title_range = "B142:B142",
    note_ranges = ["B3:B4", "B6:B6", "B80:B80", "B147:B149"],
    table_range = "B143:AM145",
)
show_table(connection_costs_forecast_progressive_change_non_rez)

# ### Source notes 5
#
# Text source ranges: title `Connection Costs forecast!B147:B147`; notes `Connection Costs forecast!B148:B149`.

connection_costs_forecast_text_05_title =
    read_source_range("Connection Costs forecast", "B147:B147");
connection_costs_forecast_text_05_notes = [
    read_source_range("Connection Costs forecast", cell_range) for
    cell_range in ["B148:B149"]
];

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
