# Regenerate committed Markdown for every active registry-managed Literate page.
#
# Run this script before the Documenter build whenever package code, local data,
# a documentation helper, or a Literate source changes.

using Literate

# Warm every doc-facing dependency once, outside Literate execution. On a cold Julia cache, the first `using` prints precompilation progress to stdout; Literate would capture that output if it occurred inside an executed page.
# Precompilation status is process-wide, so this warm-up prevents later sandbox modules from publishing that log. Keep the list in sync with packages `using`d or `import`ed across docs/literate/**/*.jl.
# Use a throwaway module rather than this file's top-level scope. Nested `using` still performs process-wide precompilation without binding names into `Main`. Binding these names into `Main` would instead make Julia's type printer emit names such as bare `DateTime` instead of `Dates.DateTime` inside Literate sandboxes, an unrelated rendered-output change this warm-up must not cause.
ENV["GKSwstype"] = "100"
module DocsDependencyWarmup
using CSV
using DataFrames
using Dates
using Markdown
using ParseISP
using Plots
using PrettyTables
using Printf
using Statistics
using StatsPlots
using TOML
using XLSX
Plots.default(fmt = :png)
end

include(joinpath(@__DIR__, "utils", "ParseISPDocUtils.jl"))
import .ParseISPDocUtils
include(joinpath(@__DIR__, "utils", "page_registry.jl"))

# Literate checks `text/html` before `text/markdown`; suppressing DataFrames' and
# Markdown.MD's HTML methods lets bare DataFrame and `Markdown.parse` cell outputs render
# as native Markdown without binding `DataFrames` or `Markdown` into `Main`.
Base.showable(::MIME"text/html", ::ParseISPDocUtils.DataFrames.AbstractDataFrame) = false
Base.showable(::MIME"text/html", ::ParseISPDocUtils.Markdown.MD) = false
Base.show(
    io::IO,
    ::MIME"text/markdown",
    table::ParseISPDocUtils.DataFrames.AbstractDataFrame,
) = print(io, ParseISPDocUtils.markdown_table(table).text)

const DOCS_DIR = @__DIR__
const SRC_DIR = joinpath(DOCS_DIR, "src")
const REPO_ROOT = normpath(joinpath(DOCS_DIR, ".."))
const REGISTRY_PATH = joinpath(DOCS_DIR, "config", "page-registry.toml")
function profile_lookup()
    profiles = ParseISPDocUtils.edition_profiles(REPO_ROOT)
    return Dict(profile.edition => profile for profile in profiles)
end

function profile_for(profiles, edition)
    haskey(profiles, edition) ||
        error("no documentation profile exists for edition $edition")
    return profiles[edition]
end

function requirement_root(requirement, profiles)
    requirement.root == "repo" && return REPO_ROOT
    profile = profile_for(profiles, requirement.edition)
    root = if requirement.root == "report"
        profile.report_root
    elseif requirement.root == "download"
        profile.download_root
    else
        profile.output_root
    end
    root === nothing && error(
        "edition $(requirement.edition) does not define a $(requirement.root) root for requirement $(requirement.path)",
    )
    return root
end

function print_render_plan(pages, profiles)
    println("Selected Literate pages:")
    for page in pages
        editions = isempty(page.editions) ? "none" : join(page.editions, ", ")
        println("  - $(page.id) [track=$(page.track), editions=$editions]")
    end

    selected_editions = sort!(unique(vcat([page.editions for page in pages]...)))
    println("Resolved edition profiles:")
    if isempty(selected_editions)
        println("  - none")
    else
        for edition in selected_editions
            profile = profile_for(profiles, edition)
            output_root = something(profile.output_root, "not configured")
            schedule_tag = something(profile.schedule_tag, "not configured")
            println(
                "  - $(profile.label): report=$(profile.report_root); download=$(profile.download_root)",
            )
            println("    output=$output_root; schedule=$schedule_tag")
        end
    end

    println("Structured data requirements:")
    requirements_found = false
    for page in pages
        for requirement in page.data_requirements
            requirements_found = true
            root = requirement_root(requirement, profiles)
            resolved = normpath(joinpath(root, requirement.path))
            edition = something(requirement.edition, "none")
            println(
                "  - $(page.id): root=$(requirement.root), edition=$edition, " *
                "type=$(requirement.type), path=$resolved",
            )
        end
    end
    requirements_found || println("  - none")
end

const _BASE64_VALUES = let table = fill(Int8(-1), 256)
    for (idx, char) in
        enumerate("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/")
        table[UInt8(char)+1] = Int8(idx - 1)
    end
    table
end

function decode_base64(encoded::AbstractString)
    bytes = UInt8[]
    sizehint!(bytes, (ncodeunits(encoded) * 3) ÷ 4)
    acc = UInt32(0)
    bits = 0
    for byte in codeunits(encoded)
        byte == UInt8('=') && break
        value = _BASE64_VALUES[byte+1]
        value < 0 && continue
        acc = (acc << 6) | UInt32(value)
        bits += 6
        if bits >= 8
            bits -= 8
            push!(bytes, UInt8((acc >> bits) & 0xff))
        end
    end
    return bytes
