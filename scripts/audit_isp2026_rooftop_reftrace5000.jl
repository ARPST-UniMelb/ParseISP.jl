using CSV
using DataFrames
using Dates
using Parquet2
using ParseISP
using Statistics

const HALF_HOUR_COLUMNS = Symbol.(lpad.(string.(1:48), 2, '0'))
const TARGET_YEARS = collect(2026:2050)
const SCENARIOS = collect(1:3)
const POE = 10
const CANDIDATE_REFERENCE_YEARS = collect(2011:2025)
const FINGERPRINT_MINIMUM_DIFFERENCE = 1.0

function usage_error(message = nothing)
    message === nothing || println(stderr, message)
    println(
        stderr,
        "usage: julia --project=. scripts/audit_isp2026_rooftop_reftrace5000.jl <data-root> <output-root>",
    )
    error("invalid arguments")
end

length(ARGS) == 2 || usage_error()
const DATA_ROOT = abspath(ARGS[1])
const OUTPUT_ROOT = abspath(ARGS[2])

isdir(DATA_ROOT) || error("2026 ISP data root does not exist: $(DATA_ROOT)")
mkpath(OUTPUT_ROOT)

cache_path(year, scenario) = joinpath(
    DATA_ROOT,
    "Traces",
    "refyear5000",
    "rooftop_pv_scenario$(scenario)_poe$(POE)_$(year).parquet",
)

trace_identity(row) = "$(row.subregion)/$(row.area)/POE$(row.poe)"

trace_date(row) = Date(Int(row.Year), Int(row.Month), Int(row.Day))

function require_cache_files()
    missing = [
        cache_path(year, scenario) for scenario in SCENARIOS for
        year in TARGET_YEARS if !isfile(cache_path(year, scenario))
    ]
    isempty(missing) || error(
        "missing $(length(missing)) RTPV RefYear5000 cache files; finish the cache " *
        "generation first. First missing file: $(first(missing))",
    )
end

function read_cache(year, scenario)
    path = cache_path(year, scenario)
    table = DataFrame(Parquet2.Dataset(path))
    isempty(table) && error("RTPV cache is empty: $(path)")
    return table
end

function read_official_rooftop(scenario)
    scenario_name = ParseISP.isp2026_scenario_label(scenario)
    paths = ParseISP._isp2026_model_trace_discover(
        DATA_ROOT,
        :distributed_pv_demand_trace,
        scenario_name;
        reference_year = 5000,
    )
    isempty(paths) &&
        error("no official RTPV RefYear5000 files found for scenario $(scenario)")
    tables = DataFrame[]
    for path in paths
        push!(
            tables,
            ParseISP._read_isp2026_halfhour_trace(
                path,
                :distributed_pv_demand_trace,
                scenario,
                ParseISP._isp2026_rooftop_trace_metadata(path),
            ),
        )
    end
    return vcat(tables...)
end

function read_historical_rooftop(
    reference_year,
    scenario;
    target_years = TARGET_YEARS,
    datasets = nothing,
)
    datasets === nothing && return ParseISP.read_isp2026_distributed_pv_demand_traces(
        DATA_ROOT,
        scenario;
        reference_year,
        poe = POE,
        target_years,
    )
    return ParseISP._read_isp2026_halfhour_family(
        DATA_ROOT,
        scenario,
        :distributed_pv_demand_trace,
        ParseISP._isp2026_rooftop_trace_metadata;
        reference_year,
        poe = POE,
        target_years,
        read_context = (datasets = datasets, source_groups = Dict{String,Any}()),
    )
end

function keyed_rows(table; date_filter = _ -> true)
    rows = Dict{Tuple{String,Date},DataFrameRow}()
    for row in eachrow(table)
        date = trace_date(row)
        date_filter(date) || continue
        key = (trace_identity(row), date)
        haskey(rows, key) && error("duplicate RTPV identity/date key: $(key)")
        rows[key] = row
    end
    return rows
end

