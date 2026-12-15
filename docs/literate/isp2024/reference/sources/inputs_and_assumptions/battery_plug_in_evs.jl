#src # NOTE: Purpose: Identify the source selection and meaning of the Battery & Plug-in EVs worksheet.
# # 2024 ISP: Battery & Plug-in EVs
#
# ## What this is
#
# `Battery & Plug-in EVs`. Battery and plug-in electric vehicles uptake and energy consumption for driving purposes.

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

# ### Source notes 1
#
# Text source ranges: title `Battery & Plug-in EVs!B2:Q2`; notes `Battery & Plug-in EVs!B3:B4`.

battery_and_plug_in_evs_text_01_title = read_source_range("Battery & Plug-in EVs", "B2:Q2");
battery_and_plug_in_evs_text_01_notes =
    [read_source_range("Battery & Plug-in EVs", cell_range) for cell_range in ["B3:B4"]];

# ### Consultant forecast mapping
#
# Table set ranges: title `Battery & Plug-in EVs!B7:B7`; notes none; table `Battery & Plug-in EVs!B8:E9`.

battery_and_plug_in_evs_consultant_forecast_mapping = parse_table_set(
    "Battery & Plug-in EVs",
    "Consultant forecast mapping";
    title_range = "B7:B7",
    note_ranges = String[],
    table_range = "B8:E9",
)
show_table(battery_and_plug_in_evs_consultant_forecast_mapping)

# ### Aggregated BEV and PHEV (Energy, GWh)
#
# Text source ranges: title `Battery & Plug-in EVs!B11:B11`; notes `Battery & Plug-in EVs!B12:B12`.

battery_and_plug_in_evs_text_02_title =
    read_source_range("Battery & Plug-in EVs", "B11:B11");
battery_and_plug_in_evs_text_02_notes =
    [read_source_range("Battery & Plug-in EVs", cell_range) for cell_range in ["B12:B12"]];

# ### Aggregated BEV and PHEV (Energy, GWh) — Progressive Change
#
# Table set ranges: title `Battery & Plug-in EVs!B14:B14`; notes `Battery & Plug-in EVs!P2:Q2`, `Battery & Plug-in EVs!B3:B4`, `Battery & Plug-in EVs!B11:B12`; table `Battery & Plug-in EVs!B15:AH20`.

battery_and_plug_in_evs_energy_progressive_change = parse_table_set(
    "Battery & Plug-in EVs",
    "Aggregated BEV and PHEV (Energy, GWh) — Progressive Change";
    title_range = "B14:B14",
    note_ranges = ["P2:Q2", "B3:B4", "B11:B12"],
    table_range = "B15:AH20",
)
show_table(battery_and_plug_in_evs_energy_progressive_change)

# ### Aggregated BEV and PHEV (Energy, GWh) — Step Change
#
# Table set ranges: title `Battery & Plug-in EVs!B22:B22`; notes `Battery & Plug-in EVs!P2:Q2`, `Battery & Plug-in EVs!B3:B4`, `Battery & Plug-in EVs!B11:B12`; table `Battery & Plug-in EVs!B23:AH28`.

battery_and_plug_in_evs_energy_step_change = parse_table_set(
    "Battery & Plug-in EVs",
    "Aggregated BEV and PHEV (Energy, GWh) — Step Change";
    title_range = "B22:B22",
    note_ranges = ["P2:Q2", "B3:B4", "B11:B12"],
    table_range = "B23:AH28",
)
show_table(battery_and_plug_in_evs_energy_step_change)

# ### Aggregated BEV and PHEV (Energy, GWh) — Green Energy Exports
#
# Table set ranges: title `Battery & Plug-in EVs!B30:B30`; notes `Battery & Plug-in EVs!P2:Q2`, `Battery & Plug-in EVs!B3:B4`, `Battery & Plug-in EVs!B11:B12`; table `Battery & Plug-in EVs!B31:AH36`.

battery_and_plug_in_evs_energy_green_energy_exports = parse_table_set(
    "Battery & Plug-in EVs",
    "Aggregated BEV and PHEV (Energy, GWh) — Green Energy Exports";
    title_range = "B30:B30",
    note_ranges = ["P2:Q2", "B3:B4", "B11:B12"],
    table_range = "B31:AH36",
)
show_table(battery_and_plug_in_evs_energy_green_energy_exports)

# ### Aggregated BEV and PHEV (Uptake, Number of vehicles)
#
# Text source ranges: title `Battery & Plug-in EVs!B38:B38`; notes `Battery & Plug-in EVs!B39:B39`.

battery_and_plug_in_evs_text_03_title =
    read_source_range("Battery & Plug-in EVs", "B38:B38");
battery_and_plug_in_evs_text_03_notes =
    [read_source_range("Battery & Plug-in EVs", cell_range) for cell_range in ["B39:B39"]];

# ### Aggregated BEV and PHEV (Uptake, Number of vehicles) — Progressive Change
#
# Table set ranges: title `Battery & Plug-in EVs!B41:B41`; notes `Battery & Plug-in EVs!P2:Q2`, `Battery & Plug-in EVs!B3:B4`, `Battery & Plug-in EVs!B38:B39`; table `Battery & Plug-in EVs!B42:AH47`.

battery_and_plug_in_evs_uptake_progressive_change = parse_table_set(
    "Battery & Plug-in EVs",
    "Aggregated BEV and PHEV (Uptake, Number of vehicles) — Progressive Change";
    title_range = "B41:B41",
    note_ranges = ["P2:Q2", "B3:B4", "B38:B39"],
    table_range = "B42:AH47",
)
show_table(battery_and_plug_in_evs_uptake_progressive_change)

# ### Aggregated BEV and PHEV (Uptake, Number of vehicles) — Step Change
#
# Table set ranges: title `Battery & Plug-in EVs!B49:B49`; notes `Battery & Plug-in EVs!P2:Q2`, `Battery & Plug-in EVs!B3:B4`, `Battery & Plug-in EVs!B38:B39`; table `Battery & Plug-in EVs!B50:AH55`.

battery_and_plug_in_evs_uptake_step_change = parse_table_set(
    "Battery & Plug-in EVs",
    "Aggregated BEV and PHEV (Uptake, Number of vehicles) — Step Change";
    title_range = "B49:B49",
    note_ranges = ["P2:Q2", "B3:B4", "B38:B39"],
    table_range = "B50:AH55",
)
show_table(battery_and_plug_in_evs_uptake_step_change)

# ### Aggregated BEV and PHEV (Uptake, Number of vehicles) — Green Energy Exports
#
# Table set ranges: title `Battery & Plug-in EVs!B57:B57`; notes `Battery & Plug-in EVs!P2:Q2`, `Battery & Plug-in EVs!B3:B4`, `Battery & Plug-in EVs!B38:B39`; table `Battery & Plug-in EVs!B58:AH63`.

battery_and_plug_in_evs_uptake_green_energy_exports = parse_table_set(
    "Battery & Plug-in EVs",
    "Aggregated BEV and PHEV (Uptake, Number of vehicles) — Green Energy Exports";
    title_range = "B57:B57",
    note_ranges = ["P2:Q2", "B3:B4", "B38:B39"],
    table_range = "B58:AH63",
)
show_table(battery_and_plug_in_evs_uptake_green_energy_exports)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
