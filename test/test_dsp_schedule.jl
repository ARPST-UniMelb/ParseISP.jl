using DataFrames
using Dates
using Test

@testset "DSP windows carry each region's state in force at their start" begin
    # QLD and TAS change season on different dates; each state's value is
    # 100 * scenario + 10 * region + state number.
    states = [
        ("QLD", "2029-30", :summer, DateTime(2029, 11, 1)),
        ("QLD", "2030", :winter, DateTime(2030, 4, 1)),
        ("QLD", "2030-31", :summer, DateTime(2030, 11, 1)),
        ("TAS", "2029-30", :summer, DateTime(2029, 12, 1)),
        ("TAS", "2030", :winter, DateTime(2030, 3, 1)),
        ("TAS", "2030-31", :summer, DateTime(2030, 12, 1)),
    ]
    value(scenario, region, state) = 100scenario + (region == "QLD" ? 10 : 20) + state
    availability = DataFrame([
        (
            scenario = scenario,
            region = region,
            season = season,
            band_order = 1,
            period = period,
            available_mw = Float64(value(scenario, region, mod1(index, 3))),
        ) for scenario in (1, 2) for
        (index, (region, period, season, _)) in enumerate(states)
    ])
    dates = DataFrame(
        region = first.(states),
        period = getindex.(states, 2),
        season = getindex.(states, 3),
        date = last.(states),
        output_order = 1:6,
    )
    allocations = DataFrame(region = ["QLD", "TAS"], subregion = ["SQ", "TAS"])
    der_ids = DataFrame(subregion = ["SQ", "TAS"], band_order = [1, 1], id_der = [7, 9])

    function schedule(dstart, dend, scenarios)
        scoped = ParseISP.prepare_dsp_window_inputs(
            availability,
            allocations,
            der_ids,
            dates,
            (dstart = dstart, dend = dend);
            scenarios,
        )
        target = ParseISP.schema_to_dataframe(ParseISP.MOD_DER_PRED_MAX)
        ParseISP.populate_dsp_schedule!(
            target,
            scoped.availability,
            scoped.allocations,
            scoped.der_ids,
            scoped.dates,
        )
        return collect(zip(target.scenario, target.id_der, target.date, target.value))
    end

    year_start, year_end = DateTime(2030, 1, 1), DateTime(2030, 12, 31, 23, 30)
    cases = [
        (
            "calendar year",
            year_start,
            year_end,
            [1],
            [
                (1, 7, DateTime(2030, 1, 1), 111.0),
                (1, 7, DateTime(2030, 4, 1), 112.0),
                (1, 7, DateTime(2030, 11, 1), 113.0),
                (1, 9, DateTime(2030, 1, 1), 121.0),
                (1, 9, DateTime(2030, 3, 1), 122.0),
                (1, 9, DateTime(2030, 12, 1), 123.0),
            ],
        ),
        (
            "range across a financial year",
            DateTime(2030, 6, 28),
            DateTime(2030, 7, 3, 23, 30),
            [1, 2],
            [
                (1, 7, DateTime(2030, 6, 28), 112.0),
                (1, 9, DateTime(2030, 6, 28), 122.0),
                (2, 7, DateTime(2030, 6, 28), 212.0),
                (2, 9, DateTime(2030, 6, 28), 222.0),
            ],
        ),
        (
            "range starting on one region's season change",
            DateTime(2030, 4, 1),
            DateTime(2030, 4, 2, 23, 30),
            [1],
            [(1, 7, DateTime(2030, 4, 1), 112.0), (1, 9, DateTime(2030, 4, 1), 122.0)],
        ),
        (
            "range after the last state",
            DateTime(2032, 1, 1),
            DateTime(2032, 1, 2, 23, 30),
            [1],
            [(1, 7, DateTime(2032, 1, 1), 113.0), (1, 9, DateTime(2032, 1, 1), 123.0)],
        ),
        (
            "range before the first state",
            DateTime(2029, 1, 1),
            DateTime(2029, 1, 2, 23, 30),
            [1],
            [],
        ),
    ]
    @testset "$name" for (name, dstart, dend, scenarios, expected) in cases
        @test schedule(dstart, dend, scenarios) == expected
    end
end

@testset "DSP DER ids follow the band key that named them" begin
    ts = ParseISP.ParseISPtimeStatic()
    ts.dem = DataFrame(id_dem = [4, 9], name = ["DEM_SQ", "DEM_TAS"])
    ts.der = DataFrame(
        id_der = 1:4,
        id_dem = [4, 4, 9, 9],
        tech = ["DSP", "DSP", "DSP", "EV"],
        name = ["DEM_SQ_DSP_BANDRR", "DEM_SQ_DSP_BAND1", "DEM_TAS_DSP_BAND1", "DEM_TAS_EV"],
    )
    bands = DataFrame(output_order = [1, 2], band_key = ["DSP_BAND1", "DSP_BANDRR"])
    ids = ParseISP.dsp_der_ids(ts, bands)
    @test sort(collect(zip(ids.subregion, ids.band_order, ids.id_der))) ==
          [("SQ", 1, 2), ("SQ", 2, 1), ("TAS", 1, 3)]
end

@testset "DSP summer labels start in November and winter labels in April in every region" begin
    dates = ParseISP.dsp_dates(["QLD", "TAS"], ["2025-26"], ["2026"])
    @test collect(zip(dates.region, dates.period, dates.season, dates.date)) == [
        ("QLD", "2025-26", :summer, DateTime(2025, 11, 1)),
        ("TAS", "2025-26", :summer, DateTime(2025, 11, 1)),
        ("QLD", "2026", :winter, DateTime(2026, 4, 1)),
        ("TAS", "2026", :winter, DateTime(2026, 4, 1)),
    ]
end

@testset "DSP availability is the increment over the previous band of the same group" begin
    rows(bands, values) = DataFrame(
        scenario = 1,
        region = "QLD",
        season = :summer,
        period = "2025-26",
        band_order = bands,
        band_key = ["DSP_BAND$(band)" for band in bands],
        value = values,
    )
    # Cumulative 10, 25, and 40 MW give 10, 15, and 15 MW per band.
    @test ParseISP.incremental_dsp_availability(rows([1, 2, 3], [10.0, 25.0, 40.0])).available_mw ==
          [10.0, 15.0, 15.0]
    # Without band 2, band 3 would wrongly take band 2's 15 MW.
    complete = rows([1, 2, 3], [10.0, 25.0, 40.0])
    gapped = rows([1, 3], [10.0, 40.0])
    gapped.region .= "NSW"
    @test_throws ArgumentError ParseISP.incremental_dsp_availability(vcat(complete, gapped))
end
