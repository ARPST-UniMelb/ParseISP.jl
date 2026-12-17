using Test, Dates, DataFrames, CSV, ParseISP

@testset "Demand Parquet NA and blank values" begin
    mktempdir() do root
        directory = joinpath(root, "Traces", "demand_CNSW_Step Change")
        mkpath(directory)
        for suffix in ("OPSO_MODELLING_PVLITE", "PV_TOT")
            area = suffix == "PV_TOT" ? "_Area1" : ""
            filename = "NSW_CNSW$(area)_RefYear_2017_STEP_CHANGE_POE10_$(suffix).csv"
            open(joinpath(directory, filename), "w") do io
                header = ["Year", "Month", "Day", lpad.(string.(1:48), 2, '0')...]
                println(io, join(header, ","))
                for (day, token) in enumerate(("NA", "\"NA\"", ""))
                    println(
                        io,
                        join(
                            vcat(["2025", "7", string(day), token], fill("0.125", 47)),
                            ",",
                        ),
                    )
                end
            end
        end
        output = ParseISP._consolidate_demand_trace_csvs(directory)
        @test isfile(output)
        rm(directory; recursive = true)
        for reader in (
            ParseISP.read_isp2026_operational_demand_traces,
            ParseISP.read_isp2026_distributed_pv_demand_traces,
        )
            actual = reader(root, 2; reference_year = 2017, poe = 10)
            @test nrow(actual) == 3
            @test all(ismissing, actual[!, "01"])
            @test actual[!, "02"] == fill(0.125, 3)
        end
    end
end

function write_demand_parquet_fixture(
    root,
    subregion;
    references = [2017, 2020],
    poes = [10, 50],
)
    directory = joinpath(root, "Traces", "demand_$(subregion)_Step Change")
    mkpath(directory)
    state = subregion == "CNSW" ? "NSW" : "VIC"
    sources = [
        ("", "OPSO_MODELLING"),
        ("", "OPSO_MODELLING_PVLITE"),
        ("", "PV_TOT"),
        ("_Area1", "PV_TOT"),
    ]
    subregion == "MEL" && push!(sources, ("_Area2", "PV_TOT"))
    for reference in references, poe in poes, (area, component) in sources
        last_date = isempty(area) ? Date(2029, 12, 31) : Date(2028, 12, 31)
        dates = collect(Date(2025, 7, 1):Day(1):last_date)
        raw = DataFrame(Year = year.(dates), Month = month.(dates), Day = day.(dates))
        for hour = 1:48
            raw[!, lpad(string(hour), 2, '0')] = fill(0.1 * hour, length(dates))
        end
        component == "OPSO_MODELLING" && allowmissing!(raw, "01")
        component == "OPSO_MODELLING" && (raw[1, "01"] = missing)
        filename = "$(state)_$(subregion)$(area)_RefYear_$(reference)_STEP_CHANGE_POE$(poe)_$(component).csv"
        CSV.write(joinpath(directory, filename), raw; quotestrings = poe == 10)
    end
    return directory
end

function demand_float32_roundtrip(table)
    result = copy(table)
    for column in lpad.(string.(1:48), 2, '0')
        result[!, column] = Float64.(Float32.(result[!, column]))
    end
    return result
end

@testset "Weather preparation reads only the current POE" begin
    mktempdir() do root
        write_demand_parquet_fixture(root, "CNSW"; references = [2017], poes = [50])
        request = (
            assets = [:Demand],
            effective_tables = [:dem_load_modelling],
            effective_poes = [10, 50],
            scenarios = [2],
        )
        prepared = (edition_inputs = (root = root, subregions = ["CNSW"]),)
        weather = ParseISP.prepare_isp_weather(
            Val(2026),
            prepared,
            request,
            2017,
            (calendar_years = [2028],),
            50,
        )
        @test unique(weather.demand_modelling_profile.poe) == [50]
    end
end

@testset "Weather preparation re-allocates negative demand unless switched off" begin
    mktempdir() do root
        # SESA is negative in the first half-hour of every day; CSA and NSA absorb it.
        first_value = Dict("CSA" => 1000.0, "NSA" => 200.0, "SESA" => -300.0)
        for subregion in ("CSA", "NSA", "SESA")
            directory = mkpath(joinpath(root, "Traces", "demand_$(subregion)_Step Change"))
            dates = collect(Date(2025, 7, 1):Day(1):Date(2029, 12, 31))
            raw = DataFrame(Year = year.(dates), Month = month.(dates), Day = day.(dates))
            for hour = 1:48
                value = hour == 1 ? first_value[subregion] : 100.0
                raw[!, lpad(string(hour), 2, '0')] = fill(value, length(dates))
            end
            filename = "SA_$(subregion)_RefYear_2017_STEP_CHANGE_POE50_OPSO_MODELLING_PVLITE.csv"
            CSV.write(joinpath(directory, filename), raw)
        end
        prepared = (edition_inputs = (root = root, subregions = ["CSA", "NSA", "SESA"]),)
        weather(options = (;)) = ParseISP.prepare_isp_weather(
            Val(2026),
            prepared,
            merge(
                (
                    assets = [:Demand],
                    effective_tables = [:dem_load_modelling],
                    effective_poes = [50],
                    scenarios = [2],
                ),
                options,
            ),
            2017,
            (calendar_years = [2028], key = 2028),
            50,
        )
        column = first(ParseISP._NORMALIZED_HALF_HOUR_COLUMNS)
        first_column(profile, subregion) = profile[profile.subregion .== subregion, column]
        reallocated =
            @test_logs (:info, r"re-allocated within region") match_mode = :any weather()
        profile = reallocated.demand_modelling_profile
        @test all(==(750.0), first_column(profile, "CSA"))
        @test all(==(150.0), first_column(profile, "NSA"))
        @test all(==(0.0), first_column(profile, "SESA"))
        kept = weather((reallocate_negative_demand = false,)).demand_modelling_profile
        @test all(==(-300.0), first_column(kept, "SESA"))
    end
