#!/usr/bin/env julia

# Maintainer-run 2024 ISP output regression check on sliced AEMO sources.
#
#   julia --project=. scripts/audit_pipeline_regression_2024.jl slice <released-2024-root>
#   julia --project=. scripts/audit_pipeline_regression_2024.jl capture
#   julia --project=. scripts/audit_pipeline_regression_2024.jl check
#   julia --project=. scripts/audit_pipeline_regression_2024.jl compare <baselines-a> <baselines-b>
#
# `slice` writes every source a 2024 build prepares into `test/data/isp2024/pisp-downloads`,
# trimmed to what the build reads. `capture` builds every case from that fixture into
# `test/data/isp2024/pisp-baselines/<case>/tables/*.arrow`, with a `baseline.toml` text summary
# of each table's rows, columns, and column types. `check` rebuilds the cases and
# reports every added, removed, or changed row and every column type change against the
# baseline; it exits 1 on any difference. `compare` reports the differences between two
# baseline folders. Recapture only after reviewing that every reported difference is intended.

using Arrow, CSV, DataFrames, Dates, ParseISP, TOML, XLSX

const FIXTURE = normpath(joinpath(@__DIR__, "..", "test", "data", "isp2024"))
const SOURCES = joinpath(FIXTURE, "pisp-downloads")
const BASELINE = joinpath(FIXTURE, "pisp-baselines")

# id, reference year, POE, skip traces, scenarios, first day, last day
const CASES = [
    ("default_fy_splice", 2012, 10, false, [1, 2, 3], Date(2025, 6, 30), Date(2025, 7, 1)),
    ("default_seasonal", 4006, 10, false, [1, 2, 3], Date(2024, 9, 30), Date(2024, 10, 1)),
    ("fy2025_start", 2013, 10, false, [2], Date(2024, 7, 1), Date(2024, 7, 1)),
    ("alternate_poe50", 4006, 50, false, [2], Date(2024, 9, 30), Date(2024, 10, 1)),
    ("alternate_refyear2011", 2011, 10, false, [2], Date(2024, 9, 30), Date(2024, 10, 1)),
    ("traces_disabled", 4006, 10, true, [2], Date(2024, 9, 30), Date(2024, 10, 1)),
    (
        "kurri_kurri_commissioning",
        2014,
        10,
        false,
        [2],
        Date(2024, 12, 30),
        Date(2024, 12, 31),
    ),
]

# Sheets a 2024 build opens; a sheet missing here fails the build by name.
const WORKBOOK_SHEETS = Dict(
    "2019-input-and-assumptions-workbook-v1-3-dec-19.xlsx" => ["Generation limits"],
    "2023-iasr-ev-workbook.xlsx" => [
        "BEV_Numbers",
        "BEV_PHEV_Charge_Type (%)",
        "BEV_PHEV_Profile_kW (Weekday)",
        "BEV_PHEV_Profile_kW (Weekend)",
        "PHEV_Numbers",
    ],
    "2024-isp-inputs-and-assumptions-workbook.xlsx" => [
        "CCGT Unit Max Capacity",
        "DSP",
        "Emissions intensity",
        "Existing Gen Data Summary",
        "Flow Path Augmentation options",
        "GPG Min Stable Level",
        "Generation limits",
        "Generator Reliability Settings",
        "Hydro Scheme Inflows",
        "Max Ramp Rates",
        "Maximum capacity",
        "Min Up&Down Times",
        "Network Capability",
        "Network representation",
        "New Entrant Data Summary",
        "Renewable Energy Zones",
        "Retirement",
        "Seasonal ratings",
        "Storage properties",
        "Sub-regional demand allocation",
        "Summary Mapping",
        "Transmission Reliability",
    ],
    "Core" => [
        "Capacity",
        "Dispatchable Built",
        "Dispatchable Retired",
        "REZ Generation Capacity",
        "Storage Capacity",
        "Storage Energy",
        "Timings",
    ],
)

# PLEXOS properties the 2024 build reads from the model XML.
const PLEXOS_PROPERTIES = Set([
    "Capacity",
    "Max Capacity",
    "Max Flow",
    "Max Power",
    "Max Units Built",
    "Min Flow",
    "Natural Inflow",
    "Pump Load",
    "Pump Units",
    "Units",
])

