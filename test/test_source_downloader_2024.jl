@testset "2024 ISP source downloader manifest guard" begin
    downloader = ParseISP.ISPFileDownloader
    target = downloader.ISPFileTarget(
        :fixture,
        "Fixture source",
        "https://example.test/fixture.zip";
        filename = "fixture.zip",
    )

    mktempdir() do root
        options = downloader.default_file_download_options(
            outdir = joinpath(root, "zip"),
            confirm_overwrite = false,
            skip_existing = true,
        )
        mkpath(joinpath(root, "Extracted"))
        write(joinpath(root, "Extracted", "payload.csv"), "payload")
        entry = ParseISP.ArchiveSourceManifestEntry(
            "fixture",
            target.url,
            "zip/fixture.zip",
            "Extracted",
            ["payload.csv"],
        )
        manifest = Dict("fixture" => entry)
        calls = Ref(0)

        paths = downloader.download_isp_files(
            [target];
            options = options,
            data_root = root,
            manifest = manifest,
            download_function = function (url, path; headers)
                calls[] += 1
                write(path, "PKdownloaded")
                return path
            end,
        )
        @test calls[] == 0
        @test paths == [joinpath(options.outdir, "fixture.zip")]

        rm(joinpath(root, "Extracted", "payload.csv"))
        paths = downloader.download_isp_files(
            [target];
            options = options,
            data_root = root,
            manifest = manifest,
            download_function = function (url, path; headers)
                calls[] += 1
                write(path, "PKdownloaded")
                return path
            end,
        )
        @test calls[] == 1
        @test isfile(paths[1])

        write(paths[1], "existing")
        downloader.download_isp_files(
            [target];
            options = options,
            overwrite = true,
            data_root = root,
            manifest = manifest,
            download_function = function (url, path; headers)
                calls[] += 1
                write(path, "PKreplacement")
                return path
            end,
        )
        @test calls[] == 2
        @test read(paths[1], String) == "PKreplacement"
    end

    mktempdir() do outdir
        bad_target = downloader.ISPFileTarget(
            :bad_fixture,
            "Bad fixture source",
            "https://example.test/bad-fixture.zip";
            filename = "bad-fixture.zip",
        )
        good_target = downloader.ISPFileTarget(
            :good_fixture,
            "Good fixture source",
            "https://example.test/good-fixture.zip";
            filename = "good-fixture.zip",
        )
        options = downloader.default_file_download_options(outdir = outdir)

        paths = downloader.download_isp_files(
            [bad_target, good_target];
            options = options,
            download_function = function (url, path; headers)
                occursin("bad-fixture", url) && error("request failed")
                occursin("good-fixture", url) && write(path, "PKgood")
                return path
            end,
        )
        @test paths == [joinpath(outdir, "good-fixture.zip")]
        @test !isfile(joinpath(outdir, "bad-fixture.zip"))
        @test read(joinpath(outdir, "good-fixture.zip"), String) == "PKgood"
    end
end

@testset "2024 ISP REZ boundary KML download" begin
    downloader = ParseISP.ISPFileDownloader
    target =
        only(filter(t -> t.key == :isp24_rez_boundaries_gis, downloader.isp_file_targets()))
    kml = "<?xml version=\"1.0\" encoding=\"UTF-8\"?><kml xmlns=\"http://www.opengis.net/kml/2.2\"><Document/></kml>"

    mktempdir() do outdir
        options = downloader.default_file_download_options(outdir = outdir)
        paths = downloader.download_isp_files(
            [target];
            options = options,
            download_function = (url, path; headers) -> write(path, kml),
        )
        destination = joinpath(outdir, "indicative-rez-boundaries-2024-gis-data.kml")
        @test paths == [destination]
        @test read(destination, String) == kml
    end
end

@testset "2024 ISP model package download" begin
    stub_download(requested) = (url, path; headers = nothing) -> begin
        push!(requested, url)
        mkpath(dirname(path))
        write(path, "stub")
        return path
    end
    model_urls = [
        "https://www.aemo.com.au/-/media/files/major-publications/isp/2024/supporting-materials/2024-isp-model.zip?rev=3b35a0a57f564ec88098985782d2932c&sc_lang=en",
        "https://www.aemo.com.au/-/media/files/major-publications/isp/2024/supporting-materials/2024-isp-solar-traces.zip",
        "https://www.aemo.com.au/-/media/files/major-publications/isp/2024/supporting-materials/2024-isp-wind-traces.zip",
        "https://www.aemo.com.au/-/media/files/major-publications/isp/2024/supporting-materials/2024-isp-timeslice-traces.zip",
    ]
    manifest_model_urls = [model_urls[1], model_urls[4]]

    mktempdir() do root
        requested_model = String[]
        ParseISP.download_model(
            edition = ISP24(),
            downloadpath = root,
            download_function = stub_download(requested_model),
        )
        @test Set(requested_model) == Set(model_urls)
        @test isfile(joinpath(root, "zip", "2024-isp-model.zip"))
        @test isfile(joinpath(root, "zip", "Traces", "2024-isp-timeslice-traces.zip"))
    end

    mktempdir() do root
        # Even if a refreshed 2024 manifest lists the solar/wind model zips, builds include
        # only `ISP24_BUILD_MODEL_KEYS`.
        manifest_with_unread = vcat(
            ParseISP.ISP24_SOURCE_MANIFEST,
            [
                ParseISP.ArchiveSourceManifestEntry(
                    "isp24_model_solar_traces",
                    model_urls[2],
                    "zip/Traces/2024-isp-solar-traces.zip",
                    "Traces",
                    ["2024 ISP Solar traces/solar/A_RefYear4006.csv"],
                ),
                ParseISP.ArchiveSourceManifestEntry(
                    "isp24_model_wind_traces",
                    model_urls[3],
                    "zip/Traces/2024-isp-wind-traces.zip",
                    "Traces",
                    ["2024 ISP Wind traces/wind/A_RefYear4006.csv"],
                ),
            ],
        )
        selected = ParseISP._isp_selected_source_manifest(
            manifest_with_unread,
            (; effective_tables = Set([:dem_load, :gen_pmax, :gen_inflow])),
        )
        @test !any(e -> e.key == "isp24_model_solar_traces", selected)
        @test !any(e -> e.key == "isp24_model_wind_traces", selected)
        requested_build = String[]
        ParseISP._download_isp_build_sources(
            ISP24(),
            root,
            selected;
            download_function = stub_download(requested_build),
        )
        @test issubset(Set(manifest_model_urls), Set(requested_build))
        @test !(model_urls[2] in requested_build)
        @test !(model_urls[3] in requested_build)
    end

    mktempdir() do root
        requested_assets = String[]
        ParseISP.download_assets(
            edition = ISP24(),
            outdir = root,
            download_function = stub_download(requested_assets),
        )
        @test !isempty(requested_assets)
        @test isempty(intersect(requested_assets, model_urls))
    end
end
