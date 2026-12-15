module WorkbookDocs

# Shared implementation for the executable 2024 ISP and 2026 ISP inputs-and-assumptions
# sheet pages. Workbook structure discovery lives in the edition-specific
# scripts/python/isp202*_workbook/discovery/ trees; these pages only read the semantic
# source ranges that the audited parsing streams already established.

using DataFrames
using Dates
using OrderedCollections
using PrettyTables
using Printf
using XLSX

include(joinpath(@__DIR__, "utils", "markdown.jl"))

export SHEET_RANGES,
    TableSet,
    catalogue_sheet_names,
    close_workbook!,
    ensure_workbook!,
    parse_table_set,
    read_source_range,
    sheet_names,
    show_table

const SHEET_RANGES_2024 = OrderedDict{String,Vector{String}}(
    "Disclaimer" => String["A1:B30"],
    "Change Log" => String["A1:D442"],
    "Assumptions Summary" => String["A1:E133"],
    "Scenarios" => String["A1:E206"],
    "Renewable Energy Zones" => String["A1:W59"],
    "New Entrant Data Summary" => String["A1:X299"],
    "Existing Gen Data Summary" => String["A1:U397"],
    "Fuel Price Summary" => String["A1:AL680"],
    "Regional Build Costs Summary" => String["A1:AY75"],
    "Energy Policy Targets" => String["A1:T259"],
    "Carbon Budgets" => String["A1:E27"],
    "Demand and Energy Forecasts" => String["A1:E8"],
    "DSP" => String["A1:AG298"],
    "Economic Growth Forecasts" => String["A1:AG61"],
    "Energy Efficiency" => String["A1:AG76"],
    "Rooftop PV" => String["A1:AG62"],
    "PVNSG" => String["A1:AG62"],
    "Battery & Plug-in EVs" => String["A1:AH63"],
    "Fuel cell EVs" => String["A1:AH33"],
    "EV V2G" => String["A1:F468"],
    "Electrification" => String["A1:AG42"],
    "Embedded energy storages" => String["A1:AH66"],
    "Aggregated energy storages" => String["A1:AF71"],
    "Sub-regional demand allocation" => String["A1:AI353"],
    "Network representation" => String["A1:E75"],
    "Network losses" => String["A1:I117"],
    "Network Capability" => String["A1:J145"],
    "Flow Path Augmentation options" => String["A1:O109"],
    "Flow Path costs forecast" => String["A1:AJ187"],
    "Transmission Reliability" => String["A1:G11"],
    "Maximum capacity" => String["A1:AG263"],
    "Seasonal ratings" => String["A1:AH627"],
    "Reserves" => String["A1:C14"],
    "Generation limits" => String["A1:I52"],
    "Maintenance" => String["A1:I31"],
    "Generator Reliability Settings" => String["A1:N64"],
    "Hydro Climate Factor" => String["A1:AH21"],
    "Hydro Scheme Inflows" => String["A1:O84"],
    "Build costs" => String["A1:AI223"],
    "Locational Cost Factors" => String["A1:U84"],
    "Lead time and project life" => String["A1:H34"],
    "Financial parameters" => String["A1:G21"],
    "Capacity Factors " => String["A1:AJ102"],
    "Connection cost" => String["A1:Q69"],
    "Connection Costs forecast" => String["A1:AM149"],
    "REZ Augmentations Options" => String["A1:M126"],
    "REZ Costs forecast" => String["A1:AK273"],
    "Non-REZ Assumptions" => String["A1:I21"],
    "Build limits - PHES" => String["A1:K30"],
    "Build limits" => String["A1:Y181"],
    "Power System Constraints" => String["A1:G43"],
    "Storage properties" => String["A1:K31"],
    "Coal and Biomass price" => String["A1:AI67"],
    "Gas, Liquid fuel, H2 price" => String["A1:AI228"],
    "Retirement" => String["A1:I461"],
    "Heat rates" => String["A1:G73"],
    "Auxiliary" => String["A1:F32"],
    "Fixed OPEX" => String["A1:U84"],
    "Variable OPEX" => String["A1:U83"],
    "Emissions intensity" => String["A1:I79"],
    "H2 GPG_emissions reduction " => String["A1:AH18"],
    "GPG emissions reduction - BioM" => String["A1:AH11"],
    "Marginal Loss Factors" => String["A1:X260"],
    "Affine Heat rates" => String["A1:K194"],
    "Max Ramp Rates" => String["A1:J72"],
    "CCGT Unit Max Capacity" => String["A1:E23"],
    "GPG Min Stable Level" => String["A1:H34"],
    "Min Up&Down Times" => String["A1:H25"],
    "Costs Summary - PEM" => String["A1:AL103"],
    "Build Costs - PEM" => String["A1:AJ11"],
    "Hydrogen demand - Domestic" => String["A1:AI61"],
    "Hydrogen demand_Export&Steel" => String["A1:AH37"],
    "Hydrogen monthly profiles" => String["A1:AH56"],
    "Hydrogen export ports" => String["A1:F50"],
    "Other hydrogen assumptions" => String["A1:AH35"],
    "Summary Mapping" => String["A1:AG680"],
)

