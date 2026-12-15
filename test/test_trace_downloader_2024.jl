# 2024 ISP trace discovery regression checks (no network).

@testset "2024 ISP trace downloader" begin
    downloader = ParseISP.ISPTraceDownloader

    demand = "https://aemo.com.au/x/isp_demand_traces_nsw_step_change_poe10.zip"
    solar = "https://aemo.com.au/x/isp_solar_traces_2011.zip"
    wind = "https://aemo.com.au/x/isp_wind_traces_2023.zip"
    unrelated = "https://aemo.com.au/x/2024-integrated-system-plan.pdf"

    @test downloader.is_isp24_trace_link(demand)
    @test downloader.is_isp24_trace_link(solar)
    @test downloader.is_isp24_trace_link(wind)
    @test !downloader.is_isp24_trace_link(unrelated)

    html = """
    <div class="field-link"><a href="/x/isp_demand_traces_nsw_step_change_poe10.zip">Demand NSW</a></div>
    <div class="field-link"><a href="/x/isp_solar_traces_2011.zip"><span>Solar 2011</span></a></div>
    <div class="field-link"><a href="/x/not-a-trace.zip">Other</a></div>
    """
    links = downloader.extract_trace_links(html)
    @test links == [
        downloader.TraceLink(
            "Demand NSW",
            "https://aemo.com.au/x/isp_demand_traces_nsw_step_change_poe10.zip",
        ),
        downloader.TraceLink(
            "<span>Solar 2011</span>",
            "https://aemo.com.au/x/isp_solar_traces_2011.zip",
        ),
    ]

    fixture_solar = "https://example.test/isp_solar_traces_2011.zip"
    link = downloader.TraceLink("ISP Solar Traces 2011", fixture_solar)
    @test downloader.filename_for(link, 1) == "ISP_Solar_Traces_2011.zip"

    mktempdir() do outdir
        filename = downloader.filename_for(link, 1)
        destination = joinpath(outdir, filename)
        write(destination, "existing")

        skip_options =
            downloader.default_trace_download_options(outdir = outdir, skip_existing = true)
        fail_download = (url, path; headers) -> error("existing traces should be skipped")
        @test downloader.download_traces(
            [link];
            options = skip_options,
            download_function = fail_download,
        ) == [filename]
        @test read(destination, String) == "existing"

        keep_options = downloader.default_trace_download_options(outdir = outdir)
        @test downloader.download_traces(
            [link];
            options = keep_options,
            overwrite_policy = _ -> false,
            download_function = fail_download,
        ) == [filename]
        @test read(destination, String) == "existing"
    end

    mktempdir() do root
        outdir = joinpath(root, "zip", "Traces")
        mkpath(joinpath(root, "Traces"))
        write(joinpath(root, "Traces", "solar.csv"), "trace")
        guarded_link = downloader.TraceLink(
            "ISP Solar Traces 2011",
            fixture_solar * "?rev=published#download",
        )
        canonical = ParseISP.canonical_trace_url(guarded_link.href)
        entry = ParseISP.ArchiveSourceManifestEntry(
            "trace-solar-2011",
            canonical,
            "zip/Traces/01_ISP_Solar_Traces_2011.zip",
            "Traces",
            ["solar.csv"],
        )
        manifest = Dict(canonical => entry)
        options =
            downloader.default_trace_download_options(outdir = outdir, skip_existing = true)
        calls = Ref(0)

        filenames = downloader.download_traces(
            [guarded_link];
            options = options,
            data_root = root,
            manifest_by_url = manifest,
            download_function = function (url, path; headers)
                calls[] += 1
                write(path, "PKdownloaded")
                return path
            end,
        )
        @test calls[] == 0
        @test filenames == ["01_ISP_Solar_Traces_2011.zip"]

        rm(joinpath(root, "Traces", "solar.csv"))
        downloader.download_traces(
            [guarded_link];
            options = options,
            data_root = root,
            manifest_by_url = manifest,
            download_function = function (url, path; headers)
                calls[] += 1
                write(path, "PKdownloaded")
                return path
            end,
        )
        @test calls[] == 1

        downloader.download_traces(
            [guarded_link];
            options = options,
            overwrite = true,
            data_root = root,
            manifest_by_url = manifest,
            download_function = function (url, path; headers)
                calls[] += 1
                write(path, "PKreplacement")
                return path
            end,
        )
        @test calls[] == 2
        @test read(joinpath(outdir, filenames[1]), String) == "PKreplacement"
    end

    # An already-known URL keeps its manifest-recorded filename wherever it sits in a
    # re-scraped list, so a reorder alone does not redownload an unchanged archive.
    mktempdir() do root
        outdir = joinpath(root, "zip", "Traces")
        mkpath(outdir)
        stale_link = downloader.TraceLink("ISP Solar Traces 2011", fixture_solar)
        canonical = ParseISP.canonical_trace_url(stale_link.href)
        entry = ParseISP.ArchiveSourceManifestEntry(
            "trace-solar-2011",
            canonical,
            "zip/Traces/03_ISP_Solar_Traces_2011.zip",
            "Traces",
            ["solar.csv"],
        )
        manifest = Dict(canonical => entry)
        write(joinpath(outdir, "03_ISP_Solar_Traces_2011.zip"), "already downloaded")

        # A manifest-less lookup derives "ISP_Solar_Traces_2011.zip" from the link text
        # regardless of scrape position. The manifest-recorded "03_ISP_Solar_Traces_2011.zip"
        # must still win instead.
        filler = [
            downloader.TraceLink("Filler $(i)", "https://example.test/filler-$(i).zip")
            for i = 1:4
        ]
        options =
            downloader.default_trace_download_options(outdir = outdir, skip_existing = true)
        calls = Ref(0)
        filenames = downloader.download_traces(
            vcat(filler, [stale_link]);
            options = options,
            data_root = root,
            manifest_by_url = manifest,
            download_function = function (url, path; headers)
                calls[] += 1
                write(path, "PKdownloaded")
                return path
            end,
        )
        @test filenames[end] == "03_ISP_Solar_Traces_2011.zip"
        @test calls[] == 4
        @test read(joinpath(outdir, "03_ISP_Solar_Traces_2011.zip"), String) ==
              "already downloaded"
    end
end
