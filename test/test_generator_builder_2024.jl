using CSV, DataFrames

@testset "2024 source labels project to detailed physical types" begin
    # Before projection, 2024 rows carry `OCGT`/`Gas-powered steam turbine` for Newport and
    # Torrens Island B and `CCGT`/`CCGT` for whole combined-cycle plants.
    @test ParseISP._generator_physical_labels("OCGT", "Gas-powered steam turbine") ==
          (tech = "ST", type = "GPST")
    @test ParseISP._generator_physical_labels("CCGT", "CCGT") ==
          (tech = "CCGT", type = "CCGT")
end

isdefined(@__MODULE__, :utility_vre_pmax) ||
    include(joinpath(@__DIR__, "support", "utility_vre_fixtures.jl"))

@testset "Public window projection selects scenarios without trimming source history" begin
    window = only(
        ParseISP.resolve_isp_windows(
            years = [2028],
            scenarios = [1],
            scenario_labels = Dict(1 => "Synthetic"),
            schedule_bounds = (DateTime(2025, 1, 1), DateTime(2051, 1, 1)),
        ),
    )
    ts = ParseISP.ParseISPtimeStatic()
    ts.gen = DataFrame(id_gen = [1], n = [1], pmax = [200.0], capacity = [200.0])
    # The event key "E" matches neither name nor alias; `ess_ids` maps it.
    ts.ess = DataFrame(id_ess = [7], name = ["E station"], alias = ["E_ALIAS"], n = [0])
    counts = ParseISP._empty_identity_events()
    powers = ParseISP._empty_identity_events(Float64)
    storage = ParseISP._empty_identity_events()
    for scenario in (1, 2)
        push!(
            counts,
            ParseISP._identity_event(
                scenario,
                "A",
                scenario,
                DateTime(2027),
                0,
                :retirement,
            ),
        )
        push!(
            powers,
            ParseISP._identity_event(
                scenario,
                "A",
                scenario,
                DateTime(2027),
                80.0,
                :capacity_reduction,
            ),
        )
        push!(
            storage,
            ParseISP._identity_event(
                scenario,
                "E",
                scenario,
                DateTime(2027),
                1,
                :commissioning,
            ),
        )
    end
    intrinsic = ParseISP._empty_identity_events(Float64)
    for scenario in (1, 2)
        push!(
            intrinsic,
            ParseISP._identity_event(
                scenario,
                "A",
                scenario,
                DateTime(2044, 7, 1),
                106.0,
                :capacity_reduction,
            ),
        )
    end
    intrinsic = ParseISP.project_event_scope(
        intrinsic,
        (dstart = DateTime(2025), dend = DateTime(2051)),
        Dict("A" => 100.0),
    )
    prepared = (
        artifacts = (generator_ids = Dict("A" => 1), ess_ids = Dict("E" => 7)),
        histories = (
            generator_initial_n = Dict("A" => 1),
            generator_events = counts,
            generator_capacity_events = intrinsic,
            ess_events = storage,
        ),
        edition_inputs = (
            schedule_static = ts,
            seasonal = Dict(
                4006 => (generator_pmax_events = powers, storage_pmax_events = nothing),
                2017 => (
                    generator_pmax_events = transform(
                        powers,
                        :value => ByRow(value -> value - 5) => :value,
                    ),
                    storage_pmax_events = nothing,
                ),
            ),
            dsp = (
                availability = DataFrame(
                    scenario = [1, 2],
                    region = "QLD",
                    period = "2026-27",
                    season = :winter,
                    value = [5.0, 10.0],
                ),
                allocations = DataFrame(),
                der_ids = DataFrame(),
                dates = DataFrame(
                    region = ["QLD"],
                    period = ["2026-27"],
                    season = [:winter],
                    date = [DateTime(2027, 4, 1)],
                ),
            ),
            ev = nothing,
            hydro = nothing,
        ),
    )
    projected = ParseISP.prepare_isp_window_inputs(
        ISP24(),
        prepared,
        window,
        (assets = [:Generator, :DER], scenarios = [1]),
        4006,
    )
    @test projected.generator.n_events.scenario == [1]
    @test projected.generator.n_events.value == [0]
    @test projected.generator.pmax_events.scenario == [1]
    @test projected.generator.pmax_events.value == [80.0]
    @test projected.generator.capacity_events.value == [100.0]
    tv = ParseISP.ParseISPtimeVarying()
    ParseISP._populate_isp_ess_lifecycle!(ISP24(), tv, prepared, window)
    @test tv.ess_n.scenario == [1]
    @test projected.dsp.availability.value == [5.0]
    without_der = ParseISP.prepare_isp_window_inputs(
        ISP24(),
        prepared,
        window,
        (assets = [:Generator], scenarios = [1]),
        2017,
    )
    @test without_der.dsp === nothing
    @test without_der.generator.pmax_events.value == [75.0]
    @test counts.scenario == [1, 2]
