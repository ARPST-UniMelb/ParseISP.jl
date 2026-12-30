using DataFrames

_col(value, n) = value isa AbstractVector ? value : fill(value, n)
_scenario1(table) = isnothing(table) ? nothing : Dict(1 => table)

# Rows are `(financial_year_start, generator, installed_capacity_mw, max_units_built_mw)`.
core_model_fixture(scenario, rows...) = Dict(
    scenario => DataFrames.DataFrame(
        scenario = fill(scenario, length(rows)),
        financial_year_start = [row[1] for row in rows],
        generator = [row[2] for row in rows],
        installed_capacity_mw = [Float64(row[3]) for row in rows],
        max_units_built_mw = [Float64(row[4]) for row in rows],
        source_file = fill("fixture-model.xml", length(rows)),
    ),
)

# Utility-VRE IASR rows; scalar keywords apply to every row.
function vre_inventory_fixture(
    ids;
    station = ids,
    technology,
    subregion,
    capacity,
    status = "Existing",
    rez = "Not Applicable",
    rez_location = nothing,
    fuel = nothing,
    installed = nothing,
    source_row = 21,
)
    n = length(ids)
    frame = DataFrames.DataFrame(
        Symbol("IASR ID") => ids,
        Symbol("Power Station") => _col(station, n),
        Symbol("Technology Type") => _col(technology, n),
        Symbol("Sub-region") => _col(subregion, n),
        Symbol("Status") => _col(status, n),
        Symbol("Maximum capacity (MW)") => _col(capacity, n),
        Symbol("REZ ID") => _col(rez, n),
    )
    isnothing(rez_location) || (frame[!, Symbol("REZ Location")] = _col(rez_location, n))
    isnothing(fuel) || (frame[!, Symbol("Fuel Type")] = _col(fuel, n))
    isnothing(installed) ||
        (frame[!, Symbol("Installed capacity (MW)")] = _col(installed, n))
    frame.source_row = collect(source_row:(source_row+n-1))
    return frame
end

rez_identity_fixture(ids, subregions, names) = DataFrames.DataFrame(
    :ID => ids,
    Symbol("ISP sub-region") => subregions,
    :Name => names,
    :source_row => collect(9:(8+length(ids))),
)

normalise_vre(
    aggregate_ids,
    core_capacity,
    core_rez_capacity,
    rez_identity;
    inventory = vre_inventory_fixture(
        String[];
        technology = "",
        subregion = "",
        capacity = 0.0,
    ),
    solar = empty_trace_fixture(; technology = true),
    wind = empty_trace_fixture(),
    trace_by_generator = Dict{String,String}(),
    kwargs...,
) = ParseISP.normalize_isp2026_utility_vre_inputs(
    inventory,
    core_capacity,
    core_rez_capacity,
    rez_identity,
    solar,
    wind,
    aggregate_ids;
    offshore_limits = Dict(),
    trace_by_generator,
    kwargs...,
)

isdefined(@__MODULE__, :utility_vre_pmax) ||
    include(joinpath(@__DIR__, "support", "utility_vre_fixtures.jl"))

# Named thermal catalogue rows; scalar keywords apply to every row.
function thermal_catalogue_fixture(
    keys;
    technology,
    subregion,
    installed_capacity_mw,
    status = "Existing",
    fuel = "Gas",
    source_section = :named_asset,
    investment = false,
    commissioning_date = DateTime(2020, 7, 1),
    extra...,
)
    n = length(keys)
    frame = DataFrames.DataFrame(
        :asset_key => keys,
        :source_section => _col(source_section, n),
        :status => _col(status, n),
        :investment => _col(investment, n),
        :technology => _col(technology, n),
        :fuel => _col(fuel, n),
        :subregion => _col(subregion, n),
        :installed_capacity_mw => _col(installed_capacity_mw, n),
        :static_capacity_mw => _col(installed_capacity_mw, n),
        :seasonal_envelope_mw => _col(installed_capacity_mw, n),
        :core_accounting_capacity_mw => Vector{Any}(missing, n),
        :commissioning_date => _col(commissioning_date, n),
        :source_row => collect(100:(99+n)),
        :capacity_source_row => collect(200:(199+n)),
    )
    for (name, value) in extra
        frame[!, name] = _col(value, n)
    end
    return frame
end

thermal_residual(
    catalogue,
    core;
    retirements = nothing,
    built = nothing,
    retired = nothing,
) = ParseISP.build_isp2026_thermal_odp_residual_table(
    catalogue,
    Dict(1 => core),
    retirements;
    dispatchable_built = _scenario1(built),
    dispatchable_retired = _scenario1(retired),
)

function core_outlook_fixture(
    subregion_column,
    region,
    subregion,
    technology,
    years;
    source_row = nothing,
)
    frame = DataFrames.DataFrame(
        :scenario_id => [1],
        :scenario => ["Step Change"],
        :CDP => ["CDP4 (ODP)"],
        :Region => [region],
        subregion_column => [subregion],
        :Technology => [technology],
        (Symbol(fy) => [value] for (fy, value) in years)...,
    )
    isnothing(source_row) || (frame.source_row = [source_row])
    return frame
end

function empty_trace_fixture(; technology::Bool = false)
    traces = DataFrames.DataFrame(
        :source_file => String[],
        :source_row => Int[],
        :asset => String[],
        :reference_year => Int[],
    )
    technology && (traces.technology = String[])
    return traces
end

function vre_aggregate_ids_fixture(subregion, generator)
    ts = ParseISP.ParseISPtimeStatic()
    ts.bus = DataFrames.DataFrame(name = [subregion])
    ts.gen = DataFrames.DataFrame(name = [generator], id_gen = [7], active = [true])
    return ParseISP._isp2026_utility_vre_aggregate_ids(ts)
end

# Core ODP outlook rows with one `"FY" => values` pair per financial-year column.
odp_table(key_column, keys, technologies, values::AbstractVector) =
    odp_table(key_column, keys, technologies, "2025-26" => values)
odp_table(key_column, keys, technologies, years::Pair...) = DataFrames.DataFrame(
    :CDP => fill("CDP4 (ODP)", length(keys)),
    key_column => keys,
    :Technology => technologies,
    (Symbol(fy) => values for (fy, values) in years)...,
    :source_row => collect(11:(10+length(keys))),
)

# One trace day per asset, with one fraction for every half-hour; scalar keywords apply to
# every row.
function trace_fixture(
    assets,
    fractions;
    technology = nothing,
    reference_year,
    source_files,
    days = 1,
    years = reference_year,
    months = 1,
    source_rows = 2:(length(assets)+1),
)
    n = length(assets)
    traces = DataFrames.DataFrame(
        :source_file => _col(source_files, n),
        :source_row => collect(source_rows),
        :asset => assets,
        :reference_year => fill(reference_year, n),
    )
    technology === nothing || (traces.technology = _col(technology, n))
    traces.Year = _col(years, n)
    traces.Month = _col(months, n)
    traces.Day = _col(days, n)
    traces.source_unit = fill("fraction", n)
    for hour = 1:48
        traces[!, Symbol(lpad(string(hour), 2, '0'))] = fractions
    end
    return traces
end

fy_date(financial_year) = DateTime(parse(Int, first(financial_year, 4)), 7, 1)

# New Entrant thermal candidates; scalar keywords apply to every row.
thermal_candidate_fixture(keys; technology, unit_size_mw, subregion = "AAA", fuel = "Gas") =
    DataFrames.DataFrame(
        :asset_key => keys,
        :source_section => :new_entrant_asset,
        :investment => true,
        :fuel => fuel,
        :subregion => subregion,
        :technology => technology,
        :unit_size_mw => unit_size_mw,
        :source_row => 100 .+ eachindex(keys),
        :new_capacity_source_row => 200 .+ eachindex(keys),
    )

# Step Change residual rows for one Core technology bucket.
thermal_residual_fixture(
    core_technology,
    financial_years,
    residual_mw;
    candidate_technology = missing,
    region = "AAA",
    subregion = region,
    core_source_row = 301,
) = DataFrames.DataFrame(
    :scenario_id => 1,
    :scenario => "Step Change",
    :CDP => "CDP4 (ODP)",
    :region => region,
    :subregion => subregion,
    :core_technology => core_technology,
    :candidate_technology =>
        Union{Missing,String}[_col(candidate_technology, length(financial_years))...],
    :financial_year => financial_years,
    :availability_date => fy_date.(financial_years),
    :residual_mw => residual_mw,
    :core_source_row => core_source_row,
    :named_fixed_source_rows => "named:100",
)

