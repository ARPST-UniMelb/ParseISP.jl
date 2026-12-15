#!/usr/bin/env julia

# Maintainer-facing released-source 2026 ISP builder audit.
# This script requires an already-populated local source tree and never invokes
# AEMO downloaders. Every builder call below explicitly disables downloading.
#
# Trace formats default to Parquet-only, matching a disk-constrained machine
# that has already deleted the raw zip/csv formats after caching. Pass
# --trace-formats zip,csv,parquet (or any subset) on a machine with room to
# keep the raw formats too.

using DataFrames
using ParseISP
using Arrow, CSV, Dates

const DEFAULT_DATA_ROOT = joinpath(@__DIR__, "..", "data", "ISP26", "pisp-downloads")
# Parquet-only by default: a maintainer machine may have deliberately deleted
# the raw zip/csv trace formats after caching to Parquet to save disk space.
# Pass --trace-formats to request more (e.g. a cloud VM with room to spare).
const DEFAULT_TRACE_FORMATS = [:parquet]
const REQUIRED_INPUT_FILES = [
    "2026-isp-inputs-and-assumptions-workbook.xlsm",
    "2024-isp-inputs-and-assumptions-workbook.xlsx",
    "2019-input-and-assumptions-workbook-v1-3-dec-19.xlsx",
    "aemo-2025-iasr-ev-workbook.xlsx",
]
const REQUIRED_INPUT_DIRECTORIES = ["2026 ISP Model", "Traces"]
# Each weather-year trace is satisfied by either the raw per-station CSV
# directory or the converted Parquet cache file of the same name; a local
# checkout may have removed the raw directory once the cache was built.
const REQUIRED_TRACE_YEAR_DIRECTORIES = ["Traces/solar_2017", "Traces/wind_2017"]
const EXPECTED_STATIC_TABLES = Set([
    "Bus",
    "Demand",
    "DER",
    "ESS",
    "EVVPP",
    "Generator",
    "Line",
    "GasPipeline",
    "GasProcessing",
    "GasStorage",
    "GasBasin",
    "GasOfftake",
])

function table_inventory(root)
    return Set(name for name in readdir(root) if isfile(joinpath(root, name)))
end
const EXPECTED_SCHEDULE_TABLES = Set([
    "Demand_load_poe10_sched",
    "Demand_load_modelling_poe10_sched",
    "Demand_icl_poe10_sched",
    "DataCentre_energy_sched",
    "DER_pred_sched",
    "ESS_emax_sched",
    "ESS_capacity_sched",
    "ESS_inflow_sched",
    "ESS_lmax_sched",
    "ESS_n_sched",
    "ESS_pmax_sched",
    "EVVPP_energy_sched",
    "EVVPP_load_poe10_sched",
    "EVVPP_lmax_sched",
    "Generator_n_sched",
    "Generator_capacity_sched",
    "Generator_inflow_sched",
    "Generator_pmax_sched",
    "Line_fwcap_sched",
    "Line_rvcap_sched",
    "GasOfftake_limit_sched",
])

function require(condition::Bool, message::AbstractString)
    condition || error(message)
end

const CLI_USAGE =
    "usage: julia --project=. scripts/audit_pipeline_regression_2026.jl " *
    "[--data-root PATH] [--trace-formats zip,csv,parquet] " *
    "[--format arrow|csv] [--reference-root PATH] [--features true|false]"

function parse_cli_args(args::Vector{String})
    data_root = abspath(DEFAULT_DATA_ROOT)
    trace_formats = copy(DEFAULT_TRACE_FORMATS)
    format = :arrow
    reference_root = nothing
    features = false
    iseven(length(args)) || error(CLI_USAGE)
    for pair in Iterators.partition(args, 2)
        flag, value = pair
        if flag == "--data-root"
            data_root = abspath(value)
        elseif flag == "--trace-formats"
            trace_formats = Symbol.(split(value, ","))
        elseif flag == "--format"
            format = Symbol(value)
            format in (:arrow, :csv) || error(CLI_USAGE)
        elseif flag == "--reference-root"
            reference_root = abspath(value)
        elseif flag == "--features"
            features = parse(Bool, value)
        else
            error(CLI_USAGE)
        end
    end
    return (; data_root, trace_formats, format, reference_root, features)
end