const SHEET_RANGES = OrderedDict{String,Vector{String}}(
    "Disclaimer" => String[],
    "Change Log" => String["B2:D657"],
    "Assumptions Summary" => String["B6:D35", "B37:E119", "B121:E147"],
    "Scenarios" => String["B5:E29"],
    "Existing Gen Data Summary" => String["B10:AT738"],
    "New Entrant Data Summary" => String["B9:BB535"],
    "New Electrolyser Data Summary" => String["B5:AQ67"],
    "Fuel Price Summary" =>
        String["B2:C3", "B7:C9", "H7:U9", "B11:AK738", "B743:AK1268"],
    "Regional Build Costs Summary" => String["B7:C10", "B10:AJ75"],
    "Energy Policy Targets" => String[
        "C15:E30",
        "C32:F62",
        "C65:G93",
        "C96:E110",
        "C114:N154",
        "C157:E159",
        "C161:I185",
        "C187:F193",
        "C195:E197",
        "C200:E202",
        "C206:E209",
        "C213:E220",
        "C223:E235",
        "C239:F258",
        "C262:E267",
        "C271:E289",
        "D291:E295",
        "C297:E310",
        "C313:E327",
    ],
    "Carbon Budgets" => String["B5:E9", "B15:G21", "B25:D31"],
    "Economic Growth Forecasts" => String[
        "B5:E8",
        "B12:AG19",
        "B21:AG28",
        "B30:AG37",
        "B41:AG48",
        "B50:AG57",
        "B59:AG66",
    ],
    "Demand and Energy Forecasts" => String[],
    "End use fuel consumption data" => String["B6:AF15", "B17:AF26", "B28:AF39"],
    "Appliance Uptake Forecasts" => String["B13:AG20", "B22:AG29", "B31:AG39"],
    "Elec. Retail Price Indices" => String["B8:AG13"],
    "Connections Forecasts" => String["B8:E11", "B15:AH22", "B24:AH31", "B33:AH40"],
    "Energy Efficiency" => String[
        "B8:G10",
        "B14:AG30",
        "B32:AG48",
        "B50:AG66",
        "B68:AG84",
        "B86:AG102",
        "B106:AG122",
        "B124:AG140",
        "B142:AG158",
        "B160:AG176",
        "B178:AG194",
    ],
    "Rooftop PV" => String["B8:E10", "B12:AH63", "B65:AH116"],
    "PVNSG" => String["B8:E10", "B12:AH63", "B65:AH116"],
    "ONSG" => String["B8:AH55", "B57:AG74"],
    "Battery & Plug-in EVs" => String["B7:E9", "B11:AH62", "B64:AH115"],
    "Fuel cell EVs" => String["B7:E9", "B11:AH62"],
    "EV V2G" => String["B8:E10", "B12:AH62", "B64:AH115"],
    "Data Centre Forecasts" => String["B6:E8", "B10:AF16", "B18:AF24", "B26:AF32"],
    "DSP" => String["B7:AI84", "B87:AI164"],
    "Electrification" => String["B7:E10", "B12:AF19", "B21:AF28", "B30:AF37"],
    "Embedded energy storages" => String["B7:E9", "B11:AH62", "B65:AH116"],
    "Aggregated energy storages" => String["B7:E9", "B11:AH62", "B65:AH116"],
    "Network representation" =>
        String["B2:C22", "B24:D42", "B44:D53", "B55:D63", "B65:D82"],
    "Renewable energy zones" => String["B6:E53"],
    "Network capability" => String[
        "B6:K25",
        "B34:K42",
        "B51:N60",
        "B75:V84",
        "B89:E94",
        "B99:D115",
        "B122:C134",
        "B139:C148",
    ],
    "Network losses" => String["B5:J28", "B30:J34", "B36:J88"],
    "Transmission Reliability" => String["B7:E13"],
    "Distribution network" => String["B11:G38", "B40:H57", "B59:AZ1433"],
    "Connection cost" => String["B6:J61", "B62:R73"],
    "Connection cost forecasts" => String["B8:AJ144", "B147:AJ388"],
    "Flow path augmentation options" => String["B11:Q127"],
    "Flow path cost forecasts" => String["B10:AI111", "B115:AI216", "B220:AI326"],
    "REZ augmentations options" =>
        String["B10:O37", "B39:O77", "B79:O96", "B98:O110", "B112:O137"],
    "REZ cost forecasts" => String["B11:AJ117", "B118:AJ224", "B225:AJ331"],
    "Distribution cost forecasts" => String["B5:AJ84"],
    "Maximum capacity" => String["B9:J750", "L9:O31"],
    "Hybrid site limits" => String["B9:G67"],
    "Seasonal ratings" => String["B9:E36", "B42:AI770"],
    "Generator Reliability Settings" => String["B9:M16", "B21:M60", "B62:H90"],
    "Maintenance" => String["B5:D29", "G5:I32"],
    "Retirement" => String["B8:F738", "H8:I50"],
    "Hydro Scheme Inflows" => String["B4:T79", "B81:T121", "B123:T141", "B143:T162"],
    "Capacity Factors " => String["B2:V214"],
    "Heat rates" => String["B7:E740", "H7:I31"],
    "Auxiliary" => String["B5:E736", "G5:H29"],
    "Storage properties" => String["B2:J19", "B21:E35", "G21:J27", "B38:C45"],
    "Emissions intensity" => String["B4:E744", "G4:H29"],
    "Build costs" => String["B2:AJ77"],
    "Fixed OPEX" => String["B5:E739", "G5:I32"],
    "Variable OPEX" => String["B5:E738", "G5:H32"],
    "Marginal Loss Factors" => String["B10:G748", "I10:M536", "O10:S161"],
    "Locational Cost Factors" => String["B9:H80", "B83:I132", "B134:G158", "B161:X227"],
    "Build limits - REZs" => String[
        "B2:Q62",
        "B64:N119",
        "B121:F132",
        "B136:K265",
        "B267:K317",
        "B319:K335",
        "B337:E356",
        "B358:G368",
    ],
    "Build limits - PHES" => String["B2:H27"],
    "First-of-a-kind premium" => String["B2:D11"],
    "Lead time and project life" => String["B2:H35"],
    "Financial parameters" => String["B2:F7", "B10:F41", "B43:G51", "B54:C90"],
    "Affine Heat rates" => String["B6:F192", "H6:K29"],
    "Max Ramp Rates" => String["B7:F191", "H7:J30"],
    "Coal Min Stable Level" => String["B2:G63"],
    "GPG Min Stable Level" => String["B10:E150", "G10:H35"],
    "Coal and Biomass price" => String["B8:AG54", "B57:AG61"],
    "Gas, Liquid fuel, H2 price" => String[
        "B7:AG129",
        "B132:AG224",
        "B228:AG249",
        "B253:AG274",
        "B278:AG302",
        "B305:AG429",
        "B433:AG438",
        "B440:AG452",
    ],
    "Gas System Properties" => String[
        "B7:F49",
        "B51:G105",
        "B108:H122",
        "B127:F130",
        "B132:F144",
        "B146:E169",
        "B171:F185",
    ],
    "GPG emissions reduction - BioM" => String["B2:AF12"],
    "Power System Security" => String["B4:D49", "B52:AE56", "B58:G72", "B74:G94"],
    "Reserves" => String["B2:C14"],
    "Hydrogen demand - Domestic" => String["B2:AH53"],
    "Hydrogen monthly profiles" => String["B2:AG44"],
    "Hydrogen demand-Export&Commod" => String["B2:AH52", "B54:AH105", "B107:AH156"],
    "Hydrogen consumption locations" =>
        String["B7:D9", "B15:D18", "B24:F40", "B42:B44", "B46:D57"],
    "Water for Hydrogen" => String["B2:AH52"],
    "Desalination demand for H2" => String["B2:AH52"],
    "H2 as fuel for GPG Limit" => String["B2:AG21"],
    "Build Cost - Hydrogen pipeline" => String["B2:AJ156"],
    "Other hydrogen assumptions" =>
        String["B2:C5", "B7:AF11", "B13:AF17", "B19:AF23", "B26:AF30", "B32:C35"],
    "Summary Mapping" =>
        String["B2:AF733", "B734:AF786", "B790:AF1316", "B1319:AF1381"],
)

