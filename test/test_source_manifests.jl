@testset "ISP source manifests" begin
    mktempdir() do root
        archive_entry = ParseISP.ArchiveSourceManifestEntry(
            "archive",
            "https://example.test/archive.zip",
            "zip/archive.zip",
            "Traces",
            ["a.csv", "nested/b.csv"],
        )
        file_entry = ParseISP.FileSourceManifestEntry(
            "file",
            "https://example.test/file.xlsx",
            "input.xlsx",
        )

        mkpath(joinpath(root, "Traces", "nested"))
        write(joinpath(root, "Traces", "a.csv"), "a")
        write(joinpath(root, "Traces", "nested", "b.csv"), "b")
        write(joinpath(root, "input.xlsx"), "workbook")

        @test ParseISP.manifest_entry_present(archive_entry, root)
        @test ParseISP.manifest_entry_present(file_entry, root)
        rm(joinpath(root, "Traces", "a.csv"))
        @test !ParseISP.manifest_entry_present(archive_entry, root)
        rm(joinpath(root, "input.xlsx"))
        @test !ParseISP.manifest_entry_present(file_entry, root)
    end

    demand_url = "https://www.aemo.com.au/2026-06-ISP-Demand-Traces/ISP-Demand-Traces-NSW-Accelerated-Transition-POE10?rev=abc#download"
    solar_url = "https://www.aemo.com.au//2026-06-ISP-Solar-Traces/ISP-Solar-Traces-r2011?rev=def"
    @test ParseISP.canonical_trace_url(demand_url) ==
          "https://www.aemo.com.au/2026-06-ISP-Demand-Traces/ISP-Demand-Traces-NSW-Accelerated-Transition-POE10"
    @test ParseISP.canonical_trace_url(solar_url) ==
          "https://www.aemo.com.au//2026-06-ISP-Solar-Traces/ISP-Solar-Traces-r2011"

    for (downloader, keys, manifest) in (
        (
            ParseISP.ISPFileDownloader,
            ParseISP.ISPFileDownloader.ISP24_BUILD_MODEL_KEYS,
            ParseISP.ISP24_SOURCE_MANIFEST_BY_KEY,
        ),
        (
            ParseISP.ISP2026FileDownloader,
            ParseISP.ISP2026FileDownloader.ISP26_MODEL_KEYS,
            ParseISP.ISP26_SOURCE_MANIFEST_BY_KEY,
        ),
    )
        targets = Dict(target.key => target for target in downloader.isp_file_targets())
        for key in keys
            @test haskey(manifest, String(key))
            @test manifest[String(key)].url == targets[key].url
        end
    end
end
