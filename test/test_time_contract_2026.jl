using ParseISP
using Test
using Dates

@testset "2026 ISP output time and schedule-key contract" begin
    @testset "financial year label parsing" begin
        @test ParseISP.financial_year_bounds("2025-26") ==
              (start = DateTime(2025, 7, 1), end_exclusive = DateTime(2026, 7, 1))

        leap_bounds = ParseISP.financial_year_bounds("2027-28")
        @test leap_bounds.end_exclusive - leap_bounds.start == Day(366)

        rollover_bounds = ParseISP.financial_year_bounds("2099-00")
        @test rollover_bounds ==
              (start = DateTime(2099, 7, 1), end_exclusive = DateTime(2100, 7, 1))
        # An end year that is not the start year plus one must fail rather than span the
        # wrong number of years.
        @test_throws ArgumentError ParseISP.financial_year_bounds("2025-28")
    end
end

@testset "2026 ISP builder time selectors reject uncovered windows" begin
    function request(;
        years = nothing,
        drange = nothing,
        assets = collect(ParseISP._ISP_BUILD_ASSETS),
    )
        return ParseISP._isp_build_request(
            2026,
            (;
                downloadpath = "unused",
                poe = [10],
                reftrace = [2017],
                years,
                drange,
                output_root = nothing,
                write_csv = false,
                write_arrow = false,
                download_from_AEMO = false,
                add_trace_formats = [:parquet],
                remove_trace_formats = Symbol[],
                overwrite = false,
                save_auxiliary_csv = false,
                scenarios = [1, 2],
                development_path = ParseISP._ISP26_ODP,
                assets,
                tstep = 30,
                write_traces = true,
            ),
        )
    end
    # A window wholly before the first scheduled 2026 ISP half-year must fail rather than
    # build an empty window.
    @test_throws ArgumentError request(years = [2025])
    @test_throws ArgumentError request(drange = [(Date(2025, 12, 30), Date(2026, 1, 2))])
end
