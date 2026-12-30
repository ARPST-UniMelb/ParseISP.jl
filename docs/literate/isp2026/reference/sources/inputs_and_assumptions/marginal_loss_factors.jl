#src # NOTE: Purpose: Identify the source selection and meaning of the Marginal Loss Factors worksheet.
# # 2026 ISP: Marginal Loss Factors
#
# ## What this is
#
# The `Marginal Loss Factors` worksheet gives the marginal loss factor (MLF) of each generator, storage unit, and new electrolyser.
# The price at a connection point is the regional price multiplied by its MLF ([2025 IASR, p. 195](../../../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=195)).
# The factors are an input of AEMO's capacity outlook model ([2025 ISP Methodology, p. 31](../../../../../../../data/ISP26/pisp-reports/2025-isp-methodology.pdf#page=31)), although a note says that they affect only the short-term dispatch modelling (`Marginal Loss Factors!B3`).
# Existing generators have the factors of FY2024–25 (`Marginal Loss Factors!B5`).
# Planned and new units have the factor of a nearby connection point, or 1 where AEMO found none (`Marginal Loss Factors!B740`).
# A storage unit has one factor for charging and discharging (`Marginal Loss Factors!B741`).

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

# ### Existing generator marginal loss factors
#
# The table is in `Marginal Loss Factors!B12:G738`, its title is in `B10:G10`, and its notes are in `B3:B4`, `B5`, `B6`, `B8`, `G12`, and `B739:G748`.


marginal_loss_factors_existing_generator_marginal_loss_factors = parse_table_set(
    "Marginal Loss Factors",
    "Existing generator marginal loss factors";
    title_range = "B10:G10",
    note_ranges = ["B3:B4", "B5:B5", "B6:B6", "B8:B8", "G12:G12", "B739:G748"],
    table_range = "B12:G738",
)
show_table(marginal_loss_factors_existing_generator_marginal_loss_factors)

# ### New entrant generator marginal loss factors
#
# The table is in `Marginal Loss Factors!I12:M536`, its title is in `I10:M10`, and its notes are in `B3:B4` and `B7`.


marginal_loss_factors_new_entrant_generator_marginal_loss_factors = parse_table_set(
    "Marginal Loss Factors",
    "New entrant generator marginal loss factors";
    title_range = "I10:M10",
    note_ranges = ["B3:B4", "B7:B7"],
    table_range = "I12:M536",
)
show_table(marginal_loss_factors_new_entrant_generator_marginal_loss_factors)

# ### New entrant electrolyser marginal loss factors
#
# The table is in `Marginal Loss Factors!O12:S161`, its title is in `O10:S10`, and its notes are in `B3:B4`.


marginal_loss_factors_new_entrant_electrolyser_marginal_loss_factors = parse_table_set(
    "Marginal Loss Factors",
    "New entrant electrolyser marginal loss factors";
    title_range = "O10:S10",
    note_ranges = ["B3:B4"],
    table_range = "O12:S161",
)
show_table(marginal_loss_factors_new_entrant_electrolyser_marginal_loss_factors)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
