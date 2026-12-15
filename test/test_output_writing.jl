using Arrow
using CSV
using DataFrames
using Dates
using Test

@testset "shared output writer" begin
    write_case(root, ts, tv; kwargs...) = ParseISP.write_time_data(
        ts,
        tv;
        varying_path = "varying",
        output_root = root,
        kwargs...,
    )

    ts = ParseISPtimeStatic()
    ts.bus = DataFrame(id_bus = [1], name = ["NQ"])
    ts.ess = DataFrame(
        id_ess = [1, 2],
        emax_nom = Union{Missing,Float64}[missing, 16.0],
        emax_derating_ann = Union{Missing,Float64}[missing, 0.018],
        emax_derating_const = Union{Missing,Float64}[missing, 0.18],
    )
    tv = ParseISPtimeVarying()
    for (field, id_field, id, value) in (
        (:gen_pmax, :id_gen, 2, 123.0),
        (:gen_capacity, :id_gen, 2, 130.0),
        (:ess_capacity, :id_ess, 3, 78.0),
        (:ess_lmax, :id_ess, 3, 65.0),
    )
        setfield!(
            tv,
            field,
            DataFrame(
                :id => [1],
                id_field => [id],
                :scenario => [1],
                :date => [DateTime(2026, 7, 1)],
                :value => [value],
            ),
        )
    end

    mktempdir() do root
        write_case(root, ts, tv; skip_empty = true)
        @test isequal(CSV.read(joinpath(root, "Bus.csv"), DataFrame), ts.bus)
        for (field, filename) in (
            (:gen_pmax, "Generator_pmax_sched"),
            (:gen_capacity, "Generator_capacity_sched"),
            (:ess_capacity, "ESS_capacity_sched"),
            (:ess_lmax, "ESS_lmax_sched"),
        )
            loaded = DataFrame(
                ParseISP._read_arrow(joinpath(root, "varying", filename * ".arrow")),
            )
            @test isequal(loaded, getfield(tv, field))
        end
        # Check missing and present ESS derating values in both formats.
        for loaded in (
            CSV.read(joinpath(root, "ESS.csv"), DataFrame),
            DataFrame(ParseISP._read_arrow(joinpath(root, "ESS.arrow"))),
        )
            @test isequal(loaded, ts.ess)
        end
    end

    mktempdir() do root
        path = joinpath(root, "Bus.csv")
        write(path, "sentinel")
        ParseISP.ParseISPwritedataCSV(ParseISPtimeStatic(), root)
        @test read(path, String) == "sentinel"
    end

    mktempdir() do root
        ParseISP.ParseISPwritedataCSV(ts, root; fields = [:bus, :ess])
        ParseISP.ParseISPwritedataArrow(tv, root; fields = [:gen_capacity])
        @test sort(readdir(root)) ==
              ["Bus.csv", "ESS.csv", "Generator_capacity_sched.arrow"]
    end

    mktempdir() do root
        write_case(
            root,
            ParseISPtimeStatic(),
            ParseISPtimeVarying();
            write_static = false,
            write_varying = false,
            write_arrow = false,
        )
        @test sort(readdir(joinpath(root, "varying"))) ==
              ["ESS_n_sched.csv", "Generator_n_sched.csv"]
    end

    mktempdir() do root
        tv = ParseISPtimeVarying()
        tv.gen_capacity = DataFrame(
            id = [1],
            id_gen = [2],
            scenario = [1],
            date = [DateTime(2026, 7, 1)],
            value = [130.0],
        )
        write_case(
            root,
            ts,
            tv;
            write_static = false,
            write_varying = false,
            varying_fields = [:gen_capacity],
            write_arrow = false,
            skip_empty = true,
        )
        @test readdir(joinpath(root, "varying")) == ["Generator_capacity_sched.csv"]
    end

    mktempdir() do root
        tv = ParseISPtimeVarying()
        tv.gen_n = DataFrame(
            id = [1],
            id_gen = [2],
            scenario = [1],
            date = [DateTime(2026, 7, 1)],
            value = [2],
        )
        tv.ess_n = DataFrame(
            id = [1],
            id_ess = [3],
            scenario = [1],
            date = [DateTime(2026, 7, 1)],
            value = [4],
        )
        varying_path = joinpath(root, "varying")
        mkpath(varying_path)
        generator_path = joinpath(varying_path, "Generator_n_sched.csv")
        write(generator_path, "sentinel")

        write_case(
            root,
            ts,
            tv;
            write_static = false,
            write_varying = false,
            write_arrow = false,
            skip_empty = true,
        )
        @test read(generator_path, String) == "sentinel"
        @test CSV.read(joinpath(varying_path, "ESS_n_sched.csv"), DataFrame).value == [4]

        write_case(
            root,
            ts,
            tv;
            write_static = false,
            write_varying = false,
            write_csv = true,
            write_arrow = false,
            skip_empty = true,
            overwrite = true,
        )
        @test CSV.read(generator_path, DataFrame).value == [2]
    end

    mktempdir() do root
        write_case(
            root,
            ParseISPtimeStatic(),
            ParseISPtimeVarying();
            write_static = false,
            write_varying = false,
            write_arrow = false,
            skip_empty = true,
        )
        @test !ispath(joinpath(root, "varying"))
    end

    mktempdir() do root
        tv = ParseISPtimeVarying()
        tv.dem_load =
            DataFrame(scenario = [1], date = [DateTime(2026, 7, 1)], value = [10.0])
        write_case(
            root,
            ts,
            tv;
            write_static = false,
            varying_fields = [:dem_load],
            write_arrow = false,
            poe = 10,
        )
        @test isfile(joinpath(root, "varying", "Demand_load_poe10_sched.csv"))
    end
