using DataFrames
using Test

# Keep the test bus list grouped by NEM region.
#! format: off
const _ISP26_DEMAND_TEST_BUSES = [
    "NQ", "CQ", "GG", "SQ",
    "NNSW", "CNSW", "SNW", "SNSW",
    "MEL", "SEV", "WNV",
    "TAS",
    "CSA", "SESA", "NSA",
]
#! format: on

@testset "2026 ISP Demand static contract" begin
    rows = ParseISP._isp2026_demand_static_rows()
    @test rows.output_order == collect(1:15)
    @test rows.bus_name == _ISP26_DEMAND_TEST_BUSES
    @test rows.name == ["DEM_$(bus)" for bus in _ISP26_DEMAND_TEST_BUSES]
    @test rows.voll_per_mwh == fill(23200.0, length(_ISP26_DEMAND_TEST_BUSES))

    bus_ids =
        Dict(bus => 100 + index for (index, bus) in enumerate(_ISP26_DEMAND_TEST_BUSES))
    target = ParseISP.ParseISPtimeStatic().dem
    demand_ids = ParseISP.populate_demand_output!(
        target,
        rows,
        bus_ids,
        ParseISP.static_ids!(
            ParseISP.StaticIDRegistry(2026),
            :demand,
            String.(sort(rows, :output_order).name),
        ),
    )
    @test demand_ids == Dict(
        "DEM_$(bus)" => index for (index, bus) in enumerate(_ISP26_DEMAND_TEST_BUSES)
    )
    @test target.id_dem == collect(1:15)
    @test target.id_bus == collect(101:115)
    @test target.voll == fill(23200.0, length(_ISP26_DEMAND_TEST_BUSES))
end
