#src # NOTE: Purpose: Identify the source selection and meaning of the Renewable energy zones worksheet.
# # 2026 ISP: Renewable energy zones
#
# ## What this is
#
# The `Renewable energy zones` worksheet lists the renewable energy zones (REZs) that AEMO considers for new wind and solar farms, with the subregion of each one.
# V3 and V4 are both called `Western Victoria`, so only the ID distinguishes them.
# AEMO's Core outlook and [`Build limits - REZs`](build-limits-rezs.md) divide two zones: Q8 into Q8a, Q8b, and Q8c, and N9 into N9a and N9b.
# The Victorian zones follow the 2025 Victorian Transmission Plan, and the five zones that the Victorian Government declared in May 2026 differ slightly (`Renewable energy zones!B59`).
# The workbook also contains a map of the REZs, and AEMO publishes the REZ boundaries as a KMZ file (`Renewable energy zones!B4`).
# [Renewable energy zones](../../../../shared/source-material/renewable-energy-zones.md) explains what a REZ is and lists the other worksheets about REZs.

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
# The table is in `Renewable energy zones!B6:E53`, its title is in `B3:E3`, and its notes are in `B4:E4`.


renewable_energy_zones_candidate_renewable_energy_zones = parse_table_set(
    "Renewable energy zones",
    "Candidate renewable energy zones";
    title_range = "B3:E3",
    note_ranges = ["B4:E4"],
    table_range = "B6:E53",
)
show_table(renewable_energy_zones_candidate_renewable_energy_zones)

# ## How ParseISP uses it
#
# ParseISP uses the ISP subregion of each zone to choose the weather traces for the `Generator` rows `LSPV_<subregion>` and `WIND_<subregion>`.
# In `Generator_pmax_sched`, the trace of a zone applies to the capacity that AEMO's Core outlook has in that zone, except for named farms, which have their own traces.
# The worksheet lists N9 in CNSW, but ParseISP assigns N9b to SNW, where AEMO connects it (`Build limits - REZs!Q29`).
# With [`spatial_resolution = :rez`](../../../../../api.md#REZ-resolution), each zone has its own rows, and `Generator.id_rez` and `ESS.id_rez` give its ID.

# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
