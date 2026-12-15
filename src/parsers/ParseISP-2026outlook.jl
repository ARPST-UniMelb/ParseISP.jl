"""Source-faithful readers for the 2026 ISP core/sensitivity outlook, CDP, and static REZ identity tables."""

function _isp2026_outlook_label(value, column, source_id, worksheet_row)
    value isa AbstractString && !isempty(strip(value)) || throw(
        ArgumentError(
            "Source $(source_id) has a missing or blank `$(column)` value at workbook row " *
            "$(worksheet_row): $(repr(value)).",
        ),
    )
    return String(strip(value))
end

function _isp2026_outlook_optional_string(value, column, source_id, worksheet_row)
    value === missing && return missing
    value isa AbstractString || throw(
        ArgumentError(
            "Source $(source_id) has a non-string value for `$(column)` at workbook row " *
            "$(worksheet_row): $(repr(value)).",
        ),
    )
    text = strip(value)
    return isempty(text) ? missing : String(text)
end

function _isp2026_outlook_rows(
    workbook::XlsxWorkbook,
    spec::XlsxSourceSpec;
    complete_label_rows::Bool = false,
)
    cells = read_xlsx_cells(workbook, spec)
    size(cells, 2) == length(spec.columns) || throw(
        ArgumentError(
            "Source $(spec.id) returned $(size(cells, 2)) columns; expected $(length(spec.columns)).",
        ),
    )
    names_, start_row = _isp_exact_header(cells, spec)
    kept_rows = if complete_label_rows
        [local_row for local_row = 2:size(cells, 1) if all(_isp_present, cells[local_row, 1:4])]
    else
        [local_row for local_row = 2:size(cells, 1) if any(_isp_present, cells[local_row, :])]
    end
    source_rows = [start_row + local_row - 1 for local_row in kept_rows]
    return cells, names_, kept_rows, source_rows
end

"""Read one already-concrete outlook `XlsxSourceSpec` (Capacity/Storage Capacity/Storage
Energy/REZ Generation Capacity shape: label columns followed by financial-year numeric
columns), removing only physically blank data rows. Prepends only `source_row`; scenario
and sensitivity metadata are prepended by the calling wrapper."""
function _read_isp2026_outlook_table(
    workbook::XlsxWorkbook,
    spec::XlsxSourceSpec;
    complete_label_rows::Bool = false,
)
    cells, names_, kept_rows, source_rows =
        _isp2026_outlook_rows(workbook, spec; complete_label_rows)

    n_label =
        something(
            findfirst(column -> column.data_type !== nothing, spec.columns),
            length(names_) + 1,
        ) - 1
    label_names = names_[1:n_label]
    fy_names = names_[(n_label+1):end]

    columns = Pair{Symbol,Any}[:source_row=>source_rows]
    for (offset, name) in enumerate(label_names)
        push!(
            columns,
            Symbol(name) => [
                _isp2026_outlook_label(
                    cells[local_row, offset],
                    name,
                    spec.id,
                    source_rows[i],
                ) for (i, local_row) in enumerate(kept_rows)
            ],
        )
    end
    for (offset, name) in enumerate(fy_names)
        column_index = n_label + offset
        push!(
            columns,
            Symbol(name) => Union{Missing,Float64}[
                _isp2026_numeric(
                    cells[local_row, column_index],
                    name,
                    spec.id,
                    source_rows[i],
                ) for (i, local_row) in enumerate(kept_rows)
            ],
        )
    end
    table = DataFrame(columns; makeunique = false)
    return validate_source_columns(table, spec)
end

_read_isp2026_complete_label_outlook_table(workbook::XlsxWorkbook, spec::XlsxSourceSpec) =
    _read_isp2026_outlook_table(workbook, spec; complete_label_rows = true)

"""Read one already-concrete `CDPs` catalogue spec: `CDP`/`Description` are required
strings, every project column is `Union{Missing,String}`. Verifies literal `CDP4 (ODP)`
is present without selecting it."""
function _read_isp2026_cdp_table(workbook::XlsxWorkbook, spec::XlsxSourceSpec)
    cells, names_, kept_rows, source_rows = _isp2026_outlook_rows(workbook, spec)

    columns = Pair{Symbol,Any}[:source_row=>source_rows]
    cdp_values = String[]
    for (offset, name) in enumerate(names_)
        values = if offset <= 2
            [
                _isp2026_outlook_label(
                    cells[local_row, offset],
                    name,
                    spec.id,
                    source_rows[i],
                ) for (i, local_row) in enumerate(kept_rows)
            ]
        else
            Union{Missing,String}[
                _isp2026_outlook_optional_string(
                    cells[local_row, offset],
                    name,
                    spec.id,
                    source_rows[i],
                ) for (i, local_row) in enumerate(kept_rows)
            ]
        end
        offset == 1 && append!(cdp_values, values)
        push!(columns, Symbol(name) => values)
    end
    _ISP26_ODP in cdp_values || throw(
        ArgumentError(
            "Source $(spec.id) is missing the expected `$(_ISP26_ODP)` development path.",
        ),
    )

    table = DataFrame(columns; makeunique = false)
    return validate_source_columns(table, spec)
