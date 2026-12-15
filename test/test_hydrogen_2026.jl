using DataFrames
using Dates
using Test
using XLSX

const _H2_TEST_FY = ParseISP._ISP26_FY_2025_2055

function _hydrogen_test_table!(sheet, top, value)
    sheet[top, 2], sheet[top, 3], sheet[top, 4] = "Subregion", "Region", "Scenario"
    for (column, fy) in enumerate(_H2_TEST_FY)
        sheet[top, column+4] = fy
    end
    row = top
    for scenario in ParseISP.ISP26_SCENARIOS, bus in ParseISP.ISP26_BUS_CONVENTION
        row += 1
        sheet[row, 2], sheet[row, 3], sheet[row, 4] =
            bus.name, bus.nem_region, scenario.label
        for column in eachindex(_H2_TEST_FY)
            sheet[row, column+4] = value(scenario.id, bus.name)
        end
    end
end

function _hydrogen_test_workbook(path)
    XLSX.openxlsx(path, mode = "w") do workbook
        sheet = XLSX.addsheet!(workbook, "Hydrogen demand - Domestic")
        _hydrogen_test_table!(sheet, 8, (s, b) -> s == 2 && b == "GG" ? 0.001 : 0.0)
        sheet = XLSX.addsheet!(workbook, "Hydrogen demand-Export&Commod")
        _hydrogen_test_table!(sheet, 60, (s, b) -> 0.0)
        _hydrogen_test_table!(sheet, 111, (s, b) -> s == 2 && b == "NSA" ? 0.876 : 0.0)
        sheet = XLSX.addsheet!(workbook, "Hydrogen monthly profiles")
        sheet[8, 2], sheet[8, 3] = "Month", "Scenario"
        row = 8
        for scenario in ParseISP.ISP26_SCENARIOS, month = 1:12
            row += 1
            sheet[row, 2], sheet[row, 3] = Dates.monthname(month), scenario.label
            for (column, fy) in enumerate(_H2_TEST_FY)
                sheet[8, column+3] = fy
                sheet[row, column+3] = 1 / 12
            end
        end
        sheet = XLSX.addsheet!(workbook, "Other hydrogen assumptions")
        sheet[10, 2], sheet[11, 2] =
            "Proton Exchange Membrane (PEM)", "Alkaline Electrolyser (AE)"
        for (column, fy) in enumerate(_H2_TEST_FY)
            sheet[9, column+2], sheet[10, column+2], sheet[11, column+2] = fy, 55.0, 50.0
        end
        sheet[34, 3], sheet[35, 2], sheet[35, 3] =
            "% of capacity", "All electrolysers", 0.054
    end
    specs = [
        s for s in ParseISP.source_specs(2026) if
        s isa ParseISP.XlsxSourceSpec && s.consumer == :read_isp2026_hydrogen_inputs
    ]
    return ParseISP.ISP2026InputsWorkbook(ParseISP.read_xlsx_sources(path, specs))
end

# One baseload and two flexible electrolysers in REZ S5, the unused S2 electrolyser, and an
# arc furnace, as the 2026 ISP PLEXOS models represent them.
const _H2_TEST_XML = """
<MasterDataSet>
$(join(("""
  <t_category>
    <category_id>$(id)</category_id>
    <class_id>14</class_id>
    <name>$(name)</name>
  </t_category>""" for (id, name) in (
    1 => "REZ Baseload Demand for Electrolysers Of All Types",
    2 => "REZ Flexible Electrolyser for Domestic H2 at SRRN",
    3 => "REZ Flexible Electrolyser for Green Commodities at REZs",
    4 => "Subregional Fixed Load Demand for Green Commodities for Arc Furnace",
)), "\n"))
$(join(("""
  <t_object>
    <object_id>$(id)</object_id>
    <class_id>$(class)</class_id>
    <name>$(name)</name>
    <category_id>$(category)</category_id>
  </t_object>""" for (id, class, name, category) in (
    (10, 14, "S5 in NSA Baseload for Electrolyser", 1),
    (11, 14, "S5 to NSA Flexible Electrolyser Purchaser Domestic", 2),
    (12, 14, "S5 to S5 Flexible Electrolyser Purchaser Green Commodities", 3),
    (13, 14, "S2 to NSA Flexible Electrolyser Purchaser Green Commodities", 3),
    (14, 14, "NSA Fixed Load for Arc Furnace for Green Commodities", 4),
    (20, 24, "NSA", 9),
    (30, 77, "NSA H2 Domestic Consumption Purchaser", 9),
    (31, 77, "S5 H2 Green Commodities Consumption Purchaser", 9),
)), "\n"))
$(join(("""
  <t_membership>
    <membership_id>$(id)</membership_id>
    <parent_class_id>$(parent_class)</parent_class_id>
    <parent_object_id>$(parent)</parent_object_id>
    <child_class_id>$(child_class)</child_class_id>
    <child_object_id>$(child)</child_object_id>
  </t_membership>""" for (id, parent_class, parent, child_class, child) in (
    (100, 1, 1, 14, 11),
    (101, 1, 1, 14, 12),
    (102, 1, 1, 14, 13),
    ((200 + object, 14, object, 24, 20) for object = 10:14)...,
    (300, 14, 11, 77, 30),
    (301, 14, 12, 77, 31),
)), "\n"))
  <t_property>
    <property_id>7</property_id>
    <name>Max Load</name>
  </t_property>
$(join(("""
  <t_data>
    <data_id>$(id)</data_id>
    <membership_id>$(membership)</membership_id>
    <property_id>7</property_id>
    <value>$(value)</value>
  </t_data>
  <t_date_from>
    <data_id>$(id)</data_id>
    <date>2030-07-01T00:00:00</date>
  </t_date_from>""" for (id, membership, value) in ((1, 100, 10.0), (2, 101, 30.0), (3, 102, 0.0))), "\n"))
</MasterDataSet>
"""

