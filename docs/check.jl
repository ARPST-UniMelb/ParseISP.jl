# Fast, data-free documentation contract checks.
using DataFrames
using ParseISP
using Test

include(joinpath(@__DIR__, "utils", "page_registry.jl"))
include(joinpath(@__DIR__, "utils", "reference_years.jl"))
include(joinpath(@__DIR__, "utils", "source_links.jl"))
module TableMarkdown
using DataFrames, Markdown, PrettyTables
include(joinpath(@__DIR__, "utils", "markdown.jl"))
end

@testset "Documentation contracts" begin
    @testset "Source-link routing" begin
        mktempdir() do root
            source_root = joinpath(root, "src")
            mkpath(source_root)
            original = """
            See [report](../report.pdf#page=2).
            `[inline code](../report.pdf#page=3)`
            ```
            [fenced code](../report.pdf#page=4)
            ```
            ![image](../report.pdf#page=5)
            [reference]: ../report.pdf#page=6

            !!! note "Admonition"
                See [admonition](../report.pdf#page=7).
            """
            page = joinpath(source_root, "page.md")
            write(page, original)

            registry = joinpath(root, "source-links.toml")
            write(
                registry,
                """
                schema_version = 2
                [[source]]
                title = "Report"
                publisher = "Publisher"
                local_path = "report.pdf"
                public_url = "https://example.com/report.pdf"
                public_origin = "official"
                """,
            )

            staging = joinpath(root, "staged")
            stage_documentation!(source_root, staging, registry, :local; repo_root = root)
            @test read(joinpath(staging, "page.md"), String) == original

            stage_documentation!(source_root, staging, registry, :public; repo_root = root)
            public = replace(
                original,
                "../report.pdf#page=2" => "https://example.com/report.pdf#page=2",
                "../report.pdf#page=6" => "https://example.com/report.pdf#page=6",
                "../report.pdf#page=7" => "https://example.com/report.pdf#page=7",
            )
            @test read(joinpath(staging, "page.md"), String) == public
            @test read(page, String) == original

            write(page, "[missing](../missing.pdf#page=1)\n")
            @test_throws SourceLinkError stage_documentation!(
                source_root,
                staging,
                registry,
                :public;
                repo_root = root,
            )
            @test read(joinpath(staging, "page.md"), String) == public
        end
    end

    @testset "Render selection and data preflight" begin
        page(id, status; requirements = DataRequirement[]) = PageSpec(;
            id,
            title = id,
            kind = "reference",
            track = "shared",
            editions = String[],
            data_layer = "source-data",
            source = "literate/$id.jl",
            output = "generated/$id.md",
            status,
            nav_order = 1,
            snapshot = false,
            data_requirements = requirements,
        )
        pages = [page("published", "published"), page("archived", "archived")]

        withenv(
            "ParseISP_LITERATE_PAGES" => nothing,
            "ParseISP_LITERATE_SET" => nothing,
            "ParseISP_DOCS_TRACK" => nothing,
        ) do
            @test only(select_pages(pages)).id == "published"
        end
        withenv(
            "ParseISP_LITERATE_PAGES" => "archived",
            "ParseISP_LITERATE_SET" => nothing,
            "ParseISP_DOCS_TRACK" => nothing,
        ) do
            @test_throws ErrorException select_pages(pages)
        end

        mktempdir() do root
            present = joinpath(root, "present.txt")
            write(present, "fixture\n")
            profile_for =
                _ -> (; report_root = nothing, download_root = root, output_root = nothing)
            valid = page(
                "valid",
                "published";
                requirements = [DataRequirement("download", "2024", "present.txt", "file")],
            )
            @test validate_data_requirements(valid; repo_root = root, profile_for) ==
                  [present]

            for requirement in (
                DataRequirement("download", "2024", "missing.txt", "file"),
                DataRequirement("download", "2024", "present.txt", "directory"),
            )
                invalid = page("invalid", "published"; requirements = [requirement])
                @test_throws ErrorException validate_data_requirements(
                    invalid;
                    repo_root = root,
                    profile_for,
                )
            end
        end
    end

    @testset "Explicit page-registry files" begin
        mktempdir() do root
            docs_dir = joinpath(root, "docs")
            pages_dir = joinpath(docs_dir, "config", "pages")
            literate_dir = joinpath(docs_dir, "literate")
            mkpath(pages_dir)
            mkpath(literate_dir)

            registry = joinpath(docs_dir, "config", "page-registry.toml")
            write(
                registry,
                """
                files = ["pages/shared.toml", "pages/isp2026/general.toml"]
                """,
            )

            first_page = joinpath(pages_dir, "shared.toml")
            second_page = joinpath(pages_dir, "isp2026", "general.toml")
            mkpath(dirname(second_page))
            write(
                first_page,
                """
                [[page]]
                id = "first"
                title = "First page"
                kind = "reference"
                track = "shared"
                editions = ["2024", "2026"]
                data_layer = "source-data"
                source = "literate/first.jl"
                output = "generated/first.md"
                status = "draft"
                nav_order = 1
                snapshot = false
                """,
            )
            write(
                second_page,
                """
                [[page]]
                id = "second"
                title = "Second page"
                kind = "reference"
                track = "isp2026"
                editions = ["2026"]
                data_layer = "source-data"
                source = "literate/second.jl"
                output = "generated/second.md"
                status = "draft"
                nav_order = 2
                snapshot = false
                """,
            )
            write(joinpath(literate_dir, "first.jl"), "# first\n")
            write(joinpath(literate_dir, "second.jl"), "# second\n")

            pages = load_page_registry(registry; check_generated_outputs = false)
            @test sort([page.id for page in pages]) == ["first", "second"]

            write(
                second_page,
                replace(read(second_page, String), "id = \"second\"" => "id = \"first\""),
            )
            duplicate_error = try
                load_page_registry(registry; check_generated_outputs = false)
                nothing
            catch exception
                exception
            end
            @test duplicate_error isa ErrorException
            @test duplicate_error isa ErrorException &&
                  occursin("duplicate page id", sprint(showerror, duplicate_error))
        end
    end

    @testset "Table underscore normalisation and Documenter staging" begin
        norm = TableMarkdown.normalise_table_markdown
        @test norm(raw"| **id\_bus** | x\_y\*.csv, | a\_b\|c | n |") ==
              raw"| **id_bus** | x_y\*.csv, | a_b\|c | n |"
        @test norm(raw"| WIND\_\* | \_ISP26\_ODP | foo\_ |") ==
              "| `WIND_*` | `_ISP26_ODP` | `foo_` |"
        protected = "| `c_d` | ``x_1 + y_2`` | [a](a(1)_b.md) | [a][r_id] | <https://a_b> |"
        @test norm(protected) == protected
        @test norm(raw"| https://a\_b.pdf. | (https://c_d) |") ==
              "| <https://a_b.pdf>. | (<https://c_d>) |"
        @test norm("| [a_b](a_b.md) | cost \$ |") == "| [a_b](a_b.md) | cost \\\$ |"
        frame = TableMarkdown.DataFrame(id_bus = ["x_y*.csv"], ok = [true])
        @test TableMarkdown.markdown_table(frame).text ==
              "| id_bus | ok |\n|:--|:--|\n| x_y\\*.csv | true |\n"
        code_frame = TableMarkdown.DataFrame(
            field = ["`Demand_load_sched`", "`_ISP26_TUMUT3`", "`\$/MWh`"],
            rule = ["`uppercase(a * \"_\" * b)`", "cost \$10", "`a|b`"],
        )
        @test TableMarkdown.markdown_table(code_frame).text ==
              "| field | rule |\n|:--|:--|\n" *
              "| `Demand_load_sched` | `uppercase(a * \"_\" * b)` |\n" *
              "| `_ISP26_TUMUT3` | cost \\\$10 |\n" *
              "| `\$/MWh` | `a\\|b` |\n"
        @test TableMarkdown.markdown_table(["id_bus"], [["x_y.csv"]]).text ==
              "| id_bus |\n| :--- |\n| x_y.csv |"
        @test startswith(
            TableMarkdown.markdown_table(frame; column_labels = ["Static `n`", "ok"]).text,
            "| Static `n` | ok |",
        )
        esc = escape_documenter_table_underscores
        @test esc(
            "| id_bus_from | CALL_B_1 | **id_bus** | foo__bar | _italic_ | __bold__ |",
        ) ==
              raw"| id\_bus\_from | CALL\_B\_1 | **id\_bus** | foo\_\_bar | _italic_ | __bold__ |"
        @test esc(
            "| [id_bus_from](a_b.md) | [a_b][r_id] | ![a_b](fig_1.png) | `a_b` | ``x_1 + y_2`` | <https://a_b> | https://c_d |",
        ) ==
              raw"| [id\_bus\_from](a_b.md) | [a\_b][r_id] | ![a_b](fig_1.png) | `a_b` | ``x_1 + y_2`` | <https://a_b> | https://c_d |"
        @test esc(raw"| id\_bus\_from |") == raw"| id\_bus\_from |"
        generated = joinpath(@__DIR__, "src", "generated")
        unconverted = String[]
        for (root, _, files) in walkdir(generated), file in files
            endswith(file, ".md") || continue
            path = joinpath(root, file)
            for (number, line) in enumerate(eachline(path))
                startswith(line, "|") &&
                    (occursin("\\_", line) || norm(line) != line) &&
                    push!(unconverted, "$(relpath(path, generated)):$number")
            end
        end
        @test isempty(unconverted)
    end

    @testset "Manifest trace family inventory" begin
        inv24 = reference_year_inventory(ParseISP.ISP24_SOURCE_MANIFEST)
        inv26 = reference_year_inventory(ParseISP.ISP26_SOURCE_MANIFEST)
        @test "Hydro" in inv24.trace_family
        @test "Hydro" in inv26.trace_family
        hydro26 = only(eachrow(inv26[inv26.trace_family .== "Hydro", :]))
        @test hydro26.archives == 1
        @test hydro26.files == 14
    end
end