end

"""Read one already-concrete `Available CDPs` identifier spec (single `CDP` column).
Verifies literal `CDP4 (ODP)` is present without selecting it."""
function _read_isp2026_available_cdp_table(workbook::XlsxWorkbook, spec::XlsxSourceSpec)
    cells, names_, kept_rows, source_rows = _isp2026_outlook_rows(workbook, spec)
    values = [
        _isp2026_outlook_label(cells[local_row, 1], names_[1], spec.id, source_rows[i])
        for (i, local_row) in enumerate(kept_rows)
    ]
    _ISP26_ODP in values || throw(
        ArgumentError(
            "Source $(spec.id) is missing the expected `$(_ISP26_ODP)` development path.",
        ),
    )

    table = DataFrame(:source_row => source_rows, Symbol(names_[1]) => values)
    return validate_source_columns(table, spec)
end

_isp2026_core_workbook_name(scenario_id::Integer) = resolve_source_pattern(
    _ISP26_CORE_WORKBOOK;
    scenario = isp2026_scenario_label(Int(scenario_id)),
)

"""The specs in one Core scenario workbook: the sheets every scenario shares, and that
scenario's own `Timings`."""
_isp2026_core_workbook_specs(scenario_id::Integer) = [
    spec for spec in source_specs(2026) if spec isa XlsxSourceSpec && spec.workbook in
    (_ISP26_CORE_WORKBOOK, _isp2026_core_workbook_name(scenario_id))
]

"""Read one Core scenario workbook in one open."""
read_isp2026_core_workbook(
    root::AbstractString,
    scenario_id::Integer;
    tables::Symbol = :used,
) = _read_isp2026_core_workbook(
    root,
    scenario_id,
    _isp2026_core_workbook_specs(scenario_id);
    tables,
)

function _read_isp2026_core_workbook(root, scenario_id, specs; tables::Symbol = :used)
    path = normpath(root, _isp2026_core_workbook_name(scenario_id))
    isfile(path) || throw(ArgumentError("2026 ISP Core workbook not found: $(path)."))
    return ISP2026CoreWorkbook(Int(scenario_id), read_xlsx_sources(path, specs; tables))
end

function _isp2026_sensitivity_workbook_name(sensitivity::Symbol)
    for table in _ISP26_SENSITIVITY_TABLES
        table.id == sensitivity && return table.workbook
    end
    throw(
        ArgumentError(
            "Unsupported 2026 ISP sensitivity: $(repr(sensitivity)). Supported sensitivities: " *
            join(string.(ISP26_SENSITIVITIES), ", ") *
            ".",
        ),
    )
end

_isp2026_sensitivity_workbook_specs(sensitivity::Symbol) = [
    spec for spec in source_specs(2026) if spec isa XlsxSourceSpec &&
        spec.workbook == _isp2026_sensitivity_workbook_name(sensitivity)
]

"""Read one Step Change sensitivity workbook in one open."""
function read_isp2026_sensitivity_workbook(
    root::AbstractString,
    sensitivity::Symbol;
    tables::Symbol = :used,
)
    path = normpath(root, _isp2026_sensitivity_workbook_name(sensitivity))
    isfile(path) ||
        throw(ArgumentError("2026 ISP sensitivity workbook not found: $(path)."))
    return ISP2026SensitivityWorkbook(
        sensitivity,
        read_xlsx_sources(path, _isp2026_sensitivity_workbook_specs(sensitivity); tables),
    )
end

function _read_isp2026_core_table(core::ISP2026CoreWorkbook, spec_id::Symbol, reader)
    scenario = isp2026_scenario_label(core.scenario_id)
    table = reader(core, source_spec(spec_id, 2026))
    metadata = DataFrame(
        source_row = table.source_row,
        scenario_id = fill(core.scenario_id, nrow(table)),
        scenario = fill(String(scenario), nrow(table)),
    )
    return hcat(metadata, table[:, Not(:source_row)]; makeunique = false)
end

function _read_isp2026_sensitivity_table(
    workbook::ISP2026SensitivityWorkbook,
    id_suffix::Symbol,
    reader,
)
    label = isp2026_sensitivity_label(workbook.sensitivity)
    spec = source_spec(Symbol("sensitivity_$(workbook.sensitivity)_$(id_suffix)"), 2026)
    table = reader(workbook, spec)
    metadata = DataFrame(
        source_row = table.source_row,
        scenario_id = fill(2, nrow(table)),
        scenario = fill("Step Change", nrow(table)),
        sensitivity = fill(String(label), nrow(table)),
    )
    return hcat(metadata, table[:, Not(:source_row)]; makeunique = false)
