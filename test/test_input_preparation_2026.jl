using ParseISP
using Test

function isp2026_target_path(root::AbstractString, key::Symbol)
    target = only(
        filter(
            target -> target.key == key,
            ParseISP.ISP2026FileDownloader.isp_file_targets(),
        ),
    )
    return joinpath(root, target.subdir, target.filename)
end

function write_isp2026_test_zip(zip_command::AbstractString, path::AbstractString, entries)
    mktempdir() do staging
        for (name, content) in entries
            destination = joinpath(staging, split(name, '/')...)
            mkpath(dirname(destination))
            write(destination, content)
        end
        mkpath(dirname(path))
        cd(staging) do
            run(`$(zip_command) -q -r $(abspath(path)) .`)
        end
    end
    return path
end

function setup_isp2026_archives(zip_command::AbstractString, root::AbstractString)
    archives = (
        :isp26_outlook =>
            ["Core scenarios/2026 ISP - Step Change - Core.xlsx" => "outlook"],
        :isp26_model_solar_traces =>
            ["2026 ISP Solar traces/solar/sample.csv" => "solar"],
        :isp26_model_wind_traces => ["2026 ISP Wind traces/wind/sample.csv" => "wind"],
    )
    manifest = ParseISP.ISPSourceManifestEntry[]
    for (key, entries) in archives
        path = isp2026_target_path(root, key)
        write_isp2026_test_zip(zip_command, path, entries)
        push!(
            manifest,
            ParseISP.ArchiveSourceManifestEntry(
                String(key),
                "https://example.test/$(key).zip",
                replace(relpath(path, root), '\\' => '/'),
                key == :isp26_outlook ? "" : "Traces",
                first.(entries),
            ),
        )
    end
    return manifest
end

@testset "2026 ISP input preparation" begin
    zip_command = Sys.which("zip")
    unzip_command = Sys.which("unzip")
    if zip_command === nothing || unzip_command === nothing
        @test_skip "zip/unzip not available in test environment"
    else
        mktempdir() do root
            manifest = setup_isp2026_archives(zip_command, root)
            sentinel = joinpath(root, "unrelated.txt")
            write(sentinel, "keep")

            @test ParseISP.prepare_isp2026_inputs(
                root;
                manifest,
                add_trace_formats = [:zip, :csv],
            ) == abspath(normpath(root))
            @test read(
                joinpath(root, "Core scenarios", "2026 ISP - Step Change - Core.xlsx"),
                String,
            ) == "outlook"
            @test read(
                joinpath(root, "Traces", "2026 ISP Solar traces", "solar", "sample.csv"),
                String,
            ) == "solar"
            @test read(
                joinpath(root, "Traces", "2026 ISP Wind traces", "wind", "sample.csv"),
                String,
            ) == "wind"
            @test read(sentinel, String) == "keep"

            outlook = joinpath(root, "Core scenarios", "2026 ISP - Step Change - Core.xlsx")
            write(outlook, "local")
            ParseISP.prepare_isp2026_inputs(
                root;
                manifest,
                add_trace_formats = [:zip, :csv],
            )
            @test read(outlook, String) == "local"
            ParseISP.prepare_isp2026_inputs(
                root;
                manifest,
                add_trace_formats = [:zip, :csv],
                overwrite = true,
            )
            @test read(outlook, String) == "outlook"
        end

        @testset "2026 wind prepares its published archive when a build reads it" begin
            mktempdir() do root
                wind = "2026 ISP Wind traces/wind/Bell_Bay_RefYear5000.csv"
                solar = "2026 ISP Solar traces/solar/Alpha_SAT_RefYear5000.csv"
                manifest = ParseISP.ISPSourceManifestEntry[]
                for (key, file) in
                    (("isp26_model_wind_traces", wind), ("isp26_model_solar_traces", solar))
                    archive = "zip/Traces/$(key).zip"
                    write_isp2026_test_zip(
                        zip_command,
                        joinpath(root, archive),
                        [file => "Year,Month,Day\n"],
                    )
                    push!(
                        manifest,
                        ParseISP.ArchiveSourceManifestEntry(
                            key,
                            "https://example.test/$(key).zip",
                            archive,
                            "Traces",
                            [file],
                        ),
                    )
                end
                request = (; effective_tables = [:gen_pmax], reftrace = [5000])
                include_wind =
                    ParseISP._isp2026_published_wind_needed(root, [2026], request)
                @test include_wind
                ParseISP.prepare_isp2026_inputs(
                    root;
                    manifest,
                    reference_years = [2011],
                    add_trace_formats = [:csv],
                    include_published_wind = include_wind,
                )
                @test isfile(joinpath(root, "Traces", wind))
                @test !isfile(joinpath(root, "Traces", solar))
                cache = ParseISP._isp_reftrace_cache_path(root, 2026, :wind, 2026)
                mkpath(dirname(cache))
                touch(cache)
                @test !ParseISP._isp2026_published_wind_needed(root, [2026], request)
                constant = (; effective_tables = [:gen_pmax], reftrace = [2017])
                @test ParseISP._isp2026_published_wind_needed(root, [2026], constant)
            end
        end

        # A required archive that is absent must fail rather than prepare a partial input set.
        mktempdir() do root
            manifest = setup_isp2026_archives(zip_command, root)
            rm(isp2026_target_path(root, :isp26_outlook))
            @test_throws ArgumentError ParseISP.prepare_isp2026_inputs(
                root;
                manifest,
                add_trace_formats = [:zip, :csv],
            )
        end
    end
