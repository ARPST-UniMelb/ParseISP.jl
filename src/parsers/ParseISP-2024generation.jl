# `Summary Mapping` spells these stations differently from the other 2024 generator tables.
const _ISP24_STATION_NAMES = Dict(
    "Devils Gate" => "Devils gate",
    "Bungala One Solar Farm" => "Bungala one Solar Farm",
    "Tallawarra B*" => "Tallawarra B",
)
_isp2024_station_name(name) = get(_ISP24_STATION_NAMES, name, name)

"""Read the five 2024 named-rating sections, preserving source DUIDs and station membership."""
function read_isp2024_named_seasonal_ratings(inputs_workbook::ISP2024InputsWorkbook)
    sections = (
        :seasonal_ratings_existing_generators,
        :seasonal_ratings_committed_generators,
        :seasonal_ratings_anticipated_projects,
        :seasonal_ratings_existing_committed_and_anticipated_batteries,
        :seasonal_ratings_additional_projects,
    )
    tables = DataFrame[]
    blocks = ((:peak, 4), (:summer, 14), (:winter, 24))
    for section in sections
        spec = source_spec(section, 2024)
        cells = read_xlsx_cells(inputs_workbook, spec)
        cells[1, 1:3] == Any["Generator", "DUID", "Region"] || throw(
            ArgumentError(
                "Source $(spec.id) has unexpected named-rating identity headers.",
            ),
        )
        year_columns = Vector{Int}[]
        for (state, first_column) in blocks
            label =
                state == :peak ? "Summer Peak" :
                state == :summer ? "Summer Typical" : "Winter"
            cells[1, first_column] == label ||
                throw(ArgumentError("Source $(spec.id) is missing its $(label) header."))
            push!(
                year_columns,
                [
                    _isp2024_seasonal_rating_year(cells[2, column], state) for
                    column = first_column:(first_column+9)
                ],
            )
        end
        all(==(first(year_columns)), year_columns) || throw(
            ArgumentError(
                "Source $(spec.id) has inconsistent seasonal rating-year blocks.",
            ),
        )
        allunique(first(year_columns)) ||
            throw(ArgumentError("Source $(spec.id) repeats a seasonal rating year."))
        table = _seasonal_rating_rows(cells, spec, blocks, year_columns; key_column = 2)
        first_source_row = _isp_cell_range_start_row(spec.cell_range)
        table.station =
            [String(cells[row-first_source_row+1, 1]) for row in table.source_row]
        table.region =
            [String(cells[row-first_source_row+1, 3]) for row in table.source_row]
        table.source_section = fill(section, nrow(table))
        push!(tables, table)
    end
    return reduce(vcat, tables)
end

# Summer columns are financial years; Winter columns are calendar years.
function _isp2024_seasonal_rating_year(value, state::Symbol)
    header = _isp_cell_text(value)
    state == :winter && return parse(Int, header)
    matched = match(r"^(\d{4})-(\d{2})$", header)
    matched === nothing &&
        throw(ArgumentError("Invalid 2024 seasonal financial year $(repr(header))."))
    start = parse(Int, matched[1])
    parse(Int, matched[2]) == mod(start + 1, 100) ||
        throw(ArgumentError("Inconsistent 2024 seasonal financial year $(repr(header))."))
    return start
end

"""Give each thermal unit its own DUID's ratings, and each station row its source members'
summed MW divided by its represented unit count. `station_keys` resolves every source station
to its canonical named inventory identity; non-Generator owners remain in the unfiltered source
table for their own adapters."""
function normalize_isp2024_generator_seasonal_ratings(
    ratings::DataFrame,
    generators::DataFrame,
    station_keys::AbstractDict,
)
    owners = Dict(String(row.asset_key) => row for row in eachrow(generators))
    canonical = String[]
    for row in eachrow(ratings)
        unit = String(row.asset_key)
        haskey(owners, unit) && (push!(canonical, unit); continue)
        haskey(station_keys, row.station) || throw(
            ArgumentError(
                "2024 seasonal station $(repr(row.station)) at source row $(row.source_row) has no inventory owner.",
            ),
        )
        push!(canonical, String(station_keys[row.station]))
    end
    source = copy(ratings)
    source.station_key = canonical
    filter!(row -> haskey(owners, row.station_key), source)
    result = DataFrame(
        asset_key = String[],
        rating_year = Int[],
        state = Symbol[],
        rating_mw = Float64[],
        region = String[],
        source_row = Int[],
    )
    for group in groupby(source, [:station_key, :rating_year, :state])
        key = String(first(group.station_key))
        allunique(group.asset_key) || throw(
            ArgumentError(
                "2024 Generator $(repr(key)) has repeated seasonal source members.",
            ),
        )
        any(ismissing, group.rating_mw) && throw(
            ArgumentError(
                "2024 Generator $(repr(key)) has an incomplete source-member seasonal rating.",
            ),
        )
        units = Int(owners[key].n)
        units > 0 || throw(
            ArgumentError("2024 named Generator $(repr(key)) has no represented units."),
        )
        push!(
            result,
            (
                key,
                Int(first(group.rating_year)),
                first(group.state),
                sum(group.rating_mw) / units,
                only(unique(String.(group.region))),
                minimum(group.source_row),
            ),
        )
    end
    return result
