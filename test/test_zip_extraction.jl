# Zip extraction: extract_all_zips unpacks real archives and ignores
# macOS AppleDouble (._*) sidecar files.

@testset "extract_all_zips ignores AppleDouble files" begin
    zip_cmd = Sys.which("zip")
    unzip_cmd = Sys.which("unzip")

    if zip_cmd === nothing || unzip_cmd === nothing
        @test_skip "zip/unzip not available in test environment"
    else
        mktempdir() do tmpdir
            src_dir = joinpath(tmpdir, "src")
            dest_dir = joinpath(tmpdir, "dest")
            mkpath(src_dir)

            payload_path = joinpath(src_dir, "payload.txt")
            write(payload_path, "payload")

            archive_path = joinpath(src_dir, "archive.zip")
            cd(src_dir) do
                run(`$(zip_cmd) -q archive.zip payload.txt`)
            end
            write(joinpath(src_dir, "._archive.zip"), "appledouble metadata")

            extracted_paths = ParseISP.ParseISPScrapperUtils.extract_all_zips(
                src_dir,
                dest_dir;
                skip_existing = false,
            )

            @test extracted_paths == [normpath(dest_dir)]
            @test isfile(joinpath(dest_dir, "payload.txt"))
            @test !isfile(joinpath(dest_dir, "._archive.zip"))
        end
    end
end

@testset "extract_all_zips exclude keyword" begin
    zip_cmd = Sys.which("zip")
    unzip_cmd = Sys.which("unzip")

    if zip_cmd === nothing || unzip_cmd === nothing
        @test_skip "zip/unzip not available in test environment"
    else
        mktempdir() do tmpdir
            src_dir = joinpath(tmpdir, "src")
            dest_dir = joinpath(tmpdir, "dest")
            mkpath(src_dir)
            for name in ("keep", "skip")
                write(joinpath(src_dir, "$(name).txt"), name)
                cd(src_dir) do
                    run(`$(zip_cmd) -q $(name).zip $(name).txt`)
                end
                rm(joinpath(src_dir, "$(name).txt"))
            end

            extracted_paths = ParseISP.ParseISPScrapperUtils.extract_all_zips(
                src_dir,
                dest_dir;
                skip_existing = false,
                exclude = archive -> basename(archive) == "skip.zip",
            )

            @test extracted_paths == [normpath(dest_dir)]
            @test isfile(joinpath(dest_dir, "keep.txt"))
            @test !isfile(joinpath(dest_dir, "skip.txt"))
        end
    end
end

@testset "extract_zip_members partial extraction" begin
    zip_cmd = Sys.which("zip")
    unzip_cmd = Sys.which("unzip")

    if zip_cmd === nothing || unzip_cmd === nothing
        @test_skip "zip/unzip not available in test environment"
    else
        mktempdir() do root
            payload = joinpath(root, "payload")
            mkpath(joinpath(payload, "sub"))
            write(joinpath(payload, "sub", "a_2017.csv"), "keep-me")
            write(joinpath(payload, "sub", "a_2018.csv"), "skip-me")
            write(joinpath(payload, "bare_2017.csv"), "keep-bare")
            zip_path = joinpath(root, "fixture.zip")
            cd(payload) do
                run(`$(zip_cmd) -q -r $(zip_path) sub/a_2017.csv sub/a_2018.csv`)
                run(`$(zip_cmd) -q $(zip_path) bare_2017.csv`)
            end

            entries = ParseISP.ParseISPScrapperUtils.list_zip_entries(zip_path)
            matching = filter(e -> occursin("2017", e), entries)
            dest = joinpath(root, "dest")
            ParseISP.ParseISPScrapperUtils.extract_zip_members(zip_path, dest, matching)

            @test isfile(joinpath(dest, "sub", "a_2017.csv"))
            @test isfile(joinpath(dest, "bare_2017.csv"))
            @test !isfile(joinpath(dest, "sub", "a_2018.csv"))
            @test_throws ErrorException ParseISP.ParseISPScrapperUtils.extract_zip_members(
                zip_path,
                dest,
                String[],
            )
            @test_throws ErrorException ParseISP.ParseISPScrapperUtils.extract_zip_members(
                joinpath(root, "missing.zip"),
                dest,
                ["x"],
            )
        end
    end
end

@testset "extract_all_zips verified deletion gate" begin
    zip_cmd = Sys.which("zip")
    unzip_cmd = Sys.which("unzip")

    if zip_cmd === nothing || unzip_cmd === nothing
        @test_skip "zip/unzip not available in test environment"
    else
        function make_fixture_zip(tmpdir, name)
            src_dir = joinpath(tmpdir, name)
            dest_dir = joinpath(tmpdir, "dest-$(name)")
            mkpath(src_dir)
            write(joinpath(src_dir, "payload.txt"), "payload")
            cd(src_dir) do
                run(`$(zip_cmd) -q archive.zip payload.txt`)
            end
            return src_dir, dest_dir, joinpath(src_dir, "archive.zip")
        end

        mktempdir() do tmpdir
            src, dest, archive = make_fixture_zip(tmpdir, "delete")
            ParseISP.ParseISPScrapperUtils.extract_all_zips(
                src,
                dest;
                skip_existing = false,
                deletion_allowed = _ -> true,
            )
            @test isfile(joinpath(dest, "payload.txt"))
            @test !isfile(archive)
        end

        mktempdir() do tmpdir
            src, dest, archive = make_fixture_zip(tmpdir, "retain")
            ParseISP.ParseISPScrapperUtils.extract_all_zips(
                src,
                dest;
                skip_existing = false,
                deletion_allowed = _ -> false,
            )
            @test isfile(archive)
        end

        mktempdir() do tmpdir
            src, dest, archive = make_fixture_zip(tmpdir, "default")
            ParseISP.ParseISPScrapperUtils.extract_all_zips(
                src,
                dest;
                skip_existing = false,
            )
            @test isfile(archive)
        end

        mktempdir() do tmpdir
            src, dest, archive = make_fixture_zip(tmpdir, "already-extracted")
            mkpath(dest)
            write(joinpath(dest, "payload.txt"), "payload")
            ParseISP.ParseISPScrapperUtils.extract_all_zips(
                src,
                dest;
                skip_existing = true,
                deletion_allowed = _ -> true,
            )
            @test !isfile(archive)
        end
    end