end

@testset "Manual buildout materialisation adds each identity once" begin
    isdefined(@__MODULE__, :normalised_pipeline_fixture) ||
        include(joinpath(@__DIR__, "support", "normalised_pipeline_fixture.jl"))
    fixture = normalised_pipeline_fixture()
    static_tables = normalised_static_tables(fixture.generator_rows, 2024)
    manual = (
        static_data = DataFrame(
            name = ["CCGT_TEST_NEW", "BESS_2H_TEST_NEW"],
            subregion = ["TEST", "TEST"],
            tech = ["ccgt", "bess_2h"],
            capacity = [200.0, 50.0],
            n = [2, 1],
        ),
        varying = DataFrame(
            name = ["CCGT_TEST_NEW", "CCGT_TEST_NEW", "BESS_2H_TEST_NEW"],
            subregion = ["TEST", "TEST", "TEST"],
            year = [2028, 2031, 2029],
            n = [2, 1, 1],
        ),
        sc_data = Dict{Int,Tuple{DataFrame,DataFrame}}(),
        filepath = "buildouts.xlsx",
        sheets = Dict(1 => "buildout_1", 2 => "buildout_1"),
        scenarios = [1, 2],
        defaults = ParseISP.ISP24_MANUAL_BUILDOUT_DEFAULTS,
    )
    prepared = (;
        static_tables,
        histories = (;),
        edition_inputs = (manual_sources = manual,),
        context = (
            edition = ISP24(),
            static_id_registry = ParseISP.StaticIDRegistry(ISP24()),
        ),
        supplemental = (;),
    )
    result = ParseISP._materialize_isp_static(prepared, (;))
    @test count(==("CCGT_TEST_NEW"), result.ts.gen.name) == 1
    @test count(==("BESS_2H_TEST_NEW"), result.ts.ess.name) == 1
    @test !("CCGT_TEST_NEW" in result.source_ts.gen.name)
    @test isempty(result.source_ts.ess)
    @test !haskey(result.artifacts.generator_ids, "CCGT_TEST_NEW")
    ccgt = only(eachrow(result.ts.gen[result.ts.gen.name .== "CCGT_TEST_NEW", :]))
    @test ccgt.id_gen == nrow(result.ts.gen) == nrow(fixture.generator_rows) + 1
    @test (ccgt.capacity, ccgt.pmax, ccgt.n, ccgt.id_bus) == (200.0, 200.0, 2, 1)
    history = result.manual_history
    @test sort([(row.scenario, row.date, row.value) for row in eachrow(history.gen_n)]) == [
        (1, DateTime(2028, 1, 1), 2),
        (1, DateTime(2031, 1, 1), 1),
        (2, DateTime(2028, 1, 1), 2),
        (2, DateTime(2031, 1, 1), 1),
    ]
    @test sort(history.ess_n.scenario) == [1, 2]
    @test all(==(DateTime(2029, 1, 1)), history.ess_n.date)
    tv = ParseISP.ParseISPtimeVarying()
    manual_prepared = (
        ts = result.ts,
        edition_inputs = (manual_history = history,),
        context = (edition = ISP24(),),
    )
    ParseISP.populate_isp_weather_window!(
        tv,
        manual_prepared,
        (capacity_enabled = false,),
        (dstart = DateTime(2030), dend = DateTime(2030, 1, 2)),
        2017,
        10,
        (
            assets = [:ESS],
            effective_tables = [:ess_pmax],
            effective_poes = [10],
            scenarios = [1],
        );
        shared = false,
    )
    @test tv.ess_pmax.value == [50.0]
end

