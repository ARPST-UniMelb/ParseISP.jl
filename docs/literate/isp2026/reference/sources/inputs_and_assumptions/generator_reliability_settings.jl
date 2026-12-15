#src # NOTE: Purpose: Identify the source selection and meaning of the Generator Reliability Settings worksheet.
# # 2026 ISP: Generator Reliability Settings
#
# ## What this is
#
# `Generator Reliability Settings`. Defines a generators' unplanned outage rate, mean time to repair after an outage, and the derating experienced during a partial outage.
# [Generator reliability and retirement](../../../../shared/source-material/generator-reliability-and-retirement.md) explains the subject and how ParseISP uses it.

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd()) #hide
download_root = joinpath(working_directory, "data", "ISP26", "pisp-downloads") #hide
if !isdefined(Main, :WorkbookDocs) #hide
    Base.include(Main, joinpath(working_directory, "docs", "workbook_helpers.jl")) #hide
end #hide
using Main.WorkbookDocs #hide
workbook_path = #hide
    joinpath(download_root, "2026-isp-inputs-and-assumptions-workbook.xlsm") #hide
isfile(workbook_path) || error("2026 ISP inputs workbook not found: $workbook_path") #hide
ensure_workbook!(workbook_path) #hide

# ## How it is read

# ### Existing generator long-duration outages
#
# Table set ranges: title `Generator Reliability Settings!B9:M9`; notes none; table `Generator Reliability Settings!B10:M16`.


generator_reliability_settings_existing_generator_long_duration_outages = parse_table_set(
    "Generator Reliability Settings",
    "Existing generator long-duration outages";
    title_range = "B9:M9",
    note_ranges = String[],
    table_range = "B10:M16",
)
show_table(generator_reliability_settings_existing_generator_long_duration_outages)

# ### Existing generator outage rates and MTTR
#
# Table set ranges: title `Generator Reliability Settings!B21:M21`; notes `Generator Reliability Settings!B58:M60`; table `Generator Reliability Settings!B22:M57`.


generator_reliability_settings_existing_generator_outage_rates_and_mttr = parse_table_set(
    "Generator Reliability Settings",
    "Existing generator outage rates and MTTR";
    title_range = "B21:M21",
    note_ranges = ["B58:M60"],
    table_range = "B22:M57",
)
show_table(generator_reliability_settings_existing_generator_outage_rates_and_mttr)

# ### New entrant reliability settings
#
# Table set ranges: title `Generator Reliability Settings!B62:H62`; notes `Generator Reliability Settings!B85:H90`; table `Generator Reliability Settings!B63:H84`.


generator_reliability_settings_new_entrant_reliability_settings = parse_table_set(
    "Generator Reliability Settings",
    "New entrant reliability settings";
    title_range = "B62:H62",
    note_ranges = ["B85:H90"],
    table_range = "B63:H84",
)
show_table(generator_reliability_settings_new_entrant_reliability_settings)

# ## How ParseISP uses it
#
# `static`. Read by `read_isp2026_generator_reliability_outage_rates`, `read_isp2026_generator_reliability_new_entrants`.

# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
