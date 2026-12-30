using DataFrames
using Dates
using Test

# The build passes `reference_year`; these tests default to the edition's synthetic one.
_isp2026_generator_inflow(problems, ts, inputs; reference_year = 5000) =
    ParseISP._isp_generator_hydro_inflow(ISP26(), problems, ts, inputs; reference_year)
_isp2026_ess_inflow(problems, ts, inputs; reference_year = 5000) =
    ParseISP._isp_ess_hydro_inflow(ISP26(), problems, ts, inputs; reference_year)

function _isp2026_hydro_static_stub(rows = NamedTuple[]; ess_rows = NamedTuple[])
    ts = ParseISPtimeStatic()
    if !isempty(rows)
        ts.gen = DataFrame(
            id_gen = [row.id_gen for row in rows],
            name = [row.name for row in rows],
            alias = [row.alias for row in rows],
            fuel = [row.fuel for row in rows],
            pmax = [row.pmax for row in rows],
            capacity = [row.pmax for row in rows],
            n = [row.n for row in rows],
        )
    end
    if !isempty(ess_rows)
        ts.ess = DataFrame(
            id_ess = [row.id_ess for row in ess_rows],
            alias = [row.alias for row in ess_rows],
            emax = [row.emax for row in ess_rows],
            n = [row.n for row in ess_rows],
        )
    end
    return ts
end

function _isp2026_hydro_trace_stub(asset, dates, values; scenario_id = 1)
    return DataFrame(
        source_file = fill("stub.csv", length(dates)),
        source_row = collect(2:(length(dates)+1)),
        scenario_id = fill(scenario_id, length(dates)),
        scenario = fill("Step Change", length(dates)),
        hydro_asset = fill(asset, length(dates)),
        reference_year = fill(5000, length(dates)),
        source_unit = Union{Missing,String}[missing for _ in dates],
        Year = [year(d) for d in dates],
        Month = [month(d) for d in dates],
        Day = [day(d) for d in dates],
        Inflows = values,
    )
end

function _isp2026_hydro_half_hourly_stub(asset, date, values)
    table = DataFrame(
        source_file = ["stub.csv"],
        source_row = [2],
        scenario_id = [1],
        scenario = ["Step Change"],
        hydro_asset = [asset],
        reference_year = [5000],
        source_unit = Union{Missing,String}[missing],
        Year = [year(date)],
        Month = [month(date)],
        Day = [day(date)],
    )
    for (index, column) in enumerate(Symbol.(lpad.(string.(1:48), 2, '0')))
        table[!, column] = [values[index]]
    end
    return table
end

function _isp2026_hydro_inflow_sink()
    return DataFrame(
        source_file = String[],
        source_row = Int[],
        scenario = Int[],
        inflow_group = String[],
        date = DateTime[],
        equivalent_mw = Float64[],
    )
end

@testset "2026 ISP hydro inflow conversion" begin
    inflows = _isp2026_hydro_inflow_sink()
    table = _isp2026_hydro_trace_stub("Tasmania", [Date(2030, 1, 1)], [10.0])
    ParseISP._hydro_inflow_rows!(
        inflows,
        table,
        "stub.csv",
        1,
        "Tasmania",
        value -> value * 3.6,
    )
    @test inflows.equivalent_mw == [36.0]

    # Every half-hour differs, so averaging or reordering would change the result.
    rates = Float64.(1:48) .^ 2
    half_hourly = _isp2026_hydro_half_hourly_stub("Blowering", Date(2030, 1, 1), rates)
    native = _isp2026_hydro_inflow_sink()
    ParseISP._isp2026_hydro_half_hourly_rows!(
        native,
        half_hourly,
        "stub.csv",
        1,
        "B",
        0.651,
        30,
    )
    @test native.date ==
          collect(DateTime(2030, 1, 1):Minute(30):DateTime(2030, 1, 1, 23, 30))
    @test native.equivalent_mw == rates .* 0.651
    hourly = _isp2026_hydro_inflow_sink()
    ParseISP._isp2026_hydro_half_hourly_rows!(
        hourly,
        half_hourly,
        "stub.csv",
        1,
        "B",
        0.651,
        60,
    )
    @test hourly.date == collect(DateTime(2030, 1, 1):Hour(1):DateTime(2030, 1, 1, 23))
    @test hourly.equivalent_mw == [(rates[k] + rates[k+1]) / 2 * 0.651 for k = 1:2:47]
end

@testset "a hydro storage that feeds an ESS is read onto its own table, not the generator one" begin
    mktempdir() do directory
        hydro_dir = mkpath(joinpath(directory, "Traces", "hydro"))
        write(
            joinpath(hydro_dir, "MonthlyNaturalInflow_Tasmania_RefYear5000_Flat.csv"),
            "Year,Month,Day,Inflows\n2030,1,1,10.0\n2030,2,1,20.0\n",
        )
        write(
            joinpath(hydro_dir, "MonthlyNaturalInflow_Tantangara_RefYear5000_Flat.csv"),
            "Year,Month,Day,1\n2030,1,1,5.0\n2030,1,2,5.0\n",
        )
        loaded = ParseISP._isp2026_hydro_inflows(directory, [1])
        @test unique(loaded.gen.inflow_group) == ["Tasmania"]
        tasmania = ParseISP._isp2026_hydro_efficiency("Tasmania")
        @test loaded.gen.equivalent_mw == [10.0 * tasmania, 20.0 * tasmania]
        @test unique(loaded.ess.inflow_group) == ["Tantangara"]
        tantangara = ParseISP._isp2026_hydro_efficiency("Tantangara")
        # A monthly trace keeps one row per month.
        @test loaded.ess.equivalent_mw == [5.0 * tantangara]

        # A trace for a storage that maps to no generator and no ESS must fail rather than
        # drop its inflow.
        write(
            joinpath(hydro_dir, "MonthlyNaturalInflow_NotAStorage_RefYear5000_Flat.csv"),
            "Year,Month,Day,1\n2030,1,1,10.0\n",
        )
        @test_throws ArgumentError ParseISP._isp2026_hydro_inflows(directory, [1])
    end
end