end

"""Build 2024 named Generator seasonal limits using its FY-Summer/calendar-Winter clock."""
function build_isp2024_generator_seasonal_pmax_events(
    generators::DataFrame,
    seasonal_ratings::DataFrame,
    timeslice::DataFrame,
    scenarios::AbstractVector{<:Integer},
    schedule_start::DateTime,
    schedule_end::DateTime,
)
    ratings = _seasonal_rating_indexes(
        seasonal_ratings;
        source_label = :isp2024_generator_seasonal_ratings,
    )
    regions = Dict(
        lowercase(String(first(group.asset_key))) =>
            only(unique(String.(group.region))) for
        group in groupby(seasonal_ratings, :asset_key)
    )
    _validate_seasonal_region_keys(regions)
    rating_boundaries = [DateTime(y, 7, 1) for y = year(schedule_start):year(schedule_end)]
    return _seasonal_pmax_events(
        generators,
        regions,
        ratings,
        timeslice,
        scenarios,
        schedule_start,
        schedule_end,
        rating_boundaries,
    )
end

"""Read year-independent 2024 technology percentages from their owning seasonal table."""
function read_isp2024_technology_seasonal_ratings(inputs_workbook::ISP2024InputsWorkbook)
    spec = source_spec(:seasonal_ratings_new_generation_technologies, 2024)
    return _technology_seasonal_rating_rows(read_xlsx_cells(inputs_workbook, spec), spec)
end

"""Return `Seasonal ratings` station name => `Summary Mapping` station name, the spelling the
other 2024 generator tables use."""
_isp2024_seasonal_source_name(station) = replace(
    String(station),
    "Townsville Power Station." => "Townsville Power Station",
    "Bogong / Mackay" => "Bogong / MacKay",
    "Lincoln Gap Wind Farm - Stage 2" => "Lincoln Gap Wind Farm - stage 2",
)

"""Return `Summary Mapping` station name => output station name."""
_isp2024_output_station_names(sources) = Dict(
    String(name) => _isp2024_station_name(String(mapped)) for
    (name, mapped) in zip(sources.mapping_names, sources.mapping_mlf) if
    name isa AbstractString && mapped isa AbstractString
)

function _isp2024_seasonal_station_keys(ratings, sources, generator)
    names = _isp2024_output_station_names(sources)
    technologies = Dict(
        String(row[1]) => String(row[2]) for row in eachrow(sources.summary_mapping) if
        row[1] isa AbstractString && row[2] isa AbstractString
    )
    generators = Set(String.(generator.rows.name))
    storage = Set(String.(generator.pumped_storage_stations.Generator))
    result = Dict{String,String}()
    for station in unique(String.(ratings.station))
        source_name = _isp2024_seasonal_source_name(station)
        key = names[source_name]
        technology = lowercase(technologies[source_name])
        key in generators ||
            key in storage ||
            any(label -> occursin(label, technology), ("wind", "solar", "battery")) ||
            throw(
                ArgumentError(
                    "2024 seasonal station $(repr(station)) has no Generator, storage or VRE owner.",
                ),
            )
        result[station] = key
    end
    return result
end

"""Build the 2024 generator summary by stacking its three `Existing Gen Data Summary` tables (Existing generators, Committed generators, Anticipated projects; columns B:U) in worksheet order."""
_build_isp2024_generator_summary(inputs_workbook::ISP2024InputsWorkbook) = reduce(
    vcat,
    [
        ParseISP.read_xlsx_with_header(inputs_workbook, spec) for
        spec in ISP24_EXISTING_GENERATOR_SUMMARY_SOURCES
    ],
)

"""Build the 2024 existing and committed generator table by stacking two `Existing Gen Data Summary` tables (Existing generators, Committed generators; columns B:K) in worksheet order."""
_build_isp2024_existing_and_committed_generators(inputs_workbook::ISP2024InputsWorkbook) =
    reduce(
        vcat,
        [
            ParseISP.read_xlsx_with_header(inputs_workbook, spec) for
            spec in ISP24_EXISTING_AND_COMMITTED_GENERATORS_SOURCES
        ],
    )