end

@testset "Demand Parquet source fidelity and selection" begin
    mktempdir() do root
        directories =
            [write_demand_parquet_fixture(root, subregion) for subregion in ("CNSW", "MEL")]
        readers = (
            ParseISP.read_isp2026_operational_demand_traces,
            ParseISP.read_isp2026_distributed_pv_demand_traces,
        )
        full = [reader(root, 2; reference_year = 2017, poe = 10) for reader in readers]
        sparse = [
            reader(root, 2; reference_year = 2017, poe = 10, target_years = [2026, 2028]) for reader in readers
        ]
        for directory in directories
            path = ParseISP._consolidate_demand_trace_csvs(directory)
            @test isfile(path)
            ds = ParseISP._demand_trace_parquet_dataset(path, directory)
            selected = ParseISP._read_demand_trace_parquet(
                ds;
                reference_year = 2017,
                poe = 10,
                target_years = [2026, 2028],
            )
            @test unique(selected.reference_year) == [2017]
            @test unique(selected.poe) == [10]
            @test sort(unique(selected.Year)) == [2026, 2028]
            @test eltype(selected[!, "01"]) <: Union{Missing,Float32}
            @test Set(selected.component) ==
                  Set(["OPSO_MODELLING", "OPSO_MODELLING_PVLITE", "PV_TOT"])
            @test Set(skipmissing(selected.area)) ==
                  (occursin("MEL", directory) ? Set(["Area1", "Area2"]) : Set(["Area1"]))
            # A reference year absent from the Parquet must fail rather than return no rows.
            @test_throws ArgumentError ParseISP._read_demand_trace_parquet(
                ds;
                reference_year = 2011,
            )
            rm(directory; recursive = true)
        end
        for (index, reader) in enumerate(readers)
            @test isequal(
                demand_float32_roundtrip(full[index]),
                reader(root, 2; reference_year = 2017, poe = 10),
            )
            actual = reader(
                root,
                2;
                reference_year = 2017,
                poe = 10,
                target_years = [2026, 2028],
            )
            @test isequal(demand_float32_roundtrip(sparse[index]), actual)
            @test first(actual.source_row) ==
                  2 + Dates.value(Date(2026, 1, 1) - Date(2025, 7, 1))
            # Calendar 2025 is only half covered by traces that start on 2025-07-01, so it
            # must fail rather than return half a year.
            @test_throws ArgumentError reader(
                root,
                2;
                reference_year = 2017,
                poe = 10,
                target_years = [2025],
            )
        end
        options = (reference_year = 2017, poe = 10, target_years = [2026, 2028])
        stats = Dict{Symbol,Any}(:row_group_loads => [])
        pair = ParseISP._read_isp2026_demand_pair(root, 2; options..., stats)
        @test isequal(pair.operational_demand, demand_float32_roundtrip(sparse[1]))
        @test isequal(pair.distributed_pv, demand_float32_roundtrip(sparse[2]))
        # One dataset open per subregion, loading only the requested years' row groups.
        @test stats[:dataset_opens] == length(directories)
        @test stats[:row_groups_loaded] ==
              length(directories) * length(options.target_years)
        for mixed in (false, true)
            if mixed
                directory = write_demand_parquet_fixture(
                    root,
                    "CNSW";
                    references = [2017],
                    poes = [10],
                )
                rm(directory * ".parquet")
            end
            stats = Dict{Symbol,Any}(:row_group_loads => [])
            profiles = ParseISP._isp2026_demand_profiles(
                root,
                [2],
                options.target_years,
                2017,
                10,
                ["CNSW", "MEL"];
                stats,
            )
            for (field, selection) in
                ((:demand, (rooftop = false,)), (:rooftop, (demand = false,)))
                expected = ParseISP._isp2026_demand_profiles(
                    root,
                    [2],
                    options.target_years,
                    2017,
                    10,
                    ["CNSW", "MEL"];
                    selection...,
                )
                @test isequal(getproperty(profiles, field), getproperty(expected, field))
            end
            @test stats[:dataset_opens] == (mixed ? 1 : 2)
            @test stats[:row_groups_loaded] ==
                  (mixed ? 1 : 2) * length(options.target_years)
        end
    end