@testset "2026 ISP negative inflow is netted by default and kept on request" begin
    mktempdir() do directory
        hydro_dir = mkpath(joinpath(directory, "Traces", "hydro"))
        # The first two gaps are 31 days (July and August) and the final row repeats the
        # preceding gap, so all three rows weigh the same.
        write(
            joinpath(hydro_dir, "MonthlyNaturalInflow_Tasmania_RefYear5000_Flat.csv"),
            "Year,Month,Day,Inflows\n2030,7,1,10.0\n2030,8,1,-4.0\n2030,9,1,6.0\n",
        )
        tasmania = ParseISP._isp2026_hydro_efficiency("Tasmania")
        netted = ParseISP.read_isp2026_hydro_inflow_sources(directory, [1])
        @test netted.gen.equivalent_mw ≈ [7.5, 0.0, 4.5] .* tasmania
        kept = ParseISP.read_isp2026_hydro_inflow_sources(
            directory,
            [1];
            net_negative_hydro_inflow = false,
        )
        @test kept.gen.equivalent_mw == [10.0, -4.0, 6.0] .* tasmania
    end
end

@testset "2026 ISP hydro schedules reach the shared builders" begin
    ts = _isp2026_hydro_static_stub([
        (
            id_gen = 1,
            name = "Gordon",
            alias = "GO181-1",
            fuel = "Water",
            pmax = 144.0,
            n = 1,
        ),
        # A committed unit starts at zero static units.
        (
            id_gen = 2,
            name = "Gordon",
            alias = "GO182-2",
            fuel = "Water",
            pmax = 144.0,
            n = 0,
        ),
        (
            id_gen = 3,
            name = "Bogong / Mackay",
            alias = "BOGONG1",
            fuel = "Water",
            pmax = 70.0,
            n = 1,
        ),
    ])
    inputs = (
        gen = DataFrame(
            source_file = ["stub.csv", "stub.csv"],
            source_row = [2, 3],
            scenario = [1, 1],
            inflow_group = ["Tasmania", "Tasmania"],
            date = [DateTime(2030, 1, 1), DateTime(2030, 1, 2)],
            equivalent_mw = [48.0, 96.0],
        ),
        annual = DataFrame(
            source_file = ["stub.csv"],
            source_row = [2],
            scenario = [1],
            constraint = ["BOGONG1"],
            financial_year_start = [2029],
            annual_energy_gwh = [8.76],
        ),
        seasonal_columns = String[],
    )
    inputs = ParseISP._isp_bind_hydro_inflow_inputs(ISP26(), inputs, ts)
    problems = DataFrame(
        scenario = [1],
        dstart = [DateTime(2030, 1, 1)],
        dend = [DateTime(2030, 1, 1, 23)],
    )
    rows = _isp2026_generator_inflow(problems, ts, inputs)

    @testset "a group's inflow splits across its units by capacity, whatever their static n" begin
        @test rows[rows.id_gen .== 1, :value] == [24.0]
        @test rows[rows.id_gen .== 2, :value] == [24.0]
    end

    @testset "an annual limit from 1 July opens a January window" begin
        # FY2029-30 has 8,760 hours, so 8.76 GWh is 1 MW.
        @test rows[rows.id_gen .== 3, :date] == [DateTime(2030, 1, 1)]
        @test rows[rows.id_gen .== 3, :value] == [1.0]
    end

    @testset "an inflow group with rows but no generator is rejected" begin
        # The shared builder walks the asset table, so a group the static build no longer
        # carries would contribute nothing and raise nothing.
        orphaned = merge(
            inputs,
            (
                gen = DataFrame(
                    source_file = ["stub.csv"],
                    source_row = [2],
                    scenario = [1],
                    inflow_group = ["Poatina"],
                    date = [DateTime(2030, 1, 1)],
                    equivalent_mw = [48.0],
                ),
            ),
        )
        @test_throws ArgumentError _isp2026_generator_inflow(problems, ts, orphaned)
    end

    @testset "a window that starts before the first inflow is rejected" begin
        # Without a row at or before the window start, the window would open with no inflow.
        late = (
            gen = DataFrame(
                source_file = "stub.csv",
                source_row = 2,
                scenario = 1,
                inflow_group = "Tasmania",
                date = DateTime(2030, 6, 27),
                equivalent_mw = 10.0,
            ),
            ess = _isp2026_hydro_inflow_sink(),
        )
        @test_throws ArgumentError ParseISP._isp2026_hydro_require_window_start(
            late,
            (tag = "26062030-01072030", dstart = DateTime(2030, 6, 26)),
        )
    end
end

@testset "2026 ISP ESS hydro inflow splits by emax, not equally" begin
    ts = _isp2026_hydro_static_stub(;
        ess_rows = [
            (id_ess = 1, alias = "SNO2PH01", emax = 40000.0, n = 0),
            (id_ess = 2, alias = "SNO2PH02", emax = 20000.0, n = 0),
            (id_ess = 3, alias = "SNO2PH03", emax = 20000.0, n = 0),
            (id_ess = 4, alias = "SNO2PH04", emax = 20000.0, n = 0),
            (id_ess = 5, alias = "SNO2PH05", emax = 20000.0, n = 0),
            (id_ess = 6, alias = "SNO2PH06", emax = 20000.0, n = 0),
        ],
    )
    inputs = (
        ess = DataFrame(
            source_file = ["stub.csv"],
            source_row = [2],
            scenario = [1],
            inflow_group = ["Tantangara"],
            date = [DateTime(2030, 1, 1)],
            equivalent_mw = [10.0 * 5.713],
        ),
    )
    inputs = ParseISP._isp_bind_hydro_inflow_inputs(ISP26(), inputs, ts)
    problems = DataFrame(
        scenario = [1],
        dstart = [DateTime(2030, 1, 1)],
        dend = [DateTime(2030, 1, 1, 23)],
    )
    rows = _isp2026_ess_inflow(problems, ts, inputs)
    # emax 40000:20000×5 gives unit 1 two sevenths of the total and each other unit one.
    @test sort(rows, :id_ess).value ≈ 10.0 * 5.713 .* [2, 1, 1, 1, 1, 1] ./ 7
end

