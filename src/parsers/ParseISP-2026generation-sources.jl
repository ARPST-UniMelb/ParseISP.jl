function _validate_isp2026_existing_generation_qualifiers(cells, spec::XlsxSourceSpec)
    names = getfield.(spec.columns, :name)
    for (name, qualifiers) in _ISP26_EXISTING_GENERATION_QUALIFIERS
        column = findfirst(==(name), names)
        column === nothing &&
            throw(ArgumentError("Source $(spec.id) is missing qualified column `$(name)`."))
        for (header_row, expected) in qualifiers
            header_row <= size(cells, 1) || throw(
                ArgumentError(
                    "Source $(spec.id) is missing header row $(header_row) for `$(name)`.",
                ),
            )
            observed = _isp2026_header_text(cells[header_row, column])
            observed == expected || throw(
                ArgumentError(
                    "Source $(spec.id) has unexpected `$(name)` qualifier at workbook row $(header_row + 9): expected `$(expected)`, observed `$(observed)`.",
                ),
            )
        end
    end
    return nothing
end

function _validate_isp2026_generation_types(table, spec::XlsxSourceSpec)
    for column in spec.columns
        column.data_type === nothing && continue
        values = table[!, Symbol(column.name)]
        for (index, value) in enumerate(values)
            value === missing && continue
            valid =
                column.data_type == :Real ? value isa Number :
                column.data_type == :Integer ? value isa Integer : true
            valid || throw(
                ArgumentError(
                    "Source $(spec.id) has invalid $(column.data_type) `$(column.name)` at source row $(table.source_row[index]): $(repr(value)).",
                ),
            )
        end
    end
    return table
end

function _read_isp2026_generation_table(
    inputs_workbook::ISP2026InputsWorkbook,
    spec::XlsxSourceSpec;
    header_rows::Integer = 1,
    validate_types::Bool = false,
)
    cells = read_xlsx_cells(inputs_workbook, spec)
    if spec.id === :coal_minimum_stable_level
        parent_header = _isp2026_header_text(cells[1, 4])
        parent_header == "Minimum Stable Level (MW)" || throw(
            ArgumentError(
                "Source $(spec.id) expected parent header `Minimum Stable Level (MW)`, " *
                "observed `$(parent_header)`.",
            ),
        )
    end
    table = _isp2026_table_rows(cells, spec, header_rows)
    return validate_types ? _validate_isp2026_generation_types(table, spec) : table
end

"""Read `Existing Gen Data Summary!B10:AT738`, including all four status classes and its three header layers."""
function read_isp2026_existing_generator_summary(inputs_workbook::ISP2026InputsWorkbook)
    spec = source_spec(:existing_generator_summary, 2026)
    cells = read_xlsx_cells(inputs_workbook, spec)
    _validate_isp2026_existing_generation_qualifiers(cells, spec)
    table = _isp2026_table_rows(cells, spec, 3)
    return _validate_isp2026_generation_types(table, spec)
end

function _validate_isp2026_seasonal_rating_headers(cells, spec::XlsxSourceSpec)
    size(cells, 1) >= 2 ||
        throw(ArgumentError("Source $(spec.id) is missing its two header rows."))
    size(cells, 2) == length(spec.columns) || throw(
        ArgumentError(
            "Source $(spec.id) returned $(size(cells, 2)) columns; expected $(length(spec.columns)).",
        ),
    )
    cells[2, 1:4] == Any["IASR ID", "Power Station", "Status", "Region"] ||
        throw(ArgumentError("Source $(spec.id) has unexpected identity headers."))
    for (start, label) in ((5, "Summer Peak"), (15, "Summer Typical"), (25, "Winter"))
        _isp2026_header_text(cells[1, start]) == label ||
            throw(ArgumentError("Source $(spec.id) is missing the $(label) header."))
        for (offset, financial_year) in enumerate(_ISP26_SEASONAL_RATING_FINANCIAL_YEARS)
            column = start + offset - 1
            expected =
                label == "Winter" ? string(parse(Int, first(financial_year, 4))) :
                financial_year
            observed = _isp2026_header_text(cells[2, column])
            observed == expected || throw(
                ArgumentError(
                    "Source $(spec.id) has unexpected $(label) year at column $(column): expected $(expected), observed $(cells[2, column]).",
                ),
            )
        end
    end
    return nothing
