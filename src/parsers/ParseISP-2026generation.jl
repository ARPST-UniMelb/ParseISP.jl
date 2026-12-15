"""Source-faithful readers for the 2026 ISP generation inventory tables."""

const _ISP26_GENERATOR_FIELDS = (
    tech = ("Technology Type", "Technology", :technology_type, :tech),
    pmax = ("Maximum capacity (MW)", :maximum_capacity_mw, :pmax),
    pmin = (
        "Minimum Stable Limit",
        "Minimum Continuous Operating Level",
        "Min Stable Level (MW)",
        :minimum_stable_level,
        :pmin,
    ),
    rup = ("Max Ramp Up (MW/min)", :max_ramp_up, :rup),
    rdw = ("Max Ramp Down (MW/min)", :max_ramp_down, :rdw),
    co2 = (
        "Scope 1 Emissions (kg/MWh)",
        "Scope 1 emissions intensity (kg/MWh as-gen)",
        :scope_1_emissions,
        :co2,
    ),
)

# NOTE: The 2026 workbook mislabels Newport (NPS) and Torrens Island B
# (TORRB1-4) as `CCGT - Steam Turbine` (Summary Mapping E127, E166:E169).
# A combined cycle uses gas-turbine exhaust to raise steam. These units burn gas
# in boilers and have no gas turbines; the 2024 workbook and 2026 maintenance
# category (O127, O166:O169) call them `Gas-powered steam turbine`.
# IASR IDs distinguish these `ST`/`GPST` units from real CCGT steam stages
# sharing the 2026 technology label.
# https://www.aemo.com.au/-/media/files/major-publications/isp/2026/supporting-materials/2026-isp-inputs-and-assumptions-workbook.xlsm
const _ISP26_STANDALONE_GAS_STEAM_IDS = Set(("NPS", "TORRB1", "TORRB2", "TORRB3", "TORRB4"))

# 2026 ISP has no native source for these fields; shared 2024 ISP conventions supply the values.
# This adapter only translates 2026 technology/fuel labels to those shared keys.

const _ISP26_IASR_COLUMNS = ("IASR ID", "IASR ID / DLT names", :iasr_id)
const _ISP26_RELIABILITY_PROPERTIES = (
    fullout = ("Full outage (% of time)", :fullout),
    partialout = ("Partial outage (% of time)", :partialout),
    derate = ("Partial Outage Derating Factor (%)", :derate),
    mttrfull = ("Full outage MTTR (hrs)", :mttrfull),
    mttrpart = ("Partial outage MTTR (hrs)", :mttrpart),
)

const _ISP26_GENERATOR_FUTURE_STATUSES =
    Set(["Committed", "Anticipated", "Additional policy-supported project"])
const _ISP26_GENERATOR_PRECOMMISSION_DATE = DateTime(2020, 1, 1)

"""Return the IASR IDs of named 2026 ISP assets that are not built yet."""
_isp2026_future_asset_keys(catalogue::DataFrame) = Set(
    String(row.asset_key) for
    row in eachrow(catalogue) if row.source_section == :named_asset &&
        !ismissing(row.status) &&
        row.status in _ISP26_GENERATOR_FUTURE_STATUSES
)

# Keep the two historical station aliases visually aligned as source mappings.
"""Map 2026 ISP ODP VRE technologies to existing-inventory and schedule identities."""
const ISP26_VRE_CROSSWALK = (
    (
        odp_technology = "Utility-scale solar",
        inventory_technology = "Large scale Solar PV",
        schedule_technology = :solar,
        fuel = "Solar",
        prefix = "LSPV",
    ),
    (
        odp_technology = "Wind",
        inventory_technology = "Wind",
        schedule_technology = :wind,
        fuel = "Wind",
        prefix = "WIND",
    ),
    # The shared model has one wind aggregate, so offshore outlook rows use the
    # same schedule family.
    (
        odp_technology = "Offshore wind",
        inventory_technology = nothing,
        schedule_technology = :wind,
        fuel = "Wind",
        prefix = "WIND",
    ),
)

const ISP26_UTILITY_VRE_SOURCE_UNIT = "fraction"
# NOTE: Some AEMO 2026 traces have fractions above 1.0, such as 1.001 in
# `Bomen_SAT_RefYear2017.csv` (source row 2743, half-hour 20) and up to about 1.048941 in
# REZ CST traces. The fractions are kept as AEMO publishes them and are not clipped to 1.0.
# A fraction above 1.0 is either an error in the AEMO trace or a sign that the aggregate's
# VRE mix does not match its traces after thinning, which is worth investigating rather
# than hiding.
const ISP26_UTILITY_VRE_TIME_ANCHOR = :beginning_of_period
const _ISP26_SOLAR_REZ_TRACE_TECHNOLOGY = "SAT"

"""First 2026 ISP ODP financial year, used to tag existing-capacity reconciliation gaps."""
const ISP26_ODP_BASE_FINANCIAL_YEAR = "2025-26"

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

_isp2026_generator_seasonal_rating_indexes(seasonal_ratings::DataFrame) =
    _seasonal_rating_indexes(
        seasonal_ratings;
        key_column = Symbol("IASR ID"),
        source_label = :isp2026_generator_seasonal_ratings,
    )

"""Read year-independent 2026 technology percentages from their owning seasonal table."""
function read_isp2026_technology_seasonal_ratings(inputs_workbook::ISP2026InputsWorkbook)
    spec = source_spec(:seasonal_ratings_new_generation_technology_seasonal_ratings, 2026)
    return _technology_seasonal_rating_rows(read_xlsx_cells(inputs_workbook, spec), spec)
end

"""Keep raw IASR IDs and installed MW, take static capacity from `unit_capacity` (IASR ID =>
MW) where it has the asset and from installed MW otherwise, and record each asset's highest
seasonal rating and the larger of the two (`seasonal_envelope_mw`) for Core accounting.
`canonical_capacity` supplies resolved join keys in the same row order as `capacity`."""
function normalize_isp2026_generator_maximum_capacity_source(
    capacity::DataFrame,
    seasonal_ratings::DataFrame,
    canonical_capacity::DataFrame;
    unit_capacity::AbstractDict = Dict{String,Float64}(),
)
    # Canonical keys join seasonal ratings; raw identifiers remain source evidence.
    result = copy(capacity, copycols = true)
    key_column = _isp_column(
        result,
        _ISP26_IASR_COLUMNS,
        :isp2026_generator_maximum_capacity;
        required = true,
    )
    installed_column = _isp_column(
        result,
        ("Installed capacity (MW)",),
        :isp2026_generator_maximum_capacity;
        required = true,
    )
    raw_capacity = Union{Missing,Float64}[missing for _ in axes(result, 1)]
    seasonal_max = Union{Missing,Float64}[missing for _ in axes(result, 1)]
    seasonal_source_row = Union{Missing,Int}[missing for _ in axes(result, 1)]
    static_capacity = Union{Missing,Float64}[missing for _ in axes(result, 1)]
    seasonal_envelope = Union{Missing,Float64}[missing for _ in axes(result, 1)]
    seasonal_indexes = _isp2026_generator_seasonal_rating_indexes(seasonal_ratings)

    for row in axes(result, 1)
        key = _isp_optional_text(canonical_capacity[row, key_column])
        value = _isp_number(
            result[row, installed_column],
            result,
            row,
            :isp2026_generator_maximum_capacity,
            :installed_capacity_mw,
        )
        raw_capacity[row] = value === missing ? missing : Float64(value)
        value = key === missing ? value : get(unit_capacity, String(key), value)
        seasonal_record =
            key === missing ? (missing, missing) :
            get(seasonal_indexes.maxima, lowercase(String(key)), (missing, missing))
        seasonal_value, seasonal_row = seasonal_record
        seasonal_max[row] = seasonal_value
        seasonal_source_row[row] = seasonal_row
        static_capacity[row] = value === missing ? seasonal_value : value
        seasonal_envelope[row] =
            value === missing ? seasonal_value :
            seasonal_value === missing ? value : max(value, seasonal_value)
    end
    result.source_installed_capacity_mw = raw_capacity
    result.seasonal_max_capacity_mw = seasonal_max
    result.seasonal_source_row = seasonal_source_row
    result.static_capacity_mw = static_capacity
    result.seasonal_envelope_mw = seasonal_envelope
    return result
end

"""Build named-generator `Generator_pmax_sched` events from IASR ratings and Timeslice states.
Missing in-horizon ratings take static `capacity`; published 0 MW ratings remain schedule values.
Post-horizon ratings carry forward until lifecycle gating retires the generator.
"""
function build_isp2026_generator_seasonal_pmax_events(
    generators::AbstractDataFrame,
    inventory::DataFrame,
    seasonal_ratings::DataFrame,
    timeslice::DataFrame,
    scenarios::AbstractVector{<:Integer},
    schedule_start::DateTime,
    schedule_end::DateTime,
)::DataFrame
    _require_columns(
        generators,
        (:output_order, :alias, :capacity),
        "2026 ISP static Generator",
    )
    key_column = _isp_column(
        inventory,
        (:asset_key, _ISP26_IASR_COLUMNS...),
        :isp2026_named_schedule_catalogue;
        required = true,
    )
    region_column = _isp_column(
        inventory,
        (:region, :Region),
        :isp2026_named_schedule_catalogue;
        required = true,
    )

    inventory_by_key = Dict{String,String}()
    for row in eachrow(inventory)
        key = lowercase(String(row[key_column]))
        haskey(inventory_by_key, key) && throw(
            ArgumentError(
                "2026 ISP named schedule catalogue has duplicate IASR ID `$(key)`.",
            ),
        )
        inventory_by_key[key] = String(row[region_column])
    end
    ratings = _isp2026_generator_seasonal_rating_indexes(seasonal_ratings)
    assets = select(generators, :output_order, :alias => :asset_key, :capacity)
    rating_boundaries = [DateTime(y, 7, 1) for y = year(schedule_start):year(schedule_end)]
    return _seasonal_pmax_events(
        assets,
        inventory_by_key,
        ratings,
        timeslice,
        scenarios,
        schedule_start,
        schedule_end,
        rating_boundaries,
    )
