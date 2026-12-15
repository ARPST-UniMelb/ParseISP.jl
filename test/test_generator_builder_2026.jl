# Opt-in testsets build 2026 ISP datasets from released AEMO traces and
# workbooks under one download root. They set add_trace_formats = [:parquet]
# so zip/2026-isp-model.zip is not required.
# WARNING: Do not pass remove_trace_formats. It deletes zip and csv files
# under the download root.
#
# Set both variables to run them:
#
#   PARSEISP_2026_INPUT_ROOT=<directory holding the released 2026 ISP downloads>
#   PARSEISP_RUN_BUILDER_2026_INTEGRATION=1

using CSV

isdefined(@__MODULE__, :normalised_pipeline_fixture) ||
    include(joinpath(@__DIR__, "support", "normalised_pipeline_fixture.jl"))

@testset "Capacity-only selection reads one POE" begin
    options = (
        downloadpath = "unused",
        output_root = "unused",
        poe = [10, 50],
        reftrace = [2017],
        years = [2030],
        drange = nothing,
        scenarios = [1],
        assets = collect(ParseISP._ISP_BUILD_ASSETS),
        development_path = ParseISP._ISP26_ODP,
        tstep = 30,
        write_csv = false,
        write_arrow = false,
        download_from_AEMO = false,
        add_trace_formats = [:parquet],
        remove_trace_formats = Symbol[],
        overwrite = false,
        save_auxiliary_csv = false,
        write_traces = true,
    )
    @test first(ParseISP._isp_build_request(2026, options)).effective_poes == [10, 50]
    for selection in ((write_traces = false,), (assets = [:Line],))
        @test first(ParseISP._isp_build_request(2026, merge(options, selection))).effective_poes ==
              [10]
    end
end

@testset "Capacity projection needs no demand or availability profiles" begin
    window = only(
        ParseISP.resolve_isp_windows(
            drange = [(Date(2028, 7, 1), Date(2028, 7, 1))],
            scenarios = [1],
            scenario_labels = Dict(1 => "Synthetic"),
            tstep = 30,
            schedule_bounds = (DateTime(2025, 1, 1), DateTime(2051, 1, 1)),
        ),
    )
    ts = ParseISP.ParseISPtimeStatic()
    ts.gen = DataFrame(
        id_gen = [7, 8],
        n = [1, 1],
        capacity = [300.0, 50.0],
        pmax = [300.0, 50.0],
    )
    prepared = (
        ts = ts,
        context = (edition = 2026,),
        edition_inputs = (
            rooftop_ids = DataFrame(subregion = ["TEST"], id_gen = [8]),
            vre_retirements = Dict(),
            schedule_static = ts,
        ),
    )
    utility = (
        aggregate_ids = DataFrame(
            output_order = [1],
            subregion = ["TEST"],
            technology = [:wind],
            id_gen = [7],
        ),
        existing_assets = DataFrame(
            asset_key = ["EXISTING"],
            subregion = ["TEST"],
            technology = [:wind],
            capacity_mw = [100.0],
        ),
        subregion_targets = DataFrame(
            scenario = [1],
            financial_year_start = [2028],
            subregion = ["TEST"],
            technology = [:wind],
            capacity_mw = [245.0],
        ),
    )
    weather = (
        enabled = false,
        capacity_enabled = true,
        demand_profile = DataFrame(),
        rooftop_capacity = DataFrame(
            scenario = [1],
            financial_year_start = [2028],
            subregion = ["TEST"],
            capacity_mw = [35.0],
        ),
        utility_vre = utility,
    )
    request = (
        assets = [:Generator],
        effective_poes = [10],
        effective_tables = [:gen_capacity],
        write_traces = false,
        tstep = 30,
    )
    varying = ParseISP.ParseISPtimeVarying()
    ParseISP.populate_isp_weather_window!(
        varying,
        prepared,
        weather,
        window,
        2000,
        10,
        request,
    )
    @test Dict(row.id_gen => row.value for row in eachrow(varying.gen_capacity)) ==
          Dict(7 => 245.0, 8 => 35.0)
    @test all(==(window.dstart), varying.gen_capacity.date)
end

@testset "Shared static materialisation keeps normalised rows" begin
    fixture = normalised_pipeline_fixture()
    static_tables = normalised_static_tables(fixture.generator_rows, 2026)
    prepared = (;
        static_tables,
        histories = (;),
        edition_inputs = (;),
        context = (; edition = 2026, static_id_registry = ParseISP.StaticIDRegistry(2026)),
        supplemental = (
            network = static_tables.network,
            generator = static_tables.generator,
            storage = static_tables.storage,
        ),
    )
    result = ParseISP._materialize_isp_static(prepared, (;))
    @test result.ts.gen.n == [1, 1, 1, 1, 1, 0]
    @test result.ts.gen.capacity == [100.0, 100.0, 100.0, 90.0, 300.0, 100.0]
    # IDs follow the static sort: these rows differ only by name, and new entrants come last.
    @test result.artifacts.generator_ids ==
          Dict("A" => 1, "AGG" => 2, "B" => 3, "C" => 4, "D" => 5, "INV" => 6)
    @test fixture.generator_rows.n == [1, 1, 1, 1, 1, 0]