end

"""Read `Capacity!A3:AC7737` for one core scenario (7,210 meaningful records, unit MW)."""
read_isp2026_core_capacity_outlook(core::ISP2026CoreWorkbook) =
    _read_isp2026_core_table(core, :core_capacity_outlook, _read_isp2026_outlook_table)

"""Read the hidden `Dispatchable Built!A3:AB6058` sheet for one core scenario.
The published values are cumulative capacity built by financial-year aggregate
accounting bucket; the first available financial year is 2026-27, so downstream
annual-delta audits must not silently interpret it as a build from zero."""
read_isp2026_core_dispatchable_built_outlook(core::ISP2026CoreWorkbook) =
    _read_isp2026_core_table(
        core,
        :core_dispatchable_built_outlook,
        _read_isp2026_outlook_table,
    )

"""Read the hidden `Dispatchable Retired!A3:AB5513` sheet for one core scenario.
The published values are cumulative retired dispatchable capacity by
financial-year aggregate accounting bucket and are retained as an independent
thermal buildout control."""
read_isp2026_core_dispatchable_retired_outlook(core::ISP2026CoreWorkbook) =
    _read_isp2026_core_table(
        core,
        :core_dispatchable_retired_outlook,
        _read_isp2026_complete_label_outlook_table,
    )

"""Read `Storage Capacity!A3:AB3432` for one core scenario (2,905 meaningful records, unit MW).
See `ISPdatabuilder.build_isp2026_storage_capacity_outlook_aux` for the combined, long-format
condensation across all three scenarios."""
read_isp2026_core_storage_capacity_outlook(core::ISP2026CoreWorkbook) =
    _read_isp2026_core_table(
        core,
        :core_storage_capacity_outlook,
        _read_isp2026_outlook_table,
    )

"""Read `Storage Energy!A3:AB3420` for one core scenario (2,895 meaningful records, unit GWh).
See `ISPdatabuilder.build_isp2026_storage_energy_outlook_aux` for the combined, long-format
condensation across all three scenarios."""
read_isp2026_core_storage_energy_outlook(core::ISP2026CoreWorkbook) =
    _read_isp2026_core_table(
        core,
        :core_storage_energy_outlook,
        _read_isp2026_outlook_table,
    )

"""Read `Electrolyzer Capacity!A3:AC1577` for one core scenario (1,050 meaningful records, unit
MW). Note the source sheet is spelled "Electrolyzer" (not "Electrolyser"). See
`ISPdatabuilder.build_isp2026_electrolyzer_capacity_outlook_aux` for the combined, wide Parquet
cache across all three scenarios."""
read_isp2026_core_electrolyzer_capacity_outlook(core::ISP2026CoreWorkbook) =
    _read_isp2026_core_table(
        core,
        :core_electrolyzer_capacity_outlook,
        _read_isp2026_outlook_table,
    )

"""Read `Electrolyzer Load!A3:AC2102` for one core scenario (1,575 meaningful records, unit
GWh). See `ISPdatabuilder.build_isp2026_electrolyzer_load_outlook_aux` for the combined,
wide Parquet cache across all three scenarios."""
read_isp2026_core_electrolyzer_load_outlook(core::ISP2026CoreWorkbook) =
    _read_isp2026_core_table(
        core,
        :core_electrolyzer_load_outlook,
        _read_isp2026_outlook_table,
    )

"""Read `REZ Generation Capacity!A3:AC8787` for one core scenario (8,750 meaningful records, unit MW)."""
read_isp2026_core_rez_generation_capacity(core::ISP2026CoreWorkbook) =
    _read_isp2026_core_table(
        core,
        :core_rez_generation_capacity,
        _read_isp2026_outlook_table,
    )

"""Read the hidden `Retirements!A3:AA632` sheet for one core scenario (station-level retirement
capacity outlook, unit MW). Station-level, not per-unit — see
`ISPdatabuilder.build_isp2026_retirements_aux` for the per-unit disaggregation."""
read_isp2026_core_retirements(core::ISP2026CoreWorkbook) =
    _read_isp2026_core_table(core, :core_retirements, _read_isp2026_outlook_table)

"""Read `CDPs!A3:Z38` for one core scenario (35 development-path records). Preserves every
observed CDP and verifies literal `CDP4 (ODP)` is present without selecting it."""
read_isp2026_core_cdps(core::ISP2026CoreWorkbook) =
    _read_isp2026_core_table(core, :core_cdps, _read_isp2026_cdp_table)

