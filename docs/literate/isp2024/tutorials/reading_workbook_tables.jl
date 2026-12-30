#src # NOTE: Purpose: Show how to read an edition’s source workbook once and inspect its tables.
# # 2024 ISP: Reading inputs workbook tables
#
# `ParseISP.read_isp2024_inputs_workbook` opens the 2024 ISP Inputs and Assumptions workbook once and reads tables from it into memory.
# The function needs only the workbook, not a dataset build.

using ParseISP
using DataFrames
P = ParseISP

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP24", "pisp-downloads")
nothing #hide

# ## Open the workbook
#
# `path` is the downloaded `2024-isp-inputs-and-assumptions-workbook.xlsx`.
# The call in [Build workflow](../../../editions/isp2024.md#Build-workflow) downloads it to `download_root`, and `ParseISP.download_assets(ISP24(); outdir = download_root)` does so without a build.

path = joinpath(download_root, "2024-isp-inputs-and-assumptions-workbook.xlsx")
wb = P.read_isp2024_inputs_workbook(path)
nothing #hide

# ## List the tables
#
# Each table has an ID, such as `:maximum_capacity_additional`.
# By default, `wb.tables` contains only the tables that a ParseISP build uses.
# To also read the tables that ParseISP documents but does not use, pass `tables = :all`.
# [Source data](../reference/source-data.md#Inputs-and-assumptions-workbook) lists the worksheet and cell range of each table, with its ID written as words, such as `Maximum Capacity Additional`.

ids = sort!(collect(keys(wb.tables)))
length(ids)

#-

foreach(id -> println(repr(id)), ids)

# ## Read one table
#
# `wb[id]` returns a `NamedTuple` with three parts:
#
# - `cells` contains the values of the table.
# - `title` contains AEMO's title of the table.
# - `notes` contains the text around the table, such as footnotes, sources, and scenario labels.
#
# `notes` does not show which column each note came from.
# When `notes` includes the year headers of the table, the `description` in the [source spec](#Find-the-source-spec) says which columns they refer to.
#
# AEMO's notes explain what the values mean, so it helps to read them first.
# The notes below, for example, say that these projects are not in AEMO's February 2024 Generation Information as existing, committed, or anticipated projects, and that AEMO includes them in its modelling under policy frameworks.

id = :maximum_capacity_additional
t = wb[id]
keys(t)

#-

println(t.title)

#-

foreach(println, t.notes)

#-

size(t.cells)

# ## Find the source spec
#
# `P.source_spec(id, edition)` returns the source spec of a table, which gives its worksheet and cell range, so you can find the table in the workbook.
# `description` is ParseISP's label for the table, and `t.title` is AEMO's own wording.

edition = 2024
spec = P.source_spec(id, edition)
nothing #hide

# `dump` prints every field of the spec.

dump(spec)

#-

println(spec.description)

# `consumer` names the part of ParseISP that uses the table.
# It is `nothing` for a table that ParseISP documents but does not use.
#
# ## Get a DataFrame
#
# `P.read_xlsx_with_header` uses the first row of `cells` as the column names.

df = P.read_xlsx_with_header(wb, spec)
first(df, 5)
