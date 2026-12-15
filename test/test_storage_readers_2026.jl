using XLSX
using Test

function _write_storage_rows!(sheet, start_row, start_column, rows)
    for (row_offset, row) in enumerate(rows), (column_offset, value) in enumerate(row)
        sheet[start_row+row_offset-1, start_column+column_offset-1] =
            value === nothing ? missing : value
    end
end

@testset "2026 ISP storage-property readers" begin
    mktempdir() do directory
        workbook = joinpath(directory, "inputs.xlsm")
        XLSX.openxlsx(workbook, mode = "w") do file
            sheet = XLSX.addsheet!(file, "Storage properties")

# Keep the workbook fixture matrices row-oriented for visual comparison.
            #! format: off
            _write_storage_rows!(
                sheet,
                4,
                2,
                Any[
                    Any[
                        "Technology",
                        "Maximum power1",
                        "Energy capacity2",
                        "Charge efficiency",
                        "Discharge efficiency",
                        "Allowable max state of charge3",
                        "Allowable min state of charge",
                        "Round trip efficiency4",
                        "Annual degradation5",
                    ],
                    Any[missing, "MW", "Hours", "%", "%", "%", "%", "%", "%"],
                    Any["Battery storage (1hr storage)", 1, 1, 92, 92, 99.15, 0, 84, 1.8],
                    Any["Battery storage (2hrs storage)", 1, 2, 92, 92, 99.05, 0, 84, 1.8],
                    Any[
                        "Battery storage (4hrs storage)",
                        1,
                        4,
                        92.5,
                        92.5,
                        98.8,
                        0,
                        85,
                        1.4,
                    ],
                    Any["Battery storage (8hrs storage)", 1, 8, 93, 93, 98.25, 0, 85, 1.2],
                    Any["Compressed air", 1, 8, 81, 81, 100, 0, 0, nothing],
                    Any["Distributed Resources Batteries", 1, 2, 92, 92, 99.05, 0, 84, 1.8],
                    Any[
                        "VPP (aggregated ESS) - Coordinated CER",
                        1,
                        2.2,
                        92.2,
                        92.2,
                        85,
                        0,
                        85,
                        1.6,
                    ],
                    Any["VPP (aggregated ESS) - V2G", 1, 2.2, 92.2, 92.2, 85, 0, 85, 1.6],
                ],
            )

            _write_storage_rows!(
                sheet,
                23,
                2,
                Any[
                    Any[
                        "Power Station",
                        "Installed capacity (MW)",
                        "Storage capacity (hours)",
                        "Pumping efficiency (%)",
                    ],
                    Any["Snowy 2.0", 2200, 159, 76],
                    Any["Lower Tumut", 1800, nothing, 78],
                    Any["Wivenhoe", 570, 10, 70],
                    Any["Shoalhaven", 240, 64, 70],
                    Any["Kidston", 250, 6, 80],
                    Any["Phoenix Pumped Hydro Project", 810, 12, 76],
                    Any["Borumba", 1998, 24, 76],
                ],
            )

            _write_storage_rows!(
                sheet,
                23,
                7,
                Any[
                    Any[
                        "Power Station / Technology",
                        "Installed capacity (MW)",
                        "Storage capacity (hours)",
                        "Pumping efficiency (%)",
                    ],
                    Any["BOTN - Cethana - 20h", 750, 20, 80],
                    Any["Pumped Hydro (10hrs storage)", 1, 10, 76],
                    Any["Pumped Hydro (24hrs storage)", 1, 24, 76],
                    Any["Pumped Hydro (48hrs storage)", 1, 48, 76],
                ],
            )
            #! format: on
        end

        sources = _isp2026_test_sources(workbook)
        battery = ParseISP.read_isp2026_battery_storage_properties(sources)
        @test battery.source_row == collect(6:13)
        @test battery[!, Symbol("Energy capacity (hours)")] == [1, 2, 4, 8, 8, 2, 2.2, 2.2]
        # Compressed air has a blank annual degradation in the released workbook.
        @test ismissing(battery[5, Symbol("Annual degradation (%)")])

        existing = ParseISP.read_isp2026_existing_pumped_hydro_storage_properties(sources)
        @test existing.source_row == collect(24:30)
        # Lower Tumut has blank storage hours in the released workbook.
        @test ismissing(existing[2, Symbol("Storage capacity (hours)")])

        new_entrant =
            ParseISP.read_isp2026_new_entrant_pumped_hydro_storage_properties(sources)
        @test new_entrant[!, Symbol("Storage capacity (hours)")] == [20, 10, 24, 48]
    end