const _WORKBOOK_PATH = Ref{String}("")
const _WORKBOOK = Ref{Any}(nothing)
const _SHEET_CACHE = Dict{String,Any}()
const _MERGED_CACHE = Dict{String,Vector{String}}()

struct SourceFrame
    row_start::Int
    col_start::Int
    data::Matrix{Any}
end

struct TableSet
    name::String
    source_sheet::String
    title_range::Union{Nothing,String}
    note_ranges::Vector{String}
    table_range::String
    shared_header_range::Union{Nothing,String}
    title::Union{Nothing,SourceFrame}
    notes::Vector{SourceFrame}
    table::DataFrame
    header_rows::Vector{Int}
end

Base.size(table_set::TableSet) = size(table_set.table)

Base.isempty(frame::SourceFrame) = isempty(frame.data)
row_stop(frame::SourceFrame) = frame.row_start + size(frame.data, 1) - 1
col_stop(frame::SourceFrame) = frame.col_start + size(frame.data, 2) - 1
row_indices(frame::SourceFrame) = frame.row_start:row_stop(frame)
col_indices(frame::SourceFrame) = frame.col_start:col_stop(frame)

is_present(value) = !(ismissing(value) || value === nothing)
is_nonblank(value) = is_present(value) && !isempty(strip(string(value)))