end

"""Read `Seasonal ratings!B43:AI770`, preserving calendar-year Winter columns."""
function read_isp2026_seasonal_ratings(inputs_workbook::ISP2026InputsWorkbook)
    spec = source_spec(:seasonal_ratings, 2026)
    cells = read_xlsx_cells(inputs_workbook, spec)
    _validate_isp2026_seasonal_rating_headers(cells, spec)
    table = _isp2026_table_data_rows(cells, spec, 2)
    return _validate_isp2026_generation_types(table, spec)
end

"""Read seasonal MW with Summer FY-start and Winter calendar-year `rating_year` keys."""
function read_isp2026_generator_seasonal_ratings(inputs_workbook::ISP2026InputsWorkbook)
    spec = source_spec(:generator_seasonal_ratings, 2026)
    cells = read_xlsx_cells(inputs_workbook, spec)
    _validate_isp2026_seasonal_rating_headers(cells, source_spec(:seasonal_ratings, 2026))
    blocks = ((:peak, 5), (:summer, 15), (:winter, 25))
    years = parse.(Int, first.(_ISP26_SEASONAL_RATING_FINANCIAL_YEARS, 4))
    year_columns = (years, years, years)

    return rename!(
        _seasonal_rating_rows(cells, spec, blocks, year_columns; key_column = 1),
        :asset_key => Symbol("IASR ID"),
    )
end

function read_isp2026_technology_seasonal_ratings(inputs_workbook::ISP2026InputsWorkbook)
    spec = source_spec(:seasonal_ratings_new_generation_technology_seasonal_ratings, 2026)
    return _technology_seasonal_rating_rows(read_xlsx_cells(inputs_workbook, spec), spec)
end

read_isp2026_generator_reliability_long_duration(inputs_workbook::ISP2026InputsWorkbook) =
    _read_isp2026_generation_table(
        inputs_workbook,
        source_spec(:generator_reliability_long_duration, 2026),
    )

read_isp2026_generator_reliability_outage_rates(inputs_workbook::ISP2026InputsWorkbook) =
    _read_isp2026_generation_table(
        inputs_workbook,
        source_spec(:generator_reliability_outage_rates, 2026),
    )

read_isp2026_generator_reliability_new_entrants(inputs_workbook::ISP2026InputsWorkbook) =
    _read_isp2026_generation_table(
        inputs_workbook,
        source_spec(:generator_reliability_new_entrants, 2026),
    )

read_isp2026_generator_retirement(inputs_workbook::ISP2026InputsWorkbook) =
    _read_isp2026_generation_table(
        inputs_workbook,
        source_spec(:generator_retirement, 2026),
    )

read_isp2026_coal_minimum_stable_level(inputs_workbook::ISP2026InputsWorkbook) =
    _read_isp2026_generation_table(
        inputs_workbook,
        source_spec(:coal_minimum_stable_level, 2026);
        header_rows = 2,
    )

read_isp2026_gpg_minimum_stable_level(inputs_workbook::ISP2026InputsWorkbook) =
    _read_isp2026_generation_table(
        inputs_workbook,
        source_spec(:gpg_minimum_stable_level, 2026),
    )

read_isp2026_new_gpg_minimum_stable_level(inputs_workbook::ISP2026InputsWorkbook) =
    _read_isp2026_generation_table(
        inputs_workbook,
        source_spec(:new_gpg_minimum_stable_level, 2026),
    )

read_isp2026_generator_max_ramp_rates(inputs_workbook::ISP2026InputsWorkbook) =
    _read_isp2026_generation_table(
        inputs_workbook,
        source_spec(:generator_max_ramp_rates, 2026),
    )

