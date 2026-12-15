#src # NOTE: Purpose: Identify the source selection and meaning of the Hydro Scheme Inflows worksheet.
# # 2024 ISP: Hydro Scheme Inflows
#
# ## What this is
#
# `Hydro Scheme Inflows`. Hydroelectric Storage Inflows (GWh) — Blowering, Eucumbene and Guthega (monthly Snowy scheme storage inflows by reference year, used to construct the Snowy hydro schedule).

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

# ### Hydroelectric Storage Inflows (GWh)
#
# Text source ranges: title `Hydro Scheme Inflows!B2:B2`; notes none.

hydro_scheme_inflows_text_01_title = read_source_range("Hydro Scheme Inflows", "B2:B2");

# ### Hydroelectric Storage Inflows (GWh) — Queensland and Victoria schemes
#
# Table set ranges: title `Hydro Scheme Inflows!B4:B4`; notes `Hydro Scheme Inflows!B2:B2`, `Hydro Scheme Inflows!B5:B5`; table `Hydro Scheme Inflows!B6:O11`.

hydro_scheme_inflows_queensland_and_victoria_schemes = parse_table_set(
    "Hydro Scheme Inflows",
    "Hydroelectric Storage Inflows (GWh) — Queensland and Victoria schemes";
    title_range = "B4:B4",
    note_ranges = ["B2:B2", "B5:B5"],
    table_range = "B6:O11",
)
show_table(hydro_scheme_inflows_queensland_and_victoria_schemes)

# ### Queensland
#
# Text source ranges: title `Hydro Scheme Inflows!B13:J13`; notes none.

hydro_scheme_inflows_text_02_title = read_source_range("Hydro Scheme Inflows", "B13:J13");

# ### Snowy scheme
#
# Table set ranges: title `Hydro Scheme Inflows!B31:B31`; notes `Hydro Scheme Inflows!B32:B33`; table `Hydro Scheme Inflows!B34:O47`.

hydro_scheme_inflows_table_02 = parse_table_set(
    "Hydro Scheme Inflows",
    "Snowy scheme";
    title_range = "B31:B31",
    note_ranges = ["B32:B33"],
    table_range = "B34:O47",
)
show_table(hydro_scheme_inflows_table_02)

# ### Snowy
#
# Text source ranges: title `Hydro Scheme Inflows!B49:B49`; notes none.

hydro_scheme_inflows_text_03_title = read_source_range("Hydro Scheme Inflows", "B49:B49");

# ### Hydroelectric Storage Inflows (GWh) — Tasmania
#
# Table set ranges: title `Hydro Scheme Inflows!B67:B67`; notes `Hydro Scheme Inflows!B2:B2`, `Hydro Scheme Inflows!B68:B68`; table `Hydro Scheme Inflows!B69:O82`.

hydro_scheme_inflows_tasmania = parse_table_set(
    "Hydro Scheme Inflows",
    "Hydroelectric Storage Inflows (GWh) — Tasmania";
    title_range = "B67:B67",
    note_ranges = ["B2:B2", "B68:B68"],
    table_range = "B69:O82",
)
show_table(hydro_scheme_inflows_tasmania)

# ### Tasmania
#
# Text source ranges: title `Hydro Scheme Inflows!B84:B84`; notes none.

hydro_scheme_inflows_text_04_title = read_source_range("Hydro Scheme Inflows", "B84:B84");

# ## How ParseISP uses it
#
# `schedule`. Read by `hydro_scheme_inflows`.

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