end

isdefined(@__MODULE__, :_coordinated_cer_base_fixture) ||
    include(joinpath(@__DIR__, "support", "coordinated_cer_fixture.jl"))

function coordinated_cer_fixture()
    fixture = _coordinated_cer_base_fixture()

    v2g_table(source_family, values) = DataFrames.DataFrame(
        source_family = fill(source_family, 12),
        source_row = collect(1:12),
        scenario = repeat(
            ["Step Change", "Step Change", "Slower Growth", "Slower Growth"],
            3,
        ),
        region = fill("X", 12),
        subregion = repeat(["AAA", "BBB", "AAA", "BBB"], 3),
        financial_year = vcat(fill("2025-26", 4), fill("2026-27", 4), fill("2027-28", 4)),
        value = values,
    )
    # V2G starts one financial year before CER. Scenario values differ to expose wrong-baseline joins.
    v2g_capacity = v2g_table(
        "v2g_capacity_mw",
        [5.0, 6.0, 1.0, 1.0, 6.0, 7.0, 1.5, 1.5, 7.0, 8.0, 2.0, 2.0],
    )
    v2g_depth = v2g_table(
        "v2g_depth_mwh",
        [15.0, 18.0, 2.0, 2.0, 16.0, 19.0, 2.5, 2.5, 17.0, 20.0, 3.0, 3.0],
    )

    return (; fixture..., v2g_capacity, v2g_depth)
end

@testset "2026 ISP coordinated-CER and V2G ESS identities" begin
    (;
        bus_rows,
        bus_ids,
        battery,
        baseline_capacity,
        baseline_energy,
        v2g_capacity,
        v2g_depth,
    ) = coordinated_cer_fixture()

    # VPP_CER holds the literal Coordinated CER storage total (inclusive of
    # V2G, as AEMO publishes it).
    cer_rows = ParseISP.build_isp2026_coordinated_cer_ess_rows(
        battery,
        baseline_capacity,
        baseline_energy,
        bus_rows,
        bus_ids,
    )
    @test cer_rows.asset_key == ["VPP_CER_AAA", "VPP_CER_BBB"]
    @test cer_rows.pmax == [10.0, 20.0]
    # 2026-27 GWh -> MWh, limited to the 85% allowable maximum state of charge.
    @test cer_rows.emax ≈ [20.0, 40.0] .* 0.85
    @test cer_rows.ch_eff == cer_rows.dch_eff == [0.922, 0.922]
    @test cer_rows.id_bus == [1, 2]

    # Trajectories cover every requested scenario x financial year, using the
    # literal Coordinated CER storage total.
    core_storage_capacity = Dict(1 => baseline_capacity, 2 => baseline_capacity)
    core_storage_energy = Dict(1 => baseline_energy, 2 => baseline_energy)
    cer_trajectories = ParseISP.build_isp2026_coordinated_cer_trajectories(
        core_storage_capacity,
        core_storage_energy,
        bus_rows,
        0.85,
    )
    @test nrow(cer_trajectories) == 2 * 2 * 2  # 2 subregions x 2 scenarios x 2 FYs
    aaa_scenario1 = sort(
        cer_trajectories[
            (cer_trajectories.asset_key .== "VPP_CER_AAA") .& (cer_trajectories.scenario .== 1),
            :,
        ],
        :date,
    )
    @test aaa_scenario1.pmax == [10.0, 11.0]
    @test aaa_scenario1.emax ≈ [20.0, 22.0] .* 0.85
    @test aaa_scenario1.date == [DateTime(2026, 7, 1), DateTime(2027, 7, 1)]

    v2g_rows = ParseISP.build_isp2026_v2g_ess_rows(
        battery,
        v2g_capacity,
        v2g_depth,
        bus_rows,
        bus_ids,
    )
    @test v2g_rows.asset_key == ["VPP_V2G_AAA", "VPP_V2G_BBB"]
    # Static baseline is Step Change (scenario id 2), not Slower Growth, at
    # V2G's own baseline FY (2025-26).
    @test v2g_rows.pmax == [5.0, 6.0]
    @test v2g_rows.emax == [15.0, 18.0]

    v2g_trajectories =
        ParseISP.build_isp2026_v2g_trajectories(v2g_capacity, v2g_depth, bus_rows, [1, 2])
    v2g_scenario2_aaa = only(
        eachrow(
            v2g_trajectories[
                (v2g_trajectories.asset_key .== "VPP_V2G_AAA") .& (v2g_trajectories.scenario .== 2) .& (v2g_trajectories.date .== DateTime(
                    2025,
                    7,
                    1,
                )),
                :,
            ],
        ),
    )
    @test v2g_scenario2_aaa.pmax == 5.0
    @test v2g_scenario2_aaa.emax == 15.0
    # A requested scenario absent from the V2G source must fail rather than emit no rows,
    # which would leave that scenario on the static Step Change baseline.
    @test_throws ArgumentError ParseISP.build_isp2026_v2g_trajectories(
        v2g_capacity,
        v2g_depth,
        bus_rows,
        [1, 2, 3],
    )