read_isp2026_new_generator_max_ramp_rates(inputs_workbook::ISP2026InputsWorkbook) =
    _read_isp2026_generation_table(
        inputs_workbook,
        source_spec(:new_generator_max_ramp_rates, 2026),
    )

read_isp2026_generator_emissions_intensity(inputs_workbook::ISP2026InputsWorkbook) =
    _read_isp2026_generation_table(
        inputs_workbook,
        source_spec(:generator_emissions_intensity, 2026);
        validate_types = true,
    )

read_isp2026_new_entrant_emissions_intensity(inputs_workbook::ISP2026InputsWorkbook) =
    _read_isp2026_generation_table(
        inputs_workbook,
        source_spec(:new_entrant_emissions_intensity, 2026);
        validate_types = true,
    )

read_isp2026_generator_maximum_capacity(inputs_workbook::ISP2026InputsWorkbook) =
    _read_isp2026_generation_table(
        inputs_workbook,
        source_spec(:generator_maximum_capacity, 2026);
        validate_types = true,
    )

read_isp2026_new_entrant_maximum_capacity(inputs_workbook::ISP2026InputsWorkbook) =
    _read_isp2026_generation_table(
        inputs_workbook,
        source_spec(:new_entrant_maximum_capacity, 2026);
        validate_types = true,
    )

function read_isp2026_new_entrant_data_summary(inputs_workbook::ISP2026InputsWorkbook)
    return _read_isp2026_generation_table(
        inputs_workbook,
        source_spec(:new_entrant_data_summary, 2026);
        header_rows = 3,
        validate_types = true,
    )
end

read_isp2026_generator_fixed_opex(inputs_workbook::ISP2026InputsWorkbook) =
    _read_isp2026_generation_table(
        inputs_workbook,
        source_spec(:generator_fixed_opex, 2026);
        header_rows = 2,
        validate_types = true,
    )

read_isp2026_generator_variable_opex(inputs_workbook::ISP2026InputsWorkbook) =
    _read_isp2026_generation_table(
        inputs_workbook,
        source_spec(:generator_variable_opex, 2026);
        header_rows = 2,
        validate_types = true,
    )

read_isp2026_generator_heat_rates(inputs_workbook::ISP2026InputsWorkbook) =
    _read_isp2026_generation_table(
        inputs_workbook,
        source_spec(:generator_heat_rates, 2026);
        validate_types = true,
    )

"""Read existing/committed/anticipated/additional generator auxiliary load (% of generation)."""
read_isp2026_generator_auxiliary_load(inputs_workbook::ISP2026InputsWorkbook) =
    _read_isp2026_generation_table(
        inputs_workbook,
        source_spec(
            :auxiliary_existing_committed_anticipated_and_additional_generators_auxiliary_load,
            2026,
        );
        validate_types = true,
    )

"""Read existing/committed/anticipated/additional generator fuel price for the workbook's selected scenario."""
read_isp2026_generator_fuel_price(inputs_workbook::ISP2026InputsWorkbook) =
    _read_isp2026_generation_table(
        inputs_workbook,
        source_spec(:generator_fuel_price, 2026);
        validate_types = true,
    )

"""Build the named-asset inventory from its owning sheets.

Identity columns come from the `Summary Mapping` named-asset section and installed MW
and storage MWh from `Maximum capacity`, keyed by IASR ID. Operating, outage and
economic values are left out, because the Generator builder reads them from their own
source sheets.
"""
function build_isp2026_named_asset_inventory(mapping::DataFrame, capacity::DataFrame)
    capacity_rows = Dict(
        String(key) => row for
        (row, key) in enumerate(capacity."IASR ID") if !ismissing(key)
    )
    keys = String.(mapping."IASR ID / DLT names")
    capacity_values(column) = [
        haskey(capacity_rows, key) ? capacity[capacity_rows[key], column] : missing for
        key in keys
    ]
    return DataFrame(
        "source_row" => mapping.source_row,
        "IASR ID" => keys,
        "Power Station" => mapping."Power Station",
        "Technology Type" => mapping."Technology Type",
        "Fuel Type" => mapping."Fuel type",
        "Region" => mapping."Region",
        "Sub-region" => mapping."Sub-region",
        "REZ Location" => mapping."REZ Location",
        "REZ ID" => mapping."REZ ID",
        "Status" => mapping."Status",
        "Regional build cost zone" => mapping."Regional build cost zone",
        "Maximum capacity (MW)" => capacity_values("Installed capacity (MW)"),
        "Storage capacity (MWh)" => capacity_values("Storage Capacity (MWh)"),
    )