end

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
)
    cells = read_xlsx_cells(inputs_workbook, spec)
    table = _isp2026_table_rows(cells, spec, header_rows)
    return _validate_isp2026_generation_types(table, spec)
end

"""Read `Existing Gen Data Summary!B10:AT738`, including all four status classes and its three header layers."""
function read_isp2026_existing_generator_summary(inputs_workbook::ISP2026InputsWorkbook)
    spec = source_spec(:existing_generator_summary, 2026)
    cells = read_xlsx_cells(inputs_workbook, spec)
    _validate_isp2026_existing_generation_qualifiers(cells, spec)
    table = _isp2026_table_rows(cells, spec, 3)
    return _validate_isp2026_generation_types(table, spec)
end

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

"""Read existing/committed/anticipated/additional generator emissions."""
read_isp2026_generator_emissions_intensity(inputs_workbook::ISP2026InputsWorkbook) =
    _read_isp2026_generation_table(
        inputs_workbook,
        source_spec(:generator_emissions_intensity, 2026),
    )

"""Read the separate 2026 ISP new-entrant technology emissions table."""
read_isp2026_new_entrant_emissions_intensity(inputs_workbook::ISP2026InputsWorkbook) =
    _read_isp2026_generation_table(
        inputs_workbook,
        source_spec(:new_entrant_emissions_intensity, 2026),
    )

"""Read existing/committed/anticipated/additional generator maximum capacity."""
read_isp2026_generator_maximum_capacity(inputs_workbook::ISP2026InputsWorkbook) =
    _read_isp2026_generation_table(
        inputs_workbook,
        source_spec(:generator_maximum_capacity, 2026),
    )

"""Read the separate 2026 ISP new-generation-technology capacity table."""
read_isp2026_new_entrant_maximum_capacity(inputs_workbook::ISP2026InputsWorkbook) =
    _read_isp2026_generation_table(
        inputs_workbook,
        source_spec(:new_entrant_maximum_capacity, 2026),
    )

