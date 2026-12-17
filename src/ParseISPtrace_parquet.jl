# Released archives use both `1:48` and `01:48`; accept either half-hour spelling.
function _half_hour_trace_columns(observed::Vector{String}, label::AbstractString)
    unpadded = vcat(_TRACE_PARQUET_COLUMNS[1:3], string.(1:48))
    observed in (_TRACE_PARQUET_COLUMNS, unpadded) || throw(
        ArgumentError(
            "$(label) has unexpected columns for a half-hour trace: " *
            "expected $(_TRACE_PARQUET_COLUMNS), observed $(observed).",
        ),
    )
    return Symbol.(observed[4:end])
end

_trace_archive_member(path) =
    !endswith(path, "/") &&
    basename(path) != ".DS_Store" &&
    !startswith(basename(path), "._") &&
    !("__MACOSX" in splitpath(path))

# Each edition adds a method that decodes its own demand trace filenames and returns `nothing`
# for a name it does not recognise.
"""Return the component, area, reference year, and POE that one ISP edition's demand trace
filename declares, or `nothing` when the name is not that edition's."""
function _isp_demand_trace_filename end

const _ISP_EDITIONS = (2024, 2026)

"""Return the dimensions of a prepared demand trace file from whichever ISP edition names it."""
function _demand_trace_filename(directory::AbstractString, filename::AbstractString)
    for edition in _ISP_EDITIONS
        dimensions = _isp_demand_trace_filename(Val(edition), directory, filename)
        dimensions === nothing || return dimensions
    end
    throw(ArgumentError("Unrecognised prepared demand source: $(directory)/$(filename)."))
end

function _is_demand_trace_archive(files)
    isempty(files) && return false
    for path in files
        try
            _demand_trace_filename(dirname(path), basename(path))
        catch error
            error isa ArgumentError || rethrow()
            return false
        end
    end
    return true
end

function _demand_trace_parquet_dataset(
    path::AbstractString,
    directory::AbstractString;
    load_initial::Bool = false,
    stats = nothing,
    dataset = nothing,
)
    ds =
        dataset === nothing ?
        _trace_parquet_dataset(
            path;
            eager_page_scanning = false,
            allow_string_copying = true,
            load_initial,
            stats,
        ) : dataset
    get(ds.metadata, "parseisp_trace_family", nothing) == "demand" &&
    get(ds.metadata, "parseisp_trace_schema", nothing) == "1" &&
    get(ds.metadata, "source_directory", nothing) == basename(directory) ||
        throw(ArgumentError("Unrecognised demand Parquet schema or directory in $(path)."))
    schema = Tables.schema(ds)
    expected_names = vcat(
        ["source_file", "component", "area", "reference_year", "poe"],
        _TRACE_PARQUET_COLUMNS,
    )
    expected_types = (
        String,
        String,
        Union{Missing,String},
        Int16,
        Int8,
        Int16,
        Int8,
        Int8,
        ntuple(_ -> Union{Missing,Float32}, 48)...,
    )
    collect(String.(schema.names)) == expected_names && schema.types == expected_types ||
        throw(ArgumentError("Unexpected demand Parquet columns or types in $(path)."))
    return ds
end

function _demand_trace_partitions(paths, directory, metadata)
    tables = DataFrame[]
    for path in paths
        filename = basename(path)
        dimensions = _demand_trace_filename(directory, filename)
        # CSV.jl unmaps its input on Windows only after a successful parse, so a corrupt
        # CSV would stay locked against the overwrite or delete that repairs it.
        raw = CSV.read(
            _use_mmap() ? path : read(path),
            DataFrame;
            types = (index, _) -> index > 3 ? Float32 : nothing,
            missingstring = ["", "NA"],
            strict = true,
            normalizenames = false,
        )
        _half_hour_trace_columns(names(raw), "Source $(filename)")
        rename!(raw, _TRACE_PARQUET_COLUMNS)
        isempty(raw) && throw(ArgumentError("Empty demand trace: $(filename)."))
        dates = Date.(raw.Year, raw.Month, raw.Day)
        dates == collect(first(dates):Day(1):last(dates)) ||
            throw(ArgumentError("Demand dates must be daily and contiguous: $(filename)."))
        metadata["file:"*filename] = string(first(dates))
        metadata["file_end:"*filename] = string(last(dates))
        raw.Year = Int16.(raw.Year)
        raw.Month = Int8.(raw.Month)
        raw.Day = Int8.(raw.Day)
        for column in _TRACE_PARQUET_COLUMNS[4:end]
            raw[!, column] = convert(Vector{Union{Missing,Float32}}, raw[!, column])
        end
        n = nrow(raw)
        insertcols!(
            raw,
            1,
            :source_file => fill(filename, n),
            :component => fill(dimensions.component, n),
            :area => Union{Missing,String}[dimensions.area for _ = 1:n],
            :reference_year => fill(dimensions.reference_year, n),
            :poe => fill(dimensions.poe, n),
        )
        push!(tables, raw)
    end
    combined = vcat(tables...)
    sort!(combined, [:Year, :component, :area, :source_file, :Month, :Day])
    return groupby(combined, :Year; sort = true)
end