end

@testset "Demand Parquet archive and replacement safety" begin
    mktempdir() do root
        staging = joinpath(root, "staging")
        directory =
            write_demand_parquet_fixture(staging, "CNSW"; references = [2017], poes = [10])
        filenames = readdir(directory)
        write(joinpath(directory, ".DS_Store"), "metadata")
        write(joinpath(directory, "._trace.csv"), "metadata")
        mkpath(joinpath(staging, "Traces", "__MACOSX"))
        write(joinpath(staging, "Traces", "__MACOSX", "junk.csv"), "metadata")
        archive = joinpath(root, "demand.zip")
        directory_name = basename(directory)
        cd(joinpath(staging, "Traces")) do
            run(`zip -q -r $archive $directory_name __MACOSX`)
        end
        destination = joinpath(root, "Traces")
        output_directory = joinpath(destination, basename(directory))
        output = output_directory * ".parquet"
        ParseISP._prepare_trace_archive(archive, destination; remove_trace_formats = [:csv])
        @test isfile(archive)
        @test isfile(output)
        @test all(filename -> !isfile(joinpath(output_directory, filename)), filenames)
        before = read(output)
        ParseISP._prepare_trace_archive(archive, destination)
        @test read(output) == before
        @test all(filename -> !isfile(joinpath(output_directory, filename)), filenames)
        entry = ParseISP.ArchiveSourceManifestEntry(
            "demand",
            "https://example.test/demand.zip",
            "demand.zip",
            "Traces",
            joinpath.(basename(directory), filenames),
        )
        @test ParseISP._trace_archive_parquet_present(entry, root)
        ParseISP.export_trace_csvs(output)
        @test isfile(output)
        @test all(filename -> isfile(joinpath(output_directory, filename)), filenames)
        ParseISP._consolidate_demand_trace_csvs(output_directory)
        before = read(output)
        path = joinpath(output_directory, first(filenames))
        original = read(path)
        write(path, "Year,Month,Day,01\n2025,7,1,invalid\n")
        @test_throws Exception ParseISP._consolidate_demand_trace_csvs(output_directory)
        broken_archive = joinpath(root, "broken-demand.zip")
        cd(destination) do
            run(`zip -q -r $broken_archive $directory_name`)
        end
        # An existing Parquet is trusted even with `overwrite = true`, so this never
        # inspects (or fails on) the corrupted CSV.
        ParseISP._prepare_trace_archive(
            broken_archive,
            destination;
            overwrite = true,
            remove_trace_formats = [:zip, :csv],
        )
        @test read(output) == before
        @test !isfile(broken_archive)
        @test isfile(archive)
        @test !isfile(path)
        write(path, original)
        # A repeated source file or a missing day must fail and leave the existing Parquet
        # untouched rather than write doubled or gapped demand.
        @test_throws ArgumentError ParseISP._consolidate_demand_trace_csvs(
            output_directory;
            files = [path, path],
        )
        raw = CSV.read(path, DataFrame)
        CSV.write(path, raw[[1; 3:nrow(raw)], :])
        @test_throws ArgumentError ParseISP._consolidate_demand_trace_csvs(output_directory)
        @test read(output) == before
        write(path, original)
        ParseISP._prepare_trace_archive(
            archive,
            destination;
            remove_trace_formats = [:zip, :csv],
        )
        @test !isfile(archive)
    end
end

function write_parquet_fixture(
    directory,
    filename;
    first_date = Date(2022, 7, 1),
    last_date = Date(2024, 12, 31),
)
    mkpath(directory)
    dates = collect(first_date:Day(1):last_date)
    table = DataFrame(Year = year.(dates), Month = month.(dates), Day = day.(dates))
    for hour = 1:48
        table[!, string(hour)] = fill(0.125, length(dates))
    end
    CSV.write(joinpath(directory, filename), table)
    return table
end

@testset "Parquet availability request reuse" begin
    mktempdir() do root
        directory = joinpath(root, "Traces", "solar_2011")
        # Two sites are enough to prove that one Parquet scan is reused across
        # multiple requested source groups.
        for site = 1:2
            write_parquet_fixture(directory, "Site$(site)_SAT_RefYear2011.csv")
        end
        expected = ParseISP.read_isp2026_solar_availability_traces(
            root;
            reference_year = 2011,
            target_years = [2024],
        )
        ParseISP.consolidate_trace_csvs(directory)
        rm(directory; recursive = true)
        stats = Dict{Symbol,Any}(:row_group_loads => [])
        actual = ParseISP.read_isp2026_solar_availability_traces(
            root;
            reference_year = 2011,
            target_years = [2024],
            stats,
        )
        @test isequal(actual, expected)
        @test stats[:dataset_opens] == 1
        @test stats[:row_groups_loaded] == 1
    end
end

