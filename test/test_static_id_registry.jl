using Test, Arrow, CSV, DataFrames, Dates, TOML

@testset "Static IDs follow request order" begin
    registry = ParseISP.StaticIDRegistry(ISP24())
    ParseISP.static_ids!(registry, :bus, ["B", "A", "C"])
    @test ParseISP.static_ids!(registry, :bus, ["D", "A", "AA"]) ==
          Dict("D" => 5, "A" => 2, "AA" => 4)
end

@testset "overwrite=true deletes only the output root" begin
    mktempdir() do root
        downloadpath = joinpath(root, "pisp-downloads")
        output_root = joinpath(root, "pisp-datasets")
        kept = [
            joinpath(downloadpath, "Traces", "trace.parquet"),
            joinpath(downloadpath, "Auxiliary", "CapacityOutlook2026.parquet"),
            joinpath(root, "pisp-reports", "report.pdf"),
        ]
        for path in vcat(kept, joinpath(output_root, "Bus.csv"))
            mkpath(dirname(path))
            write(path, "x")
        end
        request = (; overwrite = true, output_root, downloadpath)

        # Source and output roots that overlap, or an implicit output root (the working
        # directory), would delete source data, so the reset refuses before deleting.
        for unsafe in (joinpath(downloadpath, "pisp-datasets"), root, nothing)
            @test_throws ArgumentError ParseISP._reset_isp_build!(
                merge(request, (; output_root = unsafe)),
            )
        end
        @test isfile(joinpath(output_root, "Bus.csv"))

        ParseISP._reset_isp_build!(request)
        @test all(isfile, kept)
        @test !ispath(output_root)
    end
end

@testset "overwrite=false refuses an output root whose static IDs differ" begin
    mktempdir() do root
        CSV.write(
            joinpath(root, "Generator.csv"),
            DataFrame(id_gen = [1, 2], name = ["A", "B"]),
        )
        request = (;
            overwrite = false,
            output_root = root,
            write_csv = true,
            write_arrow = false,
            edition = ISP24(),
        )
        ts = ParseISP.ParseISPtimeStatic()
        ts.gen = DataFrame(id_gen = [1, 2], name = ["A", "B"])
        @test ParseISP._check_isp_static_ids(ts, request) === nothing
        # The kept file would lack C, or give ID 2 to B rather than C.
        for (ids, names) in (([1, 2, 3], ["A", "B", "C"]), ([1, 2], ["A", "C"]))
            ts.gen = DataFrame(id_gen = ids, name = names)
            @test_throws ArgumentError ParseISP._check_isp_static_ids(ts, request)
        end
        # A format this build does not write is still kept, so it is checked too.
        ts.gen = DataFrame(id_gen = [1, 2], name = ["A", "B"])
        Arrow.write(
            joinpath(root, "Generator.arrow"),
            DataFrame(id_gen = [1], name = ["B"]),
        )
        @test_throws ArgumentError ParseISP._check_isp_static_ids(ts, request)
    end
end

@testset "Dataset.toml lists what a root holds and refuses other options" begin
    mktempdir() do root
        request = (;
            edition = ISP26(),
            output_root = root,
            scenarios = [2],
            spatial_resolution = :rez,
            reftrace = [2017],
            effective_poes = [10],
        )
        ParseISP._record_isp_dataset!(request, [(key = 2030,)])
        ParseISP._record_isp_dataset!(
            merge(request, (; reftrace = [5000])),
            [(key = 2035,)],
        )
        record = TOML.parsefile(joinpath(root, "Dataset.toml"))
        @test record["reftrace"] == [2017, 5000]
        @test record["schedules"] == ["2030", "2035"]
        # Resumed windows would hold Step Change only, so another scenario set must rebuild.
        @test_throws ArgumentError ParseISP._record_isp_dataset!(
            merge(request, (; scenarios = [1, 2, 3])),
            [],
        )
    end
    mktempdir() do root
        touch(joinpath(root, "Generator.csv"))
        @test_throws ArgumentError ParseISP._record_isp_dataset!(
            (; edition = ISP24(), output_root = root, scenarios = [1]),
            [],
        )
    end
    # A static-only build records no `scenarios`; a full build into its root adds its own.
    mktempdir() do root
        static = (; edition = ISP26(), output_root = root, spatial_resolution = :rez)
        ParseISP._record_isp_dataset!(static, [])
        full = merge(static, (; scenarios = [2], tstep = 30))
        ParseISP._record_isp_dataset!(full, [])
        record = TOML.parsefile(joinpath(root, "Dataset.toml"))
        @test (record["scenarios"], record["tstep"]) == ([2], 30)
        @test_throws ArgumentError ParseISP._record_isp_dataset!(
            merge(full, (; tstep = 60)),
            [],
        )
    end
end

@testset "Dataset.toml compares an input file by its contents" begin
    mktempdir() do root
        timeslice = joinpath(root, "timeslice.csv")
        write(timeslice, "a\n")
        request = (; edition = ISP26(), output_root = joinpath(root, "out"), timeslice)
        ParseISP._record_isp_dataset!(request, [])
        cd(root) do
            @test ParseISP._record_isp_dataset!(
                merge(request, (; timeslice = "./timeslice.csv")),
                [],
            ) === nothing
        end
        write(timeslice, "b\n")
        @test_throws ArgumentError ParseISP._record_isp_dataset!(request, [])
    end
end

@testset "Schedules keep only the requested scenarios" begin
    mktempdir() do root
        request = (;
            edition = ISP26(),
            output_root = root,
            overwrite = false,
            write_csv = true,
            write_arrow = false,
            scenarios = [2],
        )
        tv = ParseISP.ParseISPtimeVarying()
        tv.ess_pmax = DataFrame(
            id = 1:3,
            id_ess = 1,
            scenario = 1:3,
            date = DateTime(2030),
            value = 1.0,
        )
        ParseISP._write_isp_data(
            ParseISP.ParseISPtimeStatic(),
            request,
            tv;
            varying_path = "schedule",
            write_static = false,
            varying_fields = [:ess_pmax],
        )
        written = CSV.read(joinpath(root, "schedule", "ESS_pmax_sched.csv"), DataFrame)
        @test (written.id, written.scenario) == ([1], [2])
    end
end