function _consolidate_demand_trace_csvs(
    directory::AbstractString;
    files = nothing,
    preserve_existing::Bool = false,
)
    paths =
        files === nothing ?
        filter(
            p -> _trace_archive_member(p) && endswith(p, ".csv"),
            readdir(directory; join = true),
        ) : sort!(String.(files))
    isempty(paths) && throw(ArgumentError("No demand CSVs supplied for $(directory)."))
    length(unique(basename.(paths))) == length(paths) ||
        throw(ArgumentError("Duplicate demand source filename in $(directory)."))
    groups = Dict{Tuple{Int16,Int8},Vector{String}}()
    for path in sort(paths)
        basename(dirname(path)) == basename(directory) ||
            throw(ArgumentError("Demand source lies outside $(directory): $(path)."))
        parsed = _demand_trace_filename(directory, basename(path))
        push!(get!(groups, (parsed.reference_year, parsed.poe), String[]), path)
    end
    metadata = Dict{String,Any}(
        "parseisp_trace_parquet" => "1",
        "parseisp_trace_family" => "demand",
        "parseisp_trace_schema" => "1",
        "source_directory" => basename(directory),
    )
    retained = Any[]
    if preserve_existing && isfile(_trace_parquet_path(directory))
        previous = _demand_trace_parquet_dataset(
            _trace_parquet_path(directory),
            directory;
            load_initial = true,
        )
        merge!(metadata, previous.metadata)
        for rowgroup in Parquet2.rowgroups(previous)
            ref, poe, _ = _demand_trace_rowgroup_key(rowgroup)
            haskey(groups, (ref, poe)) || push!(retained, rowgroup)
        end
    end
    keys_sorted = sort!(collect(keys(groups)))
    new_partitions = Iterators.flatten(
        _demand_trace_partitions(groups[key], directory, metadata) for key in keys_sorted
    )
    partitions = Iterators.flatten((new_partitions, (DataFrame(rg) for rg in retained)))
    output = _trace_parquet_path(directory)
    mkpath(dirname(output))
    temporary, io = mktemp(dirname(output))
    close(io)
    try
        Parquet2.writefile(
            temporary,
            Tables.partitioner(partitions);
            compression_codec = :zstd,
            compute_statistics = true,
            metadata,
        )
        ds = _demand_trace_parquet_dataset(temporary, directory; load_initial = true)
        isequal(ds.metadata, metadata) ||
            error("Demand Parquet metadata verification failed for $(directory).")
        rowgroups = collect(Parquet2.rowgroups(ds))
        index = 0
        for expected in partitions
            index += 1
            index <= length(rowgroups) || error("Missing demand Parquet row group.")
            rg = rowgroups[index]
            _demand_trace_rowgroup_key(rg) == (
                Int(first(expected.reference_year)),
                Int(first(expected.poe)),
                Int(first(expected.Year)),
            ) || error("Demand Parquet row-group statistics verification failed.")
            isequal(DataFrame(rg), DataFrame(expected)) ||
                error("Demand Parquet typed round-trip failed for $(directory).")
        end
        index == length(rowgroups) || error("Unexpected demand Parquet row groups.")
        isequal(ds.metadata, metadata) ||
            error("Demand CSV horizons changed during verification.")
        Base.Filesystem.rename(temporary, output)
    finally
        isfile(temporary) && rm(temporary)
    end
    return output
end

function _demand_trace_rowgroup_key(rg)
    return Tuple(
        map(("reference_year", "poe", "Year")) do column
            statistics = Parquet2.ColumnStatistics(rg[column])
            lo, hi = minimum(statistics), maximum(statistics)
            (lo !== nothing && hi !== nothing && lo == hi) || throw(
                ArgumentError("Demand row group lacks constant $(column) statistics."),
            )
            Int(lo)
        end,
    )
end

function _demand_trace_meta_columns(schema)
    return (
        ("reference_year", schema[["reference_year"]]),
        ("poe", schema[["poe"]]),
        ("Year", schema[["Year"]]),
    )
end

function _demand_trace_meta_rowgroup_key(columns, meta_rg)
    rg_columns = meta_rg.columns
    is_column(c, name) =
        length(c.meta_data.path_in_schema) == 1 && first(c.meta_data.path_in_schema) == name
    return map(columns) do (column, node)
        index = findfirst(c -> is_column(c, column), rg_columns)
        index === nothing &&
            throw(ArgumentError("Demand row group lacks constant $(column) statistics."))
        mc = rg_columns[index]
        statistics = Parquet2.ColumnStatistics(
            node.type,
            Parquet2.juliatype(Parquet2.parqbasetype(mc.meta_data.type, node.elsize)),
            mc,
        )
        lo, hi = minimum(statistics), maximum(statistics)
        (lo !== nothing && hi !== nothing && lo == hi) ||
            throw(ArgumentError("Demand row group lacks constant $(column) statistics."))
        Int(lo)
    end
end

_demand_trace_materialize_rowgroup(ds, meta_rg) = Parquet2.RowGroup(
    ds.file_manager,
    ds.schema,
    meta_rg,
    ds.partition_tree;
    current_file = ds.file_manager.main_path,
)

# Materialise only matching row groups when `ds` was opened with `load_initial = false`.
function _scan_demand_trace_rowgroups(on_load, ds, matches; stats = nothing)
    seen = Set{Tuple{Int,Int,Int}}()
    loaded = Parquet2.rowgroups(ds)
    lazy = isempty(loaded)
    entries = lazy ? ds.meta_orig.row_groups : loaded
    columns = lazy ? _demand_trace_meta_columns(ds.schema) : nothing
    for entry in entries
        _trace_read_stat!(stats, :row_groups_examined)
        ref, probability, year =
            lazy ? _demand_trace_meta_rowgroup_key(columns, entry) :
            _demand_trace_rowgroup_key(entry)
        matches(ref, probability, year) || continue
        key = (ref, probability, year)
        key in seen && throw(ArgumentError("Duplicate demand row group $(key)."))
        push!(seen, key)
        table = DataFrame(lazy ? _demand_trace_materialize_rowgroup(ds, entry) : entry)
        if stats !== nothing
            haskey(stats, :row_group_loads) && push!(
                stats[:row_group_loads],
                (ds.metadata["source_directory"], ref, probability, year),
            )
            stats[:row_groups_loaded] = get(stats, :row_groups_loaded, 0) + 1
            stats[:source_rows_visited] = get(stats, :source_rows_visited, 0) + nrow(table)
        end
        on_load(ref, probability, table)
    end
    return nothing
end