@testset "2026 ISP hydrogen electrolysers" begin
    mktempdir() do root
        path = ParseISP._isp_model_path(root, 2026, 2)
        mkpath(dirname(path))
        write(path, _H2_TEST_XML)
        rows = ParseISP._isp2026_electrolyser_rows(root, 2)
        lmax = ParseISP._isp2026_electrolyser_lmax(root, rows, [2], [2030])
        # The unused S2 electrolyser and the arc furnace are not electrolysers in a demand.
        @test rows.name == [
            "S5 in NSA Baseload for Electrolyser",
            "S5 to NSA Flexible Electrolyser Purchaser Domestic",
            "S5 to S5 Flexible Electrolyser Purchaser Green Commodities",
        ]
        @test rows.type == ["BASELOAD", "DOMESTIC", "COMMODITIES"]
        @test all(==("S5"), rows.id_rez) && all(==("NSA"), rows.bus)
        @test isequal(
            rows.demand,
            [
                missing,
                "NSA H2 Domestic Consumption Purchaser",
                "S5 H2 Green Commodities Consumption Purchaser",
            ],
        )
        @test lmax == Dict((2, rows.name[2], 2030) => 10.0, (2, rows.name[3], 2030) => 30.0)
        # `lmax` summed per subregion and use may exceed Core capacity but not fall below it;
        # SA REZ S5 counts as NSA.
        core = DataFrame(
            "scenario_id" => [2, 2],
            "subregions" => ["NSA", "NSA"],
            "Technology" => ["Domestic", "Green commodities"],
            "2030-31" => [10.0, 29.9],
        )
        @test ParseISP._isp2026_check_hydrogen_capacity(rows, lmax, core) === nothing
        core[2, "2030-31"] = 30.1
        @test_throws ArgumentError ParseISP._isp2026_check_hydrogen_capacity(
            rows,
            lmax,
            core,
        )
        # Baseload is the balance of plant on the REZ's whole flexible capacity.
        @test ParseISP._isp2026_hydrogen_baseload(rows, lmax, 0.054) ==
              Dict((2, rows.name[1], 2030) => 0.054 * 40.0)

        # Baseload serves no hydrogen demand; each demand gets its own `id_hdem`.
        ts = ParseISP.ParseISPtimeStatic()
        ParseISP.populate_hydrogen_output!(
            ts,
            (; rows),
            Dict("NSA" => 7),
            ParseISP.StaticIDRegistry(2026),
        )
        @test isequal(ts.electrolyser.id_hdem, [missing, 1, 2])
    end
end

@testset "2026 ISP hydrogen IASR inputs" begin
    mktempdir() do root
        inputs = ParseISP.read_isp2026_hydrogen_inputs(
            _hydrogen_test_workbook(joinpath(root, "inputs.xlsx")),
        )
        @test inputs.hydrogen_mt[(2, "GG", "Domestic", 2030)] == 0.001
        @test inputs.hydrogen_mt[(2, "GG", "Green Commodities", 2030)] == 0.0
        @test inputs.kwh_per_kg[2030] == 50.0
        @test inputs.balance_of_plant == 0.054
        @test inputs.monthly_share[(2, 1, 2030)] ≈ 1 / 12
        @test inputs.green_steel_twh[(2, "NSA", 2030)] == 0.876
    end
