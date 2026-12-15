#src # NOTE: Purpose: Identify the source selection and meaning of the Distribution network worksheet.
# # 2026 ISP: Distribution network
#
# ## What this is
#
# `Distribution network`. Inputs used to model distribution network opportunities to facilitate aggregate operation of consumer energy resources and other distributed resources.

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
# Table set ranges: title `Distribution network!B11:G11`; notes `Distribution network!B7:B9`, `Distribution network!B12:G16`; table `Distribution network!B18:G38`.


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
# Table set ranges: title `Distribution network!B40:H40`; notes `Distribution network!B41:H41`; table `Distribution network!B43:H57`.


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
# Table set ranges: title `Distribution network!B59:AZ59`; notes `Distribution network!B60:AZ62`, `Distribution network!B64:AZ64`; table `Distribution network!B65:AZ1433`.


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
