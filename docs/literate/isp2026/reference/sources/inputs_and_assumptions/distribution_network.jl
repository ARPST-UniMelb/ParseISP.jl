#src # NOTE: Purpose: Identify the source selection and meaning of the Distribution network worksheet.
# # 2026 ISP: Distribution network
#
# ## What this is
#
# The `Distribution network` worksheet gives the limits and costs that AEMO's model uses for solar and batteries in the distribution network.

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

# ### Mid-scale generation and storage build limits (MW)
#
# Mid-scale projects are solar farms and batteries of 5 MW to 30 MW (`Distribution network!B8`).
# Their build limits are in addition to the solar and batteries in AEMO's forecasts (`Distribution network!B14`).
# The connections pipeline is 0 in every row, so AEMO's model allows no mid-scale project before 1 July 2030.
#
# The table is in `Distribution network!B18:G38`, its title is in `B11:G11`, and its notes are in `B7:B9` and `B12:G16`.


distribution_network_mid_scale_generation_and_storage_build_limits = parse_table_set(
    "Distribution network",
    "Mid-scale generation and storage build limits (MW)";
    title_range = "B11:G11",
    note_ranges = ["B7:B9", "B12:G16"],
    table_range = "B18:G38",
    header_rows = 2,
)
show_table(distribution_network_mid_scale_generation_and_storage_build_limits)

# ### Distribution CER augmentation tranche costs
#
# The table gives the cost of network upgrades that let consumer energy resources (CER), such as rooftop PV and customer batteries, export more.
# `Tranche upper range (MW)` is a running total, so voltage management in Ausgrid's network adds 7,890 − 4,760 = 3,130 MW ([2026 ISP Appendix A9, p. 32](../../../../../../../data/ISP26/pisp-reports/a9-demand-side-factors-statement.pdf#page=32)).
# The costs are in 2024 dollars, and [`Distribution cost forecasts`](distribution-cost-forecasts.md) gives them in 2025 dollars (`Distribution network!B41`).
#
# The table is in `Distribution network!B43:H57`, its title is in `B40:H40`, and its notes are in `B41:H41`.


distribution_network_distribution_cer_augmentation_tranche_costs = parse_table_set(
    "Distribution network",
    "Distribution CER augmentation tranche costs";
    title_range = "B40:H40",
    note_ranges = ["B41:H41"],
    table_range = "B43:H57",
    header_rows = 2,
)
show_table(distribution_network_distribution_cer_augmentation_tranche_costs)

# ### Average CER generation-limit time-of-day profile
#
# Each value is an average over all days of the financial year, and AEMO's model has a limit for each half-hour in its [`dnsp` traces](../../../../../editions/trace-coverage.md).
# A low limit at night does not mean that the network is full, because "CER generation in any interval is limited to the total amount of possible CER generation in the interval, less any curtailment occurring due to distribution network limitations" ([2026 ISP Appendix A9, p. 34](../../../../../../../data/ISP26/pisp-reports/a9-demand-side-factors-statement.pdf#page=34)).
# In South Australia, the limits of FY2036–37 are higher at night than at midday in Slower Growth and Accelerated Transition, and in no other year.
#
# The table is in `Distribution network!B65:AZ1433`, its title is in `B59:AZ59`, and its notes are in `B60:AZ62` and `B64:AZ64`.


distribution_network_average_cer_generation_limit_time_of_day_profile = parse_table_set(
    "Distribution network",
    "Average CER generation-limit time-of-day profile";
    title_range = "B59:AZ59",
    note_ranges = ["B60:AZ62", "B64:AZ64"],
    table_range = "B65:AZ1433",
)
show_table(distribution_network_average_cer_generation_limit_time_of_day_profile)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
