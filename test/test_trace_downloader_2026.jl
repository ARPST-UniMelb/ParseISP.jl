# 2026 ISP published trace discovery and download mechanics (no network).

@testset "2026 ISP trace downloader" begin
    downloader = ParseISP.ISPTraceDownloader

    # State-level demand aggregates (5 states x 3 scenarios x 2 POE = 30 real URLs, all
    # ending in "-poe" + digits) are excluded: ParseISP's NEM model works at subregion (Bus)
    # granularity, and a state total is always derivable from the subregion-level archives
    # below, never the reverse.
    state_level_demand_poe10 = "https://www.aemo.com.au/-/media/files/major-publications/isp/2026/2026-06-isp-demand-traces/isp-demand-traces-nsw-step-change-poe10.zip"
    state_level_demand_poe50 = "https://www.aemo.com.au/-/media/files/major-publications/isp/2026/2026-06-isp-demand-traces/isp-demand-traces-tas-step-change-poe50.zip"
    # Subregion-level demand archives bundle POE10/POE50/POE90 internally, so their real URLs
    # never carry a POE suffix — kept.
    subregional_demand = "https://www.aemo.com.au/-/media/files/major-publications/isp/2026/2026-06-isp-demand-traces/isp-demand-traces-cnsw-step-change.zip"
    solar_reference = "https://www.aemo.com.au/-/media/files/major-publications/isp/2026/2026-06-isp-solar-traces/isp-solar-traces-r2011.zip"
    wind_reference = "https://www.aemo.com.au/-/media/files/major-publications/isp/2026/2026-06-isp-wind-traces/isp-wind-traces-r2025.zip"
    timeslice = "https://www.aemo.com.au/-/media/files/major-publications/isp/2026/isp-model/2026-isp-timeslice-traces.zip"
    model_solar = "https://www.aemo.com.au/-/media/files/major-publications/isp/2026/isp-model/2026-isp-solar-traces.zip"
    model_wind = "https://www.aemo.com.au/-/media/files/major-publications/isp/2026/isp-model/2026-isp-wind-traces.zip"
    unrelated = "https://www.aemo.com.au/-/media/files/major-publications/isp/2026/2026-integrated-system-plan-isp.pdf"

    @test !downloader.is_isp26_trace_link(state_level_demand_poe10)
    @test !downloader.is_isp26_trace_link(state_level_demand_poe50)
    @test downloader.is_isp26_trace_link(subregional_demand)
    @test downloader.is_isp26_trace_link(solar_reference)
    @test downloader.is_isp26_trace_link(wind_reference)
    @test !downloader.is_isp26_trace_link(timeslice)
    @test !downloader.is_isp26_trace_link(model_solar)
    @test !downloader.is_isp26_trace_link(model_wind)
    @test !downloader.is_isp26_trace_link(unrelated)

    html = """
    <html><body>
      <a title="State-level demand (excluded)" href="/x/2026-06-isp-demand-traces/isp-demand-traces-nsw-step-change-poe10.zip">ignored markup</a>
      <a title="Subregion demand" href="/x/2026-06-isp-demand-traces/isp-demand-traces-cnsw-step-change.zip">ignored markup</a>
      <a href="/x/2026-06-isp-solar-traces/isp-solar-traces-r2011.zip"><span>Solar r2011</span></a>
      <a title="Model solar" href="/x/isp-model/2026-isp-solar-traces.zip">Model solar</a>
      <a href="/x/2026-integrated-system-plan-isp.pdf">ISP</a>
    </body></html>
    """
    links = downloader.extract_trace_links(
        html;
        selector = downloader.ISP26_TRACE_SELECTOR,
        filter_fn = downloader.is_isp26_trace_link,
        label_fn = downloader.anchor_label,
        base_url = downloader.ISP26_BASE_URL,
    )
    @test getfield.(links, :text) == ["Subregion demand", "<span>Solar r2011</span>"]

    fixture_solar = "https://example.test/isp-solar-traces-r2011.zip"
    link = downloader.TraceLink("ISP Solar Traces r2011", fixture_solar)
    @test downloader.filename_for(link, 1; width = 3) == "ISP_Solar_Traces_r2011.zip"

    mktempdir() do outdir
        options = downloader.default_trace_download_options(outdir = outdir)
        bad_link = downloader.TraceLink("Bad Trace", "https://example.test/bad-trace.zip")
        good_link =
            downloader.TraceLink("Good Trace", "https://example.test/good-trace.zip")
        bad_filename = downloader.filename_for(bad_link, 1; width = 3)
        good_filename = downloader.filename_for(good_link, 2; width = 3)

        filenames = downloader.download_traces(
            [bad_link, good_link];
            options = options,
            filename_width = 3,
            download_function = function (url, path; headers)
                occursin("bad-trace", url) && error("request failed")
                occursin("good-trace", url) && write(path, "PKgood")
                return path
            end,
        )

        @test filenames == [good_filename]
        @test !isfile(joinpath(outdir, bad_filename))
        @test read(joinpath(outdir, good_filename), String) == "PKgood"
    end
end