# Cumulative integer units per candidate bucket and financial year.
thermal_integerisation_fixture(subregion, technology, asset_keys, financial_years, units) =
    DataFrames.DataFrame(
        :scenario_id => 1,
        :subregion => subregion,
        :candidate_technology => technology,
        :candidate_asset_keys => asset_keys,
        :financial_year => financial_years,
        :availability_date => DateTime[fy_date(fy) for fy in financial_years],
        :cumulative_integer_units => units,
        :core_source_row => 300,
    )

seasonal_rating_table(ids, years, states, values) = DataFrames.DataFrame(
    "IASR ID" => ids,
    "rating_year" => years,
    "state" => states,
    "rating_mw" => values,
    "source_row" => 45,
)

timeslices(dates, regions, states) =
    DataFrames.DataFrame(date = dates, nem_region = regions, state = states)

# Seasonal pmax events for named generators given as `(alias, region, capacity)` tuples.
seasonal_pmax_events(generators, ratings, slices, dstart, dend; scenarios = [1]) =
    ParseISP.build_isp2026_generator_seasonal_pmax_events(
        DataFrames.DataFrame(
            output_order = eachindex(generators),
            alias = first.(generators),
            capacity = last.(generators),
        ),
        DataFrames.DataFrame(
            "IASR ID" => first.(generators),
            "Region" => getindex.(generators, 2),
        ),
        ratings,
        slices,
        scenarios,
        dstart,
        dend,
    )

@testset "2026 ISP ODP selection" begin
    mixed = odp_table(:Subregion, ["AAA", "AAA"], ["Wind", "Wind"], [10.0, 20.0])
    mixed.CDP[2] = "CDP14"
    selected = ParseISP.select_isp2026_odp(mixed)
    @test nrow(selected) == 1
    @test selected[1, Symbol("2025-26")] == 10.0
    # An outlook without `CDP4 (ODP)` rows must fail rather than select an empty table.
    @test_throws ArgumentError ParseISP.select_isp2026_odp(mixed[2:2, :])
end

@testset "2026 ISP VRE ODP Generator population" begin
    inventory = vre_inventory_fixture(
        ["G1", "G2", "S1", "S2", "S3", "W1"];
        station = ["A", "B", "SolarA", "SolarB", "SolarC", "WindA"],
        fuel = ["Coal", "Gas", "Solar", "Solar", "Solar", "Wind"],
        technology = ["Steam", "GPG", fill("Large scale Solar PV", 3)..., "Wind"],
        subregion = [missing, missing, "AAA", "AAA", "BBB", "AAA"],
        status = [missing, missing, "Existing", "Existing", "Anticipated", "Existing"],
        installed = [100, 200, 100, 50, 999, 30],
        capacity = [110, 220, 100, 50, 999, 30],
    )
    core_capacity = Dict(
        1 => odp_table(
            :Subregion,
            ["AAA", "AAA", "BBB", "CCC"],
            ["Utility-scale solar", "Wind", "Utility-scale solar", "Wind"],
            "2025-26" => [150.0, 30.0, 0.0, 0.0],
            "2030-31" => [200.0, 40.0, 50.0, 0.0],
        ),
    )

    named = thermal_catalogue_fixture(
        ["G1", "G2"];
        name = ["A", "B"],
        technology = ["Steam", "GPG"],
        fuel = ["Coal", "Gas"],
        subregion = "AAA",
        installed_capacity_mw = [100.0, 200.0],
        seasonal_envelope_mw = [110.0, 220.0],
        asset_role = :exogenous,
    )
    # Only the new-entrant auxiliary table's technology column and value column are read.
    new_entrant_auxiliary = ParseISP._isp2026_lookup_table(
        Any[
            "Generator" "Auxiliary load (% of generation)"
            "Large scale Solar PV" 2.9
            "Wind" 3.0
        ],
    )
    result = ParseISP.normalize_isp2026_generator_rows(
        inventory,
        core_capacity;
        identity_catalogue = named,
        new_entrant_auxiliary,
    )
    gen = ParseISP.generator_output_dataframe(result.rows)

    # Non-VRE rows pass through unchanged; VRE existing rows (S1/S2/S3/W1) are excluded.
    @test sort(gen.alias[gen.id_gen .<= 2]) == ["G1", "G2"]
    @test isempty(intersect(gen.alias, ["S1", "S2", "S3", "W1"]))

    # One aggregate row per (subregion, ODP technology) present in the outlook table,
    # created unconditionally — including BBB/solar (zero existing, nonzero future: the
    # SNW-like case) and CCC/wind (zero existing, zero future throughout: the GG/MEL-like
    # case).
    aggregates = gen[gen.id_gen .> 2, :]
    sorted = sort(aggregates, :name)
    @test sorted.name == ["LSPV_AAA", "LSPV_BBB", "WIND_AAA", "WIND_CCC"]
    @test sorted.capacity == [150.0, 0.0, 30.0, 0.0]
    # Aggregates take their technology's new-entrant auxiliary load.
    @test sorted.aux == [2.9, 2.9, 3.0, 3.0]


    # Canonical named rows, a thermal candidate and VRE aggregates share the publication schema.
    candidate = thermal_candidate_fixture(
        ["Candidate"];
        technology = "OCGT (small GT)",
        unit_size_mw = 50.0,
    )
    candidate.name = ["Candidate"]
    candidate.asset_role = [:optimisable]
    for field in (
        :new_entrant_srmc,
        :fullout,
        :partialout,
        :derate,
        :mttrfull,
        :mttrpart,
        :new_entrant_pmin,
        :new_entrant_rup,
        :new_entrant_rdw,
        :new_entrant_fuel_cost,
        :new_entrant_vom,
        :new_entrant_fom,
        :new_entrant_emissions_kg_per_mwh,
        :new_entrant_heat_rate,
        :new_entrant_auxiliary_load,
    )
        candidate[!, field] = [0.0]
    end
    catalogue = vcat(named, candidate; cols = :union)
    buses = DataFrames.DataFrame(
        name = ["AAA", "BBB", "CCC"],
        latitude = [-30.0, -31.0, -32.0],
        longitude = [140.0, 141.0, 142.0],
    )
    published = ParseISP.generator_output_dataframe(
        ParseISP.normalize_isp2026_generator_rows(
            inventory,
            core_capacity;
            identity_catalogue = catalogue,
            bus_rows = buses,
            bus_ids = Dict("AAA" => 1, "BBB" => 2, "CCC" => 3),
        ).rows,
    )
    @test published.alias ==
          ["G1", "G2", "Candidate", "LSPV_AAA", "WIND_AAA", "LSPV_BBB", "WIND_CCC"]
    @test published.capacity == [100.0, 200.0, 50.0, 150.0, 30.0, 0.0, 0.0]
    @test published.n == [1, 1, 0, 1, 1, 1, 1]
    @test published.investment == [false, false, true, false, false, false, false]
    @test published.id_bus == [1, 1, 1, 1, 1, 2, 3]

    # Negative: a VRE row whose (subregion, technology) bucket has no `CDP4 (ODP)`
    # representation in any scenario must fail loudly, not be silently dropped — the
    # real released `Glanmire Solar Farm` / `CSNW` case.
    glanmire = vre_inventory_fixture(
        ["S4"];
        station = "Glanmire Solar Farm",
        fuel = "Solar",
        technology = "Large scale Solar PV",
        subregion = "ZZZ",
        status = "Anticipated",
        installed = 60,
        capacity = 60,
        source_row = 607,
    )
    @test_throws ArgumentError ParseISP.normalize_isp2026_generator_rows(
        vcat(inventory, glanmire),
        core_capacity;
        identity_catalogue = named,
    )
end

