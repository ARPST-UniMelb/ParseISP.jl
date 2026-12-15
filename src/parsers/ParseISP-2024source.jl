"""The 2024 inputs and assumptions workbook, read once."""
struct ISP2024InputsWorkbook <: XlsxWorkbook
    tables::Dict{Symbol,NamedTuple}
end

"""Return `range` of the 2024 `Summary Mapping` sheet as a table whose first row is the
header. Every reader of that sheet slices the one `ISP24_SUMMARY_MAPPING_SOURCE` block."""
function _isp2024_summary_mapping_table(
    inputs_workbook::ISP2024InputsWorkbook,
    range::AbstractString,
)
    block = XLSX.CellRange(ISP24_SUMMARY_MAPPING_SOURCE.cell_range)
    part = XLSX.CellRange(range)
    issubset(part, block) || throw(
        ArgumentError(
            "Summary Mapping range $(range) is outside $(ISP24_SUMMARY_MAPPING_SOURCE.cell_range).",
        ),
    )
    first_row = XLSX.row_number(block.start) - 1
    first_column = XLSX.column_number(block.start) - 1
    cells = read_xlsx_cells(inputs_workbook, ISP24_SUMMARY_MAPPING_SOURCE)
    return _dataframe_with_header(
        cells[
            (XLSX.row_number(part.start):XLSX.row_number(part.stop)) .- first_row,
            (XLSX.column_number(part.start):XLSX.column_number(part.stop)) .- first_column,
        ],
    )
end

"""The 2023 IASR EV workbook that the 2024 ISP uses, read once."""
struct ISP2024EVWorkbook <: XlsxWorkbook
    tables::Dict{Symbol,NamedTuple}
end

"""Read the 2024 inputs and assumptions workbook in one open."""
read_isp2024_inputs_workbook(path::AbstractString; tables::Symbol = :used) =
    ISP2024InputsWorkbook(_read_edition_workbook(2024, path, ISP24_INPUTS_WORKBOOK; tables))

"""Read the 2023 IASR EV workbook in one open."""
read_isp2024_ev_workbook(path::AbstractString; tables::Symbol = :used) =
    ISP2024EVWorkbook(_read_edition_workbook(2024, path, ISP24_EV_WORKBOOK; tables))

_isp_core_outlook_kinds(::Val{2024}) = (_CORE_OUTLOOK_KINDS..., :rez_capacity)
_isp_other_outlook_kinds(::Val{2024}) = ()

function _read_isp_core_outlook(::Val{2024}, root, kind, scenario_id)
    spec = source_spec(
        kind === :rez_capacity ? :core_rez_generation_capacity :
        Symbol("core_", kind, "_outlook"),
        2024,
    )
    scenario = ISP24_SCENARIO_NAME_BY_ID[scenario_id]
    path = source_path(root, spec; core_workbook = "2024 ISP - $scenario - Core.xlsx")
    raw = read_xlsx_with_header(path, spec; makeunique = false)
    select!(
        raw,
        [
            name for
            name in names(raw) if !(name == "missing" && all(ismissing, raw[!, name]))
        ],
    )
    filter!(row -> any(x -> !ismissing(x), row), raw)
    insertcols!(
        raw,
        1,
        :scenario_id => fill(Int(scenario_id), nrow(raw)),
        :scenario => fill(String(scenario), nrow(raw)),
    )
    fy = _outlook_financial_years(names(raw), kind)
    for name in _outlook_labels(kind)[2:end]
        raw[!, name] = String.(raw[!, name])
    end
    for name in fy
        raw[!, name] = Union{Missing,Float64}[
            ismissing(value) ? missing : Float64(value) for value in raw[!, name]
        ]
    end
    return raw
end