@testset "2026 ISP hydro inflow applies one coefficient and conserves the group total" begin
    # Two of Gordon's units with unequal capacity share one storage's trace.
    ts = _isp2026_hydro_static_stub([
        (
            id_gen = 1,
            name = "Gordon",
            alias = "GO181-1",
            fuel = "Water",
            pmax = 150.0,
            n = 1,
        ),
        (
            id_gen = 2,
            name = "Gordon",
            alias = "GO182-2",
            fuel = "Water",
            pmax = 50.0,
            n = 1,
        ),
    ])
    inflows = _isp2026_hydro_inflow_sink()
    ParseISP._hydro_inflow_rows!(
        inflows,
        _isp2026_hydro_trace_stub(
            "Tasmania",
            [Date(2030, 1, 1), Date(2030, 1, 2)],
            [40.0, 8.0],
        ),
        "stub.csv",
        1,
        "Tasmania",
        value -> value * 2.5,
    )
    inputs = (
        gen = inflows,
        ess = _isp2026_hydro_inflow_sink(),
        annual = ParseISP._empty_hydro_annual_limits(),
        seasonal_columns = String[],
    )
    inputs = ParseISP._isp_bind_hydro_inflow_inputs(ISP26(), inputs, ts)
    problems = DataFrame(
        scenario = [1],
        dstart = [DateTime(2030, 1, 1)],
        dend = [DateTime(2030, 1, 2, 23, 30)],
    )
    rows = _isp2026_generator_inflow(problems, ts, inputs)
    # 40 m³/s × 2.5 MW per m³/s is 100 MW, split 150:50; a second coefficient would show.
    @test rows[rows.id_gen .== 1, :value] == [75.0, 15.0]
    @test rows[rows.id_gen .== 2, :value] == [25.0, 5.0]
end

function _isp2026_hydro_library_stub(rows)
    inflows = _isp2026_hydro_inflow_sink()
    for (group, date, value) in rows
        push!(inflows, ("stub.csv", 2, 1, group, date, value))
    end
    return ParseISP._hydro_year_library(inflows, ISP26())
end

_isp2026_hydro_window(dstart, dend; tstep = 30) =
    DataFrame(scenario = [1], dstart = [dstart], dend = [dend], tstep = [tstep])

_isp2026_hydro_trace_dir(directory) = mkpath(joinpath(directory, "Traces", "hydro"))

@testset "2026 ISP MaxEnergyYear rows name the financial year they end" begin
    mktempdir() do directory
        trace_dir = _isp2026_hydro_trace_dir(directory)
        write(
            joinpath(trace_dir, "MaxEnergyYear_RefYear5000_Flat.csv"),
            "Year,BOGONG1\n2027,8.76\n2028,17.52\n",
        )
        annual = ParseISP._isp2026_hydro_annual_limits(directory, [1]).annual
        # Row 2027 is FY2026-27, which holds the 2010-11 hydrological year.
        @test annual.financial_year_start == [2026, 2027]
        @test ParseISP._isp_hydro_clock_year.(Ref(ISP26()), annual.financial_year_start) ==
              [2011, 2012]
    end
end

@testset "2026 ISP inputs keep the source rates for other reference years" begin
    mktempdir() do directory
        write(
            joinpath(
                _isp2026_hydro_trace_dir(directory),
                "MonthlyNaturalInflow_Tasmania_RefYear5000_Flat.csv",
            ),
            "Year,Month,Day,Inflows\n2030,7,1,10.0\n2030,8,1,-4.0\n2030,9,1,6.0\n",
        )
        tasmania = ParseISP._isp2026_hydro_efficiency("Tasmania")
        @test ParseISP.read_isp2026_hydro_inflow_sources(directory, [1]).library === nothing
        both = ParseISP.read_isp2026_hydro_inflow_sources(
            directory,
            [1];
            reference_years = [5000, 2017],
        )
        # Reference year 5000 nets the whole trace; the library keeps the source rates.
        @test both.gen.equivalent_mw ≈ [7.5, 0.0, 4.5] .* tasmania
        @test both.library.gen.equivalent_mw == [10.0, -4.0, 6.0] .* tasmania
        @test both.library.gen.financial_year_start == [2030, 2030, 2030]
        # Without reference year 5000 the released series is never netted.
        other = ParseISP.read_isp2026_hydro_inflow_sources(
            directory,
            [1];
            reference_years = [2017],
        )
        @test other.library.gen.equivalent_mw == [10.0, -4.0, 6.0] .* tasmania
    end
end

@testset "2026 ISP inflow takes the climate factor of its area and financial year before netting" begin
    mktempdir() do directory
        trace_dir = _isp2026_hydro_trace_dir(directory)
        for storage in ("Tasmania", "Tumut")
            write(
                joinpath(trace_dir, "MonthlyNaturalInflow_$(storage)_RefYear5000_Flat.csv"),
                "Year,Month,Day,Inflows\n2030,5,1,10.0\n2030,7,1,-4.0\n2030,9,1,8.0\n",
            )
        end
        write(
            joinpath(trace_dir, "MaxEnergyYear_RefYear5000_Flat.csv"),
            "Year,GO181-1,BARRON-1,DARTM1\n2031,100.0,100.0,100.0\n",
        )
        climate_scalars = Dict(
            ("Tasmania", 1) => Dict(2029 => 0.5, 2030 => 0.75, 2031 => 0.6),
            ("North Queensland", 1) => Dict(2031 => 1.0),
            ("South QLD, NSW, VIC", 1) => Dict(2029 => 0.9, 2030 => 0.8, 2031 => 0.7),
        )
        read(; kwargs...) = ParseISP.read_isp2026_hydro_inflow_sources(
            directory,
            [1];
            cascade_hydro_inflow = false,
            climate_scalars,
            kwargs...,
        )
        mw(table, group) = table[table.inflow_group .== group, :equivalent_mw]
        tasmania = ParseISP._isp2026_hydro_efficiency("Tasmania")
        tumut = ParseISP._isp2026_hydro_efficiency("Tumut")

        scaled = read(; net_negative_hydro_inflow = false, reference_years = [5000, 2014])
        # May lies in FY2029-30, July and September in FY2030-31.
        @test mw(scaled.gen, "Tasmania") ≈ [5.0, -3.0, 6.0] .* tasmania
        @test mw(scaled.gen, "Tumut") ≈ [9.0, -3.2, 6.4] .* tumut
        # The limits are for FY2030-31 and take the 2031-32 factor, as AEMO's 2024 ISP limits do.
        @test Dict(scaled.annual.constraint .=> scaled.annual.annual_energy_gwh) ==
              Dict("GO181-1" => 60.0, "BARRON-1" => 100.0, "DARTM1" => 70.0)
        # The library keeps the source rates, and a target year takes its own scalar.
        @test mw(scaled.library.gen, "Tasmania") == [10.0, -4.0, 8.0] .* tasmania
        target = ParseISP._reference_hydro_inflows(
            ISP26(),
            filter(:inflow_group => ==("Tasmania"), scaled.library.gen),
            _isp2026_hydro_window(DateTime(2040, 9, 1), DateTime(2040, 9, 1, 23, 30)),
            ParseISP._isp_hydro_clock_year(ISP26(), 2030);
            net = false,
            climate_scalars = Dict(("Tasmania", 1) => Dict(2039 => 1.0, 2040 => 0.25)),
        )
        @test last(target.equivalent_mw) ≈ 2.0 * tasmania
        # Netting runs on the scaled rates, so it conserves the scaled volume.
        weights =
            Dates.value.(Day.([Date(2030, 7, 1) - Date(2030, 5, 1), Day(62), Day(62)]))
        netted = read(; net_negative_hydro_inflow = true)
        @test sum(mw(netted.gen, "Tasmania") .* weights) ≈
              sum([5.0, -3.0, 6.0] .* weights) * tasmania
    end