@testset "2024 ISP offshore wind REZs use the fixed trace" begin
    rez_ids = ["N10", "N11", "S10", "T4", "T5", "V7", "V8"]
    @test [
        ParseISP._isp2024_vre_rez_trace_key(
            "$(rez)_WFX_Coast_RefYear2017.csv",
            :wind,
            rez_ids,
        ) for rez in rez_ids
    ] == rez_ids
    # The 2024 PLEXOS models build no floating (WFL) offshore wind.
    @test all(
        isnothing,
        ParseISP._isp2024_vre_rez_trace_key(
            "$(rez)_WFL_Coast_RefYear2017.csv",
            :wind,
            rez_ids,
        ) for rez in rez_ids
    )
    @test ParseISP._isp2024_vre_rez_trace_key(
        "N10_WH_Coast_RefYear2017.csv",
        :wind,
        rez_ids,
    ) == "N10"

    mktempdir() do root
        folder = mkpath(joinpath(root, "wind_2017"))
        files = [
            "N10_WFX_Hunter_Coast_RefYear2017.csv",
            "N11_WFX_Illawarra_Coast_RefYear2017.csv",
        ]
        for (file, value) in zip(files, (0.75, 1.0))
            raw = DataFrame(Year = [2035], Month = [7], Day = [1])
            for column in lpad.(string.(1:48), 2, '0')
                raw[!, column] = [value]
            end
            ParseISP.CSV.write(joinpath(folder, file), raw)
        end
        for parquet in (false, true)
            stored =
                parquet ?
                ParseISP._read_trace_parquet(folder * ".parquet"; target_years = [2035]) :
                nothing
            metadata =
                parquet ? ParseISP._trace_parquet_dataset(folder * ".parquet").metadata :
                nothing
            profiles = ParseISP._empty_utility_vre_profiles()
            loaded = Dict()
            for (file, key) in zip(files, ("N10", "N11"))
                ParseISP._isp2024_append_vre_profile!(
                    profiles,
                    loaded,
                    joinpath(folder, file),
                    key,
                    :wind,
                    ParseISP.ISP24_REZ_WIND_TRACE_SOURCE;
                    stored,
                    parquet_metadata = metadata,
                )
            end
            @test profiles.trace_key == ["N10", "N11"]
            schedule = utility_vre_pmax(
                day_problems(2, [Date(2035, 7, 1)]),
                vre_aggregates((1, "SNW", :wind, "WIND_SNW", 7, missing)),
                vre_existing(),
                vre_targets((2, 2035, "SNW", :wind, 10.0, missing)),
                vre_rez_targets(
                    (2, 2035, "SNW", "N10", :wind, 4.0, missing, true),
                    (2, 2035, "SNW", "N11", :wind, 0.0, missing, true),
                ),
                profiles,
            )
            # N10 is 0.75 and the two-REZ fallback mean is 0.875: 4*0.75 + 6*0.875 = 8.25 MW.
            @test schedule.value == fill(8.25, 24)
            if !parquet
                ParseISP.consolidate_trace_csvs(folder)
                rm.(joinpath.(folder, files))
            end
        end
    end
end

@testset "2024 ISP wind targets include offshore capacity in the current FY" begin
    # 2024 ISP Core workbooks, `Capacity` sheet, CDP14 VIC: Wind (row 2434) and Offshore
    # wind (row 2433, 0 MW in FY2029-30 and 1,000 MW in FY2030-31) for each scenario.
    cases = [
        ("Progressive Change", 7177.2408384499995, 8177.240838),
        ("Step Change", 9059.285677380001, 10059.285677),
        ("Green Energy Exports", 16058.50699582, 17058.506996),
    ]
    dates = DateTime.([Date(2029, 7, 1), Date(2030, 7, 1)])
    capacity = DataFrame(
        scenario_id = Int[],
        CDP = String[],
        Subregion = String[],
        Technology = String[],
        var"2029-30" = Float64[],
        var"2030-31" = Float64[],
    )
    rez_capacity = DataFrame(
        scenario_id = Int[],
        CDP = String[],
        REZ = String[],
        Technology = String[],
        var"2029-30" = Float64[],
        var"2030-31" = Float64[],
    )
    problems = DataFrame(scenario = Int[], dstart = DateTime[], dend = DateTime[])
    for (scenario, wind, _) in cases
        scid = only(
            id for (id, label) in ParseISP.ISP24_SCENARIO_NAME_BY_ID if label == scenario
        )
        append!(
            problems,
            DataFrame(scenario = scid, dstart = dates, dend = dates .+ Hour(23)),
        )
        push!(capacity, (scid, "CDP14", "VIC", "Wind", wind, wind))
        push!(capacity, (scid, "CDP14", "VIC", "Offshore wind", 0.0, 1000.0))
        # Synthetic allocation: all capacity uses one REZ and one weather shape.
        push!(rez_capacity, (scid, "CDP14", "R1", "Wind", wind, wind + 1000.0))
    end
    rez_bus = DataFrame(:ID => ["R1"], Symbol("ISP Sub-region") => ["VIC"])
    aggregates = vre_aggregates((1, "VIC", :wind, "WIND_VIC", 7, missing))
    wind = ParseISP._isp2024_vre_targets(
        (; capacity, rez_capacity),
        rez_bus,
        aggregates,
        [1, 2, 3],
    )

    # A sub-unit weather peak and the offshore step are not rescaled.
    schedule = utility_vre_pmax(
        problems,
        aggregates,
        vre_existing(),
        wind.subregion_targets,
        wind.rez_targets,
        vre_profiles(
            (
                (
                    "R1",
                    :wind,
                    Date(date),
                    repeat([0.25, 0.25, 0.75, 0.75], 12),
                    "synthetic-wind.csv",
                ) for date in dates
            )...,
        ),
    )
    for (scenario, onshore, combined) in cases
        scid = only(
            id for (id, label) in ParseISP.ISP24_SCENARIO_NAME_BY_ID if label == scenario
        )
        rows = sort(
            filter(r -> r.scenario == scid, wind.subregion_targets),
            :financial_year_start,
        )
        @test rows.capacity_mw[1] == onshore
        # Published investigation values are displayed to six decimal places.
        @test isapprox(rows.capacity_mw[2], combined; atol = 0.5e-6, rtol = 0)
        expected = [
            capacity * fraction for capacity in (onshore, onshore + 1000.0) for
            fraction in repeat([0.25, 0.75], 12)
        ]
        @test sort(filter(r -> r.scenario == scid, schedule), :date).value ≈ expected
    end
    # A repeated technology row must fail rather than double that FY's target.
    @test_throws ArgumentError ParseISP._isp2024_vre_targets(
        (capacity = vcat(capacity, capacity[1:1, :]), rez_capacity),
        rez_bus,
        aggregates,
        [1, 2, 3],
    )
