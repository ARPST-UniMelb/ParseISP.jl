using Dates
using Test

const _WIND_HALF_HOUR_HEADER = vcat(["Year", "Month", "Day"], lpad.(string.(1:48), 2, '0'))
_wind_daily_rows(dstart, dend) = [
    vcat([year(date), month(date), day(date)], fill((year(date) - 2028) / 10, 48)) for
    date = dstart:Day(1):dend
]
_read_wind_trace(path) = ParseISP._read_isp2026_availability_trace(
    path,
    "2026 ISP wind availability trace",
    ParseISP._isp2026_wind_trace_filename_metadata(path),
)

@testset "2026 ISP wind availability trace readers" begin
    # Discovery: no cap, no first-file fallback.
    mktempdir() do directory
        wind_dir = joinpath(directory, "Traces", "2026 ISP Wind traces", "wind")
        mkpath(wind_dir)
        for i = 1:7
            touch(joinpath(wind_dir, "Asset$(i)_RefYear5000.csv"))
        end

        files = ParseISP.discover_isp2026_wind_trace_files(directory)
        @test length(files) == 7
        @test issorted(files)
    end

    mktempdir() do directory
        wind_dir = joinpath(directory, "Traces", "wind_2017")
        mkpath(wind_dir)
        rows = _wind_daily_rows(Date(2022, 7, 1), Date(2030, 12, 31))
        _write_test_csv(
            joinpath(wind_dir, "Asset_RefYear2017.csv"),
            _WIND_HALF_HOUR_HEADER,
            rows,
        )

        files = ParseISP.discover_isp2026_wind_trace_files(directory; reference_year = 2017)
        @test length(files) == 1
        table = ParseISP.read_isp2026_wind_availability_traces(
            directory;
            reference_year = 2017,
            target_years = [2030],
        )
        @test nrow(table) == 365
        @test all(==("Asset"), table.asset)
        @test extrema(table.source_row) == (2743, 3107)
    end

    # A missing or empty wind directory fails instead of returning no traces.
    mktempdir() do directory
        @test_throws ArgumentError ParseISP.discover_isp2026_wind_trace_files(directory)
        mkpath(joinpath(directory, "Traces", "2026 ISP Wind traces", "wind"))
        @test_throws ArgumentError ParseISP.discover_isp2026_wind_trace_files(directory)
    end

    mktempdir() do directory
        path = joinpath(directory, "ARWF1_SAT_RefYear5000.csv")
        row = vcat([2026, 7, 1], fill(0.1, 48))
        _write_test_csv(path, _WIND_HALF_HOUR_HEADER, [row])
        table = _read_wind_trace(path)
        @test table.asset == ["ARWF1_SAT"]
    end

    # Full archive read: multiple files concatenated, asset identity preserved.
    mktempdir() do directory
        wind_dir = joinpath(directory, "Traces", "2026 ISP Wind traces", "wind")
        mkpath(wind_dir)
        row = vcat([2026, 7, 1], fill(0.3, 48))
        _write_test_csv(
            joinpath(wind_dir, "ARWF1_RefYear5000.csv"),
            _WIND_HALF_HOUR_HEADER,
            [row],
        )
        _write_test_csv(
            joinpath(wind_dir, "BALDHWF1_RefYear5000.csv"),
            _WIND_HALF_HOUR_HEADER,
            [row],
        )

        table = ParseISP.read_isp2026_wind_availability_traces(directory)
        @test nrow(table) == 2
        @test Set(table.asset) == Set(["ARWF1", "BALDHWF1"])
    end
end

@testset "2026 wind reads three sites from the published RefYear5000 profiles" begin
    mktempdir() do root
        function daily_trace(dates, values)
            raw = DataFrame(Year = year.(dates), Month = month.(dates), Day = day.(dates))
            for column in _WIND_HALF_HOUR_HEADER[4:end]
                raw[!, column] = values
            end
            return raw
        end
        # Each published date holds its own value, so a row shows which date it was read from.
        published_value(date) = Dates.value(date - Date(2020, 1, 1)) / 32768

        years = [2026, 2051]
        traces = joinpath(root, "Traces")
        sites = ["Bell_Bay", "Carmodys_Hill", "Hexham", "ARWF1"]
        historical_dates = Date(2022, 7, 1):Day(1):Date(2051, 12, 31)
        historical = daily_trace(historical_dates, fill(0.25, length(historical_dates)))
        dirs = Dict{Int,String}()
        for ref in ParseISP._isp_reftrace_source_years(ISP26(), years, :wind)
            dir = joinpath(traces, "wind_$(ref)")
            dirs[ref] = dir
            ParseISP._write_trace_parquet(
                dir,
                ["$(site)_RefYear$(ref).csv" => historical for site in sites],
            )
        end
        official_dir = joinpath(traces, "2026 ISP Wind traces", "wind")
        official_dates = Date(2026, 7, 1):Day(1):Date(2051, 6, 30)
        official = daily_trace(official_dates, published_value.(official_dates))
        ParseISP._write_trace_parquet(
            official_dir,
            ["$(site)_RefYear5000.csv" => official for site in sites],
        )
        reader = ParseISP.read_isp2026_wind_availability_traces
        on_date(table, asset, date) = only(
            filter(
                row -> row.asset == asset && Date(row.Year, row.Month, row.Day) == date,
                table,
            ),
        )

        # A reference year reads the first published block of its weather year.
        # FY2010-11 holds no 29 February, so 29 February 2028 repeats 28 February.
        constant = reader(root; reference_year = 2011, target_years = [2028])
        for (date, source) in (
            Date(2028, 3, 15) => Date(2027, 3, 15),
            Date(2028, 2, 29) => Date(2027, 2, 28),
            Date(2028, 7, 1) => Date(2026, 7, 1),
        )
            row = on_date(constant, "Hexham", date)
            @test row["01"] == row["48"] == published_value(source)
            @test (row.source_file, row.source_row, row.reference_year) == (
                "Hexham_RefYear5000.csv",
                2 + Dates.value(source - Date(2026, 7, 1)),
                2011,
            )
            @test on_date(constant, "ARWF1", date)["01"] == 0.25
        end

        # The rolling year reads each date's Table 1 weather year the same way, so the
        # second FY2034-35 block of weather year 2019 is read from the first.
        uncached = reader(root; reference_year = 5000, target_years = years, cache = false)
        first_year = reader(root; reference_year = 5000, target_years = [2026])
        @test isequal(first_year, filter(:Year => ==(2026), uncached))
        for (date, source) in (
            Date(2026, 6, 30) => Date(2031, 6, 30),
            Date(2026, 7, 1) => Date(2026, 7, 1),
            Date(2051, 6, 30) => Date(2035, 6, 30),
            Date(2051, 7, 1) => Date(2035, 7, 1),
        )
            row = on_date(uncached, "Bell_Bay", date)
            @test row["01"] == published_value(source)
            @test row.source_reference_year ==
                  ParseISP._isp_reftrace_selector(ISP26(), date, :vre)
            @test on_date(uncached, "ARWF1", date)["01"] == 0.25
        end

        # Once every year is cached, the read needs no source archive.
        reader(root; reference_year = 5000, target_years = years)
        rm(official_dir * ".parquet")
        for ref in ParseISP._isp_reftrace_source_years(ISP26(), [2051], :wind)
            rm(dirs[ref] * ".parquet")
        end
        @test isequal(reader(root; reference_year = 5000, target_years = years), uncached)
    end
end