const _OPENPYXL_DATE_STRIP_RE = r"\".*?\"|\[(?!hh?\]|mm?\]|ss?\])[^\]]*\]"
const _OPENPYXL_DATE_TOKEN_RE = r"(?<![_\\])[dmhysDMHYS]"

function _openpyxl_is_date_style(ws, style::Integer)
    workbook = XLSX.get_workbook(ws)
    numfmt_id = XLSX.styles_cell_xf_numFmtId(workbook, style)
    if 14 <= numfmt_id <= 22 || 45 <= numfmt_id <= 47
        return true
    elseif numfmt_id > 81
        code = try
            XLSX.styles_numFmt_formatCode(workbook, numfmt_id)
        catch
            return false
        end
        code = first(split(code, ';'; limit = 2))
        code = replace(code, _OPENPYXL_DATE_STRIP_RE => "")
        return occursin(_OPENPYXL_DATE_TOKEN_RE, code)
    end
    return false
end

function _correct_xlsx_datetime(ws, row::Int, col::Int, value)
    value isa Union{Date,DateTime,Time} || return value
    cell = XLSX.getcell(ws, row, col)
    hasproperty(cell, :style) || return value
    _openpyxl_is_date_style(ws, cell.style) && return value
    hasproperty(cell, :value) || return value
    return cell.datatype == XLSX.CT_DATE ? reinterpret(Int64, cell.value) :
           reinterpret(Float64, cell.value)
end

function set_workbook!(path::AbstractString)
    close_workbook!()
    resolved = realpath(path)
    _WORKBOOK_PATH[] = resolved
    _WORKBOOK[] = XLSX.openxlsx(resolved; enable_cache = true)
    empty!(_SHEET_CACHE)
    empty!(_MERGED_CACHE)
    return nothing
end

function ensure_workbook!(path::AbstractString)
    resolved = realpath(path)
    if _WORKBOOK[] === nothing || _WORKBOOK_PATH[] != resolved
        set_workbook!(resolved)
    end
    return nothing
end

function close_workbook!()
    # XLSX.jl holds no open file handle (sheets load lazily from the file path), so there is nothing to close.
    _WORKBOOK[] = nothing
    empty!(_SHEET_CACHE)
    empty!(_MERGED_CACHE)
    return nothing
end

function workbook()
    _WORKBOOK[] === nothing && error("Workbook is not open. Call set_workbook! first.")
    return _WORKBOOK[]
