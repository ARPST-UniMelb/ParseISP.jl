@testset "2024 ISP report downloader" begin
    core = ParseISP.ISPReportDownloader
    targets = [
        core.ISPReportTarget(
            Symbol(name),
            titlecase(name),
            "$name.pdf",
            "https://example.test/$name.pdf",
        ) for name in ("existing", "failure", "refresh", "later")
    ]

    mktempdir() do outdir
        target = targets[1]
        destination = joinpath(outdir, target.filename)
        write(destination, "%PDF-1.7\nexisting")
        calls = Ref(0)

        result = core.download_report_targets(
            [target];
            outdir = outdir,
            download_function = function (url, path; headers)
                calls[] += 1
                error("an existing file should be skipped")
            end,
        )

        @test result.paths == [destination]
        @test isempty(result.failures)
        @test calls[] == 0
    end

    mktempdir() do outdir
        target = targets[2]
        result = core.download_report_targets(
            [target];
            outdir = outdir,
            download_function = (url, path; headers) -> error("request failed"),
        )

        @test isempty(result.paths)
        @test length(result.failures) == 1
        @test result.failures[1].target === target
        @test isempty(readdir(outdir))
    end

    mktempdir() do outdir
        target = targets[3]
        destination = joinpath(outdir, target.filename)
        write(destination, "%PDF-1.7\nexisting")
        calls = Ref(0)

        result = core.download_report_targets(
            [target];
            outdir = outdir,
            overwrite = true,
            download_function = function (url, path; headers)
                calls[] += 1
                write(path, "%PDF-1.7\nrefreshed")
                return path
            end,
        )

        @test result.paths == [destination]
        @test isempty(result.failures)
        @test calls[] == 1
        @test read(destination, String) == "%PDF-1.7\nrefreshed"
    end

    mktempdir() do outdir
        failed_target, successful_target = targets[1], targets[4]
        successful_destination = joinpath(outdir, successful_target.filename)

        result = core.download_report_targets(
            [failed_target, successful_target];
            outdir = outdir,
            download_function = function (url, path; headers)
                url == failed_target.url && error("temporary upstream failure")
                write(path, "%PDF-1.7\nlater target")
                return path
            end,
        )

        @test result.paths == [successful_destination]
        @test length(result.failures) == 1
        @test result.failures[1].target === failed_target
        @test read(successful_destination, String) == "%PDF-1.7\nlater target"
    end
end