@testset "2026 ISP utility-VRE wind trace contract" begin
    wind_traces = trace_fixture(
        ["W1", "R1_WFL"],
        [0.25, 0.75];
        reference_year = 2011,
        source_files = fill("wind-traces.csv", 2),
        days = [1, 2],
    )
    normalise_wind(wind) = normalise_vre(
        vre_aggregate_ids_fixture("AAA", "WIND_AAA"),
        Dict(1 => odp_table(:Subregion, ["AAA"], ["Offshore wind"], [50.0])),
        # The Core REZ sheet labels offshore rows `Offshore Wind` beside a `Wind` row.
        Dict(
            1 => ParseISP._isp2026_select_utility_vre_odp(
                odp_table(:REZ, ["R1", "R1"], ["Wind", "Offshore Wind"], [0.0, 50.0]),
            ),
        ),
        rez_identity_fixture(
            ["R1", "R2"],
            ["AAA", "BBB"],
            ["Wind REZ", "Legacy wind label"],
        );
        inventory = vre_inventory_fixture(
            ["W1"];
            station = "Wind Farm",
            technology = "Wind",
            subregion = "AAA",
            capacity = 30.0,
            rez = "R1",
            rez_location = "Legacy wind label",
        ),
        wind,
        reference_year = 2011,
        core_model_capacity = core_model_fixture(1, (2025, "W1", 30.0, 0.0)),
        offshore_limits = Dict((1, "R1") => (fixed = 0.0, floating = 100.0)),
        trace_by_generator = Dict("W1" => "W1"),
    )
    normalized = normalise_wind(wind_traces)

    # Offshore wind contributes to the one shared WIND_<subregion> identity.
    @test normalized.aggregate_ids.asset_key == ["WIND_AAA"]
    @test normalized.subregion_targets.capacity_mw == [50.0]
    # The floating-only offshore REZ takes its whole target on the WFL profile.
    @test normalized.rez_targets.rez == ["R1_WFX", "R1_WFL"]
    @test normalized.rez_targets.capacity_mw == [0.0, 50.0]

    # Existing-unit and REZ trace keys remain joinable to the normalized wind tables.
    @test normalized.existing_assets.trace_key == ["W1"]
    @test Set(normalized.profiles.trace_key) == Set(["W1", "R1_WFL"])
    # The source REZ ID wins over a REZ Location label that names another REZ.
    @test normalized.existing_assets.rez == ["R1"]
    @test normalized.provenance.rez_location_mismatches.mapped_rez_id == ["R2"]

    # A trace in MW must fail rather than be read as an availability fraction.
    wind_traces[1, :source_unit] = "MW"
    @test_throws ArgumentError normalise_wind(wind_traces)
end

@testset "Utility-VRE target below existing capacity scales existing down" begin
    date = Date(2040, 1, 1)
    result = utility_vre_pmax(
        day_problems(1, [date]),
        vre_aggregates((1, "NSA", :wind, "WIND_NSA", 12, missing)),
        vre_existing(("W1", "NSA", missing, :wind, 413.4, "W1", missing)),
        vre_targets((1, 2039, "NSA", :wind, 407.5, missing)),
        vre_rez_targets((1, 2039, "NSA", "R1", :wind, 0.0, missing, true)),
        vre_profiles(
            ("W1", :wind, date, fill(0.5, 48), "synthetic.csv"),
            ("R1", :wind, date, fill(1.0, 48), "synthetic.csv"),
        ),
    )
    # The 5.9 MW the existing fleet has above the target is removed, not added through
    # the fallback profile.
    @test result.value ≈ fill(407.5 * 0.5, 24)
end

@testset "Utility-VRE capacity schedule follows the installed-capacity total" begin
    problems = DataFrame(
        scenario = [1, 1, 1, 2],
        dstart = DateTime.([2040, 2040, 2041, 2040], [1, 7, 1, 1], 1),
        dend = DateTime.([2040, 2040, 2041, 2040], [6, 12, 6, 6], [30, 31, 30, 30], 23),
    )
    aggregates = vre_aggregates(
        (2, "NSA", :wind, "WIND_NSA", 12, missing),
        (1, "NSA", :solar, "LSPV_NSA", 11, missing),
    )
    existing = vre_existing(
        ("Old Solar", "NSA", missing, :solar, 30.0, "Old Solar", missing),
        ("New Solar", "NSA", missing, :solar, 50.0, "New Solar", missing),
    )
    targets = vre_targets(
        (
            (scenario, fy, "NSA", :wind, capacity, missing) for
            (scenario, fy, capacity) in
            ((1, 2039, 407.5), (1, 2040, 450.0), (2, 2039, 500.0))
        )...,
    )

    result = ParseISP.schema_to_dataframe(ParseISP.MOD_GEN_CAPACITY)
    ParseISP.populate_utility_vre_capacity_schedule!(
        result,
        problems,
        aggregates,
        existing,
        targets;
        existing_retirements = Dict((1, "Old Solar") => DateTime(2040, 7, 1)),
    )

    # Solar has no target, so it carries the existing capacity still in service; wind
    # carries its target. Each scenario steps at its first window of each FY, and an
    # unchanged value, including the later window of the same FY, adds no row.
    @test result.id_gen == [11, 11, 11, 12, 12, 12]
    @test result.scenario == [1, 1, 2, 1, 1, 2]
    @test result.date == DateTime.(2040, [1, 7, 1, 1, 7, 1], 1)
    @test result.value == [80.0, 50.0, 80.0, 407.5, 450.0, 500.0]
end

@testset "Rooftop-PV capacity follows the Core outlook" begin
    capacity = DataFrame(
        scenario_id = [1, 3, 3],
        scenario = ["Slower", "Faster", "Faster"],
        CDP = "CDP",
        Region = "SA",
        Subregion = ["NSA", "NSA", "CSA"],
        Technology = "Rooftop PV",
        var"2039-40" = [100.0, 120.0, 900.0],
        var"2040-41" = [110.0, 130.0, 950.0],
    )
    push!(capacity, (3, "Faster", "CDP", "SA", "NSA", "Wind", 5.0, 6.0))
    targets = ParseISP.rooftop_pv_capacity_targets(capacity, "Rooftop PV")
    @test nrow(targets) == 6
    @test ParseISP.rooftop_pv_static_capacity(targets, 3, 2039) ==
          Dict("NSA" => 120.0, "CSA" => 900.0)

    rows = ParseISP.build_rooftop_generator_rows(
        [(name = "NSA", id_bus = 1, latitude = missing, longitude = missing)],
        Dict("NSA" => 120.0),
    )
    @test only(rows.capacity) == 120.0
    @test only(rows.pmax) == 120.0

    problems = DataFrame(
        scenario = [1, 1],
        dstart = DateTime.(2040, [1, 7], 1),
        dend = DateTime.(2040, [6, 12], [30, 31], 23),
    )
    result = ParseISP.schema_to_dataframe(ParseISP.MOD_GEN_CAPACITY)
    ParseISP.populate_rooftop_pv_capacity_schedule!(
        result,
        problems,
        DataFrame(subregion = ["NSA"], id_gen = [7]),
        targets,
    )
    @test result.date == DateTime.(2040, [1, 7], 1)
    @test result.value == [100.0, 110.0]
end

@testset "Generator capacity schedule seeds only unscheduled rows" begin
    generators = DataFrame(id_gen = [1, 2, 3], n = [1, 1, 0], capacity = [10.0, 20.0, 30.0])
    problems = DataFrame(
        scenario = [1, 1, 2],
        dstart = DateTime.(2040, [7, 1, 1], 1),
        dend = DateTime.(2040, [12, 6, 6], [31, 30, 30], 23),
    )
    target = ParseISP.schema_to_dataframe(ParseISP.MOD_GEN_CAPACITY)
    push!(target, (1, 2, 1, DateTime(2040, 3, 1), 15.0))

    ParseISP._seed_generator_capacity_schedule!(target, generators, problems)

    seeded = target[2:end, :]
    @test [(row.id_gen, row.scenario) for row in eachrow(seeded)] == [(1, 1), (1, 2), (2, 2), (3, 1), (3, 2)]
    @test all(seeded.date .== DateTime(2040, 1, 1))
    @test seeded.value == [10.0, 10.0, 20.0, 0.0, 0.0]
end

@testset "Utility-VRE retired existing assets leave the target to REZ capacity" begin
    dates = [Date(2030, 7, 1), Date(2031, 7, 1)]
    result = utility_vre_pmax(
        day_problems(2, dates),
        vre_aggregates((1, "SEV", :solar, "LSPV_SEV", 7, missing)),
        vre_existing(("E1", "SEV", missing, :solar, 40.0, "E1", 3)),
        vre_targets(
            (
                (2, year(date), "SEV", :solar, capacity, missing) for
                (date, capacity) in zip(dates, [100.0, 60.0])
            )...,
        ),
        vre_rez_targets(
            (
                (2, year(date), "SEV", "V8", :solar, 60.0, missing, false) for
                date in dates
            )...,
        ),
        vre_profiles(
            (
                (key, :solar, date, fractions, "$(lowercase(key)).csv") for
                date in dates for (key, fractions) in
                (("V8", repeat([0.25, 0.25, 0.75, 0.75], 12)), ("E1", fill(0.5, 48)))
            )...,
        );
        existing_retirements = Dict((2, "E1") => DateTime(2031, 7, 1)),
    )
    # From FY2031-32 the Core target no longer includes E1, so V8 carries it alone.
    expected = vcat(
        40.0 * 0.5 .+ 60.0 .* repeat([0.25, 0.75], 12),
        60.0 .* repeat([0.25, 0.75], 12),
    )
    @test result.value ≈ expected
