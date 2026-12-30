#src # NOTE: Purpose: Identify the source selection and meaning of the Marginal Loss Factors worksheet.
# # 2024 ISP: Marginal Loss Factors
#
# ## What this is
#
# The `Marginal Loss Factors` worksheet gives the marginal loss factor (MLF) of each generator and battery.
# The price at a connection point is the regional price multiplied by its MLF ([2023 IASR, p. 152](../../../../../../../data/ISP24/pisp-reports/2023-inputs-assumptions-and-scenarios-report.pdf#page=152)).
# The factors are an input of AEMO's capacity outlook model ([2023 ISP Methodology, p. 31](../../../../../../../data/ISP24/pisp-reports/2023-isp-methodology.pdf#page=31)), although a note says that they affect only the short-term dispatch modelling (`Marginal Loss Factors!B3`).
# Existing generators have the factors of FY2023–24 (`Marginal Loss Factors!B4`).
# Planned and new generators have the factor of a nearby connection point, or 1 where AEMO found none (`Marginal Loss Factors!E36`).
# A battery has one factor for charging and discharging (`Marginal Loss Factors!Q63`).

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

# ### Existing generators
#
# The table is in `Marginal Loss Factors!B8:C260`, its title is in `B7:C7`, and its notes are in `B3` and `B4`.

marginal_loss_factors_existing_generators = parse_table_set(
    "Marginal Loss Factors",
    "existing generators";
    title_range = "B7:C7",
    note_ranges = ["B3:B3", "B4:B4"],
    table_range = "B8:C260",
)
show_table(marginal_loss_factors_existing_generators)

# ### Committed projects
#
# The table is in `Marginal Loss Factors!E8:G35`, its title is in `E7:G7`, and its notes are in `B3` and `E36:G37`.

marginal_loss_factors_committed_projects = parse_table_set(
    "Marginal Loss Factors",
    "committed projects";
    title_range = "E7:G7",
    note_ranges = ["B3:B3", "E36:G37"],
    table_range = "E8:G35",
)
show_table(marginal_loss_factors_committed_projects)

# ### Generic new entrants
#
# The table is in `Marginal Loss Factors!I8:K103`, its title is in `I7:K7`, and its notes are in `B3` and `I104:K104`.

marginal_loss_factors_generic_new_entrants = parse_table_set(
    "Marginal Loss Factors",
    "generic new entrants";
    title_range = "I7:K7",
    note_ranges = ["B3:B3", "I104:K104"],
    table_range = "I8:K103",
)
show_table(marginal_loss_factors_generic_new_entrants)

# ### Anticipated projects
#
# The table is in `Marginal Loss Factors!M8:O24`, its title is in `M7:O7`, and its notes are in `B3`.

marginal_loss_factors_anticipated_projects = parse_table_set(
    "Marginal Loss Factors",
    "anticipated projects";
    title_range = "M7:O7",
    note_ranges = ["B3:B3"],
    table_range = "M8:O24",
)
show_table(marginal_loss_factors_anticipated_projects)

# ### Batteries
#
# The table is in `Marginal Loss Factors!Q8:S62`, its title is in `Q7:S7`, and its notes are in `B3` and `Q63:S63`.

marginal_loss_factors_batteries = parse_table_set(
    "Marginal Loss Factors",
    "batteries";
    title_range = "Q7:S7",
    note_ranges = ["B3:B3", "Q63:S63"],
    table_range = "Q8:S62",
)
show_table(marginal_loss_factors_batteries)

# ### Additional projects
#
# The table is in `Marginal Loss Factors!U8:X21`, its title is in `U7:X7`, and its notes are in `B3` and `U22:X22`.

marginal_loss_factors_additional_projects = parse_table_set(
    "Marginal Loss Factors",
    "additional projects";
    title_range = "U7:X7",
    note_ranges = ["B3:B3", "U22:X22"],
    table_range = "U8:X21",
)
show_table(marginal_loss_factors_additional_projects)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
