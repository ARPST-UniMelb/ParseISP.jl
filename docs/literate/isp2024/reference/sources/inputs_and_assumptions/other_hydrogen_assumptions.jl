#src # NOTE: Purpose: Identify the source selection and meaning of the Other hydrogen assumptions worksheet.
# # 2024 ISP: Other hydrogen assumptions
#
# ## What this is
#
# The `Other hydrogen assumptions` worksheet gives the heat content of hydrogen, and the electricity use, lead time, and life of electrolysers.
# The electricity for the conversion to ammonia, which AEMO assumes only for exports (`Other hydrogen assumptions!B14`), and the baseload (`Other hydrogen assumptions!B20`) are in addition to the electricity that makes the hydrogen.
# The baseload is a fraction although its title says `%`, so 0.045 is 4.5%.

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

# ### Hydrogen heat content
#
# The table is in `Other hydrogen assumptions!B5:C6`, its title is in `B3`, and its notes are in `B4`.

other_hydrogen_assumptions_hydrogen_heat_content = parse_table_set(
    "Other hydrogen assumptions",
    "hydrogen heat content";
    title_range = "B3:B3",
    note_ranges = ["B4:B4"],
    table_range = "B5:C6",
)
show_table(other_hydrogen_assumptions_hydrogen_heat_content)

# ### Electrolysers electricity consumption rate (kWh/kg H2)
#
# The table is in `Other hydrogen assumptions!B10:AH11`, its title is in `B8`, and its notes are in `B9`.

other_hydrogen_assumptions_electrolyser_electricity_consumption_rate = parse_table_set(
    "Other hydrogen assumptions",
    "electrolysers electricity consumption rate (kWh/kg H2)";
    title_range = "B8:B8",
    note_ranges = ["B9:B9"],
    table_range = "B10:AH11",
)
show_table(other_hydrogen_assumptions_electrolyser_electricity_consumption_rate)

# ### Electricity consumption rate adjustments to include conversion to ammonia (kWh/kg H2)
#
# The table is in `Other hydrogen assumptions!B15:AH16`, its title is in `B13`, and its notes are in `B14` and `B17`.

other_hydrogen_assumptions_ammonia_conversion_electricity_adjustment = parse_table_set(
    "Other hydrogen assumptions",
    "electricity consumption rate adjustments to include conversion to ammonia (kWh/kg H2)";
    title_range = "B13:B13",
    note_ranges = ["B14:B14", "B17:B17"],
    table_range = "B15:AH16",
)
show_table(other_hydrogen_assumptions_ammonia_conversion_electricity_adjustment)

# ### Electrolysers baseload (%) by domestic and export applications
#
# The table is in `Other hydrogen assumptions!B21:C23`, its title is in `B19`, and its notes are in `B20`.

other_hydrogen_assumptions_electrolyser_baseload_by_application = parse_table_set(
    "Other hydrogen assumptions",
    "electrolysers baseload (%) by domestic and export applications";
    title_range = "B19:B19",
    note_ranges = ["B20:B20"],
    table_range = "B21:C23",
)
show_table(other_hydrogen_assumptions_electrolyser_baseload_by_application)

# ### PEM Electrolyser technical parameters
#
# The table is in `Other hydrogen assumptions!B27:H28`, its title is in `B25`, and its notes are in `B26` and `B29:B35`.

other_hydrogen_assumptions_pem_electrolyser_technical_parameters = parse_table_set(
    "Other hydrogen assumptions",
    "PEM Electrolyser technical parameters";
    title_range = "B25:B25",
    note_ranges = ["B26:B26", "B29:B35"],
    table_range = "B27:H28",
)
show_table(other_hydrogen_assumptions_pem_electrolyser_technical_parameters)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
