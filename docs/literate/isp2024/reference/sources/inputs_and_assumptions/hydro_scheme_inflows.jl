#src # NOTE: Purpose: Identify the source selection and meaning of the Hydro Scheme Inflows worksheet.
# # 2024 ISP: Hydro Scheme Inflows
#
# ## What this is
#
# The `Hydro Scheme Inflows` worksheet gives the monthly storage inflows of hydro schemes, in GWh.
# The Queensland and Victorian schemes have long-term historical inflows (`Hydro Scheme Inflows!B5`), which do not change with the reference year.
# The Snowy inflows are AEMO's interpretation of public data and can differ from the confidential data in AEMO's modelling (`Hydro Scheme Inflows!B32`).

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

# ### Hydroelectric Storage Inflows (GWh) — Queensland and Victoria schemes
#
# The table is in `Hydro Scheme Inflows!B6:O11`, its title is in `B4`, and its notes are in `B2` and `B5`.

hydro_scheme_inflows_queensland_and_victoria_schemes = parse_table_set(
    "Hydro Scheme Inflows",
    "Hydroelectric Storage Inflows (GWh) — Queensland and Victoria schemes";
    title_range = "B4:B4",
    note_ranges = ["B2:B2", "B5:B5"],
    table_range = "B6:O11",
)
show_table(hydro_scheme_inflows_queensland_and_victoria_schemes)

# ### Snowy scheme
#
# The table is in `Hydro Scheme Inflows!B34:O47`, its title is in `B31`, and its notes are in `B32:B33`.

hydro_scheme_inflows_table_02 = parse_table_set(
    "Hydro Scheme Inflows",
    "Snowy scheme";
    title_range = "B31:B31",
    note_ranges = ["B32:B33"],
    table_range = "B34:O47",
)
show_table(hydro_scheme_inflows_table_02)

# ### Hydroelectric Storage Inflows (GWh) — Tasmania
#
# The table is in `Hydro Scheme Inflows!B69:O82`, its title is in `B67`, and its notes are in `B2` and `B68`.

hydro_scheme_inflows_tasmania = parse_table_set(
    "Hydro Scheme Inflows",
    "Hydroelectric Storage Inflows (GWh) — Tasmania";
    title_range = "B67:B67",
    note_ranges = ["B2:B2", "B68:B68"],
    table_range = "B69:O82",
)
show_table(hydro_scheme_inflows_tasmania)

# ## How ParseISP uses it
#
# ParseISP uses the Snowy scheme's monthly inflows for Blowering, Eucumbene, and Guthega to build the Murray 1, Murray 2, and Upper Tumut rows in `Generator_inflow_sched` and the Tumut 3 rows in `ESS_inflow_sched`.
# [Hydro inflow](../../../../../editions/isp2024.md#Hydro-inflow) gives the conversion to MW.

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