end

# Index a raw workbook table by its first column, taking the first match and ignoring
# case like XLOOKUP and MATCH; row 1 holds the column headers.
function _isp2026_lookup_table(cells)
    rows = Dict{String,Int}()
    for row = 2:size(cells, 1)
        _isp_present(cells[row, 1]) &&
            get!(rows, lowercase(strip(string(cells[row, 1]))), row)
    end
    headers = [lowercase(_isp2026_header_text(value)) for value in cells[1, :]]
    return (cells = cells, headers = headers, rows = rows)
end

function _isp2026_lookup(table, key, column::Integer)
    row = get(table.rows, lowercase(key), nothing)
    return row === nothing ? missing : table.cells[row, column]
end

# A missing column gives `missing`, as Excel's MATCH gives #N/A, e.g. a technology
# with no `Locational Cost Factors` column.
function _isp2026_lookup(table, key, header::AbstractString)
    column = findfirst(==(lowercase(header)), table.headers)
    return column === nothing ? missing : _isp2026_lookup(table, key, column)
end

_isp2026_product(values...) = all(value -> value isa Real, values) ? *(values...) : missing

"""Build the New Entrant candidate economics from their owning sheets.

Each column follows the `New Entrant Data Summary` formula for that column, keyed by the
candidate's IASR ID, technology and build-cost zone from `Summary Mapping`.
"""
function build_isp2026_new_entrant_economics(inputs_workbook::ISP2026InputsWorkbook)
    mapping = read_isp2026_summary_mapping_section(
        inputs_workbook,
        :summary_mapping_new_entrant_assets,
    )
    table(id) =
        _isp2026_lookup_table(read_xlsx_cells(inputs_workbook, source_spec(id, 2026)))
    capacity = table(:new_entrant_maximum_capacity)
    locational = table(:new_entrant_locational_cost_factors)
    fixed_opex = table(:new_entrant_fixed_opex)
    variable_opex = table(:new_entrant_variable_opex)
    heat_rates = table(:new_entrant_heat_rates)
    auxiliary = table(:auxiliary_new_entrant_auxiliary_load)
    fuel_price = table(:new_entrant_fuel_price)
    emissions = table(:new_entrant_emissions_intensity)
    biomethane = table(:gpg_biomethane_emissions_factor)
    lives = table(:lead_time_and_project_life)
    # NOTE: Preserve `New Entrant Data Summary` gas emissions scaled by AO10:AO11
    # (Step Change, 2033-34); named generators use unscaled
    # `Emissions intensity`.
    # TODO: Publish scenario/FY CO2 schedules as PLEXOS does, replacing each
    # generator's static value.
    gas_factor = _isp2026_lookup(biomethane, "Step Change", "2033-34")
    gas = ("OCGT (small GT)", "OCGT (large GT)", "CCGT", "CCGT with CCS")
    rows = map(eachrow(mapping)) do asset
        key = strip(string(asset."IASR ID / DLT names"))
        technology = strip(string(asset."Technology Type"))
        lcf = _isp2026_lookup(
            locational,
            strip(string(asset."Regional build cost zone")),
            technology,
        )
        vom = _isp2026_product(_isp2026_lookup(variable_opex, technology, 2), lcf)
        heat_rate = _isp2026_lookup(heat_rates, technology, 2)
        fuel_cost = _isp2026_lookup(fuel_price, key, "2025-26")
        emission = _isp2026_lookup(emissions, technology, 2)
        (;
            source_row = asset.source_row,
            Symbol("IASR ID") => key,
            Symbol("Maximum capacity (MW)") => _isp2026_lookup(capacity, technology, 2),
            Symbol("FOM (\$/kW/annum)") =>
                _isp2026_product(_isp2026_lookup(fixed_opex, technology, 2), lcf),
            Symbol("VOM \n(\$/MWh sent-out)") => vom,
            Symbol("Heat rate\n(GJ/MWh HHV s.o.)") => heat_rate,
            Symbol("Fuel cost (\$/GJ)1") => fuel_cost,
            Symbol("Scope 1 Emissions (kg/MWh)") =>
                (technology in gas ? _isp2026_product(gas_factor, emission) : emission),
            Symbol("Auxiliary load (% of nameplate capacity)") =>
                _isp2026_lookup(auxiliary, technology, 2),
            Symbol("SRMC (\$/MWh)") => _isp2026_product(heat_rate, fuel_cost) + vom,
            Symbol("Technical life (years)") => _isp2026_lookup(lives, technology, 7),
        )
    end
    return DataFrame(rows)