"""Read the 2024 generator source tables and legacy 2019 minimum-up times."""
function read_isp2024_generator_sources(
    inputs_workbook::ISP2024InputsWorkbook,
    isp2019_inputs_workbook::ISP2019InputsWorkbook,
)::NamedTuple
    # Summary Mapping columns B (generator name), N (Forced outage rate category, Full
    # outage, Post 2022), and AA (MLF lookup label) share rows.
    mapping_lookups = _isp2024_summary_mapping_table(inputs_workbook, "B6:AA680")
    return (
        mapping_names = mapping_lookups[!, 1],
        mapping_reliability = mapping_lookups[!, 13],
        mapping_mlf = mapping_lookups[!, 26],
        existing_max_capacity = ParseISP.read_xlsx_with_header(
            inputs_workbook,
            ISP24_EXISTING_GENERATOR_MAX_CAPACITY_SOURCE,
        ),
        committed_max_capacity = ParseISP.read_xlsx_with_header(
            inputs_workbook,
            ISP24_COMMITTED_GENERATOR_MAX_CAPACITY_SOURCE,
        ),
        anticipated_max_capacity = ParseISP.read_xlsx_with_header(
            inputs_workbook,
            ISP24_ANTICIPATED_GENERATOR_MAX_CAPACITY_SOURCE,
        ),
        summary_mapping = _isp2024_summary_mapping_table(inputs_workbook, "B4:I680"),
        coal_min_stable_generation = ParseISP.read_xlsx_with_header(
            inputs_workbook,
            ISP24_COAL_MINIMUM_STABLE_GENERATION_SOURCE,
        ),
        gpg_min_stable_generation = ParseISP.read_xlsx_with_header(
            inputs_workbook,
            ISP24_GPG_MINIMUM_STABLE_GENERATION_SOURCE,
        ),
        min_up_down_time = generator_min_up_down_time(
            inputs_workbook,
            isp2019_inputs_workbook,
        ),
        ramp_rates = ParseISP.read_xlsx_with_header(
            inputs_workbook,
            ISP24_GENERATOR_RAMP_RATES_SOURCE,
        ),
        retirements = ParseISP.read_xlsx_with_header(
            inputs_workbook,
            ISP24_GENERATOR_RETIREMENTS_SOURCE,
        ),
        existing_reliability = ParseISP.read_xlsx_with_header(
            inputs_workbook,
            ISP24_EXISTING_GENERATOR_RELIABILITY_SOURCE,
        ),
        new_reliability = ParseISP.read_xlsx_with_header(
            inputs_workbook,
            ISP24_NEW_GENERATOR_RELIABILITY_SOURCE,
        ),
        existing_summary = _build_isp2024_generator_summary(inputs_workbook),
        additional_summary = ParseISP.read_xlsx_with_header(
            inputs_workbook,
            ISP24_ADDITIONAL_GENERATOR_SUMMARY_SOURCE,
        ),
        emissions = ParseISP.read_xlsx_with_header(
            inputs_workbook,
            ISP24_GENERATOR_EMISSIONS_SOURCE,
        ),
        named_seasonal_ratings = read_isp2024_named_seasonal_ratings(inputs_workbook),
        ccgt_unit_capacity = Dict(
            String(row[2]) => Float64(row[4]) for row in eachrow(
                ParseISP.read_xlsx_with_header(
                    inputs_workbook,
                    ISP24_CCGT_UNIT_MAX_CAPACITY_SOURCE,
                ),
            ) if !ismissing(row[2])
        ),
    )
end

# NOTE: Snapper Point keeps the package `Diesel` fuel. The 2024 IASR `Summary Mapping` gives
# Gas (I47) and OCGT (C47); the 2024 PLEXOS models place SNAPPER1_1 to SNAPPER1_5 in
# Generator category `Liquid Fuel SA` but give each the Fuel `New OCGT SA`.
const _ISP24_FUEL_BY_STATION = Dict("Snapper Point Power Station" => "Diesel")

"""Return output station name => its `Seasonal ratings` DUIDs in worksheet order."""
function _isp2024_units_by_station(ratings::DataFrame, names::AbstractDict)
    result = Dict{String,Vector{String}}()
    for row in eachrow(unique(sort(ratings, :source_row), [:station, :asset_key]))
        source = _isp2024_seasonal_source_name(row.station)
        haskey(names, source) || continue
        units = get!(result, names[source], String[])
        String(row.asset_key) in units || push!(units, String(row.asset_key))
    end
    return result
end

"""Replace each thermal station row with one row per `units_by_station` DUID, keyed `unit`.
A unit's `cap` is its `unit_capacity` entry, else an equal share of the station's IASR
capacity; its minimum load and ramp rates come from `commitment`, a unit without a ramp
takes its station's, and a combined-cycle unit takes its gas or steam turbine type from
`technology`. Other rows keep their station key,
unit count and `cap = CAPACITY / n`."""
function _isp2024_thermal_units(
    stations::DataFrame,
    units_by_station::AbstractDict,
    commitment::AbstractDict,
    technology::AbstractDict,
    unit_capacity::AbstractDict,
)
    stations = copy(stations)
    stations.unit = [
        row.thermal ? units_by_station[String(row.Generator)] : [String(row.Generator)]
        for row in eachrow(stations)
    ]
    stations.cap = [
        row.CAPACITY / (row.thermal ? length(row.unit) : row.n) for row in eachrow(stations)
    ]
    result = flatten(stations, :unit)
    none = (MSG = missing, rup = missing, rdw = missing)
    for field in (:MSG, :rup, :rdw)
        result[!, field] = [
            row.thermal ? get(commitment, row.unit, none)[field] : missing for
            row in eachrow(result)
        ]
    end
    # NOTE: The 2024 IASR `Max Ramp Rates` lists only the gas turbines of each combined-cycle
    # station (CPSA_GT1, DDPS1_GT1, OsborneGT, PPCCGTGT1, TVCC201_GT, YABULU), and the 2024
    # PLEXOS models give no ramp. As pre-0.1.0 gave the whole station its gas-turbine ramp,
    # each steam turbine takes its station's ramp.
    for field in (:rup, :rdw), group in groupby(result, :Generator)
        known = collect(skipmissing(group[!, field]))
        isempty(known) || (group[!, field] .= coalesce.(group[!, field], first(known)))
    end
    for row in eachrow(result)
        row.thermal || continue
        row.n = 1
        row.cap = get(unit_capacity, row.unit, row.cap)
        component = get(technology, row.unit, "")
        startswith(component, "CCGT - ") && (row.tech = row.type = component)
    end
    return result
