using XLSX
using Test

# Keep workbook header order and physical block locations row-oriented.
#! format: off
const _HYDRO_SCHEME_HEADER = [
    "Reference Year (FYE)", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec",
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Annual Total",
]
const _HYDRO_TEST_BLOCKS = [
    (:hydro_inflow_blowering, "Blowering", "GL", 10),
    (:hydro_inflow_hume, "Hume", "GL", 28),
    (:hydro_inflow_eildon, "Eildon", "GL", 46),
    (:hydro_inflow_dartmouth, "Dartmouth", "GL", 64),
    (:hydro_inflow_kareeya, "Kareeya", "GL", 87),
    (:hydro_inflow_barron_gorge, "Barron Gorge (Kuranda Weir)", "GL", 105),
    (:hydro_inflow_tasmania, "Hydro Tasmania Scheme", "GWh", 126),
    (:hydro_inflow_snowy_net, "Representative Net Inflows", "GL", 147),
]
#! format: on

function write_hydro_rows!(sheet, start_row, start_column, rows)
    for (row_offset, row) in enumerate(rows), (column_offset, value) in enumerate(row)
        sheet[start_row+row_offset-1, start_column+column_offset-1] =
            value === nothing ? missing : value
    end
end

function _hydro_scheme_block_rows()
    rows = Any[_HYDRO_SCHEME_HEADER]
    for (counter, year) in enumerate(2011:2024)
        monthly = Float64[counter * 10 + m for m = 1:12]
        push!(rows, Any[year, monthly..., sum(monthly)])
    end
    dry_monthly = Float64[900 + m for m = 1:12]
    push!(rows, Any["2007 (Dry)", dry_monthly..., sum(dry_monthly)])
    return rows
end

function write_hydro_scheme_workbook(path)
    XLSX.openxlsx(path, mode = "w") do workbook
        sheet = XLSX.addsheet!(workbook, "Hydro Scheme Inflows")
        for (_, _, _, start_row) in _HYDRO_TEST_BLOCKS
            write_hydro_rows!(sheet, start_row, 2, _hydro_scheme_block_rows())
        end
    end
    return path
end