function compare_rows(generated_rows, oracle_rows; date_filter = _ -> true)
    shared_keys = sort!(
        filter(
            key -> date_filter(last(key)),
            collect(intersect(Set(keys(generated_rows)), Set(keys(oracle_rows)))),
        ),
    )
    compared_values = 0
    missing_values = 0
    sum_absolute_difference = 0.0
    maximum_difference = -Inf
    maximum_key = nothing
    maximum_interval = nothing
    maximum_generated = nothing
    maximum_oracle = nothing

    for key in shared_keys
        generated = generated_rows[key]
        oracle = oracle_rows[key]
        for column in HALF_HOUR_COLUMNS
            generated_value = generated[column]
            oracle_value = oracle[column]
            if generated_value === missing || oracle_value === missing
                missing_values += 1
                continue
            end
            difference = abs(Float64(generated_value) - Float64(oracle_value))
            compared_values += 1
            sum_absolute_difference += difference
            if difference > maximum_difference
                maximum_difference = difference
                maximum_key = key
                maximum_interval = column
                maximum_generated = generated_value
                maximum_oracle = oracle_value
            end
        end
    end

    return (
        compared_rows = length(shared_keys),
        compared_values,
        missing_values,
        maximum_difference = compared_values == 0 ? missing : maximum_difference,
        mean_absolute_difference = compared_values == 0 ? missing :
                                   sum_absolute_difference / compared_values,
        exact = compared_values > 0 && maximum_difference == 0.0,
        maximum_identity = maximum_key === nothing ? missing : first(maximum_key),
        maximum_date = maximum_key === nothing ? missing : last(maximum_key),
        maximum_interval = maximum_interval === nothing ? missing :
                           String(maximum_interval),
        maximum_generated = maximum_generated === nothing ? missing : maximum_generated,
        maximum_oracle = maximum_oracle === nothing ? missing : maximum_oracle,
    )
end

function source_years_for(table, date_filter)
    hasproperty(table, :source_reference_year) || return ""
    values = sort!(
        unique(
            Int(row.source_reference_year) for
            row in eachrow(table) if date_filter(trace_date(row))
        ),
    )
    return join(values, ",")
end

function write_comparison_rows!(rows, generated, official, scenario, target_year, block)
    date_filter =
        block == "calendar" ? date -> Dates.year(date) == target_year :
        block == "H1" ? date -> Dates.year(date) == target_year && month(date) <= 6 :
        date -> Dates.year(date) == target_year && month(date) >= 7
    metrics =
        compare_rows(keyed_rows(generated; date_filter), keyed_rows(official; date_filter))
    push!(
        rows,
        merge(
            (
                scenario,
                calendar_year = target_year,
                block,
                planning_block = block == "calendar" ? "calendar $(target_year)" :
                                 block_label(target_year, block),
                generated_source_years = source_years_for(generated, date_filter),
            ),
            metrics,
        ),
    )
end

function boundary_rows(table, boundary_date)
    before = keyed_rows(table; date_filter = date -> date == boundary_date - Day(1))
    after = keyed_rows(table; date_filter = date -> date == boundary_date)
    before_by_identity = Dict(first(key) => row for (key, row) in before)
    after_by_identity = Dict(first(key) => row for (key, row) in after)
    identities_to_compare = sort!(
        collect(intersect(Set(keys(before_by_identity)), Set(keys(after_by_identity)))),
    )
    compared_values = 0
    sum_absolute_change = 0.0
    sum_signed_change = 0.0
    maximum_change = -Inf
    for identity in identities_to_compare
        before_row = before_by_identity[identity]
        after_row = after_by_identity[identity]
        for column in HALF_HOUR_COLUMNS
            before_value = before_row[column]
            after_value = after_row[column]
            if before_value === missing || after_value === missing
                continue
            end
            change = Float64(after_value) - Float64(before_value)
            compared_values += 1
            sum_absolute_change += abs(change)
            sum_signed_change += change
            maximum_change = max(maximum_change, abs(change))
        end
    end
    return (
        compared_rows = length(identities_to_compare),
        compared_values,
        mean_absolute_change = compared_values == 0 ? missing :
                               sum_absolute_change / compared_values,
        mean_signed_change = compared_values == 0 ? missing :
                             sum_signed_change / compared_values,
        maximum_absolute_change = compared_values == 0 ? missing : maximum_change,
    )
end

function block_label(year, half)
    start_year = half == "H1" ? year - 1 : year
    period = half == "H1" ? "Jan-Jun $(year)" : "Jul-Dec $(year)"
    return "FY$(start_year)-$(mod(start_year + 1, 100)): $(period)"
end

require_cache_files()

comparison_rows = NamedTuple[]
fingerprint_rows = NamedTuple[]
boundary_results = NamedTuple[]

for scenario in SCENARIOS
    println("Reading official RTPV RefYear5000 files for scenario $(scenario)...")
    official = read_official_rooftop(scenario)
    generated_by_year = Dict(year => read_cache(year, scenario) for year in TARGET_YEARS)
    generated = vcat([generated_by_year[year] for year in TARGET_YEARS]...)

    for target_year in TARGET_YEARS
        for block in ("calendar", "H1", "H2")
            write_comparison_rows!(
                comparison_rows,
                generated_by_year[target_year],
                official,
                scenario,
                target_year,
                block,
            )
        end
    end

    for boundary_year in TARGET_YEARS
        boundary_date = Date(boundary_year, 7, 1)
        for (label, table) in
            (("ParseISP_generated", generated), ("AEMO_official", official))
            push!(
                boundary_results,
                merge(
                    (scenario, boundary_year, boundary_date, trace = label),
                    boundary_rows(table, boundary_date),
                ),
            )
        end
    end

