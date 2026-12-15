module ParseISPScrapperUtils

using HTTP
using Downloads

export DEFAULT_FILE_HEADERS,
    FileDownloadOptions,
    download_file,
    interactive_overwrite_prompt,
    prompt_skip_existing,
    ask_yes_no,
    extract_zip,
    extract_zip_members,
    extract_all_zips,
    list_zip_entries,
    entries_present

const DEFAULT_FILE_HEADERS = Pair{String,String}[
    "User-Agent"=>"Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7)",
    "Accept"=>"*/*",
    "Referer"=>"https://aemo.com.au/",
    "Accept-Language"=>"en-AU,en;q=0.9",
    "Connection"=>"keep-alive",
]

struct FileDownloadOptions
    outdir::String
    confirm_overwrite::Bool
    skip_existing::Bool
    throttle_seconds::Union{Nothing,Real}
    file_headers::Vector{Pair{String,String}}
end

function FileDownloadOptions(;
    outdir::AbstractString,
    confirm_overwrite::Bool = true,
    skip_existing::Bool = false,
    throttle_seconds::Union{Nothing,Real} = nothing,
    file_headers::Vector{Pair{String,String}} = DEFAULT_FILE_HEADERS,
)
    return FileDownloadOptions(
        String(outdir),
        confirm_overwrite,
        skip_existing,
        throttle_seconds,
        file_headers,
    )
end

function download_file(
    url::AbstractString,
    dest::AbstractString;
    headers::Vector{Pair{String,String}} = DEFAULT_FILE_HEADERS,
)
    resp = HTTP.get(url; headers = headers)
    if resp.status == 200
        open(dest, "w") do io
            write(io, resp.body)
        end
        return dest
    end
    @warn "HTTP.get failed with status $(resp.status); trying Downloads.download" url
    Downloads.download(url, dest)
    return dest
end

function interactive_overwrite_prompt(path::AbstractString)
    println("⚠️  File already exists: $(path)")
    return ask_yes_no("Replace it?"; default = false)
end

function prompt_skip_existing()
    println("⚠️  Multiple files have been kept so far.")
    return ask_yes_no(
        "Skip replacing any existing files for the rest of this run?";
        default = false,
    )
end

function ask_yes_no(prompt::AbstractString; default::Bool = false)
    suffix = default ? " [Y/n]: " : " [y/N]: "
    while true
        print(prompt, suffix)
        flush(stdout)
        resp = try
            readline()
        catch err
            err isa EOFError && return default
            rethrow(err)
        end
        resp = lowercase(strip(resp))
        isempty(resp) && return default
        resp in ("y", "yes") && return true
        resp in ("n", "no") && return false
        println("    Please answer 'y' or 'n'.")
    end
end

"""Extract `zip_path` into `dest_dir` and return its normalised path; `overwrite` controls replacement and `quiet` suppresses supported extractor output."""
function extract_zip(
    zip_path::AbstractString,
    dest_dir::AbstractString;
    overwrite::Bool = true,
    quiet::Bool = true,
)
    abs_zip = normpath(zip_path)
    abs_dest = normpath(dest_dir)
    isfile(abs_zip) || error("Zip file not found: $(abs_zip)")
    mkpath(abs_dest)

    if Sys.iswindows()
        force_flag = overwrite ? " -Force" : ""
        quiet_flag = quiet ? " -Verbose:\$false" : ""
        progress_prefix = quiet ? "\$ProgressPreference = 'SilentlyContinue'; " : ""
        # Quote paths so PowerShell doesn't misread dashes/spaces as flags.
        ps_quote(path) = "'$(replace(path, "'" => "''"))'"
        expand_command = string(
            "Expand-Archive -LiteralPath ",
            ps_quote(abs_zip),
            " -DestinationPath ",
            ps_quote(abs_dest),
            force_flag,
            quiet_flag,
        )
        if overwrite
            ps_command = string(progress_prefix, expand_command)
        else
            ps_command = string(
                progress_prefix,
                "\$expandErrors = @(); ",
                expand_command,
                " -ErrorAction SilentlyContinue -ErrorVariable expandErrors; ",
                "\$filtered = \$expandErrors | Where-Object { \$_.FullyQualifiedErrorId -ne 'ExpandArchiveFileExists,ExpandArchiveHelper' }; ",
                "if (\$filtered) { \$filtered | ForEach-Object { Write-Error -ErrorRecord \$_ }; exit 1 }",
            )
        end
        cmd = Cmd(["powershell", "-NoLogo", "-NoProfile", "-Command", ps_command])
        run(cmd)
    else
        args = ["unzip"]
        quiet && push!(args, "-q")
        push!(args, overwrite ? "-o" : "-n")
        append!(args, [abs_zip, "-d", abs_dest])
        run(Cmd(args))
    end

    return abs_dest
end