end

@testset "2024 ISP thermal stations become one row per unit" begin
    stations = DataFrame(
        Generator = ["Pair", "Lake"],
        thermal = [true, false],
        CAPACITY = [100.0, 60.0],
        n = [7, 2],
        tech = ["CCGT", "Reservoir"],
        type = ["CCGT", "Francis"],
    )
    units = ParseISP._isp2024_thermal_units(
        stations,
        Dict("Pair" => ["P1", "P2"]),
        Dict("P1" => (MSG = 30, rup = 5.0, rdw = missing)),
        Dict("P1" => "CCGT - Gas Turbine", "P2" => "CCGT - Steam Turbine"),
        Dict("P1" => 60.0),
    )
    @test units.unit == ["P1", "P2", "Lake"]
    @test units.n == [1, 1, 2]
    # P2 has no PLEXOS capacity, so it takes an equal share of the station's IASR total.
    @test units.cap == [60.0, 50.0, 30.0]
    @test isequal(units.MSG, [30.0, missing, missing])
    # P2 has no ramp of its own, so it takes its station's.
    @test isequal(units.rup, [5.0, 5.0, missing])
    @test isequal(units.rdw, [missing, missing, missing])
    @test units.type == ["CCGT - Gas Turbine", "CCGT - Steam Turbine", "Francis"]
end

@testset "2024 ISP Generator unit evidence" begin
    sync = DataFrame(
        Generator = ["Lake", "Lake", "Solo", "Lake"],
        DUID = ["L2", "L1", "S1", "L2"],
    )
    sources = ParseISP._isp2024_generator_unit_sources(sync)
    @test sources["Lake"] == ["L1", "L2"]
    @test ParseISP._isp2024_generator_unit_sources(sync[end:-1:1, :]) == sources

    rows = DataFrame(
        asset_key = ["S1", "P1", "P2", "Z1", "Lake"],
        name = ["Solo", "Pair", "Pair", "Zero", "Lake"],
        fuel = ["Coal", "Natural Gas", "Natural Gas", "Coal", "Water"],
        investment = false,
        n = [1, 1, 1, 1, 2],
        capacity = [300.0, 60.0, 60.0, 40.0, 30.0],
    )
    stations = Dict(
        "Solo" => [1, "Coal", "Coal", "Steam", -27.0, 151.0],
        "Zero" => [1, "Coal", "Coal", "Steam", 0.0, 0.0],
        "Lake" => [2, "Water", "Reservoir", "Francis", -41.0, 146.0],
    )
    evidence_for(rows, unknown) = ParseISP._isp2024_generator_unit_evidence(
        rows,
        sources;
        stations,
        unknown_parameters = Dict("S1" => unknown),
    )
    result = evidence_for(rows, [:pmin, :co2])
    evidence = result.unit_evidence
    record(key) = evidence[findfirst(==(key), evidence.member_asset_key), :]
    detail(key) = result.details[key]

    @test record("S1").representation == :finite_thermal
    @test record("S1").site_key == "-27.0,151.0"
    @test record("S1").source_ref == "isp2024:generator:S1|duid:S1"
    @test detail("S1").unknown_parameters == [:co2, :pmin]
    # Units without curated coordinates share their station as the site.
    @test record("P1").site_key == record("P2").site_key == "isp2024:station:Pair"
    @test record("P1").representation == :finite_thermal
    @test record("Z1").site_key == "isp2024:station:Zero"
    @test record("Lake").unit_count == 2
    @test record("Lake").source_ref == "isp2024:generator:Lake|duid:L1+L2"
    @test detail("Lake").basis == :non_thermal

    permuted = evidence_for(rows[end:-1:1, :], [:co2, :pmin])
    @test isequal(permuted.unit_evidence, evidence)
    @test isequal(permuted.details, result.details)
end