end

@testset "2026 ISP named VRE stations read their PLEXOS Rating trace" begin
    date = Date(2025, 7, 1)
    normalized = normalise_vre(
        vre_aggregate_ids_fixture("AAA", "WIND_AAA"),
        Dict(1 => odp_table(:Subregion, ["AAA"], ["Wind"], [100.0])),
        Dict(1 => odp_table(:REZ, ["R1"], ["Wind"], [100.0])),
        rez_identity_fixture(["R1"], ["AAA"], ["R1 REZ"]);
        inventory = vre_inventory_fixture(
            ["W1", "F1"];
            technology = "Wind",
            subregion = "AAA",
            capacity = [30.0, 40.0],
            status = ["Existing", "Anticipated"],
            rez = "R1",
        ),
        wind = trace_fixture(
            ["Site_A", "R1_WH"],
            [0.25, 0.5];
            reference_year = 2011,
            source_files = ["a.csv", "r1.csv"],
            years = 2025,
            months = 7,
        ),
        reference_year = 2011,
        core_model_capacity = core_model_fixture(
            1,
            (2025, "W1", 30.0, 0.0),
            (2025, "F1", 40.0, 0.0),
        ),
        # The anticipated farm's `Rating` names the existing farm's file.
        trace_by_generator = Dict("W1" => "Site_A", "F1" => "Site_A"),
    )
    @test normalized.existing_assets.trace_key == ["Site_A", "Site_A"]
    @test normalized.existing_assets.capacity_mw == [30.0, 0.0]
    @test Set(normalized.profiles.trace_key) == Set(["Site_A", "R1"])

    result = ParseISP.schema_to_dataframe(ParseISP.MOD_GEN_PMAX)
    ParseISP.populate_utility_vre_pmax_schedule!(
        result,
        day_problems(1, [date]),
        normalized.aggregate_ids,
        normalized.existing_assets,
        normalized.subregion_targets,
        normalized.rez_targets,
        normalized.profiles;
        tstep = 60,
        existing_capacity_by_fy = normalized.existing_capacity_by_fy,
    )
    # Both farms' 70 MW leave R1's 100 MW, so the R1 trace carries the other 30 MW.
    @test result.value ≈ fill(70.0 * 0.25 + 30.0 * 0.5, 24)
end

@testset "2026 ISP Distribution REZ filename mapping" begin
    normalized = normalise_vre(
        vre_aggregate_ids_fixture("CNSW", "WIND_CNSW"),
        Dict(1 => odp_table(:Subregion, ["CNSW"], ["Wind"], [194.0])),
        Dict(1 => odp_table(:REZ, ["DN3"], ["Wind"], [194.0])),
        rez_identity_fixture(["DN3"], ["CNSW"], ["Marulan"]);
        wind = trace_fixture(
            ["Distribution_REZ_Marulan_WH", "Distribution_REZ_Marulan_WM"],
            [0.5, 0.75];
            reference_year = 2017,
            source_files = ["marulan-wh.csv", "marulan-wm.csv"],
            days = [1, 1],
        ),
        reference_year = 2017,
        core_model_capacity = core_model_fixture(1),
    )

    @test normalized.rez_targets.rez == ["DN3"]
    @test normalized.profiles.trace_key == ["DN3"]
    @test normalized.profiles.source_file == ["marulan-wh.csv"]
end

@testset "2026 ISP MEL solar uses its Distributed Resources profile" begin
    years = ("2034-35", "2035-36", "2038-39")
    core_capacity = Dict(
        3 => odp_table(
            :Subregion,
            ["MEL"],
            ["Utility-scale solar"],
            (years .=> ([0.0026937334312584528], [0.0044242821402872739], [0.006]))...,
        ),
    )
    core_rez_capacity = Dict(
        3 => odp_table(:REZ, String[], String[], (year => Float64[] for year in years)...),
    )
    # Real IASR geography: V1-V7 host in WNV/SEV, never MEL.
    rez_ids = ["V$(index)" for index = 1:7]
    rez_identity = rez_identity_fixture(
        rez_ids,
        [fill("WNV", 4); fill("SEV", 3)],
        ["Victorian REZ $(index)" for index = 1:7],
    )

    # Each Victorian REZ trace has its own fraction; the MEL trace is 1.0. Every asset has a
    # January and a July day.
    assets = [["REZ_$(rez)_Victorian_REZ" for rez in rez_ids]; "Distributed_Resources_MEL"]
    files = [
        ["REZ_$(rez)_SAT_RefYear2017.csv" for rez in rez_ids];
        "Distributed_Resources_MEL_SAT_RefYear2017.csv"
    ]
    solar_traces = trace_fixture(
        repeat(assets, inner = 2),
        repeat([(1:7) ./ 10; 1.0], inner = 2);
        technology = "SAT",
        reference_year = 2017,
        source_files = repeat(files, inner = 2),
        years = 2035,
        months = repeat([1, 7], 8),
        source_rows = repeat([2, 183], 8),
    )

    normalise_mel(solar; kwargs...) = normalise_vre(
        vre_aggregate_ids_fixture("MEL", "LSPV_MEL"),
        core_capacity,
        core_rez_capacity,
        rez_identity;
        solar,
        reference_year = 2017,
        target_years = [2035],
        financial_year_starts = [2034, 2035],
        core_model_capacity = core_model_fixture(
            3,
            (
                (fy, "MEL SAT - Distributed Resources Area1", 0.0, 349.0) for
                fy in (2034, 2035, 2038)
            )...,
        ),
        kwargs...,
    )
    normalized = normalise_mel(solar_traces)

    # A trace manifest that lists one asset twice must fail rather than keep either file.
    manifest = solar_traces[1:2:end, :]
    @test isnothing(normalise_mel(manifest; preflight_only = true))
    @test_throws ArgumentError normalise_mel(
        vcat(manifest, manifest[1:1, :]);
        preflight_only = true,
    )

    # Only MEL has outlook keys in this fixture, so the distributed binding is
    # the entire rez_targets table; V1-V7 host in WNV/SEV, never MEL.
    @test Set(normalized.rez_targets.rez) == Set(["Distributed_Resources_MEL"])
    @test Set(normalized.rez_targets.financial_year_start) == Set([2034, 2035, 2038])
    # With no REZ allocation and no fixed non-REZ inventory in the fixture,
    # the derived Distributed Resources capacity equals the full subregion
    # outlook value.
    @test normalized.rez_targets.capacity_mw ≈
          [0.0026937334312584528, 0.0044242821402872739, 0.0]
    @test Set(normalized.provenance.distributed_solar_census.financial_year_start) ==
          Set([2034, 2035])

    schedule = utility_vre_pmax(
        day_problems(3, Date.(2035, [1, 7], 1)),
        normalized.aggregate_ids,
        normalized.existing_assets,
        normalized.subregion_targets,
        normalized.rez_targets,
        normalized.profiles,
    )

    # The Distributed Resources trace carries fraction 1.0, so the schedule
    # equals the capacity target itself — no Victorian REZ averaging.
    @test all(schedule.value[1:24] .≈ 0.0026937334312584528)
    @test all(schedule.value[25:48] .≈ 0.0044242821402872739)
end

