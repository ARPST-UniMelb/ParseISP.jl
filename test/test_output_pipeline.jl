using Arrow
using CSV
using DataFrames
using Dates
using Test

isdefined(@__MODULE__, :normalised_pipeline_fixture) ||
    include(joinpath(@__DIR__, "support", "normalised_pipeline_fixture.jl"))

@testset "Line and demand projection retain the final half-hour" begin
    fixture = normalised_pipeline_fixture()
    window = fixture.window
    line_events = ParseISP.build_line_capacity_schedule_events(
        ["L1"],
        [1],
        window.dstart,
        window.dend,
        (key, scenario) -> (fixture.line_initial, fixture.line_history),
    )
    varying = ParseISP.ParseISPtimeVarying()
    ParseISP.append_line_capacity_events!(
        varying.line_fwcap,
        varying.line_rvcap,
        varying.line_n_tl,
        varying.line_n_cir,
        Dict("L1" => 8),
        line_events,
    )
    @test collect(
        zip(varying.line_fwcap.id_lin, varying.line_fwcap.date, varying.line_fwcap.value),
    ) == [(8, window.dstart, 120.0), (8, window.dend, 150.0)]
    @test collect(
        zip(varying.line_rvcap.id_lin, varying.line_rvcap.date, varying.line_rvcap.value),
    ) == [(8, window.dstart, 90.0), (8, window.dend, 110.0)]
    @test collect(zip(varying.line_n_tl.date, varying.line_n_tl.value)) ==
          [(window.dstart, 1), (window.dend, 2)]
    @test collect(zip(varying.line_n_cir.date, varying.line_n_cir.value)) ==
          [(window.dstart, 2), (window.dend, 4)]
    @test_throws "without a capacity change" ParseISP.build_line_capacity_schedule_events(
        ["L1"],
        [1],
        window.dstart,
        window.dend,
        (key, scenario) -> (
            fixture.line_initial,
            [(date = window.dend, value = merge(fixture.line_initial, (n_tl = 2,)))],
        ),
    )

    for (tstep, dend, expected) in (
        (30, window.dend, vcat(repeat([10.0, 30.0], 24), repeat([20.0, 40.0], 24))),
        (60, DateTime(2028, 7, 1, 23), vcat(fill(20.0, 24), fill(30.0, 24))),
    )
        problem = ParseISP.build_problem_rows_range(
            window.dstart,
            dend,
            [1],
            Dict(1 => "Synthetic");
            tstep,
        )
        target = ParseISP.ParseISPtimeVarying().dem_load
        ParseISP.populate_demand_load_schedule!(
            target,
            problem,
            fixture.demand,
            fixture.profiles;
            reference_year = 2000,
            poe = 10,
            tstep,
        )
        @test target.value == expected
        @test target.date == collect(window.dstart:Minute(tstep):dend)
    end
end

function _output_pipeline_row(columns; strings = (), bools = (), ints = (), kwargs...)
    values = Dict{Symbol,Any}(column => 0.0 for column in columns)
    foreach(column -> values[column] = "", strings)
    foreach(column -> values[column] = false, bools)
    foreach(column -> values[column] = 1, ints)
    for (column, value) in kwargs
        values[column] = value
    end
    return DataFrame([column => [values[column]] for column in columns])
end