@testset "Parquet availability reader contracts" begin
    mktempdir() do root
        directory = joinpath(root, "Traces", "solar_2011")
        filename = "Alpha_SAT_RefYear2011.csv"
        write_parquet_fixture(directory, filename)
        csv_all =
            ParseISP.read_isp2026_solar_availability_traces(root; reference_year = 2011)
        csv_slice = ParseISP.read_isp2026_solar_availability_traces(
            root;
            reference_year = 2011,
            target_years = [2024],
        )
        ParseISP.consolidate_trace_csvs(directory)
        rm(joinpath(directory, filename))
        @test isequal(
            csv_all,
            ParseISP.read_isp2026_solar_availability_traces(root; reference_year = 2011),
        )
        @test isequal(
            csv_slice,
            ParseISP.read_isp2026_solar_availability_traces(
                root;
                reference_year = 2011,
                target_years = [2024],
            ),
        )
        # Traces that start on 2022-07-01 only half cover 2022, which must fail rather than
        # return half a year.
        @test_throws ArgumentError ParseISP.read_isp2026_solar_availability_traces(
            root;
            reference_year = 2011,
            target_years = [2022],
        )
        stored = ParseISP._read_trace_parquet(directory * ".parquet"; target_years = [2024])
        profiles = ParseISP._empty_utility_vre_profiles()
        ParseISP._isp2024_append_vre_profile!(
            profiles,
            Dict(),
            joinpath(directory, filename),
            "Alpha",
            :solar,
            ParseISP.ISP24_EXISTING_SOLAR_TRACE_SOURCE;
            stored,
            parquet_metadata = ParseISP._trace_parquet_dataset(directory * ".parquet").metadata,
        )
        @test profiles.source_row == csv_slice.source_row
        @test nrow(profiles) == 366
    end
end

@testset "Consolidated trace Parquet" begin
    mktempdir() do root
        directory = joinpath(root, "solar_2011")
        write_parquet_fixture(directory, "Alpha_SAT_RefYear2011.csv")
        write_parquet_fixture(directory, "Beta_FFP_RefYear2011.csv")
        path = ParseISP.consolidate_trace_csvs(directory)
        @test isfile(path)
        @test isfile(joinpath(directory, "Alpha_SAT_RefYear2011.csv"))
        selected = ParseISP._read_trace_parquet(path; target_years = [2024])
        @test unique(selected.Year) == [2024]
        @test nrow(selected) == 2 * 366
        @test eltype(selected[!, "01"]) <: Union{Missing,Float32}
        @test all(==(0.125f0), selected[!, "01"])
        # A failed consolidation leaves the existing Parquet untouched.
        before = read(path)
        write(joinpath(directory, "Broken.csv"), "invalid")
        @test_throws ArgumentError ParseISP.consolidate_trace_csvs(
            directory;
            files = [joinpath(directory, "Broken.csv")],
        )
        @test read(path) == before
    end
end

@testset "Trace archive conversion lifecycle" begin
    mktempdir() do root
        staging = joinpath(root, "staging")
        directory = joinpath(staging, "solar_2011")
        filename = "Alpha_SAT_RefYear2011.csv"
        write_parquet_fixture(directory, filename)
        archive = joinpath(root, "solar_r2011.zip")
        cd(staging) do
            run(`zip -q -r $archive solar_2011`)
        end
        destination = joinpath(root, "Traces")
        output = joinpath(destination, "solar_2011.parquet")
        ParseISP._prepare_trace_archive(archive, destination; remove_trace_formats = [:csv])
        @test isfile(archive)
        @test isfile(output)
        @test !isfile(joinpath(destination, "solar_2011", filename))
        before = read(output)
        ParseISP._prepare_trace_archive(archive, destination)
        @test read(output) == before
        @test !isfile(joinpath(destination, "solar_2011", filename))
        ParseISP.export_trace_csvs(output)
        @test isfile(joinpath(destination, "solar_2011", filename))
        @test isfile(output)
        ParseISP._prepare_trace_archive(archive, destination)
        @test isfile(output)
        @test isfile(joinpath(destination, "solar_2011", filename))
        before = read(output)
        entry = ParseISP.ArchiveSourceManifestEntry(
            "solar_2011",
            "https://example.test/solar.zip",
            "solar_r2011.zip",
            "Traces",
            ["solar_2011/" * filename],
        )
        @test ParseISP._trace_archive_parquet_present(entry, root)
        ParseISP._prepare_trace_archive(
            archive,
            destination;
            remove_trace_formats = [:zip, :csv],
        )
        @test !isfile(archive)
        @test read(output) == before
        paths = ParseISP.ISPTraceDownloader.download_traces(
            [ParseISP.ISPTraceDownloader.TraceLink("solar", entry.url)];
            options = ParseISP.ISPTraceDownloader.default_trace_download_options(
                outdir = root,
                skip_existing = true,
                confirm_overwrite = false,
            ),
            data_root = root,
            manifest_by_url = Dict(entry.url => entry),
            download_function = (args...; kwargs...) -> error("unexpected download"),
        )
        @test length(paths) == 1
        @test !isfile(archive)
    end
    mktempdir() do root
        directory = joinpath(root, "solar_2011")
        mkpath(directory)
        write(joinpath(directory, "Broken_RefYear2011.csv"), "invalid")
        archive = joinpath(root, "solar.zip")
        cd(root) do
            run(`zip -q -r $archive solar_2011`)
        end
        @test_throws ArgumentError ParseISP._prepare_trace_archive(
            archive,
            joinpath(root, "dest");
            remove_trace_formats = [:zip, :csv],
        )
        @test !isfile(archive)
        recovery = filter(
            name -> startswith(name, ".trace-staging-"),
            readdir(joinpath(root, "dest")),
        )
        @test length(recovery) == 1
        @test isfile(
            joinpath(root, "dest", only(recovery), "solar_2011", "Broken_RefYear2011.csv"),
        )
    end