end

@testset "2026 ISP hydrological years move onto target years by calendar date" begin
    @testset "29 February is dropped for a target year without one" begin
        # FY2027-28 holds 29 February 2028; FY2028-29 has no 29 February.
        rows = _isp2026_hydro_library_stub([
            ("Tasmania", DateTime(2028, 2, 28), 1.0),
            ("Tasmania", DateTime(2028, 2, 29), 2.0),
            ("Tasmania", DateTime(2028, 3, 1), 3.0),
        ])
        series = ParseISP._shift_hydro_year!(_isp2026_hydro_inflow_sink(), rows, 2027, 2028)
        @test series.date == [DateTime(2029, 2, 28), DateTime(2029, 3, 1)]
        @test series.equivalent_mw == [1.0, 3.0]
    end

    @testset "a target year with 29 February repeats 28 February's rows" begin
        # FY2026-27 has no 29 February; FY2027-28 holds 29 February 2028.
        rows = _isp2026_hydro_library_stub([
            ("Tasmania", DateTime(2027, 2, 28, 0, 0), 1.0),
            ("Tasmania", DateTime(2027, 2, 28, 0, 30), 2.0),
            ("Tasmania", DateTime(2027, 3, 1), 3.0),
        ])
        series = sort!(
            ParseISP._shift_hydro_year!(_isp2026_hydro_inflow_sink(), rows, 2026, 2027),
            :date,
        )
        @test series.date == [
            DateTime(2028, 2, 28, 0, 0),
            DateTime(2028, 2, 28, 0, 30),
            DateTime(2028, 2, 29, 0, 0),
            DateTime(2028, 2, 29, 0, 30),
            DateTime(2028, 3, 1),
        ]
        @test series.equivalent_mw == [1.0, 2.0, 1.0, 2.0, 3.0]
    end
end

@testset "2026 ISP reference-year inflow reads one hydrological year every year" begin
    # FY2026-27 and FY2042-43 both hold the 2010-11 hydrological year, with different values
    # here so the chosen copy shows. FY2027-28 holds 2011-12.
    library = _isp2026_hydro_library_stub([
        ("Tasmania", DateTime(2026, 7, 1), 10.0),
        ("Tasmania", DateTime(2027, 7, 1), 99.0),
        ("Tasmania", DateTime(2042, 7, 1), 20.0),
    ])
    window(year) = _isp2026_hydro_window(DateTime(year, 7, 1), DateTime(year, 7, 1, 23, 30))
    # Every window reads the first copy, including one beside the second copy.
    early = ParseISP._reference_hydro_inflows(
        ISP26(),
        library,
        window(2034),
        2011;
        net = true,
        climate_scalars = nothing,
    )
    @test early.date == [DateTime(2034, 7, 1)]
    @test early.equivalent_mw == [10.0]
    late = ParseISP._reference_hydro_inflows(
        ISP26(),
        library,
        window(2043),
        2011;
        net = true,
        climate_scalars = nothing,
    )
    @test late.equivalent_mw == [10.0]
    @test_throws ArgumentError ParseISP._reference_hydro_inflows(
        ISP26(),
        library,
        window(2034),
        2020;
        net = true,
        climate_scalars = nothing,
    )

    @testset "a window opening inside a source gap holds the year before's last row" begin
        # The copy starts on 4 August, so 1 July to 3 August hold the prior year's last row.
        gap = _isp2026_hydro_library_stub([
            ("Tasmania", DateTime(2026, 8, 4), 5.0),
            ("Tasmania", DateTime(2027, 6, 30), 7.0),
        ])
        rows = ParseISP._reference_hydro_inflows(
            ISP26(),
            gap,
            _isp2026_hydro_window(DateTime(2034, 7, 1), DateTime(2034, 8, 4, 23, 30)),
            2011;
            net = true,
            climate_scalars = nothing,
        )
        @test rows.date == [DateTime(2034, 6, 30), DateTime(2034, 8, 4)]
        @test rows.equivalent_mw == [7.0, 5.0]
    end
end