@testset "2026 Generator identity rows and ID order" begin
    canonical = DataFrame(
        asset_key = ["Z_FIXED", "A_CANDIDATE", "M_STORAGE"],
        source_section = [:named_asset, :new_entrant_asset, :named_asset],
        name = ["Fixed Generator", "Candidate Generator", "Storage"],
        fuel = ["Gas", "Gas", "Storage"],
        technology = ["Coal", "OCGT", "Battery storage"],
        subregion = ["NQ", "NQ", "NQ"],
        asset_role = [:exogenous, :exogenous, :optimisable],
        investment = [false, true, false],
    )
    bus_rows = DataFrame(name = ["NQ"], output_order = [1])
    bus_ids = Dict("NQ" => 1)
    derived = DataFrame(
        output_order = [1, 2],
        asset_key = ["LSPV_NQ", "Z_FIXED"],
        name = ["Aggregate", "Fixed Generator"],
        tech = ["Solar", "Coal"],
        type = ["PV", "Coal"],
        fuel = ["Solar", "Gas"],
        investment = [false, false],
        id_bus = [1, 1],
    )
    identity_rows =
        ParseISP._isp2026_generator_identity_rows(canonical, derived, bus_rows, bus_ids)
    # A derived row that names a canonical key differently must fail rather than keep two
    # identities under one key.
    incompatible = copy(derived)
    incompatible[2, :name] = "Different Generator"
    @test_throws ArgumentError ParseISP._isp2026_generator_identity_rows(
        canonical,
        incompatible,
        bus_rows,
        bus_ids,
    )

    # IASR keys come first in static order (existing, then new entrants); the derived
    # aggregate follows them although it sorts before the candidate.
    ids(rows, emitted) = (
        registry = ParseISP.StaticIDRegistry(ISP26());
        emitted_ids = ParseISP._persistent_static_ids!(
            registry,
            :generator,
            (
                rows = DataFrame(output_order = eachindex(emitted), asset_key = emitted),
                identity_rows = rows,
            ),
            bus_rows,
            bus_ids,
        );
        (registry.ids[:generator], emitted_ids)
    )
    @test ids(identity_rows, ["LSPV_NQ"]) ==
          (["Z_FIXED", "A_CANDIDATE", "LSPV_NQ"], Dict("LSPV_NQ" => 3))
    # A new derived key, such as a REZ piece, never moves an IASR key's ID.
    rez_row = merge(
        identity_rows[identity_rows.asset_key .== "LSPV_NQ", :][1, :],
        (asset_key = "LSPV_N1", name = "LSPV_N1"),
    )
    @test ids(vcat(identity_rows, DataFrame([rez_row])), ["A_CANDIDATE"]) ==
          (["Z_FIXED", "A_CANDIDATE", "LSPV_NQ", "LSPV_N1"], Dict("A_CANDIDATE" => 2))
    @test_throws ArgumentError ids(identity_rows, ["UNLISTED"])

    normalised_canonical = DataFrame(
        asset_key = ["NQ OCGT Large"],
        name = ["NQ OCGT Large"],
        fuel = ["Gas"],
        technology = ["OCGT (large GT)"],
        subregion = ["NQ"],
        investment = [true],
    )
    normalised_derived = DataFrame(
        asset_key = ["NQ OCGT Large"],
        name = ["NQ OCGT Large"],
        tech = ["OCGT"],
        type = ["OCGT (large GT)"],
        fuel = ["Gas"],
        investment = [true],
        id_bus = [1],
    )
    @test ParseISP._isp2026_generator_identity_rows(
        normalised_canonical,
        normalised_derived,
        bus_rows,
        bus_ids,
    ).tech == ["OCGT"]
end

@testset "Static ID keys do not depend on which candidates a build emits" begin
    bus_rows = DataFrame(name = ["A", "B"], output_order = [1, 2])
    bus_ids = Dict("A" => 1, "B" => 2)
    row(key, bus; investment = true) = (
        asset_key = key,
        name = key,
        tech = "BESS",
        type = "SHALLOW",
        investment,
        id_bus = bus,
    )
    universe = DataFrame([
        row("B_2H", 2),
        row("A_4H", 1),
        row("A_2H", 1),
        row("STORAGE_BESS_2H_A", 1),
    ])
    identity_keys(emitted...) = (
        rows = DataFrame([row("NAMED", 2; investment = false), emitted...]);
        registry = ParseISP.StaticIDRegistry(ISP26());
        ParseISP._persistent_static_ids!(
            registry,
            :ess,
            (
                rows = insertcols(rows, :output_order => 1:nrow(rows)),
                identity_rows = ParseISP._static_identity_rows(rows, universe),
            ),
            bus_rows,
            bus_ids,
        );
        registry.ids[:ess]
    )
    # Existing assets first, then candidates by Bus order and name, then the derived aggregate.
    @test identity_keys(row("A_4H", 1)) ==
          identity_keys(row("A_2H", 1), row("B_2H", 2)) ==
          ["NAMED", "A_2H", "A_4H", "B_2H", "STORAGE_BESS_2H_A"]
end

@testset "stacked Generator identity is a separate projection" begin
    identity_rows = DataFrame(
        asset_key = ["Callide B unit 2", "Callide B unit 1", "Callide B"],
        name = ["Callide B unit 2", "Callide B unit 1", "Callide B units"],
        tech = "Coal",
        type = "Coal",
        fuel = "Coal",
        investment = false,
        id_bus = 1,
    )
    projection_rows = DataFrame(output_order = [1], asset_key = ["Callide B"])
    registry = ParseISP.StaticIDRegistry(ISP26())
    generator_ids = ParseISP._persistent_static_ids!(
        registry,
        :generator,
        (rows = projection_rows, identity_rows),
        DataFrame(name = ["CQ"], output_order = [1]),
        Dict("CQ" => 1),
    )

    @test registry.ids[:generator] == ["Callide B unit 1", "Callide B unit 2", "Callide B"]
    @test generator_ids == Dict("Callide B" => 3)

    stacked_events = ParseISP._empty_identity_events()
    push!(
        stacked_events,
        ParseISP._identity_event(1, "Callide B", 1, DateTime(2030, 7, 1), 2, :commission),
    )
    varying = ParseISP.ParseISPtimeVarying()
    ParseISP.append_generator_n_events!(
        varying.gen_n,
        stacked_events,
        generator_ids,
        Set([1]),
    )
    @test varying.gen_n.id_gen == [3]
end

