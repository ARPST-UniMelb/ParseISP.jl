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
        hydro_dir = joinpath(directory, "Traces", "hydro")
        mkpath(hydro_dir)
        for prefix in ["HalfHourlyNaturalInflow", "MonthlyNaturalInflow"], i = 1:2
            touch(joinpath(hydro_dir, "$(prefix)_Asset$(i)_RefYear5000_Flat.csv"))
        end
        touch(joinpath(hydro_dir, "MaxEnergyYear_RefYear5000_Flat.csv"))

        files = ParseISP.discover_isp2026_hydro_trace_files(directory)
        @test length(files) == 5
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

    # Filename-labelled monthly (verified daily-shaped) traces: the Snowy `1` column and the
    # Tasmanian `Inflows` column are both normalized to `value`.
    mktempdir() do directory
        for (asset, column) in (("Talbingo", "1"), ("Tasmania", "Inflows"))
            path = joinpath(directory, "MonthlyNaturalInflow_$(asset)_RefYear5000_Flat.csv")
            rows = [(2020, 7, day, Float64(day)) for day = 1:5]
            _write_test_csv(path, ["Year", "Month", "Day", column], rows)

            table = ParseISP.read_isp2026_hydro_daily_value_trace(path, 1)
            @test table.hydro_asset == fill(asset, 5)
            @test table.value == Float64.(1:5)
        end

        # An extra value column or a repeated day must fail rather than silently drop a
        # column or keep two inflows for one day.
        path = joinpath(directory, "MonthlyNaturalInflow_Tasmania_RefYear5000_Flat.csv")
        for (header, rows) in (
            (["Year", "Month", "Day", "Inflows", "Extra"], [(2042, 6, 1, 1.0, 2.0)]),
            (["Year", "Month", "Day", "Inflows"], [(2042, 6, 1, 1.0), (2042, 6, 1, 2.0)]),
        )
            _write_test_csv(path, header, rows)
            @test_throws ArgumentError ParseISP.read_isp2026_hydro_daily_value_trace(
                path,
                1,
            )
        end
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