function require_local_source_tree(root::AbstractString)
    root = abspath(root)
    isdir(root) || error("local 2026 ISP source root does not exist: $(relpath(root))")
    missing_files =
        [relative for relative in REQUIRED_INPUT_FILES if !isfile(joinpath(root, relative))]
    isempty(missing_files) || error(
        "local 2026 ISP source root is missing required files: " *
        join(missing_files, ", "),
    )
    missing_directories = [
        relative for
        relative in REQUIRED_INPUT_DIRECTORIES if !isdir(joinpath(root, relative))
    ]
    missing_trace_years = [
        relative for relative in REQUIRED_TRACE_YEAR_DIRECTORIES if
        !isdir(joinpath(root, relative)) &&
            !isfile(joinpath(root, "$(relative).parquet"))
    ]
    append!(missing_directories, missing_trace_years)
    isempty(missing_directories) || error(
        "local 2026 ISP source root is missing required directories: " *
        join(missing_directories, ", "),
    )
    return root
end

function capture_error(call)
    try
        call()
        return nothing, ""
    catch error
        return error, sprint(showerror, error)
    end
end

function read_audit_output(root, tag; format)
    # CSV writes an empty string, or an empty list, as an empty field, which reads back as
    # missing unless the schema says the column is a non-null string. List entries are
    # joined by `;`.
    function read_table(path, template)
        format == :arrow && return DataFrame(Arrow.Table(path))
        types = Dict(
            name => (eltype(column) <: AbstractVector ? String : eltype(column)) for
            (name, column) in pairs(eachcol(template))
        )
        table = CSV.read(path, DataFrame; types, strict = true, validate = false)
        for (name, type) in types
            declared = eltype(template[!, name])
            if declared <: AbstractVector
                item = eltype(declared)
                table[!, name] = declared[
                    item[
                        item === String ? String(entry) : parse(item, entry) for
                        entry in split(coalesce(value, ""), ";"; keepempty = false)
                    ] for value in table[!, name]
                ]
                continue
            end
            type === String &&
                hasproperty(table, name) &&
                (table[!, name] = coalesce.(table[!, name], ""))
        end
        return table
    end
    ts = ParseISP.ParseISPtimeStatic()
    for field in fieldnames(typeof(ts))
        path = joinpath(root, "$(ParseISP.alt_names[field]).$format")
        setfield!(ts, field, read_table(path, getfield(ts, field)))
    end
    tv = ParseISP.ParseISPtimeVarying()
    directory = joinpath(root, "ODP", "ref2017", "schedule-$tag")
    for field in fieldnames(typeof(tv))
        path = joinpath(directory, "$(ParseISP._output_filename(field, 10)).$format")
        setfield!(tv, field, read_table(path, getfield(tv, field)))
    end
    return (; ts, tv)
end

