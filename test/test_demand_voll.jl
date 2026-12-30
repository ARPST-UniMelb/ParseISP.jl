using Test

# Each region has its own value, so a Bus that takes another region's value fails.
const _DEMAND_VOLL_TEST_CELLS = Any[
    missing "New South Wales" "Queensland" "South Australia" "Tasmania" "Victoria"
    "Value of customer reliability" 1.0 2.0 3.0 4.0 5.0
]

@testset "Demand voll is the VCR of the NEM region of each Bus" begin
    for (edition, year, workbook_type, bus_rows, expected) in (
        (
            ISP24(),
            2024,
            ParseISP.ISP2024InputsWorkbook,
            ParseISP._build_isp2024_bus_rows(),
            ["NQ" => 2.0, "SNSW" => 1.0, "VIC" => 5.0, "TAS" => 4.0, "SESA" => 3.0],
        ),
        (
            ISP26(),
            2026,
            ParseISP.ISP2026InputsWorkbook,
            ParseISP._build_isp2026_bus_rows(),
            ["NQ" => 2.0, "SNSW" => 1.0, "WNV" => 5.0, "TAS" => 4.0, "NSA" => 3.0],
        ),
    )
        workbook = workbook_type(
            Dict(
                :financial_parameters_value_of_customer_reliability => (
                    cells = _DEMAND_VOLL_TEST_CELLS,
                    title = nothing,
                    notes = String[],
                ),
            ),
        )
        rows = ParseISP.build_demand_identity_rows(
            bus_rows;
            voll_by_area = ParseISP.read_value_of_customer_reliability(workbook, year),
            price_cap_per_mwh = 10.0,
        )
        voll = Dict(zip(rows.bus_name, rows.voll_per_mwh))
        @test all(voll[bus] == value for (bus, value) in expected)
        @test !any(rows.icl)

        target = ParseISP.ParseISPtimeStatic().dem
        ParseISP.populate_demand_output!(
            target,
            rows,
            Dict(bus => index for (index, bus) in enumerate(rows.bus_name)),
            ParseISP.static_ids!(ParseISP.StaticIDRegistry(edition), :demand, rows.name),
        )
        @test target.voll == rows.voll_per_mwh
        @test all(==(10.0), target.price_cap)
    end
end