function _output_pipeline_line(order, key, capacity; investment = false)
    return _output_pipeline_row(
        ParseISP._LINE_OUTPUT_COLUMNS;
        strings = (
            :line_key,
            :name,
            :alias,
            :tech,
            :bus_from,
            :bus_to,
            :latitude,
            :longitude,
        ),
        bools = (:investment, :active, :contingency),
        ints = (:output_order, :segments, :n),
        output_order = order,
        line_key = key,
        name = key,
        alias = key,
        tech = "AC",
        bus_from = "B1",
        bus_to = "B2",
        capacity_mw = capacity,
        rvcap_mw = capacity,
        fwcap_mw = capacity,
        investment,
        active = true,
        voltage_kv = 220.0,
        segments = 1,
        n = 1,
    )
end

@testset "static output pipeline integration" begin
    static_tables = (
        bus = DataFrame(
            output_order = [1, 2],
            name = ["B1", "B2"],
            alias = ["B1", "B2"],
            active = [true, true],
            latitude = [1.0, 2.0],
            longitude = [10.0, 20.0],
            id_area = [1, 2],
            ref = [true, false],
            source_row = [1, 2],
        ),
        demand = DataFrame(
            output_order = [1],
            name = ["D1"],
            bus_name = ["B1"],
            load_mw = [10.0],
            active = [true],
            controllable = [true],
            voll_per_mwh = [30000.0],
            price_cap_per_mwh = [23200.0],
            contingency = [true],
            icl = [false],
            source_row = [3],
        ),
        network = (
            lines = _output_pipeline_line(1, "L1", 100.0),
            investments = _output_pipeline_line(2, "AUG1", 50.0; investment = true),
        ),
        generator = (
            rows = _output_pipeline_row(
                ParseISP._GENERATOR_NORMALIZED_COLUMNS;
                strings = (:asset_key, :name, :alias, :fuel, :tech, :type),
                bools = (:investment, :active, :ffr, :pfr, :res2, :res3, :contingency),
                ints = (:output_order, :id_bus, :n),
                asset_key = "G1",
                name = "G1",
                alias = "G1",
                fuel = "Solar",
                fuel_backup = String[],
                tech = "SAT",
                type = "Solar",
                active = true,
                capacity = 100.0,
                id_bus = 1,
                pmax = 100.0,
                n = 3,
                fom_per_kw_year = 3.5,
            ),
        ),
        storage = (
            rows = _output_pipeline_row(
                ParseISP._ESS_NORMALIZED_COLUMNS;
                strings = (:asset_key, :name, :alias, :tech, :type),
                bools = (:investment, :active, :ffr, :pfr, :res2, :res3, :contingency),
                ints = (:output_order, :id_bus, :n),
                asset_key = "E1",
                name = "E1",
                alias = "E1",
                tech = "BESS",
                type = "SHALLOW",
                active = true,
                capacity = 50.0,
                id_bus = 2,
                emax = 100.0,
                pmax = 50.0,
                lmax = 50.0,
            ),
        ),
        der = (
            dsp_rows = DataFrame(
                output_order = [1],
                band_key = ["DSP_BAND1"],
                cost_red_per_mwh = [1.0],
            ),
            dsp_buses = ["B1"],
            ev_rows = DataFrame(
                output_order = [1],
                bus_name = ["B1"],
                name = ["D1_EV"],
                cost_red_per_mwh = [1.0],
                source_row = [4],
            ),
        ),
    )

    ts = ParseISP.ParseISPtimeStatic()
    registry = ParseISP.StaticIDRegistry(ISP26())
    artifacts = ParseISP.populate_static_outputs!(ts, static_tables; id_registry = registry)

    @test artifacts.line_ids == Dict("L1" => 1, "AUG1" => 2)

    @test ParseISP.validate_static_outputs(ts) === nothing
    @test ts.gen.capacity == [100.0]
    @test ts.gen.n == [3]
    # $3.50/kW/year is $3500/MW/year, independent of the fleet count.
    @test ts.gen.cfom == [3500.0]
    investment = deepcopy(ts)
    investment.gen.n .= 0
    investment.gen.investment .= true
    @test ParseISP.validate_static_outputs(investment) === nothing
    # A non-finite capacity, a negative count, a broken foreign key, or a repeated Bus must
    # fail rather than write an invalid static table.
    for change in (
        ts -> (ts.gen.capacity[1] = Inf),
        ts -> (ts.gen.n[1] = -1),
        ts -> (ts.gen.id_bus[1] = 999),
        ts -> (ts.der.id_dem[1] = 999),
        ts -> (ts.bus = vcat(ts.bus, ts.bus[1:1, :])),
    )
        invalid = deepcopy(ts)
        change(invalid)
        @test_throws ArgumentError ParseISP.validate_static_outputs(invalid)
    end

    fixture = normalised_pipeline_fixture()
    grouping_rows = fixture.generator_rows[[1, 2, 4], :]
    grouping_evidence = ParseISP._generator_unit_evidence_frame(
        eachrow(fixture.unit_evidence[[1, 2, 4], :]),
    )
    grouping_evidence.representation .= :finite_thermal
    materialise(request, registry) = ParseISP._materialize_isp_static(
        (
            static_tables = merge(
                static_tables,
                (generator = (rows = grouping_rows, unit_evidence = grouping_evidence),),
            ),
            histories = (
                generator_pmax_events = ParseISP._empty_identity_events(Float64),
                generator_initial_n = Dict("A" => 1, "B" => 1, "D" => 1),
            ),
            edition_inputs = (;),
            context = (edition = ISP24(), static_id_registry = registry),
            supplemental = (;),
        ),
        request,
    )
    ungrouped_registry, grouped_registry =
        ParseISP.StaticIDRegistry(ISP24()), ParseISP.StaticIDRegistry(ISP24())
    ungrouped = materialise((;), ungrouped_registry)
    grouped = materialise((generator_grouping = :identical,), grouped_registry)
    # Both modes allocate the group key, so every row both modes emit gets the same ID.
    @test ungrouped_registry.ids == grouped_registry.ids
    @test ungrouped.ts.gen.id_gen == [1, 2, 3]
    @test grouped.ts.gen.name == ["A;B", "D"]
    @test grouped.ts.gen.id_gen == [4, 3]
    @test grouped.ts.gen.n == [2, 1]
    @test grouped.ts.gen.capacity == [100.0, 90.0]
    @test grouped.artifacts.generator_ids ==
          Dict("group:identical-finite-thermal-v1:A|B" => 4, "D" => 3)
    for table in (:bus, :dem, :line, :ess, :der)
        @test isequal(getfield(grouped.ts, table), getfield(ungrouped.ts, table))
    end

    # Rows keep the static sort order while IDs put IASR keys before derived keys.
    id_order_rows =
        vcat(copy(static_tables.generator.rows), copy(static_tables.generator.rows))
    id_order_rows[1, :asset_key] = "LSPV_B1"
    id_order_rows[1, :alias] = "LSPV_B1"
    id_order_rows[2, :asset_key] = "G2"
    id_order_rows[2, :name] = "G2"
    id_order_rows[2, :alias] = "G2"
    id_order_rows[2, :output_order] = 2
    id_order_inputs = merge(static_tables, (generator = (rows = id_order_rows,),))
    id_order_static = ParseISP.ParseISPtimeStatic()
    ParseISP.populate_static_outputs!(
        id_order_static,
        id_order_inputs;
        id_registry = ParseISP.StaticIDRegistry(ISP26()),
    )
    @test id_order_static.gen.id_gen == [2, 1]
    @test id_order_static.gen.alias == ["LSPV_B1", "G2"]

    sparse = ParseISP.StaticIDRegistry(ISP26())
    for table in ParseISP.STATIC_ID_TABLES
        ParseISP.static_ids!(sparse, table, ["retired"])
    end
    bus_map = ParseISP.bus_output_ids(static_tables.bus, sparse)
    static_tables.generator.rows.id_bus .= bus_map["B1"]
    static_tables.storage.rows.id_bus .= bus_map["B2"]
    rebuilt = ParseISP.ParseISPtimeStatic()
    recovered =
        ParseISP.populate_static_outputs!(rebuilt, static_tables; id_registry = sparse)
    @test rebuilt.bus.id_bus == [2, 3]
    @test rebuilt.dem.id_dem == [2]
    @test rebuilt.line.id_lin == [3, 2]
    @test rebuilt.gen.id_gen == [2]
    @test rebuilt.ess.id_ess == [2]
    @test rebuilt.der.id_der == [2, 3]
    @test rebuilt.gen.id_bus == [2]
    @test rebuilt.ess.id_bus == [3]
    @test rebuilt.der.id_dem == [2, 2]
    static_tables.generator.rows.asset_key .= "G2"
    replaced = ParseISP.ParseISPtimeStatic()
    ParseISP.populate_static_outputs!(replaced, static_tables; id_registry = sparse)
    @test replaced.gen.id_gen == [3]
    static_tables.generator.rows.asset_key .= "G1"
    restored = ParseISP.ParseISPtimeStatic()
    ParseISP.populate_static_outputs!(restored, static_tables; id_registry = sparse)
    @test restored.gen.id_gen == [2]