function audit_full_builder(
    root::AbstractString;
    add_trace_formats::AbstractVector{Symbol} = DEFAULT_TRACE_FORMATS,
    format::Symbol = :arrow,
    reference_root = nothing,
    features::Bool = false,
)
    output_root = mktempdir()
    try
        println("CASE annual-2030 cold; format=", format)
        flush(stdout)
        cold = @timed ParseISP.build_ISP26_datasets(
            downloadpath = root,
            poe = [10],
            reftrace = [2017],
            years = [2030],
            download_from_AEMO = false,
            add_trace_formats = add_trace_formats,
            output_root = output_root,
            write_csv = format == :csv,
            write_arrow = format == :arrow,
            remove_trace_formats = Symbol[],
            scenarios = [1, 2, 3],
        )
        result = read_audit_output(output_root, 2030; format)
        println("COLD_SECONDS ", cold.time)
        gen_schedule = result.tv.gen_pmax
        utility_ids = Set(
            result.ts.gen.id_gen[startswith.(
                String.(result.ts.gen.name),
                "LSPV_",
            ) .| startswith.(String.(result.ts.gen.name), "WIND_"),],
        )
        rooftop_ids =
            Set(result.ts.gen.id_gen[startswith.(String.(result.ts.gen.name), "RTPV_"),])
        utility_rows = gen_schedule[in.(gen_schedule.id_gen, Ref(utility_ids)), :]
        rooftop_rows = gen_schedule[in.(gen_schedule.id_gen, Ref(rooftop_ids)), :]
        static_generator_ids = Set(result.ts.gen.id_gen)
        require(
            ParseISP.validate_isp2026_static(result.ts) === nothing,
            "full builder static output failed validation",
        )
        require(!isempty(utility_ids), "full builder produced no utility generators")
        require(
            any(startswith.(String.(result.ts.gen.name), "LSPV_")),
            "full builder produced no LSPV aggregate",
        )
        require(
            any(startswith.(String.(result.ts.gen.name), "WIND_")),
            "full builder produced no WIND aggregate",
        )
        require(!isempty(rooftop_ids), "full builder produced no rooftop generators")
        require(!isempty(utility_rows), "full builder produced no utility schedule rows")
        require(
            Set(utility_rows.scenario) == Set([1, 2, 3]),
            "full builder utility schedule missed a Core scenario",
        )
        require(!isempty(rooftop_rows), "full builder produced no rooftop schedule rows")
        require(
            all(id -> id in static_generator_ids, gen_schedule.id_gen),
            "full builder schedule references an unknown generator",
        )
        require(
            Set(utility_rows.id_gen) == utility_ids,
            "full builder omitted a utility generator from the schedule",
        )
        require(
            Set(rooftop_rows.id_gen) == rooftop_ids,
            "full builder omitted a rooftop generator from the schedule",
        )
        require(
            length(
                unique(
                    (row.id_gen, row.scenario, row.date) for row in eachrow(gen_schedule)
                ),
            ) == nrow(gen_schedule),
            "full builder produced duplicate generator schedule identities",
        )
        require(
            all(value -> value isa Real && isfinite(value), gen_schedule.value),
            "full builder produced non-finite generator schedule values",
        )

        require(
            table_inventory(output_root) ==
            Set("$name.$format" for name in EXPECTED_STATIC_TABLES),
            "full builder static inventory changed",
        )
        schedule_root = joinpath(output_root, "ODP", "ref2017", "schedule-2030")
        require(
            table_inventory(schedule_root) ==
            Set("$name.$format" for name in EXPECTED_SCHEDULE_TABLES),
            "full builder schedule inventory changed",
        )
        other = format == :arrow ? ".csv" : ".arrow"
        require(
            !any(name -> endswith(name, other), table_inventory(schedule_root)),
            "full builder wrote a disabled output format",
        )
        reference_root === nothing || compare_reference_outputs(output_root, reference_root)

        println("CASE annual-2030 warm")
        flush(stdout)
        warm = @timed ParseISP.build_ISP26_datasets(
            downloadpath = root,
            poe = [10],
            reftrace = [2017],
            years = [2030],
            download_from_AEMO = false,
            add_trace_formats = add_trace_formats,
            output_root = output_root,
            write_csv = format == :csv,
            write_arrow = format == :arrow,
            remove_trace_formats = Symbol[],
            scenarios = [1, 2, 3],
        )
        println("WARM_SECONDS ", warm.time)
        warm_result = read_audit_output(output_root, 2030; format)
        for field in fieldnames(ParseISP.ParseISPtimeStatic)
            require(
                isequal(getfield(warm_result.ts, field), getfield(result.ts, field)),
                "repeat full builder changed static $field",
            )
        end
        for field in fieldnames(ParseISP.ParseISPtimeVarying)
            require(
                isequal(getfield(warm_result.tv, field), getfield(result.tv, field)),
                "repeat full builder changed $field",
            )
        end
        require(
            table_inventory(output_root) ==
            Set("$name.$format" for name in EXPECTED_STATIC_TABLES),
            "repeat full builder changed the static inventory",
        )
        require(
            table_inventory(schedule_root) ==
            Set("$name.$format" for name in EXPECTED_SCHEDULE_TABLES),
            "repeat full builder changed the schedule inventory",
        )

        failed_output_root = mktempdir()
        try
            error, message = capture_error(
                () -> ParseISP.build_ISP26_datasets(
                    downloadpath = root,
                    poe = [10],
                    reftrace = [2017],
                    years = [2030, 2025],
                    download_from_AEMO = false,
                    add_trace_formats = add_trace_formats,
                    output_root = failed_output_root,
                    write_csv = format == :csv,
                    write_arrow = format == :arrow,
                    scenarios = [2],
                ),
            )
            require(
                error isa ArgumentError,
                "unavailable-year builder failure had the wrong exception type",
            )
            require(
                occursin("2025", message),
                "unavailable-year builder failure omitted the requested year",
            )
            require(
                isempty(readdir(failed_output_root)),
                "failed builder left a partial output directory",
            )
        finally
            rm(failed_output_root; recursive = true, force = true)
        end
        features && audit_range_features(root, result; add_trace_formats, format)
    finally
        rm(output_root; recursive = true, force = true)
    end
    return nothing
