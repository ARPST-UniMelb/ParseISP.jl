#src # NOTE: Purpose: Identify the source files, selections, keys, and units used by this edition.
# # 2026 ISP: Source data
#
# 2026 ISP source material is organised across the inputs and assumptions workbook, the electric-vehicle workbook, generation and storage outlooks,
# scenario models, and trace collections.
# This reference lists the files, selections, keys, fields, and units used to describe those sources.

using DataFrames
using ParseISP

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
include(joinpath(working_directory, "docs", "utils", "ParseISPDocUtils.jl"))
import .ParseISPDocUtils

function source_group(row)
    row.source_format == "csv" && return "Model and trace files"
    workbook = row.workbook_or_pattern
    workbook == "aemo-2025-iasr-ev-workbook.xlsx" && return "2025 IASR EV workbook"
    (startswith(workbook, "Core scenarios/") || startswith(workbook, "Sensitivities/")) &&
        return "Generation and storage outlook"
    return "Inputs and assumptions workbook"
end

SPEC_DESCRIPTIONS =
    Dict(string(spec.id) => spec.description for spec in ParseISP.source_specs(2026))

function contents(row)
    parts = String[]
    isempty(row.columns) || push!(parts, replace(row.columns, "; " => ", "))
    isempty(row.units) || push!(parts, replace(row.units, "; " => ", "))
    return isempty(parts) ? SPEC_DESCRIPTIONS[row.id] : join(parts, ". ")
end

source_rows = DataFrame([
    (
        source = row.id,
        group = source_group(row),
        path = row.workbook_or_pattern,
        selection = row.source_format == "csv" ? "" :
                    isempty(row.cell_range) ? row.worksheet :
                    "$(row.worksheet)!$(row.cell_range)",
        keys = replace(row.keys, "; " => ", "),
        contents = contents(row),
    ) for row in ParseISPDocUtils.source_spec_rows(2026)
])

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
    labels = ["Source spec", "File and selection"]
    with_keys && push!(labels, "Keys")
    push!(labels, "Fields and units, or description")
    return rename(table, labels)
end
nothing #hide

# ## How to read the tables
#
# The 2026 PLEXOS Model Instructions describe the scenario models and the demand, renewable-generation, gas, DNSP, seasonal-timeslice, and load-subtractor traces supplied with the release
# ([p. 5](../../../../../data/ISP26/pisp-reports/2026-isp-plexos-model-instructions.pdf#page=5) and [p. 7](../../../../../data/ISP26/pisp-reports/2026-isp-plexos-model-instructions.pdf#page=7)).
# The tables below identify the file or pattern, the selected worksheet or folder, the keys, and the fields and units recorded for each source.
# Workbook selections and trace families are taken from ParseISP's runtime source registry.
# A source without declared fields is shown with its description; keys are shown where the source declares them.

# ## Inputs and assumptions workbook
#
# The workbook covers generation, storage, reliability, retirement, networks, renewable energy zones,
# hydro, demand-side participation, rooftop PV, data-centre demand, distribution networks,
# subregional electric-vehicle uptake and vehicle-to-grid, and fuel and gas assumptions.
# See the [workbook overview](sources/inputs_and_assumptions/overview.md) for every worksheet in workbook order.
# The released workbook has no `Sub-regional demand allocation` or `Min Up&Down Times` worksheet.
# Subregional BEV/PHEV energy and uptake are recorded on `Battery & Plug-in EVs`.

inputs_rows = filter(row -> row.group == "Inputs and assumptions workbook", source_rows)
reader_table(inputs_rows)
#-

# ## Electric-vehicle workbook
#
# The 2025 IASR EV workbook contains vehicle numbers, annual consumption,
# charging shares, and weekday and weekend charging profiles.
# See the [workbook overview](sources/iasr_ev/overview.md) for the documented workbook sheets.

vehicle_rows = filter(row -> row.group == "2025 IASR EV workbook", source_rows)
reader_table(vehicle_rows)
#-

# ## Generation and storage outlook
#
# Core and sensitivity workbooks provide generation capacity, storage power,
# storage energy, renewable-energy-zone capacity, and development-path tables.
# `Available CDPs` includes `CDP4 (ODP)`, consistent with AEMO's identification
# of CDP 4 as the 2026 ODP ([2026 ISP Cost Benefit Analysis, p. 162](../../../../../data/ISP26/pisp-reports/a6-cost-benefit-analysis.pdf#page=162)).

outlook_rows = filter(row -> row.group == "Generation and storage outlook", source_rows)
reader_table(outlook_rows)
#-

# ## Model and trace files
#
# Scenario models and trace collections provide demand, DNSP, gas, hydro,
# load-subtractor, rooftop-PV, solar, wind, and seasonal-timeslice time series.
# The registry groups all CSV files within each model trace folder.
# The released model bundle contains 15 demand `*_OPSO_MODELLING_PVLITE.csv` files and
# 19 rooftop-PV `*_PV_TOT.csv` files per scenario, labelled RefYear 5000 and POE10.
# The timeslice file is supplied in the separate 2026 ISP Timeslice traces archive;
# each scenario model references it but does not include it in its own trace folders.
# `Traces/dnsp/` holds half-hourly CER generation limits and coefficients for each distribution network ([2026 ISP PLEXOS Model Instructions, p. 7](../../../../../data/ISP26/pisp-reports/2026-isp-plexos-model-instructions.pdf#page=7)):
# 19 network codes, each with an `_LV_C1.csv` constraint coefficient file and an `_LV_CER_LIMIT.csv` MW limit file, so 38 files per scenario.
# `Traces/load_subtractor/` holds nine files per scenario, one per state and technology, such as `LS_QLD_Wind_STEP_CHANGE_RefYear5000.csv`.
# [2026 ISP: Demand schedules](../../../editions/isp2026-demand-schedules.md) relates the demand traces to ParseISP's demand schedules.

trace_rows = filter(row -> row.group == "Model and trace files", source_rows)
reader_table(trace_rows)
#-

# ## Reports
#
# ParseISP downloads these reports, in this order, with `ParseISP.download_ISP26_reports`.
# Each row links the downloaded PDF and the AEMO publication.

report_rows = [
    Any[
        target.title,
        "[$(target.filename)](../../../../../data/ISP26/pisp-reports/$(target.filename)#page=1) · [AEMO]($(target.url))",
    ] for target in ParseISP.ISP2026ReportDownloader.report_targets()
]
(
    (headers, body) -> DataFrame([
        header => [row[index] for row in body] for (index, header) in enumerate(headers)
    ])
)(
    ["Report", "PDF and AEMO publication"],
    report_rows,
)
