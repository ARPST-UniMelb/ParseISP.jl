using Test
using Dates
using DataFrames

@testset "2024 storage source options preserve same-duration families and numeric caps" begin
    mktempdir() do directory
        path = ParseISP._isp_model_path(directory, ISP24(), 1)
        mkpath(dirname(path))
        open(path, "w") do io
            println(io, "<MasterDataSet>")
            function record(table, fields)
                println(io, "<$(table)>")
                for (key, value) in fields
                    println(io, "<$(key)>$(value)</$(key)>")
                end
                println(io, "</$(table)>")
            end
            record("t_object", ["object_id" => 100, "class_id" => 22, "name" => "NNSW"])
            record("t_object", ["object_id" => 101, "class_id" => 22, "name" => "TAS"])
            for (property_id, name) in
                enumerate(("Max Power", "Capacity", "Max Units Built"))
                record("t_property", ["property_id" => property_id, "name" => name])
            end
            for (object_id, name, energy, cap, node) in (
                (1, "N2 Battery - 8h", 6.72, 50000.0, 100),
                (2, "NNSW Pumped Hydro - 8h", 8.0, 1275.0, 100),
                (3, "BOTN - Cethana - 20h", 20.0, 750.0, 101),
            )
                record(
                    "t_object",
                    ["object_id" => object_id, "class_id" => 7, "name" => name],
                )
                record(
                    "t_membership",
                    [
                        "membership_id" => object_id,
                        "parent_class_id" => 1,
                        "child_class_id" => 7,
                        "parent_object_id" => 0,
                        "child_object_id" => object_id,
                    ],
                )
                record(
                    "t_membership",
                    [
                        "membership_id" => object_id + 10,
                        "parent_class_id" => 7,
                        "child_class_id" => 22,
                        "parent_object_id" => object_id,
                        "child_object_id" => node,
                    ],
                )
                for (property_id, value) in ((1, 1.0), (2, energy), (3, cap))
                    data_id = object_id * 10 + property_id
                    record(
                        "t_data",
                        Pair{String,Any}[
                            "data_id"=>data_id,
                            "membership_id"=>object_id,
                            "property_id"=>property_id,
                            "value"=>value,
                        ],
                    )
                    property_id == 3 && record(
                        "t_date_from",
                        ["data_id" => data_id, "date" => "2030-07-01T00:00:00"],
                    )
                end
            end
            println(io, "</MasterDataSet>")
        end
        source = ParseISP.read_isp2024_new_entrant_storage_options(
            directory,
            ["2029-30", "2030-31"];
            scenarios = [1],
        )
        nnsw = filter(:subregion => ==("NNSW"), source.candidates)
        @test Set(nnsw.family) == Set(["BESS", "PHES"])
        @test nnsw.duration_hours == [8.0, 8.0]
        @test nnsw.operational_emax_per_mw == [6.72, 8.0]
        @test all(filter(:financial_year => ==("2029-30"), source.options).cap_mw .== 0)
        enabled = filter(:financial_year => ==("2030-31"), source.options)
        @test Dict(enabled.candidate_asset_key .=> enabled.cap_mw) == Dict(
            "N2 Battery - 8h" => 50000.0,
            "NNSW Pumped Hydro - 8h" => 1275.0,
            "BOTN - Cethana - 20h" => 750.0,
        )
        cethana = only(
            eachrow(
                filter(
                    :candidate_asset_key => ==("BOTN - Cethana - 20h"),
                    source.candidates,
                ),
            ),
        )
        @test (cethana.subregion, cethana.depth, cethana.duration_hours) ==
              ("TAS", :deep, 20.0)
    end
end

@testset "2024 Core storage residual uses dated nominal named stock" begin
    capacity = DataFrame(
        :scenario_id => [1, 1],
        :CDP => ["CDP14", "CDP14"],
        :Subregion => ["NNSW", "SNSW"],
        Symbol("storage category") => ["Medium storage", "Snowy 2.0"],
        Symbol("2030-31") => [1188.9121, 2200.0],
        Symbol("2046-47") => [1000.0, 2200.0],
    )
    energy = DataFrame(
        :scenario_id => [1, 1],
        :CDP => ["CDP14", "CDP14"],
        :Subregion => ["NNSW", "SNSW"],
        :Technology => ["Medium storage", "Snowy 2.0"],
        Symbol("2030-31") => [9.51129648, 349.8],
        Symbol("2046-47") => [8.0, 349.8],
    )
    named = DataFrame(
        scenario = [1, 1],
        financial_year = ["2030-31", "2046-47"],
        asset_key = ["Richmond Valley BESS", "Richmond Valley BESS"],
        subregion = ["NNSW", "NNSW"],
        depth = [:medium, :medium],
        power_mw = [275.0, 0.0],
        energy_mwh = [2200.0, 0.0],
    )
    residual = ParseISP.build_isp2024_utility_storage_residuals(capacity, energy, named)
    @test residual.subregion == ["NNSW", "NNSW"]
    @test residual.residual_power ≈ [913.9121, 1000.0]
    @test residual.residual_energy ≈ [7311.29648, 8000.0]