@testset "2026 ISP GG Distributed Resources solar takes the leftover above Aldoga" begin
    normalise_aldoga(outlook_mw; kwargs...) = normalise_vre(
        vre_aggregate_ids_fixture("GG", "LSPV_GG"),
        Dict(1 => odp_table(:Subregion, ["GG"], ["Utility-scale solar"], [outlook_mw])),
        Dict(1 => odp_table(:REZ, String[], String[], Float64[])),
        rez_identity_fixture(["R1"], ["AAA"], ["Unused REZ"]);
        inventory = vre_inventory_fixture(
            ["Aldoga Solar Farm"];
            technology = "Large scale Solar PV",
            subregion = "GG",
            capacity = 387.8,
        ),
        solar = trace_fixture(
            ["Moura", "Distributed_Resources_GG"],
            [0.25, 0.5];
            technology = ["SAT", "SAT"],
            reference_year = 2017,
            days = [1, 1],
            source_files = [
                "Moura_SAT_RefYear2017.csv",
                "Distributed_Resources_GG_SAT_RefYear2017.csv",
            ],
        ),
        reference_year = 2017,
        core_model_capacity = core_model_fixture(
            1,
            (2025, "Aldoga Solar Farm", 387.0, 0.0),
            (2025, "GG SAT - Distributed Resources Area1", 0.0, 243.0),
        ),
        trace_by_generator = Dict("Aldoga Solar Farm" => "Moura_SAT"),
        kwargs...,
    )
    normalized = normalise_aldoga(387.0)

    @test normalized.existing_assets.trace_key == ["Moura_SAT"]
    @test normalized.rez_targets.rez == ["Distributed_Resources_GG"]
    @test normalized.rez_targets.capacity_mw == [0.0]

    # A leftover of any size above Aldoga's PLEXOS capacity is Distributed Resources MW;
    # a shortfall leaves it at 0 MW for the utility-VRE gate to clip.
    @test normalise_aldoga(387.003).rez_targets.capacity_mw ≈ [0.003]
    @test normalise_aldoga(386.9).rez_targets.capacity_mw == [0.0]
end

@testset "2026 ISP Guthries Gap source subregion typo" begin
    station = "Guthries Gap Solar Power Station"
    ids = vre_aggregate_ids_fixture("CQ", "LSPV_CQ")
    # The source total omits the 30 MW Guthries unit from CQ, while Q6 includes it.
    capacity = Dict(1 => odp_table(:Subregion, ["CQ"], ["Utility-scale solar"], [20.0]))
    rez_capacity = Dict(1 => odp_table(:REZ, ["Q6"], ["Solar"], [50.0]))
    identity = rez_identity_fixture(["Q6"], ["CQ"], ["Fitzroy"])
    inventory = vre_inventory_fixture(
        [station];
        technology = "Large scale Solar PV",
        subregion = "SQ",
        capacity = 30.0,
        rez = "Q6",
        rez_location = "Fitzroy",
    )
    model = core_model_fixture(
        1,
        (2025, station, 30.0, 0.0),
        (2025, "CQ SAT - Distributed Resources Area1", 0.0, 2699.0),
    )
    solar = trace_fixture(
        [station, "Q6_SAT_Fitzroy"],
        [0.25, 0.75];
        technology = ["SAT", "SAT"],
        reference_year = 2011,
        source_files = fill("solar-traces.csv", 2),
        days = [1, 2],
    )
    normalized = normalise_vre(
        ids,
        capacity,
        rez_capacity,
        identity;
        inventory,
        solar,
        reference_year = 2011,
        core_model_capacity = model,
        trace_by_generator = Dict(station => "$(station)_SAT"),
    )
    @test normalized.existing_assets.subregion == ["CQ"]
    @test normalized.existing_assets.rez == ["Q6"]
    @test only(normalized.subregion_targets.capacity_mw) == 50.0
    census = normalized.provenance.distributed_solar_census
    @test only(census.total_capacity_mw) == 50.0
    @test only(census.derived_capacity_mw) == 0.0

    # A wider preflight scope must not change the final unrequested FY rows.
    capacity[1][!, Symbol("2026-27")] = [20.0]
    rez_capacity[1][!, Symbol("2026-27")] = [50.0]
    model[1] = vcat(
        model[1],
        core_model_fixture(
            1,
            (2026, station, 30.0, 0.0),
            (2026, "CQ SAT - Distributed Resources Area1", 0.0, 2699.0),
        )[1],
    )
    core = ParseISP._isp2026_vre_core_inputs(capacity, rez_capacity, ids, model)
    result = nothing
    for ref in (2011, 2012, 5000)
        solar.reference_year .= ref
        result = ParseISP._normalize_isp2026_utility_vre_inputs(
            inventory,
            core,
            identity,
            solar,
            empty_trace_fixture();
            reference_year = ref,
            preflight_only = ref != 5000,
            financial_year_starts = ref == 5000 ? [2025] : [2025, 2026],
            offshore_limits = Dict(),
            trace_by_generator = Dict(station => "$(station)_SAT"),
        )
    end
    @test result.subregion_targets.capacity_mw == [50.0, 20.0]

end

@testset "2026 ISP split REZ compatibility" begin
    ts = ParseISP.ParseISPtimeStatic()
    ts.bus = DataFrames.DataFrame(name = ["SQ", "CNSW", "SNW"])
    ts.gen = DataFrames.DataFrame(
        name = ["LSPV_SQ", "WIND_CNSW", "WIND_SNW"],
        id_gen = [7, 8, 9],
        active = [true, true, true],
    )
    core_rez_capacity = odp_table(
        :REZ,
        ["Q8a", "Q8b", "Q8c", "N9a", "N9b"],
        ["Solar", "Solar", "Solar", "Wind", "Wind"],
        [1.0, 2.0, 3.0, 4.0, 5.0],
    )
    core_rez_capacity[!, Symbol("REZ Name")] = [
        "Darling Downs",
        "Southern Downs",
        "Western Downs",
        "Hunter-Central Coast",
        "Hunter-Central Coast",
    ]
    profiles(assets; technology = nothing) = trace_fixture(
        assets,
        fill(0.5, length(assets));
        technology,
        reference_year = 2017,
        source_files = fill("fixture.csv", length(assets)),
        days = collect(1:length(assets)),
    )
    solar = [
        "REZ_Q8a_Darling_Downs",
        "REZ_Q8b_Southern_Downs",
        "REZ_Q8c_Western_Downs",
        "Distributed_Resources_SQ",
    ]
    normalized = normalise_vre(
        ParseISP._isp2026_utility_vre_aggregate_ids(ts),
        Dict(
            1 => odp_table(
                :Subregion,
                ["SQ", "CNSW", "SNW"],
                ["Utility-scale solar", "Wind", "Wind"],
                [10.0, 4.0, 5.0],
            ),
        ),
        Dict(1 => core_rez_capacity),
        rez_identity_fixture(
            ["Q8", "N9"],
            ["SQ", "CNSW"],
            ["Darling Downs", "Hunter-Central Coast"],
        );
        solar = profiles(solar; technology = fill("SAT", 4)),
        wind = profiles(["N9_WH_Hunter-Central_Coast"]),
        reference_year = 2017,
        core_model_capacity = core_model_fixture(
            1,
            (2025, "SQ SAT - Distributed Resources Area1", 0.0, 6913.0),
        ),
    )

    @test Set(normalized.rez_targets.rez) ==
          Set(["Q8a", "Q8b", "Q8c", "N9a", "N9b", "Distributed_Resources_SQ"])
    @test Set(normalized.profiles.trace_key) ==
          Set(["Q8a", "Q8b", "Q8c", "N9a", "N9b", "Distributed_Resources_SQ"])
    targets = normalized.rez_targets
    @test only(targets.capacity_mw[targets.rez .== "Distributed_Resources_SQ"]) == 4.0
    n9_rows = sort(targets[in.(targets.rez, Ref(["N9a", "N9b"])), :], :rez)
    @test n9_rows.subregion == ["CNSW", "SNW"]
    @test n9_rows.capacity_mw == [4.0, 5.0]
end

@testset "2026 ISP trace fraction overshoot is kept" begin
    source = "Bomen_SAT_RefYear2017.csv"
    trace = trace_fixture(
        ["Bomen"],
        [0.5];
        reference_year = 2017,
        source_files = source,
        source_rows = [2743],
    )
    trace[1, :20] = 1.001
    schema = ParseISP._utility_vre_profile_schema(trace, source)
    profile = ParseISP._utility_vre_profile_row(schema, trace, 1, source)
    @test profile.values[20] == 1.001
    @test_throws ArgumentError begin
        trace[1, :20] = -0.1
        ParseISP._utility_vre_profile_row(schema, trace, 1, source)
    end
end