end

function _dataset_writer_fixture(root; csv = true, arrow = false, overwrite = false)
    registry = ParseISP.StaticIDRegistry(ISP24())
    for namespace in ParseISP._static_id_tables(ISP24())
        ParseISP.static_ids!(registry, namespace, String[])
    end
    ts = ParseISP.ParseISPtimeStatic()
    bus_rows = DataFrame(
        output_order = [1],
        name = ["TEST"],
        alias = ["TEST"],
        active = [true],
        latitude = [-35.0],
        longitude = [149.0],
        id_area = [1],
        ref = [true],
    )
    ParseISP.populate_bus_output!(ts.bus, bus_rows, registry)
    generator_rows = normalised_pipeline_fixture().generator_rows
    ids = ParseISP.static_ids!(registry, :generator, generator_rows.asset_key)
    ParseISP.append_generator_output!(ts.gen, generator_rows; ids)
    tv = ParseISP.ParseISPtimeVarying()
    push!(tv.gen_n, (1, 1, 1, DateTime(2028, 1, 1), 1))
    push!(tv.gen_n, (2, 1, 1, DateTime(2028, 7, 1), 0))
    push!(tv.gen_capacity, (1, 1, 1, DateTime(2028, 1, 1), 100.0))
    push!(tv.gen_pmax, (1, 1, 1, DateTime(2028, 1, 1), 100.0))
    tables = ParseISP.resolve_output_selection([:Generator])
    request = (
        output_root = root,
        write_csv = csv,
        write_arrow = arrow,
        overwrite = overwrite,
        assets = [:Generator],
        effective_tables = tables,
        effective_poes = [10],
        reftrace = [2000],
        tstep = 30,
    )
    return (; ts, tv, request)