"""Read candidate-level technical and cost values from `New Entrant Data Summary`."""
function read_isp2026_new_entrant_data_summary(inputs_workbook::ISP2026InputsWorkbook)
    return _read_isp2026_generation_table(
        inputs_workbook,
        source_spec(:new_entrant_data_summary, 2026);
        header_rows = 3,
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

"""Read existing/committed/anticipated/additional generator fixed OPEX."""
read_isp2026_generator_fixed_opex(inputs_workbook::ISP2026InputsWorkbook) =
    _read_isp2026_generation_table(
        inputs_workbook,
        source_spec(:generator_fixed_opex, 2026);
        header_rows = 2,
    )

"""Read existing/committed/anticipated/additional generator variable OPEX."""
read_isp2026_generator_variable_opex(inputs_workbook::ISP2026InputsWorkbook) =
    _read_isp2026_generation_table(
        inputs_workbook,
        source_spec(:generator_variable_opex, 2026);
        header_rows = 2,
    )

"""Read existing/committed/anticipated/additional generator heat rates."""
read_isp2026_generator_heat_rates(inputs_workbook::ISP2026InputsWorkbook) =
    _read_isp2026_generation_table(
        inputs_workbook,
        source_spec(:generator_heat_rates, 2026),
    )

"""Read existing/committed/anticipated/additional generator auxiliary load (% of generation)."""
read_isp2026_generator_auxiliary_load(inputs_workbook::ISP2026InputsWorkbook) =
    _read_isp2026_generation_table(
        inputs_workbook,
        source_spec(
            :auxiliary_existing_committed_anticipated_and_additional_generators_auxiliary_load,
            2026,
        ),
    )

"""Read existing/committed/anticipated/additional generator fuel price for the workbook's selected scenario."""
read_isp2026_generator_fuel_price(inputs_workbook::ISP2026InputsWorkbook) =
    _read_isp2026_generation_table(
        inputs_workbook,
        source_spec(:generator_fuel_price, 2026),
    )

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
    header_spec = XlsxSourceSpec(
        id = spec.id,
        edition = spec.edition,
        workbook = spec.workbook,
        worksheet = spec.worksheet,
        cell_range = "B4:AF6",
        description = spec.description,
        columns = spec.columns,
        source_family = spec.source_family,
    )
    _isp2026_table_rows(
        inputs_workbook[:summary_mapping_named_assets].cells[1:3, :],
        header_spec,
        3,
    )
    header_rows = section.source_section == :named_asset ? 3 : 0
    table = _isp2026_table_data_rows(inputs_workbook[spec.id].cells, spec, header_rows)
    table = table[_isp_present.(table.RowID), :]
    table.source_section = fill(section.source_section, nrow(table))
    return table
end

"""Read one physical Summary Mapping section, preserving its shared header and source rows."""
function read_isp2026_summary_mapping_section(
    inputs_workbook::ISP2026InputsWorkbook,
    source_id::Symbol,
)
    section = only(filter(s -> s.id == source_id, _ISP26_SUMMARY_MAPPING_SECTIONS))
    return _read_isp2026_summary_mapping_section(inputs_workbook, section)
end

"""Read the four separate Summary Mapping sections, retaining explicit section provenance."""
function read_isp2026_generator_summary_mapping(inputs_workbook::ISP2026InputsWorkbook)
    return vcat(
        [
            _read_isp2026_summary_mapping_section(inputs_workbook, section) for
            section in _ISP26_SUMMARY_MAPPING_SECTIONS
        ]...;
        cols = :setequal,
    )
end

"""Read the 2026 generator source tables and legacy minimum-up times.
Parallel to `read_isp2024_generator_sources`."""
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

"""Return a 2026 station's `PROPERTIES_BY_STATION` entry through the 2024 ISP spelling in
`ISP24_STATION_BY_ISP26_HYDRO_STATION`, or `nothing` when `stations` has no entry for it."""
_isp2026_generator_station_properties(
    name,
    stations::AbstractDict = PROPERTIES_BY_STATION,
) = _generator_station_properties(
    get(ISP24_STATION_BY_ISP26_HYDRO_STATION, String(name), String(name)),
    stations,
)

"""Return the 2024 ISP (category, turbine) for a 2026 station the workbook labels `Hydro`."""
function _isp2026_hydro_classification(station_name, key)
    name = String(station_name)
    entry = _isp2026_generator_station_properties(name)
    entry === nothing && throw(
        ArgumentError(
            "2026 ISP Generator `$(key)` hydro station `$(name)` has no 2024 ISP " *
            "category; add it to `PROPERTIES_BY_STATION` or `ISP24_STATION_BY_ISP26_HYDRO_STATION`.",
        ),
    )
    return entry.tech, get(HYDRO2026_TURBINE_OVERRIDES, name, entry.type)
end

function _isp2026_key(value, table, row, source_label)
    key = _isp_optional_text(value)
    key === missing && throw(
        ArgumentError(
            "Source $(source_label) has a missing IASR ID at $(_isp_source_row(table, row)).",
        ),
    )
    return String(key)
end

function _isp2026_value(table, row, candidates, source_label, field)
    column = _isp_column(table, candidates, source_label)
    column === nothing && return missing
    return _isp_number(table[row, column], table, row, source_label, field)
end

function _isp2026_merge(
    primary,
    overlay,
    inventory,
    inventory_row,
    field,
    source_label = :overlay,
)
    primary === missing && return overlay
    overlay === missing && return primary
    isequal(primary, overlay) && return primary
    throw(
        ArgumentError(
            "Conflicting `$(field)` values for IASR ID at $(_isp_source_row(inventory, inventory_row)) and $(source_label).",
        ),
    )
end

function _isp2026_index(table, source_label, candidates = _ISP26_IASR_COLUMNS)
    key_column = _isp_column(table, candidates, source_label; required = true)
    index = Dict{String,Int}()
    for row in axes(table, 1)
        key = _isp2026_key(table[row, key_column], table, row, source_label)
        haskey(index, key) && throw(
            ArgumentError(
                "Source $(source_label) repeats IASR ID `$(key)` at $(_isp_source_row(table, index[key])) and $(_isp_source_row(table, row)).",
            ),
        )
        index[key] = row
    end
    return key_column, index
end

function _isp2026_overlay_index(tables, family, inventory_keys)
    overlays = Dict{String,Vector{Tuple{DataFrame,Int}}}()
    for (table_number, table) in enumerate(_isp2026_tables(tables))
        source_label = Symbol("isp2026_generator_$(family)_$(table_number)")
        index =
            _isp2026_optional_inventory_index(table, source_label, nothing, inventory_keys)
        for (key, row) in index
            push!(get!(overlays, key, Tuple{DataFrame,Int}[]), (table, row))
        end
    end
    return overlays
end

"""Build the normalized 2026 ISP Generator evidence rows (pre-projection)."""
function _isp2026_optional_inventory_index(
    table,
    source_label,
    required_column,
    inventory_keys;
    key_candidates = _ISP26_IASR_COLUMNS,
)
    table === nothing && return Dict{String,Int}()
    _, index = _isp2026_index(table, source_label, key_candidates)
    required_column === nothing ||
        _isp_column(table, required_column, source_label; required = true)
    for (key, row) in index
        key in inventory_keys || throw(
            ArgumentError(
                "Source $(source_label) has orphan IASR ID `$(key)` at $(_isp_source_row(table, row)); it is absent from the generation inventory.",
            ),
        )
    end
    return index
end

function _isp2026_identity_index(catalogue::DataFrame, required_keys, label)
    _require_columns(
        catalogue,
        (:asset_key, :name, :fuel, :technology, :subregion, :asset_role, :investment),
        label,
    )
    _, index = _isp2026_index(
        catalogue,
        :isp2026_summary_mapping_catalogue,
        (:asset_key, "IASR ID", "IASR ID / DLT names"),
    )
    missing_keys = setdiff(required_keys, Set(Base.keys(index)))
    isempty(missing_keys) || throw(
        ArgumentError(
            "$(label) is missing canonical asset identities: $(sort!(collect(missing_keys))).",
        ),
    )
    return index
end

function _isp2026_identity_text(catalogue, row, field, label)
    value = catalogue[row, field]
    value = _isp_optional_text(value)
    value === missing && throw(ArgumentError("$(label) has no canonical `$(field)` value."))
    return String(value)
end

_isp2026_identity_number(catalogue, row, field, label) =
    _finite_value(catalogue[row, field], "$(label) canonical `$(field)`")


function _isp2026_reliability_values(reliability, summary_mapping, inventory_keys)
    reliability === nothing && return Dict{String,NamedTuple}()
    summary_mapping === nothing && throw(
        ArgumentError(
            "Reliability tables require `summary_mapping`: their keys are fuel/property, not IASR ID.",
        ),
    )

    _, mapping_index = _isp2026_index(
        summary_mapping,
        :isp2026_generator_summary_mapping,
        ("IASR ID / DLT names", "IASR ID"),
    )
    mapping_category = _isp_column(
        summary_mapping,
        ("Forced outage rate",),
        :isp2026_generator_summary_mapping;
        required = true,
    )

    reliability_index = Dict{Tuple{String,String},Tuple{DataFrame,Int}}()
    for (table_number, table) in enumerate(_isp2026_tables(reliability))
        source_label = Symbol("isp2026_generator_reliability_$(table_number)")
        fuel_column = _isp_column(table, ("Fuel type",), source_label; required = true)
        property_column = _isp_column(table, ("Property",), source_label; required = true)
        for row in axes(table, 1)
            fuel = _isp2026_key(table[row, fuel_column], table, row, source_label)
            property = _isp2026_key(table[row, property_column], table, row, source_label)
            key = (fuel, property)
            haskey(reliability_index, key) && throw(
                ArgumentError(
                    "Source $(source_label) repeats fuel/property `$(fuel)/$(property)` at $(_isp_source_row(reliability_index[key]...)) and $(_isp_source_row(table, row)).",
                ),
            )
            reliability_index[key] = (table, row)
        end
    end

    result = Dict{String,NamedTuple}()
    categories = Dict{String,NamedTuple}()
    for key in inventory_keys
        haskey(mapping_index, key) || throw(
            ArgumentError(
                "Source :isp2026_generator_summary_mapping has no IASR ID `$(key)`.",
            ),
        )
        mapping_row = mapping_index[key]
        category = _isp_optional_text(summary_mapping[mapping_row, mapping_category])
        category === missing && throw(
            ArgumentError(
                "Source :isp2026_generator_summary_mapping has no Forced outage rate for IASR ID `$(key)` at $(_isp_source_row(summary_mapping, mapping_row)).",
            ),
        )
        result[key] = get!(categories, String(category)) do
            map(_ISP26_RELIABILITY_PROPERTIES) do (property, field)
                lookup = get(reliability_index, (String(category), property), nothing)
                lookup === nothing && throw(
                    ArgumentError(
                        "No reliability row for IASR ID `$(key)`, category `$(category)`, property `$(property)`.",
                    ),
                )
                table, row = lookup
                year_column = _isp_column(
                    table,
                    ("2025-26", Symbol("2025-26")),
                    :isp2026_generator_reliability;
                    required = true,
                )
                _isp_number(
                    table[row, year_column],
                    table,
                    row,
                    :isp2026_generator_reliability,
                    field,
                )
            end
        end
    end
    return result
end

_isp2026_tables(::Nothing) = DataFrame[]
_isp2026_tables(table::DataFrame) = DataFrame[table]
_isp2026_tables(tables::AbstractVector) = DataFrame[tables...]

function _build_isp2026_generator_static_rows(
    inventory::DataFrame;
    emissions::Union{Nothing,DataFrame} = nothing,
    reliability = nothing,
    summary_mapping::Union{Nothing,DataFrame} = nothing,
    operation = nothing,
    fixed_opex::Union{Nothing,DataFrame} = nothing,
    variable_opex::Union{Nothing,DataFrame} = nothing,
    heat_rates::Union{Nothing,DataFrame} = nothing,
    auxiliary::Union{Nothing,DataFrame} = nothing,
    fuel_price::Union{Nothing,DataFrame} = nothing,
    ess_iasr_ids = nothing,
    identity_catalogue::DataFrame,
    min_up_down_time::Union{Nothing,AbstractDict{String,Float64}} = nothing,
    missing_fields::Union{Nothing,AbstractDict} = nothing,
    excluded_keys = nothing,
)
    inventory_source = :isp2026_named_asset_inventory
    _, inventory_index = _isp2026_index(inventory, inventory_source)
    inventory_keys = Set(keys(inventory_index))
    # VRE units remain in the source tables, so those rows are not orphans.
    # Row selection omits them; the normaliser appends one aggregate row per bucket.
    excluded = excluded_keys === nothing ? Set{String}() : Set(String.(excluded_keys))
    row_keys = setdiff(inventory_keys, excluded)
    identity_index = _isp2026_identity_index(
        identity_catalogue,
        row_keys,
        "2026 ISP Generator static rows",
    )

    properties = map((
        cfom = (
            fixed_opex,
            :isp2026_generator_fixed_opex,
            ("IASR ID",),
            ("Fixed OPEX\n(\$/kW/year)4",),
            ("IASR ID",),
        ),
        cvom = (
            variable_opex,
            :isp2026_generator_variable_opex,
            ("IASR ID",),
            ("Variable OPEX\n(\$/MWh sent out)1,4",),
            ("IASR ID",),
        ),
        hrate = (
            heat_rates,
            :isp2026_generator_heat_rates,
            ("IASR ID",),
            ("Heat rate (GJ/MWh)",),
            ("IASR ID",),
        ),
        aux = (
            auxiliary,
            :isp2026_generator_auxiliary_load,
            ("IASR ID",),
            ("Auxiliary load (% of generation)",),
            ("IASR ID",),
        ),
        cfuel = (
            fuel_price,
            :isp2026_generator_fuel_price,
            ("Generator",),
            ("2025-26",),
            ("Generator",),
        ),
        co2 = (
            emissions,
            :isp2026_generator_emissions_intensity,
            _ISP26_IASR_COLUMNS,
            _ISP26_GENERATOR_FIELDS.co2,
            _ISP26_GENERATOR_FIELDS.co2,
        ),
    )) do (table, source, key_candidates, columns, required)
        index = _isp2026_optional_inventory_index(
            table,
            source,
            required,
            inventory_keys;
            key_candidates,
        )
        (; table, source, columns, index)
    end

    reliability_values = _isp2026_reliability_values(reliability, summary_mapping, row_keys)
    operation_overlays = _isp2026_overlay_index(operation, :operation, inventory_keys)
    ess_keys = ess_iasr_ids === nothing ? Set{String}() : Set(String.(ess_iasr_ids))
    unknown_ess = setdiff(ess_keys, inventory_keys)
    isempty(unknown_ess) || throw(
        ArgumentError(
            "ESS ownership has IASR IDs absent from the inventory: $(sort!(collect(unknown_ess))).",
        ),
    )

    selected_keys = sort!(collect(setdiff(row_keys, ess_keys)))
    rows = Dict{Symbol,Any}[]
    subregions = Union{Missing,String}[]
    for (output_order, key) in enumerate(selected_keys)
        inventory_row = inventory_index[key]
        identity_row = identity_index[key]
        operation_rows = get(operation_overlays, key, Tuple{DataFrame,Int}[])
        reliability_value = get(reliability_values, key, nothing)
        unknown = Symbol[]

        operation_value(field) = begin
            value = missing
            for (table, row) in operation_rows
                overlay = _isp2026_value(
                    table,
                    row,
                    getproperty(_ISP26_GENERATOR_FIELDS, field),
                    :isp2026_generator_operation,
                    field,
                )
                value = _isp2026_merge(
                    value,
                    overlay,
                    inventory,
                    inventory_row,
                    field,
                    :isp2026_generator_operation,
                )
            end
            return value
        end

        identity_text(field) = _isp2026_identity_text(
            identity_catalogue,
            identity_row,
            field,
            "2026 ISP Generator `$(key)`",
        )
        station_name = identity_text(:name)
        fuel = identity_text(:fuel)
        tech = identity_text(:technology)
        hydro_turbine = nothing
        if tech == "Hydro"
            tech, hydro_turbine = _isp2026_hydro_classification(station_name, key)
        end
        catalogue_capacity =
            identity_catalogue[identity_row, :static_capacity_mw] === missing ? missing :
            _isp2026_identity_number(
                identity_catalogue,
                identity_row,
                :static_capacity_mw,
                "2026 ISP Generator `$(key)`",
            )
        commitment_time =
            min_up_down_time === nothing ? missing :
            _generator_commitment_time!(
                unknown,
                get(min_up_down_time, station_name, missing),
            )

        source_value(field) = begin
            property = getproperty(properties, field)
            source_row = get(property.index, key, nothing)
            source_row === nothing && return missing
            return _isp2026_value(
                property.table,
                source_row,
                property.columns,
                property.source,
                field,
            )
        end
        fom_value = source_value(:cfom)
        vom_value = source_value(:cvom)
        heat_rate_value = source_value(:hrate)
        fuel_cost_value = source_value(:cfuel)
        # SRMC follows the workbook's heat-rate * fuel-cost + VOM formula.
        srmc_value =
            heat_rate_value === missing ||
            fuel_cost_value === missing ||
            vom_value === missing ? missing : heat_rate_value * fuel_cost_value + vom_value

        row = Dict{Symbol,Any}(
            :output_order => output_order,
            :asset_key => key,
            :name => station_name,
            :alias => key,
            :fuel => fuel,
            :fuel_backup => sort!([
                backup for (backup, members) in GAS2026_BACKUP_FUEL_GENERATORS if
                key in members
            ]),
            :tech => tech,
            :capacity => catalogue_capacity,
            :pmax => catalogue_capacity,
        )
        # `not found` reliability values follow the shared zero-before-`forate` convention.
        for field in keys(_ISP26_RELIABILITY_PROPERTIES)
            value =
                reliability_value === nothing ? missing :
                getproperty(reliability_value, field)
            row[field] = _generator_value_or_default!(unknown, field, value)
        end
        # TODO: source native 2026 minimum-stable-level values where the summary reports `not found`.
        row[:pmin] = _generator_pmin!(
            unknown,
            fuel,
            tech,
            operation_value(:pmin),
            catalogue_capacity,
        )
        # NOTE: `Assumed sufficiently high` is a ramp that does not limit dispatch
        # (`Max Ramp Rates`, row 4); it reads as the no-limit rate for that direction only.
        # NOTE: The 2026 workbook lists OsborneGT with `Max Ramp Down (MW/min)` = 0.0
        # (Max Ramp Rates and Existing Gen Data Summary), so it takes its ramp up rate.
        # https://www.aemo.com.au/-/media/files/major-publications/isp/2026/supporting-materials/2026-isp-inputs-and-assumptions-workbook.xlsm
        ramps = _generator_ramps(operation_value(:rup), operation_value(:rdw))
        row[:rup] = ramps.rup
        row[:rdw] = ramps.rdw
        append!(unknown, ramps.unknown)
        row[:cvar] = srmc_value
        row[:cfuel] = fuel_cost_value
        row[:cvom] = vom_value
        row[:fom_per_kw_year] = fom_value
        row[:co2] = _generator_value_or_default!(unknown, :co2, source_value(:co2))
        row[:hrate] = heat_rate_value
        row[:aux] = source_value(:aux)
        # Both commitment columns use the single 2024 station assumption.
        row[:down_time] = commitment_time
        row[:up_time] = commitment_time
        compatibility =
            _generator_compatibility_values(fuel, tech, catalogue_capacity, srmc_value)
        merge!(row, Dict(pairs(compatibility)))
        row[:type] = String(tech)
        # Hydro `type` carries the turbine, as in 2024 ISP, not a copy of `tech`.
        hydro_turbine === nothing || (row[:type] = hydro_turbine)
        investment = identity_catalogue[identity_row, :investment]
        investment isa Bool || throw(
            ArgumentError(
                "2026 ISP Generator `$(key)` has non-Boolean canonical investment " *
                "value $(repr(investment)).",
            ),
        )
        row[:investment] = investment
        missing_fields === nothing || (missing_fields[key] = unknown)
        for (field, value) in pairs(
            _generator_physical_labels(
                row[:tech],
                row[:type];
                standalone_gas_steam = key in _ISP26_STANDALONE_GAS_STEAM_IDS,
            ),
        )
            row[field] = value
        end
        push!(subregions, identity_text(:subregion))
        push!(rows, row)
    end
    result = DataFrame(
        [
            field => Any[get(row, field, missing) for row in rows] for
            field in _GENERATOR_NORMALIZED_COLUMNS
        ];
        makeunique = false,
    )
    result.subregion = subregions
    return result
end

"""Project canonical 2026 Generator evidence to the `MOD_GEN` columns, retaining missing values.
Inventory supplies IASR IDs and provenance; the catalogue and source tables supply properties."""
function populate_isp2026_generator_static(inventory::DataFrame; kwargs...)
    return generator_output_dataframe(
        _build_isp2026_generator_static_rows(inventory; kwargs...),
    )
end

"""Normalise 2026 Generators from their canonical catalogue, append thermal candidates and VRE aggregates, and optionally assign Buses."""
function normalize_isp2026_generator_rows(
    inventory::DataFrame,
    core_capacity::AbstractDict{<:Integer,<:DataFrame};
    sources = nothing,
    ess_iasr_ids = nothing,
    identity_catalogue::DataFrame,
    missing_fields::Union{Nothing,AbstractDict} = nothing,
    bus_rows = nothing,
    bus_ids = nothing,
    new_entrant_auxiliary = nothing,
)::NamedTuple
    _isp2026_validate_generator_odp_tables(core_capacity)
    vre = _isp2026_generator_vre_partition(inventory, core_capacity)
    # `sources` holds the `read_isp2026_generator_sources` tables, one per keyword.
    static = _build_isp2026_generator_static_rows(
        inventory;
        something(sources, (;))...,
        ess_iasr_ids,
        identity_catalogue,
        missing_fields,
        excluded_keys = vre.vre_aliases,
    )

    thermal_candidates = sort(
        [
            row for
            row in eachrow(identity_catalogue) if _isp2026_is_thermal_new_entrant(row)
        ];
        by = row -> String(row.asset_key),
    )
    for asset in thermal_candidates
        unknown = Symbol[]
        row = _thermal_new_entrant_generator_row(asset, nrow(static) + 1; unknown)
        missing_fields === nothing || (missing_fields[String(asset.asset_key)] = unknown)
        subregion = _isp2026_identity_text(
            identity_catalogue,
            DataFrames.rownumber(asset),
            :subregion,
            "2026 ISP Generator `$(asset.asset_key)`",
        )
        row = merge(row, (; subregion))
        push!(static, row; cols = :setequal)
    end

    # Continue the named/candidate output sequence for aggregate rows.
    for bucket in sort!(collect(vre.all_buckets))
        subregion, schedule_technology = bucket
        # There is one shared wind identity. Use the onshore crosswalk row for
        # its published ODP technology label; offshore capacity is folded into
        # this same aggregate before schedule population.
        crosswalk = only(
            filter(
                entry ->
                    entry.schedule_technology == schedule_technology &&
                    entry.inventory_technology !== nothing,
                ISP26_VRE_CROSSWALK,
            ),
        )
        name = "$(crosswalk.prefix)_$(subregion)"
        existing_mw = get(vre.existing_capacity, bucket, 0.0)
        # NOTE: Core base-year CSA utility-scale solar is 13.6 MW above the IASR
        # existing assets. That gap is not buildable capacity; its source is unidentified.
        # NOTE: aggregate rows carry no unit reliability/economic source values.
        # The shared VRE builder owns the inherited fixed zero/one/no-limit ramp
        # compatibility fields used by both ISP editions.
        # TODO: replace these inherited aggregate conventions with cited 2026
        # VRE property sources when they are published.
        # NOTE: The aggregate takes the IASR new-entrant auxiliary load of its technology,
        # because new-entrant capacity outgrows the existing units over the planning
        # horizon. Existing units have a lower value (solar 0.374%, wind 0.891%). Offshore
        # wind in this aggregate has a higher value (4%).
        # TODO: Split each aggregate into existing and new-entrant rows, so that each row
        # takes its own IASR auxiliary load. The split must place existing-unit retirements
        # inside the ODP outlook, which gives one total per subregion and technology.
        aux =
            new_entrant_auxiliary === nothing ? missing :
            _isp2026_lookup(new_entrant_auxiliary, crosswalk.inventory_technology, 2)
        row = build_vre_generator_row(
            nrow(static) + 1,
            name,
            crosswalk.fuel,
            crosswalk.odp_technology,
            existing_mw;
            aux,
        )
        row = merge(row, (; subregion))
        push!(static, row; cols = :setequal)
    end

    rows =
        bus_rows === nothing ? static :
        _isp2026_static_generator_rows(static, bus_rows, bus_ids)
    return (; rows)
end

function _isp2026_commissioning_events(
    inventory::DataFrame,
    capacity::DataFrame,
    scenarios::AbstractVector{<:Integer},
    asset_type::AbstractString,
    keep_technology,
)::DataFrame
    inventory_source = :isp2026_named_asset_inventory
    capacity_source = :isp2026_generator_maximum_capacity
    inventory_key = _isp_column(
        inventory,
        (:asset_key, _ISP26_IASR_COLUMNS...),
        inventory_source;
        required = true,
    )
    capacity_key =
        _isp_column(capacity, _ISP26_IASR_COLUMNS, capacity_source; required = true)
    status_column =
        _isp_column(inventory, (:status, "Status"), inventory_source; required = true)
    technology_column = _isp_column(
        inventory,
        (:technology, "Technology Type"),
        inventory_source;
        required = true,
    )
    commissioning_column =
        _isp_column(capacity, ("Commissioning date",), capacity_source; required = true)
    capacity_rows_by_key = Dict{String,Int}(
        String(capacity[index, capacity_key]) => index for index in axes(capacity, 1)
    )

    events = _empty_identity_events()
    for index in axes(inventory, 1)
        status = strip(String(inventory[index, status_column]))
        status in _ISP26_GENERATOR_FUTURE_STATUSES || continue
        technology = strip(String(inventory[index, technology_column]))
        keep_technology(technology) || continue

        asset_key = String(inventory[index, inventory_key])
        haskey(capacity_rows_by_key, asset_key) || throw(
            ArgumentError(
                "2026 ISP $(asset_type) `$(asset_key)` has status `$(status)` at $(_isp_source_row(inventory, index)) but no Maximum capacity row.",
            ),
        )
        capacity_index = capacity_rows_by_key[asset_key]
        commissioning = capacity[capacity_index, commissioning_column]
        commissioning === missing && throw(
            ArgumentError(
                "2026 ISP $(asset_type) `$(asset_key)` has status `$(status)` but no commissioning date at $(_isp_source_row(capacity, capacity_index)).",
            ),
        )
        commissioning_date = DateTime(commissioning)
        source_row = capacity[capacity_index, :source_row]

        for scenario in scenarios
            push!(
                events,
                _identity_event(
                    nrow(events) + 1,
                    asset_key,
                    scenario,
                    commissioning_date,
                    1,
                    :commission;
                    source_row,
                ),
            )
        end
    end
    return events
end

"""Build commissioning events for future non-storage, non-VRE 2026 ISP generators."""
function _build_isp2026_generator_commissioning_events(
    inventory::DataFrame,
    capacity::DataFrame,
    scenarios::AbstractVector{<:Integer},
)::DataFrame
    return _isp2026_commissioning_events(
        inventory,
        capacity,
        scenarios,
        "Generator",
        technology ->
            !occursin("Battery storage", technology) &&
            !occursin("Pumped Hydro", technology) &&
            !any(entry -> entry.inventory_technology == technology, ISP26_VRE_CROSSWALK),
    )
end

"""Return whether a unit IASR ID belongs to a Core retirement station code."""
function _isp2026_retirement_code_matches(id::AbstractString, code::AbstractString)
    startswith(id, code) || return false
    length(id) == length(code) && return true
    return isdigit(id[length(code)+1])
end

"""Return a Core retirement station's units in numeric IASR-ID order."""
function _isp2026_retirement_unit_order(capacity_table::DataFrame, code::AbstractString)
    units = [
        (String(row."IASR ID"), Float64(row."Installed capacity (MW)")) for
        row in eachrow(capacity_table) if
        _isp2026_retirement_code_matches(coalesce(row."IASR ID", ""), code)
    ]
    sort!(units; by = unit -> begin
        suffix = unit[1][(length(code)+1):end]
        isempty(suffix) ? (0, 0) : (1, parse(Int, suffix))
    end)
    return units
end

function _isp2026_retirement_date_lookup(model_retirement_dates::Union{Nothing,DataFrame})
    model_retirement_dates === nothing && return Dict{Tuple{Int,String},Date}()
    _require_columns(
        model_retirement_dates,
        (:scenario_id, Symbol("IASR ID"), :date),
        "2026 ISP Core model generator retirements",
    )
    lookup = Dict{Tuple{Int,String},Date}()
    for row in eachrow(model_retirement_dates)
        key = (Int(row.scenario_id), String(row."IASR ID"))
        date = Date(row.date)
        previous = get(lookup, key, nothing)
        previous === nothing ||
            previous == date ||
            throw(
                ArgumentError(
                    "2026 ISP Core model has contradictory retirement dates for scenario $(key[1]), unit `$(key[2])`: $(previous) and $(date).",
                ),
            )
        lookup[key] = date
    end
    return lookup
end

"""Normalise Core/IASR retirements per unit: Core reductions set timing when available, otherwise IASR supplies the source.
Exact model dates take precedence for source-identified units; undated Core reductions use published FY buckets. Storage uses `ESS_n_sched`.
Each scenario's `combined_core` rows alone suppress station IASR fallback and supply any CDP tag; other scenarios do not affect it."""
function normalize_isp2026_generator_retirements(
    capacity_table::DataFrame,
    combined_core::DataFrame,
    iasr_retirement::DataFrame,
    scenarios = isp2026_scenarios(),
    ;
    core_model_retirement_dates::Union{Nothing,DataFrame} = nothing,
)::DataFrame
    fy_names = [
        column.name for column in source_spec(:core_retirements, 2026).columns if
        column.data_type !== nothing
    ]
    fy_start_years = [parse(Int, split(name, '-')[1]) for name in fy_names]
    model_date_by_key = _isp2026_retirement_date_lookup(core_model_retirement_dates)

    rows = NamedTuple[]
    units_by_station = Dict{String,Vector{Tuple{String,Float64}}}()
    core_station_codes_by_scenario = Dict{Int,Set{String}}()
    cdps_by_scenario = Dict{Int,Set{String}}()
    for record in eachrow(combined_core)
        code = String(record.Station)
        scenario_id = Int(record.scenario_id)
        push!(get!(() -> Set{String}(), core_station_codes_by_scenario, scenario_id), code)
        push!(get!(() -> Set{String}(), cdps_by_scenario, scenario_id), String(record.CDP))
        units = get!(units_by_station, code) do
            _isp2026_retirement_unit_order(capacity_table, code)
        end
        isempty(units) && throw(
            ArgumentError(
                "No generator_maximum_capacity units found for retirement station `$(code)`.",
            ),
        )

        values = Float64[record[Symbol(name)] for name in fy_names]
        context = "Station `$(code)` (CDP $(record.CDP), scenario $(record.scenario))"
        isapprox(values[1], sum(last, units); atol = _MW_MWH_TOLERANCE) || throw(
            ArgumentError(
                "$(context) starts at $(values[1]) MW; unit capacities sum to $(sum(last, units)) MW.",
            ),
        )
        identity = (
            scenario_id = scenario_id,
            scenario = String(record.scenario),
            CDP = String(record.CDP),
            Region = String(record.Region),
            Station = code,
        )

        first_remaining = 1
        previous = values[1]
        for index = 2:length(values)
            decrease = previous - values[index]
            if decrease > _MW_MWH_TOLERANCE
                accumulated = 0.0
                consumed = 0
                for (_, unit_capacity) in @view units[first_remaining:end]
                    consumed += 1
                    accumulated += unit_capacity
                    isapprox(accumulated, decrease; atol = _MW_MWH_TOLERANCE) && break
                end
                isapprox(accumulated, decrease; atol = _MW_MWH_TOLERANCE) || throw(
                    ArgumentError(
                        "$(context) drops $(decrease) MW at $(fy_names[index]); no remaining-unit prefix sums to that drop.",
                    ),
                )
                for (unit_id, _) in
                    @view units[first_remaining:(first_remaining+consumed-1)]
                    date = get(
                        model_date_by_key,
                        (scenario_id, unit_id),
                        Date(fy_start_years[index], 7, 1),
                    )
                    push!(
                        rows,
                        merge(identity, (; iasr_id = unit_id, date, source = "core")),
                    )
                end
                first_remaining += consumed
            elseif decrease < -_MW_MWH_TOLERANCE
                throw(
                    ArgumentError(
                        "$(context) capacity increases at $(fy_names[index]); retirement disaggregation requires non-increasing capacity.",
                    ),
                )
            end
            previous = values[index]
        end
    end

    capacity_by_id = Dict(
        String(row."IASR ID") => (String(row.Region), String(row.Technology)) for
        row in eachrow(capacity_table)
    )
    horizon_calendar_year_cap = fy_start_years[end] + 1

    for record in eachrow(iasr_retirement)
        id = String(record."IASR ID")

        closure_year = Int(record."Expected Closure Year (Calendar year)")
        closure_year <= horizon_calendar_year_cap || continue

        capacity = get(capacity_by_id, id, nothing)
        capacity === nothing && throw(
            ArgumentError(
                "IASR retirement unit `$(id)` has no generator_maximum_capacity row.",
            ),
        )
        region, technology = capacity
        occursin("storage", lowercase(technology)) && continue

        for scenario in scenarios
            station_codes =
                get(core_station_codes_by_scenario, Int(scenario.id), Set{String}())
            any(code -> _isp2026_retirement_code_matches(id, code), station_codes) &&
                continue

            for cdp in get(cdps_by_scenario, Int(scenario.id), Set{String}())
                date = get(model_date_by_key, (Int(scenario.id), id), nothing)
                date === nothing && throw(
                    ArgumentError(
                        "IASR retirement unit `$(id)` in scenario $(scenario.id) has no exact PLEXOS retirement date; Expected Closure Year cannot supply a date.",
                    ),
                )
                push!(
                    rows,
                    (
                        scenario_id = Int(scenario.id),
                        scenario = String(scenario.label),
                        CDP = cdp,
                        Region = region,
                        Station = String(record."Power Station"),
                        iasr_id = id,
                        date = date,
                        source = "iasr",
                    ),
                )
            end
        end
    end

    result = DataFrame(rows)
    rename!(result, :iasr_id => Symbol("IASR ID"))
    sort!(result, [:scenario_id, :CDP, :Region, :Station, :date, Symbol("IASR ID")])
    return result
end

function _read_isp2026_retirement_outlook(
    root::AbstractString,
    static_sources = _isp2026_prepare_static_sources(root),
)
    inputs_workbook = static_sources.workbooks.inputs
    capacity = static_sources.named_capacity
    scenarios = isp2026_scenarios()
    core = vcat(
        (
            read_isp2026_core_retirements(static_sources.workbooks.core[scenario.id])
            for scenario in scenarios
        )...;
        cols = :union,
    )
    iasr = read_isp2026_generator_retirement(inputs_workbook)
    unit_ids = Set(String.(capacity."IASR ID"))
    model_dates = vcat(
        (
            _isp_read_model_retirement_dates(
                _isp_model_path(root, 2026, scenario.id),
                unit_ids,
                scenario.id,
            ) for scenario in scenarios
        )...;
        cols = :union,
    )
    result = normalize_isp2026_generator_retirements(
        capacity,
        core,
        iasr,
        scenarios;
        core_model_retirement_dates = model_dates,
    )
    # TODO: Add exact retirement dates for alternative Core development paths
    # before emitting their retirement schedules.
    return filter!(:CDP => ==(_ISP26_ODP), result)
end

"""Build zero-unit Generator retirement events for the selected Core development path."""
function _build_isp2026_generator_retirement_events(
    retirements::DataFrame,
    generator_ids::AbstractDict{<:AbstractString,<:Integer},
    scenarios::AbstractVector{<:Integer};
    development_path::AbstractString,
)::DataFrame
    _require_columns(
        retirements,
        (:scenario_id, :CDP, Symbol("IASR ID"), :date),
        "2026 ISP Generator retirements",
    )
    valid_scenarios = Set(Int.(scenarios))
    return _unit_retirement_events(
        filter(eachrow(retirements)) do row
            Int(row.scenario_id) in valid_scenarios &&
                String(row.CDP) == development_path &&
                haskey(generator_ids, String(row."IASR ID"))
        end,
    )
end

"""Normalise named assets and investment candidates without consulting a capacity outlook."""
function normalize_isp2026_asset_catalogue(
    named::DataFrame,
    candidates::DataFrame,
    rez::DataFrame,
)
    for (table, section) in ((named, :named_asset), (candidates, :new_entrant_asset))
        all(==(section), table.source_section) || throw(
            ArgumentError(
                "Summary Mapping $(section) input contains a different source section.",
            ),
        )
    end
    catalogue = vcat(named, candidates; cols = :setequal)
    catalogue[!, Symbol("IASR ID")] = copy(catalogue[!, Symbol("IASR ID / DLT names")])
    catalogue = _isp2026_static_canonical_inventory(catalogue)
    _isp2026_index(catalogue, :isp2026_summary_mapping)
    catalogue.output_order = collect(1:nrow(catalogue))
    for (field, column) in (
        :asset_key => "IASR ID",
        :name => "Power Station",
        :technology => "Technology Type",
        :fuel => "Fuel type",
        :region => "Region",
        :subregion => "Sub-region",
        :rez_location => "REZ Location",
        :rez_id => "REZ ID",
        :status => "Status",
        :regional_build_cost_zone => "Regional build cost zone",
    )
        catalogue[!, field] = [_isp_optional_text(value) for value in catalogue[!, column]]
    end
    regions = Dict(bus.name => bus.nem_region for bus in ISP26_BUS_CONVENTION)
    rez_ids = union(Set(String.(rez.ID)), Set(keys(_ISP26_REZ_SPLIT_PARENTS)))
    # Summary Mapping publishes these regional non-REZ candidates outside the REZ table.
    non_rez = Dict(
        "N0" => ("NSW", "New South Wales Non-REZ"),
        "V0" => ("VIC", "Victorian Non-REZ"),
    )
    for row in eachrow(catalogue)
        context = "Summary Mapping IASR ID $(repr(row.asset_key)) at source row $(row.source_row)"
        for field in (:name, :technology, :fuel, :region, :subregion, :status)
            ismissing(row[field]) && throw(ArgumentError("$(context) has no $(field)."))
        end
        get(regions, row.subregion, nothing) == row.region || throw(
            ArgumentError(
                "$(context) has invalid region/subregion $(repr(row.region))/$(repr(row.subregion)).",
            ),
        )
        statuses =
            row.source_section == :new_entrant_asset ? ("New Entrant",) :
            ("Existing", "Committed", "Anticipated", "Additional policy-supported project")
        row.status in statuses || throw(
            ArgumentError(
                "$(context) has unexpected $(row.source_section) status $(repr(row.status)).",
            ),
        )
        if !ismissing(row.rez_id) && row.rez_id != "Not Applicable"
            if haskey(non_rez, row.rez_id)
                isequal((row.region, row.rez_location), non_rez[row.rez_id]) || throw(
                    ArgumentError(
                        "$(context) has conflicting non-REZ identity $(repr(row.rez_id)).",
                    ),
                )
            elseif !(row.rez_id in rez_ids)
                throw(ArgumentError("$(context) has unknown REZ ID $(repr(row.rez_id))."))
            end
        end
    end
    catalogue.asset_role = [
        section == :new_entrant_asset ? :optimisable : :exogenous for
        section in catalogue.source_section
    ]
    catalogue.investment = catalogue.asset_role .== :optimisable
    return catalogue
end

"""Read the canonical generation/storage catalogue, excluding the separate CER/electrolyser sections."""
function build_isp2026_asset_catalogue(
    inputs_workbook::ISP2026InputsWorkbook;
    named = read_isp2026_summary_mapping_section(
        inputs_workbook,
        :summary_mapping_named_assets,
    ),
)
    return normalize_isp2026_asset_catalogue(
        named,
        read_isp2026_summary_mapping_section(
            inputs_workbook,
            :summary_mapping_new_entrant_assets,
        ),
        read_isp2026_renewable_energy_zones(inputs_workbook),
    )
end

"""Use installed MW for Existing/Additional assets; use the seasonal envelope for
Committed/Anticipated assets."""
function _isp2026_core_accounting_capacity(status, installed, envelope)
    installed isa Real && isfinite(installed) && installed >= 0 || throw(
        ArgumentError("Named asset has invalid installed capacity $(repr(installed))."),
    )
    envelope isa Real && isfinite(envelope) && envelope >= 0 ||
        throw(ArgumentError("Named asset has invalid seasonal envelope $(repr(envelope))."))
    status in ("Existing", "Additional policy-supported project") &&
        return Float64(installed)
    status in ("Committed", "Anticipated") && return Float64(envelope)
    throw(
        ArgumentError(
            "Unsupported named-asset status for Core accounting: $(repr(status)).",
        ),
    )
end

"""Join source, static, and Core-accounting capacity without replacing mapping metadata."""
function enrich_isp2026_named_capacity(catalogue::DataFrame, capacity::DataFrame)
    named = filter(:source_section => ==(:named_asset), catalogue)
    _, named_index = _isp2026_index(named, :isp2026_summary_mapping)
    _, capacity_index = _isp2026_index(capacity, :isp2026_generator_maximum_capacity)
    for (key, row) in named_index
        haskey(capacity_index, key) || throw(
            ArgumentError(
                "Summary Mapping IASR ID $(repr(key)) at source row $(named.source_row[row]) has no Maximum capacity row.",
            ),
        )
    end
    result = copy(catalogue)
    for field in (
        :capacity_source_row,
        :source_installed_capacity_mw,
        :seasonal_max_capacity_mw,
        :seasonal_source_row,
        :static_capacity_mw,
        :seasonal_envelope_mw,
        :core_accounting_capacity_mw,
        :installed_capacity_mw,
        :storage_capacity_mwh,
        :commissioning_date,
        :policy,
    )
        type = field == :capacity_source_row ? Union{Missing,Int} : Any
        result[!, field] = Vector{type}(missing, nrow(result))
    end
    for (index, row) in enumerate(eachrow(result))
        row.source_section == :named_asset || continue
        source_index = capacity_index[row.asset_key]
        result[index, :capacity_source_row] = capacity.source_row[source_index]
        result[index, :source_installed_capacity_mw] =
            capacity[source_index, :source_installed_capacity_mw]
        for field in (
            :seasonal_max_capacity_mw,
            :seasonal_source_row,
            :static_capacity_mw,
            :seasonal_envelope_mw,
        )
            result[index, field] = capacity[source_index, field]
        end
        result[index, :core_accounting_capacity_mw] = _isp2026_core_accounting_capacity(
            row.status,
            capacity[source_index, :source_installed_capacity_mw],
            capacity[source_index, :seasonal_envelope_mw],
        )
        result[index, :commissioning_date] = capacity[source_index, "Commissioning date"]
        result[index, :policy] = capacity[source_index, "Policy"]
        for (field, column) in (
            (:installed_capacity_mw, "Installed capacity (MW)"),
            (:storage_capacity_mwh, "Storage Capacity (MWh)"),
        )
            value = _isp_number(
                capacity[source_index, column],
                capacity,
                source_index,
                :isp2026_generator_maximum_capacity,
                field,
            )
            if ismissing(value)
                field == :installed_capacity_mw && throw(
                    ArgumentError(
                        "Maximum capacity IASR ID $(repr(row.asset_key)) at source row $(result.capacity_source_row[index]) has no installed MW.",
                    ),
                )
            elseif value < 0
                throw(
                    ArgumentError(
                        "Maximum capacity IASR ID $(repr(row.asset_key)) at source row $(result.capacity_source_row[index]) has negative $(field).",
                    ),
                )
            end
            result[index, field] = value
        end
    end
    return result
end

function _isp2026_candidate_property_source(table, key_column, source_label)
    table === nothing && return nothing
    index = Dict{String,Vector{Int}}()
    # Workbook lookups ignore case; repeated keys remain visible to the uniqueness check.
    for row in axes(table, 1)
        key = table[row, key_column]
        ismissing(key) && continue
        push!(get!(index, lowercase(strip(String(key))), Int[]), row)
    end
    return (; table, index, source_label)
end

function _isp2026_candidate_property_row(lookup, key, asset)
    context = "Summary Mapping candidate $(repr(asset.asset_key)) at source row $(asset.source_row)"
    key isa AbstractString && !isempty(strip(key)) || throw(
        ArgumentError(
            "$(context) has no valid $(lookup.source_label) mapping key: $(repr(key)).",
        ),
    )
    matches = get(lookup.index, lowercase(strip(String(key))), Int[])
    length(matches) == 1 || throw(
        ArgumentError(
            "$(context) maps $(repr(key)) to $(length(matches)) $(lookup.source_label) rows: $(lookup.table.source_row[matches]).",
        ),
    )
    return lookup.table[only(matches), :]
end

"""Enrich each candidate with shared physical assumptions, retaining every candidate identity."""
function enrich_isp2026_candidate_properties(
    catalogue::DataFrame,
    capacity::DataFrame,
    emissions::DataFrame,
    reliability::DataFrame,
    storage::DataFrame;
    new_entrant_data_summary::Union{Nothing,DataFrame} = nothing,
    new_gpg_minimum_stable_level::Union{Nothing,DataFrame} = nothing,
    new_generator_max_ramp_rates::Union{Nothing,DataFrame} = nothing,
)
    result = copy(catalogue)
    lookups = (
        capacity = _isp2026_candidate_property_source(
            capacity,
            "Technology Type",
            :new_entrant_maximum_capacity,
        ),
        emissions = _isp2026_candidate_property_source(
            emissions,
            "Technology",
            :new_entrant_emissions_intensity,
        ),
        reliability = _isp2026_candidate_property_source(
            reliability,
            "Fuel type",
            :generator_reliability_new_entrants,
        ),
        data_summary = _isp2026_candidate_property_source(
            new_entrant_data_summary,
            "IASR ID",
            :new_entrant_data_summary,
        ),
        minimum = _isp2026_candidate_property_source(
            new_gpg_minimum_stable_level,
            "Technology",
            :new_gpg_minimum_stable_level,
        ),
        ramps = _isp2026_candidate_property_source(
            new_generator_max_ramp_rates,
            "Technology",
            :new_generator_max_ramp_rates,
        ),
        storage = _isp2026_candidate_property_source(
            storage,
            :join_key,
            :storage_properties,
        ),
    )
    number(lookup, row, column, field) =
        _isp_number(row[column], lookup.table, row.source_row, lookup.source_label, field)
    fields = (
        :unit_size_mw,
        :units_per_plant,
        :plant_size_mw,
        :new_capacity_source_row,
        :emissions_kg_per_mwh,
        :emissions_source_row,
        :fullout,
        :partialout,
        :derate,
        :mttrfull,
        :mttrpart,
        :fullout_source_row,
        :partialout_source_row,
        :derate_source_row,
        :mttrfull_source_row,
        :mttrpart_source_row,
        :storage_source_row,
        :storage_source_family,
        :duration_hours,
        :charge_efficiency,
        :discharge_efficiency,
        :maximum_state_of_charge,
        :minimum_state_of_charge,
        :round_trip_efficiency,
        :annual_degradation,
        :new_entrant_data_source_row,
        :new_entrant_maximum_capacity_mw,
        :new_entrant_fom,
        :new_entrant_vom,
        :new_entrant_heat_rate,
        :new_entrant_auxiliary_load,
        :new_entrant_fuel_cost,
        :new_entrant_emissions_kg_per_mwh,
        :new_entrant_srmc,
        :technical_life_years,
        :new_entrant_pmin,
        :new_entrant_pmin_source_row,
        :new_entrant_rup,
        :new_entrant_rdw,
        :new_entrant_ramp_source_row,
    )
    for field in fields
        result[!, field] = Any[missing for _ in axes(result, 1)]
    end
    for (index, asset) in enumerate(eachrow(catalogue))
        asset.source_section == :new_entrant_asset || continue
        capacity_row =
            _isp2026_candidate_property_row(lookups.capacity, asset.technology, asset)
        unit, units, plant = (
            capacity_row["Unit size (MW)"],
            capacity_row["Number of units"],
            capacity_row["Total plant size (MW)"],
        )
        unit isa Real &&
        isfinite(unit) &&
        unit > 0 &&
        units isa Integer &&
        units > 0 &&
        plant isa Real &&
        isfinite(plant) &&
        isapprox(unit * units, plant; atol = _MW_MWH_TOLERANCE) || throw(
            ArgumentError(
                "Candidate $(repr(asset.asset_key)) has inconsistent unit/plant sizes at Maximum capacity source row $(capacity_row.source_row).",
            ),
        )
        result[index, :unit_size_mw] = Float64(unit)
        result[index, :units_per_plant] = Int(units)
        result[index, :plant_size_mw] = Float64(plant)
        result[index, :new_capacity_source_row] = capacity_row.source_row

        if new_entrant_data_summary !== nothing
            summary_row = _isp2026_candidate_property_row(
                lookups.data_summary,
                asset.asset_key,
                asset,
            )
            result[index, :new_entrant_data_source_row] = summary_row.source_row
            for (field, column) in (
                (:new_entrant_maximum_capacity_mw, "Maximum capacity (MW)"),
                (:new_entrant_fom, "FOM (\$/kW/annum)"),
                (:new_entrant_vom, "VOM \n(\$/MWh sent-out)"),
                (:new_entrant_heat_rate, "Heat rate\n(GJ/MWh HHV s.o.)"),
                (:new_entrant_auxiliary_load, "Auxiliary load (% of nameplate capacity)"),
                (:new_entrant_fuel_cost, "Fuel cost (\$/GJ)1"),
                (:new_entrant_emissions_kg_per_mwh, "Scope 1 Emissions (kg/MWh)"),
                (:new_entrant_srmc, "SRMC (\$/MWh)"),
            )
                result[index, field] =
                    number(lookups.data_summary, summary_row, column, field)
            end
            technical_life_column = Symbol("Technical life (years)")
            if hasproperty(summary_row, technical_life_column)
                result[index, :technical_life_years] = number(
                    lookups.data_summary,
                    summary_row,
                    technical_life_column,
                    :technical_life_years,
                )
            end
        end

        emission =
            _isp2026_candidate_property_row(lookups.emissions, asset.technology, asset)
        result[index, :emissions_kg_per_mwh] =
            emission["Scope 1 emissions intensity (kg/MWh as-gen)"]
        result[index, :emissions_source_row] = emission.source_row
        for (field, mapping, column) in (
            (:fullout, "Forced outage rate", "Full outage (% of time)"),
            (:partialout, "Partial outage (% of time)", "Partial outage (% of time)"),
            (:derate, "Partial outage (% of time)", "Partial Outage Derating Factor (%)"),
            (:mttrfull, "Mean time to repair", "Full outage MTTR (hrs)"),
            (:mttrpart, "Partial outage", "Partial outage MTTR (hrs)"),
        )
            property =
                _isp2026_candidate_property_row(lookups.reliability, asset[mapping], asset)
            result[index, field] = property[column]
            result[index, Symbol(field, :_source_row)] = property.source_row
        end
        if new_gpg_minimum_stable_level !== nothing
            property =
                _isp2026_candidate_property_row(lookups.minimum, asset.technology, asset)
            fraction = number(
                lookups.minimum,
                property,
                "Min Stable Level (% of nameplate)",
                :new_entrant_pmin,
            )
            result[index, :new_entrant_pmin] = fraction * Float64(unit)
            result[index, :new_entrant_pmin_source_row] = property.source_row
        end
        if new_generator_max_ramp_rates !== nothing
            property =
                _isp2026_candidate_property_row(lookups.ramps, asset.technology, asset)
            for (field, column) in (
                (:new_entrant_rup, "Max Ramp Up (MW/min)"),
                (:new_entrant_rdw, "Max Ramp Down (MW/min)"),
            )
                result[index, field] = number(lookups.ramps, property, column, field)
            end
            result[index, :new_entrant_ramp_source_row] = property.source_row
        end
        technology = lowercase(asset.technology)
        if startswith(technology, "battery storage") ||
           startswith(technology, "pumped hydro") ||
           technology == "distributed resources batteries"
            storage_key = asset.technology
            candidate_key = lowercase(strip(String(asset.asset_key)))
            if startswith(technology, "pumped hydro") && any(
                row ->
                    row.source_family === :new_entrant_pumped_hydro_storage_properties &&
                    lowercase(strip(String(row.join_key))) == candidate_key,
                eachrow(storage),
            )
                storage_key = asset.asset_key
            end
            property = _isp2026_candidate_property_row(lookups.storage, storage_key, asset)
            result[index, :storage_source_row] = property.source_row
            result[index, :storage_source_family] = property.source_family
            for field in (
                :duration_hours,
                :charge_efficiency,
                :discharge_efficiency,
                :maximum_state_of_charge,
                :minimum_state_of_charge,
                :round_trip_efficiency,
                :annual_degradation,
            )
                result[index, field] = property[field]
            end
        end
    end
    return result
end

"""Return named thermal IASR ID => installed MW from the 2026 PLEXOS models, for each unit
they model as one PLEXOS unit."""
function _isp2026_thermal_unit_capacity(root::AbstractString, catalogue::DataFrame)
    thermal = Set(
        String(row.asset_key) for
        row in eachrow(catalogue) if row.source_section == :named_asset &&
            _generator_fuel_key(row.fuel) in _GENERATOR_THERMAL_FUELS
    )
    # NOTE: The 2026 PLEXOS models date no thermal `Max Capacity` change, so no scenario
    # reads capacity events.
    plexos = _isp_generator_unit_capacity(
        root,
        2026,
        thermal,
        Int[],
        _isp_schedule_bounds(Val(2026))...,
    )
    # NOTE: Dubbo GT is the one thermal unit whose PLEXOS installed MW differs from the IASR:
    # `Maximum capacity!G651` gives 57 MW, and the 2026 PLEXOS models give `Max Capacity`
    # 180 MW and `Units` 1 from 2025-07-01, as its `Seasonal ratings` reach 180 MW from
    # FY2032-33 and the Core outlook counts it. LONSDALE, PTSTAN1_1, and PTSTAN1_2 are 18
    # PLEXOS engines each whose rounded `Max Capacity` sums to 20.196 and 28.296 MW, against
    # the IASR's 20.2 and 28.3 MW, so they keep the IASR value.
    return Dict(name => mw for (name, mw) in plexos.static if plexos.unit_count[name] == 1)
end

"""Build the asset catalogue with named-asset capacity, and the normalized capacity it used."""
function _isp2026_named_capacity_catalogue(
    inputs_workbook::ISP2026InputsWorkbook;
    named = read_isp2026_summary_mapping_section(
        inputs_workbook,
        :summary_mapping_named_assets,
    ),
    raw_capacity = read_isp2026_generator_maximum_capacity(inputs_workbook),
    model_root = nothing,
)
    catalogue = build_isp2026_asset_catalogue(inputs_workbook; named)
    canonical_capacity = _isp2026_static_reconcile_capacity(catalogue, raw_capacity)
    seasonal = read_isp2026_generator_seasonal_ratings(inputs_workbook)
    capacity = normalize_isp2026_generator_maximum_capacity_source(
        canonical_capacity,
        seasonal,
        canonical_capacity;
        unit_capacity = model_root === nothing ? Dict{String,Float64}() :
                        _isp2026_thermal_unit_capacity(model_root, catalogue),
    )
    return (
        catalogue = enrich_isp2026_named_capacity(catalogue, capacity),
        named_capacity = capacity,
        named_seasonal_ratings = seasonal,
    )
end

"""Prepare identity and capacity/property assumptions without reading an ODP outcome."""
build_isp2026_asset_properties(inputs_workbook::ISP2026InputsWorkbook) =
    build_isp2026_asset_properties(
        inputs_workbook,
        _isp2026_named_capacity_catalogue(inputs_workbook).catalogue,
    )

"""Add candidate, storage and operating properties to a catalogue that already has named-asset capacity."""
function build_isp2026_asset_properties(
    inputs_workbook::ISP2026InputsWorkbook,
    catalogue::DataFrame;
    storage = normalize_isp2026_ess_sources(
        read_isp2026_battery_storage_properties(inputs_workbook),
        read_isp2026_existing_pumped_hydro_storage_properties(inputs_workbook),
        read_isp2026_new_entrant_pumped_hydro_storage_properties(inputs_workbook),
    ),
    new_reliability = read_isp2026_generator_reliability_new_entrants(inputs_workbook),
)
    return enrich_isp2026_candidate_properties(
        catalogue,
        read_isp2026_new_entrant_maximum_capacity(inputs_workbook),
        read_isp2026_new_entrant_emissions_intensity(inputs_workbook),
        new_reliability,
        storage,
        new_entrant_data_summary = build_isp2026_new_entrant_economics(inputs_workbook),
        new_gpg_minimum_stable_level = read_isp2026_new_gpg_minimum_stable_level(
            inputs_workbook,
        ),
        new_generator_max_ramp_rates = read_isp2026_new_generator_max_ramp_rates(
            inputs_workbook,
        ),
    )
end

"""Select the literal `CDP4 (ODP)` rows from a CDP-labelled outlook table, never `CDP14`."""
function select_isp2026_odp(rows::DataFrame)::DataFrame
    hasproperty(rows, :CDP) ||
        throw(ArgumentError("select_isp2026_odp requires a `CDP` column."))
    selected = rows[rows.CDP .== _ISP26_ODP, :]
    nrow(selected) > 0 ||
        throw(ArgumentError("No `$(_ISP26_ODP)` rows found in the supplied outlook table."))
    return selected
end

function _isp2026_select_utility_vre_odp(rows::DataFrame)::DataFrame
    selected = select_isp2026_odp(rows)
    hasproperty(selected, :Technology) || throw(
        ArgumentError("2026 ISP utility-VRE ODP selection requires a `Technology` column."),
    )
    allowed = Set(entry.odp_technology for entry in ISP26_VRE_CROSSWALK)
    # REZ Generation Capacity uses `Solar` and `Offshore Wind`; Capacity uses
    # `Utility-scale solar` and `Offshore wind`.
    occursin("REZ", uppercase(join(names(selected)))) &&
        push!(allowed, "Solar", "Offshore Wind")
    return selected[in.(String.(selected[!, :Technology]), Ref(allowed)), :]
end

"""Return the utility-VRE aggregate identities of the static Generator output, each of which must
be active and name an existing Bus subregion. REZ-resolution output (an `id_rez` column) keeps only
the `LSPV_<bus>`/`WIND_<bus>` rows, leaving out its `LSPV_<REZ>`/`WIND_<REZ>` pieces."""
function _isp2026_utility_vre_aggregate_ids(ts::ParseISPtimeStatic)::DataFrame
    generators = ts.gen
    if hasproperty(generators, :id_rez)
        aggregate_names = Set(
            "$(prefix)_$(bus)" for prefix in ("LSPV", "WIND") for
            bus in String.(ts.bus.name)
        )
        generators = generators[in.(String.(generators.name), Ref(aggregate_names)), :]
    end
    rows = _utility_vre_aggregate_ids(Pair.(generators.name, generators.id_gen))
    bus_subregions = Set(String.(ts.bus.name))
    active = Dict(String(row.name) => row.active for row in eachrow(ts.gen))
    for row in eachrow(rows)
        row.subregion in bus_subregions || throw(
            ArgumentError(
                "2026 ISP utility-VRE Generator identity `$(row.asset_key)` references " *
                "unknown Bus subregion `$(row.subregion)`.",
            ),
        )
        active[row.asset_key] === true || throw(
            ArgumentError(
                "2026 ISP utility-VRE Generator identity `$(row.asset_key)` is not active.",
            ),
        )
    end
    return rows
end

function _isp2026_vre_crosswalk(odp_technology)
    index = findfirst(
        entry -> entry.odp_technology == String(odp_technology),
        ISP26_VRE_CROSSWALK,
    )
    index === nothing && throw(
        ArgumentError("Unsupported 2026 ISP VRE outlook technology `$(odp_technology)`."),
    )
    return ISP26_VRE_CROSSWALK[index]
end

function _isp2026_vre_inventory_crosswalk(inventory_technology)
    index = findfirst(
        entry -> entry.inventory_technology == String(inventory_technology),
        ISP26_VRE_CROSSWALK,
    )
    index === nothing && return nothing
    return ISP26_VRE_CROSSWALK[index]
end

function _isp2026_validate_generator_odp_tables(core_capacity)
    isempty(core_capacity) && throw(ArgumentError("core_capacity must not be empty."))
    for (scenario_id, table) in core_capacity
        scenario_label = isp2026_scenario_label(Int(scenario_id))
        context = "core_capacity for scenario $(scenario_id)"
        hasproperty(table, :CDP) || throw(
            ArgumentError(
                "$(context) has no `CDP`; pass the literal `$(_ISP26_ODP)` selection from `select_isp2026_odp`.",
            ),
        )
        all(==(_ISP26_ODP), table[!, :CDP]) || throw(
            ArgumentError(
                "$(context) contains a different CDP; pass the literal `$(_ISP26_ODP)` selection from `select_isp2026_odp`.",
            ),
        )
        hasproperty(table, :sensitivity) && throw(
            ArgumentError(
                "$(context) carries `sensitivity`; read_isp2026_sensitivity_capacity cannot supply a Core scenario.",
            ),
        )
        hasproperty(table, :scenario_id) &&
            !all(==(Int(scenario_id)), table[!, :scenario_id]) &&
            throw(
                ArgumentError(
                    "$(context) has embedded `scenario_id` values that differ from its dictionary key.",
                ),
            )
        hasproperty(table, :scenario) &&
            !all(==(scenario_label), table[!, :scenario]) &&
            throw(
                ArgumentError(
                    "$(context) has embedded `scenario` labels that differ from $(repr(scenario_label)).",
                ),
            )
    end
    return nothing
end

"""Partition source-native VRE rows from the static Generator inventory and reconcile existing MW."""
function _isp2026_generator_vre_partition(inventory::DataFrame, core_capacity)
    inventory_source = :isp2026_named_asset_inventory
    tech_column = _isp_column(
        inventory,
        _ISP26_GENERATOR_FIELDS.tech,
        inventory_source;
        required = true,
    )
    subregion_column =
        _isp_column(inventory, ("Sub-region",), inventory_source; required = true)
    status_column = _isp_column(inventory, ("Status",), inventory_source; required = true)
    iasr_column =
        _isp_column(inventory, _ISP26_IASR_COLUMNS, inventory_source; required = true)

    # ODP defines aggregate identities, including subregions without existing VRE.
    odp_technology_labels = Set(entry.odp_technology for entry in ISP26_VRE_CROSSWALK)
    all_buckets = Set{Tuple{String,Symbol}}()
    for table in values(core_capacity)
        for row in axes(table, 1)
            technology = _isp_optional_text(table[row, :Technology])
            technology === missing && continue
            String(technology) in odp_technology_labels || continue
            subregion = _isp_optional_text(table[row, :Subregion])
            subregion === missing && continue
            crosswalk = _isp2026_vre_crosswalk(technology)
            push!(all_buckets, (String(subregion), crosswalk.schedule_technology))
        end
    end

    vre_aliases = Set{String}()
    existing_capacity = Dict{Tuple{String,Symbol},Float64}()
    for row in axes(inventory, 1)
        technology = _isp_optional_text(inventory[row, tech_column])
        crosswalk =
            technology === missing ? nothing : _isp2026_vre_inventory_crosswalk(technology)
        crosswalk === nothing && continue
        key = _isp2026_key(inventory[row, iasr_column], inventory, row, inventory_source)
        subregion = _isp_optional_text(inventory[row, subregion_column])
        subregion === missing && throw(
            ArgumentError(
                "VRE generator `$(key)` at $(_isp_source_row(inventory, row)) has no `Sub-region`.",
            ),
        )
        bucket = (String(subregion), crosswalk.schedule_technology)
        # Require an aggregate destination before omitting source units,
        # preventing silent capacity loss.
        bucket in all_buckets || throw(
            ArgumentError(
                "VRE generator `$(key)` at $(_isp_source_row(inventory, row)) has no `CDP4 (ODP)` aggregate in any core_capacity scenario for subregion `$(subregion)`, technology `$(crosswalk.odp_technology)`; resolve the mapping before excluding this source row.",
            ),
        )
        push!(vre_aliases, key)
        status = _isp_optional_text(inventory[row, status_column])
        status == "Existing" || continue
        capacity_mw = _isp2026_value(
            inventory,
            row,
            _ISP26_GENERATOR_FIELDS.pmax,
            inventory_source,
            :pmax,
        )
        capacity_mw === missing && continue
        existing_capacity[bucket] = get(existing_capacity, bucket, 0.0) + capacity_mw
    end

    return (; vre_aliases, all_buckets, existing_capacity)
end
