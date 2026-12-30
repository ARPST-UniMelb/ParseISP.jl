using DataFrames
using Test

const _ISP26_EXPECTED_BUS_NAMES = [
    "NQ",
    "CQ",
    "GG",
    "SQ",
    "NNSW",
    "CNSW",
    "SNW",
    "SNSW",
    "MEL",
    "SEV",
    "WNV",
    "TAS",
    "CSA",
    "SESA",
    "NSA",
]

@testset "2026 ISP Bus contract" begin
    rows = DataFrame(
        output_order = [2, 1],
        name = ["B2", "B1"],
        alias = ["Alias 2", "Alias 1"],
        active = [false, true],
        latitude = [2.0, 1.0],
        longitude = [20.0, 10.0],
        id_area = [2, 1],
        ref = [false, true],
    )
    target = ParseISP.ParseISPtimeStatic().bus
    returned_ids =
        ParseISP.populate_bus_output!(target, rows, ParseISP.StaticIDRegistry(ISP26()))
    @test returned_ids == Dict("B1" => 1, "B2" => 2)
    @test target.id_bus == [1, 2]
    @test target.name == ["B1", "B2"]
end

@testset "2026 Generator semantic identity seed ordering is technology-first" begin
    bus_rows = DataFrame(output_order = [2, 1], name = ["NNSW", "NQ"], id_area = [2, 1])
    bus_ids = Dict("NQ" => 40, "NNSW" => 3)
    rows = DataFrame(
        output_order = collect(1:7),
        asset_key = [
            "CANDIDATE",
            "FIX_HYDRO",
            "FIX_SOLAR_TYPE_A",
            "FIX_SOLAR_NQ_Z",
            "FIX_SOLAR_NQ_A",
            "FIX_SOLAR_NNSW_A",
            "FIX_SOLAR_NNSW_WIND",
        ],
        name = ["Candidate", "Hydro", "Type A", "Zeta", "Alpha", "Alpha", "Wind"],
        alias = fill("alias", 7),
        tech = ["AAA", "Hydro", "Solar", "Solar", "Solar", "Solar", "Solar"],
        type = ["AAA", "Turbine", "Battery", "PV", "PV", "PV", "PV"],
        fuel = ["AAA", "Water", "Wind", "Solar", "Solar", "Solar", "Wind"],
        investment = [true, false, false, false, false, false, false],
        id_bus = [3, 3, 3, 40, 40, 3, 3],
    )
    sorted = ParseISP._static_sort_generator_rows(rows, bus_rows, bus_ids)
    @test sorted.asset_key == [
        "FIX_HYDRO",
        "FIX_SOLAR_TYPE_A",
        "FIX_SOLAR_NQ_A",
        "FIX_SOLAR_NQ_Z",
        "FIX_SOLAR_NNSW_A",
        "FIX_SOLAR_NNSW_WIND",
        "CANDIDATE",
    ]
    @test sorted.output_order == collect(1:nrow(sorted))

    # A row without a type must fail rather than sort to an arbitrary position.
    missing_type = copy(rows)
    missing_type[1, :type] = ""
    @test_throws ArgumentError ParseISP._static_sort_generator_rows(
        missing_type,
        bus_rows,
        bus_ids,
    )
end

@testset "2026 ISP Bus normalized inputs" begin
    rows = ParseISP._build_isp2026_bus_rows()
    @test rows.output_order == collect(1:15)
    @test rows.name == _ISP26_EXPECTED_BUS_NAMES
end