end

function compare_reference_outputs(candidate, reference)
    files(root) = Set(
        replace(relpath(joinpath(dir, file), root), '\\' => '/') for
        (dir, _, names) in walkdir(root) for file in names if endswith(file, ".arrow")
    )
    require(isdir(reference), "reference output directory is missing")
    candidate_files, reference_files = files(candidate), files(reference)
    gas_files =
        Set("$stem.arrow" for stem in EXPECTED_STATIC_TABLES if startswith(stem, "Gas"))
    union!(
        gas_files,
        filter(file -> endswith(file, "/GasOfftake_limit_sched.arrow"), candidate_files),
    )
    expected_files = union(reference_files, gas_files)
    require(candidate_files == expected_files, "reference Arrow inventory differs")
    for file in sort!(collect(reference_files))
        expected = DataFrame(Arrow.Table(joinpath(reference, file)))
        actual = DataFrame(Arrow.Table(joinpath(candidate, file)))
        require(names(actual) == names(expected), "reference columns differ: $file")
        require(
            eltype.(eachcol(actual)) == eltype.(eachcol(expected)),
            "reference types differ: $file",
        )
        require(isequal(actual, expected), "reference values differ: $file")
    end
    println(
        "REFERENCE_PASS ",
        length(reference_files),
        " identical Arrow tables; added gas tables=",
        length(setdiff(candidate_files, reference_files)),
    )
end

function schedule_histories(table, foreign_key)
    result = Dict()
    for rows in groupby(table, [foreign_key, :scenario])
        sorted = sort(rows, :date)
        require(allunique(sorted.date), "duplicate schedule timestamp")
        result[(Int(first(sorted[!, foreign_key])), Int(first(sorted.scenario)))] =
            (sorted.date, sorted.value)
    end
    return result
end

function history_value(histories, key, date, defaults)
    dates, values = get(histories, key, (DateTime[], Float64[]))
    index = searchsortedlast(dates, date)
    return index == 0 ? get(defaults, key[1], 0.0) : values[index]
end

function compare_hourly_range(annual, ranged)
    defaults = (
        dem_load = (:dem, :load_),
        dem_load_modelling = (:dem, :load_),
        dem_icl = (:dem, nothing),
        gen_n = (:gen, :n),
        gen_capacity = (:gen, :capacity),
        gen_pmax = (:gen, :pmax),
        gen_inflow = (:gen, nothing),
        ess_n = (:ess, :n),
        ess_capacity = (:ess, :capacity),
        ess_pmax = (:ess, :pmax),
        ess_lmax = (:ess, :lmax),
        ess_emax = (:ess, :emax),
        ess_inflow = (:ess, nothing),
        line_fwcap = (:line, :fwcap),
        line_rvcap = (:line, :rvcap),
        der_pred = (:der, nothing),
        evvpp_load = (:evvpp, nothing),
        evvpp_energy = (:evvpp, :energy),
        evvpp_lmax = (:evvpp, :lmax),
        data_centre_energy = (nothing, nothing),
        gas_offtake_limit = (nothing, nothing),
    )
    annual_tv = annual.tv
    ranged_tv = ranged.tv
    start = minimum(ranged_tv.dem_load.date)
    finish = min(maximum(ranged_tv.dem_load.date), DateTime(2030, 12, 31, 23))
    scenarios = unique(ranged_tv.dem_load.scenario)
    power_profiles = (
        :dem_load,
        :dem_load_modelling,
        :dem_icl,
        :evvpp_load,
        :gen_pmax,
        :gen_inflow,
        :ess_inflow,
        :der_pred,
    )
    ev_ids = Set(Int(row.id_der) for row in eachrow(annual.ts.der) if row.tech == "EV")
    for field in fieldnames(ParseISP.ParseISPtimeVarying)
        expected = getfield(annual_tv, field)
        actual = getfield(ranged_tv, field)
        foreign_key =
            Symbol(only(setdiff(names(actual), ["id", "scenario", "date", "value"])))
        static_field, value_field = getproperty(defaults, field)
        static = static_field === nothing ? nothing : getfield(annual.ts, static_field)
        initial =
            value_field === nothing ? Dict{Int,Float64}() :
            Dict(
                Int(row[foreign_key]) => Float64(row[value_field]) for
                row in eachrow(static)
            )
        expected_histories = schedule_histories(expected, foreign_key)
        actual_histories = schedule_histories(actual, foreign_key)
        keys_to_check = union(Set(keys(expected_histories)), Set(keys(actual_histories)))
        for key in keys_to_check, date = start:Hour(1):finish
            key[2] in scenarios || continue
            value = history_value(expected_histories, key, date, initial)
            if field in power_profiles
                value =
                    (
                        value +
                        history_value(expected_histories, key, date + Minute(30), initial)
                    ) / 2
            end
            observed = history_value(actual_histories, key, date, initial)
            # Both outputs round EV MW to three decimals, so their difference is bounded by 0.001 MW.
            rounding_bound = field == :der_pred && key[1] in ev_ids ? 10.0^-3 : 0.0
            isapprox(value, observed; rtol = 32eps(Float64), atol = rounding_bound) ||
                error("hourly range differs: $field $key $date; $value versus $observed")
        end
    end
    println("RANGE_EQUIVALENCE_PASS 2030 overlap, all schedule tables")