# NOTE: Trace Parquet caches require each file's dates to be daily and contiguous, and
# composing RefYear4006 reads whole half-years of each source reference year. Each reference
# year is therefore used by cases on one window only, and the fixture ships the composed
# RefYear4006 per-year cache, cropped to its cases' days, which the build reuses. A trace keeps
# its own cases' days plus one spare day on each side, or only its first row when no case
# reads it.
_case_days(c) = (c[6]-Day(1)):Day(1):(c[7]+Day(1))
_kept_dates(reference_year) =
    Set(d for c in CASES if c[2] == reference_year for d in _case_days(c))
const KEEP_YEARS = sort!(unique(year(d) for c in CASES for d in _case_days(c)))

_half_hourly(df) = all(in(names(df)), ("Year", "Month", "Day", "01"))
function _cropped(df, file)
    reference_year = parse(Int, match(r"RefYear_?(\d+)", basename(file)).captures[1])
    kept = _kept_dates(reference_year)
    rows = [Date(r.Year, r.Month, r.Day) in kept for r in eachrow(df)]
    any(rows) || (rows[1] = true)
    return df[rows, :]
end

"""Copy the read sheets of a workbook as values at their original cell positions."""
function _trim_workbook(source, target, sheets)
    XLSX.openxlsx(source) do input
        XLSX.openxlsx(target; mode = "w") do output
            for (i, name) in enumerate(sheets)
                sheet = if i == 1
                    XLSX.rename!(output[1], name)
                    output[1]
                else
                    XLSX.addsheet!(output, name)
                end
                origin = XLSX.get_dimension(input[name]).start
                data = input[name][:]
                for index in CartesianIndices(data)
                    value = data[index]
                    ismissing(value) && continue
                    sheet[XLSX.CellRef(
                        origin.row_number + index[1] - 1,
                        origin.column_number + index[2] - 1,
                    )] = value
                end
            end
        end
    end
end

function _plexos_records(path)
    records = Tuple{String,Vector{String},Dict{String,String}}[]
    table, lines, fields = nothing, String[], Dict{String,String}()
    for line in eachline(path)
        text = strip(line)
        if table === nothing
            matched = match(r"^<(t_[a-z_]+)>$", text)
            matched === nothing && continue
            table, lines, fields =
                String(matched.captures[1]), [line], Dict{String,String}()
            continue
        end
        push!(lines, line)
        if text == "</$(table)>"
            push!(records, (table, lines, fields))
            table = nothing
            continue
        end
        matched = match(r"^<([^/>]+)>(.*)</\1>$", text)
        matched === nothing ||
            (fields[String(matched.captures[1])] = String(matched.captures[2]))
    end
    return records
end

"""Keep the PLEXOS objects, read properties, System and Node memberships, and the dated data
and tags of the read properties."""
function _trim_plexos(source, target)
    records = _plexos_records(source)
    properties = Set(
        r[3]["property_id"] for r in records if
        r[1] == "t_property" && get(r[3], "name", "") in PLEXOS_PROPERTIES
    )
    memberships = Set(
        r[3]["membership_id"] for r in records if
        r[1] == "t_membership" && get(r[3], "parent_class_id", "") == "1"
    )
    data = Set(
        r[3]["data_id"] for r in records if r[1] == "t_data" &&
            get(r[3], "property_id", "") in properties &&
            get(r[3], "membership_id", "") in memberships
    )
    keep(table, fields) =
        table == "t_object" ||
        (table == "t_property" && fields["property_id"] in properties) ||
        (
            table == "t_membership" && (
                fields["membership_id"] in memberships ||
                get(fields, "child_class_id", "") == "22"
            )
        ) ||
        (
            table in ("t_data", "t_date_from", "t_date_to", "t_tag") &&
            get(fields, "data_id", "") in data
        )
    open(target, "w") do io
        println(io, first(eachline(source)))
        for (table, lines, fields) in records
            keep(table, fields) && foreach(line -> println(io, line), lines)
        end
        println(io, "</MasterDataSet>")
    end
end