function _read_demand_trace_parquet(
    ds;
    reference_year = nothing,
    poe = nothing,
    target_years = nothing,
    stats = nothing,
)
    requested = target_years === nothing ? nothing : Set(Int.(target_years))
    requested !== nothing &&
        isempty(requested) &&
        throw(ArgumentError("target_years must not be empty."))
    tables = DataFrame[]
    _scan_demand_trace_rowgroups(
        ds,
        (ref, probability, year) ->
            (reference_year === nothing || ref == reference_year) &&
            (poe === nothing || probability == poe) &&
            (requested === nothing || year in requested);
        stats,
    ) do _, _, table
        push!(tables, table)
    end
    isempty(tables) && throw(ArgumentError("No requested demand trace rows in Parquet."))
    return vcat(tables...)
end

function _demand_trace_source_groups(ds; stats = nothing, kwargs...)
    grouped = groupby(_read_demand_trace_parquet(ds; stats, kwargs...), :source_file)
    _trace_read_stat!(stats, :grouping_passes)
    _trace_read_stat!(stats, :source_groups_indexed, length(grouped))
    return grouped
end

function _demand_trace_directories(traces_root::AbstractString, suffixes)
    isdir(traces_root) || return String[]
    directories = String[]
    for path in readdir(traces_root; join = true)
        is_parquet = endswith(path, ".parquet") && isfile(path)
        directory = normpath(is_parquet ? chop(path; tail = 8) : path)
        name = basename(directory)
        (is_parquet || isdir(directory) || isfile(_trace_parquet_path(directory))) &&
            startswith(name, "demand_") &&
            any(suffix -> endswith(name, suffix), suffixes) &&
            push!(directories, directory)
    end
    return sort!(unique(directories))
end

"""Open one demand Parquet file, group all requested `(reference_year, poe)` pairs for `target_years` into `cache[(normpath(directory), ref, poe)]`, and close the dataset."""
function _demand_trace_source_groups_batch!(
    cache::AbstractDict,
    directory::AbstractString,
    pairs;
    target_years = nothing,
    stats = nothing,
)
    dir = normpath(directory)
    parquet = _trace_parquet_path(dir)
    isfile(parquet) || return cache
    needed = Set(
        (Int(ref), Int(poe)) for
        (ref, poe) in pairs if !haskey(cache, (dir, Int(ref), Int(poe)))
    )
    isempty(needed) && return cache
    requested = target_years === nothing ? nothing : Set(Int.(target_years))
    requested !== nothing &&
        isempty(requested) &&
        throw(ArgumentError("target_years must not be empty."))
    buckets = Dict{Tuple{Int,Int},Vector{DataFrame}}()
    ds = _demand_trace_parquet_dataset(parquet, dir; stats)
    metadata = ds.metadata
    try
        _scan_demand_trace_rowgroups(
            ds,
            (ref, probability, year) ->
                ((ref, probability) in needed) &&
                (requested === nothing || year in requested);
            stats,
        ) do ref, probability, table
            push!(get!(buckets, (ref, probability), DataFrame[]), table)
        end
    finally
        close(ds)
    end
    for ((ref, poe), tables) in buckets
        grouped = groupby(vcat(tables...), :source_file)
        _trace_read_stat!(stats, :grouping_passes)
        _trace_read_stat!(stats, :source_groups_indexed, length(grouped))
        cache[(dir, ref, poe)] = (; metadata, groups = grouped)
    end
    return cache
end

function _trace_source_table(rows)
    table = select(rows, _TRACE_PARQUET_COLUMNS)
    sort!(table, [:Year, :Month, :Day])
    for column in _TRACE_PARQUET_COLUMNS[1:3]
        table[!, column] = Int.(table[!, column])
    end
    for column in _TRACE_PARQUET_COLUMNS[4:end]
        table[!, column] = Union{Missing,Float64}[
            ismissing(value) ? missing : Float64(value) for value in table[!, column]
        ]
    end
    return table
end

"""Return each trace date's CSV row: the header is row 1 and `file:<name>` records the first date."""
_trace_parquet_source_rows(dates, metadata, filename) =
    2 .+ Dates.value.(dates .- Date(metadata["file:"*filename]))

"""Return one demand trace file from its consolidated Parquet group, with each row's CSV source row."""
function _demand_trace_parquet_file(metadata, by_source, filename; stats = nothing)
    parquet_rows = get(by_source, (filename,), nothing)
    parquet_rows === nothing &&
        throw(ArgumentError("Demand trace $(filename) is absent from Parquet."))
    _trace_read_stat!(stats, :source_group_lookups)
    trace = _trace_source_table(parquet_rows)
    dates = Date.(trace.Year, trace.Month, trace.Day)
    origin = Date(metadata["file:"*filename])
    source_rows = _trace_parquet_source_rows(dates, metadata, filename)
    return (; parquet_rows, trace, dates, origin, source_rows)
end

"""Canonical per-file Parquet cache path for a trace CSV source path."""
function _source_trace_parquet_path(path::AbstractString)
    endswith(lowercase(path), ".csv") && return "$(path[1:(end - 4)]).parquet"
    return "$(path).parquet"
end

function _trace_in_consolidated_parquet(directory::AbstractString, filename::AbstractString)
    parquet = _trace_parquet_path(directory)
    isfile(parquet) || return false
    if startswith(basename(directory), "demand_")
        return _demand_trace_in_parquet(directory, filename)
    end
    ds = _trace_parquet_dataset(parquet)
    return haskey(ds.metadata, "file:" * filename)
end

_source_trace_present(path::AbstractString) =
    isfile(path) ||
    _source_trace_parquet_present(path) ||
    _trace_in_consolidated_parquet(dirname(path), basename(path))

"""Check for per-file source Parquet without reopening it.
`_write_source_trace_parquet` publishes only after temporary write, round-trip verification and atomic `mv`; this check assumes that writer contract."""
_source_trace_parquet_present(path::AbstractString) =
    isfile(_source_trace_parquet_path(path))

function _per_file_source_trace_parquet(path::AbstractString)
    isfile(path) || return false
    ds = Parquet2.Dataset(path; use_mmap = _use_mmap())
    return get(ds.metadata, "parseisp_source_trace", nothing) == "1"