end

function audit_range_features(root, annual; add_trace_formats, format)
    println("CASE source-inflow annual-2030 reference")
    flush(stdout)
    mktempdir() do output
        # Hydro netting for reference years other than 5000 depends on the window.
        # Compare source rates here; the cold/warm builds retain default netting.
        source_output = joinpath(output, "source-annual")
        ParseISP.build_ISP26_datasets(
            downloadpath = root,
            scenarios = [1, 2, 3],
            reftrace = [2017],
            poe = [10],
            years = [2030],
            net_negative_hydro_inflow = false,
            output_root = source_output,
            download_from_AEMO = false,
            add_trace_formats = add_trace_formats,
            remove_trace_formats = Symbol[],
            save_auxiliary_csv = false,
            write_csv = format == :csv,
            write_arrow = format == :arrow,
        )
        source_annual = read_audit_output(source_output, 2030; format)
        range_output = joinpath(output, "source-range")
        println("CASE source-inflow multi-year-60; references=2017,5000; POEs=10,50")
        flush(stdout)
        ParseISP.build_ISP26_datasets(
            downloadpath = root,
            scenarios = [1, 2, 3],
            reftrace = [2017, 5000],
            poe = [10, 50],
            drange = [(Date(2030, 6, 30), Date(2031, 7, 1))],
            tstep = 60,
            net_negative_hydro_inflow = false,
            output_root = range_output,
            download_from_AEMO = false,
            add_trace_formats = add_trace_formats,
            remove_trace_formats = Symbol[],
            save_auxiliary_csv = false,
            write_csv = format == :csv,
            write_arrow = format == :arrow,
        )
        tag = "30062030-01072031"
        leaf = read_audit_output(range_output, tag; format)
        for field in fieldnames(ParseISP.ParseISPtimeStatic)
            require(
                isequal(getfield(leaf.ts, field), getfield(annual.ts, field)),
                "range changed the static catalogue: $field",
            )
        end
        compare_hourly_range(source_annual, leaf)
        for reference in (2017, 5000), poe in (10, 50)
            path = joinpath(
                range_output,
                "ODP",
                "ref$reference",
                "schedule-$tag",
                "Demand_load_poe$(poe)_sched.$format",
            )
            demand =
                format == :arrow ? DataFrame(Arrow.Table(path)) : CSV.read(path, DataFrame)
            require(Set(demand.scenario) == Set([1, 2, 3]), "range omitted a scenario")
            require(!isempty(demand), "range wrote no selected demand")
            require(
                minimum(demand.date) == DateTime(2030, 6, 30),
                "range omitted the first demand interval",
            )
            require(
                maximum(demand.date) == DateTime(2031, 7, 1, 23),
                "range omitted the final demand interval",
            )
        end
    end
end

function main(args::Vector{String} = ARGS)
    options = parse_cli_args(args)
    root = require_local_source_tree(options.data_root)
    before = Set(
        joinpath(dir, file) for (dir, _, files) in walkdir(root) for
        file in files if endswith(lowercase(file), ".csv")
    )
    audit_full_builder(
        root;
        add_trace_formats = options.trace_formats,
        format = options.format,
        reference_root = options.reference_root,
        features = options.features,
    )
    after = Set(
        joinpath(dir, file) for (dir, _, files) in walkdir(root) for
        file in files if endswith(lowercase(file), ".csv")
    )
    require(isempty(setdiff(after, before)), "audit created source CSV files")
    println("2026 ISP local full-builder audit passed.")
    return nothing
end

if abspath(PROGRAM_FILE) == @__FILE__
    main()
end
