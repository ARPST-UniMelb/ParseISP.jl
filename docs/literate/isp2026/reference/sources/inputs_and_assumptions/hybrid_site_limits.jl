#src # NOTE: Purpose: Identify the source selection and meaning of the Hybrid site limits worksheet.
# # 2026 ISP: Hybrid site limits
#
# ## What this is
#
# The `Hybrid site limits` worksheet gives the maximum output of each site where a solar or wind farm and its batteries have one connection to the grid.
# The limit is for the whole site, so the rows of a farm and its batteries repeat one limit, and adding them counts it more than once.
# In AEMO's model, the output of the farm plus the discharge of the batteries minus their charging stays within the limit in every interval.
# At Goulburn River, for example, a solar farm of 588 MW and a battery of 49.8 MW ([`Maximum capacity`](maximum-capacity.md)) share a connection of 450 MW.
# Each farm and each battery also has its own limit in [`Seasonal ratings`](seasonal-ratings.md) (`Hybrid site limits!B6`).
# [Demand and distributed resources](../../../../shared/source-material/demand-and-distributed-resources.md) describes rooftop PV and customer batteries.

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

# ### Hybrid-site limits
#
# The table is in `Hybrid site limits!B9:G67`, and its title is in `B8:G8`.


hybrid_site_limits_hybrid_site_limits = parse_table_set(
    "Hybrid site limits",
    "Hybrid-site limits";
    title_range = "B8:G8",
    note_ranges = String[],
    table_range = "B9:G67",
)
show_table(hybrid_site_limits_hybrid_site_limits)

# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