end

@testset "Selected outputs keep or replace existing files by overwrite" begin
    for (csv, arrow) in ((true, false), (false, true), (true, true), (false, false))
        mktempdir() do parent
            root = joinpath(parent, "dataset")
            fixture = _dataset_writer_fixture(root * "/"; csv, arrow)
            write_dataset(request = fixture.request) = ParseISP.write_time_data(
                fixture.ts,
                fixture.tv;
                varying_path = "ODP/ref2000/schedule-2028",
                output_root = request.output_root,
                varying_fields = request.effective_tables,
                write_csv = request.write_csv,
                write_arrow = request.write_arrow,
                overwrite = request.overwrite,
                poe = 10,
            )
            write_dataset()
            if !csv && !arrow
                @test !ispath(root)
                return
            end
            directory = joinpath(root, "ODP/ref2000/schedule-2028")
            path = joinpath(directory, "Generator_n_sched." * (csv ? "csv" : "arrow"))
            original = read(path)
            other_poe = joinpath(directory, "Demand_load_poe90_sched.csv")
            write(other_poe, "other POE")
            fixture.tv.gen_n.value[2] = 1
            write_dataset()
            @test read(path) == original
            write_dataset(merge(fixture.request, (overwrite = true,)))
            @test read(path) != original
            @test read(other_poe, String) == "other POE"
            window = (key = 2028,)
            @test ParseISP._isp_window_written(fixture.request, window)
            shared = setdiff(fixture.request.effective_tables, [:gen_pmax, :dem_load])
            cached =
                ParseISP._isp_read_schedule_files(fixture.request, shared, 2000, window)
            @test all(
                isequal(cached[field], getfield(fixture.tv, field)) for field in shared
            )
            rm(path)
            @test !ParseISP._isp_window_written(fixture.request, window)
        end
    end
