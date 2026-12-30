#src # NOTE: Purpose: Identify the source selection and meaning of the Renewable Energy Zones worksheet.
# # 2024 ISP: Renewable Energy Zones
#
# ## What this is
#
# The `Renewable Energy Zones` worksheet lists the renewable energy zones (REZs) that AEMO considers for new wind and solar farms, with the subregion and the cost zone of each one.
# The cost zone selects the factor in [Locational Cost Factors](locational-cost-factors.md) that multiplies the build cost.
# The digit after a cost zone is the number of a note (`Renewable Energy Zones!B53:B59`), so `Low1` is the cost zone `Low`.
# Offshore zones have the cost zone `Low`, because their build cost is already for an offshore place (`Renewable Energy Zones!B58`).
# The workbook also contains maps of the REZs and of the cost zones, and AEMO publishes the REZ boundaries as a KMZ file (`Renewable Energy Zones!B5`).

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

# ### Candidate renewable energy zones
#
# The table is in `Renewable Energy Zones!B7:G50`, its title is in `B2`, and its notes are in `B3:B5`.

renewable_energy_zones_candidate_renewable_energy_zones = parse_table_set(
    "Renewable Energy Zones",
    "candidate renewable energy zones";
    title_range = "B2:B2",
    note_ranges = ["B3:B5"],
    table_range = "B7:G50",
)
show_table(renewable_energy_zones_candidate_renewable_energy_zones)

# ## How ParseISP uses it
#
# ParseISP uses the ISP subregion of each zone to choose the weather traces for the `Generator` rows `LSPV_<subregion>` and `WIND_<subregion>`.
# In `Generator_pmax_sched`, the trace of a zone applies to the capacity that AEMO's Core outlook has in that zone, except for named farms, which have their own traces.

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
