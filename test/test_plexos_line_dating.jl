using DataFrames, Dates, Test

@testset "PLEXOS Line flow steps and dates" begin
    mktempdir() do root
        model = ParseISP._isp_model_path(root, ISP26(), 2)
        mkpath(dirname(model))
        cp(joinpath(@__DIR__, "plexos-line-dating-fixture.xml.txt"), model)
        corridor = "Example Corridor"
        steps =
            ParseISP._isp_read_model_line_steps(root, ISP26(), 2, Set([corridor]))[corridor]
        @test steps == [
            (date = Date(2030, 8, 1), fwcap_delta = 50.0, rvcap_delta = 20.0),
            (date = Date(2031, 8, 1), fwcap_delta = nothing, rvcap_delta = 0.0),
            (date = Date(2032, 8, 1), fwcap_delta = -50.0, rvcap_delta = -20.0),
        ]

        events = DataFrame(
            line_key = ["build", "later"],
            scenario = [2, 2],
            cdp = fill("CDP4 (ODP)", 2),
            date = [DateTime(2030, 7, 1), DateTime(2033, 7, 1)],
        )
        model_lines = Dict(key => corridor for key in events.line_key)
        revisions = DataFrame(
            line_key = ["baseline", "baseline"],
            model_line = fill(corridor, 2),
            date = [missing, missing],
            fwcap_delta_mw = [30.0, -50.0],
            rvcap_delta_mw = [10.0, -20.0],
        )
        investments = DataFrame(
            line_key = events.line_key,
            fwcap_mw = [20.0, 1.0],
            rvcap_mw = [10.0, 1.0],
        )
        resolved = ParseISP.resolve_model_line_dates(
            events,
            revisions,
            investments,
            model_lines;
            root,
            edition = ISP26(),
            scenarios = [2],
        )
        @test resolved.buildout_events.date == [DateTime(2030, 8, 1), DateTime(2033, 7, 1)]
        @test resolved.revisions.date == [DateTime(2030, 8, 1), DateTime(2032, 8, 1)]
        @test_throws r"capacity does not match" ParseISP.resolve_model_line_dates(
            events,
            revisions[2:2, :],
            investments,
            model_lines;
            root,
            edition = ISP26(),
            scenarios = [2],
        )
    end
end