@testset "2024 ISP public builder matches published Core capacity (opt-in)" begin
    input_root = get(ENV, "PARSEISP_2024_INPUT_ROOT", "")
    run_integration = get(ENV, "PARSEISP_RUN_BUILDER_2024_INTEGRATION", "") == "1"
    if isempty(input_root) || !run_integration
        @test_skip "Set PARSEISP_2024_INPUT_ROOT to a directory holding the released 2024 ISP downloads. Set PARSEISP_RUN_BUILDER_2024_INTEGRATION=1 to run this builder check against them. `build_pipeline` writes derived files under that root even when `download_from_AEMO=false`. Point it at a disposable copy unless writing into the shared cache is acceptable."
    else
        output_root = mktempdir()
        ParseISP.build_datasets(
            edition = ISP24(),
            downloadpath = input_root,
            poe = [10, 50],
            reftrace = [4006, 2017],
            scenarios = [2],
            years = [2030],
            output_root = output_root,
            write_csv = true,
            write_arrow = false,
            download_from_AEMO = false,
        )
        generators = CSV.read(joinpath(output_root, "Generator.csv"), DataFrame)
        wind_vic = only(generators.id_gen[generators.name .== "WIND_VIC"])
        for target_reftrace in (4006, 2017)
            schedule_root =
                joinpath(output_root, "ODP", "ref$(target_reftrace)", "schedule-2030")
            capacity =
                CSV.read(joinpath(schedule_root, "Generator_capacity_sched.csv"), DataFrame)
            wind_vic_capacity = sort(capacity[capacity.id_gen .== wind_vic, :], :date)
            # 2024 ISP Step Change Core workbook, `Capacity` sheet, CDP14 VIC: Wind (row
            # 2434) is 9,059.29 MW in both 2029-30 and 2030-31; Offshore wind (row 2433)
            # is 0 MW and 1,000 MW.
            @test DateTime.(wind_vic_capacity.date) ==
                  [DateTime(2030, 1, 1), DateTime(2030, 7, 1)]
            @test wind_vic_capacity.value ≈ [9059.285677380001, 9059.285677380001 + 1000]

            pmax = CSV.read(joinpath(schedule_root, "Generator_pmax_sched.csv"), DataFrame)
            wind_vic_pmax = pmax[pmax.id_gen .== wind_vic, :]
            # Availability never exceeds the installed capacity of its financial year.
            fy_capacity = [
                DateTime(date) < DateTime(2030, 7, 1) ? first(wind_vic_capacity.value) :
                last(wind_vic_capacity.value) for date in wind_vic_pmax.date
            ]
            @test all(wind_vic_pmax.value .<= fy_capacity .+ 1e-6)
            for target_poe in (10, 50)
                @test isfile(
                    joinpath(schedule_root, "Demand_load_poe$(target_poe)_sched.csv"),
                )
            end
        end
    end
end

@testset "2024 ISP wind and solar pieces follow their PLEXOS units' traces and retirements" begin
    # Rows mirror the 2024 IASR `Retirement` sheet: generator name, DUID, closure year.
    retirement_rows = DataFrame(
        name = [
            "Warwick Solar Farm",
            "Warwick Solar Farm",
            "Kiata Wind Farm",
            "Bungala one Solar Farm",
            "Limondale Solar Farm 1",
            "Port Augusta Renewable Energy Park - Solar",
            "Bayswater",
        ],
        duid = [
            "WARWSF1",
            "WARWSF2",
            "KiataWF1",
            "BNGSF1",
            "LIMOSF11_x000D_\n",
            missing,
            "BW01",
        ],
        closure = [2046, 2045, 2042, 2044, 2050, 2047, 2033],
    )
    units = ParseISP._isp2024_vre_plexos_units(
        [
            "Warwick Solar Farm",
            "Kiata Wind Farm",
            "Bungala One Solar Farm",
            "Limondale Solar Farm 1",
            "Port Augusta Renewable Energy Park - Solar",
        ],
        retirement_rows,
    )
    # Names match without case; IDs resolve to the PLEXOS unit names; Bayswater is not VRE.
    @test units == Dict(
        "WARWSF1" => "Warwick Solar Farm",
        "WARWSF2" => "Warwick Solar Farm",
        "KIATAWF1" => "Kiata Wind Farm",
        "BNGSF1" => "Bungala One Solar Farm",
        "LIMOSF11" => "Limondale Solar Farm 1",
        "PAREPS1" => "Port Augusta Renewable Energy Park - Solar",
    )

    unit_dates = DataFrame(
        :scenario_id => [2, 2, 2],
        Symbol("IASR ID") => ["WARWSF1", "WARWSF2", "KIATAWF1"],
        :date => Date.([2046, 2045, 2042], 7, 1),
    )
    stations = DataFrame(station = ["Warwick Solar Farm", "Kiata Wind Farm"])
    piece_by_unit, pieces = ParseISP._isp2024_vre_station_pieces(
        stations,
        filter(pair -> last(pair) in stations.station, units),
        Dict(
            "WARWSF1" => "Warwick_One_SAT",
            "WARWSF2" => "Warwick_Two_SAT",
            "KIATAWF1" => "KIATAWF1",
        ),
    )
    # Warwick's two units name two traces, so it splits into one piece per trace.
    @test pieces.asset_key == ["Warwick_One_SAT", "Warwick_Two_SAT", "Kiata Wind Farm"]
    @test pieces.trace_key == ["Warwick_One_SAT", "Warwick_Two_SAT", "KIATAWF1"]
    retirements = ParseISP._isp2024_asset_retirements(piece_by_unit, unit_dates)
    @test retirements."IASR ID" == ["Kiata Wind Farm", "Warwick_One_SAT", "Warwick_Two_SAT"]
    @test retirements.date == Date.([2042, 2046, 2045], 7, 1)