end

@testset "Generic trace Parquet CSV export" begin
    mktempdir() do root
        directory = joinpath(root, "solar_2011")
        write_parquet_fixture(directory, "Alpha_SAT_RefYear2011.csv")
        write_parquet_fixture(directory, "Beta_FFP_RefYear2011.csv")
        path = ParseISP.consolidate_trace_csvs(directory)
        rm(joinpath(directory, "Alpha_SAT_RefYear2011.csv"))
        rm(joinpath(directory, "Beta_FFP_RefYear2011.csv"))
        written = ParseISP.export_trace_csvs(path)
        @test sort(written) == sort(
            joinpath.(directory, ["Alpha_SAT_RefYear2011.csv", "Beta_FFP_RefYear2011.csv"]),
        )
        for filename in ("Alpha_SAT_RefYear2011.csv", "Beta_FFP_RefYear2011.csv")
            target = joinpath(directory, filename)
            @test isfile(target)
            recovered = CSV.read(target, DataFrame; normalizenames = false)
            @test nrow(recovered) == Dates.value(Date(2024, 12, 31) - Date(2022, 7, 1)) + 1
            for column in ("01", "24", "48")
                @test all(==(0.125), recovered[!, column])
            end
        end
        @test_throws ArgumentError ParseISP.export_trace_csvs(path)
        written_again = ParseISP.export_trace_csvs(path; overwrite = true)
        @test sort(written_again) == sort(written)
    end
end

@testset "Demand trace Parquet CSV export" begin
    mktempdir() do root
        directory =
            write_demand_parquet_fixture(root, "CNSW"; references = [2017], poes = [10])
        filenames = sort(readdir(directory))
        path = ParseISP._consolidate_demand_trace_csvs(directory)
        rm(directory; recursive = true)
        ds = ParseISP._demand_trace_parquet_dataset(path, directory)
        written = ParseISP.export_trace_csvs(path)
        @test sort(written) == sort(joinpath.(directory, filenames))
        for filename in filenames
            target = joinpath(directory, filename)
            @test isfile(target)
            has_missing = endswith(filename, "_OPSO_MODELLING.csv")
            expected_rows =
                Dates.value(
                    Date(ds.metadata["file_end:"*filename]) -
                    Date(ds.metadata["file:"*filename]),
                ) + 1
            recovered = CSV.read(
                target,
                DataFrame;
                types = Dict(column => Float32 for column in lpad.(string.(1:48), 2, '0')),
                missingstring = ["", "NA"],
                normalizenames = false,
            )
            @test nrow(recovered) == expected_rows
            # Sample the first, middle, and last values rather than repeating the
            # same round-trip assertion for every half-hour column.
            for hour in (1, 24, 48)
                column = lpad(string(hour), 2, '0')
                expected = Float32(0.1 * hour)
                if has_missing && hour == 1
                    @test ismissing(recovered[1, column])
                    @test all(==(expected), skipmissing(recovered[!, column]))
                else
                    @test all(==(expected), recovered[!, column])
                end
            end
            if has_missing
                @test split(readlines(target)[2], ",")[4:5] == ["", "0.2"]
            end
        end
    end
end

@testset "Bulk trace Parquet CSV export" begin
    mktempdir() do root
        generic_directory = joinpath(root, "availability", "solar_2011")
        write_parquet_fixture(generic_directory, "Alpha_SAT_RefYear2011.csv")
        write_parquet_fixture(generic_directory, "Beta_FFP_RefYear2011.csv")
        ParseISP.consolidate_trace_csvs(generic_directory)
        rm(generic_directory; recursive = true)

        demand_directory =
            write_demand_parquet_fixture(root, "CNSW"; references = [2017], poes = [10])
        demand_filenames = sort(readdir(demand_directory))
        ParseISP._consolidate_demand_trace_csvs(demand_directory)
        rm(demand_directory; recursive = true)

        written = ParseISP.export_all_trace_csvs(root)
        @test sort(written) == sort(
            vcat(
                joinpath.(
                    generic_directory,
                    ["Alpha_SAT_RefYear2011.csv", "Beta_FFP_RefYear2011.csv"],
                ),
                joinpath.(demand_directory, demand_filenames),
            ),
        )
        @test all(isfile, written)

        mirror = joinpath(root, "mirror")
        mirrored = ParseISP.export_all_trace_csvs(root; destination = mirror)
        @test sort(relpath.(mirrored, mirror)) == sort(relpath.(written, root))

        # A corrupt Parquet must stop the export rather than be skipped.
        write(joinpath(root, "broken.parquet"), "not a parquet file")
        @test_throws Exception ParseISP.export_all_trace_csvs(root)
    end