@testset "2026 ISP reference-year inflow nets negative rates within the window" begin
    library = _isp2026_hydro_library_stub([
        ("Poatina", DateTime(2026, 7, 1), 10.0),
        ("Poatina", DateTime(2026, 7, 2), -4.0),
        ("Poatina", DateTime(2026, 7, 3), 6.0),
        ("Poatina", DateTime(2026, 7, 4), 100.0),
    ])
    window = _isp2026_hydro_window(DateTime(2034, 7, 1), DateTime(2034, 7, 3, 23, 30))
    netted = ParseISP._reference_hydro_inflows(
        ISP26(),
        library,
        window,
        2011;
        net = true,
        climate_scalars = nothing,
    )
    # Only the window's three days balance the run; 4 July lies outside it.
    @test netted.equivalent_mw ≈ [7.5, 0.0, 4.5]
    kept = ParseISP._reference_hydro_inflows(
        ISP26(),
        library,
        window,
        2011;
        net = false,
        climate_scalars = nothing,
    )
    @test kept.equivalent_mw == [10.0, -4.0, 6.0]
    # A window holding only negative inflow cannot be netted.
    @test_throws ArgumentError ParseISP._reference_hydro_inflows(
        ISP26(),
        library,
        _isp2026_hydro_window(DateTime(2034, 7, 2), DateTime(2034, 7, 2, 23, 30)),
        2011;
        net = true,
        climate_scalars = nothing,
    )
end

@testset "2026 ISP reference-year annual limits read one hydrological year" begin
    annual = ParseISP._empty_hydro_annual_limits()
    # FY2024-25 holds 2019-20 but precedes the sequence, whose first 2019-20 year is FY2035-36.
    for (start, energy) in
        ((2024, 1.0), (2026, 8.76), (2035, 2.0), (2040, 3.0), (2042, 17.52))
        push!(annual, ("stub.csv", 2, 1, "BOGONG1", start, energy))
    end
    problems = _isp2026_hydro_window(DateTime(2043, 7, 1), DateTime(2044, 6, 30, 23, 30))
    library = ParseISP._hydro_year_library(annual, ISP26())
    limits = ParseISP._reference_hydro_annual(
        ISP26(),
        library,
        problems,
        2011;
        climate_scalars = nothing,
    )
    @test limits.financial_year_start == [2043]
    @test limits.annual_energy_gwh == [8.76]
    @test ParseISP._reference_hydro_annual(
        ISP26(),
        library,
        problems,
        2020;
        climate_scalars = nothing,
    ).annual_energy_gwh == [2.0]
end

@testset "2026 ISP builders read the reference year's hydrological year" begin
    gordon = (id_gen = 1, name = "Gordon", alias = "GO181-1", fuel = "Water", pmax = 144.0)
    ts = _isp2026_hydro_static_stub(
        [merge(gordon, (n = 1,))];
        ess_rows = [(id_ess = 1, alias = "SNO2PH01", emax = 1.0, n = 1)],
    )
    library = _isp2026_hydro_library_stub([
        ("Tasmania", DateTime(2026, 7, 1), 10.0),
        ("Tasmania", DateTime(2030, 7, 1), 30.0),
    ])
    ess_library = _isp2026_hydro_library_stub([
        ("Tantangara", DateTime(2026, 7, 1), 1.0),
        ("Tantangara", DateTime(2030, 7, 1), 3.0),
    ])
    inputs = (
        gen = library,
        ess = ess_library,
        annual = ParseISP._empty_hydro_annual_limits(),
        library = (
            gen = library,
            ess = ess_library,
            annual = ParseISP._hydro_year_library(
                ParseISP._empty_hydro_annual_limits(),
                ISP26(),
            ),
        ),
        net_negative_hydro_inflow = true,
        climate_scalars = nothing,
    )
    inputs = ParseISP._isp_bind_hydro_inflow_inputs(ISP26(), inputs, ts)
    problems = _isp2026_hydro_window(DateTime(2034, 7, 1), DateTime(2034, 7, 1, 23, 30))
    generator = _isp2026_generator_inflow(problems, ts, inputs; reference_year = 2011)
    @test generator.value == [10.0]
    storage = _isp2026_ess_inflow(problems, ts, inputs; reference_year = 2011)
    @test storage.value == [1.0]
    # FY2030-31 holds 2014-15, but Table 1 gives reference year 2015 the 2006-07 dry year,
    # which this library lacks.
    @test_throws ArgumentError _isp2026_generator_inflow(
        problems,
        ts,
        inputs;
        reference_year = 2015,
    )
    # Inputs loaded for reference year 5000 alone cannot serve another reference year.
    @test_throws ArgumentError _isp2026_generator_inflow(
        problems,
        ts,
        merge(inputs, (library = nothing,));
        reference_year = 2011,
    )
end

@testset "hydro inflow is a reference-year table" begin
    for table in (:gen_inflow, :ess_inflow)
        @test table in ParseISP._ISP_REFERENCE_YEAR_TABLES
    end
end

