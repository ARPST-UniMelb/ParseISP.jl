#src # NOTE: Purpose: Identify the source files, selections, keys, and units used by this edition.
# # 2026 ISP: Source data
#
# This page lists the files that ParseISP can read for the 2026 ISP, and the worksheet and cell range of each table in the workbooks.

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
# The first column is the ID of each table in ParseISP, and [2026 ISP: Reading inputs workbook tables](../tutorials/reading-workbook-tables.md) shows how to read a table of the inputs workbook by its ID.
# The last column gives the column names and units, or a short description.
# The lists also contain tables that a build does not use, such as the change log of the inputs workbook.

# ## Inputs and assumptions workbook
#
# The [workbook overview](sources/inputs_and_assumptions/overview.md) lists every worksheet, with a page for each one.
# The 2026 workbook has no minimum up and down times, so ParseISP takes them from AEMO's 2024 and 2019 workbooks, which the table does not list ([Existing and planned projects](../../../editions/isp2026-preprocessing.md#Existing-and-planned-projects)).

inputs_rows = filter(row -> row.group == "Inputs and assumptions workbook", source_rows)
reader_table(inputs_rows)
#-

# ## Electric-vehicle workbook
#
# The 2025 IASR EV workbook contains vehicle numbers, annual consumption, charging shares, and weekday and weekend charging profiles.
# The [workbook overview](sources/iasr_ev/overview.md) lists these worksheets, with a page for each one.

vehicle_rows = filter(row -> row.group == "2025 IASR EV workbook", source_rows)
reader_table(vehicle_rows)
#-

# ## Generation and storage outlook
#
# AEMO publishes one Core workbook for each scenario, and separate workbooks for its sensitivities.
# Each workbook gives the capacity of generators and storage in several candidate development paths (CDPs), and a build uses only the rows of the optimal development path, `CDP4 (ODP)`, from the Core workbooks ([2026 ISP Cost Benefit Analysis, p. 162](../../../../../data/ISP26/pisp-reports/a6-cost-benefit-analysis.pdf#page=162)).
# [Generation and storage outlook](../../shared/source-material/generation-and-storage-outlook.md) explains the tables.

outlook_rows = filter(row -> row.group == "Generation and storage outlook", source_rows)
reader_table(outlook_rows)
#-

# ## Model and trace files
#
# AEMO publishes a PLEXOS model and its traces for each scenario ([2026 ISP PLEXOS Model Instructions, p. 5](../../../../../data/ISP26/pisp-reports/2026-isp-plexos-model-instructions.pdf#page=5)).
# The solar, wind, hydro, and timeslice traces are the same for all scenarios and are in separate archives.
# In the table, `*.csv` means every file in the folder.
# In each scenario model:
#
# - **Demand and rooftop PV:** the model has only the `RefYear5000` traces for POE10, with one `*_OPSO_MODELLING_PVLITE.csv` for each of the 15 subregions and one `*_PV_TOT.csv` for each of the 19 PV areas. ParseISP instead uses the traces of the historical reference years, which are in AEMO's demand trace archives, in one `demand_<subregion>_<scenario>` folder for each subregion and scenario ([Creating RefYear5000](../../../editions/isp2026-preprocessing.md#Creating-RefYear5000)).
# - **`Traces/dnsp/`:** half-hourly limits on the generation of consumer energy resources (CER) in the distribution networks ([p. 7](../../../../../data/ISP26/pisp-reports/2026-isp-plexos-model-instructions.pdf#page=7)). Each of 19 areas, such as `SNW_AGD` for Ausgrid's network in SNW, has a limit in MW (`_LV_CER_LIMIT.csv`) and a constraint coefficient (`_LV_C1.csv`).
# - **`Traces/load_subtractor/`:** traces that AEMO uses "to improve the accuracy of the approximation of load and VRE output" ([p. 7](../../../../../data/ISP26/pisp-reports/2026-isp-plexos-model-instructions.pdf#page=7)). Each NEM region has one file for wind, such as `LS_QLD_Wind_STEP_CHANGE_RefYear5000.csv`, and each region except Tasmania has one for solar.
#
# [Trace coverage](../../../editions/trace-coverage.md) describes the content and the time step of each kind of trace.
# [AEMO demand components](demand-components.md) describes the demand traces, and [ParseISP demand schedules](../../../editions/isp2026-demand-schedules.md) shows how ParseISP uses them.

trace_rows = filter(row -> row.group == "Model and trace files", source_rows)
reader_table(trace_rows)
#-

# ## Reports
#
# `ParseISP.download_reports(ISP26())` downloads these reports.
# Each row has a link to the downloaded PDF and a link to AEMO's publication.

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