"""Read `Available CDPs!A3:A38` for one core scenario (35 available identifiers). Preserves
every observed identifier and verifies literal `CDP4 (ODP)` is present without selecting it."""
read_isp2026_core_available_cdps(core::ISP2026CoreWorkbook) =
    _read_isp2026_core_table(core, :core_available_cdps, _read_isp2026_available_cdp_table)

"""Read the Step Change `Capacity` table for one verified sensitivity workbook."""
read_isp2026_sensitivity_capacity(workbook::ISP2026SensitivityWorkbook) =
    _read_isp2026_sensitivity_table(workbook, :capacity, _read_isp2026_outlook_table)

"""Read the Step Change `Storage Capacity` table for one verified sensitivity workbook."""
read_isp2026_sensitivity_storage_capacity(workbook::ISP2026SensitivityWorkbook) =
    _read_isp2026_sensitivity_table(
        workbook,
        :storage_capacity,
        _read_isp2026_outlook_table,
    )

"""Read the Step Change `Storage Energy` table for one verified sensitivity workbook."""
read_isp2026_sensitivity_storage_energy(workbook::ISP2026SensitivityWorkbook) =
    _read_isp2026_sensitivity_table(workbook, :storage_energy, _read_isp2026_outlook_table)

"""Read the Step Change `REZ Generation Capacity` table for one verified sensitivity workbook."""
read_isp2026_sensitivity_rez_generation_capacity(workbook::ISP2026SensitivityWorkbook) =
    _read_isp2026_sensitivity_table(
        workbook,
        :rez_generation_capacity,
        _read_isp2026_outlook_table,
    )

"""Read the Step Change `CDPs` table for one verified sensitivity workbook. Preserves every
observed CDP and verifies literal `CDP4 (ODP)` is present without selecting it."""
read_isp2026_sensitivity_cdps(workbook::ISP2026SensitivityWorkbook) =
    _read_isp2026_sensitivity_table(workbook, :cdps, _read_isp2026_cdp_table)

"""Read the Step Change `Available CDPs` table for one verified sensitivity workbook. Preserves
every observed identifier and verifies literal `CDP4 (ODP)` is present without selecting it."""
read_isp2026_sensitivity_available_cdps(workbook::ISP2026SensitivityWorkbook) =
    _read_isp2026_sensitivity_table(
        workbook,
        :available_cdps,
        _read_isp2026_available_cdp_table,
    )

"""Read one core scenario's `Timings` buildout schedule (one row per selected
development-path option per CDP). Every published CDP survives this raw reader,
including non-ODP development paths; ODP-only filtering is a downstream concern
(see `build_isp2026_line_buildout_events`)."""
read_isp2026_core_timings(core::ISP2026CoreWorkbook) = _read_isp2026_core_table(
    core,
    Symbol("core_timings_$(core.scenario_id)"),
    _read_core_timings_table,
)

"""Read the static `Renewable energy zones!B6:E53` identity table (47 records)."""
function read_isp2026_renewable_energy_zones(inputs_workbook::ISP2026InputsWorkbook)
    spec = source_spec(:renewable_energy_zones, 2026)
    cells, names_, kept_rows, source_rows = _isp2026_outlook_rows(inputs_workbook, spec)

    columns = Pair{Symbol,Any}[:source_row=>source_rows]
    for (offset, name) in enumerate(names_)
        push!(
            columns,
            Symbol(name) => [
                _isp2026_outlook_label(
                    cells[local_row, offset],
                    name,
                    spec.id,
                    source_rows[i],
                ) for (i, local_row) in enumerate(kept_rows)
            ],
        )
    end
    table = DataFrame(columns; makeunique = false)
    return validate_source_columns(table, spec)
end

_isp_core_outlook_kinds(::Val{2026}) =
    (_CORE_OUTLOOK_KINDS..., :rez_capacity, :electrolyzer_capacity, :electrolyzer_load)
_isp_other_outlook_kinds(::Val{2026}) = (:retirements,)

function _read_isp_core_outlook(::Val{2026}, root, kind, scenario_id)
    id =
        kind === :rez_capacity ? :core_rez_generation_capacity :
        Symbol("core_", kind, "_outlook")
    spec = source_spec(id, 2026)
    # Each kind is cached on its own, so read only its sheet, with the reader its spec names.
    core = _read_isp2026_core_workbook(root, scenario_id, [spec])
    return select(getfield(ParseISP, spec.consumer)(core), Not(:source_row))
end

function _ensure_isp2026_retirements_aux(
    root;
    save_csv::Bool = false,
    reader = _read_isp2026_retirement_outlook,
)
    return _ensure_outlook_auxiliary(root, 2026, :retirements; save_csv) do
        reader(root)
    end
end
