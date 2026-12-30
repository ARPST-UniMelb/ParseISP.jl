#src # NOTE: Purpose: Identify the source selection and meaning of the Generator Reliability Settings worksheet.
# # 2024 ISP: Generator Reliability Settings
#
# ## What this is
#
# The `Generator Reliability Settings` worksheet gives how much of the time generators and batteries have unplanned outages, how long a repair takes, and how much capacity is lost in a partial outage.
# Full outages of more than five months are in a separate table, and the other rates do not include them.
# The rates of existing generators are averages for each technology, so one station can differ from them (`Generator Reliability Settings!B4`).
# The outage rates and derating factors of existing generators are fractions although the headers say `%`, so 0.0775 is 7.75%, but the outage rates of new entrants are percentages.
# Solar PV and wind have no outage rate, because their generation profiles include the outages (`Generator Reliability Settings!I45`).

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

# ### Existing long-duration outages
#
# The table is in `Generator Reliability Settings!B10:D14`, its title is in `B9:D9`, and its notes are in `B3:B5`.

generator_reliability_settings_existing_long_duration_outages = parse_table_set(
    "Generator Reliability Settings",
    "existing long-duration outages";
    title_range = "B9:D9",
    note_ranges = ["B3:B5"],
    table_range = "B10:D14",
)
show_table(generator_reliability_settings_existing_long_duration_outages)

# ### Existing generator outages
#
# The table is in `Generator Reliability Settings!B19:G28`, its title is in `B18:G18`, and its notes are in `B29:G36`.

generator_reliability_settings_existing_generator_outages = parse_table_set(
    "Generator Reliability Settings",
    "existing generator outages";
    title_range = "B18:G18",
    note_ranges = ["B29:G36"],
    table_range = "B19:G28",
    header_rows = 2,
)
show_table(generator_reliability_settings_existing_generator_outages)

# ### New entrant outages
#
# The table is in `Generator Reliability Settings!I19:N40`, its title is in `I18:N18`, and its notes are in `I41:N46`.

generator_reliability_settings_new_entrant_outages = parse_table_set(
    "Generator Reliability Settings",
    "new entrant outages";
    title_range = "I18:N18",
    note_ranges = ["I41:N46"],
    table_range = "I19:N40",
    header_rows = 2,
)
show_table(generator_reliability_settings_new_entrant_outages)

# ### Outage rate projections — Existing generators Full Outage Rate Forecast (%)
#
# The table is in `Generator Reliability Settings!B51:L56`, its title is in `B50`, and its notes are in `B6` and `B48`.

generator_reliability_settings_full_outage_rate_forecast = parse_table_set(
    "Generator Reliability Settings",
    "Outage rate projections — Existing generators Full Outage Rate Forecast (%)";
    title_range = "B50:B50",
    note_ranges = ["B6:B6", "B48:B48"],
    table_range = "B51:L56",
)
show_table(generator_reliability_settings_full_outage_rate_forecast)

# ### Outage rate projections — Existing generators Partial Outage Rate Forecast (%)
#
# The table is in `Generator Reliability Settings!B59:L64`, its title is in `B58`, and its notes are in `B6` and `B48`.

generator_reliability_settings_partial_outage_rate_forecast = parse_table_set(
    "Generator Reliability Settings",
    "Outage rate projections — Existing generators Partial Outage Rate Forecast (%)";
    title_range = "B58:B58",
    note_ranges = ["B6:B6", "B48:B48"],
    table_range = "B59:L64",
)
show_table(generator_reliability_settings_partial_outage_rate_forecast)

# ## How ParseISP uses it
#
# ParseISP writes the outage rates and the derating factor to `Generator.fullout`, `Generator.partialout`, and `Generator.derate`, and the repair times to `Generator.mttrfull` and `Generator.mttrpart`.
# Existing and planned thermal and hydro generators have the rates of FY2023–24, and new thermal units have the new-entrant rates.
# `Kogan Gas` and `SA Hydrogen Turbine` also have a new-entrant rate, the one for hydrogen-based gas turbines (`Generator Reliability Settings!I46`).
# In `ESS.fullout` and `ESS.mttrfull`, all large-scale batteries and pumped hydro have the new-entrant rates, including the existing ones.
# [Fuel prices and outage rates](../../../../../editions/isp2024.md#Fuel-prices-and-outage-rates) explains what these rates leave out.

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
