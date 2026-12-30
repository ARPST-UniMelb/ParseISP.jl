using ParseISP
using Test
using Dates

@testset "native half-hour problem time" begin
    scenarios = [1]
    labels = Dict(1 => "Scenario One")
    resolve(; schedule_bounds = (DateTime(2000, 1, 1), DateTime(2100, 1, 1)), kwargs...) =
        ParseISP.resolve_isp_windows(;
            scenarios,
            scenario_labels = labels,
            schedule_bounds,
            kwargs...,
        )

    @testset "yearly rows use half-hour day boundaries" begin
        for tstep in (30, 60)
            rows = ParseISP.build_problem_rows_year(2028, scenarios, labels; tstep)
            @test rows.dstart == [DateTime(2028, 1, 1), DateTime(2028, 7, 1)]
            @test rows.dend == [
                DateTime(2028, 6, 30, 23, 60 - tstep),
                DateTime(2028, 12, 31, 23, 60 - tstep),
            ]
        end
    end

    @testset "problem-table fill uses the edition's scenario labels" begin
        for (edition, label) in
            ((ISP24(), "Green_Energy_Exports"), (ISP26(), "Accelerated_Transition"))
            tc = ParseISP.ParseISPtimeConfig()
            ParseISP.fill_problem_table_year(tc, 2030; edition)
            @test tc.problem.name[3] == "$(label)_2030_H1"
            tc = ParseISP.ParseISPtimeConfig()
            ParseISP.fill_problem_table_drange(
                tc,
                DateTime(2030, 7, 1),
                DateTime(2030, 9, 30, 23, 30);
                edition,
                sce = [3],
            )
            @test only(tc.problem.name) == "$(label)_01072030-30092030"
        end
    end

    @testset "edge years keep only their scheduled half" begin
        for (edition, first_year, last_year) in
            ((ISP24(), 2024, 2052), (ISP26(), 2026, 2050))
            bounds = ParseISP._isp_schedule_bounds(edition)
            for tstep in (30, 60)
                opening = only(
                    resolve(years = [first_year], schedule_bounds = bounds, tstep = tstep),
                )
                @test opening.problem.dstart == [DateTime(first_year, 7, 1)]
                @test opening.problem.name == ["Scenario_One_$(first_year)_H2"]
                @test opening.financial_year_starts == [first_year]
                closing = only(
                    resolve(years = [last_year], schedule_bounds = bounds, tstep = tstep),
                )
                @test closing.problem.dend == [DateTime(last_year, 6, 30, 23, 60 - tstep)]
                @test closing.problem.name == ["Scenario_One_$(last_year)_H1"]
                @test closing.financial_year_starts == [last_year - 1]
            end
            @test_throws ArgumentError resolve(
                years = [first_year - 1],
                schedule_bounds = bounds,
            )
            @test_throws ArgumentError resolve(
                years = [last_year + 1],
                schedule_bounds = bounds,
            )
        end
        bounds = ParseISP._isp_schedule_bounds(ISP26())

        ranged = only(
            resolve(
                drange = [(Date(2026, 1, 1), Date(2050, 12, 31))],
                schedule_bounds = bounds,
            ),
        )
        @test (ranged.dstart, ranged.dend) ==
              (DateTime(2026, 7, 1), DateTime(2050, 6, 30, 23, 30))
        @test ranged.key == "01072026-30062050"
        @test_throws ArgumentError resolve(
            drange = [(Date(2026, 1, 1), Date(2026, 6, 30))],
            schedule_bounds = bounds,
        )
    end

    @testset "range boundaries and leap-day coverage at both cadences" begin
        for (starts, ends, days) in (
                (
                    [Date(2028, 6, 30), Date(2028, 7, 1)],
                    [Date(2028, 6, 30), Date(2028, 7, 1)],
                    2,
                ),
                (
                    [Date(2028, 6, 30), Date(2028, 7, 1), Date(2029, 7, 1)],
                    [Date(2028, 6, 30), Date(2029, 6, 30), Date(2029, 7, 1)],
                    367,
                ),
                ([Date(2028, 2, 28)], [Date(2028, 3, 1)], 3),
            ),
            tstep in (30, 60)

            start = DateTime(first(starts))
            finish = DateTime(last(ends)) + Hour(23) + Minute(60 - tstep)
            rows =
                ParseISP.build_problem_rows_range(start, finish, scenarios, labels; tstep)
            @test rows.dstart == DateTime.(starts)
            @test rows.dend ==
                  [DateTime(date) + Hour(23) + Minute(60 - tstep) for date in ends]
            @test length(ParseISP.problem_interval_dates(start, finish, tstep)) ==
                  days * div(1440, tstep)
        end
    end

    @testset "full-day endpoints and canonical windows" begin
        @test ParseISP._isp_window_endpoint(Date(2028, 2, 29), :start, 30) ==
              DateTime(2028, 2, 29)
        @test ParseISP._isp_window_endpoint(DateTime(2028, 2, 29, 12), :start, 30) ==
              DateTime(2028, 2, 29)
        @test ParseISP._isp_window_endpoint("29-02-2028", :end, 30) ==
              DateTime(2028, 2, 29, 23, 30)
        @test ParseISP._isp_window_endpoint("29-02-2028", :end, 60) ==
              DateTime(2028, 2, 29, 23)

        yearly = resolve(years = [2028, 2028])
        @test only(yearly).key == 2028
        @test only(yearly).tag == "2028"
        @test only(yearly).dend == DateTime(2028, 12, 31, 23, 30)
        @test only(yearly).calendar_years == [2028]
        @test only(yearly).financial_year_starts == [2027, 2028]

        ranges = Any[
            (DateTime(2011, 6, 30, 12), DateTime(2011, 7, 1, 12)),
            (Date(2011, 6, 30), Date(2011, 7, 1)),
            Date(2011, 6, 30)=>Date(2011, 7, 1),
        ]
        ranged = resolve(drange = ranges)
        window = only(ranged)
        @test window.key == "30062011-01072011"
        @test window.tag == window.key
        @test window.dstart == DateTime(2011, 6, 30)
        @test window.dend == DateTime(2011, 7, 1, 23, 30)
        @test window.calendar_years == [2011]
        @test window.financial_year_starts == [2010, 2011]
        @test window.problem.dstart == [DateTime(2011, 6, 30), DateTime(2011, 7, 1)]

        ordered_years = resolve(years = [2029, 2028, 2029])
        @test getproperty.(ordered_years, :key) == [2029, 2028]
        # Both selectors, an empty selector, or a year outside the edition must fail rather
        # than resolve to the wrong windows or none.
        for options in (
            (years = [2028], drange = [(Date(2028), Date(2028))]),
            (years = Int[],),
            (years = [1999],),
            (drange = [],),
        )
            @test_throws ArgumentError resolve(; options...)
        end
    end

    @testset "inclusive interval timestamps preserve midnight and year rollover" begin
        dates = ParseISP.problem_interval_dates(
            DateTime(2028, 1, 1),
            DateTime(2028, 1, 1, 23, 30),
            30,
        )
        @test dates == collect(DateTime(2028, 1, 1):Minute(30):DateTime(2028, 1, 1, 23, 30))

        rollover = ParseISP.problem_interval_dates(
            DateTime(2028, 12, 31, 23, 30),
            DateTime(2029, 1, 1),
            30,
        )
        @test rollover == [DateTime(2028, 12, 31, 23, 30), DateTime(2029, 1, 1)]
        @test ParseISP.problem_interval_dates(
            DateTime(2028, 1, 1),
            DateTime(2028, 1, 1, 23),
            60,
        ) == collect(DateTime(2028, 1, 1):Hour(1):DateTime(2028, 1, 1, 23))
        # An hourly range that ends on a half hour must fail rather than drop the last interval.
        @test_throws ArgumentError ParseISP.problem_interval_dates(
            DateTime(2028, 1, 1),
            DateTime(2028, 1, 1, 23, 30),
            60,
        )
    end
end
