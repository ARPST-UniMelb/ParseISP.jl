#src # NOTE: Purpose: Identify the source selection and meaning of the Generator Reliability Settings worksheet.
# # 2024 ISP: Generator Reliability Settings
#
# ## What this is
#
# `Generator Reliability Settings`. Defines a generators' unplanned outage rate, mean time to repair after an outage, and the derating experienced during a partial outage.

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
# Text source ranges: title `Generator Reliability Settings!B2:C2`; notes `Generator Reliability Settings!B3:B7`.

generator_reliability_settings_overview_title =
    read_source_range("Generator Reliability Settings", "B2:C2");
generator_reliability_settings_overview_notes = [
    read_source_range("Generator Reliability Settings", cell_range) for
    cell_range in ["B3:B7"]
];

# ### Existing long-duration outages
#
# Table set ranges: title `Generator Reliability Settings!B9:D9`; notes `Generator Reliability Settings!B3:B5`; table `Generator Reliability Settings!B10:D14`.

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
# Table set ranges: title `Generator Reliability Settings!B18:G18`; notes `Generator Reliability Settings!B29:G36`; table `Generator Reliability Settings!B19:G28`.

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
# Table set ranges: title `Generator Reliability Settings!I18:N18`; notes `Generator Reliability Settings!I41:N46`; table `Generator Reliability Settings!I19:N40`.

generator_reliability_settings_new_entrant_outages = parse_table_set(
    "Generator Reliability Settings",
    "new entrant outages";
    title_range = "I18:N18",
    note_ranges = ["I41:N46"],
    table_range = "I19:N40",
    header_rows = 2,
)
show_table(generator_reliability_settings_new_entrant_outages)

# ### Forecast full outage rates
#
# Text source ranges: title `Generator Reliability Settings!B48:B48`; notes none.

generator_reliability_settings_forecast_full_outage_rates_title =
    read_source_range("Generator Reliability Settings", "B48:B48");

# ### Outage rate projections — Existing generators Full Outage Rate Forecast (%)
#
# Table set ranges: title `Generator Reliability Settings!B50:B50`; notes `Generator Reliability Settings!B6:B6`, `Generator Reliability Settings!B48:B48`; table `Generator Reliability Settings!B51:L56`.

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
# Table set ranges: title `Generator Reliability Settings!B58:B58`; notes `Generator Reliability Settings!B6:B6`, `Generator Reliability Settings!B48:B48`; table `Generator Reliability Settings!B59:L64`.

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
# `static`. Read by `existing_generator_reliability`, `new_generator_reliability`.

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