end

@testset "2026 ISP VPP_BATTERY/VPP_V2G split representation of coordinated CER" begin
    (;
        bus_rows,
        bus_ids,
        battery,
        baseline_capacity,
        baseline_energy,
        v2g_capacity,
        v2g_depth,
    ) = coordinated_cer_fixture()

    # VPP_BATTERY holds the non-V2G residual: Coordinated CER storage total
    # at the Step Change baseline FY (2026-27) minus the matching V2G value.
    battery_rows = ParseISP.build_isp2026_vpp_battery_ess_rows(
        battery,
        baseline_capacity,
        baseline_energy,
        v2g_capacity,
        v2g_depth,
        bus_rows,
        bus_ids,
    )
    @test battery_rows.asset_key == ["VPP_BATTERY_AAA", "VPP_BATTERY_BBB"]
    @test battery_rows.pmax == [10.0 - 6.0, 20.0 - 7.0]
    @test battery_rows.emax == [20.0 - 16.0, 40.0 - 19.0]

    # A V2G value above the Coordinated CER total must fail rather than leave a negative
    # VPP_BATTERY residual.
    oversized = copy(v2g_capacity)
    oversized.value[(oversized.scenario .== "Step Change") .& (oversized.subregion .== "AAA") .& (oversized.financial_year .== "2026-27")] .=
        999.0
    @test_throws ArgumentError ParseISP.build_isp2026_vpp_battery_ess_rows(
        battery,
        baseline_capacity,
        baseline_energy,
        oversized,
        v2g_depth,
        bus_rows,
        bus_ids,
    )

    # Trajectories reproduce the same non-V2G residual per scenario/FY.
    core_storage_capacity = Dict(1 => baseline_capacity, 2 => baseline_capacity)
    core_storage_energy = Dict(1 => baseline_energy, 2 => baseline_energy)
    battery_trajectories = ParseISP.build_isp2026_vpp_battery_trajectories(
        core_storage_capacity,
        core_storage_energy,
        v2g_capacity,
        v2g_depth,
        bus_rows,
        1.0,
    )
    aaa_scenario1 = sort(
        battery_trajectories[
            (battery_trajectories.asset_key .== "VPP_BATTERY_AAA") .& (battery_trajectories.scenario .== 1),
            :,
        ],
        :date,
    )
    # Scenario 1 = Slower Growth: CER total minus the Slower Growth V2G value.
    @test aaa_scenario1.pmax == [10.0 - 1.5, 11.0 - 2.0]
    @test aaa_scenario1.emax == [20.0 - 2.5, 22.0 - 3.0]

    # Paired with `build_isp2026_v2g_trajectories`, the split reproduces the
    # same combined total `build_isp2026_coordinated_cer_trajectories`
    # represents as one identity, for a matching scenario/subregion/FY.
    v2g_trajectories =
        ParseISP.build_isp2026_v2g_trajectories(v2g_capacity, v2g_depth, bus_rows, [1, 2])
    combined_trajectories = ParseISP.build_isp2026_coordinated_cer_trajectories(
        core_storage_capacity,
        core_storage_energy,
        bus_rows,
        1.0,
    )
    aaa_scenario1_v2g = only(
        eachrow(
            v2g_trajectories[
                (v2g_trajectories.asset_key .== "VPP_V2G_AAA") .& (v2g_trajectories.scenario .== 1) .& (v2g_trajectories.date .== DateTime(
                    2026,
                    7,
                    1,
                )),
                :,
            ],
        ),
    )
    aaa_scenario1_combined = only(
        eachrow(
            combined_trajectories[
                (combined_trajectories.asset_key .== "VPP_CER_AAA") .& (combined_trajectories.scenario .== 1) .& (combined_trajectories.date .== DateTime(
                    2026,
                    7,
                    1,
                )),
                :,
            ],
        ),
    )
    @test aaa_scenario1.pmax[1] + aaa_scenario1_v2g.pmax == aaa_scenario1_combined.pmax
    @test aaa_scenario1.emax[1] + aaa_scenario1_v2g.emax == aaa_scenario1_combined.emax
end
