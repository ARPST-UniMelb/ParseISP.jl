using DataFrames
using Dates
using Test

isdefined(@__MODULE__, :_coordinated_cer_base_fixture) ||
    include(joinpath(@__DIR__, "support", "coordinated_cer_fixture.jl"))

@testset "Coordinated-CER VPP ESS row contract" begin
    fixture = _coordinated_cer_base_fixture()
    cer_rows = ParseISP.build_isp2026_coordinated_cer_ess_rows(
        fixture.battery,
        fixture.baseline_capacity,
        fixture.baseline_energy,
        fixture.bus_rows,
        fixture.bus_ids,
    )
    cer_trajectories = ParseISP.build_isp2026_coordinated_cer_trajectories(
        fixture.core_storage_capacity,
        fixture.core_storage_energy,
        fixture.bus_rows,
        0.85,
    )

    @testset "static identity, envelope, and nullable metadata" begin
        projected = ParseISP.ess_output_dataframe(cer_rows; require_complete = true)
        @test projected.name == ["VPP_CER_AAA", "VPP_CER_BBB"]
        @test all(.!projected.investment)
        @test projected.id_bus == [1, 2]
        for column in (:emax_nom, :emax_derating_ann, :emax_derating_const)
            @test all(ismissing, projected[!, column])
        end
    end

    @testset "aggregate step-state uses ESS_emax_sched without ESS_n_sched" begin
        tv = ParseISP.ParseISPtimeVarying()
        ess_ids = Dict("VPP_CER_AAA" => 1, "VPP_CER_BBB" => 2)
        schedule_start = DateTime(2026, 7, 1)
        schedule_end = DateTime(2027, 6, 30, 23)
        sliced =
            ParseISP.slice_ess_trajectories(cer_trajectories, schedule_start, schedule_end)
        ParseISP.populate_ess_trajectory_schedules!(
            tv.ess_pmax,
            tv.ess_lmax,
            tv.ess_emax,
            sliced,
            ess_ids,
        )

        @test isempty(tv.ess_n)

        aaa_emax = sort(tv.ess_emax[tv.ess_emax.id_ess .== 1, :], :date)
        @test aaa_emax.date[1] == schedule_start
        @test aaa_emax.value[1] ≈ 20.0 * 0.85
    end

    @testset "annual window carries coordinated-CER trajectory forward" begin
        schedule_start = DateTime(2027, 7, 1)
        schedule_end = DateTime(2028, 6, 30, 23)
        sliced =
            ParseISP.slice_ess_trajectories(cer_trajectories, schedule_start, schedule_end)
        aaa = sort(
            sliced[(sliced.asset_key .== "VPP_CER_AAA") .& (sliced.scenario .== 1), :],
            :date,
        )
        @test aaa.date == [schedule_start]
        @test aaa.emax ≈ [22.0 * 0.85]
        @test aaa.pmax == [11.0]
    end

    @testset "no fabricated split identities in the default coordinated-CER path" begin
        @test all(startswith("VPP_CER_"), cer_trajectories.asset_key)
    end
end

@testset "2024 VPP rows preserve source SOC, coordinates and FY energy" begin
    subregions =
        ["SESA", "CSA", "TAS", "VIC", "SNSW", "SNW", "CNSW", "NNSW", "SQ", "GG", "CQ", "NQ"]
    buses = DataFrame(
        name = subregions,
        id_bus = reverse(1:12),
        longitude = 0.0,
        latitude = 0.0,
    )
    capacity = DataFrame(
        :scenario => "Step Change",
        :scenario_id => 2,
        :CDP => "CDP14",
        :Subregion => subregions,
        Symbol("storage category") => "Coordinated CER storage",
        Symbol("2024-25") => 10.0,
        Symbol("2025-26") => 20.0,
    )
    energy = rename(copy(capacity), "storage category" => "Technology")
    energy[!, Symbol("2024-25")] .= 0.02
    energy[!, Symbol("2025-26")] .= 0.04
    properties = (ch_eff = 0.9, dch_eff = 0.8, max_soc = 0.8, min_soc_percent = 7.0)
    rows = ParseISP._build_isp2024_vpp_rows(buses, capacity, energy, properties)
    @test rows.asset_key == [
        "VPP_CER_NQ",
        "VPP_CER_CQ",
        "VPP_CER_GG",
        "VPP_CER_SQ",
        "VPP_CER_NNSW",
        "VPP_CER_CNSW",
        "VPP_CER_SNW",
        "VPP_CER_SNSW",
        "VPP_CER_VIC",
        "VPP_CER_TAS",
        "VPP_CER_CSA",
        "VPP_CER_SESA",
    ]
    @test all(==(7.0), rows.eini) && all(==(7.0), rows.emin)
    @test (rows.longitude[1], rows.latitude[1]) == (145.5635, -17.79385)
    @test all(==(10.0), rows.pmax) && all(==(16.0), rows.emax)
    @test isempty(
        intersect(
            propertynames(rows),
            [:emax_nom, :emax_derating_ann, :emax_derating_const],
        ),
    )
    trajectories = ParseISP._build_isp2024_vpp_trajectories(
        DataFrame(scenario = [2], dstart = [DateTime(2025, 8, 1)]),
        capacity,
        energy,
        0.8,
    )
    @test all(
        row -> (row.date, row.pmax, row.emax) == (DateTime(2025, 8, 1), 20.0, 32.0),
        eachrow(trajectories),
    )
end
