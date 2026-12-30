using Test
using Dates
using DataFrames

@testset "2024 thermal ODP Built reconstruction and dated bounds" begin
    years = ["2023-24", "2024-25", "2025-26", "2026-27"]
    capacity = DataFrame(
        scenario_id = fill(1, 3),
        scenario = fill("Progressive Change", 3),
        CDP = fill("CDP14", 3),
        Region = fill("QLD", 3),
        Subregion = ["NQ", "GG", "CQ"],
        Technology = ["Flexible gas", "Flexible gas", "Other renewable fuels"],
    )
    built = copy(capacity)
    retired = copy(capacity)
    targets =
        [[0.0, 200.0, 500.0, 1000.0], [0.0, 400.0, 1000.0, 1000.0], [0.0, 30.0, 60.0, 90.0]]
    for (i, year) in enumerate(years)
        built[!, year] = [values[i] for values in targets]
        retired[!, year] = fill(i == 1 ? 0.0 : -25.0, 3)
        capacity[!, year] = 100.0 .+ built[!, year] .+ retired[!, year]
    end
    objects = Dict{Int,String}()
    records = Dict{Tuple{Int,String},Vector{NamedTuple}}()
    sizes = Dict(
        "OCGT (large GT)" => 265.0,
        "OCGT (small GT)" => 49.0,
        "Biomass" => 30.0,
        "CCGT" => 409.0,
        "CCGT with CCS" => 409.0,
    )
    id = 0
    for subregion in ["NQ", "GG", "CQ"],
        (suffix, technology) in [
            "OCGT Large" => "OCGT (large GT)",
            "OCGT Small" => "OCGT (small GT)",
            "Biomass" => "Biomass",
            "CCGT" => "CCGT",
            "CCGT with CCS" => "CCGT with CCS",
        ]

        id += 1
        objects[id] = "$(subregion) $(suffix)"
        records[(id, "Max Capacity")] =
            [(date_from = nothing, date_to = nothing, value = sizes[technology])]
        limit =
            technology == "OCGT (large GT)" ? 20.0 :
            subregion == "GG" && technology == "OCGT (small GT)" ? 20.0 :
            technology == "Biomass" ? 3.0 : 0.0
        records[(id, "Max Units Built")] =
            [(date_from = nothing, date_to = nothing, value = limit)]
    end
    id += 1
    objects[id] = "Named gas project"
    records[(id, "Max Capacity")] =
        [(date_from = nothing, date_to = nothing, value = 200.0)]
    records[(id, "Units")] =
        [(date_from = Date(2024, 12, 1), date_to = nothing, value = 1.0)]
    sources = (
        sizes = sizes,
        named = Dict("Named gas project" => (subregion = "NQ", capacity_mw = 200.0)),
        models = Dict(1 => (objects = objects, records = records)),
    )
    residual = ParseISP.build_isp2024_thermal_odp_residual_table(
        capacity,
        (built = built, retired = retired),
        sources,
    )
    nq = sort(residual[residual.subregion .== "NQ", :], :financial_year)
    @test nq.residual_mw == [0.0, 300.0, 800.0]
    @test nq.named_future_build_cumulative_mw == fill(200.0, 3)
    @test all(iszero, residual.core_identity_discrepancy_mw)
    @test nq.accounting_date == [Date(2025, 6, 30), Date(2026, 6, 30), Date(2027, 6, 30)]
    @test nq.availability_date ==
          [DateTime(2024, 7, 1), DateTime(2025, 7, 1), DateTime(2026, 7, 1)]
    # Coal can have a Capacity uprate without a Core Built row. Retain that
    # discrepancy without turning it into candidate stock or widening tolerance.
    coal = copy(capacity[1:1, :])
    coal[!, :Technology] = ["Black coal"]
    coal[!, :Subregion] = ["CNSW"]
    coal[!, :Region] = ["NSW"]
    for (i, year) in enumerate(years)
        coal[!, year] = [i == 1 ? 4105.0 : 4135.0]
    end
    coal_controls = ParseISP.build_isp2024_thermal_odp_residual_table(
        vcat(capacity, coal),
        (built = built, retired = retired),
        sources,
    )
    coal_rows = coal_controls[coal_controls.core_technology .== "Black coal", :]
    @test coal_rows.core_identity_discrepancy_mw == fill(30.0, 3)
    @test all(==(:no_build_control), coal_rows.core_identity_control_status)
    @test all(ismissing, coal_rows.dispatchable_built_mw)
    @test all(iszero, coal_rows.residual_mw)
    bad_capacity = copy(capacity)
    bad_capacity[1, "2024-25"] += 30.0
    @test_throws ArgumentError ParseISP.build_isp2024_thermal_odp_residual_table(
        bad_capacity,
        (built = built, retired = retired),
        sources,
    )
    pool(source) = ParseISP._isp2024_thermal_pool(sources, source)
    result = ParseISP._thermal_odp_integerisation_table(residual, pool)
    large = result[
        (result.subregion .== "NQ") .& (result.candidate_technology .== "OCGT (large GT)"),
        :,
    ]
    # Years with no units are omitted.
    @test large.financial_year == ["2025-26", "2026-27"]
    @test large.cumulative_integer_units == [1, 3]
    gg = result[
        (result.subregion .== "GG") .& (result.candidate_technology .== "OCGT (small GT)"),
        :,
    ]
    @test gg.cumulative_integer_units == [3, 4, 4]
    @test gg.represented_residual_mw == [412.0, 991.0, 991.0]
    bio = result[
        (result.subregion .== "CQ") .& (result.candidate_technology .== "Biomass"),
        :,
    ]
    @test bio.cumulative_integer_units == [1, 2, 3]
    @test all(iszero, bio.residual_rounding_error_mw)
    events = ParseISP.build_isp2024_thermal_odp_generator_n_events(result; scenarios = [1])
    @test events.value[(events.asset_key .== "GG OCGT Small") .& (events.event .== :core_fy_build)] ==
          [3, 4, 4]
    # 120 MW of Biomass needs four 30 MW units, above the dated Max Units Built of 3.
    broken = copy(residual)
    broken[
        (broken.subregion .== "CQ") .& (broken.financial_year .== "2026-27"),
        :residual_mw,
    ] .= 120.0
    @test_throws ArgumentError ParseISP._thermal_odp_integerisation_table(broken, pool)