@testset "2026 ISP hydro Generator emax" begin
    # A minimal PLEXOS model. Storage `Dam` feeds hydro units H1 and H2; storage `Upper` feeds
    # PH1, a pumped-hydro unit that is an ESS row and not a Generator row.
    # Properties: 1 = Max Volume, 2 = Min Volume, 3 = Efficiency Incr.
    # Collection 7 is Generator -[Head Storage]-> Storage.
    xml = """
    <model>
    <t_property>
    <property_id>1</property_id>
    <name>Max Volume</name>
    </t_property>
    <t_property>
    <property_id>2</property_id>
    <name>Min Volume</name>
    </t_property>
    <t_property>
    <property_id>3</property_id>
    <name>Efficiency Incr</name>
    </t_property>
    <t_collection>
    <collection_id>7</collection_id>
    <parent_class_id>2</parent_class_id>
    <child_class_id>9</child_class_id>
    <name>Head Storage</name>
    </t_collection>
    <t_object>
    <object_id>1</object_id>
    <class_id>2</class_id>
    <name>H1</name>
    </t_object>
    <t_object>
    <object_id>2</object_id>
    <class_id>2</class_id>
    <name>H2</name>
    </t_object>
    <t_object>
    <object_id>3</object_id>
    <class_id>2</class_id>
    <name>PH1</name>
    </t_object>
    <t_object>
    <object_id>10</object_id>
    <class_id>9</class_id>
    <name>Dam</name>
    </t_object>
    <t_object>
    <object_id>11</object_id>
    <class_id>9</class_id>
    <name>Upper</name>
    </t_object>
    """
    # System memberships (membership_id = object_id), then the Head Storage memberships.
    for (object_id, class_id) in ((1, 2), (2, 2), (3, 2), (10, 9), (11, 9))
        xml *= """
        <t_membership>
        <membership_id>$(object_id)</membership_id>
        <collection_id>1</collection_id>
        <parent_class_id>1</parent_class_id>
        <parent_object_id>0</parent_object_id>
        <child_class_id>$(class_id)</child_class_id>
        <child_object_id>$(object_id)</child_object_id>
        </t_membership>
        """
    end
    for (membership_id, generator, storage) in ((101, 1, 10), (102, 2, 10), (103, 3, 11))
        xml *= """
        <t_membership>
        <membership_id>$(membership_id)</membership_id>
        <collection_id>7</collection_id>
        <parent_class_id>2</parent_class_id>
        <parent_object_id>$(generator)</parent_object_id>
        <child_class_id>9</child_class_id>
        <child_object_id>$(storage)</child_object_id>
        </t_membership>
        """
    end
    # (data_id, membership_id, property_id, value)
    for (data_id, membership_id, property_id, value) in (
        (1, 1, 3, 2.0),     # H1 Efficiency Incr
        (2, 2, 3, 2.0),     # H2 Efficiency Incr
        (3, 3, 3, 1.0),     # PH1 Efficiency Incr
        (4, 10, 1, 3600.0), # Dam Max Volume
        (5, 10, 2, 360.0),  # Dam Min Volume
        (6, 11, 1, 100.0),  # Upper Max Volume
        (7, 11, 2, 0.0),    # Upper Min Volume
    )
        xml *= """
        <t_data>
        <data_id>$(data_id)</data_id>
        <membership_id>$(membership_id)</membership_id>
        <property_id>$(property_id)</property_id>
        <value>$(value)</value>
        </t_data>
        """
    end
    xml *= "</model>\n"

    mktempdir() do dir
        path = joinpath(dir, "model.xml")
        write(path, xml)

        # Dam: (3600 - 360) × 1000 m³ × 2 MW/(m³/s) / 3600 s/h = 1800 MWh.
        # Upper is skipped because PH1 is not among the hydro aliases.
        energy = ParseISP._isp_read_model_hydro_storage_energy(path, ["H1", "H2", "H3"])
        @test collect(keys(energy)) == ["Dam"]
        @test energy["Dam"].energy_mwh ≈ 1800.0
        @test energy["Dam"].aliases == ["H1", "H2"]

        # Each 2026 row is one unit, so the split is by capacity (30 and 20) whatever the
        # static n: H1 = 1800 × 30/50 and H2 = 1800 × 20/50. H3 has no storage and COAL1 is
        # not hydro.
        rows = DataFrame(
            alias = ["H1", "H2", "H3", "COAL1"],
            fuel = ["Water", "Water", "Water", "Coal"],
            capacity = [30.0, 20.0, 50.0, 500.0],
            n = [1, 0, 1, 1],
        )
        ParseISP._isp2026_hydro_storage_emax!(rows, path)
        @test rows.emax ≈ [1080.0, 720.0, 0.0, 0.0]

        # A workbook value above zero wins over PLEXOS, also for H3; a zero falls back to PLEXOS.
        workbook = Dict("H1" => 500.0, "H2" => 700.0, "H3" => 42.0, "COAL1" => 9.0)
        ParseISP._isp2026_hydro_storage_emax!(rows, path; workbook_mwh = workbook)
        @test rows.emax ≈ [500.0, 700.0, 42.0, 0.0]
        ParseISP._isp2026_hydro_storage_emax!(rows, path; workbook_mwh = Dict("H1" => 0.0))
        @test rows.emax ≈ [1080.0, 720.0, 0.0, 0.0]

        # A unit without storage or workbook value takes its largest annual MaxEnergyYear
        # energy (H3); units with a storage keep PLEXOS (H1), and the workbook still wins (H3).
        annual = Dict("H1" => 9999.0, "H3" => 68925.0)
        ParseISP._isp2026_hydro_storage_emax!(rows, path; annual_max_mwh = annual)
        @test rows.emax ≈ [1080.0, 720.0, 68925.0, 0.0]
        ParseISP._isp2026_hydro_storage_emax!(
            rows,
            path;
            workbook_mwh = Dict("H3" => 42.0),
            annual_max_mwh = annual,
        )
        @test rows.emax ≈ [1080.0, 720.0, 42.0, 0.0]

        # Errors: one storage mixing workbook and PLEXOS units, and a storage with a unit
        # missing from the hydro rows.
        @test_throws ArgumentError ParseISP._isp2026_hydro_storage_emax!(
            rows,
            path;
            workbook_mwh = Dict("H1" => 500.0),
        )
        @test_throws ArgumentError ParseISP._isp_read_model_hydro_storage_energy(
            path,
            ["H1"],
        )

        # Errors: head generators with different efficiencies (H2 at 3.0).
        h2_efficiency = "<data_id>2</data_id>\n<membership_id>2</membership_id>\n<property_id>3</property_id>\n<value>2.0</value>"
        write(path, replace(xml, h2_efficiency => replace(h2_efficiency, "2.0" => "3.0")))
        @test_throws ArgumentError ParseISP._isp_read_model_hydro_storage_energy(
            path,
            ["H1", "H2"],
        )

        # Errors: a dated or a tagged Max Volume (data_id 4).
        dated = "<t_date_from>\n<data_id>4</data_id>\n<date>2030-07-01T00:00:00</date>\n</t_date_from>\n"
        write(path, replace(xml, "</model>" => dated * "</model>"))
        @test_throws ArgumentError ParseISP._isp_read_model_hydro_storage_energy(
            path,
            ["H1", "H2"],
        )
        tagged = "<t_tag>\n<data_id>4</data_id>\n<object_id>1</object_id>\n</t_tag>\n"
        write(path, replace(xml, "</model>" => tagged * "</model>"))
        @test_throws ArgumentError ParseISP._isp_read_model_hydro_storage_energy(
            path,
            ["H1", "H2"],
        )
    end

    # emax is the last Generator.csv column.
    @test last(collect(keys(ParseISP.MOD_GEN))) == "emax"
    @test ParseISP.MOD_GEN["emax"] == "REAL NOT NULL"