function slice(source_root::AbstractString)
    source_root = abspath(source_root)
    isdir(SOURCES) && rm(SOURCES; recursive = true)
    request = (; effective_tables = [:gen_inflow, :ess_inflow, :dem_load, :gen_pmax])
    manifest =
        ParseISP._isp_selected_source_manifest(ParseISP.ISP24_SOURCE_MANIFEST, request)
    parquet_tables = Dict{String,DataFrame}()
    function parquet_rows(directory, file)
        table = get!(parquet_tables, directory) do
            parquet = ParseISP._trace_parquet_path(directory)
            ds = ParseISP._trace_parquet_dataset(parquet)
            demand = get(ds.metadata, "parseisp_trace_family", nothing) == "demand"
            demand ?
            ParseISP._read_demand_trace_parquet(ds; target_years = KEEP_YEARS) :
            ParseISP._read_trace_parquet(parquet; target_years = KEEP_YEARS, dataset = ds)
        end
        "source_file" in names(table) || return ParseISP._trace_parquet_site(table, file)
        rows = sort!(table[table.source_file .== file, :], [:Year, :Month, :Day])
        return select(rows, ParseISP._TRACE_PARQUET_COLUMNS)
    end
    for entry in manifest
        archive = entry isa ParseISP.ArchiveSourceManifestEntry
        files = archive ? entry.files : [entry.file]
        root = archive ? entry.extract_root : ""
        for file in files
            source, target =
                joinpath(source_root, root, file), joinpath(SOURCES, root, file)
            mkpath(dirname(target))
            lower = lowercase(file)
            if endswith(lower, ".xlsx")
                key =
                    haskey(WORKBOOK_SHEETS, basename(file)) ? basename(file) :
                    first(splitpath(file))
                _trim_workbook(source, target, WORKBOOK_SHEETS[key])
                continue
            elseif endswith(lower, "model.xml")
                _trim_plexos(source, target)
                continue
            elseif !endswith(lower, ".csv")
                cp(source, target)
                continue
            end
            table = if isfile(source)
                CSV.read(source, DataFrame)
            elseif isfile(ParseISP._trace_parquet_path(dirname(source)))
                parquet_rows(dirname(source), basename(file))
            else
                # A trace kept only as its own cache file is read back from the released ZIP.
                mktempdir() do dir
                    ParseISP.ParseISPScrapperUtils.extract_zip_members(
                        joinpath(source_root, entry.archive),
                        dir,
                        [file];
                        quiet = true,
                    )
                    CSV.read(joinpath(dir, file), DataFrame)
                end
            end
            CSV.write(target, _half_hourly(table) ? _cropped(table, file) : table)
        end
    end
    # Composed RefYear4006 traces are build outputs the fixture ships as the build's per-year
    # cache; see the NOTE above.
    traces = joinpath(source_root, "Traces")
    function read_demand(spec, scenario, poe)
        (ref, years) -> vcat(
            [
                ParseISP._isp2024_demand_trace_table(
                    traces,
                    spec,
                    ref,
                    poe,
                    region,
                    scenario;
                    target_years = years,
                ) for region in keys(ParseISP.NAME_BY_BUS)
            ]...,
        )
    end
    synthetic = Dict{String,Tuple{Any,Set{Date}}}()
    for c in CASES
        c[2] == 4006 || continue
        days = Set(_case_days(c))
        sources = Any[
            (
                :solar,
                (ref, years) ->
                    ParseISP._isp2024_vre_trace_table(traces, :solar, ref, years),
                (;),
            ),
            (
                :wind,
                (ref, years) ->
                    ParseISP._isp2024_vre_trace_table(traces, :wind, ref, years),
                (;),
            ),
        ]
        for scenario in c[5]
            push!(
                sources,
                (
                    :demand,
                    read_demand(
                        ParseISP.ISP24_OPERATIONAL_DEMAND_TRACE_SOURCE,
                        scenario,
                        c[3],
                    ),
                    (; scenario, poe = c[3]),
                ),
                (
                    :rooftop_pv,
                    read_demand(ParseISP.ISP24_DISTRIBUTED_PV_TRACE_SOURCE, scenario, c[3]),
                    (; scenario),
                ),
            )
        end
        for (family, read_source, key) in sources, y in unique(year.(days))
            path = ParseISP._isp_reftrace_cache_path(SOURCES, 2024, family, y; key...)
            entry = get!(synthetic, path) do
                (ParseISP._compose_isp_reftrace(read_source, 2024, [y], family), Set{Date}())
            end
            union!(entry[2], days)
        end
    end
    for (path, (table, days)) in synthetic
        kept = table[in.(Date.(table.Year, table.Month, table.Day), Ref(days)), :]
        ParseISP._write_isp_reftrace_cache(path, kept)
    end
    println("Sliced the released 2024 sources into $(SOURCES)")