end

@testset "2026 ISP hydrogen energy and arc-furnace load" begin
    demand(place, use) = "$(place) H2 $(use) Consumption Purchaser"
    sa = [demand(rez, "Green Commodities") for rez in ("S1", "S3", "S5", "S7")]
    demands = Set([demand("CQ", "Domestic"), sa...])
    inputs = (
        hydrogen_mt = Dict(
            (2, "CQ", "Domestic", 2030) => 0.002,
            (2, "GG", "Domestic", 2030) => 0.001,
            (2, "NSA", "Green Commodities", 2030) => 0.010,
            (2, "CSA", "Green Commodities", 2030) => 0.002,
        ),
        kwh_per_kg = Dict(2030 => 50.0),
        monthly_share = Dict((2, month, 2030) => month / 78 for month = 1:12),
        green_steel_twh = Dict(
            (2, "NSA", 2032) => 0.876,
            (2, "NSA", 2035) => 0.8784,
            (2, "GG", 2032) => 0.0,
        ),
    )
    values = ParseISP._isp2026_hydrogen_energy(inputs, demands, [1, 2], [2030])
    energy(scenario, name, date) = values[(scenario, name, date)]
    # Mt × kWh/kg × 10⁶ gives MWh; GG domestic is consumed in CQ.
    @test energy(2, demand("CQ", "Domestic"), Date(2031, 1, 1)) ≈ 0.003 * 50e6 * 1 / 78
    @test energy(2, demand("CQ", "Domestic"), Date(2030, 7, 1)) ≈ 0.003 * 50e6 * 7 / 78
    # SA green commodities is split 10:30:50:10 across the four REZs.
    @test [energy(2, name, Date(2031, 6, 1)) for name in sa] ≈ [0.1, 0.3, 0.5, 0.1] .* (0.012 * 50e6 * 6 / 78)
    @test energy(1, sa[1], Date(2031, 6, 1)) == 0.0

    # FY2035-36 contains 29 February, so it has 8,784 h; FY2032-33 has 8,760 h. GG has no
    # green-steel electricity, so it has no load.
    @test ParseISP._isp2026_furnace_load(inputs, [2032, 2035]) ==
          Dict((2, "DEM_NSA", 2032) => 100.0, (2, "DEM_NSA", 2035) => 100.0)
end

@testset "2026 ISP hydrogen energy fitted within lmax" begin
    # Two flexible electrolysers of 6 and 4 MW serve demand D, so a 30-day month holds
    # 7,200 MWh and a 31-day month 7,440 MWh. The baseload row serves no demand.
    rows = DataFrame(name = ["BASE", "A", "B"], demand = [missing, "D", "D"])
    lmax = Dict((2, "A", 2030) => 6.0, (2, "B", 2030) => 4.0)
    months = Date(2030, 7, 1):Month(1):Date(2031, 6, 1)
    given = Dict(
        Date(2030, 8, 1) => 7_340.0,
        Date(2030, 9, 1) => 7_800.0,
        Date(2030, 12, 1) => 7_640.0,
        Date(2031, 5, 1) => 7_440.0,
        Date(2031, 6, 1) => 7_500.0,
    )
    energy = Dict((2, "D", date) => get(given, date, 0.0) for date in months)
    ParseISP._isp2026_fit_hydrogen_energy!(energy, rows, lmax, [2030])
    expected = Dict(
        # September's 600 MWh excess splits evenly, but August has room for only 100.
        Date(2030, 8, 1) => 7_440.0,
        Date(2030, 9, 1) => 7_200.0,
        Date(2030, 10, 1) => 500.0,
        # December's 200 MWh excess has room on both sides, so each side gets half.
        Date(2030, 11, 1) => 100.0,
        Date(2030, 12, 1) => 7_440.0,
        Date(2031, 1, 1) => 100.0,
        # June's 300 MWh cannot cross into July 2031 and May is full, so it goes to April.
        Date(2031, 4, 1) => 300.0,
        Date(2031, 5, 1) => 7_440.0,
        Date(2031, 6, 1) => 7_200.0,
    )
    @test all(energy[(2, "D", date)] ≈ get(expected, date, 0.0) for date in months)
    @test sum(energy[(2, "D", date)] for date in months) ≈ sum(values(given))
end

@testset "2024 ISP requests no arc-furnace or electrolyser load" begin
    tables = [
        :dem_load,
        :dem_furnace,
        :electrolyser_lmax,
        :electrolyser_load,
        :electrolyser_energy,
    ]
    @test ParseISP._isp_request_tables(Val(2024), tables, [10]) == [:dem_load]
end