end

@testset "read_table" begin
    mktempdir() do root
        sample = DataFrame(
            id = [1, 2],
            name = ["NQ", "SQ"],
            date = [DateTime(2030, 1, 1), DateTime(2030, 7, 1)],
            value = Union{Missing,Float64}[10.5, missing],
        )

        # CSV, Parquet, uncompressed Arrow, and Zstd Arrow round-trips + stem priority (.arrow > .parquet > .csv).
        csv_path = joinpath(root, "Table.csv")
        parquet_path = joinpath(root, "Table.parquet")
        arrow_path = joinpath(root, "Table.arrow")
        raw_arrow_path = joinpath(root, "Raw.arrow")

        ParseISP._write_csv_table(csv_path, sample)
        @test isequal(ParseISP.read_table(root, "Table"), sample)
        @test isequal(read_table(csv_path), sample)

        # Stem falls back to .parquet before .csv when both exist.
        parquet_only =
            DataFrame(id = [9], name = ["P"], date = [DateTime(2031, 1, 1)], value = [2.0])
        ParseISP.Parquet2.writefile(parquet_path, parquet_only)
        @test isequal(ParseISP.read_table(root, "Table"), parquet_only)
        @test isequal(ParseISP.read_table(root, "Table.csv"), sample)

        # Stem prefers .arrow over .parquet and .csv; explicit extension stays strict.
        arrow_only =
            DataFrame(id = [7], name = ["A"], date = [DateTime(2032, 1, 1)], value = [3.0])
        ParseISP._write_arrow_table(arrow_path, arrow_only)
        loaded_arrow = ParseISP.read_table(root, "Table")
        @test isequal(loaded_arrow, arrow_only)
        loaded_arrow.id[1] = 42 # mutable DataFrame
        @test loaded_arrow.id == [42]
        @test isequal(ParseISP.read_table(root, "Table.parquet"), parquet_only)
        @test isequal(ParseISP.read_table(root, "Table.csv"), sample)

        # Uncompressed Arrow also reads cleanly.
        Arrow.write(raw_arrow_path, sample)
        @test isequal(ParseISP.read_table(raw_arrow_path), sample)

        # Missing explicit extension does not silently fall back to another format.
        ParseISP._write_csv_table(joinpath(root, "OnlyCSV.csv"), sample)
        @test_throws ArgumentError ParseISP.read_table(root, "OnlyCSV.arrow")
        @test_throws ArgumentError ParseISP.read_table(root, "MissingTable")

        # Unsupported explicit extension errors clearly.
        bad_path = joinpath(root, "notes.txt")
        write(bad_path, "hello")
        @test_throws ArgumentError ParseISP.read_table(bad_path)
    end
end