@testset "2026 ISP hydro readers" begin
    # Workbook: eight physical Hydro Scheme Inflows blocks.
    mktempdir() do directory
        workbook = write_hydro_scheme_workbook(joinpath(directory, "inputs.xlsm"))
        table = ParseISP.read_isp2026_hydro_scheme_inflows(_isp2026_test_sources(workbook))

        @test size(table) == (120, 18)
        for (source_id, hydro_source, unit, _) in _HYDRO_TEST_BLOCKS
            block = table[table.hydro_source .== hydro_source, :]
            @test size(block, 1) == 15
            @test all(==(unit), block.source_unit)
            @test all(==(string(source_id)), block.source_id)
            @test "2007 (Dry)" in block[!, Symbol("Reference Year (FYE)")]
        end
    end

    # Model hydro traces: discovery.
    mktempdir() do directory
        hydro_dir = joinpath(
            directory,
            "2026 ISP Model",
            "2026 ISP Slower Growth",
            "Traces",
            "hydro",
        )
        mkpath(hydro_dir)
        prefixes = ["DailyNaturalInflow", "HalfHourlyNaturalInflow", "MonthlyNaturalInflow"]
        for prefix in prefixes, i = 1:2
            touch(joinpath(hydro_dir, "$(prefix)_Asset$(i)_RefYear5000_Flat.csv"))
        end
        touch(joinpath(hydro_dir, "MaxEnergyYear_RefYear5000_Flat.csv"))

        files = ParseISP.discover_isp2026_hydro_trace_files(directory, 1)
        @test length(files) == 7
    end

    # Daily natural inflow trace, including a real released-date gap (not fabricated).
    mktempdir() do directory
        path = joinpath(directory, "DailyNaturalInflow_Gordon_RefYear5000_Flat.csv")
        rows = Any[
            (2042, 6, day, day == 27 ? missing : 10.0 + day) for day = 25:30 if day != 28
        ]
        _write_test_csv(path, ["Year", "Month", "Day", "Inflows"], rows)

        table = ParseISP.read_isp2026_hydro_daily_trace(path, 3)
        @test table.Day == [25, 26, 27, 29, 30]
        @test table.hydro_asset == fill("Gordon", 5)
        @test table.scenario == fill("Accelerated Transition", 5)
        @test ismissing(table.Inflows[3])

        # A renamed value column, an impossible date or a repeated day must fail rather than
        # read the wrong column, drop the row or keep two inflows for one day.
        for (header, rows) in (
            (["Year", "Month", "Day", "Value"], [(2042, 6, 1, 1.0)]),
            (["Year", "Month", "Day", "Inflows"], [(2042, 13, 1, 1.0)]),
            (["Year", "Month", "Day", "Inflows"], [(2042, 6, 1, 1.0), (2042, 6, 1, 2.0)]),
        )
            _write_test_csv(path, header, rows)
            @test_throws ArgumentError ParseISP.read_isp2026_hydro_daily_trace(path, 1)
        end
    end

    # Half-hourly trace, including released gaps in specific intervals.
    mktempdir() do directory
        path =
            joinpath(directory, "HalfHourlyNaturalInflow_Kuranda Weir_RefYear5000_Flat.csv")
        header = vcat(["Year", "Month", "Day"], lpad.(string.(1:48), 2, '0'))
        row1 = vcat([2042, 6, 1], fill(1.0, 48))
        row2 = vcat([2042, 6, 2], vcat(fill(1.0, 10), fill(missing, 3), fill(1.0, 35)))
        _write_test_csv(path, header, [row1, row2])

        table = ParseISP.read_isp2026_hydro_halfhourly_trace(path, 2)
        @test table.hydro_asset == fill("Kuranda Weir", 2)
        @test ismissing(table[2, Symbol("11")])
        # A file without the half-hour columns must fail rather than read as an empty day.
        _write_test_csv(path, ["Year", "Month", "Day"], [(2042, 6, 1)])
        @test_throws ArgumentError ParseISP.read_isp2026_hydro_halfhourly_trace(path, 1)
    end

    # Filename-labelled monthly (verified daily-shaped) trace, literal `1` column normalized to `value`.
    mktempdir() do directory
        path = joinpath(directory, "MonthlyNaturalInflow_Talbingo_RefYear5000_Flat.csv")
        rows = [(2020, 7, day, Float64(day)) for day = 1:5]
        _write_test_csv(path, ["Year", "Month", "Day", "1"], rows)

        table = ParseISP.read_isp2026_hydro_daily_value_trace(path, 1)
        @test table.hydro_asset == fill("Talbingo", 5)
        @test table.value == Float64.(1:5)
    end

    # MaxEnergyYear: wide plant columns preserved verbatim in source order, no wide-to-long transform.
    mktempdir() do directory
        path = joinpath(directory, "MaxEnergyYear_RefYear5000_Flat.csv")
        _write_test_csv(
            path,
            ["Year", "BARRON-1", "HUMENSW"],
            [(2020, 39.876, 56.032), (2021, 47.788, 73.645)],
        )

        table = ParseISP.read_isp2026_hydro_max_energy_year(path, 1)
        @test string.(names(table))[(end-1):end] == ["BARRON-1", "HUMENSW"]
        @test table[!, Symbol("BARRON-1")] == [39.876, 47.788]
        # A repeated year must fail rather than keep two energy limits for one year.
        _write_test_csv(path, ["Year", "BARRON-1"], [(2020, 1.0), (2020, 2.0)])
        @test_throws ArgumentError ParseISP.read_isp2026_hydro_max_energy_year(path, 1)
    end
end