end
@testset "Source and table selection excludes sources the build does not read" begin
    complete =
        ParseISP.resolve_output_selection(collect(ParseISP._isp_build_assets(ISP26())))
    @test Set(complete) == Set(fieldnames(ParseISP.ParseISPtimeVarying))
    request =
        (assets = [:Line], effective_tables = ParseISP.resolve_output_selection([:Line]))
    manifest = [
        ParseISP.ArchiveSourceManifestEntry(
            "synthetic",
            "synthetic-url",
            "zip/synthetic.zip",
            "",
            [
                "Traces/solar_2000/A_RefYear2000.csv",
                "Traces/demand_2000/A_RefYear_2000.csv",
                "Traces/hydro/inflow.csv",
                "Traces/timeslice/timeslice.csv",
                "model.xml",
                "Core/Step Change - Core.xlsx",
                "Sensitivities/Step Change - Additional Load.xlsx",
            ],
        ),
    ]
    selected = ParseISP._isp_selected_source_manifest(manifest, request)
    @test only(selected).files ==
          ["Traces/timeslice/timeslice.csv", "model.xml", "Core/Step Change - Core.xlsx"]
    cached_demand = [
        ParseISP.ArchiveSourceManifestEntry(
            "cached-demand",
            "synthetic-url",
            "zip/demand.zip",
            "Traces/2026 ISP Demand traces/NSW",
            ["Traces.parquet"],
        ),
    ]
    @test isempty(ParseISP._isp_selected_source_manifest(cached_demand, request))
    demand_request = (
        assets = [:Demand],
        effective_tables = ParseISP.resolve_output_selection([:Demand]),
    )
    @test length(ParseISP._isp_selected_source_manifest(cached_demand, demand_request)) == 1
    regional_demand = [
        ParseISP.ArchiveSourceManifestEntry(
            "regional-demand",
            "synthetic-url",
            "zip/Traces/ISP_Demand_Traces_NSW_Step_Change_POE10.zip",
            "Traces",
            [
                "NSW_RefYear_2003_STEP_CHANGE_POE10_EVVPP.csv",
                "NSW_RefYear_2003_STEP_CHANGE_POE10_ICL.csv",
                "NSW_RefYear_2003_STEP_CHANGE_POE10_OPSO.csv",
            ],
        ),
        ParseISP.ArchiveSourceManifestEntry(
            "regional-demand-poe50",
            "synthetic-url",
            "zip/Traces/ISP_Demand_Traces_NSW_Step_Change_POE50.zip",
            "Traces",
            [
                "NSW_RefYear_2011_STEP_CHANGE_POE50_EV.csv",
                "NSW_RefYear_2012_STEP_CHANGE_POE50_EV.csv",
            ],
        ),
    ]
    @test isempty(ParseISP._isp_selected_source_manifest(regional_demand, request))
    @test only(ParseISP._isp_selected_source_manifest(regional_demand, demand_request)).files ==
          [
        "NSW_RefYear_2003_STEP_CHANGE_POE10_EVVPP.csv",
        "NSW_RefYear_2003_STEP_CHANGE_POE10_ICL.csv",
    ]
    # AEMO's `EV` trace is the same for every reference year, so a DER build needs one file.
    der_request =
        (assets = [:DER], effective_tables = ParseISP.resolve_output_selection([:DER]))
    @test only(ParseISP._isp_selected_source_manifest(regional_demand, der_request)).files ==
          ["NSW_RefYear_2011_STEP_CHANGE_POE50_EV.csv"]
    poe90_tables = @test_logs (:warn, r"POE90") ParseISP._isp_request_tables(
        ISP26(),
        demand_request.effective_tables,
        [90],
    )
    poe90_request = (
        assets = [:Demand],
        effective_tables = poe90_tables,
        effective_poes = [90],
        scenarios = [2],
        reftrace = [2017, 5000],
    )
    @test length(ParseISP._isp_selected_source_manifest(cached_demand, poe90_request)) == 1
    @test isempty(ParseISP._isp_selected_source_manifest(regional_demand, poe90_request))
    mktempdir() do root
        @test ParseISP._isp_reftrace_extraction_years(
            ISP26(),
            root,
            [2028],
            poe90_request,
        ) == sort!(
            unique([2017; ParseISP._isp_reftrace_source_years(ISP26(), [2028], :demand)]),
        )
    end
end


struct StreamFixture <: ParseISP.ISPEdition end
ParseISP._isp_year(::StreamFixture) = 0
ParseISP._isp_demand_directories(::StreamFixture, prepared, request) = String[]

function ParseISP.prepare_isp_build(::StreamFixture, request, windows)
    static_tables =
        normalised_static_tables(normalised_pipeline_fixture().generator_rows, 2026)
    buses = vcat(static_tables.bus, static_tables.bus)
    buses.output_order = [1, 2]
    buses.name = buses.alias = ["TEST", "OTHER"]
    lines = _output_pipeline_line(1, "L1", 100.0)
    lines.bus_from .= "TEST"
    lines.bus_to .= "OTHER"
    static_tables = merge(
        static_tables,
        (bus = buses, network = (lines = lines, investments = ParseISP._empty_line_rows())),
    )
    return (;
        static_tables,
        histories = (;),
        edition_inputs = (;),
        supplemental = (;),
        context = (edition = ISP26(), static_id_registry = request.static_id_registry),
    )
end

function ParseISP.bind_isp_projection_inputs(::StreamFixture, prepared, ts, artifacts)
    return merge(
        prepared,
        (;
            ts,
            artifacts,
            edition_inputs = (
                schedule_static = ts,
                demand_ids = DataFrame(subregion = ["TEST"], id_dem = ts.dem.id_dem),
            ),
        ),
    )
end

ParseISP._isp_timeslice_tables(::StreamFixture) = (:line_fwcap,)

function ParseISP.prepare_isp_window_inputs(
    ::StreamFixture,
    prepared::NamedTuple,
    window::NamedTuple,
    request::NamedTuple,
    reference_year::Integer,
)
    :Line in request.assets || return (line = ParseISP._empty_line_capacity_events(),)
    :line_rvcap in request.effective_tables && push!(request.common_windows, window.key)
    fwcap =
        (window.dstart == DateTime(2028, 6, 30) ? 100.0 : 150.0) + (reference_year - 2000)
    return (
        line = ParseISP.build_line_capacity_schedule_events(
            ["L1"],
            [1],
            window.dstart,
            window.dend,
            (_, _) -> ((fwcap = fwcap, rvcap = 80.0, n_tl = 1, n_cir = 2), []),
        ),
    )
end

