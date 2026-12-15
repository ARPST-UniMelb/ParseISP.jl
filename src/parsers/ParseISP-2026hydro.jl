"""Source-faithful readers for the 2026 ISP hydro workbook and model hydro trace files."""

const _ISP26_HYDRO_SCHEME_BLOCKS = [
    (:hydro_inflow_blowering, "Blowering", "GL"),
    (:hydro_inflow_hume, "Hume", "GL"),
    (:hydro_inflow_eildon, "Eildon", "GL"),
    (:hydro_inflow_dartmouth, "Dartmouth", "GL"),
    (:hydro_inflow_kareeya, "Kareeya", "GL"),
    (:hydro_inflow_barron_gorge, "Barron Gorge (Kuranda Weir)", "GL"),
    (:hydro_inflow_tasmania, "Hydro Tasmania Scheme", "GWh"),
    (:hydro_inflow_snowy_net, "Representative Net Inflows", "GL"),
]

function _isp2026_hydro_reference_year(value, source_id, worksheet_row)
    if value isa AbstractString
        text = strip(value)
        text == "2007 (Dry)" && return text
        throw(
            ArgumentError(
                "Source $(source_id) has an unexpected reference-year label at workbook row " *
                "$(worksheet_row): $(repr(value)).",
            ),
        )
    end
    value isa Real || throw(
        ArgumentError(
            "Source $(source_id) has a non-numeric reference year at workbook row " *
            "$(worksheet_row): $(repr(value)).",
        ),
    )
    return string(Int(value))
end

function _read_isp2026_hydro_scheme_block(
    inputs_workbook::ISP2026InputsWorkbook,
    source_id::Symbol,
    hydro_source::AbstractString,
    source_unit::AbstractString,
)
    spec = source_spec(source_id, 2026)
    cells = read_xlsx_cells(inputs_workbook, spec)
    names_, start_row = _isp_exact_header(cells, spec)

    data_rows = collect(2:size(cells, 1))
    n = length(data_rows)
    fy_names = names_[2:(end-1)]
    total_name = names_[end]

    source_rows = [start_row + row - 1 for row in data_rows]
    reference_years = [
        _isp2026_hydro_reference_year(cells[row, 1], spec.id, source_rows[i]) for
        (i, row) in enumerate(data_rows)
    ]

    columns = Pair{Symbol,Any}[
        :source_id=>fill(string(spec.id), n),
        :source_row=>source_rows,
        :hydro_source=>fill(String(hydro_source), n),
        :source_unit=>fill(String(source_unit), n),
        Symbol(names_[1])=>reference_years,
    ]
    for (offset, name) in enumerate(fy_names)
        column_index = 1 + offset
        push!(
            columns,
            Symbol(name) => [
                _isp2026_numeric(cells[row, column_index], name, spec.id, source_rows[i]) for (i, row) in enumerate(data_rows)
            ],
        )
    end
    push!(
        columns,
        Symbol(total_name) => [
            _isp2026_numeric(
                cells[row, length(names_)],
                total_name,
                spec.id,
                source_rows[i],
            ) for (i, row) in enumerate(data_rows)
        ],
    )

    table = DataFrame(columns; makeunique = false)
    return validate_source_columns(table, spec)
end

"""Read all eight `Hydro Scheme Inflows` physical blocks, concatenated with block identity and unit preserved."""
function read_isp2026_hydro_scheme_inflows(inputs_workbook::ISP2026InputsWorkbook)
    blocks = [
        _read_isp2026_hydro_scheme_block(
            inputs_workbook,
            source_id,
            hydro_source,
            source_unit,
        ) for (source_id, hydro_source, source_unit) in _ISP26_HYDRO_SCHEME_BLOCKS
    ]
    return vcat(blocks...)
end

"""Discover every hydro trace CSV released for one core scenario (23 files: no cap, no fallback)."""
function discover_isp2026_hydro_trace_files(root::AbstractString, scenario_id::Integer)
    scenario = isp2026_scenario_label(Int(scenario_id))
    return _isp2026_trace_discover(root, source_spec(:hydro_traces, 2026), scenario)
end

function _isp2026_hydro_trace_filename_metadata(
    path::AbstractString,
    family::AbstractString,
)
    m = _isp2026_filename_match(
        path,
        Regex("^" * family * raw"_(.+)_RefYear(\d+)_Flat\.csv$"),
        "`$(family)_<asset>_RefYear<year>_Flat.csv` hydro trace",
    )
    return String(m.captures[1]), parse(Int, m.captures[2])
end

function _isp2026_hydro_max_energy_year_filename_metadata(path::AbstractString)
    m = _isp2026_filename_match(
        path,
        r"^MaxEnergyYear_RefYear(\d+)_Flat\.csv$",
        "`MaxEnergyYear_RefYear<year>_Flat.csv` hydro trace",
    )
    return parse(Int, m.captures[1])
end