@testset "2026 ISP ODP gas residual audit" begin
    catalogue = thermal_catalogue_fixture(
        ["ACTIVE", "RETIRED", "NOT YET ACTIVE", "LIQUID OCGT"];
        status = ["Existing", "Committed", "Anticipated", "Existing"],
        technology = [fill("OCGT (large GT)", 3); "OCGT (small GT)"],
        fuel = ["Gas", "Gas", "Gas", "Liquid Fuel"],
        subregion = "AAA",
        installed_capacity_mw = [40.0, 25.0, 10.0, 20.0],
        commissioning_date = DateTime.([2025, 2025, 2026, 2025], 7, 1),
    )
    core = core_outlook_fixture(
        :Subregion,
        "AAA",
        "AAA",
        "Flexible gas",
        ["2025-26" => 85.0, "2026-27" => 70.0],
    )
    retirements = DataFrames.DataFrame(
        :scenario_id => [1],
        Symbol("IASR ID") => ["RETIRED"],
        :date => [DateTime(2026, 7, 1)],
    )

    result = thermal_residual(catalogue, core; retirements)
    @test result.availability_date == [DateTime(2025, 7, 1), DateTime(2026, 7, 1)]
    @test result.named_fixed_active_mw == [85.0, 70.0]
    @test result.residual_mw == [0.0, 0.0]
    @test result.named_fixed_asset_keys ==
          ["ACTIVE|LIQUID OCGT|RETIRED", "ACTIVE|LIQUID OCGT|NOT YET ACTIVE"]
    # Core below the named and fixed capacity must fail rather than emit a negative residual.
    negative = copy(core)
    negative[1, Symbol("2025-26")] = 84.0
    @test_throws ArgumentError thermal_residual(catalogue, negative; retirements)

    built = core_outlook_fixture(
        :subregions,
        "AAA",
        "AAA",
        "Flexible gas",
        ["2026-27" => 10.0, "2027-28" => 10.0];
        source_row = 300,
    )
    retired = core_outlook_fixture(
        :Subregions,
        "AAA",
        "AAA",
        "Flexible gas",
        ["2026-27" => -25.0, "2027-28" => -25.0];
        source_row = 400,
    )
    controlled_core = copy(core)
    controlled_core[!, Symbol("2027-28")] = [70.0]
    controlled = thermal_residual(catalogue, controlled_core; retirements, built, retired)
    @test controlled.named_future_build_cumulative_mw == [0.0, 10.0, 10.0]
    @test controlled.named_retirement_cumulative_mw == [0.0, 25.0, 25.0]
    @test isequal(controlled.core_identity_discrepancy_mw, [missing, 0.0, 0.0])
    @test isequal(controlled.retirement_control_discrepancy_mw, [missing, 0.0, 0.0])
    @test isequal(controlled.built_decomposition_discrepancy_mw, [missing, 0.0, 0.0])
end

@testset "2026 ISP Core-FY named gas accounting" begin
    sq_catalogue = thermal_catalogue_fixture(
        ["SQ EXISTING", "KOGAN", "LOCKYER"];
        status = ["Existing", "Anticipated", "Anticipated"],
        technology = "OCGT (large GT)",
        subregion = "SQ",
        installed_capacity_mw = [1509.0, 400.0, 117.0],
        commissioning_date = [
            DateTime(2020, 7, 1),
            DateTime(2028, 12, 1),
            DateTime(2030, 9, 1),
        ],
    )
    sq_core = core_outlook_fixture(
        :Subregion,
        "QLD",
        "SQ",
        "Flexible gas",
        [
            "2027-28" => 1509.0,
            "2028-29" => 1909.0,
            "2029-30" => 1909.0,
            "2030-31" => 2026.0,
        ],
    )
    sq_built = core_outlook_fixture(
        :Subregions,
        "QLD",
        "SQ",
        "Flexible gas",
        ["2027-28" => 0.0, "2028-29" => 400.0, "2029-30" => 400.0, "2030-31" => 517.0];
        source_row = 300,
    )
    sq = thermal_residual(sq_catalogue, sq_core; built = sq_built)
    @test sq.residual_mw == [0.0, 0.0, 0.0, 0.0]
    @test sq.named_future_build_cumulative_mw == [0.0, 400.0, 400.0, 517.0]
    @test sq.named_future_build_core_accounting_mw == [0.0, 400.0, 400.0, 517.0]

    snw_catalogue = thermal_catalogue_fixture(
        ["SNW EXISTING", "HUNTER", "SNW LARGE CANDIDATE", "SNW SMALL CANDIDATE"];
        source_section = [
            :named_asset,
            :named_asset,
            :new_entrant_asset,
            :new_entrant_asset,
        ],
        status = ["Existing", "Anticipated", "Anticipated", "Anticipated"],
        investment = [false, false, true, true],
        technology = [fill("OCGT (large GT)", 3); "OCGT (small GT)"],
        subregion = "SNW",
        installed_capacity_mw = [1169.70, 750.00, 0.0, 0.0],
        commissioning_date = [
            DateTime(2020, 7, 1),
            DateTime(2026, 2, 1),
            DateTime(2030, 7, 1),
            DateTime(2030, 7, 1),
        ],
    )
    snw_core = core_outlook_fixture(
        :Subregion,
        "NSW",
        "SNW",
        "Flexible gas",
        ["2025-26" => 1190.34, "2026-27" => 1940.30, "2027-28" => 1940.30],
    )
    snw_built = core_outlook_fixture(
        :Subregions,
        "NSW",
        "SNW",
        "Flexible gas",
        ["2025-26" => 0.0, "2026-27" => 749.96, "2027-28" => 749.96];
        source_row = 700,
    )
    snw = thermal_residual(snw_catalogue, snw_core; built = snw_built)
    @test snw.residual_mw ≈ [20.64, 20.64, 20.64]
    @test snw.named_future_build_cumulative_mw == [0.0, 750.0, 750.0]
    @test snw.named_future_build_core_accounting_mw == [0.0, 749.96, 749.96]
    @test snw.named_fixed_active_exact_mw == [1169.70, 1919.70, 1919.70]
end

@testset "2026 ISP generic anticipated gas Core-accounting contribution" begin
    catalogue = thermal_catalogue_fixture(
        ["Other anticipated GT"];
        status = "Anticipated",
        technology = "OCGT (small GT)",
        subregion = "CNSW",
        installed_capacity_mw = 57.0,
        commissioning_date = DateTime(2025, 7, 1),
        source_installed_capacity_mw = 57.0,
        seasonal_max_capacity_mw = 180.0,
        seasonal_envelope_mw = 180.0,
        core_accounting_capacity_mw = 180.0,
    )
    core = core_outlook_fixture(
        :Subregion,
        "NSW",
        "CNSW",
        "Flexible gas",
        ["2025-26" => 0.0, "2026-27" => 180.0],
    )
    built = core_outlook_fixture(
        :Subregion,
        "NSW",
        "CNSW",
        "Flexible gas",
        ["2026-27" => 180.0],
    )

    result = thermal_residual(catalogue, core; built)
    @test result.named_fixed_active_mw == [0.0, 180.0]
    @test result.named_future_build_cumulative_mw == [0.0, 0.0]
    @test result.named_future_build_core_accounting_mw == [0.0, 180.0]
    @test result.residual_mw == [0.0, 0.0]
end

@testset "2026 ISP existing thermal Core accounting retains installed MW" begin
    catalogue = thermal_catalogue_fixture(
        ["Existing gas"];
        technology = "CCGT",
        subregion = "CSA",
        installed_capacity_mw = 420.0,
        seasonal_envelope_mw = 480.0,
        core_accounting_capacity_mw = 420.0,
    )
    core = core_outlook_fixture(
        :Subregion,
        "NSW",
        "CSA",
        "Mid-merit gas",
        ["2026-27" => 420.0],
    )

    result = thermal_residual(catalogue, core)
    @test result.named_fixed_active_mw == [420.0]
    @test result.residual_mw == [0.0]
end

@testset "2026 ISP gas aggregate retirement accounting" begin
    catalogue = thermal_catalogue_fixture(
        ["CSA EXISTING"];
        technology = "CCGT",
        subregion = "CSA",
        installed_capacity_mw = 1509.0,
    )
    core = core_outlook_fixture(
        :Subregion,
        "SA",
        "CSA",
        "Mid-merit gas",
        ["2025-26" => 1509.0, "2026-27" => 1309.0, "2027-28" => 529.0],
    )
    built = core_outlook_fixture(
        :subregions,
        "SA",
        "CSA",
        "Mid-merit gas",
        ["2026-27" => 0.0, "2027-28" => 0.0];
        source_row = 300,
    )
    retired = core_outlook_fixture(
        :Subregions,
        "SA",
        "CSA",
        "Mid-merit gas",
        ["2026-27" => -200.0, "2027-28" => -980.0];
        source_row = 400,
    )

    result = thermal_residual(catalogue, core; built, retired)
    @test result.named_fixed_active_mw == [1509.0, 1309.0, 529.0]
    @test result.residual_mw == [0.0, 0.0, 0.0]
