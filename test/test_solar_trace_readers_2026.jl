using DataFrames
using Dates
using Test

const _SOLAR_HALF_HOUR_HEADER = vcat(["Year", "Month", "Day"], lpad.(string.(1:48), 2, '0'))
_solar_daily_rows(dstart, dend) = [
    vcat([year(date), month(date), day(date)], fill((year(date) - 2028) / 10, 48)) for
    date = dstart:Day(1):dend
]
_read_solar_trace(path) = ParseISP._read_isp2026_availability_trace(
    path,
    "2026 ISP solar availability trace",
    ParseISP._isp2026_solar_trace_filename_metadata(path),
)

@testset "2026 ISP solar availability trace readers" begin
    # Discovery: no cap, no first-file fallback.
    mktempdir() do directory
        solar_dir = joinpath(directory, "Traces", "2026 ISP Solar traces", "solar")
        mkpath(solar_dir)
        names = vcat(
            ["Asset$(i)_SAT_RefYear5000.csv" for i = 1:5],
            ["Asset$(i)_FFP_RefYear5000.csv" for i = 1:3],
            ["Asset$(i)_CST_RefYear5000.csv" for i = 1:2],
        )
        for name in names
            touch(joinpath(solar_dir, name))
        end

        files = ParseISP.discover_isp2026_solar_trace_files(directory)
        @test length(files) == 10
        @test issorted(files)
    end

    mktempdir() do directory
        solar_dir = joinpath(directory, "Traces", "solar_2017")
        mkpath(solar_dir)
        row = vcat([2017, 1, 1], fill(0.3, 48))
        _write_test_csv(
            joinpath(solar_dir, "Asset_SAT_RefYear2017.csv"),
            _SOLAR_HALF_HOUR_HEADER,
            [row],
        )

        files =
            ParseISP.discover_isp2026_solar_trace_files(directory; reference_year = 2017)
        table = ParseISP.read_isp2026_solar_availability_traces(
            directory;
            reference_year = 2017,
        )
        @test table.asset == ["Asset"]
        @test table.reference_year == [2017]
    end

    # Positive: half-hourly shape, asset/technology/reference-year identity, a real released gap, a missing value.
    mktempdir() do directory
        path = joinpath(directory, "Bungala_One_SAT_RefYear5000.csv")
        row1 = vcat([2026, 7, 1], fill(0.5, 48))
        row2 = vcat([2026, 7, 3], vcat(fill(0.4, 20), fill(missing, 1), fill(0.4, 27)))
        _write_test_csv(path, _SOLAR_HALF_HOUR_HEADER, [row1, row2])

        table = _read_solar_trace(path)
        @test table.asset == fill("Bungala_One", 2)
        @test table.technology == fill("SAT", 2)
        @test table.Day == [1, 3]
        @test ismissing(table[2, Symbol("21")])
        @test table.source_row == [2, 3]
    end

    # Target-year filtering keeps each row's CSV row number.
    mktempdir() do directory
        path = joinpath(directory, "Bungala_One_SAT_RefYear2017.csv")
        rows = _solar_daily_rows(Date(2022, 7, 1), Date(2031, 12, 31))
        _write_test_csv(path, _SOLAR_HALF_HOUR_HEADER, rows)

        selected = ParseISP._read_isp2026_availability_trace(
            path,
            "2026 ISP solar availability trace",
            ParseISP._isp2026_solar_trace_filename_metadata(path);
            target_years = [2030],
        )
        @test all(==(2030), selected.Year)
        @test extrema(selected.source_row) == (2743, 3107)
        @test all(==(0.2), selected[!, Symbol("01")])

        disjoint = ParseISP._read_isp2026_availability_trace(
            path,
            "2026 ISP solar availability trace",
            ParseISP._isp2026_solar_trace_filename_metadata(path);
            target_years = [2029, 2031],
        )
        @test nrow(disjoint) == 730
        @test disjoint.source_row[[1, 365, 366, end]] == [2378, 2742, 3108, 3472]
        adjacent = ParseISP._read_isp2026_availability_trace(
            path,
            "2026 ISP solar availability trace",
            ParseISP._isp2026_solar_trace_filename_metadata(path);
            target_years = [2030, 2031],
        )
        @test adjacent.source_row == collect(2743:3472)
    end

    mktempdir() do directory
        path = joinpath(directory, "Bungala_One_SAT_RefYear2017.csv")
        rows = _solar_daily_rows(Date(2022, 7, 1), Date(2032, 12, 31))
        _write_test_csv(path, _SOLAR_HALF_HOUR_HEADER, rows)
        selected = ParseISP._read_isp2026_availability_trace(
            path,
            "2026 ISP solar availability trace",
            ParseISP._isp2026_solar_trace_filename_metadata(path);
            target_years = [2032],
        )
        @test nrow(selected) == 366
        @test extrema(selected.source_row) == (3473, 3838)

        # A misnamed half-hour column must fail.
        read_year(target) = ParseISP._read_isp2026_availability_trace(
            path,
            "2026 ISP solar availability trace",
            ParseISP._isp2026_solar_trace_filename_metadata(path);
            target_years = [target],
        )
        header = copy(_SOLAR_HALF_HOUR_HEADER)
        header[27] = "Hour24"
        _write_test_csv(
            path,
            header,
            _solar_daily_rows(Date(2022, 7, 1), Date(2023, 12, 31)),
        )
        @test_throws ArgumentError read_year(2023)
    end

    # RefYear5000 archives start 2026-07-01, not 2022-07-01.
    mktempdir() do directory
        path = joinpath(directory, "Bungala_One_SAT_RefYear5000.csv")
        rows = _solar_daily_rows(Date(2026, 7, 1), Date(2035, 12, 31))
        _write_test_csv(path, _SOLAR_HALF_HOUR_HEADER, rows)

        selected = ParseISP._read_isp2026_availability_trace(
            path,
            "2026 ISP solar availability trace",
            ParseISP._isp2026_solar_trace_filename_metadata(path);
            target_years = [2030],
        )
        @test extrema(selected.source_row) == (1282, 1646)
    end

    # Float-valued integer date fields keep the accepted source grammar.
    mktempdir() do directory
        path = joinpath(directory, "Bungala_One_SAT_RefYear5000.csv")
        row = vcat(["2026.0", "7.0", "1.0"], fill(0.2, 48))
        _write_test_csv(path, _SOLAR_HALF_HOUR_HEADER, [row])
        table = _read_solar_trace(path)
        @test table.Year == [2026]
        @test table.Month == [7]
        @test table.Day == [1]
        # An impossible month must fail rather than drop or shift the day.
        _write_test_csv(path, _SOLAR_HALF_HOUR_HEADER, [vcat([2026, 13, 1], fill(0.1, 48))])
        @test_throws ArgumentError _read_solar_trace(path)
    end

    # Full archive read: multiple files, multiple technology tokens, concatenated.
    mktempdir() do directory
        solar_dir = joinpath(directory, "Traces", "2026 ISP Solar traces", "solar")
        mkpath(solar_dir)
        row = vcat([2026, 7, 1], fill(0.3, 48))
        _write_test_csv(
            joinpath(solar_dir, "Alpha_SAT_RefYear5000.csv"),
            _SOLAR_HALF_HOUR_HEADER,
            [row],
        )
        _write_test_csv(
            joinpath(solar_dir, "Beta_FFP_RefYear5000.csv"),
            _SOLAR_HALF_HOUR_HEADER,
            [row],
        )
        _write_test_csv(
            joinpath(solar_dir, "REZ_N0_New_South_Wales_Non-REZ_CST_RefYear5000.csv"),
            _SOLAR_HALF_HOUR_HEADER,
            [row],
        )

        table = ParseISP.read_isp2026_solar_availability_traces(directory)
        @test Set(table.asset) == Set(["Alpha", "Beta", "REZ_N0_New_South_Wales_Non-REZ"])
        @test Set(table.technology) == Set(["SAT", "FFP", "CST"])
    end
end
