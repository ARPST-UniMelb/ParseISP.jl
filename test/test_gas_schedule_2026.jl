using CSV, DataFrames, Dates, Test

isdefined(@__MODULE__, :normalised_pipeline_fixture) ||
    include(joinpath(@__DIR__, "support", "normalised_pipeline_fixture.jl"))

@testset "Gas groups bind emitted IDs and preserve overlapping memberships" begin
    ts = ParseISP.ParseISPtimeStatic()
    registry = ParseISP.StaticIDRegistry(2026)
    ids = Dict(
        "group:Colongra" => 71,
        "GG CCGT with CCS" => 72,
        "WOO OCGT Small" => 73,
        "Dubbo GT" => 74,
    )
    membership = DataFrame(
        group_asset_key = [
            "group:Colongra",
            "group:Colongra",
            "GG CCGT with CCS",
            "WOO OCGT Small",
            "Dubbo GT",
        ],
        member_asset_key = ["CG1", "CG2", "GG CCGT with CCS", "WOO OCGT Small", "Dubbo GT"],
    )
    ParseISP.populate_gas_offtake!(
        ts,
        ParseISP.GAS2026_OFFTAKE_GENERATORS,
        ids,
        registry,
        membership,
    )
    members(name) = ts.gas_offtake.id_gen[ts.gas_offtake.name .== name]
    @test (members("Colongra"), members("Newcastle"), members("Southern")) ==
          ([71], [71], [71, 73, 74])
    @test (
        members("Gladstone"),
        members("Northern"),
        members("Gippsland"),
        members("Moomba"),
    ) == ([72], [72], [73], [74])
    mixed = DataFrame(
        group_asset_key = ["group:Colongra", "group:Colongra"],
        member_asset_key = ["CG1", "HUNTER1"],
    )
    @test_throws ArgumentError ParseISP.populate_gas_offtake!(
        ts,
        ParseISP.GAS2026_OFFTAKE_GENERATORS,
        ids,
        registry,
        mixed,
    )

    rows = normalised_pipeline_fixture().generator_rows[1:2, :]
    rows.asset_key = rows.name = rows.alias = ["CG1", "CG2"]
    evidence = ParseISP._generator_unit_evidence_frame([
        (
            member_asset_key = key,
            source_asset_key = key,
            site_key = "SYNTHETIC_SITE",
            site_verified = true,
            representation = :finite_thermal,
            unit_count = 1,
            unit_capacity_mw = 100.0,
            source_ref = "synthetic:$key",
        ) for key in rows.asset_key
    ])
    tables = normalised_static_tables(rows, 2026)
    prepared = (
        static_tables = merge(
            tables,
            (generator = (rows = rows, unit_evidence = evidence),),
        ),
        histories = (
            generator_pmax_events = ParseISP._empty_identity_events(Float64),
            generator_initial_n = Dict("CG1" => 1, "CG2" => 1),
        ),
        edition_inputs = (;),
        supplemental = (;),
        context = (edition = 2026, static_id_registry = ParseISP.StaticIDRegistry(2026)),
    )
    materialised =
        ParseISP._materialize_isp_static(prepared, (generator_grouping = :identical,))
    gas = materialised.ts.gas_offtake
    @test gas.id_gen[in(("Colongra", "Newcastle", "Southern")).(gas.name)] ==
          fill(only(materialised.ts.gen.id_gen), 3)
end

@testset "Daily gas budgets reuse step slicing" begin
    mktempdir() do root
        groups = sort!(collect(keys(ParseISP.GAS2026_OFFTAKE_GENERATORS)))
        directory =
            joinpath(root, "2026 ISP Model", "2026 ISP Step Change", "Traces", "gas")
        mkpath(directory)
        for name in groups
            path = joinpath(
                directory,
                "GPG_Limit_Step_Change_S__$(name)_GPG_Limit_TJ_5000_POE10.csv",
            )
            CSV.write(
                path,
                DataFrame(
                    Year = [2028, 2028, 2028, 2028],
                    Month = [2, 2, 3, 3],
                    Day = [28, 29, 1, 2],
                    Value = [8.0, 9.0, 9.0, 1024.68],
                ),
            )
        end
        window = (dstart = DateTime(2028, 2, 29, 12), dend = DateTime(2028, 3, 2, 23, 30))
        events = ParseISP.load_isp2026_gas_limit_inputs(root, [2], [window])
        ts = ParseISP.ParseISPtimeStatic()
        ids = ParseISP.populate_gas_offtake!(
            ts,
            ParseISP.GAS2026_OFFTAKE_GENERATORS,
            Dict("MEL CCGT" => 81),
            ParseISP.StaticIDRegistry(2026),
            nothing,
        )
        prepared = (
            ts = ts,
            artifacts = (gas_offtake_ids = ids,),
            edition_inputs = (gas_limits = events, schedule_static = ts),
        )
        request = (assets = [:Gas], effective_tables = [:gas_offtake_limit])
        varying = ParseISP.ParseISPtimeVarying()
        ParseISP.populate_isp_common_window!(varying, prepared, (;), window, request)
        melbourne = filter(:id_goft => ==(ids["Melbourne"]), varying.gas_offtake_limit)
        @test (melbourne.date, melbourne.value, melbourne.scenario) ==
              ([window.dstart, DateTime(2028, 3, 2)], [9_000, 1_024_680], [2, 2])
        @test ParseISP.resolve_output_selection([:Gas]; write_traces = true) ==
              [:gas_offtake_limit]
        @test isempty(ParseISP.resolve_output_selection([:Gas]; write_traces = false))

        # Source rows are preserved: no leap-day insertion, and supplied leap-day values apply normally.
        for name in groups
            path = joinpath(
                directory,
                "GPG_Limit_Step_Change_S__$(name)_GPG_Limit_TJ_5000_POE10.csv",
            )
            CSV.write(
                path,
                DataFrame(
                    Year = [2048, 2048],
                    Month = [2, 3],
                    Day = [28, 1],
                    Value = [8.0, 10.0],
                ),
            )
        end
        gap_window = (dstart = DateTime(2048, 2, 28), dend = DateTime(2048, 3, 1, 23, 30))
        gap = ParseISP.load_isp2026_gas_limit_inputs(root, [2], [gap_window])
        @test unique(gap.date) == [DateTime(2048, 2, 28), DateTime(2048, 3, 1)]
    end
end
