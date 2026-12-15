#src # NOTE: Purpose: Identify the source selection and meaning of the Renewable energy zones worksheet.
# # 2026 ISP: Renewable energy zones
#
# ## What this is
#
# `Renewable energy zones`. Renewable energy zones.
# [Renewable energy zones](../../../../shared/source-material/renewable-energy-zones.md) explains the subject and how ParseISP uses it.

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

# ### Candidate renewable energy zones
#
# Lists candidate REZ identifiers, names, NEM regions, and ISP sub-regions.
#
# Table set ranges: title `Renewable energy zones!B3:E3`; notes `Renewable energy zones!B4:E4`; table `Renewable energy zones!B6:E53`.


renewable_energy_zones_candidate_renewable_energy_zones = parse_table_set(
    "Renewable energy zones",
    "Candidate renewable energy zones";
    title_range = "B3:E3",
    note_ranges = ["B4:E4"],
    table_range = "B6:E53",
)
show_table(renewable_energy_zones_candidate_renewable_energy_zones)

# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
