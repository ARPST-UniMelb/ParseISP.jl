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