end

const _INLINE_PNG_RE =
    r"```@raw html\r?\n<img src=\"data:image/png;base64,([A-Za-z0-9+/=\s]+)\"\s*/?>\r?\n```"

function extract_inline_pngs(markdown, output_dir, page_stem)
    prefix = "$(page_stem)-fig-"
    for entry in readdir(output_dir)
        startswith(entry, prefix) &&
            endswith(entry, ".png") &&
            rm(joinpath(output_dir, entry); force = true)
    end
    index = 0
    return replace(
        markdown,
        _INLINE_PNG_RE => function (block)
            matched = match(_INLINE_PNG_RE, block)
            index += 1
            filename = "$(prefix)$(index).png"
            write(joinpath(output_dir, filename), decode_base64(matched.captures[1]))
            return "![]($(filename))"
        end,
    )
end

function collapse_julia_source(markdown)
    lines = split(markdown, '\n'; keepempty = true)
    output = String[]
    closing_fence = nothing

    for line in lines
        trimmed_right = rstrip(line)
        if closing_fence === nothing
            # Only collapse top-level executed Julia blocks; indented fences belong to prose containers such as `!!!` admonitions.
            match_result = match(r"^(`{3,})julia$", trimmed_right)
            if match_result !== nothing
                closing_fence = match_result.captures[1]
                append!(
                    output,
                    [
                        "```@raw html",
                        "<details class=\"source-code\"><summary>Show source code</summary>",
                        "```",
                        "",
                        line,
                    ],
                )
                continue
            end
        elseif trimmed_right == closing_fence
            push!(output, line)
            append!(output, ["", "```@raw html", "</details>", "```"])
            closing_fence = nothing
            continue
        end

        push!(output, line)
    end

    closing_fence === nothing ||
        error("unterminated Julia source block in generated Markdown")
    return join(output, '\n')
end

function set_edit_url(markdown, source_path, final_output_path)
    edit_url = replace(relpath(source_path, dirname(final_output_path)), '\\' => '/')
    lines = split(markdown, '\n'; keepempty = true)
    edit_url_index = findfirst(line -> startswith(strip(line), "EditURL = "), lines)
    edit_url_index === nothing &&
        error("generated Markdown does not contain a Documenter EditURL")
    lines[edit_url_index] = "EditURL = \"$edit_url\""
    return join(lines, '\n')
end

function validate_selected_requirements(pages, profiles)
    for page in pages
        validate_data_requirements(
            page;
            repo_root = REPO_ROOT,
            profile_for = edition -> profile_for(profiles, edition),
        )
    end
end

function with_page_environment(callback)
    previous = get(ENV, "ParseISP_DOCS_REPO_ROOT", nothing)
    ENV["ParseISP_DOCS_REPO_ROOT"] = REPO_ROOT

    try
        return callback()
    finally
        if previous === nothing
            haskey(ENV, "ParseISP_DOCS_REPO_ROOT") &&
                delete!(ENV, "ParseISP_DOCS_REPO_ROOT")
        else
            ENV["ParseISP_DOCS_REPO_ROOT"] = previous
        end
    end
end

function render_page(page; src_dir = SRC_DIR)
    source_path = joinpath(DOCS_DIR, page.source)
    output_path = joinpath(src_dir, page.output)
    output_dir = dirname(output_path)
    mkpath(output_dir)

    source_stem = splitext(basename(source_path))[1]
    generated_path = joinpath(output_dir, "$source_stem.md")
    final_output_path = joinpath(SRC_DIR, page.output)

    try
        with_page_environment() do
            Literate.markdown(
                source_path,
                output_dir;
                flavor = Literate.DocumenterFlavor(),
                execute = true,
                credit = false,
                edit_commit = "main",
            )
        end
    catch
        println(stderr, "\nERROR: Literate page failed: $(page.id)")
        println(stderr, "Source: $(relpath(source_path, REPO_ROOT))")
        println(stderr, "Registered output: $(relpath(final_output_path, REPO_ROOT))")
        rethrow()
    end

    isfile(generated_path) || error(
        "Literate did not create the expected intermediate output for page \"$(page.id)\": $generated_path",
    )
    generated_markdown = read(generated_path, String)
    generated_markdown = set_edit_url(generated_markdown, source_path, final_output_path)
    output_stem = splitext(basename(output_path))[1]
    generated_markdown = extract_inline_pngs(generated_markdown, output_dir, output_stem)
    if page.kind != "tutorial"
        generated_markdown = collapse_julia_source(generated_markdown)
    end
    generated_markdown = rstrip(generated_markdown) * "\n"
    write(generated_path, generated_markdown)

    if normpath(generated_path) != normpath(output_path)
        mv(generated_path, output_path; force = true)
    end

    println("Rendered $(page.id): $(relpath(output_path, REPO_ROOT))")