end

"""Normalise 2024 generator rows from the source tables. Thermal stations become one row per
unit, sized by `unit_capacity` (DUID => MW) where it has the unit."""
function normalize_isp2024_generator_rows(
    sources::NamedTuple,
    buses::DataFrame;
    unit_capacity::AbstractDict,
)::NamedTuple
    mapping_names = sources.mapping_names
    GENS = sources.existing_max_capacity
    committed_max_capacity = sources.committed_max_capacity
    anticipated_max_capacity = sources.anticipated_max_capacity
    summary_mapping = sources.summary_mapping
    min_stable_generation = sources.coal_min_stable_generation
    gpg_min_stable_generation = sources.gpg_min_stable_generation
    ramp_rates = sources.ramp_rates
    retirements = sources.retirements
    existing_reliability = sources.existing_reliability
    new_reliability = sources.new_reliability
    generator_summary = sources.existing_summary
    additional_summary = sources.additional_summary
    emissions = sources.emissions

    output_names = _isp2024_output_station_names(sources)

    GENS[!, :Generator] = _isp2024_seasonal_source_name.(GENS[!, :Generator])

    summary_mapping = summary_mapping[completecases(summary_mapping), :]
    rename!(summary_mapping, 1 => :Generator)
    # `Summary Mapping` column I. The joins below replace `Fuel type` with column G of
    # `Existing Gen Data Summary`, the coal grade.
    iasr_fuel = Dict(
        output_names[String(row.Generator)] => String(row[Symbol("Fuel type")]) for
        row in eachrow(summary_mapping)
    )

    existing_generator_count = size(GENS, 1)
    GENS[!, Symbol("Commissioning date")] =
        [DateTime(2020) for k = 1:existing_generator_count]
    rename!(committed_max_capacity, [1, 2, 3, 4] .=> names(GENS))
    rename!(anticipated_max_capacity, [1, 2, 3, 4] .=> names(GENS))

    append!(GENS, committed_max_capacity)
    append!(GENS, anticipated_max_capacity)

    GENS = leftjoin(GENS, summary_mapping, on = :Generator, makeunique = true)
    select!(GENS, Not([:Region_1]))
    GENS[!, :Generator] = [output_names[String(n)] for n in GENS[!, :Generator]]


    # Both sheets name combined-cycle units `CCGT - Gas Turbine` or `CCGT - Steam Turbine`,
    # where `Summary Mapping` gives the station `CCGT`.
    unit_technology = Dict{String,String}()
    for table in (gpg_min_stable_generation, ramp_rates), row in eachrow(table)
        ismissing(row[2]) && continue
        unit, technology = String(row[2]), String(row[Symbol("Technology Type")])
        get!(unit_technology, unit, technology) == technology ||
            throw(ArgumentError("2024 ISP unit $(repr(unit)) has two technology types."))
    end
    # MSG is minimum stable generation: the coal rows plus the GPG rows.
    unit_commitment_parameters = unique(
        outerjoin(
            select(ramp_rates, 2 => :DUID, 4 => :rup, 5 => :rdw),
            vcat(
                select(min_stable_generation, 2 => :DUID, 3 => :MSG),
                select(gpg_min_stable_generation, 2 => :DUID, 4 => :MSG),
            ),
            on = :DUID,
        ),
    )
    allunique(unit_commitment_parameters.DUID) ||
        throw(ArgumentError("2024 ISP ramp and minimum-load rows repeat a unit."))
    unit_commitment = Dict(
        String(row.DUID) => (MSG = row.MSG, rup = row.rup, rdw = row.rdw) for
        row in eachrow(unit_commitment_parameters)
    )

    rename!(retirements, 1 => "Generator")
    retirements[!, :RETIRE] = DateTime.(ParseISP.parseif(retirements[:, 3]))

    # Match the station names used on the Maximum capacity sheet.
    retirements[!, :Generator] = replace.(
        _isp2024_seasonal_source_name.(retirements[!, :Generator]),
        "Eraring*" => "Eraring",
    )

    # These units have no DUID on the Retirement sheet, so the station name stands in.
    retirements[retirements[!, :Generator] .== "Kogan Gas", :DUID] .= "Kogan Gas"
    retirements[
        retirements[!, :Generator] .== "SA Hydrogen Turbine",
        :DUID,
    ] .= "SA Hydrogen Turbine"

    select!(retirements, Not(3))



    generator_summary = vcat(generator_summary, additional_summary)
    generator_summary = generator_summary[3:end, :]
    nonempty_rows = [
        !all(ismissing.(Matrix(generator_summary[k:k, 2:end]))) for
        k = 1:nrow(generator_summary)
    ]
    generator_summary = generator_summary[nonempty_rows, :]
    generator_summary = generator_summary[.!ismissing.(generator_summary[!, 2]), :]
    generator_summary = generator_summary[generator_summary[!, 2] .!= "Generator type", :]
    generator_summary = generator_summary[generator_summary[!, 2] .!= "Battery Storage", :]
    generator_summary[!, :Generator] =
        [output_names[String(n)] for n in generator_summary[!, :Generator]]

    generator_units = outerjoin(retirements, GENS, on = :Generator)
    rename!(
        generator_units,
        Dict(:Region => :Area, Symbol("Installed capacity (MW)") => :CAPACITY),
    )

    generator_units = outerjoin(
        generator_units,
        generator_summary,
        on = :Generator,
        matchmissing = :equal,
        makeunique = true,
    )
    bus_id = Dict(String(row.name) => Int64(row.id_bus) for row in eachrow(buses))
    generator_units.id_bus = [
        ismissing(k) ? missing : bus_id[String(k)] for
        k in generator_units[!, Symbol("ISP \nsub-region")]
    ]
    generator_units[!, Symbol("Technology type")] =
        [k for k in generator_units[!, Symbol("Generator type")]]
    generator_units[!, Symbol("Fuel type")] =
        [k for k in generator_units[!, Symbol("Fuel/technology type")]]
    select!(
        generator_units,
        Not([
            :Region,
            Symbol("Generator type"),
            Symbol("Regional build cost zone"),
            Symbol("ISP \nsub-region"),
            Symbol("Fuel/technology type"),
            Symbol("REZ location_1"),
        ]),
    )
    generator_units[!, :CAPACITY] = coalesce.(
        generator_units[!, :CAPACITY],
        generator_units[!, "Maximum capacity (MW)"],
    ) # Assign maximum capacity to generators with missing capacity
    generator_units = generator_units[.!ismissing.(generator_units[!, :Generator]), :]

    station_names = generator_units[!, :Generator]
    is_vre = (
        occursin.("solar", station_names) .| occursin.("wind", station_names) .|
        occursin.("Solar", station_names) .| occursin.("Wind", station_names) .|
        occursin.("Wind", coalesce.(generator_units[!, Symbol("Technology type")], "")) .| occursin.(
            "solar",
            coalesce.(generator_units[!, Symbol("Technology type")], ""),
        ) .| occursin.(
            "Solar",
            coalesce.(generator_units[!, Symbol("Technology type")], ""),
        )
    )

    is_bess = (
        occursin.("Hornsdale Power Reserve", generator_units[!, :Generator]) .|
        occursin.("BESS", generator_units[!, :Generator]) .|
        occursin.("Storage", generator_units[!, :Generator]) .|
        occursin.("Battery", generator_units[!, :Generator]) .|
        occursin.("Renewable Energy Hub", generator_units[!, :Generator])
    )

    vre_or_bess = is_vre .| is_bess

    synchronous_units = generator_units[.!vre_or_bess, :]


    sort!(synchronous_units, [Symbol("Fuel type"), :Generator]) #sort table
    unit_sources = _isp2024_generator_unit_sources(synchronous_units)
    # One row per station; `n` counts its `Retirement` rows.
    synchronous_stations = unique(synchronous_units, :Generator)
    synchronous_stations.n = [
        count(==(station), synchronous_units.Generator) for
        station in synchronous_stations.Generator
    ]
    station_meta = map(eachrow(synchronous_stations)) do row
        station = row.Generator
        technology_type = row[Symbol("Technology type")]
        fuel_type = row[Symbol("Fuel type")]
        properties = _generator_station_properties(station)
        iasr = get(iasr_fuel, station, missing)
        mapped =
            ismissing(iasr) ? nothing :
            get(_ISP24_FUEL_BY_STATION, String(station), _generator_fuel_key(iasr))
        is_thermal = mapped in _GENERATOR_THERMAL_FUELS
        if is_thermal
            f = mapped
            t = f == "Coal" ? fuel_type : technology_type
            ty = technology_type
            lat, lon =
                properties === nothing ? (0.0, 0.0) :
                (properties.latitude, properties.longitude)
        elseif properties !== nothing
            row.n = properties.n
            f, t, ty, lat, lon = properties.fuel,
            properties.tech,
            properties.type,
            properties.latitude,
            properties.longitude
        else
            f = only(
                k for (k, techs) in ParseISP.TECHNOLOGIES_BY_FUEL if
                technology_type in techs
            )
            t = f == "Coal" ? fuel_type : technology_type
            ty, lat, lon = technology_type, 0.0, 0.0
        end
        f == "Diesel" && (t = "Diesel")
        t == "Gas-powered steam turbine" && (t = "GPST")
        return (; fuel = f, tech = t, type = ty, lat, lon, thermal = is_thermal)
    end
    for col in (:fuel, :tech, :type, :lat, :lon, :thermal)
        synchronous_stations[!, col] = getproperty.(station_meta, col)
    end

    # TODO: Investigate one hydro row per DUID. Hydro stations keep one row with the
    # `PROPERTIES_BY_STATION` unit count, which splits their inflow. The 2024 PLEXOS models
    # also raise the `Max Capacity` of Tasmanian units such as Gordon and Poatina on
    # 2030-12-01, which station rows do not carry.
    synchronous_stations = _isp2024_thermal_units(
        synchronous_stations,
        _isp2024_units_by_station(sources.named_seasonal_ratings, output_names),
        unit_commitment,
        unit_technology,
        unit_capacity,
    )

    select!(emissions, Not(2))
    rename!(emissions, 2 => "Emissions")
    # Keep the hand-audited generator-name aliases aligned.
    #! format: off
    generator_by_emissions_name = Dict(
        "Yabulu Steam Turbine" => "Yabulu Steam Turbine ",
        "Port Lincoln Gt"      => "Port Lincoln GT",
        "Yarwun Cogen"         => "Yarwun 1",
    )
    #! format: on
    emissions[!, :Generator] = String[
        get(generator_by_emissions_name, key, key) for
        key in strip.(string.(emissions[!, :Generator]))
    ]
    synchronous_stations = leftjoin(synchronous_stations, emissions, on = :Generator)

    generator_stations =
        synchronous_stations[.!(synchronous_stations[!, :tech] .== "Pumped-Storage"), :]
    pumped_storage_stations =
        synchronous_stations[(synchronous_stations[!, :tech] .== "Pumped-Storage"), :]

    sort!(generator_stations, [Symbol("fuel"), :Generator]) #sort table to solve problem with unit Quarantine


    fullout = []
    partialout = []
    derate = []
    mttrfull = []
    mttrpart = []
    # `Summary Mapping` names each generator's reliability category; two of its labels
    # differ from the `Generator Reliability Settings` table.
    category_labels = Dict(
        "OCGT Small" => "Small peaking plants",
        "Steam Turbine & CCGT" => "CCGT + Steam Turbine",
    )
    reliability_categories = Dict(
        _isp2024_station_name(String(strip(string(name)))) =>
            get(category_labels, string(category), string(category)) for
        (name, category) in zip(mapping_names, sources.mapping_reliability) if
        !ismissing(name) && !ismissing(category)
    )
    for generator in eachrow(generator_stations)
        category = get(reliability_categories, generator.Generator, nothing)
        category === nothing && throw(
            ArgumentError(
                "2024 ISP Summary Mapping has no Forced outage rate category for `$(generator.Generator)`.",
            ),
        )
        is_new = category == "Hydrogen-based gas turbines"
        source = is_new ? new_reliability : existing_reliability
        row = findfirst(==(category), source[!, 1])
        row === nothing &&
            throw(ArgumentError("Missing 2024 ISP reliability category `$(category)`."))
        # New-entrant outage probabilities are percentages; existing values are fractions.
        for (destination, column) in
            ((fullout, 2), (partialout, 3), (mttrfull, 4), (mttrpart, 5), (derate, 6))
            value = source[row, column]
            push!(destination, is_new && column in (2, 3, 6) ? value / 100 : value)
        end
    end

    # Source values that the shared conventions fill, per generator.
    unknown = [Symbol[] for _ in fullout]
    for (field, values) in (
        (:fullout, fullout),
        (:partialout, partialout),
        (:derate, derate),
        (:mttrfull, mttrfull),
        (:mttrpart, mttrpart),
    )
        values .= _generator_value_or_default!.(unknown, field, values)
    end

    # TODO: Apply the 2024 ISP PLEXOS models' dated ratings for the Tasmanian hydro units
    # Gordon (GO181-1 to GO183-3), Poatina (PO161-1 to PO166-6), Reece (REECE1, REECE2) and
    # Tarraleah (TA111-1 to TA112-6). The models rate units at zero for about a year during
    # refurbishment (GO181-1 from 1 April 2025 in winter and 1 November 2025 in summer) and
    # uprate them from 1 December 2030 (GO181-1 from 126 to 156 MW, Max Capacity 144 to
    # 174 MW). They also set GO181-1's `Min Load` to 15 MW in `Summer` and 25 MW in
    # `Not Summer`, where ParseISP uses one static minimum.
    minimum_power = [
        _generator_pmin!(unknown[i], row.fuel, row.tech, row.MSG, row.cap) for
        (i, row) in enumerate(eachrow(generator_stations))
    ]
    compatibility = [
        _generator_compatibility_values(
            row.fuel,
            row.tech,
            row.cap,
            row[Symbol("SRMC (\$/MWh)")],
        ) for row in eachrow(generator_stations)
    ]

    ramps = [_generator_ramps(row.rup, row.rdw) for row in eachrow(generator_stations)]
    append!.(unknown, getproperty.(ramps, :unknown))
    min_up_time = _generator_commitment_time!.(
        unknown,
        [
            get(sources.min_up_down_time, name, missing) for
            name in generator_stations.Generator
        ],
    )
    co2 = _generator_value_or_default!.(unknown, :co2, generator_stations.Emissions)
    normalized_generators = DataFrame(
        output_order = collect(1:nrow(generator_stations)),
        asset_key = String.(generator_stations.unit),
        name = String.(generator_stations.Generator),
        # A station row merges its units, so its alias lists every DUID, as a 2026 group does.
        alias = String[
            row.thermal ? row.unit :
            isempty(get(unit_sources, row.Generator, String[])) ?
            String(row.Generator) : join(unit_sources[row.Generator], ";") for
            row in eachrow(generator_stations)
        ],
        fuel = String.(generator_stations.fuel),
        # Every 2024 ISP model Generator has exactly one Fuel.
        fuel_backup = [String[] for _ = 1:nrow(generator_stations)],
        tech = String.(generator_stations.tech),
        type = String.(generator_stations.type),
        capacity = Float64.(generator_stations.cap),
        fullout = Float64.(fullout),
        partialout = Float64.(partialout),
        derate = Float64.(derate),
        mttrfull = Float64.(mttrfull),
        mttrpart = Float64.(mttrpart),
        id_bus = Int.(generator_stations.id_bus),
        pmin = Float64.(minimum_power),
        pmax = Float64.(generator_stations.cap),
        rup = [ramp.rup for ramp in ramps],
        rdw = [ramp.rdw for ramp in ramps],
        investment = [value.investment for value in compatibility],
        active = [value.active for value in compatibility],
        cvar = Float64.(generator_stations[!, Symbol("SRMC (\$/MWh)")]),
        cfuel = Float64.(generator_stations[!, Symbol("Fuel cost (\$/GJ)")]),
        cvom = Float64.(generator_stations[!, Symbol("VOM (\$/MWh sent-out)")]),
        fom_per_kw_year = Float64.(generator_stations[!, Symbol("FOM (\$/kW/annum)")]),
        co2 = Float64.(co2),
        slope = [value.slope for value in compatibility],
        hrate = Float64.(generator_stations[!, Symbol("Heat rate (GJ/MWh HHV s.o.)")]),
        aux = Float64.(generator_stations[!, Symbol("Auxiliary load (%)")]),
        pfrmax = [value.pfrmax for value in compatibility],
        g = [value.g for value in compatibility],
        inertia = [value.inertia for value in compatibility],
        ffr = [value.ffr for value in compatibility],
        pfr = [value.pfr for value in compatibility],
        res2 = [value.res2 for value in compatibility],
        res3 = [value.res3 for value in compatibility],
        powerfactor = [value.powerfactor for value in compatibility],
        latitude = Float64.(generator_stations.lat),
        longitude = Float64.(generator_stations.lon),
        n = Int.(generator_stations.n),
        contingency = [value.contingency for value in compatibility],
        down_time = min_up_time,
        up_time = min_up_time,
        last_state = [value.last_state for value in compatibility],
        last_state_period = [value.last_state_period for value in compatibility],
        last_state_output = [value.last_state_output for value in compatibility],
        start_up_cost = [value.start_up_cost for value in compatibility],
        shut_down_cost = [value.shut_down_cost for value in compatibility],
        start_up_time = [value.start_up_time for value in compatibility],
        shut_down_time = [value.shut_down_time for value in compatibility],
    )

    # Keep the two Murray units on their DUID-style aliases.
    for (name, alias) in (("Murray 1", "MURRAY1"), ("Murray 2", "MURRAY2"))
        row = findfirst(==(name), normalized_generators.name)
        row === nothing || (normalized_generators[row, :alias] = alias)
    end

    # Relabel last: reliability and default lookups above key on the source labels.
    for row in eachrow(normalized_generators)
        for (field, value) in pairs(_generator_physical_labels(row.tech, row.type))
            row[field] = value
        end
    end

    unknown_parameters = Dict(zip(String.(generator_stations.unit), unknown))
    evidence = _isp2024_generator_unit_evidence(
        normalized_generators,
        unit_sources;
        unknown_parameters = unknown_parameters,
    )

    return (
        rows = normalized_generators,
        generator_stations = generator_stations,
        pumped_storage_stations = pumped_storage_stations,
        unit_evidence = evidence.unit_evidence,
        unit_evidence_details = evidence.details,
    )
