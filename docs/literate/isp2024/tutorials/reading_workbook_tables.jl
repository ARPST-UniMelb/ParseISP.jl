#src # NOTE: Purpose: Show how to read an edition’s source workbook once and inspect its tables.
# # 2024 ISP: Reading inputs workbook tables
#
# `ParseISP.read_isp2024_inputs_workbook` opens the 2024 ISP Inputs and Assumptions workbook once and reads each table ParseISP knows into memory. This page lists the tables, reads one, finds its source spec, and turns it into a `DataFrame`.

using ParseISP
using DataFrames
P = ParseISP

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP24", "pisp-downloads")
nothing #hide

# ## Open the workbook
#
# `path` is the downloaded `2024-isp-inputs-and-assumptions-workbook.xlsx`, by default in `data/ISP24/pisp-downloads/`.

path = joinpath(download_root, "2024-isp-inputs-and-assumptions-workbook.xlsx")
wb = P.read_isp2024_inputs_workbook(path)
nothing #hide

# ## List the tables
#
# `wb.tables` maps each source id to one table. By default the reader keeps only the tables a ParseISP builder uses. `tables = :all` also reads the tables that are catalogued for documentation only.

ids = sort!(collect(keys(wb.tables)))
length(ids)

#-

foreach(id -> println(repr(id)), ids)

# ## Read one table
#
# `wb[id]` returns a `NamedTuple` with three parts. `cells` holds the cell values, `title` holds the title text from the workbook, and `notes` holds associated workbook text: notes, footnotes, sources, qualifications and contextual headings such as scenario or section labels. Notes may include the table's own year headers to interpret an annotation; the source spec's description states the column relationship. Note strings omit empty cells and do not preserve their positions. An unknown id throws an error that suggests `tables = :all`.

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
# `P.source_spec(id, edition)` returns the spec that tells the reader where the table is. All spec fields are written in ParseISP's source, not read from the workbook. `description` is a label that ParseISP writes. `t.title` is AEMO's own wording.

edition = 2024
spec = P.source_spec(id, edition)
nothing #hide

# `dump` prints every field of the spec. This 2024 ISP spec lists no expected `columns`.

dump(spec)

#-

println(spec.description)

# `consumer` names the ParseISP reader that uses the table. It is `nothing` for a table that is catalogued for documentation only.
#
# ## Get a DataFrame
#
# `P.read_xlsx_with_header` takes the first row of `cells` as the column names.

df = P.read_xlsx_with_header(wb, spec)
first(df, 5)