"""Extract exact `members` from `list_zip_entries` into `dest_dir`, preserving member paths; `overwrite` controls replacement."""
function extract_zip_members(
    zip_path::AbstractString,
    dest_dir::AbstractString,
    members::AbstractVector{<:AbstractString};
    overwrite::Bool = true,
    quiet::Bool = true,
)
    isfile(zip_path) || error("Zip file not found: $(zip_path)")
    isempty(members) && error("no members given to extract from $(zip_path)")
    abs_dest = normpath(dest_dir)
    mkpath(abs_dest)

    if Sys.iswindows()
        abs_zip = normpath(zip_path)
        ps_quote(path) = "'$(replace(path, "'" => "''"))'"
        overwrite_ps = overwrite ? "\$true" : "\$false"
        members_literal = join(ps_quote.(members), ", ")
        ps_command = string(
            "Add-Type -AssemblyName System.IO.Compression.FileSystem; ",
            "\$members = @(",
            members_literal,
            "); ",
            "\$zip = [System.IO.Compression.ZipFile]::OpenRead(",
            ps_quote(abs_zip),
            "); ",
            "try { foreach (\$name in \$members) { ",
            "\$entry = \$zip.GetEntry(\$name); ",
            "if (-not \$entry) { throw \"Member not found in archive: \$name\" }; ",
            "\$destPath = Join-Path ",
            ps_quote(abs_dest),
            " (\$name -replace '/', '\\'); ",
            "\$destDir = Split-Path -Parent \$destPath; ",
            "if (\$destDir -and -not (Test-Path -LiteralPath \$destDir)) { New-Item -ItemType Directory -Path \$destDir -Force | Out-Null }; ",
            "if ((-not (Test-Path -LiteralPath \$destPath)) -or ",
            overwrite_ps,
            ") { [System.IO.Compression.ZipFileExtensions]::ExtractToFile(\$entry, \$destPath, ",
            overwrite_ps,
            ") } ",
            "} } finally { \$zip.Dispose() }",
        )
        cmd = Cmd(["powershell", "-NoLogo", "-NoProfile", "-Command", ps_command])
        run(cmd)
    else
        args = ["unzip"]
        quiet && push!(args, "-q")
        push!(args, overwrite ? "-o" : "-n", zip_path)
        append!(args, members)
        append!(args, ["-d", abs_dest])
        run(Cmd(args))
    end

    return abs_dest
end

"""Extract top-level ZIPs from `src_dir` into `dest_root`, optionally skipping complete archives.
`exclude` skips separately handled archives (such as traces); pass extra keywords to `extract_zip`."""
function extract_all_zips(
    src_dir::AbstractString,
    dest_root::AbstractString;
    skip_existing::Bool = true,
    deletion_allowed::Function = _ -> false,
    exclude::Function = _ -> false,
    kwargs...,
)
    abs_src = normpath(src_dir)
    abs_dest_root = normpath(dest_root)
    isdir(abs_src) || error("Source directory not found: $(abs_src)")
    mkpath(abs_dest_root)

    zip_files = filter(
        f ->
            !startswith(basename(f), "._") && endswith(lowercase(f), ".zip") && !exclude(f),
        sort(readdir(abs_src; join = true)),
    )
    isempty(zip_files) && return String[]

    extracted_paths = String[]
    for zip_path in zip_files
        if skip_existing && zip_contents_present(zip_path, abs_dest_root)
            # @info "Skipping extraction; contents already present" zip = zip_path dest = abs_dest_root
            push!(extracted_paths, abs_dest_root)
        else
            extract_zip(zip_path, abs_dest_root; kwargs...)
            push!(extracted_paths, abs_dest_root)
        end

        if deletion_allowed(zip_path) && zip_contents_present(zip_path, abs_dest_root)
            rm(zip_path)
        end
    end

    return extracted_paths
end

function list_zip_entries(zip_path::AbstractString)
    if Sys.iswindows()
        abs_zip = normpath(zip_path)
        ps_quote(path) = "'$(replace(path, "'" => "''"))'"
        ps_command = string(
            "Add-Type -AssemblyName System.IO.Compression.FileSystem; ",
            "\$zip = [System.IO.Compression.ZipFile]::OpenRead(",
            ps_quote(abs_zip),
            "); try { \$zip.Entries.FullName } finally { \$zip.Dispose() }",
        )
        cmd = Cmd(["powershell", "-NoLogo", "-NoProfile", "-Command", ps_command])
        output = read(cmd, String)
    else
        output = read(`unzip -Z1 $(zip_path)`, String)
    end
    return filter(!isempty, split(chomp(output), r"\r?\n"))
end

function entries_present(
    entries::AbstractVector{<:AbstractString},
    dest_root::AbstractString,
)
    isempty(entries) && return false
    return all(entry -> begin
        dest = joinpath(dest_root, entry)
        isfile(dest) || isdir(dest)
    end, entries)
end

function zip_contents_present(zip_path::AbstractString, dest_root::AbstractString)
    entries = try
        list_zip_entries(zip_path)
    catch
        return false
    end
    return entries_present(entries, dest_root)
end

end