end

@testset "2024 observed Core entry and source retirement use distinct clocks" begin
    source = (
        properties = Dict(
            "Units" => [
                (date_from = Date(2026, 12, 1), date_to = nothing, value = 1.0),
                (date_from = Date(2046, 7, 1), date_to = nothing, value = 0.0),
            ],
            "Max Power" => [(value = 350.0,)],
            "Capacity" => [(value = 1400.0,)],
        ),
    )
    @test ParseISP._isp2024_named_battery_stock(source, 2026, "2025-26") == (0.0, 0.0)
    @test ParseISP._isp2024_named_battery_stock(source, 2026, "2026-27") == (350.0, 1400.0)
    @test ParseISP._isp2024_named_battery_stock(source, 2026, "2045-46") == (350.0, 1400.0)
    @test ParseISP._isp2024_named_battery_stock(source, 2026, "2046-47") == (0.0, 0.0)
end

@testset "2024 named profile change keeps Core nominal energy separate from Battery capacity" begin
    models = Dict(
        "WARATAH" => (
            subregion = "SNW",
            properties = Dict(
                "Units" => [(
                    date_from = Date(2025, 3, 26),
                    date_to = nothing,
                    value = 1.0,
                )],
                "Max Power" => [
                    (
                        date_from = Date(2030, 4, 1),
                        date_to = nothing,
                        value = 850.176,
                        tags = ["NSW Winter"],
                    ),
                    (
                        date_from = Date(2030, 11, 1),
                        date_to = nothing,
                        value = 777.6,
                        tags = ["NSW Hot Day"],
                    ),
                ],
                "Capacity" => [(value = 1679.0,)],
            ),
        ),
    )
    delta = ParseISP._isp2024_named_profile_delta(
        models,
        "SNW",
        "2038-39",
        Dict("WARATAH" => 2.0),
    )
    @test delta[1] ≈ 72.576
    @test delta[2] ≈ 145.152
end

@testset "2024 BESS4/BESS8 allocation and pre-build window state" begin
    candidates = DataFrame(
        candidate_asset_key = ["NNSW BESS4", "NNSW BESS8", "NNSW PHES8"],
        family = ["BESS", "BESS", "PHES"],
        subregion = fill("NNSW", 3),
        depth = fill(:medium, 3),
        duration_hours = [4.0, 8.0, 8.0],
        operational_emax_per_mw = [3.36, 6.72, 8.0],
    )
    options = copy(candidates)
    options.scenario = fill(1, 3)
    options.financial_year = fill("2030-31", 3)
    options.available_from = fill(Date(2030, 7, 1), 3)
    options.cap_mw = fill(100.0, 3)
    residuals = DataFrame(
        scenario = [1],
        financial_year = ["2030-31"],
        subregion = ["NNSW"],
        depth = [:medium],
        residual_power = [100.0],
        residual_energy = [600.0],
    )
    result = ParseISP.build_isp2024_new_entrant_storage_reconstruction(
        residuals,
        candidates;
        options,
    )
    @test Dict(zip(result.family, result.duration_hours) .=> result.stock_mw) ==
          Dict(("BESS", 4.0)=>50.0, ("BESS", 8.0)=>50.0)
    @test all(==(:identified_approximation), result.allocation_status)
    @test result.operational_emax ≈ [168.0, 336.0]
    trajectories = ParseISP._new_entrant_storage_trajectories_from_reconstruction(result)
    ess = DataFrame(id_ess = [1, 2], alias = ["NNSW BESS4", "NNSW BESS8"])
    start = DateTime(2029, 8, 1)
    seeded = ParseISP.seed_ess_trajectory_window_starts(
        ParseISP.slice_ess_trajectories(trajectories, start, start+Day(1)),
        trajectories,
        ess,
        [1, 2],
        start;
        asset_keys = Set(ess.alias),
    )
    @test all(iszero, seeded.pmax)
    @test all(iszero, seeded.emax)
end
