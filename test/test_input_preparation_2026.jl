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
    solar_csv = "Year,Month,Day,Value\n2026,7,1,1.0\n"
    wind_csv = "Year,Month,Day,Value\n2026,7,1,2.0\n"
    archives = (
        :isp26_outlook =>
            ["Core scenarios/2026 ISP - Step Change - Core.xlsx" => "outlook"],
        :isp26_model_solar_traces =>
            ["2026 ISP Solar traces/solar/sample.csv" => solar_csv],
        :isp26_model_wind_traces =>
            ["2026 ISP Wind traces/wind/sample.csv" => wind_csv],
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

            ParseISP.extract_downloads(; data_root = root, manifest)
            @test read(
                joinpath(root, "Core scenarios", "2026 ISP - Step Change - Core.xlsx"),
                String,
            ) == "outlook"
            @test read(
                joinpath(root, "Traces", "2026 ISP Solar traces", "solar", "sample.csv"),
                String,
            ) == "Year,Month,Day,Value\n2026,7,1,1.0\n"
            @test isfile(
                joinpath(
                    root,
                    "Traces",
                    "2026 ISP Solar traces",
                    "solar",
                    "sample.parquet",
                ),
            )
            @test read(
                joinpath(root, "Traces", "2026 ISP Wind traces", "wind", "sample.csv"),
                String,
            ) == "Year,Month,Day,Value\n2026,7,1,2.0\n"
            @test isfile(
                joinpath(root, "Traces", "2026 ISP Wind traces", "wind", "sample.parquet"),
            )
            @test read(sentinel, String) == "keep"

            outlook = joinpath(root, "Core scenarios", "2026 ISP - Step Change - Core.xlsx")
            write(outlook, "local")
            ParseISP.extract_downloads(; data_root = root, manifest)
            @test read(outlook, String) == "local"
        end

        @testset "2026 wind prepares its published archive when a build reads it" begin
            mktempdir() do root
                wind = "2026 ISP Wind traces/wind/Bell_Bay_RefYear5000.csv"
                solar = "2026 ISP Solar traces/solar/Alpha_SAT_RefYear5000.csv"
                trace_csv =
                    "Year,Month,Day," *
                    join(lpad.(1:48, 2, '0'), ",") *
                    "\n2026,7,1," *
                    join(fill("0.5", 48), ",") *
                    "\n"
                manifest = ParseISP.ISPSourceManifestEntry[]
                for (key, file) in
                    (("isp26_model_wind_traces", wind), ("isp26_model_solar_traces", solar))
                    archive = "zip/Traces/$(key).zip"
                    write_isp2026_test_zip(
                        zip_command,
                        joinpath(root, archive),
                        [file => trace_csv],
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
                request = (
                    effective_tables = [:gen_pmax],
                    reftrace = [5000],
                    remove_trace_formats = Symbol[],
                    download_from_AEMO = false,
                )
                archive = only(filter(e -> e.key == "isp26_model_wind_traces", manifest))
                ParseISP.extract_downloads(;
                    data_root = root,
                    manifest,
                    reference_years = [2011],
                )
                ParseISP._prepare_isp2026_published_wind(root, archive, request, [2026])
                @test isfile(joinpath(root, "Traces", wind))
                @test isfile(
                    joinpath(root, "Traces", "2026 ISP Wind traces", "wind.parquet"),
                )
                @test !isfile(joinpath(root, "Traces", solar))
                cache = ParseISP._isp_reftrace_cache_path(root, ISP26(), :wind, 2026)
                mkpath(dirname(cache))
                touch(cache)
                rm(joinpath(root, "Traces", wind))
                rm(joinpath(root, "Traces", "2026 ISP Wind traces", "wind.parquet"))
                ParseISP._prepare_isp2026_published_wind(root, archive, request, [2026])
                @test !isfile(joinpath(root, "Traces", wind))
                constant = merge(request, (; reftrace = [2017]))
                @test ParseISP._isp2026_published_wind_needed(root, [2026], constant)
            end
        end

        # A required non-trace archive that is absent must fail rather than prepare a partial input set.
        mktempdir() do root
            manifest = setup_isp2026_archives(zip_command, root)
            rm(isp2026_target_path(root, :isp26_outlook))
            @test_throws ArgumentError ParseISP.extract_downloads(;
                data_root = root,
                manifest,
            )
        end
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

    stub_download(requested) = (url, path; headers = nothing) -> begin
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
        ParseISP.download_model(
            edition = ISP26(),
            downloadpath = root,
            download_function = stub_download(requested_model),
        )
        @test Set(requested_model) == Set(model_urls)
        @test isfile(joinpath(root, "zip", "2026-isp-model.zip"))
        @test isfile(joinpath(root, "zip", "Traces", "2026-isp-hydro-traces.zip"))
    end

    mktempdir() do root
        requested_assets = String[]
        ParseISP.download_assets(
            edition = ISP26(),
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
            remove_trace_formats = [:zip, :csv],
            download_from_AEMO = false,
        )
        @test !isfile(archive_path)
        @test isfile(joinpath(root, xml))
        @test !isfile(joinpath(root, demand))
        @test !ParseISP._trace_archive_parquet_present(unfiltered, root)
        # Repeat offline preparation under default options reuses Parquet without needing the ZIP or recreating CSVs.
        ParseISP._prepare_trace_sources(root, selected; download_from_AEMO = false)
        @test !isfile(joinpath(root, demand))
        requested_repeat = String[]
        ParseISP._download_isp_build_sources(
            ISP26(),
            root,
            selected;
            download_function = stub_download(requested_repeat),
        )
        @test !(expected_url in requested_repeat)
        @test !(model_urls[2] in requested_repeat)
    end

    # Keeping the model ZIP with `remove_trace_formats = [:csv]` and selecting no trace
    # (for example `assets = [:Line]`) extracts only the selected XML files and never
    # restores deleted trace CSVs.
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
        selected_full = ParseISP._isp_selected_source_manifest(
            [unfiltered],
            (; effective_tables = Set([:dem_load, :gen_pmax, :gen_inflow])),
        )
        ParseISP.extract_downloads(;
            data_root = root,
            manifest = selected_full,
            remove_trace_formats = [:csv],
            download_from_AEMO = false,
        )
        @test isfile(archive_path)
        @test isfile(joinpath(root, xml))
        @test !isfile(joinpath(root, demand))
        @test !isfile(joinpath(root, dnsp))

        selected_line = ParseISP._isp_selected_source_manifest(
            [unfiltered],
            (; effective_tables = Set([:line_fwcap, :line_rvcap])),
        )
        @test only(selected_line).files == [xml]
        rm(joinpath(root, xml))
        ParseISP.extract_downloads(;
            data_root = root,
            manifest = selected_line,
            remove_trace_formats = [:csv],
            download_from_AEMO = false,
        )
        @test isfile(archive_path)
        @test isfile(joinpath(root, xml))
        @test !isfile(joinpath(root, demand))
        @test !isfile(joinpath(root, dnsp))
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