end

comparison_table = DataFrame(comparison_rows)
boundary_table = DataFrame(boundary_results)

CSV.write(joinpath(OUTPUT_ROOT, "rtpv_reftrace5000_comparison.csv"), comparison_table)
CSV.write(joinpath(OUTPUT_ROOT, "rtpv_reftrace5000_boundary_jumps.csv"), boundary_table)

for scenario in SCENARIOS
    discrepant_blocks = filter(
        row ->
            row.scenario == scenario &&
            row.block != "calendar" &&
            row.compared_values > 0 &&
            row.maximum_difference > FINGERPRINT_MINIMUM_DIFFERENCE,
        comparison_table,
    )
    isempty(discrepant_blocks) && continue
    mismatch_years = sort!(unique(Int.(discrepant_blocks.calendar_year)))
    println(
        "Fingerprinting historical RTPV sources for scenario $(scenario) across " *
        "$(nrow(discrepant_blocks)) discrepant half-years ($(mismatch_years))...",
    )
    official = read_official_rooftop(scenario)
    official_rows = keyed_rows(official)
    historical_datasets = Dict{String,Parquet2.Dataset}()
    for reference_year in CANDIDATE_REFERENCE_YEARS
        println("  candidate RefYear$(reference_year)")
        historical = read_historical_rooftop(
            reference_year,
            scenario;
            target_years = mismatch_years,
            datasets = historical_datasets,
        )
        historical_rows = keyed_rows(historical)
        for block_row in eachrow(discrepant_blocks)
            target_year = Int(block_row.calendar_year)
            half = String(block_row.block)
            date_filter =
                half == "H1" ? date -> Dates.year(date) == target_year && month(date) <= 6 :
                date -> Dates.year(date) == target_year && month(date) >= 7
            metrics = compare_rows(historical_rows, official_rows; date_filter)
            push!(
                fingerprint_rows,
                merge(
                    (
                        scenario,
                        calendar_year = target_year,
                        planning_block = block_label(target_year, half),
                        half,
                        candidate_reference_year = reference_year,
                    ),
                    metrics,
                ),
            )
        end
    end
end

fingerprint_table =
    isempty(fingerprint_rows) ?
    DataFrame(
        scenario = Int[],
        calendar_year = Int[],
        planning_block = String[],
        half = String[],
        candidate_reference_year = Int[],
        compared_rows = Int[],
        compared_values = Int[],
        missing_values = Int[],
        maximum_difference = Union{Missing,Float64}[],
        mean_absolute_difference = Union{Missing,Float64}[],
        exact = Bool[],
        maximum_identity = Union{Missing,String}[],
        maximum_date = Union{Missing,Date}[],
        maximum_interval = Union{Missing,String}[],
        maximum_generated = Union{Missing,Float64}[],
        maximum_oracle = Union{Missing,Float64}[],
    ) : DataFrame(fingerprint_rows)
CSV.write(joinpath(OUTPUT_ROOT, "rtpv_reftrace5000_fingerprints.csv"), fingerprint_table)

best_rows = NamedTuple[]
for group in groupby(fingerprint_table, [:scenario, :calendar_year, :half])
    available = filter(:compared_values => >(0), group)
    isempty(available) && continue
    best = sort(available, [:maximum_difference, :mean_absolute_difference])[1, :]
    exact_candidates = sort(Int.(available.candidate_reference_year[available.exact]))
    push!(
        best_rows,
        (
            scenario = best.scenario,
            calendar_year = best.calendar_year,
            planning_block = best.planning_block,
            half = best.half,
            best_reference_year = best.candidate_reference_year,
            best_maximum_difference = best.maximum_difference,
            best_mean_absolute_difference = best.mean_absolute_difference,
            exact_candidates = join(exact_candidates, ","),
        ),
    )
end
best_table =
    isempty(best_rows) ?
    DataFrame(
        scenario = Int[],
        calendar_year = Int[],
        planning_block = String[],
        half = String[],
        best_reference_year = Int[],
        best_maximum_difference = Union{Missing,Float64}[],
        best_mean_absolute_difference = Union{Missing,Float64}[],
        exact_candidates = String[],
    ) : DataFrame(best_rows)
CSV.write(joinpath(OUTPUT_ROOT, "rtpv_reftrace5000_best_fingerprints.csv"), best_table)

println("Wrote study tables to $(OUTPUT_ROOT)")