function ParseISP.prepare_isp_weather(
    ::StreamFixture,
    prepared::NamedTuple,
    request::NamedTuple,
    ref::Integer,
    window::NamedTuple,
    poe::Integer,
)
    push!(request.weather_windows, (ref, window.key, poe))
    request.fail_at == (ref, window.key) && error("interrupted fixture build")
    profiles = DataFrame([
        merge(
            (
                source_file = "synthetic.csv",
                source_row = 2,
                scenario = 1,
                subregion = "TEST",
                reference_year = ref,
                poe = poe,
                date = Date(window.dstart),
            ),
            NamedTuple{Tuple(ParseISP._NORMALIZED_HALF_HOUR_COLUMNS)}(
                ntuple(_ -> Float64(ref + poe), 48),
            ),
        ),
    ])
    return (capacity_enabled = false, demand_profile = profiles)
end

@testset "Window writes survive interruption and resume across reference years" begin
    windows = ParseISP.resolve_isp_windows(
        drange = [
            (Date(2028, 6, 30), Date(2028, 6, 30)),
            (Date(2028, 7, 1), Date(2028, 7, 1)),
        ],
        scenarios = [1],
        scenario_labels = Dict(1 => "Synthetic"),
        tstep = 30,
        schedule_bounds = (DateTime(2025, 1, 1), DateTime(2051, 1, 1)),
    )
    for (csv, arrow) in ((true, false), (false, true), (true, true))
        mktempdir() do root
            request = (
                edition = StreamFixture(),
                assets = [:Line, :Demand],
                scenarios = [1],
                tstep = 30,
                effective_tables = [:line_fwcap, :line_rvcap, :dem_load],
                effective_poes = [10, 50],
                reftrace = [2000, 2001, 2002],
                downloadpath = tempname(),
                output_root = root,
                write_csv = csv,
                write_arrow = arrow,
                overwrite = false,
                static_id_registry = ParseISP.StaticIDRegistry(ISP26()),
                common_windows = Any[],
                weather_windows = Any[],
                fail_at = (2001, windows[1].key),
            )
            @test_throws ErrorException ParseISP.build_isp_datasets(
                StreamFixture(),
                request,
                windows,
            )
            @test ParseISP._isp_schedule_written(
                request,
                2000,
                windows[1],
                request.effective_tables,
            )
            @test !ParseISP._isp_schedule_written(
                request,
                2001,
                windows[1],
                request.effective_tables,
            )
            # Resuming adds to Dataset.toml; every other file stays as written.
            bytes = Dict(
                relpath(joinpath(dir, file), root) => read(joinpath(dir, file)) for
                (dir, _, files) in walkdir(root) for
                file in files if file != ParseISP._ISP_DATASET_RECORD
            )
            empty!(request.common_windows)
            empty!(request.weather_windows)
            resumed = merge(request, (fail_at = nothing, reftrace = [2001, 2002, 2000]))
            @test ParseISP.build_isp_datasets(StreamFixture(), resumed, windows) === nothing
            @test request.common_windows == [windows[2].key]
            @test all(
                event -> event[1] != 2000 || event[2] != windows[1].key,
                request.weather_windows,
            )
            @test all(read(joinpath(root, path)) == value for (path, value) in bytes)
            for (window, capacity) in zip(windows, [100.0, 150.0]),
                ref in request.reftrace,
                poe in request.effective_poes

                directory = joinpath(root, "ODP", "ref$ref", "schedule-$(window.key)")
                for (enabled, extension, read_table) in (
                    (csv, "csv", path -> CSV.read(path, DataFrame)),
                    (arrow, "arrow", path -> DataFrame(ParseISP._read_arrow(path))),
                )
                    enabled || continue
                    @test read_table(
                        joinpath(directory, "Demand_load_poe$(poe)_sched.$extension"),
                    ).value == fill(ref + poe, 48)
                    @test read_table(joinpath(directory, "Line_fwcap_sched.$extension")).value ==
                          [capacity + (ref - 2000)]
                end
                if csv
                    source = joinpath(root, "ODP/ref2000/schedule-$(window.key)")
                    @test read(joinpath(directory, "Line_rvcap_sched.csv")) ==
                          read(joinpath(source, "Line_rvcap_sched.csv"))
                end
            end
            empty!(request.weather_windows)
            ParseISP.build_isp_datasets(StreamFixture(), resumed, windows)
            @test isempty(request.weather_windows)
            ParseISP.build_isp_datasets(
                StreamFixture(),
                merge(resumed, (overwrite = true,)),
                windows,
            )
            @test length(request.weather_windows) == 12
            directory = joinpath(root, "ODP/ref2000/schedule-$(windows[1].key)")
            extension = csv ? "csv" : "arrow"
            existing_path = joinpath(directory, "Line_fwcap_sched.$extension")
            existing = "id,id_lin,scenario,date,value\n1,1,1,2028-06-30T00:00:00,not-a-number\n"
            write(existing_path, existing)
            rm(joinpath(directory, "Demand_load_poe50_sched.$extension"))
            ParseISP.build_isp_datasets(
                StreamFixture(),
                merge(resumed, (reftrace = [2000],)),
                windows,
            )
            @test read(existing_path, String) == existing
            missing = joinpath(
                root,
                "ODP/ref2001/schedule-$(windows[1].key)",
                "Line_rvcap_sched.$extension",
            )
            read_restored(path) = csv ? read(path) : DataFrame(ParseISP._read_arrow(path))
            expected = read_restored(missing)
            rm(missing)
            ParseISP.build_isp_datasets(
                StreamFixture(),
                merge(resumed, (reftrace = [2001, 2000],)),
                windows,
            )
            actual = read_restored(missing)
            @test isequal(actual, expected)
            csv || @test eltype.(eachcol(actual)) == eltype.(eachcol(expected))
            request_no_write = merge(
                resumed,
                (
                    write_csv = false,
                    write_arrow = false,
                    output_root = joinpath(root, "unpublished"),
                ),
            )
            ParseISP.build_isp_datasets(StreamFixture(), request_no_write, windows)
            @test !ispath(request_no_write.output_root)
        end
    end