end

@testset "trace removal preserves ordinary source archives" begin
    zip_cmd = Sys.which("zip")
    unzip_cmd = Sys.which("unzip")

    if zip_cmd === nothing || unzip_cmd === nothing
        @test_skip "zip/unzip not available in test environment"
    else
        mktempdir() do root
            zip_root = joinpath(root, "zip")
            trace_zip_root = joinpath(zip_root, "Traces")
            mkpath(trace_zip_root)
            write(joinpath(zip_root, "payload.txt"), "payload")
            cd(zip_root) do
                run(`$(zip_cmd) -q recognized.zip payload.txt`)
            end
            rm(joinpath(zip_root, "payload.txt"))
            archive = joinpath(zip_root, "recognized.zip")
            entry = ParseISP.ArchiveSourceManifestEntry(
                "recognized",
                "https://example.test/recognized.zip",
                "zip/recognized.zip",
                "",
                ["payload.txt"],
            )
            ParseISP.extract_downloads(
                data_root = root,
                add_trace_formats = [:parquet],
                remove_trace_formats = [:zip, :csv],
                manifest = ParseISP.ISPSourceManifestEntry[entry],
            )
            @test isfile(joinpath(root, "payload.txt"))
            @test isfile(archive)
        end

        mktempdir() do root
            zip_root = joinpath(root, "zip")
            trace_zip_root = joinpath(zip_root, "Traces")
            mkpath(trace_zip_root)
            write(joinpath(zip_root, "payload.txt"), "payload")
            cd(zip_root) do
                run(`$(zip_cmd) -q unknown.zip payload.txt`)
            end
            rm(joinpath(zip_root, "payload.txt"))
            archive = joinpath(zip_root, "unknown.zip")
            unrelated = ParseISP.ArchiveSourceManifestEntry(
                "other",
                "https://example.test/other.zip",
                "zip/other.zip",
                "",
                ["payload.txt"],
            )
            ParseISP.extract_downloads(
                data_root = root,
                add_trace_formats = [:parquet],
                remove_trace_formats = [:zip, :csv],
                manifest = ParseISP.ISPSourceManifestEntry[unrelated],
            )
            @test isfile(archive)
        end

        mktempdir() do root
            zip_root = joinpath(root, "zip")
            trace_zip_root = joinpath(zip_root, "Traces")
            mkpath(trace_zip_root)

            write(joinpath(zip_root, "model_payload.txt"), "model")
            cd(zip_root) do
                run(`$(zip_cmd) -q model.zip model_payload.txt`)
            end
            rm(joinpath(zip_root, "model_payload.txt"))

            write(joinpath(trace_zip_root, "trace_payload.txt"), "trace")
            cd(trace_zip_root) do
                run(`$(zip_cmd) -q trace.zip trace_payload.txt`)
            end
            rm(joinpath(trace_zip_root, "trace_payload.txt"))

            result = ParseISP.extract_downloads(data_root = root, extract_traces = false)
            @test isfile(joinpath(root, "model_payload.txt"))
            @test result.trace_dirs == String[]
            @test isfile(joinpath(trace_zip_root, "trace.zip"))
        end
    end
end

@testset "extract_downloads ignores AppleDouble files and skips already-extracted archives" begin
    zip_cmd = Sys.which("zip")
    unzip_cmd = Sys.which("unzip")

    if zip_cmd === nothing || unzip_cmd === nothing
        @test_skip "zip/unzip not available in test environment"
    else
        mktempdir() do root
            zip_root = joinpath(root, "zip")
            mkpath(zip_root)
            write(joinpath(zip_root, "payload.txt"), "payload")
            cd(zip_root) do
                run(`$(zip_cmd) -q archive.zip payload.txt`)
            end
            rm(joinpath(zip_root, "payload.txt"))
            write(joinpath(zip_root, "._archive.zip"), "appledouble metadata")

            # A macOS AppleDouble sidecar file must not abort extraction of the real archive.
            ParseISP.extract_downloads(data_root = root, extract_traces = false)
            @test isfile(joinpath(root, "payload.txt"))
            @test isfile(joinpath(zip_root, "._archive.zip"))
        end

        mktempdir() do root
            zip_root = joinpath(root, "zip")
            mkpath(zip_root)
            write(joinpath(zip_root, "payload.txt"), "payload")
            cd(zip_root) do
                run(`$(zip_cmd) -q archive.zip payload.txt`)
            end
            rm(joinpath(zip_root, "payload.txt"))

            ParseISP.extract_downloads(data_root = root, extract_traces = false)
            @test read(joinpath(root, "payload.txt"), String) == "payload"

            # Already-extracted contents must not be re-extracted; a manual edit survives
            # a second call even with overwrite = true, which would otherwise clobber it.
            write(joinpath(root, "payload.txt"), "manually edited")
            ParseISP.extract_downloads(
                data_root = root,
                extract_traces = false,
                overwrite = true,
            )
            @test read(joinpath(root, "payload.txt"), String) == "manually edited"
        end
    end
end