function _isp2026_hydro_trace_metadata(
    source_file,
    scenario_id,
    scenario,
    hydro_asset,
    reference_year,
    n,
)
    metadata = _isp2026_trace_metadata_table(
        source_file,
        scenario_id,
        scenario,
        (; hydro_asset, reference_year),
        2:(n+1),
    )
    metadata.source_unit = Union{Missing,String}[missing for _ = 1:n]
    return metadata
end

"""Read one hydro trace named `<family>_<asset>_RefYear<year>_Flat.csv` with `read`, and
prefix its filename metadata. `read(path, source_file)` returns the source columns."""
function _read_isp2026_hydro_asset_trace(read, path, scenario_id, family, label)
    _source_trace_present(path) ||
        throw(ArgumentError("2026 ISP hydro $(label) trace file not found: $(path)."))
    source_file = basename(path)
    hydro_asset, reference_year = _isp2026_hydro_trace_filename_metadata(path, family)
    raw = read(path, source_file)
    metadata = _isp2026_hydro_trace_metadata(
        source_file,
        scenario_id,
        isp2026_scenario_label(Int(scenario_id)),
        hydro_asset,
        reference_year,
        nrow(raw),
    )
    return hcat(metadata, raw; makeunique = false)
end

"""Read a per-day trace whose columns are exactly `Year, Month, Day, <value_column>`."""
function _read_isp2026_hydro_day_columns(path, source_file, value_column, label)
    raw = _read_source_trace(path)
    expected = ["Year", "Month", "Day", value_column]
    string.(names(raw)) == expected || throw(
        ArgumentError(
            "Source $(source_file) has unexpected columns for a $(label) natural inflow " *
            "trace: expected $(expected), observed $(string.(names(raw))).",
        ),
    )
    _validate_unique_source_dates(raw, source_file)
    return raw
end

"""Read one `DailyNaturalInflow_*` trace: `Year, Month, Day, Inflows`."""
read_isp2026_hydro_daily_trace(path::AbstractString, scenario_id::Integer) =
    _read_isp2026_hydro_asset_trace(
        (path, file) -> _read_isp2026_hydro_day_columns(path, file, "Inflows", "daily"),
        path,
        scenario_id,
        "DailyNaturalInflow",
        "daily",
    )

"""Read one `HalfHourlyNaturalInflow_*` trace: `Year, Month, Day, 01..48`."""
read_isp2026_hydro_halfhourly_trace(path::AbstractString, scenario_id::Integer) =
    _read_isp2026_hydro_asset_trace(
        (path, file) -> _isp2026_read_halfhour_csv(
            path,
            "Source $(file) half-hourly natural inflow trace",
        ),
        path,
        scenario_id,
        "HalfHourlyNaturalInflow",
        "half-hourly",
    )

"""Read one filename-labelled `MonthlyNaturalInflow_*` trace whose verified shape is daily-cadence
`Year, Month, Day, 1`; the literal last column is normalized to `value` without inferring monthly cadence."""
read_isp2026_hydro_daily_value_trace(path::AbstractString, scenario_id::Integer) =
    _read_isp2026_hydro_asset_trace(
        (path, file) -> rename!(
            _read_isp2026_hydro_day_columns(
                path,
                file,
                "1",
                "filename-labelled monthly (verified daily-shaped)",
            ),
            "1" => "value",
        ),
        path,
        scenario_id,
        "MonthlyNaturalInflow",
        "daily-value",
    )

"""Read the single `MaxEnergyYear_*` trace: `Year` plus every literal plant/asset column in source order."""
function read_isp2026_hydro_max_energy_year(path::AbstractString, scenario_id::Integer)
    scenario = isp2026_scenario_label(Int(scenario_id))
    _source_trace_present(path) || throw(
        ArgumentError("2026 ISP hydro max-energy-year trace file not found: $(path)."),
    )
    source_file = basename(path)
    reference_year = _isp2026_hydro_max_energy_year_filename_metadata(path)

    raw = _read_source_trace(path)
    isempty(names(raw)) && throw(
        ArgumentError("Source $(source_file) has no columns for a max-energy-year trace."),
    )
    string(names(raw)[1]) == "Year" || throw(
        ArgumentError(
            "Source $(source_file) has an unexpected first column for a max-energy-year trace: " *
            "expected `Year`, observed `$(names(raw)[1])`.",
        ),
    )

    seen = Set{Any}()
    for row in axes(raw, 1)
        year = raw.Year[row]
        year in seen && throw(
            ArgumentError(
                "Source $(source_file) has a duplicate source key at source row $(row + 1): Year $(year).",
            ),
        )
        push!(seen, year)
    end

    metadata = _isp2026_hydro_trace_metadata(
        source_file,
        scenario_id,
        scenario,
        "MaxEnergyYear",
        reference_year,
        nrow(raw),
    )
    return hcat(metadata, raw; makeunique = false)
end