end

const _PREFIXES = Dict(
    "Bus" => "bus",
    "Demand" => "dem",
    "DER" => "der",
    "ESS" => "ess",
    "Generator" => "gen",
    "Line" => "line",
)

# Output file to its baseline table name, e.g. `Generator_pmax_sched` to `varying__gen_pmax`,
# `Line_n_tl_sched` to `varying__line_n_tl`, and `Demand_load_poe10_sched` to `varying__dem_load`.
function _table_name(file)
    stem = replace(basename(file), r"\.arrow$" => "")
    haskey(_PREFIXES, stem) && return "static__" * _PREFIXES[stem]
    asset, field = match(r"^([A-Za-z]+)_(.+?)(?:_poe\d+)?_sched$", stem).captures
    return "varying__$(_PREFIXES[asset])_$(field)"
end

function build_cases(output_root::AbstractString)
    mktempdir() do scratch
        # Builds write Parquet caches and auxiliary tables into their source root.
        root = joinpath(scratch, "pisp-downloads")
        cp(SOURCES, root)
        for (id, reftrace, poe, skip_traces, scenarios, first_day, last_day) in CASES
            println("== $(id)")
            flush(stdout)
            built = joinpath(scratch, "out", id)
            ParseISP.build_ISP24_datasets(
                downloadpath = root,
                output_root = built,
                scenarios = scenarios,
                reftrace = [reftrace],
                poe = [poe],
                drange = [(first_day, last_day)],
                tstep = 60,
                write_traces = !skip_traces,
                write_csv = false,
                write_arrow = true,
                download_from_AEMO = false,
                add_trace_formats = [:parquet],
            )
            tables = joinpath(output_root, id, "tables")
            mkpath(tables)
            for (directory, _, files) in walkdir(built), file in files
                endswith(file, ".arrow") || continue
                cp(
                    joinpath(directory, file),
                    joinpath(tables, _table_name(file) * ".arrow"),
                )
            end
            _write_summary(joinpath(output_root, id))
        end
    end
end

# A text summary beside the binary tables, so a diff shows which tables changed shape.
function _write_summary(case_root)
    summary = Dict{String,Any}()
    for (table, path) in _tables(joinpath(case_root, "tables"))
        df = _read(path)
        key =
            startswith(table, "static__") ? [first(names(df))] :
            setdiff(names(df), ["id", "value"])
        summary[table] = Dict(
            "rows" => nrow(df),
            "columns" => ncol(df),
            "column_names" => names(df),
            "key_columns" => key,
            "arrow_eltypes" => string.(eltype.(eachcol(df))),
        )
    end
    open(
        io -> TOML.print(io, Dict("tables" => summary); sorted = true),
        joinpath(case_root, "baseline.toml"),
        "w",
    )
end

const _ID_TABLES = Dict(
    "id_gen" => "static__gen",
    "id_ess" => "static__ess",
    "id_dem" => "static__dem",
    "id_lin" => "static__line",
    "id_der" => "static__der",
    "id_bus" => "static__bus",
)

_read(path) = DataFrame(Arrow.Table(path); copycols = true)
_tables(root) =
    isdir(root) ?
    Dict(
        replace(f, ".arrow" => "") => joinpath(root, f) for
        f in readdir(root) if endswith(f, ".arrow")
    ) : Dict{String,String}()

# Rows are matched by asset label: the name, plus the alias where names repeat (parallel
# lines such as the two `NNSW->SQ` links share a name).
function _labels(df)
    counts = Dict{String,Int}()
    for name in df.name
        counts[string(name)] = get(counts, string(name), 0) + 1
    end
    labels = [
        counts[string(r.name)] == 1 ? string(r.name) : "$(r.name) ($(r.alias))" for
        r in eachrow(df)
    ]
    allunique(labels) || error("Assets share both name and alias: $(labels).")
    return labels
end

function _asset_names(paths)
    names_by_column = Dict{String,Dict{Int,String}}()
    for (column, table) in _ID_TABLES
        haskey(paths, table) || continue
        df = _read(paths[table])
        names_by_column[column] = Dict(zip(Int.(df[!, column]), _labels(df)))
    end
    return names_by_column
end