end

"""Collect each station's distinct DUIDs before station collapse."""
_isp2024_generator_unit_sources(sync::AbstractDataFrame) = Dict(
    String(first(group.Generator)) =>
        sort!(unique(string.(collect(skipmissing(group.DUID))))) for
    group in groupby(sync, :Generator)
)

"""Return 2024 unit evidence and details; each thermal row is one `Seasonal ratings` DUID, so
`n = 1` rows are verified partitions. Curated coordinates, otherwise the station, establish
sites. `sources` lists a station row's DUIDs."""
function _isp2024_generator_unit_evidence(
    rows::DataFrame,
    sources::AbstractDict;
    stations::AbstractDict = PROPERTIES_BY_STATION,
    unknown_parameters::AbstractDict,
)
    records = NamedTuple[]
    details = Dict{String,NamedTuple}()
    for row in eachrow(rows)
        key = String(row.asset_key)
        station = String(row.name)
        duids = key == station ? get(sources, key, String[]) : [key]
        site = _generator_unit_site(
            2024,
            station,
            _generator_station_properties(station, stations),
        )
        _push_generator_unit_evidence!(
            records,
            details,
            row;
            site,
            investment = row.investment === true,
            partition = row.n == 1 ? :verified : :unit_partition_unverified,
            unit_count = row.n,
            source_ref = "isp2024:generator:$(key)|duid:$(join(duids, '+'))",
            unknown_parameters = get(unknown_parameters, key, Symbol[]),
        )
    end
    return (unit_evidence = _generator_unit_evidence_frame(records), details = details)
