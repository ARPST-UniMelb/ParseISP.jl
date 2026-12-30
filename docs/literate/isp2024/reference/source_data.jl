#src # NOTE: Purpose: Identify the source files, selections, keys, and units used by this edition.
# # 2024 ISP: Source data
#
# This page lists the files that ParseISP can read for the 2024 ISP, and the worksheet and cell range of each table in the workbooks.

using DataFrames
using ParseISP

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
include(joinpath(working_directory, "docs", "utils", "ParseISPDocUtils.jl"))
import .ParseISPDocUtils


function source_name(id)
    name = titlecase(replace(string(id), "_" => " "))
    return replace(name, "Ev" => "EV", "Rez" => "REZ", "Dsp" => "DSP", "Pv" => "PV")
end

function source_group(row)
    workbook = row.workbook_or_pattern
    if row.source_format == "csv"
        return "Model and trace files"
    elseif occursin("2023-iasr-ev-workbook", workbook)
        return "Electric-vehicle workbook"
    elseif occursin("Core/", workbook)
        return "Generation and storage outlook"
    end
    return "Inputs and assumptions workbook"
end

function source_selection(row)
    row.source_format == "csv" && return ""
    selection =
        isempty(row.cell_range) ? row.worksheet : "$(row.worksheet)!$(row.cell_range)"
    return selection
end

SPEC_DESCRIPTIONS = Dict(
    string(spec.id) => spec.description for edition in (2019, 2024) for
    spec in ParseISP.source_specs(edition)
)

## A selection without declared columns is described by its source spec instead.
function contents(row)
    parts = String[]
    isempty(row.columns) || push!(parts, replace(row.columns, "; " => ", "))
    isempty(row.units) || push!(parts, replace(row.units, "; " => ", "))
    return isempty(parts) ? SPEC_DESCRIPTIONS[row.id] : join(parts, ". ")
end

source_rows = DataFrame([
    (
        source = source_name(row.id),
        group = source_group(row),
        path = row.workbook_or_pattern,
        selection = source_selection(row),
        keys = replace(row.keys, "; " => ", "),
        contents = contents(row),
    ) for edition in (2019, 2024) for row in ParseISPDocUtils.source_spec_rows(edition)
])

## The Keys column is shown only for tables whose sources declare keys.
function reader_table(rows)
    with_keys = any(!isempty, rows.keys)
    table = select(
        rows,
        :source,
        [:path, :selection] =>
            ByRow(
                (path, selection) ->
                    ParseISPDocUtils.code_cell(filter(!isempty, [path, selection])...),
            ) => :source_selection,
        (with_keys ? [:keys] : Symbol[])...,
        :contents,
    )
    labels = ["Source", "File and selection"]
    with_keys && push!(labels, "Keys")
    push!(labels, "Fields and units, or description")
    return rename(table, labels)
end
nothing #hide

# ## How to read the tables
#
# The first column is the ID of each table in ParseISP, written as words, and [2024 ISP: Reading inputs workbook tables](../tutorials/reading-workbook-tables.md) shows how to read a table of the inputs workbook by its ID.
# The last column gives the column names and units, or a short description.
# The lists also contain tables that a build does not use, such as the change log of the inputs workbook.

# ## Inputs and assumptions workbook
#
# The [workbook overview](sources/inputs_and_assumptions/overview.md) lists every worksheet, with a page for each one.
# Some minimum up times come from AEMO's 2019 inputs and assumptions workbook ([Existing and planned projects](../../../editions/isp2024-preprocessing.md#Existing-and-planned-projects)).
# The table also lists the optional build-out workbook ([Build-out defaults](buildout-defaults.md)).
# ParseISP also prepares Parquet files in `Auxiliary` from the Core outlook ([Files that ParseISP prepares](../../shared/source-material/coverage-and-ownership.md#Files-that-ParseISP-prepares)).

inputs_rows = filter(
    row ->
        row.group == "Inputs and assumptions workbook" &&
        !startswith(row.path, "Auxiliary/"),
    source_rows,
)
reader_table(inputs_rows)
#-

# ## Electric-vehicle workbook
#
# The 2023 IASR EV workbook contains vehicle numbers, charging shares, and weekday and weekend charging profiles.

vehicle_rows = filter(row -> row.group == "Electric-vehicle workbook", source_rows)
reader_table(vehicle_rows)
#-

# ## Generation and storage outlook
#
# AEMO publishes one Core workbook for each scenario, and separate workbooks for its sensitivities.
# Each workbook gives the capacity of generators and storage in several candidate development paths (CDPs), and a build uses only the rows of the optimal development path, `CDP14`, from the Core workbooks ([2024 ISP Cost-Benefit Analysis, p. 124](../../../../../data/ISP24/pisp-reports/a6-cost-benefit-analysis.pdf#page=124)).
# [Generation and storage outlook](../../shared/source-material/generation-and-storage-outlook.md) explains the tables.

outlook_rows = filter(row -> row.group == "Generation and storage outlook", source_rows)
reader_table(outlook_rows)
#-

# ## Model and trace files
#
# AEMO publishes a PLEXOS model and its traces for each scenario ([2024 ISP PLEXOS Model Instructions, p. 7](../../../../../data/ISP24/pisp-reports/2024-isp-plexos-model-instructions.pdf#page=7)), and the traces of the historical reference years in separate archives.
# Each `demand_<subregion>_<scenario>` folder contains the demand traces of one subregion and scenario, for POE10 and POE50.
# ParseISP reads two kinds of file from each folder: `*_OPSO_MODELLING_PVLITE.csv` is demand before rooftop PV and small non-scheduled PV (PVNSG) are subtracted, and `*_PV_TOT.csv` is the combined generation of both.
# The traces cover reference years 2011 to 2023 and the rolling `RefYear4006`, which repeats a sequence of 14 historical weather years ([p. 5](../../../../../data/ISP24/pisp-reports/2024-isp-plexos-model-instructions.pdf#page=5)).
# [Trace coverage](../../../editions/trace-coverage.md) describes the content and the time step of each kind of trace.

trace_rows = filter(row -> row.group == "Model and trace files", source_rows)
reader_table(trace_rows)
#-

# ## Reports
#
# `ParseISP.download_reports(ISP24())` downloads these reports.
# Each row has a link to the downloaded PDF and a link to AEMO's publication.

report_rows = [
    Any[
        target.title,
        "[$(target.filename)](../../../../../data/ISP24/pisp-reports/$(target.filename)#page=1) · [AEMO]($(target.url))",
    ] for target in ParseISP.ISP2024ReportDownloader.report_targets()
]
(
    (headers, body) -> DataFrame([
        header => [row[index] for row in body] for (index, header) in enumerate(headers)
    ])
)(
    ["Report", "PDF and AEMO publication"],
    report_rows,
)