end

function _active_sheet_ranges()
    workbook_name = basename(_WORKBOOK_PATH[])
    workbook_name == "2024-isp-inputs-and-assumptions-workbook.xlsx" &&
        return SHEET_RANGES_2024
    workbook_name == "2026-isp-inputs-and-assumptions-workbook.xlsm" && return SHEET_RANGES
    error("Unsupported inputs-and-assumptions workbook: $workbook_name")
end

catalogue_sheet_names() = collect(keys(_active_sheet_ranges()))
sheet_names() = XLSX.sheetnames(workbook())

function range_bounds(cell_range::AbstractString)
    range = XLSX.CellRange(cell_range)
    return Int.((
        range.start.column_number,
        range.start.row_number,
        range.stop.column_number,
        range.stop.row_number,
    ))
end

column_label(column::Int) = XLSX.encode_column_number(column)

function _sheet_source_frame(sheet_name::String)
    haskey(_SHEET_CACHE, sheet_name) && return _SHEET_CACHE[sheet_name]
    ranges = _active_sheet_ranges()[sheet_name]
    if isempty(ranges)
        frame = SourceFrame(1, 1, Matrix{Any}(undef, 0, 0))
        _SHEET_CACHE[sheet_name] = frame
        return frame
    end
    bounds = range_bounds.(ranges)
    max_col = maximum(getindex.(bounds, 3))
    max_row = maximum(last.(bounds))
    ws = workbook()[sheet_name]
    # SHEET_RANGES sets cache bounds only. Start at A1 so title and note ranges
    # immediately above historical table ranges remain available as independent
    # slices without another workbook scan.
    min_col = 1
    min_row = 1
    ref = "A1:$(column_label(max_col))$(max_row)"
    values = Matrix{Any}(ws[ref])
    for row = min_row:max_row, col = min_col:max_col
        i = row - min_row + 1
        j = col - min_col + 1
        values[i, j] = _correct_xlsx_datetime(ws, row, col, values[i, j])
    end
    frame = SourceFrame(min_row, min_col, values)
    _SHEET_CACHE[sheet_name] = frame
    return frame
end

function _source_value(frame::SourceFrame, row::Int, col::Int)
    frame.row_start <= row <= row_stop(frame) || return missing
    frame.col_start <= col <= col_stop(frame) || return missing
    return frame.data[row-frame.row_start+1, col-frame.col_start+1]
end

function read_source_range(sheet_name::String, cell_range::String)
    min_col, min_row, max_col, max_row = range_bounds(cell_range)
    source = _sheet_source_frame(sheet_name)
    rows = (min_row-source.row_start+1):(max_row-source.row_start+1)
    cols = (min_col-source.col_start+1):(max_col-source.col_start+1)
    return SourceFrame(min_row, min_col, Matrix{Any}(source.data[rows, cols]))
end

function _worksheet_target(sheet_name::String)
    xf = workbook()
    ws = xf[sheet_name]
    wb = XLSX.get_workbook(xf)
    return XLSX.get_relationship_target_by_id("xl", wb, ws.relationship_id)
end

function _merged_ranges(sheet_name::String)
    haskey(_MERGED_CACHE, sheet_name) && return _MERGED_CACHE[sheet_name]
    xf = workbook()
    document = XLSX.open_internal_file_stream(xf, _worksheet_target(sheet_name))
    result = String[]
    for node in XLSX.XML.children(XLSX.xml_root_element(document))
        XLSX.localname(node) == "mergeCells" || continue
        for merged in XLSX.XML.children(node)
            XLSX.localname(merged) == "mergeCell" || continue
            push!(result, merged["ref"])
        end
    end
    _MERGED_CACHE[sheet_name] = result
    return result
end

function _unique_headers(values)
    result = String[]
    counts = Dict{String,Int}()
    for (i, value) in enumerate(values)
        base = is_nonblank(value) ? strip(string(value)) : "Value $i"
        count = get(counts, base, 0) + 1
        counts[base] = count
        push!(result, count == 1 ? base : "$base ($count)")
    end
    return result
end