end

"""Return the 2024 ISP generators that are not built yet. The IASR lists them as commissioning
after 2020 or without a date, and gives existing generators a 2020 placeholder date."""
_isp2024_future_generators(generator_stations::DataFrame) = [
    String(row.unit) for row in eachrow(generator_stations) if begin
        date = row[Symbol("Commissioning date")]
        ismissing(date) || date > DateTime(2020, 1, 1, 1)
    end
]

"""Build 2024 ISP generator commissioning events from the 2024 PLEXOS `Units` dates of the
generators that are not built yet."""
function _build_isp2024_generator_commissioning_events(
    generator_stations::DataFrame,
    root::AbstractString,
)
    # NOTE: The 2024 PLEXOS `Units` dates differ from the IASR `Commissioning date`
    # for Kurri Kurri OCGT (2024-12-31 vs 2024-12-01) and Tallawarra B (2023-11-24 vs
    # 2024-02-01), and give Kogan Gas 2026-07-01 where the IASR has no date.
    generators = _isp2024_future_generators(generator_stations)
    targets = Set(generators)
    scenarios = sort!(collect(keys(ParseISP.ISP24_SCENARIO_NAME_BY_ID)))
    dates = vcat(
        (
            _isp_read_model_commissioning_dates(
                _isp_model_path(root, 2024, sc),
                targets,
                sc,
            ) for sc in scenarios
        )...,
    )
    events = _empty_identity_events()
    output_order = 0
    for gen in generators, sc in scenarios
        row = findfirst((dates.scenario_id .== sc) .& (dates.name .== gen))
        row === nothing && throw(
            ArgumentError(
                "2024 PLEXOS model for scenario $(sc) has no `Units` date for $(repr(gen)).",
            ),
        )
        output_order += 1
        push!(
            events,
            _identity_event(
                output_order,
                gen,
                sc,
                DateTime(dates.date[row]),
                Int(dates.units[row]),
                :commission,
            ),
        )
    end
    return events
