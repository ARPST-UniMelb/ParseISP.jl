#src # NOTE: Purpose: Identify the source files, selections, keys, and units used by this edition.
# # 2024 ISP: Source data
#
# 2024 ISP source material is organised across the inputs and assumptions workbook, the electric-vehicle workbook, generation and storage outlooks,
# scenario models, and trace collections.
# The 2024 parser also reads unit minimum up times from the 2019 inputs and assumptions workbook.
# This reference lists the files, selections, keys, fields, and units used to describe those sources.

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
    row.source_format == "csv" && return row.workbook_or_pattern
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
# The 2024 PLEXOS Model Instructions describe the scenario models and the demand, hydro, load-subtracter, solar, timeslice, and wind traces supplied with the release
# ([p. 5](../../../../../data/ISP24/pisp-reports/2024-isp-plexos-model-instructions.pdf#page=5) and [p. 7](../../../../../data/ISP24/pisp-reports/2024-isp-plexos-model-instructions.pdf#page=7)).
# The tables below identify the file or pattern, the selected worksheet or folder, and the keys, fields, and units recorded for each source.
# A source without declared fields is shown with its description.

# ## Inputs and assumptions workbook
#
# The workbook covers generation, storage, reliability, retirement, network,
# renewable energy zones, hydro, demand-side participation, and supporting mappings.
# See the [workbook overview](sources/inputs_and_assumptions/overview.md) for every worksheet in workbook order.

inputs_rows = filter(row -> row.group == "Inputs and assumptions workbook", source_rows)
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
# Core outlook workbooks provide generation capacity, storage power, storage energy, and renewable-energy-zone capacity tables.

outlook_rows = filter(row -> row.group == "Generation and storage outlook", source_rows)
reader_table(outlook_rows)
#-

# ## Model and trace files
#
# Scenario models and trace collections provide demand, hydro, load-subtractor, solar, timeslice, and wind time series ([2024 ISP PLEXOS Model Instructions, p. 7](../../../../../data/ISP24/pisp-reports/2024-isp-plexos-model-instructions.pdf#page=7)).
# Each demand folder holds `*_OPSO_MODELLING_PVLITE.csv`, modelling demand before the embedded-PV reduction, and `*_PV_TOT.csv`, rooftop PV plus PVNSG.
# Demand filenames carry `POE10` or `POE50`.
# The traces cover reference years 2011 to 2023 and the rolling composite `RefYear4006`, which repeats a sequence of 14 historical weather years ([p. 5](../../../../../data/ISP24/pisp-reports/2024-isp-plexos-model-instructions.pdf#page=5)).

trace_rows = filter(row -> row.group == "Model and trace files", source_rows)
reader_table(trace_rows)
#-

# ## Reports
#
# ParseISP downloads these reports, in this order, with `ParseISP.download_ISP24_reports`.
# Each row links the downloaded PDF and the AEMO publication.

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