function _merged_header_values(
    sheet_name::String,
    frame::SourceFrame,
    row::Int,
    columns::Vector{Int},
)
    values = Any[_source_value(frame, row, column) for column in columns]
    col_to_i = Dict(column => i for (i, column) in enumerate(columns))
    for merged in _merged_ranges(sheet_name)
        min_col, min_row, max_col, max_row = range_bounds(merged)
        min_row <= row <= max_row || continue
        haskey(col_to_i, min_col) || continue
        frame.row_start <= min_row <= row_stop(frame) || continue
        anchor = _source_value(frame, min_row, min_col)
        is_present(anchor) || continue
        for col = min_col:max_col
            if haskey(col_to_i, col) && !is_present(values[col_to_i[col]])
                values[col_to_i[col]] = anchor
            end
        end
    end
    return values
end

function _combine_header_rows(
    sheet_name::String,
    frame::SourceFrame,
    rows::Vector{Int},
    columns::Vector{Int},
)
    parts = [_merged_header_values(sheet_name, frame, row, columns) for row in rows]
    headers = Any[]
    for col_i in eachindex(columns)
        seen = String[]
        for row_values in parts
            value = row_values[col_i]
            is_nonblank(value) || continue
            text = strip(string(value))
            (isempty(seen) || last(seen) != text) && push!(seen, text)
        end
        push!(headers, isempty(seen) ? nothing : join(seen, " — "))
    end
    return _unique_headers(headers)
end

function _to_dataframe(matrix::Matrix{Any}, headers::Vector{String})
    df = DataFrame(matrix, :auto)
    rename!(df, Symbol.(headers))
    return df
end

function _expand_merged_cells(sheet_name::String, frame::SourceFrame)
    result = SourceFrame(frame.row_start, frame.col_start, copy(frame.data))
    for merged in _merged_ranges(sheet_name)
        min_col, min_row, max_col, max_row = range_bounds(merged)
        row_lo = max(min_row, result.row_start)
        row_hi = min(max_row, row_stop(result))
        col_lo = max(min_col, result.col_start)
        col_hi = min(max_col, col_stop(result))
        row_lo <= row_hi && col_lo <= col_hi || continue
        anchor = _source_value(frame, min_row, min_col)
        is_present(anchor) || continue
        for row = row_lo:row_hi, col = col_lo:col_hi
            i = row - result.row_start + 1
            j = col - result.col_start + 1
            is_present(result.data[i, j]) || (result.data[i, j] = anchor)
        end
    end
    return result
end

function _parse_table_range(
    sheet_name::String,
    table_range::String;
    header_rows::Int = 1,
    shared_header_range = nothing,
    column_names = nothing,
    expand_merged_data::Bool = false,
    require_first_column::Bool = false,
)
    header_rows >= 1 || error("header_rows must be at least 1")

    source = read_source_range(sheet_name, table_range)
    expand_merged_data && (source = _expand_merged_cells(sheet_name, source))
    columns = [
        col for col in col_indices(source) if
        any(is_present(_source_value(source, row, col)) for row in row_indices(source))
    ]

    _, min_row, _, max_row = range_bounds(table_range)
    header_source = source
    parsed_header_rows = Int[]
    data_rows = Int[]
    if shared_header_range !== nothing
        header_source = read_source_range(sheet_name, String(shared_header_range))
        _, header_min_row, _, header_max_row = range_bounds(String(shared_header_range))
        parsed_header_rows = collect(header_min_row:(header_min_row+header_rows-1))
        last(parsed_header_rows) <= header_max_row || error(
            "Header rows exceed shared header range: $sheet_name!$(shared_header_range)",
        )
        data_rows = [
            row for row in row_indices(source) if
            any(is_present(_source_value(source, row, col)) for col in columns)
        ]
    else
        parsed_header_rows = collect(min_row:(min_row+header_rows-1))
        last(parsed_header_rows) <= max_row ||
            error("Header rows exceed table range: $sheet_name!$table_range")
        data_rows = [
            row for row in row_indices(source) if row > last(parsed_header_rows) &&
                any(is_present(_source_value(source, row, col)) for col in columns)
        ]
    end

    if require_first_column && !isempty(columns)
        first_column = first(columns)
        data_rows = [
            row for row in data_rows if is_present(_source_value(source, row, first_column))
        ]
    end
    if !isempty(data_rows)
        columns = [
            col for col in columns if
            any(is_present(_source_value(source, row, col)) for row in data_rows)
        ]
    end

    matrix = Matrix{Any}(undef, length(data_rows), length(columns))
    for (i, row) in enumerate(data_rows), (j, col) in enumerate(columns)
        matrix[i, j] = _source_value(source, row, col)
    end
    headers = if column_names !== nothing
        length(column_names) == length(columns) ||
            error((sheet_name, table_range, length(column_names), length(columns)),)
        String.(column_names)
    else
        _combine_header_rows(sheet_name, header_source, parsed_header_rows, columns)
    end
    return _to_dataframe(matrix, headers), parsed_header_rows