end

function validate_staged_outputs(pages, staged_src_dir)
    expected_outputs = Set(page.output for page in pages)
    for page in pages
        output_path = joinpath(staged_src_dir, page.output)
        isfile(output_path) || error(
            "Literate did not create the registered output for page \"$(page.id)\": $output_path",
        )
    end

    discovered_outputs = Set{String}()
    generated_root = joinpath(staged_src_dir, "generated")
    if isdir(generated_root)
        for (directory, _, files) in walkdir(generated_root)
            for filename in files
                endswith(filename, ".md") || continue
                path = joinpath(directory, filename)
                push!(
                    discovered_outputs,
                    replace(relpath(path, staged_src_dir), '\\' => '/'),
                )
            end
        end
    end

    orphan_outputs = sort(collect(setdiff(discovered_outputs, expected_outputs)))
    isempty(orphan_outputs) || error(
        "complete render created unregistered Markdown: $(join(orphan_outputs, ", "))",
    )
end

function install_generated_tree(staged_src_dir)
    staged_generated = joinpath(staged_src_dir, "generated")
    isdir(staged_generated) ||
        error("complete render did not create a generated documentation tree")

    generated_root = joinpath(SRC_DIR, "generated")
    backup_root = joinpath(SRC_DIR, ".generated-backup-$(getpid())")
    ispath(backup_root) && rm(backup_root; recursive = true, force = true)
    had_existing_tree = ispath(generated_root)

    if had_existing_tree
        mv(generated_root, backup_root; force = true)
    end

    try
        mv(staged_generated, generated_root; force = true)
    catch
        ispath(generated_root) && rm(generated_root; recursive = true, force = true)
        had_existing_tree &&
            ispath(backup_root) &&
            mv(backup_root, generated_root; force = true)
        rethrow()
    end

    return had_existing_tree ? backup_root : nothing
end

function rollback_generated_tree(backup_root)
    generated_root = joinpath(SRC_DIR, "generated")
    ispath(generated_root) && rm(generated_root; recursive = true, force = true)
    backup_root === nothing || mv(backup_root, generated_root; force = true)
end

function discard_generated_backup(backup_root)
    backup_root === nothing && return
    ispath(backup_root) && rm(backup_root; recursive = true, force = true)
end

function render_all_published(pages)
    generated_root = joinpath(SRC_DIR, "generated")
    had_existing_tree = isdir(generated_root)

    try
        mktempdir(DOCS_DIR; prefix = ".literate-staging-") do staging_dir
            staged_src_dir = joinpath(staging_dir, "src")
            for page in pages
                render_page(page; src_dir = staged_src_dir)
            end
            validate_staged_outputs(pages, staged_src_dir)

            backup_root = install_generated_tree(staged_src_dir)
            try
                load_page_registry(REGISTRY_PATH; require_published_outputs = true)
            catch
                rollback_generated_tree(backup_root)
                rethrow()
            end
            discard_generated_backup(backup_root)
        end
    catch
        println(stderr, "\nERROR: Complete Literate regeneration failed.")
        if had_existing_tree
            println(stderr, "The previous docs/src/generated/ tree remains intact.")
        else
            println(
                stderr,
                "No previous docs/src/generated/ tree was available to preserve.",
            )
        end
        println(stderr, "Documenter was not run by this script.")
        rethrow()
    end
end

function main()
    registry_pages = load_page_registry(REGISTRY_PATH; check_generated_outputs = false)
    selected_pages = select_pages(registry_pages)
    profiles = profile_lookup()
    print_render_plan(selected_pages, profiles)
    validate_selected_requirements(selected_pages, profiles)

    published_ids = Set(page.id for page in registry_pages if is_published(page))
    selected_ids = Set(page.id for page in selected_pages)
    rendering_all_published = selected_ids == published_ids
    try
        if rendering_all_published
            render_all_published(selected_pages)
            println("Validated all published generated outputs against the page registry.")
        else
            for page in selected_pages
                render_page(page)
            end
        end
    catch
        println(stderr, "\nERROR: Documentation regeneration stopped.")
        if rendering_all_published
            generated_root = joinpath(SRC_DIR, "generated")
            if isdir(generated_root)
                println(
                    stderr,
                    "The installed docs/src/generated/ tree was not replaced by the failed complete render.",
                )
            else
                println(
                    stderr,
                    "No complete docs/src/generated/ tree is currently installed.",
                )
            end
        else
            println(
                stderr,
                "The selected-page render did not complete; inspect any selected output written before the failure.",
            )
        end
        println(stderr, "Documenter was not run by render_literate.jl.")
        rethrow()
    end
end

if abspath(PROGRAM_FILE) == @__FILE__
    main()
end
