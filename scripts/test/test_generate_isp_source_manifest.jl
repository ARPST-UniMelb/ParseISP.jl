using Test

include(joinpath(@__DIR__, "..", "generate_isp_source_manifest.jl"))

@testset "generate_isp_source_manifest helpers" begin
    zip_cmd = Sys.which("zip")
    unzip_cmd = Sys.which("unzip")
    if zip_cmd === nothing || unzip_cmd === nothing
        @test_skip "zip/unzip not available in test environment"
    else
        mktempdir() do root
            archive_dir = joinpath(root, "zip")
            extract_dir = joinpath(root, "Extracted")
            mkpath(archive_dir)
            mkpath(joinpath(extract_dir, "nested"))
            payload_root = joinpath(root, "payload")
            mkpath(joinpath(payload_root, "nested"))
            write(joinpath(payload_root, "nested", "payload.csv"), "payload")
            archive_path = joinpath(archive_dir, "fixture.zip")
            cd(payload_root) do
                run(`$(zip_cmd) -q $(archive_path) nested/payload.csv`)
            end
            write(joinpath(extract_dir, "nested", "payload.csv"), "payload")

            verification = verify_archive_source(archive_path, extract_dir)
            @test verification.ok
            @test verification.files == ["nested/payload.csv"]

            sources = [(
                kind = :archive,
                key = "fixture",
                url = "https://example.test/fixture.zip",
                path = archive_path,
                extract_path = extract_dir,
            )]
            entries = build_manifest_entries(sources, root)
            expected_entries =
                ParseISP.ISPSourceManifestEntry[ParseISP.ArchiveSourceManifestEntry(
                    "fixture",
                    "https://example.test/fixture.zip",
                    "zip/fixture.zip",
                    "Extracted",
                    ["nested/payload.csv"],
                ),]
            @test manifest_entries_equal(entries, expected_entries)

            out_path = joinpath(root, "ParseISP-2026-source-manifest.jl")
            write_manifest_file(out_path, entries; edition = 2026)
            @test isfile(out_path)
            @test manifest_entries_equal(
                load_manifest_for_roundtrip(out_path, 2026),
                entries,
            )
            generated = read(out_path, String)
            @test occursin("THIS FILE IS MACHINE-GENERATED", generated)
            @test occursin("const ISP26_SOURCE_MANIFEST", generated)
        end

        mktempdir() do root
            # An archive whose contents have never been extracted still generates a manifest
            # entry from the ZIP's own listing alone — extraction is a runtime question
            # (manifest_entry_present), not a generation-time precondition.
            archive_dir = joinpath(root, "zip")
            extract_dir = joinpath(root, "Extracted")
            payload_root = joinpath(root, "payload")
            mkpath(archive_dir)
            mkpath(extract_dir)
            mkpath(payload_root)
            write(joinpath(payload_root, "payload.csv"), "payload")
            archive_path = joinpath(archive_dir, "fixture.zip")
            cd(payload_root) do
                run(`$(zip_cmd) -q $(archive_path) payload.csv`)
            end

            verification = verify_archive_source(archive_path, extract_dir)
            @test verification.ok
            @test verification.files == ["payload.csv"]
            @test !isfile(joinpath(extract_dir, "payload.csv"))

            sources = [(
                kind = :archive,
                key = "fixture",
                url = "https://example.test/fixture.zip",
                path = archive_path,
                extract_path = extract_dir,
            )]
            out_path = joinpath(root, "not-yet-extracted-manifest.jl")
            entries =
                generate_manifest_from_sources(sources, root, out_path; edition = 2026)
            @test isfile(out_path)
            @test only(entries).files == ["payload.csv"]
            @test !ParseISP.manifest_entry_present(only(entries), root)
        end

        mktempdir() do root
            # A genuinely missing archive still refuses to write.
            sources = [(
                kind = :archive,
                key = "fixture",
                url = "https://example.test/fixture.zip",
                path = joinpath(root, "zip", "fixture.zip"),
                extract_path = joinpath(root, "Extracted"),
            )]
            out_path = joinpath(root, "existing-manifest.jl")
            write(out_path, "prior manifest\n")
            @test_throws ErrorException generate_manifest_from_sources(
                sources,
                root,
                out_path;
                edition = 2026,
            )
            @test read(out_path, String) == "prior manifest\n"
        end
    end

    mktempdir() do root
        write(joinpath(root, "z.txt"), "z")
        write(joinpath(root, "a.txt"), "a")
        sources = [
            (
                kind = :file,
                key = "z",
                url = "https://example.test/z",
                path = joinpath(root, "z.txt"),
            ),
            (
                kind = :file,
                key = "a",
                url = "https://example.test/a",
                path = joinpath(root, "a.txt"),
            ),
        ]
        out_path = joinpath(root, "ParseISP-2024-source-manifest.jl")
        entries = generate_manifest_from_sources(sources, root, out_path; edition = 2024)
        @test [entry.key for entry in entries] == ["a", "z"]
        generated = read(out_path, String)
        @test first(findfirst("\"a\"", generated)) < first(findfirst("\"z\"", generated))
    end

    trace_links_2024_fixture =
        ParseISP.ISPTraceDownloader.TraceLink[ParseISP.ISPTraceDownloader.TraceLink(
            "Demand trace",
            "https://www.aemo.com.au/example/demand.zip?token=one#fragment",
        ),]
    records_2024 =
        source_records_2024(joinpath(tempdir(), "isp2024"), trace_links_2024_fixture)
    trace_record_2024 =
        only(filter(record -> record.key == "trace-demand-trace", records_2024))
    @test trace_record_2024.url == "https://www.aemo.com.au/example/demand.zip"
    @test endswith(trace_record_2024.path, joinpath("zip", "Traces", "Demand_trace.zip"))

    trace_links_2026_fixture =
        ParseISP.ISPTraceDownloader.TraceLink[ParseISP.ISPTraceDownloader.TraceLink(
            "Wind trace",
            "https://www.aemo.com.au/example/wind.zip?token=two",
        ),]
    records_2026 =
        source_records_2026(joinpath(tempdir(), "isp2026"), trace_links_2026_fixture)
    trace_record_2026 =
        only(filter(record -> record.key == "trace-wind-trace", records_2026))
    @test trace_record_2026.url == "https://www.aemo.com.au/example/wind.zip"
    @test endswith(trace_record_2026.path, joinpath("zip", "Traces", "Wind_trace.zip"))

    # A link already known to the prior manifest keeps its recorded filename even when it sits
    # at a different position in `trace_links` (an upstream reorder), instead of
    # `source_records_*` deriving a different one and orphaning the previously-downloaded
    # archive.
    moved_demand_link = ParseISP.ISPTraceDownloader.TraceLink(
        "Demand trace",
        "https://www.aemo.com.au/example/demand.zip?token=three",
    )
    moved_demand_canonical = ParseISP.canonical_trace_url(moved_demand_link.href)
    prior_2024 = Dict(
        moved_demand_canonical => ParseISP.ArchiveSourceManifestEntry(
            "trace-demand-trace",
            moved_demand_canonical,
            "zip/Traces/03_Demand_trace.zip",
            "Traces",
            ["demand.csv"],
        ),
    )
    records_2024_moved = source_records_2024(
        joinpath(tempdir(), "isp2024"),
        [
            ParseISP.ISPTraceDownloader.TraceLink(
                "Filler A",
                "https://www.aemo.com.au/x/a.zip",
            ),
            ParseISP.ISPTraceDownloader.TraceLink(
                "Filler B",
                "https://www.aemo.com.au/x/b.zip",
            ),
            moved_demand_link,
        ];
        prior_manifest_by_url = prior_2024,
    )
    moved_record_2024 =
        only(filter(record -> record.key == "trace-demand-trace", records_2024_moved))
    @test endswith(moved_record_2024.path, joinpath("zip", "Traces", "03_Demand_trace.zip"))

    moved_wind_link = ParseISP.ISPTraceDownloader.TraceLink(
        "Wind trace",
        "https://www.aemo.com.au/example/wind.zip?token=four",
    )
    moved_wind_canonical = ParseISP.canonical_trace_url(moved_wind_link.href)
    prior_2026 = Dict(
        moved_wind_canonical => ParseISP.ArchiveSourceManifestEntry(
            "trace-wind-trace",
            moved_wind_canonical,
            "zip/Traces/004_Wind_trace.zip",
            "Traces",
            ["wind.csv"],
        ),
    )
    records_2026_moved = source_records_2026(
        joinpath(tempdir(), "isp2026"),
        [
            ParseISP.ISPTraceDownloader.TraceLink(
                "Filler A",
                "https://www.aemo.com.au/x/a.zip",
            ),
            ParseISP.ISPTraceDownloader.TraceLink(
                "Filler B",
                "https://www.aemo.com.au/x/b.zip",
            ),
            moved_wind_link,
        ];
        prior_manifest_by_url = prior_2026,
    )
    moved_record_2026 =
        only(filter(record -> record.key == "trace-wind-trace", records_2026_moved))
    @test endswith(moved_record_2026.path, joinpath("zip", "Traces", "004_Wind_trace.zip"))

    collision_entries = ParseISP.ISPSourceManifestEntry[
        ParseISP.ArchiveSourceManifestEntry(
            "one",
            "https://example.test/one.zip",
            "zip/one.zip",
            "Traces",
            ["same.csv"],
        ),
        ParseISP.ArchiveSourceManifestEntry(
            "two",
            "https://example.test/two.zip",
            "zip/two.zip",
            "Traces",
            ["same.csv"],
        ),
    ]
    @test_throws ErrorException validate_no_cross_archive_collisions(collision_entries)

    archive_path_collision_entries = ParseISP.ISPSourceManifestEntry[
        ParseISP.ArchiveSourceManifestEntry(
            "one",
            "https://example.test/one.zip",
            "zip/shared.zip",
            "Traces",
            ["one.csv"],
        ),
        ParseISP.ArchiveSourceManifestEntry(
            "two",
            "https://example.test/two.zip",
            "zip/shared.zip",
            "Traces",
            ["two.csv"],
        ),
    ]
    @test_throws ErrorException validate_no_cross_archive_collisions(
        archive_path_collision_entries,
    )

    duplicate_key = ParseISP.ISPSourceManifestEntry[
        ParseISP.FileSourceManifestEntry("same", "https://example.test/one", "one"),
        ParseISP.FileSourceManifestEntry("same", "https://example.test/two", "two"),
    ]
    duplicate_url = ParseISP.ISPSourceManifestEntry[
        ParseISP.FileSourceManifestEntry("one", "https://example.test/same", "one"),
        ParseISP.FileSourceManifestEntry("two", "https://example.test/same", "two"),
    ]
    @test_throws ErrorException validate_unique_identities(duplicate_key)
    @test_throws ErrorException validate_unique_identities(duplicate_url)
end
