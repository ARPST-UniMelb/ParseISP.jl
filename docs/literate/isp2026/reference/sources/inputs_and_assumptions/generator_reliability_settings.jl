#src # NOTE: Purpose: Identify the source selection and meaning of the Generator Reliability Settings worksheet.
# # 2026 ISP: Generator Reliability Settings
#
# ## What this is
#
# The `Generator Reliability Settings` worksheet gives how much of the time generators and batteries have unplanned outages, how long a repair takes, and how much capacity is lost in a partial outage.
# Full outages of more than five months are in a separate table, and the other rates do not include them (`Generator Reliability Settings!B21`).
# The rates of existing generators are averages for each technology, so one station can differ from them (`Generator Reliability Settings!B4`).
# From FY2028–29, brown and black coal have the same average, because few plants remain and AEMO protects their data (`Generator Reliability Settings!B59`).
# All outage rates and derating factors are fractions although the headers say `%`, so 0.0533 is 5.33%.
# Solar PV and wind have no outage rate, because their generation profiles include the outages (`Generator Reliability Settings!B88`).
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
# The table is in `Generator Reliability Settings!B10:M16`, and its title is in `B9:M9`.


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
# The table is in `Generator Reliability Settings!B22:M57`, its title is in `B21:M21`, and its notes are in `B58:M60`.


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
# The table is in `Generator Reliability Settings!B63:H84`, its title is in `B62:H62`, and its notes are in `B85:H90`.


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
# ParseISP writes the outage rates and the derating factor to `Generator.fullout`, `Generator.partialout`, and `Generator.derate`, and the repair times to `Generator.mttrfull` and `Generator.mttrpart`.
# Existing and planned thermal and hydro generators have the rates of FY2025–26, and new thermal units have the new-entrant rates.
# In `ESS.fullout` and `ESS.mttrfull`, existing and planned pumped hydro has the `Hydro` rates of FY2025–26.
# New pumped hydro and all large-scale batteries, including the existing ones, have the new-entrant rates.
# [Outages](../../../../../assumptions.md#Outages) explains what one set of rates for all years leaves out.

# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