end

@testset "ISP2026 optional state-demand archive skip policy" begin
    is_state_demand = ParseISP.ISP2026InputPreparation._is_isp2026_state_demand_archive
    has_local_material =
        ParseISP.ISP2026InputPreparation._isp2026_state_demand_archive_has_local_material
    trace_preparation_manifest =
        ParseISP.ISP2026InputPreparation._isp2026_trace_preparation_manifest

    state_entries = filter(is_state_demand, ParseISP.ISP26_SOURCE_MANIFEST)
    tas_subregion = only(
        filter(
            e ->
                e isa ParseISP.ArchiveSourceManifestEntry &&
                basename(e.archive) == "ISP_Demand_Traces_TAS_Step_Change.zip",
            ParseISP.ISP26_SOURCE_MANIFEST,
        ),
    )
    nsw_poe10 =
        only(filter(e -> occursin("NSW_Step_Change_POE10", e.archive), state_entries))
    tas_poe10 =
        only(filter(e -> occursin("TAS_Step_Change_POE10", e.archive), state_entries))
    @testset "predicate positive and negative cases" begin
        @test is_state_demand(nsw_poe10)
        @test is_state_demand(tas_poe10)
        @test !is_state_demand(tas_subregion)
    end

    @testset "local-material classifier" begin
        mktempdir() do root
            @test !has_local_material(nsw_poe10, root)
        end
        mktempdir() do root
            archive = joinpath(root, nsw_poe10.archive)
            mkpath(dirname(archive))
            touch(archive)
            @test has_local_material(nsw_poe10, root)
        end
        mktempdir() do root
            member = first(filter(ParseISP._trace_archive_member, nsw_poe10.files))
            path = joinpath(root, nsw_poe10.extract_root, member)
            mkpath(dirname(path))
            touch(path)
            @test has_local_material(nsw_poe10, root)
        end
        mktempdir() do root
            member = first(filter(ParseISP._trace_archive_member, nsw_poe10.files))
            source = joinpath(root, nsw_poe10.extract_root, member)
            parquet = ParseISP._source_trace_parquet_path(source)
            mkpath(dirname(parquet))
            touch(parquet)
            @test has_local_material(nsw_poe10, root)
        end
    end

    @testset "offline manifest filter" begin
        mktempdir() do root
            manifest = ParseISP.ISPSourceManifestEntry[nsw_poe10, tas_subregion]
            filtered =
                trace_preparation_manifest(manifest, root; download_from_AEMO = false)
            @test nsw_poe10 ∉ filtered
            @test tas_subregion in filtered
        end
        mktempdir() do root
            member = first(filter(ParseISP._trace_archive_member, nsw_poe10.files))
            path = joinpath(root, nsw_poe10.extract_root, member)
            mkpath(dirname(path))
            touch(path)
            filtered =
                trace_preparation_manifest([nsw_poe10], root; download_from_AEMO = false)
            @test nsw_poe10 in filtered
        end
        mktempdir() do root
            manifest = ParseISP.ISPSourceManifestEntry[nsw_poe10, tas_subregion]
            filtered = trace_preparation_manifest(manifest, root; download_from_AEMO = true)
            @test filtered === manifest
        end
    end

    @testset "offline + wholly absent optional archive does not reach archive preparation" begin
        mktempdir() do root
            filtered =
                trace_preparation_manifest([nsw_poe10], root; download_from_AEMO = false)
            @test isempty(filtered)
            @test isempty(
                ParseISP._prepare_trace_sources(
                    root,
                    filtered;
                    add_trace_formats = [:parquet],
                    remove_trace_formats = [:zip, :csv],
                    download_from_AEMO = false,
                ),
            )
        end
    end

    @testset "offline + absent required subregion archive still fails" begin
        # Only the optional state archives may be skipped offline; a missing required
        # subregion archive must fail rather than build without that demand.
        mktempdir() do root
            filtered = trace_preparation_manifest(
                [tas_subregion],
                root;
                download_from_AEMO = false,
            )
            @test_throws ArgumentError ParseISP._prepare_trace_sources(
                root,
                filtered;
                add_trace_formats = [:parquet],
                remove_trace_formats = [:zip, :csv],
                download_from_AEMO = false,
            )
        end
    end

    @testset "2026 ISP model file target" begin
        expected_url = "https://www.aemo.com.au/-/media/files/major-publications/isp/2026/isp-model/2026-isp-model.zip"
        target = only(
            filter(
                t -> t.key == :isp26_model,
                ParseISP.ISP2026FileDownloader.isp_file_targets(),
            ),
        )
        @test target.url == expected_url
        @test target.filename == "2026-isp-model.zip"
        @test target.subdir == "zip"
        @test ParseISP.ISP26_SOURCE_MANIFEST_BY_KEY["isp26_model"].url == expected_url

        stub_download(requested) =
            (url, path; headers = nothing) -> begin
                push!(requested, url)
                mkpath(dirname(path))
                write(path, "stub")
                return path
            end
        model_urls = [
            "https://www.aemo.com.au/-/media/files/major-publications/isp/2026/isp-model/2026-isp-$(name).zip"
            for name in
            ("model", "solar-traces", "wind-traces", "hydro-traces", "timeslice-traces")
        ]

        mktempdir() do root
            requested_model = String[]
            ParseISP.download_ISP26_model(;
                downloadpath = root,
                download_function = stub_download(requested_model),
            )
            @test Set(requested_model) == Set(model_urls)
            @test isfile(joinpath(root, "zip", "2026-isp-model.zip"))
            @test isfile(joinpath(root, "zip", "Traces", "2026-isp-hydro-traces.zip"))
        end

        mktempdir() do root
            requested_assets = String[]
            ParseISP.download_isp2026_assets(;
                outdir = root,
                download_function = stub_download(requested_assets),
            )
            @test !isempty(requested_assets)
            @test isempty(intersect(requested_assets, model_urls))
        end

        # Repeat Parquet-only build must skip `isp26_model` even though `_isp_selected_source_manifest`
        # drops unread trace families (`dnsp`, `rooftop PV`) before deleting the archive ZIP.
        mktempdir() do root
            zip_command = Sys.which("zip")
            @assert zip_command !== nothing
            xml = "2026 ISP Model/2026 ISP Step Change/Step Change.xml"
            demand = "2026 ISP Model/2026 ISP Step Change/Traces/demand/CNSW_RefYear_5000_Step Change_POE10_OPSO_MODELLING.csv"
            dnsp = "2026 ISP Model/2026 ISP Step Change/Traces/dnsp/CNSW_ESS_RefYear_5000_LV_C1.csv"
            csv_body =
                "Year,Month,Day," *
                join(1:48, ",") *
                "\n2026,7,1," *
                join(fill(1.0, 48), ",") *
                "\n"
            archive_path = isp2026_target_path(root, :isp26_model)
            write_isp2026_test_zip(
                zip_command,
                archive_path,
                [xml => "<MasterDataSet/>", demand => csv_body, dnsp => csv_body],
            )
            unfiltered = ParseISP.ArchiveSourceManifestEntry(
                "isp26_model",
                expected_url,
                "zip/2026-isp-model.zip",
                "",
                [xml, demand, dnsp],
            )
            selected = ParseISP._isp_selected_source_manifest(
                [unfiltered],
                (; effective_tables = Set([:dem_load, :gen_pmax, :gen_inflow])),
            )
            ParseISP._prepare_trace_sources(
                root,
                selected;
                add_trace_formats = [:parquet],
                remove_trace_formats = [:zip, :csv],
                download_from_AEMO = false,
            )
            @test !isfile(archive_path)
            @test isfile(joinpath(root, xml))
            @test !ParseISP._trace_archive_parquet_present(unfiltered, root)
            requested_repeat = String[]
            ParseISP._download_isp_build_sources(
                Val(2026),
                root,
                selected;
                download_function = stub_download(requested_repeat),
            )
            @test !(expected_url in requested_repeat)
            @test !(model_urls[2] in requested_repeat)
        end

        # `_isp_selected_source_manifest` keeps only `ISP26_BUILD_MODEL_KEYS`, omitting the
        # unused `isp26_model_solar_traces` archive even when `:gen_pmax` is built.
        selected_2026 = ParseISP._isp_selected_source_manifest(
            ParseISP.ISP26_SOURCE_MANIFEST,
            (; effective_tables = Set([:dem_load, :gen_pmax, :gen_inflow])),
        )
        @test !any(e -> e.key == "isp26_model_solar_traces", selected_2026)
        @test any(e -> e.key == "isp26_model_wind_traces", selected_2026)
        @test any(e -> e.key == "isp26_model_hydro_traces", selected_2026)
    end
end
