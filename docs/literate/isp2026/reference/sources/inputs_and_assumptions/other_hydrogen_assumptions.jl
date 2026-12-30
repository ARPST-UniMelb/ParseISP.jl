#src # NOTE: Purpose: Identify the source selection and meaning of the Other hydrogen assumptions worksheet.
# # 2026 ISP: Other hydrogen assumptions
#
# ## What this is
#
# The `Other hydrogen assumptions` worksheet gives the heat content of hydrogen, and the electricity use, water cost, and minimum utilisation of electrolysers.
# The electricity for the conversion to ammonia, which AEMO assumes only for exports (`Other hydrogen assumptions!B20`), and the balance of plant (`Other hydrogen assumptions!B33`) are in addition to the electricity that makes the hydrogen.
# The minimum utilisation factor and the balance of plant are fractions although their titles say `%`, so 0.75 is 75% and 0.054 is 5.4%.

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

# ### Hydrogen heat content (GJ/t)
#
# The table is in `Other hydrogen assumptions!B4:C5`, its title is in `B2:C2`, and its notes are in `B3:C3`.


other_hydrogen_assumptions_hydrogen_heat_content = parse_table_set(
    "Other hydrogen assumptions",
    "Hydrogen heat content (GJ/t)";
    title_range = "B2:C2",
    note_ranges = ["B3:C3"],
    table_range = "B4:C5",
)
show_table(other_hydrogen_assumptions_hydrogen_heat_content)

# ### Electrolyser electricity consumption rate (kWh/kg H2) by technology and financial year
#
# The table is in `Other hydrogen assumptions!B9:AF11`, its title is in `B7:AF7`, and its notes are in `B8:AF8`.


other_hydrogen_assumptions_electrolyser_electricity_consumption_rate = parse_table_set(
    "Other hydrogen assumptions",
    "Electrolyser electricity consumption rate (kWh/kg H2) by technology and financial year";
    title_range = "B7:AF7",
    note_ranges = ["B8:AF8"],
    table_range = "B9:AF11",
)
show_table(other_hydrogen_assumptions_electrolyser_electricity_consumption_rate)

# ### Water cost for hydrogen production (\$/MWh of hydrogen production load, real 2025 dollars) by technology and financial year
#
# The table is in `Other hydrogen assumptions!B15:AF17`, its title is in `B13:AF13`, and its notes are in `B14:AF14`.


other_hydrogen_assumptions_water_cost_for_hydrogen_production = parse_table_set(
    "Other hydrogen assumptions",
    "Water cost for hydrogen production (\$/MWh of hydrogen production load, real 2025 dollars) by technology and financial year";
    title_range = "B13:AF13",
    note_ranges = ["B14:AF14"],
    table_range = "B15:AF17",
)
show_table(other_hydrogen_assumptions_water_cost_for_hydrogen_production)

# ### Ammonia-conversion electricity adjustment (kWh/kg H2) by financial year
#
# The table is in `Other hydrogen assumptions!B21:AF22`, its title is in `B19:AF19`, and its notes are in `B20:AF20` and `B23`.


other_hydrogen_assumptions_ammonia_conversion_electricity_adjustment = parse_table_set(
    "Other hydrogen assumptions",
    "Ammonia-conversion electricity adjustment (kWh/kg H2) by financial year";
    title_range = "B19:AF19",
    note_ranges = ["B20:AF20", "B23:B23"],
    table_range = "B21:AF22",
)
show_table(other_hydrogen_assumptions_ammonia_conversion_electricity_adjustment)

# ### Minimum annual electrolyser utilisation factor (%) by financial year
#
# The table is in `Other hydrogen assumptions!B29:AF30`, its title is in `B26:AF26`, and its notes are in `B27:AF28`.


other_hydrogen_assumptions_minimum_annual_electrolyser_utilisation_factor = parse_table_set(
    "Other hydrogen assumptions",
    "Minimum annual electrolyser utilisation factor (%) by financial year";
    title_range = "B26:AF26",
    note_ranges = ["B27:AF28"],
    table_range = "B29:AF30",
)
show_table(other_hydrogen_assumptions_minimum_annual_electrolyser_utilisation_factor)

# ### Electrolyser balance of plant (% of total electrolyser capacity) for domestic- and export-focused electrolysers
#
# The table is in `Other hydrogen assumptions!B34:C35`, its title is in `B32:C32`, and its notes are in `B33:C33`.


other_hydrogen_assumptions_electrolyser_balance_of_plant = parse_table_set(
    "Other hydrogen assumptions",
    "Electrolyser balance of plant (% of total electrolyser capacity) for domestic- and export-focused electrolysers";
    title_range = "B32:C32",
    note_ranges = ["B33:C33"],
    table_range = "B34:C35",
)
show_table(other_hydrogen_assumptions_electrolyser_balance_of_plant)


# ## How ParseISP uses it
#
# ParseISP uses the `Alkaline Electrolyser (AE)` electricity consumption rate to convert hydrogen demand to MWh in `Electrolyser_energy_sched`.
# It multiplies the flexible electrolyser capacity in each renewable energy zone by the balance-of-plant share to get the baseload in MW in `Electrolyser_load_sched` ([Electrolysers and arc furnaces](../../../../../editions/output-data-model.md#Electrolysers-and-arc-furnaces)).
#
# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