end

@testset "Trace storage policy states and incremental acquisition" begin
    @test_throws ArgumentError ParseISP._validate_trace_formats([:arrow])
    @test_logs (:warn, r"add_trace_formats.*deprecated") @test_throws ArgumentError ParseISP.build_ISP24_datasets(;
        years = [2030],
        add_trace_formats = [:parquet],
        remove_trace_formats = [:parquet],
    )
    @test_logs (:warn, r"add_trace_formats.*deprecated") @test_throws ArgumentError ParseISP.build_ISP26_datasets(;
        years = [2030],
        add_trace_formats = [:parquet],
        remove_trace_formats = [:parquet],
    )
    for deprecated_value in (true, false)
        @test_logs (
            :warn,
            r"write_traces.*deprecated.*always built.*build_isp2024_static_datasets",
        ) @test_throws ArgumentError ParseISP.build_ISP24_datasets(;
            years = [2030],
            write_traces = deprecated_value,
            remove_trace_formats = [:parquet],
        )
        @test_logs (
            :warn,
            r"write_traces.*deprecated.*always built.*build_isp2026_static_datasets",
        ) @test_throws ArgumentError ParseISP.build_ISP26_datasets(;
            years = [2030],
            write_traces = deprecated_value,
            remove_trace_formats = [:parquet],
        )
    end
    @test_logs @test_throws ArgumentError ParseISP.build_ISP24_datasets(;
        years = [2030],
        remove_trace_formats = [:parquet],
    )
    @test_logs @test_throws ArgumentError ParseISP.build_ISP26_datasets(;
        years = [2030],
        remove_trace_formats = [:parquet],
    )
    mktempdir() do root
        @test_logs (:warn, r"add_trace_formats.*deprecated") ParseISP.extract_downloads(;
            data_root = root,
            extract_traces = false,
            add_trace_formats = [:parquet],
        )
    end
    for zip_exists in (false, true),
        csv_exists in (false, true),
        parquet_exists in (false, true),
        remove in (Symbol[], [:csv], [:zip], [:zip, :csv])

        (zip_exists || csv_exists || parquet_exists) || continue
        mktempdir() do root
            source = joinpath(root, "source", "solar_2011")
            filename = "Alpha_SAT_RefYear2011.csv"
            write_parquet_fixture(source, filename; last_date = Date(2022, 7, 2))
            archive = joinpath(root, "solar.zip")
            cd(dirname(source)) do
                run(`zip -q -r $archive solar_2011`)
            end
            destination = joinpath(root, "Traces")
            directory = joinpath(destination, "solar_2011")
            path = joinpath(directory, filename)
            parquet = directory * ".parquet"
            if csv_exists || parquet_exists
                mkpath(directory)
                cp(joinpath(source, filename), path)
                parquet_exists && ParseISP.consolidate_trace_csvs(directory)
                csv_exists || rm(path)
            end
            zip_exists || rm(archive)
            before_csv = csv_exists ? read(path) : nothing
            before_parquet = parquet_exists ? read(parquet) : nothing
            ParseISP._prepare_trace_archive(
                archive,
                destination;
                files = ["solar_2011/" * filename],
                remove_trace_formats = remove,
            )
            @test isfile(parquet)
            @test isfile(archive) == (zip_exists && !(:zip in remove))
            @test isfile(path) ==
                  ((csv_exists || (!parquet_exists && zip_exists)) && !(:csv in remove))
            csv_exists && !(:csv in remove) && @test read(path) == before_csv
            parquet_exists && @test read(parquet) == before_parquet
            @test !any(startswith(".trace-staging-"), readdir(destination))
        end
    end
    mktempdir() do root
        manifest = ParseISP.ISPSourceManifestEntry[]
        archives = String[]
        for ref in (2011, 2012)
            source = joinpath(root, "source", "solar_$(ref)")
            filename = "Alpha_SAT_RefYear$(ref).csv"
            write_parquet_fixture(source, filename; last_date = Date(2022, 7, 2))
            archive = joinpath(root, "source$(ref).zip")
            cd(dirname(source)) do
                run(`zip -q -r $archive $(basename(source))`)
            end
            push!(archives, archive)
            push!(
                manifest,
                ParseISP.ArchiveSourceManifestEntry(
                    "solar_$(ref)",
                    "https://example.test/$(ref).zip",
                    "zip/Traces/solar$(ref).zip",
                    "Traces",
                    ["solar_$(ref)/" * filename],
                ),
            )
        end
        data = joinpath(root, "prepared")
        downloads = Ref(0)
        download = function (url, target; kwargs...)
            downloads[] += 1
            if downloads[] == 2
                @test !isfile(joinpath(data, manifest[1].archive))
                @test isfile(joinpath(data, "Traces", "solar_2011.parquet"))
                @test !isdir(joinpath(data, "Traces", "solar_2011"))
                @test !any(startswith(".trace-staging-"), readdir(joinpath(data, "Traces")))
            end
            cp(archives[downloads[]], target; force = true)
        end
        log = joinpath(root, "events.log")
        open(log, "w") do io
            redirect_stdout(io) do
                ParseISP._prepare_trace_sources(
                    data,
                    manifest;
                    remove_trace_formats = [:zip, :csv],
                    download_from_AEMO = true,
                    download_function = download,
                )
            end
        end
        @test downloads[] == 2
        events = read(log, String)
        @test first(findfirst("Deleting ZIP: solar2011.zip", events)) <
              first(findfirst("Creating Parquet: solar_2011.parquet", events)) <
              first(findfirst("Removing temporary trace staging: solar2011.zip", events)) <
              first(findfirst("Preparing trace archive: solar2012.zip", events))
        @test all(entry -> !isfile(joinpath(data, entry.archive)), manifest)
    end