end

# Every Summary Mapping section shares the header rows at the top of the named-asset section.
function _read_isp2026_summary_mapping_section(inputs_workbook, section)
    spec = source_spec(section.id, 2026)
    observed = _isp2026_header_text(inputs_workbook[spec.id].title)
    observed == section.title || throw(
        ArgumentError(
            "Source $(spec.id) has an unexpected section title at row $(section.title_row): " *
            "expected $(repr(section.title)), observed $(repr(observed)).",
        ),
    )
    _isp2026_validate_headers(inputs_workbook[:summary_mapping_named_assets].cells, spec, 3)
    header_rows = section.source_section == :named_asset ? 3 : 0
    table = _isp2026_table_data_rows(inputs_workbook[spec.id].cells, spec, header_rows)
    table = table[_isp_present.(table.RowID), :]
    table.source_section = fill(section.source_section, nrow(table))
    return table
end

function read_isp2026_summary_mapping_section(
    inputs_workbook::ISP2026InputsWorkbook,
    source_id::Symbol,
)
    section = only(filter(s -> s.id == source_id, _ISP26_SUMMARY_MAPPING_SECTIONS))
    return _read_isp2026_summary_mapping_section(inputs_workbook, section)
end

function read_isp2026_generator_summary_mapping(inputs_workbook::ISP2026InputsWorkbook)
    return vcat(
        [
            _read_isp2026_summary_mapping_section(inputs_workbook, section) for
            section in _ISP26_SUMMARY_MAPPING_SECTIONS
        ]...;
        cols = :setequal,
    )
end

"""Read 2026 generator tables, using the 2024 and 2019 workbooks for missing minimum up and down times. Pass `reliability` to reuse outage rates."""
function read_isp2026_generator_sources(
    workbook,
    legacy_2024_workbook,
    legacy_2019_workbook;
    reliability = read_isp2026_generator_reliability_outage_rates(workbook),
)
    return (
        # NOTE: The 2026 ISP has no minimum up or down times, so ParseISP reuses the
        # 2024 and 2019 workbooks.
        min_up_down_time = generator_min_up_down_time(
            legacy_2024_workbook,
            legacy_2019_workbook,
        ),
        emissions = read_isp2026_generator_emissions_intensity(workbook),
        reliability = reliability,
        summary_mapping = read_isp2026_generator_summary_mapping(workbook),
        operation = [
            read_isp2026_coal_minimum_stable_level(workbook),
            read_isp2026_gpg_minimum_stable_level(workbook),
            read_isp2026_generator_max_ramp_rates(workbook),
        ],
        fixed_opex = read_isp2026_generator_fixed_opex(workbook),
        variable_opex = read_isp2026_generator_variable_opex(workbook),
        heat_rates = read_isp2026_generator_heat_rates(workbook),
        auxiliary = read_isp2026_generator_auxiliary_load(workbook),
        fuel_price = read_isp2026_generator_fuel_price(workbook),
    )
end