end

"""Map a per-file trace cache filename back to its logical CSV source name."""
function _source_trace_csv_filename(name::AbstractString)
    endswith(name, ".parquet") && return "$(chop(name; tail = 8)).csv"
    return name
end

function _source_trace_csv_path_for_parquet(path::AbstractString)
    isfile(path) || throw(ArgumentError("Source trace Parquet not found: $(path)."))
    ds = Parquet2.Dataset(path; use_mmap = _use_mmap())
    source_file = get(ds.metadata, "source_file", nothing)
    source_file !== nothing && return joinpath(dirname(path), source_file)
    stem = chop(basename(path); tail = 8)
    return joinpath(dirname(path), "$(stem).csv")
end

function _demand_trace_in_parquet(directory::AbstractString, filename::AbstractString)
    parquet = _trace_parquet_path(directory)
    isfile(parquet) || return false
    ds = _demand_trace_parquet_dataset(parquet, directory)
    try
        return haskey(ds.metadata, "file:" * filename)
    finally
        close(ds)
    end
end

function _read_source_trace(path::AbstractString; kwargs...)
    directory = dirname(path)
    if isfile(_trace_parquet_path(directory)) &&
       startswith(basename(directory), "demand_") &&
       _demand_trace_in_parquet(directory, basename(path))
        dimensions = _demand_trace_filename(directory, basename(path))
        ds = _demand_trace_parquet_dataset(_trace_parquet_path(directory), directory)
        stored = try
            _read_demand_trace_parquet(
                ds;
                reference_year = dimensions.reference_year,
                poe = dimensions.poe,
            )
        finally
            close(ds)
        end
        rows = stored[stored.source_file .== basename(path), :]
        isempty(rows) &&
            throw(ArgumentError("Trace $(basename(path)) is absent from Parquet."))
        return _trace_source_table(rows)
    end
    if isfile(_trace_parquet_path(directory)) && !startswith(basename(directory), "demand_")
        parquet = _trace_parquet_path(directory)
        ds = _trace_parquet_dataset(parquet)
        if get(ds.metadata, "parseisp_trace_family", nothing) != "demand" &&
           haskey(ds.metadata, "file:" * basename(path))
            table = _read_trace_parquet(parquet; dataset = ds)
            return _trace_parquet_site(table, basename(path))
        end
    end
    _source_trace_parquet_present(path) || return CSV.read(path, DataFrame; kwargs...)
    table = DataFrame(
        Parquet2.Dataset(_source_trace_parquet_path(path); use_mmap = _use_mmap()),
    )
    # Source contracts may request strings even where CSV type inference found numbers.
    for (column, type) in get(kwargs, :types, Dict())
        table[!, column] =
            type == String ? string.(table[!, column]) : type.(table[!, column])
    end
    return table
end

"""Keep the rows of a source `trace` whose `Year` is in `years` (all rows for `nothing`),
with their CSV row numbers."""
function _trace_rows_in_years(trace::AbstractDataFrame, years)
    selected = years === nothing ? collect(axes(trace, 1)) : findall(in(years), trace.Year)
    return trace[selected, :], selected .+ 1
end

function _write_source_trace_parquet(source::AbstractString, path::AbstractString = source)
    table = CSV.read(source, DataFrame; normalizenames = false, stringtype = String)
    return _write_source_trace_parquet(table, path)
end

function _write_source_trace_parquet(table::AbstractDataFrame, path::AbstractString)
    isempty(table) && throw(ArgumentError("Empty source trace: $(path)."))
    output = _source_trace_parquet_path(path)
    mkpath(dirname(output))
    temporary, io = mktemp(dirname(output))
    close(io)
    try
        Parquet2.writefile(
            temporary,
            table;
            compression_codec = :zstd,
            metadata = Dict(
                "parseisp_source_trace" => "1",
                "source_file" => basename(path),
            ),
        )
        isequal(table, DataFrame(Parquet2.Dataset(temporary; use_mmap = _use_mmap()))) ||
            error("Source trace Parquet round-trip failed: $(path).")
        mv(temporary, output; force = true)
    finally
        isfile(temporary) && rm(temporary)
    end
    return output
end

function _validate_trace_formats(
    add_trace_formats,
    remove_trace_formats;
    build::Bool = false,
)
    supported = (:zip, :csv, :parquet)
    all(format -> format in supported, add_trace_formats) ||
        throw(ArgumentError("Trace formats must be :zip, :csv, or :parquet."))
    all(format -> format in (:zip, :csv), remove_trace_formats) ||
        throw(ArgumentError("remove_trace_formats may contain only :zip or :csv."))
    isempty(intersect(add_trace_formats, remove_trace_formats)) ||
        throw(ArgumentError("A trace format cannot be both added and removed."))
    if build
        :parquet in add_trace_formats ||
            throw(ArgumentError("Builds require :parquet in add_trace_formats."))
    end
    return nothing
end

function _trace_archive_kind(files)
    _is_demand_trace_archive(files) && return :demand
    !isempty(files) &&
        all(f -> occursin(r"_RefYear\d+\.csv$", f), files) &&
        all(f -> occursin(r"solar|wind", lowercase(dirname(f))), files) &&
        return :availability
    !isempty(files) && all(f -> endswith(lowercase(f), ".csv"), files) && return :table
    return :other
end

_trace_archive_parquet_present(kind::Symbol, paths) =
    kind == :table ? all(_source_trace_parquet_present, paths) :
    _trace_parquet_sources_present(paths)