end

function _isp2026_hydro_cascade_rows(group, dates, rates)
    efficiency = ParseISP._isp2026_hydro_cascade_efficiency(group)
    return DataFrame(
        source_file = fill("stub.csv", length(dates)),
        source_row = collect(2:(length(dates)+1)),
        scenario = fill(1, length(dates)),
        inflow_group = fill(group, length(dates)),
        date = DateTime.(dates),
        equivalent_mw = Float64.(rates) .* efficiency,
    )
end

@testset "2026 ISP hydro cascades pass the water above on to each storage" begin
    dates = [Date(2030, 1, 1), Date(2030, 2, 1)]
    cascade(group, rates) = _isp2026_hydro_cascade_rows(group, dates, rates)
    efficiency = ParseISP._isp2026_hydro_cascade_efficiency
    gen = vcat(
        cascade("Tumut", [1.0, 2.0]),
        cascade("Tumut 2", [10.0, 20.0]),
        cascade("Geehi", [3.0, 4.0]),
        cascade("Tasmania", [9.0, 9.0]),
    )
    ess = vcat(cascade("Talbingo", [1000.0, 2000.0]), cascade("Tantangara", [0.5, 0.5]))
    result = ParseISP._isp2026_hydro_cascade_inflows(gen, ess)
    mw(table, group) = table[table.inflow_group .== group, :equivalent_mw]

    # Storages above others, and storages outside any cascade, keep their own water.
    for group in ("Tumut", "Geehi", "Tasmania")
        @test mw(result.gen, group) == mw(gen, group)
    end
    @test mw(result.ess, "Tantangara") == mw(ess, "Tantangara")
    @test mw(result.gen, "Tumut 2") ≈ [11.0, 22.0] .* efficiency("Tumut 2")
    # Three levels, crossing into the ESS table: Tumut counts once, not again through Tumut 2.
    @test mw(result.ess, "Talbingo") ≈ [1011.5, 2022.5] .* efficiency("Talbingo")
    # Murray 2 Pondage has no trace and receives only Geehi's water.
    @test mw(result.gen, "Murray 2 Pondage") ≈ [3.0, 4.0] .* 2.493
    @test !("Murray 2 Pondage" in result.ess.inflow_group)
    @test nrow(result.gen) == nrow(gen) + 2
    @test nrow(result.ess) == nrow(ess)

    @testset "a cascade with absent storages" begin
        # Only the top present: it keeps its rows and nothing is created below it.
        alone = ParseISP._isp2026_hydro_cascade_inflows(
            cascade("Tumut", [1.0, 2.0]),
            _isp2026_hydro_inflow_sink(),
        )
        @test unique(alone.gen.inflow_group) == ["Tumut"]
        # The bottom present without a storage above it would lose that water.
        @test_throws ArgumentError ParseISP._isp2026_hydro_cascade_inflows(
            cascade("Tumut 2", [1.0, 2.0]),
            _isp2026_hydro_inflow_sink(),
        )
        @test_throws ArgumentError ParseISP._isp2026_hydro_cascade_inflows(
            cascade("Tumut 2", [1.0, 2.0]),
            cascade("Talbingo", [1.0, 2.0]),
        )
    end

    @testset "series with different timestamps are rejected" begin
        @test_throws ArgumentError ParseISP._isp2026_hydro_cascade_inflows(
            vcat(
                cascade("Tumut", [1.0, 2.0]),
                _isp2026_hydro_cascade_rows("Tumut 2", [Date(2030, 1, 2)], [1.0]),
            ),
            _isp2026_hydro_inflow_sink(),
        )
    end
end

@testset "2026 ISP hydro cascades are applied before netting, and only on request" begin
    mktempdir() do directory
        trace_dir = _isp2026_hydro_trace_dir(directory)
        # The first two gaps are 31 days (July and August) and the final row repeats the
        # preceding gap, so all three rows weigh the same.
        write(
            joinpath(trace_dir, "MonthlyNaturalInflow_Tumut_RefYear5000_Flat.csv"),
            "Year,Month,Day,1\n2030,7,1,10.0\n2030,8,1,-4.0\n2030,9,1,6.0\n",
        )
        write(
            joinpath(trace_dir, "MonthlyNaturalInflow_Tumut 2_RefYear5000_Flat.csv"),
            "Year,Month,Day,1\n2030,7,1,1.0\n2030,8,1,-1.0\n2030,9,1,1.0\n",
        )
        group(inputs, name) = inputs.gen[inputs.gen.inflow_group .== name, :equivalent_mw]
        on = ParseISP.read_isp2026_hydro_inflow_sources(directory, [1])
        @test on.cascade_hydro_inflow
        # Tumut 2 receives 11, -5, 7 m³/s and nets them as one series: 13 m³/s·month over
        # its 18 positive.
        @test group(on, "Tumut 2") ≈ [11.0, 0.0, 7.0] .* (13 / 18) .* 2.433
        @test group(on, "Tumut") ≈ [7.5, 0.0, 4.5] .* 2.81
        off = ParseISP.read_isp2026_hydro_inflow_sources(
            directory,
            [1];
            cascade_hydro_inflow = false,
        )
        @test !off.cascade_hydro_inflow
        @test group(off, "Tumut 2") ≈ [0.5, 0.0, 0.5] .* 2.433
        @test group(off, "Tumut") == group(on, "Tumut")
        # Other reference years read the combined source rates.
        library = ParseISP.read_isp2026_hydro_inflow_sources(
            directory,
            [1];
            reference_years = [2017],
        ).library.gen
        @test library[library.inflow_group .== "Tumut 2", :equivalent_mw] ≈
              [11.0, -5.0, 7.0] .* 2.433
    end
end