end

@testset "2026 ISP Flexible gas large-first unitisation" begin
    @test ParseISP._thermal_round_units_half_up(2.49) == 2
    @test ParseISP._thermal_round_units_half_up(2.50) == 3
    @test ParseISP._thermal_round_units_half_up(2.51) == 3

    residual = DataFrames.DataFrame(
        scenario_id = 1,
        region = "QLD",
        subregion = "AAA",
        core_technology = "Flexible gas",
        financial_year = ["2026-27", "2027-28"],
        residual_mw = [16.0, 20.0],
    )
    candidate(size) =
        (unit_size_mw = size, asset_keys = "AAA", source_rows = "", max_units_built = Inf)
    # 16 MW rounds to no 33.7 MW unit; the cumulative 20 MW rounds to one.
    single = ParseISP._thermal_odp_integerisation_table(
        residual,
        _ -> Dict("small" => candidate(33.7)),
    )
    @test single.financial_year == ["2027-28"]
    @test single.target_delta_mw == [4.0]
    @test single.cumulative_integer_units == [1]
    both = ParseISP._thermal_odp_integerisation_table(
        residual,
        _ -> Dict("large" => candidate(265.0), "small" => candidate(33.7)),
    )
    @test both.candidate_technology == ["small"]
    @test both.cumulative_integer_units == [1]
    # Core noise just below two whole large units must not swap a large unit for small ones.
    noisy_residual = residual[1:1, :]
    noisy_residual.residual_mw .= 530.0 - 1e-8
    noisy = ParseISP._thermal_odp_integerisation_table(
        noisy_residual,
        _ -> Dict("large" => candidate(265.0), "small" => candidate(33.7)),
    )
    @test noisy.candidate_technology == ["large"]
    @test noisy.cumulative_integer_units == [2]

    @test ParseISP._isp2026_align_named_build_to_core(
        750.0,
        749.96;
        tolerance_mw = 0.1,
        context = "audited Hunter source rounding",
    ) ≈ 749.96
    # A named build above Core Built by more than the tolerance must fail rather than be
    # clipped to Core.
    @test_throws ArgumentError ParseISP._isp2026_align_named_build_to_core(
        400.0,
        200.0;
        tolerance_mw = 0.1,
        context = "material synthetic source mismatch",
    )
end

@testset "2026 ISP gas integerisation table" begin
    candidates = thermal_candidate_fixture(
        ["AAA LARGE A", "AAA LARGE B", "AAA SMALL", "AAA CCGT", "AAA CCS"];
        technology = [
            "OCGT (large GT)",
            "OCGT (large GT)",
            "OCGT (small GT)",
            "CCGT",
            "CCGT with CCS",
        ],
        unit_size_mw = [265.0, 265.0, 33.7, 409.0, 409.0],
    )
    residual = vcat(
        thermal_residual_fixture(
            "Flexible gas",
            ["2025-26", "2026-27", "2027-28"],
            [0.0, 399.885, 1000.11],
        ),
        thermal_residual_fixture(
            "Mid-merit gas",
            ["2026-27", "2027-28"],
            [450.0, 450.0];
            candidate_technology = "CCGT",
            core_source_row = 302,
        ),
        thermal_residual_fixture(
            "Flexible gas with CCS",
            ["2026-27"],
            [409.0];
            candidate_technology = "CCGT with CCS",
            core_source_row = 303,
        ),
    )
    result = ParseISP.build_isp2026_thermal_odp_integerisation_table(residual, candidates)

    flexible = sort(
        result[result.core_technology .== "Flexible gas", :],
        [:candidate_technology, :financial_year],
    )
    large = flexible[flexible.candidate_technology .== "OCGT (large GT)", :]
    small = flexible[flexible.candidate_technology .== "OCGT (small GT)", :]
    # 399.885 MW is one 265 MW large unit plus four 33.7 MW small units for the
    # 134.885 MW remainder; 1000.11 MW is three large units plus six small units.
    @test large.integer_units == [1, 2]
    @test small.integer_units == [4, 2]
    @test isapprox(small.residual_rounding_error_mw, [-0.085, -2.91]; atol = 1.0e-12)
    @test all(==("AAA LARGE A|AAA LARGE B"), large.candidate_asset_keys)

    ccgt = sort(result[result.core_technology .== "Mid-merit gas", :], :financial_year)
    @test ccgt.integer_units == [1, 0]
    @test ccgt.residual_rounding_error_mw == [-41.0, -41.0]

    ccs = result[result.core_technology .== "Flexible gas with CCS", :]
    @test ccs.candidate_technology == ["CCGT with CCS"]
    @test ccs.integer_units == [1]
end

@testset "2026 ISP shared thermal integerisation" begin
    candidates = thermal_candidate_fixture(
        ["NQ BIOMASS"];
        technology = "Biomass",
        unit_size_mw = 30.0,
        subregion = "NQ",
        fuel = "Biomass",
    )
    residual = thermal_residual_fixture(
        "Other renewable fuels",
        ["2026-27", "2027-28"],
        [0.0, 75.0];
        region = "QLD",
        subregion = "NQ",
    )
    result = ParseISP.build_isp2026_thermal_odp_integerisation_table(residual, candidates)
    # A zero residual adds no row; 75 MW over 30 MW biomass units rounds half up to three units.
    @test result.candidate_technology == ["Biomass"]
    @test result.integer_units == [3]
    @test result.residual_rounding_error_mw == [15.0]
end

@testset "2026 ISP aggregate thermal Generator state contract" begin
    asset = DataFrames.DataFrame(
        asset_key = "NQ OCGT",
        name = "NQ OCGT",
        fuel = "Gas",
        technology = "OCGT (large GT)",
        unit_size_mw = 265.0,
        new_entrant_srmc = 100.0,
        fullout = 0.1,
        partialout = 0.2,
        derate = 0.5,
        mttrfull = 4.0,
        mttrpart = 2.0,
        new_entrant_pmin = 132.5,
        new_entrant_rup = 22.0,
        new_entrant_rdw = 22.0,
        new_entrant_fuel_cost = 4.0,
        new_entrant_vom = 3.0,
        new_entrant_fom = 10.0,
        new_entrant_emissions_kg_per_mwh = 500.0,
        new_entrant_heat_rate = 7.0,
        new_entrant_auxiliary_load = 2.5,
    )[
        1,
        :,
    ]
    row = ParseISP._thermal_new_entrant_generator_row(asset, 1)
    # A new-entrant row is one unit of the candidate size with no installed units.
    @test row.n == 0
    @test row.pmax == 265.0
    @test row.investment === true
    @test row.aux == 2.5 # the candidate technology's IASR auxiliary load
    @test (row.tech, row.type, row.slope, row.inertia) ==
          ("OCGT", "OCGT (large GT)", 0.6, 4.0)

    ccs = DataFrames.DataFrame(asset)
    ccs.technology .= "CCGT with CCS"
    row = ParseISP._thermal_new_entrant_generator_row(ccs[1, :], 1)
    @test (row.tech, row.type, row.slope, row.inertia) ==
          ("CCGT", "CCGT with CCS", 0.4, 4.0)

    # Biomass takes the OCGT slope and inertia but keeps its source labels.
    biomass = DataFrames.DataFrame(asset)
    biomass.fuel .= "Biomass"
    biomass.technology .= "Biomass"
    row = ParseISP._thermal_new_entrant_generator_row(biomass[1, :], 1)
    @test (row.tech, row.type) == ("Biomass", "Biomass")
    @test (row.slope, row.inertia) == (0.6, 4.0)

    # A source gap is filled by the shared rules and recorded as unknown.
    gaps = DataFrames.allowmissing(DataFrames.DataFrame(asset))
    gaps.new_entrant_rdw .= missing
    gaps.derate .= missing
    unknown = Symbol[]
    row = ParseISP._thermal_new_entrant_generator_row(gaps[1, :], 1; unknown)
    @test (row.rup, row.rdw, row.derate) == (22.0, 22.0, 0.0)
    @test sort(unknown) == [:derate, :rdw]

    no_build_events = ParseISP.build_isp2026_thermal_odp_generator_n_events(
        thermal_integerisation_fixture("NQ", String[], String[], String[], Int[]);
        scenarios = [1],
        canonical_asset_keys = ["NQ OCGT"],
    )
    @test no_build_events.asset_key == ["NQ OCGT"]
    @test no_build_events.value == [0]
end