"""Plan archive extraction from the requested formats and already-validated Parquet state."""
function _trace_archive_cache_plan(
    kind::Symbol,
    selected,
    paths,
    archive::AbstractString,
    needs_parquet::Bool,
    needs_csv::Bool,
    remove_trace_formats,
)
    directories = unique(dirname.(paths))
    source_cached = Dict(path => false for path in paths)
    source_groups =
        kind == :table ? [[path] for path in paths] :
        [filter(p -> dirname(p) == directory, paths) for directory in directories]
    for selected_paths in source_groups
        needs_cache =
            needs_parquet ||
            :csv in remove_trace_formats ||
            (
                !all(isfile, selected_paths) && (
                    (needs_csv && !isfile(archive)) ||
                    (:zip in remove_trace_formats && isfile(archive) && !needs_csv)
                )
            )
        needs_cache || continue
        _trace_archive_parquet_present(kind, selected_paths) || continue
        for path in selected_paths
            source_cached[path] = true
        end
    end
    cached = Dict(
        directory =>
            all(p -> source_cached[p], filter(p -> dirname(p) == directory, paths)) for
        directory in directories
    )
    extraction = String[]
    for (file, path) in zip(selected, paths)
        file_cached = source_cached[path]
        convert = needs_parquet && !file_cached
        ((convert || needs_csv) && !isfile(path)) || continue
        # Existing Parquet can supply an inspection CSV without reopening a ZIP.
        !convert && file_cached && continue
        push!(extraction, file)
    end
    return (
        directories = directories,
        source_cached = source_cached,
        cached = cached,
        extraction = extraction,
    )
end

function _prepare_trace_directory!(
    kind::Symbol,
    demand::Bool,
    directory::AbstractString,
    paths,
    sources,
    source_cached,
    cached,
    needs_parquet::Bool,
    needs_csv::Bool,
    remove_trace_formats,
)
    selected_paths = filter(p -> dirname(p) == directory, paths)
    selected_sources = sources[findall(p -> dirname(p) == directory, paths)]
    if needs_parquet && !cached[directory]
        if kind == :table
            println(
                "  Creating per-file Parquet under $(basename(directory)): $(length(selected_paths)) trace file(s)",
            )
            for (source, path) in zip(selected_sources, selected_paths)
                source_cached[path] && continue
                _write_source_trace_parquet(source, path)
                if :csv in remove_trace_formats && isfile(path)
                    println("  Deleting converted trace CSV: $(basename(path))")
                    rm(path)
                end
            end
        elseif demand
            println("  Creating Parquet: $(basename(_trace_parquet_path(directory)))")
            _consolidate_demand_trace_csvs(
                directory;
                files = selected_sources,
                preserve_existing = true,
            )
        else
            println("  Creating Parquet: $(basename(_trace_parquet_path(directory)))")
            consolidate_trace_csvs(directory; files = selected_sources)
        end
        cached[directory] = _trace_archive_parquet_present(kind, selected_paths)
        cached[directory] || error("Prepared Parquet is incomplete: $(directory).")
    elseif cached[directory]
        println("  Reusing validated Parquet: $(basename(_trace_parquet_path(directory)))")
    end

    if needs_csv
        if kind == :table
            for path in selected_paths
                isfile(path) && continue
                mkpath(dirname(path))
                CSV.write(path, _read_source_trace(path))
            end
        elseif cached[directory]
            _restore_trace_csvs(directory, selected_paths; overwrite = false)
        end
    end
    if :csv in remove_trace_formats
        cached[directory] || throw(
            ArgumentError(
                "Cannot remove CSV before validated Parquet exists: $(directory).",
            ),
        )
        existing = filter(isfile, selected_paths)
        if !isempty(existing)
            println(
                "  Deleting $(length(existing)) trace CSV files: $(basename(directory))",
            )
            foreach(rm, existing)
        end
    end
    return nothing
end