end

@testset "2024 Biomass source labels and per-unit output" begin
    asset = (
        asset_key = "CQ Biomass",
        name = "CQ Biomass",
        technology = "Biomass",
        fuel = "Biomass",
        id_bus = 1,
        unit_size_mw = 30.0,
        latitude = Float64(ParseISP.COORDINATES_BY_BUS["CQ"][1]),
        longitude = Float64(ParseISP.COORDINATES_BY_BUS["CQ"][2]),
        new_entrant_srmc = 100.0,
        fullout = 0.02,
        mttrfull = 24.0,
        partialout = 0.0,
        mttrpart = 0.0,
        derate = 0.0,
        new_entrant_pmin = 6.0,
        new_entrant_rup = 1.0,
        new_entrant_rdw = 1.0,
        new_entrant_fuel_cost = 5.0,
        new_entrant_vom = 10.0,
        new_entrant_fom = 20.0,
        new_entrant_emissions_kg_per_mwh = 0.0,
        new_entrant_heat_rate = 18.0,
        new_entrant_auxiliary_load = 7.3,
    )
    row = ParseISP._isp2024_thermal_generator_row(asset, 1)
    @test (row.fuel, row.tech, row.type, row.capacity, row.pmax, row.n) ==
          ("Biomass", "Biomass", "Biomass", 30.0, 30.0, 0)
    @test (row.latitude, row.longitude) ==
          Tuple(Float64.(ParseISP.COORDINATES_BY_BUS["CQ"][1:2]))
end
