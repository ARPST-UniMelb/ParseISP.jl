using DataFrames
using XLSX
using Test

function _write_ev_sheet(path, worksheet, headers, values)
    XLSX.openxlsx(path, mode = "w") do workbook
        sheet = XLSX.addsheet!(workbook, worksheet)
        for (column, value) in enumerate(headers)
            sheet[1, column+1] = value
        end
        for (column, value) in enumerate(values)
            sheet[2, column+1] = value
        end
    end
    return path
end

function _write_ev_subregional_workbook(path)
    financial_years = [
        "2025-26",
        "2026-27",
        "2027-28",
        "2028-29",
        "2029-30",
        "2030-31",
        "2031-32",
        "2032-33",
        "2033-34",
        "2034-35",
        "2035-36",
        "2036-37",
        "2037-38",
        "2038-39",
        "2039-40",
        "2040-41",
        "2041-42",
        "2042-43",
        "2043-44",
        "2044-45",
        "2045-46",
        "2046-47",
        "2047-48",
        "2048-49",
        "2049-50",
        "2050-51",
        "2051-52",
        "2052-53",
        "2053-54",
        "2054-55",
    ]
    headers = ["Region", "Subregion", "Scenario", financial_years...]
    energy = Float64.(1:30)
    energy[1] = 15.5242912084
    energy[end] = 2357.9686019224

    XLSX.openxlsx(path, mode = "w") do workbook
        sheet = XLSX.addsheet!(workbook, "Battery & Plug-in EVs")
        for (column, value) in enumerate(headers)
            sheet[14, column+1] = value
        end
        for (column, value) in enumerate(["NSW", "CNSW", "Slower Growth", energy...])
            sheet[15, column+1] = value
        end
        for (column, value) in enumerate(["WEM", "WEM", "Slower Growth", energy...])
            sheet[16, column+1] = value
        end

        v2g = XLSX.addsheet!(workbook, "EV V2G")
        for (column, value) in enumerate(headers)
            v2g[14, column+1] = value
            v2g[67, column+1] = value
        end
        capacity_row = ["NSW", "CNSW", "Slower Growth", energy...]
        depth_row = ["NSW", "CNSW", "Slower Growth", (2 .* energy)...]
        for (column, value) in enumerate(capacity_row)
            v2g[15, column+1] = value
            v2g[68, column+1] = depth_row[column]
        end
    end
    return path
end

@testset "2026 ISP direct subregional EV source" begin
    mktempdir() do directory
        workbook = _write_ev_subregional_workbook(joinpath(directory, "inputs.xlsm"))
        sources = _isp2026_test_sources(workbook)
        energy_source = ParseISP.read_isp2026_ev_subregional_energy(sources)
        v2g_capacity_source = ParseISP.read_isp2026_ev_v2g_capacity(sources)
        v2g_depth_source = ParseISP.read_isp2026_ev_v2g_depth(sources)

        @test energy_source.source_row == [15, 16]
        @test v2g_depth_source.source_row == [68]
        @test energy_source.Subregion == ["CNSW", "WEM"]

        energy = ParseISP.normalize_isp2026_ev_subregional_energy(energy_source)
        v2g_capacity = ParseISP.normalize_isp2026_ev_v2g_capacity(v2g_capacity_source)
        v2g_depth = ParseISP.normalize_isp2026_ev_v2g_depth(v2g_depth_source)
        @test nrow(energy) == 60
        @test only(
            energy[
                (energy.subregion .== "CNSW") .& (energy.financial_year .== "2025-26"),
                :,
            ].value,
        ) == 15.5242912084
        @test only(
            energy[
                (energy.subregion .== "CNSW") .& (energy.financial_year .== "2054-55"),
                :,
            ].value,
        ) == 2357.9686019224
        @test v2g_depth.value == 2 .* v2g_capacity.value

        selected = ParseISP.select_isp2026_ev_nem_subregions(energy)
        @test Set(selected.subregion) == Set(["CNSW"])

        shuffled =
            ParseISP.normalize_isp2026_ev_subregional_energy(energy_source[[2, 1], :])
        @test shuffled == energy

        # A repeated scenario and subregion, or an unknown subregion, must fail rather than
        # double or drop EV energy.
        @test_throws ArgumentError ParseISP.normalize_isp2026_ev_subregional_energy(
            vcat(energy_source, energy_source[1:1, :]),
        )
        unknown = copy(energy_source)
        unknown.Subregion[1] = "UNKNOWN"
        @test_throws ArgumentError ParseISP.normalize_isp2026_ev_subregional_energy(unknown)
    end

    actual_workbook = normpath(
        joinpath(
            @__DIR__,
            "..",
            "data",
            "2026",
            "pisp-downloads",
            "2026-isp-inputs-and-assumptions-workbook.xlsm",
        ),
    )
    if isfile(actual_workbook)
        sources = _isp2026_test_sources(actual_workbook)
        energy_source = ParseISP.read_isp2026_ev_subregional_energy(sources)
        energy_row = only(
            filter(
                row ->
                    row.Region == "NSW" &&
                    row.Subregion == "CNSW" &&
                    row.Scenario == "Slower Growth",
                eachrow(energy_source),
            ),
        )
        @test energy_row.source_row == 15
        @test energy_row[Symbol("2025-26")] == 15.5242912084
        @test energy_row[Symbol("2054-55")] == 2357.9686019224

        v2g_capacity = ParseISP.normalize_isp2026_ev_v2g_capacity(
            ParseISP.read_isp2026_ev_v2g_capacity(sources),
        )
        v2g_depth = ParseISP.normalize_isp2026_ev_v2g_depth(
            ParseISP.read_isp2026_ev_v2g_depth(sources),
        )
        @test !any(ismissing, v2g_capacity.value)
        @test !any(ismissing, v2g_depth.value)

        ev_workbook = ParseISP.read_isp2026_ev_workbook(dirname(actual_workbook))
        profiles = ParseISP._isp2026_ev_profiles(ev_workbook)
        vehicle_numbers = ParseISP._isp2026_ev_vehicle_numbers(ev_workbook)
        charging_shares = ParseISP._isp2026_ev_charging_shares(ev_workbook)
        @test Set(vehicle_numbers.scenario) == Set([1, 2, 3])
        @test count(name -> startswith(String(name), "hh"), propertynames(profiles)) == 48
        @test "TOU Dynamic Charging" in charging_shares.charging_profile
        @test "TOU Dynamic Charging" ∉ profiles.charging_profile
        @test "Vehicle to Grid" in profiles.charging_profile
        @test "Vehicle to Home" in profiles.charging_profile

        bus_static = ParseISP.ParseISPtimeStatic()
        ParseISP.populate_bus_output!(
            bus_static.bus,
            ParseISP.mark_reference_buses!(
                ParseISP._build_isp2026_bus_rows(),
                sources,
                2026,
            ),
            ParseISP.StaticIDRegistry(ISP26()),
        )
        allocations = ParseISP.build_isp2026_ev_subregional_allocations(
            ParseISP.normalize_isp2026_ev_subregional_energy(
                ParseISP.read_isp2026_ev_subregional_energy(sources),
            ),
            bus_static.bus,
        )
        @test all(
            group -> isapprox(sum(group.share), 1.0; atol = 1e-12),
            groupby(allocations, [:scenario, :financial_year, :state]),
        )
    else
        @test_skip "2026 ISP inputs workbook is absent; real-cell EV assertions were not run"
    end
end