end

"""Read exact 2024 PLEXOS retirement dates for the thermal units of the stations the IASR
retires within the schedule. Each unit's count drops to zero on its own PLEXOS `Units` date,
which can differ within a station: Hallett's AGLHALRE retires in 2050, the other twelve
units in 2032."""
# NOTE: The 2024 IASR `Retirement` sheet lists Hallett GT only as `AGLHAL`, twice, retiring in
# 2032 (rows 78 and 79). The 2024 PLEXOS models retire AGLHAL01 to AGLHAL12 on 2032-07-01 and
# AGLHALRE on 2050-07-01, and zero the `Rating` of the twelve, not AGLHALRE, from 2032.
function _build_isp2024_generator_retirement_events(
    root::AbstractString,
    generators::DataFrame,
    iasr::DataFrame,
    scenarios::AbstractVector{<:Integer},
)
    stop = Date(last(_isp_schedule_bounds(Val(2024))))
    retiring = Set(
        String(row.Generator) for row in eachrow(iasr) if year(row.RETIRE) <= year(stop)
    )
    units = [
        String(row.asset_key) for row in eachrow(generators) if
        !_is_hydro_generator(row.fuel) && String(row.name) in retiring
    ]
    dates = vcat(
        (
            _isp_read_model_retirement_dates(
                _isp_model_path(root, 2024, scenario),
                Set(units),
                scenario,
            ) for scenario in scenarios
        )...,
    )
    return _unit_retirement_events(eachrow(filter(:date => <(stop), dates)))
end