function _prepare_trace_archive(
    archive::AbstractString,
    destination::AbstractString;
    add_trace_formats::AbstractVector{Symbol} = [:zip, :csv, :parquet],
    remove_trace_formats::AbstractVector{Symbol} = Symbol[],
    overwrite::Bool = false,
    reference_years = nothing,
    quiet::Bool = true,
    files = nothing,
    url::Union{Nothing,AbstractString} = nothing,
    download_from_AEMO::Bool = false,
    download_function::Function = ParseISPScrapperUtils.download_file,
)
    _validate_trace_formats(add_trace_formats, remove_trace_formats)
    needs_parquet = :parquet in add_trace_formats
    needs_csv = :csv in add_trace_formats
    files === nothing && !isfile(archive) && error("Archive not found: $(archive).")
    entries = files === nothing ? ParseISPScrapperUtils.list_zip_entries(archive) : files
    selected = filter(_trace_archive_member, entries)
    kind = _trace_archive_kind(selected)
    if kind == :table && any(
        f ->
            startswith(basename(dirname(f)), "demand_") &&
            occursin(r"^(NSW|QLD|SA|TAS|VIC)_", basename(f)),
        selected,
    )
        throw(ArgumentError("Malformed ISP demand archive: $(archive)."))
    end
    if reference_years !== nothing && kind in (:availability, :demand)
        filter!(selected) do file
            token = match(r"_RefYear_?(\d+)", basename(file))
            token !== nothing && parse(Int, token.captures[1]) in reference_years
        end
        isempty(selected) && return destination
        # Building the consolidated Parquet always converts every reference year in the
        # archive (synthetic reftrace 5000/4006 need every real year as a source), so a
        # `reference_years`-narrowed Parquet would never be reusable. Extraction that never
        # builds a Parquet (needs_parquet == false) keeps the narrower, requested set.
        if needs_parquet || :zip in remove_trace_formats
            selected = filter(_trace_archive_member, entries)
        end
    end
    partial = length(selected) != count(_trace_archive_member, entries)
    paths = joinpath.(destination, selected)
    isempty(paths) && throw(ArgumentError("No source files recorded for $(archive)."))

    function ensure_archive()
        isfile(archive) && return
        download_from_AEMO && url !== nothing || throw(
            ArgumentError(
                "No local source can satisfy trace preparation for $(archive); downloading is disabled or no source URL is available.",
            ),
        )
        mkpath(dirname(archive))
        println("  Downloading ZIP: $(basename(archive))")
        download_function(
            url,
            archive;
            headers = ParseISPScrapperUtils.DEFAULT_FILE_HEADERS,
        )
    end

    :zip in add_trace_formats && ensure_archive()
    if kind == :other
        trace_members = filter(
            f -> "traces" in lowercase.(splitpath(f)) && endswith(lowercase(f), ".csv"),
            selected,
        )
        ordinary_members = setdiff(selected, trace_members)
        ordinary_paths = joinpath.(destination, ordinary_members)
        if overwrite || !all(isfile, ordinary_paths)
            ensure_archive()
            ParseISPScrapperUtils.extract_zip_members(
                archive,
                destination,
                ordinary_members;
                overwrite,
                quiet,
            )
        end
        ParseISPScrapperUtils.entries_present(ordinary_members, destination) ||
            error("Archive extraction is incomplete: $(archive).")
        if !isempty(trace_members)
            _prepare_trace_archive(
                archive,
                destination;
                add_trace_formats,
                remove_trace_formats,
                overwrite,
                quiet,
                files = trace_members,
                url,
                download_from_AEMO,
                download_function,
            )
        end
        return destination
    end

    demand = kind == :demand
    cache_plan = _trace_archive_cache_plan(
        kind,
        selected,
        paths,
        archive,
        needs_parquet,
        needs_csv,
        remove_trace_formats,
    )

    staging = nothing
    sources = copy(paths)
    try
        if !isempty(cache_plan.extraction)
            ensure_archive()
            if needs_csv
                extract_root = destination
            else
                mkpath(destination)
                staging =
                    mktempdir(destination; prefix = ".trace-staging-", cleanup = false)
                extract_root = staging
            end
            println(
                "  Extracting $(length(cache_plan.extraction)) trace CSV files: $(basename(archive))",
            )
            ParseISPScrapperUtils.extract_zip_members(
                archive,
                extract_root,
                cache_plan.extraction;
                overwrite = false,
                quiet,
            )
            ParseISPScrapperUtils.entries_present(cache_plan.extraction, extract_root) ||
                error("Archive extraction is incomplete: $(archive).")
            sources = [
                file in cache_plan.extraction ? joinpath(extract_root, file) : path for
                (file, path) in zip(selected, paths)
            ]
        end
        # A partial multi-year extraction cannot replace the unselected archive members.
        if :zip in remove_trace_formats &&
           isfile(archive) &&
           !partial &&
           all(
               i -> isfile(sources[i]) || cache_plan.source_cached[paths[i]],
               eachindex(paths),
           )
            println("  Deleting ZIP: $(basename(archive))")
            rm(archive)
        end
        for directory in cache_plan.directories
            _prepare_trace_directory!(
                kind,
                demand,
                directory,
                paths,
                sources,
                cache_plan.source_cached,
                cache_plan.cached,
                needs_parquet,
                needs_csv,
                remove_trace_formats,
            )
        end
        if staging !== nothing
            println("  Removing temporary trace staging: $(basename(archive))")
            rm(staging; recursive = true)
        end
    catch
        staging !== nothing &&
            @error "Trace conversion failed; recovery CSVs retained" staging
        rethrow()
    end
    return destination
end

function _restore_trace_csvs(directory, paths; overwrite::Bool = false)
    missing_paths = filter(path -> overwrite || !isfile(path), paths)
    isempty(missing_paths) && return
    parquet = _trace_parquet_path(directory)
    ds = _trace_parquet_dataset(parquet)
    demand = get(ds.metadata, "parseisp_trace_family", nothing) == "demand"
    table =
        demand ? _read_demand_trace_parquet(ds) : _read_trace_parquet(parquet; dataset = ds)
    mkpath(directory)
    for path in missing_paths
        raw = if demand
            rows = table[table.source_file .== basename(path), :]
            sort!(rows, [:Year, :Month, :Day])
            select(rows, _TRACE_PARQUET_COLUMNS)
        else
            _trace_parquet_site(table, basename(path))
        end
        CSV.write(path, raw)
    end
end

function _extract_trace_archives(
    source::AbstractString,
    destination::AbstractString;
    add_trace_formats::AbstractVector{Symbol} = [:zip, :csv, :parquet],
    remove_trace_formats::AbstractVector{Symbol} = Symbol[],
    overwrite::Bool = false,
    quiet::Bool = true,
)
    _validate_trace_formats(add_trace_formats, remove_trace_formats)
    isdir(source) || return String[]
    archives = filter(
        path -> endswith(lowercase(path), ".zip") && !startswith(basename(path), "._"),
        sort(readdir(source; join = true)),
    )
    outputs = String[]
    for (i, archive) in enumerate(archives)
        println("[$(i)/$(length(archives))] Preparing trace archive: $(basename(archive))")
        _prepare_trace_archive(
            archive,
            destination;
            add_trace_formats,
            remove_trace_formats,
            overwrite,
            quiet,
        )
        push!(outputs, String(destination))
    end
    return outputs
end

function _prepare_trace_sources(root, manifest; kwargs...)
    entries = filter(
        entry ->
            entry isa ArchiveSourceManifestEntry && (
                startswith(entry.archive, "zip/Traces/") ||
                any(f -> "traces" in lowercase.(splitpath(f)), entry.files)
            ),
        manifest,
    )
    outputs = String[]
    for (i, entry) in enumerate(entries)
        println(
            "[$(i)/$(length(entries))] Preparing trace archive: $(basename(entry.archive))",
        )
        destination = joinpath(root, entry.extract_root)
        _prepare_trace_archive(
            joinpath(root, entry.archive),
            destination;
            files = entry.files,
            url = entry.url,
            kwargs...,
        )
        push!(outputs, destination)
    end
    return outputs
end

_trace_parquet_path(directory::AbstractString) = normpath(directory) * ".parquet"

function _trace_read_stat!(stats, key, count = 1)
    stats === nothing || (stats[key] = get(stats, key, 0) + count)
    return nothing
end