end

@testset "Offshore REZ targets fill fixed before floating build limits" begin
    targets = ParseISP._empty_utility_vre_rez_targets()
    push!(targets, (3, 2040, "VIC", "V9", :wind, 1707.0, 7, true))
    push!(targets, (3, 2040, "VIC", "V1", :wind, 50.0, 8, true))
    limits = Dict((3, "V9") => (fixed = 780.0, floating = 3330.0))
    split = ParseISP._split_offshore_rez_targets(targets, limits)
    @test split.rez == ["V9_WFX", "V9_WFL", "V1"]
    @test split.capacity_mw ≈ [780.0, 927.0, 50.0]
    # Each offshore REZ joins the fallback average once, through its WFL row.
    @test split.fallback_average == [false, true, true]
    exact = Dict((3, "V9") => (fixed = 780.0, floating = 927.0))
    @test ParseISP._split_offshore_rez_targets(targets, exact).capacity_mw ==
          [780.0, 927.0, 50.0]
    @test_throws ArgumentError ParseISP._split_offshore_rez_targets(
        targets,
        Dict((3, "V9") => (fixed = 780.0, floating = 0.0)),
    )
end

@testset "Named rows start at zero units exactly when they commission" begin
    rows(n) = DataFrame(
        asset_key = ["STATION"],
        name = ["Station"],
        alias = ["STN1"],
        investment = [false],
        n = [n],
    )
    events(event) = DataFrame(
        asset_key = ["Station", "Station"],
        scenario = [1, 2],
        date = DateTime(2027, 1, 1),
        value = 1,
        event = event,
    )
    check(rows, events) =
        ParseISP._validate_named_commissioning(rows, events, [1, 2], "Generator")
    @test check(rows(0), events(:commissioning)) === nothing
    @test check(rows(1), events(:retirement)) === nothing
    # An unbuilt row needs a commissioning event in every scenario.
    @test_throws ArgumentError check(rows(0), events(:retirement))
    @test_throws ArgumentError check(rows(0), first(events(:commission), 1))
    # A built row cannot also commission.
    @test_throws ArgumentError check(rows(1), events(:commission))
    # New entrants follow the Core outlook, not named commissioning events.
    candidate = rows(0)
    candidate.investment .= true
    @test check(candidate, events(:retirement)) === nothing
end

@testset "An unbuilt row without unit-count rows has no capability" begin
    ts = ParseISP.ParseISPtimeStatic()
    ts.gen = DataFrame(id_gen = [1, 2], n = [0, 1])
    tv = ParseISP.ParseISPtimeVarying()
    tv.gen_n = DataFrame(id_gen = [2], scenario = [1], date = DateTime(2030), value = [1])
    tv.gen_pmax = DataFrame(
        id_gen = [1, 2],
        scenario = [1, 1],
        date = DateTime(2030),
        value = [0.0, 5.0],
    )
    tables = [:gen_n, :gen_pmax]
    @test ParseISP._validate_window_lifecycle(ts, tv, tv, tables) === nothing
    tv.gen_pmax.value[1] = 5.0
    @test_throws ArgumentError ParseISP._validate_window_lifecycle(ts, tv, tv, tables)
    # A unit-count row in the same scenario commissions the row inside the window.
    push!(tv.gen_n, (id_gen = 1, scenario = 1, date = DateTime(2030), value = 1))
    @test ParseISP._validate_window_lifecycle(ts, tv, tv, tables) === nothing
end

@testset "Schedules reject non-finite values" begin
    tv = ParseISP.ParseISPtimeVarying()
    tv.ess_inflow =
        DataFrame(id_ess = [1], scenario = [1], date = DateTime(2030), value = [1.0])
    @test ParseISP._validate_finite_schedules(tv, [:ess_inflow]) === nothing
    for bad in (Inf, NaN)
        tv.ess_inflow.value[1] = bad
        @test_throws ArgumentError ParseISP._validate_finite_schedules(tv, [:ess_inflow])
    end
end