# Replace asset ids with names and drop schedule row ids, so renumbering alone is no difference.
function _by_name(table, asset_names, own)
    table = copy(table)
    isempty(own) || (table.name = _labels(table))
    for column in names(table)
        column != own && haskey(asset_names, column) || continue
        table[!, column] = [
            ismissing(v) ? missing : get(asset_names[column], Int(v), "id $(v)") for
            v in table[!, column]
        ]
    end
    return select(table, Not(intersect(names(table), ["id", own])))
end

"""Print every difference between two baseline table folders and return how many tables differ."""
function compare(expected_root, actual_root)
    expected, actual = _tables(expected_root), _tables(actual_root)
    differences = 0
    for table in sort(collect(symdiff(keys(expected), keys(actual))))
        println(haskey(expected, table) ? "  MISSING " : "  NEW ", table)
        differences += 1
    end
    expected_names, actual_names = _asset_names(expected), _asset_names(actual)
    for table in sort(collect(intersect(keys(expected), keys(actual))))
        before, after = _read(expected[table]), _read(actual[table])
        # Check column types before ids become names, so id column types are compared too.
        if names(before) != names(after) ||
           eltype.(eachcol(before)) != eltype.(eachcol(after))
            println("  SCHEMA ", table)
            for column in union(names(before), names(after))
                a = column in names(before) ? eltype(before[!, column]) : "absent"
                b = column in names(after) ? eltype(after[!, column]) : "absent"
                a == b || println("    ", column, ": ", a, " -> ", b)
            end
            differences += 1
            shared = intersect(names(before), names(after))
            before, after = before[:, shared], after[:, shared]
        end
        own =
            startswith(table, "static__") ?
            something(findfirst(==(table), _ID_TABLES), "") : ""
        before, after =
            _by_name(before, expected_names, own), _by_name(after, actual_names, own)
        keys_ = isempty(own) ? setdiff(names(before), ["value"]) : ["name"]
        isequal(sort(before, keys_), sort(after, keys_)) && continue
        differences += 1
        joined = outerjoin(before, after; on = keys_, makeunique = true, source = :side)
        removed = joined[joined.side .== "left_only", keys_]
        added = joined[joined.side .== "right_only", keys_]
        println(
            "  DIFF ",
            table,
            ": rows $(nrow(before)) -> $(nrow(after)), ",
            "removed $(nrow(removed)), added $(nrow(added))",
        )
        isempty(removed) ||
            println("    removed, e.g. ", first(Tuple.(eachrow(removed)), 3))
        isempty(added) || println("    added, e.g. ", first(Tuple.(eachrow(added)), 3))
        both = joined[joined.side .== "both", :]
        for column in setdiff(names(before), keys_)
            column * "_1" in names(both) || continue
            changed = both[.!isequal.(both[!, column], both[!, column*"_1"]), :]
            isempty(changed) && continue
            println(
                "    $(column) changed in $(nrow(changed)) rows for ",
                sort(unique(string.(changed[!, first(keys_)])))[1:min(end, 20)],
            )
        end
    end
    return differences
end

function _compare_cases(expected_root, actual_root)
    cases = sort(collect(union(readdir(expected_root), readdir(actual_root))))
    return sum(cases) do id
        println("== ", id)
        compare(joinpath(expected_root, id, "tables"), joinpath(actual_root, id, "tables"))
    end
end

function main(args = ARGS)
    command = isempty(args) ? "" : first(args)
    if command == "slice" && length(args) == 2
        slice(args[2])
    elseif command == "capture" && length(args) == 1
        isdir(BASELINE) && rm(BASELINE; recursive = true)
        build_cases(BASELINE)
    elseif command == "check" && length(args) == 1 ||
           command == "compare" && length(args) == 3
        differences = if command == "compare"
            _compare_cases(args[2], args[3])
        else
            mktempdir() do output_root
                build_cases(output_root)
                _compare_cases(BASELINE, output_root)
            end
        end
        println(differences == 0 ? "No differences." : "$(differences) tables differ.")
        exit(differences == 0 ? 0 : 1)
    else
        println(
            stderr,
            "Usage: audit_pipeline_regression_2024.jl " *
            "slice <released-2024-root> | capture | check | compare <baselines-a> <baselines-b>",
        )
        exit(2)
    end
end

if abspath(PROGRAM_FILE) == @__FILE__
    main()
end