end

@testset "Parquet-only folder reuses cache under default options offline and online" begin
    mktempdir() do root
        source = joinpath(root, "source", "solar_2011")
        filename = "Alpha_SAT_RefYear2011.csv"
        write_parquet_fixture(source, filename; last_date = Date(2022, 7, 2))
        destination = joinpath(root, "Traces")
        directory = joinpath(destination, "solar_2011")
        path = joinpath(directory, filename)
        mkpath(directory)
        cp(joinpath(source, filename), path)
        parquet = ParseISP.consolidate_trace_csvs(directory)
        rm(directory; recursive = true)
        before = read(parquet)
        for download_from_AEMO in (false, true)
            ParseISP._prepare_trace_archive(
                joinpath(root, "zip", "Traces", "missing.zip"),
                destination;
                files = ["solar_2011/" * filename],
                url = "https://example.test/missing.zip",
                download_from_AEMO,
                download_function = (args...; kwargs...) -> error("unexpected download"),
            )
            @test read(parquet) == before
            @test !isdir(directory)
        end
    end
end

@testset "ISP 2024 demand uses the consolidated demand representation" begin
    mktempdir() do root
        directory = joinpath(root, "Traces", "demand_CNSW_Step Change")
        mkpath(directory)
        filenames = [
            "CNSW_RefYear_$(ref)_STEP_CHANGE_POE10_$(component).csv" for
            ref in (2011, 2012) for component in ("OPSO_MODELLING_PVLITE", "PV_TOT")
        ]
        for filename in filenames
            write_parquet_fixture(directory, filename; last_date = Date(2022, 7, 2))
        end
        archive = joinpath(root, "demand.zip")
        cd(dirname(directory)) do
            run(`zip -q -r $archive $(basename(directory))`)
        end
        ParseISP._prepare_trace_archive(
            archive,
            dirname(directory);
            reference_years = [2011],
            remove_trace_formats = [:zip, :csv],
        )
        @test !isfile(archive)
        @test all(name -> !isfile(joinpath(directory, name)), filenames)
        ds = ParseISP._demand_trace_parquet_dataset(directory * ".parquet", directory)
        @test Set(ParseISP._read_demand_trace_parquet(ds).reference_year) ==
              Set([2011, 2012])
        table = ParseISP.read_csv_source(
            joinpath(directory, first(filenames)),
            ParseISP.ISP24_OPERATIONAL_DEMAND_TRACE_SOURCE,
        )
        @test table.Year == [2022, 2022]
        @test table[!, "01"] == [0.125, 0.125]
    end
end

