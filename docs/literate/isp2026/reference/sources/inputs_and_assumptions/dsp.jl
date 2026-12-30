#src # NOTE: Purpose: Identify the source selection and meaning of the DSP worksheet.
# # 2026 ISP: DSP
#
# ## What this is
#
# The `DSP` worksheet gives AEMO's forecast of demand-side participation (DSP), the demand reduction that AEMO expects from consumers when prices are high or reserves are low.
# Each value is a total, so a price band includes the bands below it, and `Reliability Response` includes all price bands (`DSP!B3` and `B4`).
# AEMO's maximum demand forecast is before this reduction (`DSP!B3`).
# The summer table labels the columns by financial year and the winter table by calendar year.
# The forecast leaves out the NSW Peak Demand Reduction Scheme, because the scheme no longer reduces demand in response to high prices or low reserves.
# AEMO includes the scheme's effect in the demand forecast instead (`DSP!B5`).
# [Demand-side participation](../../../../shared/source-material/demand-side-participation.md) explains the subject and how ParseISP uses it.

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

# ### Summer demand-side participation
#
# The table is in `DSP!B9:AI84`, and its title is in `B7:AI7`.


dsp_summer_demand_side_participation = parse_table_set(
    "DSP",
    "Summer demand-side participation";
    title_range = "B7:AI7",
    note_ranges = String[],
    table_range = "B9:AI84",
)
show_table(dsp_summer_demand_side_participation)

# ### Winter demand-side participation
#
# The table is in `DSP!B89:AI164`, and its title is in `B87:AI87`.


dsp_winter_demand_side_participation = parse_table_set(
    "DSP",
    "Winter demand-side participation";
    title_range = "B87:AI87",
    note_ranges = String[],
    table_range = "B89:AI164",
)
show_table(dsp_winter_demand_side_participation)

# ## How ParseISP uses it
#
# The price bands `$300-$500`, `$500-$7500`, and `$7500+` are the `DSP_BAND1` to `DSP_BAND3` rows of `DER`, and `Reliability Response` is the `DSP_BANDRR` row.
# ParseISP subtracts the total of the band below, so `DER_pred_sched` gives only the MW that each band adds.
# [Demand-side participation price bands](../../../../../editions/isp2026-der.md#Demand-side-participation-price-bands) shows this calculation and gives the price of each band in `DER.cost_red`.

# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