function _trace_parquet_dataset(path::AbstractString; stats = nothing, kwargs...)
    ds = Parquet2.Dataset(path; use_mmap = _use_mmap(), kwargs...)
    _trace_read_stat!(stats, :dataset_opens)
    get(ds.metadata, "parseisp_trace_parquet", nothing) == "1" ||
        throw(ArgumentError("Unrecognised trace Parquet schema in $(path)."))
    return ds
end

function _trace_source_files(directory::AbstractString; metadata = nothing)
    if metadata !== nothing
        return sort!([key[6:end] for key in keys(metadata) if startswith(key, "file:")])
    end
    path = _trace_parquet_path(directory)
    if isfile(path)
        ds = _trace_parquet_dataset(path; load_initial = false)
        try
            return sort!([
                key[6:end] for key in keys(ds.metadata) if startswith(key, "file:")
            ],)
        finally
            close(ds)
        end
    end
    return sort!(
        filter(
            f -> endswith(lowercase(f), ".csv") && !startswith(f, "._"),
            readdir(directory),
        ),
    )
end

"""Consolidate one technology/reference-year directory; retain CSV inputs until the caller verifies its archive."""
function consolidate_trace_csvs(directory::AbstractString; files = nothing)
    paths =
        files === nothing ? joinpath.(directory, _trace_source_files(directory)) :
        String.(files)
    isempty(paths) && throw(ArgumentError("No trace CSVs supplied for $(directory)."))
    sources = [
        basename(path) => CSV.read(path, DataFrame; normalizenames = false) for
        path in sort(paths)
    ]
    return _write_trace_parquet(directory, sources)
end

function _write_trace_parquet(
    directory::AbstractString,
    sources;
    provenance = Dict{String,String}(),
)
    tables = DataFrame[]
    metadata = Dict{String,Any}("parseisp_trace_parquet" => "1")
    for (key, value) in provenance
        startswith(key, "synthetic_") ||
            throw(ArgumentError("Invalid provenance key: $(key)."))
        metadata[key] = value
    end
    reference_year = nothing
    for (filename, source) in sources
        m = match(r"^(.+)_RefYear(\d+)\.csv$", filename)
        m === nothing && throw(ArgumentError("Unrecognised trace filename: $(filename)."))
        ref = parse(Int, m.captures[2])
        reference_year === nothing && (reference_year = ref)
        ref == reference_year ||
            throw(ArgumentError("Trace directory mixes reference years: $(directory)."))
        haskey(metadata, "file:" * filename) &&
            throw(ArgumentError("Duplicate trace filename: $(filename)."))
        raw = copy(source)
        _half_hour_trace_columns(names(raw), "Source $(filename)")
        rename!(raw, _TRACE_PARQUET_COLUMNS)
        isempty(raw) && throw(ArgumentError("Empty trace: $(filename)."))
        dates = Date.(Int.(raw.Year), Int.(raw.Month), Int.(raw.Day))
        dates == collect(first(dates):Day(1):last(dates)) ||
            throw(ArgumentError("Trace dates must be daily and contiguous: $(filename)."))
        metadata["file:"*filename] = string(first(dates))
        raw.Year = Int16.(raw.Year)
        raw.Month = Int8.(raw.Month)
        raw.Day = Int8.(raw.Day)
        for column in _TRACE_PARQUET_COLUMNS[4:end]
            raw[!, column] = Union{Missing,Float32}[
                ismissing(v) ? missing : Float32(v) for v in raw[!, column]
            ]
        end
        insertcols!(
            raw,
            1,
            :site_id => fill(String(m.captures[1]), nrow(raw)),
            :ref_year => fill(Int32(ref), nrow(raw)),
        )
        push!(tables, raw)
    end
    combined = vcat(tables...)
    sort!(combined, [:Year, :site_id, :Month, :Day])
    partitions = groupby(combined, :Year; sort = true)
    output = _trace_parquet_path(directory)
    mkpath(dirname(output))
    temporary, io = mktemp(dirname(output))
    close(io)
    try
        Parquet2.writefile(
            temporary,
            Tables.partitioner(partitions);
            compression_codec = :zstd,
            compute_statistics = true,
            metadata = metadata,
        )
        verified = _read_trace_parquet(temporary)
        isequal(verified, combined) ||
            error("Parquet round-trip verification failed for $(directory).")
        mv(temporary, output; force = true)
    finally
        isfile(temporary) && rm(temporary)
    end
    return output
end

function _read_trace_parquet(
    path::AbstractString;
    target_years = nothing,
    stats = nothing,
    dataset = nothing,
)
    requested = target_years === nothing ? nothing : Set(Int.(target_years))
    requested !== nothing &&
        isempty(requested) &&
        throw(ArgumentError("target_years must not be empty."))
    ds = dataset === nothing ? _trace_parquet_dataset(path; stats) : dataset
    tables = DataFrame[]
    for rg in Parquet2.rowgroups(ds)
        _trace_read_stat!(stats, :row_groups_examined)
        year_stats = Parquet2.ColumnStatistics(rg["Year"])
        lo, hi = minimum(year_stats), maximum(year_stats)
        (lo === nothing || hi === nothing) &&
            throw(ArgumentError("Missing Year statistics in $(path)."))
        requested !== nothing && !any(y -> lo <= y <= hi, requested) && continue
        table = DataFrame(rg)
        if stats !== nothing
            haskey(stats, :row_group_loads) &&
                push!(stats[:row_group_loads], (path, lo, hi))
            stats[:row_groups_loaded] = get(stats, :row_groups_loaded, 0) + 1
            stats[:source_rows_visited] = get(stats, :source_rows_visited, 0) + nrow(table)
        end
        requested !== nothing && filter!(row -> Int(row.Year) in requested, table)
        push!(tables, table)
    end
    isempty(tables) && throw(ArgumentError("No requested trace years in $(path)."))
    return vcat(tables...)
end