@testset "2024 demand and rooftop window reads preserve rows and share partitions" begin
    mktempdir() do root
        scenario = only(
            id for
            (id, label) in ParseISP.ISP24_SCENARIO_NAME_BY_ID if label == "Step Change"
        )
        dates = [Date(2027, 12, 31), Date(2028, 1, 1), Date(2028, 1, 2)]
        for subregion in keys(ParseISP.NAME_BY_BUS),
            poe in (10, 50),
            spec in (
                ParseISP.ISP24_OPERATIONAL_DEMAND_TRACE_SOURCE,
                ParseISP.ISP24_DISTRIBUTED_PV_TRACE_SOURCE,
            )

            path = ParseISP.source_path(
                root,
                spec;
                subregion,
                scenario = "Step Change",
                scenario_code = "STEP_CHANGE",
                reference_year = 2017,
                poe,
            )
            mkpath(dirname(path))
            raw = DataFrame(Year = year.(dates), Month = month.(dates), Day = day.(dates))
            for column in lpad.(string.(1:48), 2, '0')
                raw[!, column] = fill(Float64(poe), length(dates))
            end
            CSV.write(path, raw)
        end
        loader(spec, poe; kwargs...) = ParseISP._isp2024_normalized_profiles(
            root,
            spec,
            2017,
            poe;
            scenario_ids = [scenario],
            kwargs...,
        )
        full = loader(ParseISP.ISP24_OPERATIONAL_DEMAND_TRACE_SOURCE, 10)
        expected = filter(row -> year(row.date) == 2028, full)
        @test isequal(
            loader(
                ParseISP.ISP24_OPERATIONAL_DEMAND_TRACE_SOURCE,
                10;
                target_years = [2028],
            ),
            expected,
        )
        for directory in readdir(root; join = true)
            ParseISP._consolidate_demand_trace_csvs(directory)
            rm(directory; recursive = true)
        end
        context = Dict()
        stats = Dict{Symbol,Int}()
        @test isequal(
            loader(
                ParseISP.ISP24_OPERATIONAL_DEMAND_TRACE_SOURCE,
                10;
                target_years = [2028],
                source_groups = context,
                stats,
            ),
            expected,
        )
        loads = stats[:row_groups_loaded]
        rooftop = loader(
            ParseISP.ISP24_DISTRIBUTED_PV_TRACE_SOURCE,
            10;
            rooftop = true,
            target_years = [2028],
            source_groups = context,
            stats,
        )
        @test stats[:row_groups_loaded] == loads
        @test unique(rooftop.source_row) == [3, 4]
        other = loader(
            ParseISP.ISP24_OPERATIONAL_DEMAND_TRACE_SOURCE,
            50;
            target_years = [2028],
            source_groups = context,
        )
        @test unique(other.hh01) == [50.0]
        request = (
            assets = [:Demand],
            effective_tables = [:dem_load],
            effective_poes = [10, 50],
            scenarios = [scenario],
        )
        prepared = (edition_inputs = (paths = (traces_dir = root,),),)
        weather = ParseISP.prepare_isp_weather(
            Val(2024),
            prepared,
            request,
            2017,
            (calendar_years = [2028],),
            50,
        )
        @test isequal(weather.demand_profile, other)
    end
end

@testset "Model-support trace Parquet preserves source tables" begin
    mktempdir() do root
        filename = "MonthlyNaturalInflow_Test_RefYear5000_Flat.csv"
        directory = joinpath(root, "model", "Traces", "hydro")
        mkpath(directory)
        path = joinpath(directory, filename)
        write(path, "Year,Month,Day,Inflows\n2026,7,1,1.25\n2026,7,2,2.5\n")
        expected = ParseISP.read_isp2026_hydro_daily_value_trace(path, 2)
        ParseISP._prepare_trace_archive(
            joinpath(root, "missing.zip"),
            root;
            files = [relpath(path, root)],
            remove_trace_formats = [:csv],
        )
        parquet = ParseISP._source_trace_parquet_path(path)
        @test !isfile(path)
        @test isfile(parquet)
        @test isequal(ParseISP.read_isp2026_hydro_daily_value_trace(path, 2), expected)
        @test ParseISP._isp2026_csv_files(directory, :hydro_traces) == [path]
        @test ParseISP.export_trace_csvs(parquet) == [path]
        @test isequal(
            CSV.read(path, DataFrame),
            DataFrame(
                Year = [2026, 2026],
                Month = [7, 7],
                Day = [1, 2],
                Inflows = [1.25, 2.5],
            ),
        )
    end
end

@testset "Per-file source trace Parquet naming" begin
    mktempdir() do root
        directory = joinpath(root, "timeslice")
        mkpath(directory)
        source = joinpath(directory, "timeslice_RefYear5000.csv")
        table =
            DataFrame(Year = [2026, 2026], Month = [7, 7], Day = [1, 2], Value = [1.0, 2.0])
        CSV.write(source, table)
        parquet = ParseISP._source_trace_parquet_path(source)
        @test parquet == joinpath(directory, "timeslice_RefYear5000.parquet")
        ParseISP._write_source_trace_parquet(table, source)
        @test isfile(parquet)
        @test isequal(ParseISP._read_source_trace(source), table)
        rm(source)
        entry = ParseISP.ArchiveSourceManifestEntry(
            "timeslice",
            "https://example.test/timeslice.zip",
            "timeslice.zip",
            "",
            ["timeslice/timeslice_RefYear5000.csv"],
        )
        @test ParseISP._trace_archive_parquet_present(entry, root)
        exported = ParseISP.export_trace_csvs(parquet)
        @test exported == [source]
        @test isequal(CSV.read(source, DataFrame), table)
    end
end

@testset "A model archive is present with its XML extracted and its traces in Parquet" begin
    mktempdir() do root
        model = joinpath(root, "2026 ISP Model", "2026 ISP Step Change")
        trace = joinpath(model, "Traces", "demand", "CNSW_RefYear_5000_POE10.csv")
        mkpath(dirname(trace))
        table = DataFrame(Year = [2026], Month = [7], Day = [1], Value = [1.0])
        ParseISP._write_source_trace_parquet(table, trace)
        entry = ParseISP.ArchiveSourceManifestEntry(
            "isp26_model",
            "https://example.test/model.zip",
            "zip/model.zip",
            "",
            [relpath(joinpath(model, "Model.xml"), root), relpath(trace, root)],
        )
        @test !ParseISP._trace_archive_parquet_present(entry, root)
        write(joinpath(model, "Model.xml"), "<MasterDataSet/>")
        @test ParseISP._trace_archive_parquet_present(entry, root)
    end
end