end

@testset "2024 ISP generator commissioning follows PLEXOS Units start dates" begin
    # Each object: (name, Units records as (date_from, value)). "Twin" is one object with
    # 2 units.
    objects = [
        ("Kurri Kurri 1", [("2024-12-31", 1), ("2064-07-01", 0)]),
        ("Kurri Kurri 2", [("2024-12-31", 1), ("2064-07-01", 0)]),
        ("Twin", [("2030-07-01", 2)]),
        ("Old", [("1970-01-01", 1)]),
    ]
    # The PLEXOS reader scans one tag per line, as in the released XML.
    record(table, fields...) = join(
        [
            "<$table>";
            ["<$k>$v</$k>" for (k, v) in fields];
            "</$table>"
        ],
        "\n",
    )
    lines = ["<model>", record("t_property", "property_id" => 51, "name" => "Units")]
    data_id = 1000
    for (id, (name, records)) in enumerate(objects)
        push!(
            lines,
            record("t_object", "object_id" => id, "class_id" => 2, "name" => name),
            record(
                "t_membership",
                "parent_class_id" => 1,
                "child_class_id" => 2,
                "child_object_id" => id,
                "membership_id" => 100 + id,
            ),
        )
        for (date, value) in records
            data_id += 1
            push!(
                lines,
                record(
                    "t_data",
                    "data_id" => data_id,
                    "membership_id" => 100 + id,
                    "property_id" => 51,
                    "value" => value,
                ),
                record("t_date_from", "data_id" => data_id, "date" => date),
            )
        end
    end
    model = join([lines; "</model>"], "\n")
    generator_stations = DataFrame(
        :unit => ["Kurri Kurri 1", "Kurri Kurri 2", "Twin", "Old"],
        Symbol("Commissioning date") => [
            DateTime(2024, 12, 1),
            DateTime(2024, 12, 1),
            missing,
            DateTime(1975, 1, 1),
        ],
    )
    mktempdir() do root
        for scenario in keys(ParseISP.ISP24_SCENARIO_NAME_BY_ID)
            path = ParseISP._isp_model_path(root, ISP24(), scenario)
            mkpath(dirname(path))
            write(path, model)
        end
        events =
            ParseISP._build_isp2024_generator_commissioning_events(generator_stations, root)
        commission = events[(events.event .== :commission) .& (events.scenario .== 2), :]
        # PLEXOS dates replace the IASR date; Old commissioned before 2020 gets no event.
        @test commission.asset_key == ["Kurri Kurri 1", "Kurri Kurri 2", "Twin"]
        @test commission.date == DateTime.([2024, 2024, 2030], [12, 12, 7], [31, 31, 1])
        @test commission.value == [1, 1, 2]
    end
end


