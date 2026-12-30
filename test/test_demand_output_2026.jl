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
    rows = ParseISP.build_demand_identity_rows(
        ParseISP._build_isp2026_bus_rows();
        voll_by_area = Dict(id => 1.0 for id in values(ParseISP.AREA_ID_BY_NAME)),
        price_cap_per_mwh = 1.0,
    )
    @test rows.output_order == collect(1:15)
    @test rows.bus_name == _ISP26_DEMAND_TEST_BUSES
    @test rows.name == ["DEM_$(bus)" for bus in _ISP26_DEMAND_TEST_BUSES]

    bus_ids =
        Dict(bus => 100 + index for (index, bus) in enumerate(_ISP26_DEMAND_TEST_BUSES))
    target = ParseISP.ParseISPtimeStatic().dem
    demand_ids = ParseISP.populate_demand_output!(
        target,
        rows,
        bus_ids,
        ParseISP.static_ids!(
            ParseISP.StaticIDRegistry(ISP26()),
            :demand,
            String.(sort(rows, :output_order).name),
        ),
    )
    @test demand_ids == Dict(
        "DEM_$(bus)" => index for (index, bus) in enumerate(_ISP26_DEMAND_TEST_BUSES)
    )
    @test target.id_dem == collect(1:15)
    @test target.id_bus == collect(101:115)
end
