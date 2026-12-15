using Test

@testset "2024 ISP Demand VOLL convention" begin
    rows = ParseISP._isp2024_demand_static_rows()
    @test !isempty(rows)
    @test all(==(17500.0), rows.voll_per_mwh)

    bus_ids = Dict(bus => index for (index, bus) in enumerate(rows.bus_name))
    registry = ParseISP.StaticIDRegistry(2024)
    demand_ids = ParseISP.static_ids!(registry, :demand, rows.name)
    target = ParseISP.ParseISPtimeStatic().dem
    ParseISP.populate_demand_output!(target, rows, bus_ids, demand_ids)
    @test target.voll == fill(17500.0, length(rows.voll_per_mwh))
end