@testset "2024 model retirements give each unit its exact PLEXOS date" begin
    # Released Step Change records as (name, Max Capacity MW, date Units fall to 0).
    objects = [
        [("ER0$i", 720, "2025-08-19") for i = 1:4]
        ("QPS1", 29, "2053-07-01")
        ("QPS2", 24, "2054-07-01")
        ("QPS3", 29, "2054-07-01")
        ("QPS4", 24, "2055-07-01")
        ("QPS5", 128, "2044-07-01")
    ]
    record(table, fields...) = join(
        [
            "<$table>";
            ["<$k>$v</$k>" for (k, v) in fields];
            "</$table>"
        ],
        "\n",
    )
    lines = [
        "<model>",
        record("t_property", "property_id" => 46, "name" => "Units"),
        record("t_property", "property_id" => 47, "name" => "Max Capacity"),
    ]
    data_id = 0
    for (id, (name, capacity, retired)) in enumerate(objects)
        push!(
            lines,
            record("t_object", "object_id" => id, "class_id" => 2, "name" => name),
            record(
                "t_membership",
                "parent_class_id" => 1,
                "child_class_id" => 2,
                "child_object_id" => id,
                "membership_id" => 100 + id,
            ),
        )
        for (property, value, date) in
            ((47, capacity, nothing), (46, 1, nothing), (46, 0, retired))
            data_id += 1
            push!(
                lines,
                record(
                    "t_data",
                    "data_id" => data_id,
                    "membership_id" => 100 + id,
                    "property_id" => property,
                    "value" => value,
                ),
            )
            date === nothing ||
                push!(lines, record("t_date_from", "data_id" => data_id, "date" => date))
        end
    end
    # Capacity-only objects as (name, records of (property, value, date_from)).
    for (id, (name, records)) in enumerate([
        ("MP2", [(47, 660, nothing), (47, 690, "2027-07-01")]),
        ("Engines", [(47, 1.15, nothing), (46, 18, nothing)]),
        ("Late", [(47, 375, "2024-12-01")]),
    ])
        object_id = 50 + id
        push!(
            lines,
            record("t_object", "object_id" => object_id, "class_id" => 2, "name" => name),
            record(
                "t_membership",
                "parent_class_id" => 1,
                "child_class_id" => 2,
                "child_object_id" => object_id,
                "membership_id" => 100 + object_id,
            ),
        )
        for (property, value, date) in records
            data_id += 1
            push!(
                lines,
                record(
                    "t_data",
                    "data_id" => data_id,
                    "membership_id" => 100 + object_id,
                    "property_id" => property,
                    "value" => value,
                ),
            )
            date === nothing ||
                push!(lines, record("t_date_from", "data_id" => data_id, "date" => date))
        end
    end
    root = mktempdir()
    path = ParseISP._isp_model_path(root, ISP24(), 2)
    mkpath(dirname(path))
    write(path, join([lines; "</model>"], "\n"))
    units = ["QPS$i" for i = 1:5]
    generators = DataFrame(
        asset_key = [["ER0$i" for i = 1:4]; units],
        name = [fill("Eraring", 4); fill("Quarantine", 5)],
        fuel = [fill("Coal", 4); fill("Natural Gas", 5)],
    )
    iasr = DataFrame(
        Generator = [fill("Eraring", 4); fill("Quarantine", 5)],
        DUID = [["ER0$i" for i = 1:4]; units],
        RETIRE = DateTime.([fill(2025, 4); 2053; 2054; 2054; 2055; 2044]),
    )
    retired =
        ParseISP._build_isp2024_generator_retirement_events(root, generators, iasr, [2])
    # QPS1 to QPS4 retire after the schedule ends on 2052-07-01.
    @test collect(zip(retired.asset_key, retired.date, retired.value)) == [
        [("ER0$i", DateTime(2025, 8, 19), 0) for i = 1:4]
        ("QPS5", DateTime(2044, 7, 1), 0)
    ]

    capacity = ParseISP._isp_generator_unit_capacity(
        root,
        ISP24(),
        Set(["QPS5", "MP2", "Engines", "Late"]),
        [1, 2],
        DateTime(2024, 7, 1),
        DateTime(2052, 7, 1),
    )
    # A unit that starts after the schedule start takes its first record.
    @test capacity.static ==
          Dict("QPS5" => 128.0, "MP2" => 660.0, "Engines" => 18 * 1.15, "Late" => 375.0)
    @test capacity.unit_count["Engines"] == 18
    @test collect(
        zip(capacity.events.asset_key, capacity.events.scenario, capacity.events.value),
    ) == [("MP2", 1, 690.0), ("MP2", 2, 690.0)]
    @test all(==(DateTime(2027, 7, 1)), capacity.events.date)

end

@testset "2024 named seasonal reader preserves the complete five-section source layout" begin
    sections = (
        (:seasonal_ratings_existing_generators, 450),
        (:seasonal_ratings_committed_generators, 35),
        (:seasonal_ratings_anticipated_projects, 16),
        (:seasonal_ratings_existing_committed_and_anticipated_batteries, 54),
        (:seasonal_ratings_additional_projects, 13),
    )
    tables = Dict{Symbol,NamedTuple}()
    for (section, rows) in sections
        raw = fill!(Matrix{Any}(undef, rows + 2, 33), missing)
        raw[1, 1:3] = ["Generator", "DUID", "Region"]
        for (column, label) in ((4, "Summer Peak"), (14, "Summer Typical"), (24, "Winter"))
            raw[1, column] = label
            for offset = 0:9
                raw[2, column+offset] =
                    column == 24 ? 2023 + offset : "$(2023 + offset)-$(24 + offset)"
            end
        end
        for row = 3:(rows+2)
            raw[row, 1:3] = ["$(section)-$(row)", "$(section)-$(row)", "NSW"]
            raw[row, 4:33] .= 100.0
        end
        if section == :seasonal_ratings_existing_generators
            # The released rows482:483 share WATERLWF; they must both survive decoding.
            raw[442:443, 1] .= "Waterloo Wind Farm"
            raw[442:443, 2] .= "WATERLWF"
            raw[442:443, 3] .= "SA"
            raw[442:443, 4] = [0.0, 9.0]
        elseif section == :seasonal_ratings_committed_generators
            # B499:C499 retain the station's asterisk and its published project DUID.
            raw[5, 1:3] = ["Tallawarra B*", "Tallawarra B", "NSW"]
            raw[5, 4] = 318.0
            raw[5, 24:25] = [0.0, 320.0]
        end
        tables[section] = (cells = raw,)
    end
    decoded =
        ParseISP.read_isp2024_named_seasonal_ratings(ParseISP.ISP2024InputsWorkbook(tables))
    @test nrow(decoded) == 17040
    @test Set(decoded.source_section) == Set(first.(sections))
    waterloo = filter(
        row ->
            row.asset_key == "WATERLWF" && row.state == :peak && row.rating_year == 2023,
        decoded,
    )
    @test waterloo.source_row == [482, 483]
    @test waterloo.rating_mw == [0.0, 9.0]
    tallawarra_b = filter(:asset_key => ==("Tallawarra B"), decoded)
    @test unique(tallawarra_b.station) == ["Tallawarra B*"]
    @test unique(tallawarra_b.source_row) == [499]
    @test filter(:state=>==(:winter), tallawarra_b).rating_mw[1:2] == [0.0, 320.0]