function _trace_parquet_site(
    table::Union{AbstractDataFrame,GroupedDataFrame},
    filename::AbstractString,
)
    m = match(r"^(.+)_RefYear(\d+)\.csv$", filename)
    m === nothing && throw(ArgumentError("Unrecognised trace filename: $(filename)."))
    site, reference_year = String(m.captures[1]), parse(Int, m.captures[2])
    rows =
        table isa GroupedDataFrame ?
        DataFrame(get(table, (site, reference_year), DataFrame())) :
        table[(table.site_id .== site) .& (table.ref_year .== reference_year), :]
    isempty(rows) && throw(ArgumentError("Trace $(filename) is absent from Parquet."))
    sort!(rows, [:Year, :Month, :Day])
    return select(rows, _TRACE_PARQUET_COLUMNS)
end

function _trace_directory_from_parquet_path(path::AbstractString)
    endswith(path, ".parquet") || throw(ArgumentError("Not a trace Parquet path: $(path)."))
    return path[1:(end-length(".parquet"))]
end

"""Write one trace Parquet file's original CSVs back to disk, inverting `consolidate_trace_csvs`."""
function export_trace_csvs(
    path::AbstractString;
    destination::AbstractString = _per_file_source_trace_parquet(path) ? dirname(path) :
                                  _trace_directory_from_parquet_path(path),
    overwrite::Bool = false,
)
    if _per_file_source_trace_parquet(path)
        source = _source_trace_csv_path_for_parquet(path)
        target = joinpath(destination, basename(source))
        !overwrite &&
            isfile(target) &&
            throw(ArgumentError("Trace CSV already exists: $(target)."))
        table = _read_source_trace(source)
        mkpath(destination)
        CSV.write(target, table)
        return [target]
    end
    directory = _trace_directory_from_parquet_path(path)
    ds = _trace_parquet_dataset(path)
    is_demand = get(ds.metadata, "parseisp_trace_family", nothing) == "demand"
    is_demand && _demand_trace_parquet_dataset(path, directory; dataset = ds)
    filenames = _trace_source_files(directory; metadata = ds.metadata)
    kind = is_demand ? "demand trace" : "trace"
    label = is_demand ? "Demand trace" : "Trace"
    isempty(filenames) &&
        throw(ArgumentError("No $(kind) source files recorded in $(path)."))
    targets = joinpath.(destination, filenames)
    if !overwrite
        existing = filter(isfile, targets)
        isempty(existing) || throw(
            ArgumentError(
                "$(label) CSVs already exist and overwrite=false: $(join(existing, ", ")).",
            ),
        )
    end
    mkpath(destination)
    table =
        is_demand ? _read_demand_trace_parquet(ds) : _read_trace_parquet(path; dataset = ds)
    groups = groupby(table, is_demand ? [:source_file] : [:site_id, :ref_year])
    for (filename, target) in zip(filenames, targets)
        raw = if is_demand
            rows = DataFrame(get(groups, (filename,), DataFrame()))
            isempty(rows) && throw(
                ArgumentError("Demand trace $(filename) has no matching rows in $(path)."),
            )
            sort!(rows, [:Year, :Month, :Day])
            select(rows, _TRACE_PARQUET_COLUMNS)
        else
            _trace_parquet_site(groups, filename)
        end
        CSV.write(target, raw)
    end
    return targets
end

"""Export every trace Parquet file found under `root` back to CSV, failing fast and naming the offending file."""
function export_all_trace_csvs(
    root::AbstractString;
    destination::Union{Nothing,AbstractString} = nothing,
    overwrite::Bool = false,
)
    isdir(root) || throw(ArgumentError("Trace Parquet root not found: $(root)."))
    paths = sort!([
        joinpath(dir, file) for (dir, _, files) in walkdir(root) for
        file in files if endswith(file, ".parquet")
    ])
    isempty(paths) && throw(ArgumentError("No trace Parquet files found under $(root)."))
    written = String[]
    for path in paths
        try
            targets = if destination === nothing
                export_trace_csvs(path; overwrite)
            else
                nested = joinpath(
                    destination,
                    relpath(
                        _per_file_source_trace_parquet(path) ? dirname(path) :
                        _trace_directory_from_parquet_path(path),
                        root,
                    ),
                )
                export_trace_csvs(path; destination = nested, overwrite)
            end
            append!(written, targets)
        catch e
            error("Failed exporting $(path): $(sprint(showerror, e))")
        end
    end
    return written
end

function _trace_archive_directories(entry::ArchiveSourceManifestEntry, root::AbstractString)
    files = filter(_trace_archive_member, entry.files)
    isempty(files) && return String[]
    is_availability =
        occursin(r"solar|wind", lowercase(entry.key)) &&
        all(f -> occursin(r"_RefYear\d+\.csv$", f), files)
    (is_availability || _is_demand_trace_archive(files)) || return String[]
    return unique(dirname.(joinpath.(root, entry.extract_root, files)))
end

_trace_archive_directories(::ISPSourceManifestEntry, ::AbstractString) = String[]

"""Check whether an archive's traces are cached as Parquet: one consolidated Parquet per
demand/availability directory, or one per-file Parquet per member for other traces such as Timeslice."""
function _trace_archive_parquet_present(
    entry::ArchiveSourceManifestEntry,
    root::AbstractString,
)
    files = filter(_trace_archive_member, entry.files)
    isempty(files) && return false
    paths = joinpath.(root, entry.extract_root, files)
    isempty(_trace_archive_directories(entry, root)) ||
        return _trace_parquet_sources_present(paths)
    # A model archive also holds ordinary members, such as its PLEXOS XMLs, kept as extracted.
    return all(path -> isfile(path) || _source_trace_parquet_present(path), paths)
end

_trace_archive_parquet_present(::FileSourceManifestEntry, ::AbstractString) = false

"""Check every directory in `paths` for consolidated demand/availability Parquet before archive extraction."""
_trace_parquet_sources_present(paths) =
    all(isfile, unique(_trace_parquet_path.(dirname.(paths))))