@testset "2026 ISP generic thermal Core-FY named accounting" begin
    mugga_catalogue = thermal_catalogue_fixture(
        ["Mugga Lane Renewable Hybrid"];
        status = "Committed",
        technology = "Biomass",
        fuel = "Biomass",
        subregion = "SNSW",
        installed_capacity_mw = 36.0,
        commissioning_date = DateTime(2024, 12, 1),
    )
    mugga_core = core_outlook_fixture(
        :Subregion,
        "NSW",
        "SNSW",
        "Other renewable fuels",
        ["2025-26" => 0.0, "2026-27" => 36.0, "2027-28" => 36.0],
    )
    mugga_built = core_outlook_fixture(
        :Subregions,
        "NSW",
        "SNSW",
        "Other renewable fuels",
        ["2026-27" => 36.0, "2027-28" => 36.0];
        source_row = 732,
    )
    result = thermal_residual(mugga_catalogue, mugga_core; built = mugga_built)
    @test result.residual_mw == [0.0, 0.0, 0.0]
    @test result.named_fixed_active_mw == [0.0, 36.0, 36.0]
    @test result.named_fixed_active_exact_mw == [36.0, 36.0, 36.0]
    @test result.named_future_build_core_accounting_mw == [0.0, 36.0, 36.0]

    tolerance_catalogue = deepcopy(mugga_catalogue)
    tolerance_catalogue.seasonal_envelope_mw .= 36.04
    tolerance_core = deepcopy(mugga_core)
    tolerance_core[1, Symbol("2025-26")] = 36.0
    tolerance_built = deepcopy(mugga_built)
    tolerance_built[1, Symbol("2026-27")] = 0.0
    tolerance_built[1, Symbol("2027-28")] = 0.0
    tolerance_result =
        thermal_residual(tolerance_catalogue, tolerance_core; built = tolerance_built)
    @test all(isapprox.(tolerance_result.opening_named_core_adjustment_mw, 0.04))
    @test tolerance_result.named_fixed_active_mw == [36.0, 36.0, 36.0]
    @test tolerance_result.named_fixed_active_exact_mw == [36.04, 36.04, 36.04]
    @test tolerance_result.residual_mw == [0.0, 0.0, 0.0]
end

@testset "2026 ISP gas Core-FY unit-count events" begin
    integerisation = thermal_integerisation_fixture(
        fill("SQ", 4),
        repeat(["OCGT (large GT)", "OCGT (small GT)"], inner = 2),
        repeat(["SQ OCGT Large", "SQ OCGT Small"], inner = 2),
        repeat(["2028-29", "2029-30"], 2),
        [1, 1, 4, 4],
    )
    events = ParseISP.build_isp2026_thermal_odp_generator_n_events(integerisation)
    @test all(==(:precommission), events[events.date .== DateTime(2020, 1, 1), :event])
    built = events[events.event .== :core_fy_build, :]
    @test Set((row.asset_key, row.date, row.value) for row in eachrow(built)) == Set([
        ("SQ OCGT Large", DateTime(2028, 7, 1), 1),
        ("SQ OCGT Large", DateTime(2029, 7, 1), 1),
        ("SQ OCGT Small", DateTime(2028, 7, 1), 4),
        ("SQ OCGT Small", DateTime(2029, 7, 1), 4),
    ])
    cnsw_integerisation = copy(integerisation)
    cnsw_integerisation.subregion[1:2] .= "CNSW"
    cnsw_integerisation.candidate_asset_keys[1:2] .= "CNSW OCGT Large|WOO OCGT Large"
    fallback_events =
        ParseISP.build_isp2026_thermal_odp_generator_n_events(cnsw_integerisation)
    @test any(
        ==("CNSW OCGT Large"),
        fallback_events.asset_key[fallback_events.event .== :core_fy_build],
    )
    @test !any(==("WOO OCGT Large"), fallback_events.asset_key)
    explicit_events = ParseISP.build_isp2026_thermal_odp_generator_n_events(
        cnsw_integerisation[1:2, :];
        candidate_identities = Dict((1, "CNSW", "OCGT (large GT)") => "WOO OCGT Large"),
        precommission_date = DateTime(2024, 1, 1),
    )
    @test [(row.asset_key, row.date, row.value) for row in eachrow(explicit_events)] == [
        ("WOO OCGT Large", DateTime(2024, 1, 1), 0),
        ("WOO OCGT Large", DateTime(2028, 7, 1), 1),
        ("WOO OCGT Large", DateTime(2029, 7, 1), 1),
    ]
    # A schedule group whose candidate identity changes between years must fail rather
    # than build units on two identities.
    inconsistent = copy(cnsw_integerisation)
    inconsistent.candidate_asset_keys[2] = "CNSW OCGT Large|Other OCGT Large"
    @test_throws ArgumentError ParseISP.build_isp2026_thermal_odp_generator_n_events(
        inconsistent,
    )
end

@testset "2026 named-generator seasonal ratings populate pmax schedules" begin
    ratings = seasonal_rating_table(
        repeat(["GEN-NSW", "GEN-QLD"], inner = 6),
        repeat([2025, 2025, 2025, 2026, 2026, 2026], 2),
        repeat([:peak, :summer, :winter], 4),
        [130.0, 110.0, missing, 140.0, 0.0, missing, 90.0, 80.0, 70.0, 88.0, 85.0, 75.0],
    )
    slices = timeslices(
        DateTime.(2026, [2, 3, 7, 9], 1),
        ["QLD", "NSW", "QLD", "NSW"],
        [:summer, :peak, :winter, :summer],
    )
    events = seasonal_pmax_events(
        [("GEN-NSW", "NSW", 140.0), ("GEN-QLD", "QLD", 90.0)],
        ratings,
        slices,
        DateTime(2026, 1, 1),
        DateTime(2026, 12, 31, 23);
        scenarios = [1, 2],
    )

    nsw = events[events.asset_key .== "GEN-NSW", :]
    @test nsw.date[1:4] == DateTime.(2026, [1, 3, 7, 9], 1)
    @test nsw.value[1:4] == [140.0, 130.0, 140.0, 0.0]
    qld = events[events.asset_key .== "GEN-QLD", :]
    @test qld.date[1:3] == DateTime.(2026, [1, 2, 7], 1)
    @test qld.value[1:3] == [75.0, 80.0, 75.0]
end

@testset "2026 named-generator seasonal rating year selection" begin
    ratings(years, states, values) = seasonal_rating_table("CPP_3", years, states, values)
    timeslice(dates, states) = timeslices(dates, "NSW", states)
    for (seasonal, slices, dstart, dend, dates, values) in (
        # Winter 2026 spans 1 July; both dates must select the Winter 2026 rating.
        (
            ratings([2025, 2026], [:winter, :winter], [424.0, 466.0]),
            timeslice([DateTime(2026, 6, 1)], [:winter]),
            DateTime(2026, 6, 1),
            DateTime(2026, 7, 31, 23),
            [DateTime(2026, 6, 1)],
            [466.0],
        ),
        # The last published rating year carries forward beyond the source horizon.
        (
            ratings(fill(2034, 3), [:peak, :summer, :winter], [424.0, 466.0, 466.0]),
            timeslice(
                DateTime.([2034, 2034, 2035, 2035], [6, 9, 6, 12], 1),
                [:winter, :summer, :winter, :peak],
            ),
            DateTime(2034, 6, 1),
            DateTime(2035, 12, 31, 23),
            [DateTime(2034, 6, 1), DateTime(2035, 12, 1)],
            [466.0, 424.0],
        ),
    )
        events =
            seasonal_pmax_events([("CPP_3", "NSW", 466.0)], seasonal, slices, dstart, dend)
        @test events.date == dates
        @test events.value == values
    end
end

@testset "2026 ISP utility-VRE financial-year selection" begin
    table = DataFrames.DataFrame(
        "2028-29" => [1.0],
        "2029-30" => [1.0],
        "2030-31" => [1.0],
        "2031-32" => [1.0],
    )
    @test ParseISP._isp2026_requested_vre_financial_years(table, "outlook") ==
          [2028, 2029, 2030, 2031]
    @test ParseISP._isp2026_requested_vre_financial_years(
        table,
        "outlook";
        requested_financial_years = [2030],
    ) == [2030]

    @test ParseISP._isp2026_vre_financial_year_starts(nothing, [2030]) === nothing
    @test ParseISP._isp2026_vre_financial_year_starts([2030, 2029, 2030], [2030]) ==
          [2029, 2030]
end