end

function parse_table_set(
    sheet_name::String,
    name::String;
    title_range = nothing,
    note_ranges = String[],
    table_range::String,
    header_rows::Int = 1,
    shared_header_range = nothing,
    expected_rows = nothing,
    expected_cols = nothing,
    column_names = nothing,
    expand_merged_data::Bool = false,
    require_first_column::Bool = false,
)
    title =
        title_range === nothing ? nothing :
        read_source_range(sheet_name, String(title_range))
    ranges = String.(note_ranges)
    notes = [read_source_range(sheet_name, cell_range) for cell_range in ranges]
    table, parsed_header_rows = _parse_table_range(
        sheet_name,
        table_range;
        header_rows = header_rows,
        shared_header_range = shared_header_range,
        column_names = column_names,
        expand_merged_data = expand_merged_data,
        require_first_column = require_first_column,
    )

    first_column_names = Dict(
        ("Connections Forecasts", "Consultant forecast mapping") => "Mapping field",
        ("Electrification", "Consultant forecast mapping") => "Mapping field",
        ("Financial parameters", "Value of customer reliability") => "Metric",
        ("Embedded energy storages", "Forecast mapping") => "Mapping field",
        ("Aggregated energy storages", "Forecast mapping") => "Mapping field",
    )
    first_name = get(first_column_names, (sheet_name, name), nothing)
    if first_name !== nothing && ncol(table) > 0
        rename!(table, names(table)[1] => first_name)
    end

    expected_rows !== nothing &&
        nrow(table) != expected_rows &&
        error((name, nrow(table), expected_rows))
    expected_cols !== nothing &&
        ncol(table) != expected_cols &&
        error((name, ncol(table), expected_cols))

    return TableSet(
        name,
        sheet_name,
        title_range === nothing ? nothing : String(title_range),
        ranges,
        table_range,
        shared_header_range === nothing ? nothing : String(shared_header_range),
        title,
        notes,
        table,
        parsed_header_rows,
    )
end

# Fixed-point, never scientific notation (a raw Float64 like 1234567.891
# otherwise prints as `1.234567891e6` in a Markdown table cell), and trimmed
# of display-only trailing zeros.
function _round_for_display(value; decimals::Integer = 4)
    (value isa AbstractFloat && isfinite(value)) || return value
    text = @sprintf("%.*f", decimals, value)
    text = replace(text, r"(\.\d*?)0+$" => s"\1")
    return replace(text, r"\.$" => "")
end

# Reader-facing preview: real cell values, sliced to the first `max_rows` and
# rounded for display, never the full un-rounded table. Wide tables scroll
# horizontally instead of being clipped (Documenter's own `.content table`
# CSS already applies `overflow-x: auto`); long tables are truncated by row.
function show_table(table_set::TableSet; max_rows::Integer = 10)
    rows, cols = size(table_set)
    location = escape_dollar_signs(
        "$(table_set.name): $rows rows × $cols columns [$(table_set.source_sheet)!$(table_set.table_range)]",
    )
    cols == 0 && return RawMarkdown(location)

    preview = rows > max_rows ? first(table_set.table, max_rows) : table_set.table
    note = rows > max_rows ? " (showing first $max_rows of $rows rows)" : ""
    rendered = markdown_table(
        preview;
        formatters = (value, _row, _column) -> _round_for_display(value),
    )
    return RawMarkdown(location * note * "\n\n" * rendered.text)
end

# A sheet section built from repeated table blocks renders through one call, because a
# Literate block displays only its final value and a loop over the blocks would discard
# every rendered table.
function show_table(table_sets::AbstractVector{TableSet}; max_rows::Integer = 10)
    rendered =
        [show_table(table_set; max_rows = max_rows).markdown for table_set in table_sets]
    return RawMarkdown(join(rendered, "\n\n"))
end

end # module WorkbookDocs