@testset "2026 ISP Murray 2 units take the cascade inflow" begin
    murray_units = [
        (
            id_gen = index,
            name = "Murray 2",
            alias = "MURRAY1$(index)",
            fuel = "Water",
            pmax = 150.0,
            n = 1,
        ) for index = 1:4
    ]
    ts = _isp2026_hydro_static_stub(murray_units)
    problems = DataFrame(
        scenario = [1],
        dstart = [DateTime(2030, 1, 1)],
        dend = [DateTime(2030, 1, 1, 23)],
    )
    inputs(gen) = ParseISP._isp_bind_hydro_inflow_inputs(
        ISP26(),
        (
            gen = gen,
            ess = _isp2026_hydro_inflow_sink(),
            annual = ParseISP._empty_hydro_annual_limits(),
        ),
        ts,
    )
    murray = _isp2026_hydro_cascade_rows("Murray 2 Pondage", [Date(2030, 1, 1)], [4.0])
    rows = _isp2026_generator_inflow(problems, ts, inputs(murray))
    @test rows.value ≈ fill(4.0 * 2.493 / 4, 4)
    # Without cascades the group has no rows, so Murray 2 receives nothing, as before.
    @test isempty(
        _isp2026_generator_inflow(problems, ts, inputs(_isp2026_hydro_inflow_sink())),
    )
    # The cascade group is a complete released membership.
    @test_throws ArgumentError ParseISP._isp2026_hydro_require_complete_groups(
        _isp2026_hydro_static_stub(murray_units[1:1]),
    )
end

@testset "2026 ISP hydro Generator emax holds the volume of the storages above" begin
    # Tumut (four units, 3,600 ML at 2.81) sits above Tumut 2 (four units, 360 ML at 2.433).
    # Properties: 1 = Max Volume, 2 = Min Volume, 3 = Efficiency Incr. Collection 7 is
    # Generator -[Head Storage]-> Storage.
    units = [
        ("Tumut", ParseISP.HYDRO2026_TRACE_GENERATORS["Tumut"], 3600.0, 2.81),
        ("Tumut 2", ParseISP.HYDRO2026_TRACE_GENERATORS["Tumut 2"], 360.0, 2.433),
    ]
    parts = String[
        "<model>",
        "<t_property>\n<property_id>1</property_id>\n<name>Max Volume</name>\n</t_property>",
        "<t_property>\n<property_id>2</property_id>\n<name>Min Volume</name>\n</t_property>",
        "<t_property>\n<property_id>3</property_id>\n<name>Efficiency Incr</name>\n</t_property>",
        "<t_collection>\n<collection_id>7</collection_id>\n<parent_class_id>2</parent_class_id>\n"*"<child_class_id>9</child_class_id>\n<name>Head Storage</name>\n</t_collection>",
    ]
    data_id = Ref(0)
    function add_object!(id, class_id, name)
        push!(
            parts,
            "<t_object>\n<object_id>$(id)</object_id>\n<class_id>$(class_id)</class_id>\n" *
            "<name>$(name)</name>\n</t_object>",
            "<t_membership>\n<membership_id>$(id)</membership_id>\n<collection_id>1</collection_id>\n" *
            "<parent_class_id>1</parent_class_id>\n<parent_object_id>0</parent_object_id>\n" *
            "<child_class_id>$(class_id)</child_class_id>\n<child_object_id>$(id)</child_object_id>\n" *
            "</t_membership>",
        )
    end
    function add_value!(membership, property, value)
        data_id[] += 1
        push!(
            parts,
            "<t_data>\n<data_id>$(data_id[])</data_id>\n<membership_id>$(membership)</membership_id>\n" *
            "<property_id>$(property)</property_id>\n<value>$(value)</value>\n</t_data>",
        )
    end
    object_id = 0
    for (storage, aliases, volume, efficiency) in units
        storage_id = (object_id += 1)
        add_object!(storage_id, 9, storage)
        add_value!(storage_id, 1, volume)
        add_value!(storage_id, 2, 0.0)
        for alias in aliases
            generator_id = (object_id += 1)
            add_object!(generator_id, 2, alias)
            add_value!(generator_id, 3, efficiency)
            push!(
                parts,
                "<t_membership>\n<membership_id>$(1000 + generator_id)</membership_id>\n" *
                "<collection_id>7</collection_id>\n<parent_class_id>2</parent_class_id>\n" *
                "<parent_object_id>$(generator_id)</parent_object_id>\n<child_class_id>9</child_class_id>\n" *
                "<child_object_id>$(storage_id)</child_object_id>\n</t_membership>",
            )
        end
    end
    # A head generator ParseISP does not build carries no `Efficiency Incr` and takes no water.
    unbuilt_id = (object_id += 1)
    add_object!(unbuilt_id, 2, only(ParseISP.HYDRO2026_UNBUILT_HEAD_GENERATORS))
    push!(
        parts,
        "<t_membership>\n<membership_id>$(1000 + unbuilt_id)</membership_id>\n" *
        "<collection_id>7</collection_id>\n<parent_class_id>2</parent_class_id>\n" *
        "<parent_object_id>$(unbuilt_id)</parent_object_id>\n<child_class_id>9</child_class_id>\n" *
        "<child_object_id>1</child_object_id>\n</t_membership>",
    )
    push!(parts, "</model>")

    mktempdir() do dir
        path = joinpath(dir, "model.xml")
        write(path, join(parts, "\n") * "\n")
        aliases = vcat(units[1][2], units[2][2])
        rows = DataFrame(alias = aliases, fuel = "Water", capacity = 10.0, n = 1)
        lower = in(units[2][2]).(rows.alias)
        ParseISP._isp2026_hydro_storage_emax!(rows, path)
        # Tumut 2: (360 + 3,600) ML × 1000 × 2.433 / 3600 = 2,676.3 MWh over four units.
        @test rows.emax[lower] ≈ fill(2676.3 / 4, 4)
        # Tumut: 3,600 ML × 1000 × 2.81 / 3600 = 2,810 MWh over four units, unchanged.
        @test rows.emax[.!lower] ≈ fill(2810.0 / 4, 4)
        ParseISP._isp2026_hydro_storage_emax!(rows, path; cascade_hydro_inflow = false)
        @test rows.emax[lower] ≈ fill(243.3 / 4, 4)
        @test rows.emax[.!lower] ≈ fill(2810.0 / 4, 4)
        # Tumut 2 without Tumut's rows: the volume above it was not read.
        @test_throws ArgumentError ParseISP._isp2026_hydro_storage_emax!(
            rows[lower, :],
            path,
        )
    end
end