end

@testset "2024 source station ratings retain represented units and persistent limits" begin
    # Tallawarra F199/P199/AA199:405/415/425 MW; its existing represented count is2.
    raw = DataFrame(
        asset_key = fill("TALWA1", 3),
        station = "Tallawarra",
        region = "NSW",
        rating_year = [2024, 2024, 2025],
        state = [:peak, :summer, :winter],
        rating_mw = [405.0, 415.0, 425.0],
        source_row = 199,
    )
    # The 210 MW nameplate sits below the 212.5 MW winter rating, as AEMO publishes for
    # several stations.
    generators = DataFrame(
        output_order = [1],
        asset_key = ["Tallawarra"],
        n = [2],
        pmax = [210.0],
        capacity = [210.0],
    )
    ratings = ParseISP.normalize_isp2024_generator_seasonal_ratings(
        raw,
        generators,
        Dict("Tallawarra" => "Tallawarra"),
    )
    @test ratings.rating_mw == [202.5, 207.5, 212.5]
    slices = DataFrame(
        date = [
            DateTime(2024, 11, 1),
            DateTime(2025, 3, 1),
            DateTime(2025, 4, 1),
            DateTime(2025, 11, 1),
        ],
        nem_region = "NSW",
        state = [:summer, :peak, :winter, :summer],
    )
    events = ParseISP.build_isp2024_generator_seasonal_pmax_events(
        generators,
        ratings,
        slices,
        [1],
        DateTime(2025, 2, 28),
        DateTime(2025, 6, 30),
    )
    @test events.date == [DateTime(2025, 2, 28), DateTime(2025, 3, 1), DateTime(2025, 4, 1)]
    @test events.value == [207.5, 202.5, 212.5]
    @test (generators.n, generators.capacity) == ([2], [210.0])
    # FY2024-25 has Summer Peak 202.5 and Summer Typical 207.5; Winter 2025 belongs to FY2025-26.
    ParseISP._current_seasonal_pmax!(
        generators,
        ParseISP._seasonal_rating_indexes(ratings),
        2024,
    )
    @test generators.pmax == [207.5]
    # A unit not yet built keeps its nameplate `pmax`; its schedule carries the rating.
    unbuilt = copy(generators)
    unbuilt.n .= 0
    unbuilt.pmax .= 210.0
    ParseISP._current_seasonal_pmax!(
        unbuilt,
        ParseISP._seasonal_rating_indexes(ratings),
        2024,
    )
    @test unbuilt.pmax == [210.0]
end

@testset "2024 candidate rating uses IASR nominal MW once" begin
    # Seasonal ratings C13:E13 and Maximum capacity AE9 give the49 MW small-GT archetype.
    raw = Any[
        "Generator type" "Summer Peak" "Summer Typical" "Winter";
        "OCGT (small GT)" 97.70174600867814 100.0 100.0
    ]
    source = ParseISP.ISP2024InputsWorkbook(
        Dict{Symbol,NamedTuple}(
            :seasonal_ratings_new_generation_technologies => (cells = raw,),
        ),
    )
    factors = ParseISP.read_isp2024_technology_seasonal_ratings(source)
    generators = DataFrame(output_order = [1], asset_key = ["THERMAL"], capacity = [49.0])
    candidates = DataFrame(
        asset_key = ["THERMAL"],
        technology = ["OCGT (small GT)"],
        unit_size_mw = [49.0],
        region = ["NSW"],
    )
    slices = DataFrame(
        date = [DateTime(2025, 11, 1), DateTime(2026, 1, 1), DateTime(2026, 4, 1)],
        nem_region = "NSW",
        state = [:summer, :peak, :winter],
    )
    events = ParseISP._thermal_candidate_seasonal_pmax_events(
        generators,
        candidates,
        factors,
        slices,
        [1],
        DateTime(2025, 11, 1),
        DateTime(2026, 4, 1),
        [DateTime(2026, 7, 1)],
    )
    @test events.value ≈ [49.0, 47.87385554425229, 49.0]
end