end

@testset "2026 ISP public builder writes multiple reference years and POEs (opt-in)" begin
    input_root = get(ENV, "PARSEISP_2026_INPUT_ROOT", "")
    run_integration = get(ENV, "PARSEISP_RUN_BUILDER_2026_INTEGRATION", "") == "1"
    if isempty(input_root) || !run_integration
        @test_skip "Set PARSEISP_2026_INPUT_ROOT to a directory holding the released 2026 ISP downloads. Set PARSEISP_RUN_BUILDER_2026_INTEGRATION=1 to run this builder regression against them."
    else
        output_root = mktempdir()
        ParseISP.build_ISP26_datasets(
            downloadpath = input_root,
            reftrace = [2017, 2020],
            poe = [10, 50],
            years = [2030],
            output_root = output_root,
            write_csv = true,
            write_arrow = false,
            download_from_AEMO = false,
            add_trace_formats = [:parquet],
            scenarios = [1],
        )
        @test isfile(joinpath(output_root, "Generator.csv"))
        for target_reftrace in (2017, 2020)
            schedule_root =
                joinpath(output_root, "ODP", "ref$(target_reftrace)", "schedule-2030")
            for file in (
                "DER_pred_sched.csv",
                "Generator_n_sched.csv",
                "Demand_load_poe10_sched.csv",
                "Demand_load_poe50_sched.csv",
                "Generator_inflow_sched.csv",
                "ESS_inflow_sched.csv",
            )
                @test isfile(joinpath(schedule_root, file))
            end
        end
        # Hydro inflow follows the reference year: 2016-17 and 2019-20 hydrology differ.
        folder(ref) = joinpath(output_root, "ODP", "ref$(ref)", "schedule-2030")
        for name in ("Generator_inflow_sched", "ESS_inflow_sched")
            inflow(ref) = CSV.read(joinpath(folder(ref), "$(name).csv"), DataFrame)
            @test nrow(inflow(2017)) > 0
            @test inflow(2017).value != inflow(2020).value
        end

        schedule_root = joinpath(output_root, "ODP", "ref2020", "schedule-2030")
        read_schedule(name) = CSV.read(joinpath(schedule_root, "$(name).csv"), DataFrame)
        der = CSV.read(joinpath(output_root, "DER.csv"), DataFrame)
        @test any(==("DSP"), der.tech)
        @test any(==("EV"), der.tech)
        @test nrow(read_schedule("DER_pred_sched")) > 0
        gen_n = read_schedule("Generator_n_sched")
        @test any(==(0), gen_n.value)
        @test any(==(1), gen_n.value)
        line_ids = Set(CSV.read(joinpath(output_root, "Line.csv"), DataFrame).id_lin)
        for name in ("Line_fwcap_sched", "Line_rvcap_sched")
            table = read_schedule(name)
            @test nrow(table) > 0
            @test all(in(line_ids), table.id_lin)
            @test allunique(collect(zip(table.id_lin, table.scenario, table.date)))
        end
    end
end

@testset "2026 ISP public builder resolves a late-year-only Line capacity slice (opt-in)" begin
    input_root = get(ENV, "PARSEISP_2026_INPUT_ROOT", "")
    run_integration = get(ENV, "PARSEISP_RUN_BUILDER_2026_INTEGRATION", "") == "1"
    if isempty(input_root) || !run_integration
        @test_skip "Set PARSEISP_2026_INPUT_ROOT to a directory holding the released 2026 ISP downloads. Set PARSEISP_RUN_BUILDER_2026_INTEGRATION=1 to run this builder regression against them."
    else
        output_root = mktempdir()
        ParseISP.build_ISP26_datasets(
            downloadpath = input_root,
            reftrace = [2020],
            poe = [10],
            years = [2049],
            output_root = output_root,
            download_from_AEMO = false,
            add_trace_formats = [:parquet],
            scenarios = [1],
            write_csv = true,
            write_arrow = false,
        )
        schedule_root = joinpath(output_root, "ODP", "ref2020", "schedule-2049")
        read_schedule(name) = CSV.read(joinpath(schedule_root, "$(name).csv"), DataFrame)
        line_fwcap = read_schedule("Line_fwcap_sched")
        line_rvcap = read_schedule("Line_rvcap_sched")
        schedule_start = DateTime(2049, 1, 1)

        @test !isempty(line_fwcap)
        @test !isempty(line_rvcap)
        @test all(>=(schedule_start), line_fwcap.date)
        @test all(>=(schedule_start), line_rvcap.date)

        for table in (line_fwcap, line_rvcap)
            for id_lin in unique(table.id_lin)
                rows = table[table.id_lin .== id_lin, :]
                @test minimum(rows.date) == schedule_start
            end
        end

        # A baseline Line built long before 2049 opens the slice at its carried
        # nonzero capacity, not 0.
        line = CSV.read(joinpath(output_root, "Line.csv"), DataFrame)
        murraylink_id = only(line[line.alias .== "WNV-CSA (Murraylink)", :id_lin])
        murraylink_start = line_fwcap[
            (line_fwcap.id_lin .== murraylink_id) .& (line_fwcap.date .== schedule_start),
            :value,
        ]
        @test only(murraylink_start) > 0.0
    end
end
