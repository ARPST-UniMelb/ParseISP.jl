function _isp2024_demand_trace_table(
    profilespath::AbstractString,
    source_spec,
    refyear::Integer,
    poe::Integer,
    subregion,
    scenario_id::Integer;
    target_years = nothing,
    source_groups = Dict(),
    stats = nothing,
)
    scenario = ParseISP.ISP24_SCENARIO_NAME_BY_ID[scenario_id]
    trace_path = ParseISP.source_path(
        profilespath,
        source_spec;
        subregion = subregion,
        scenario = scenario,
        reference_year = refyear,
        scenario_code = ParseISP.ISP24_DEMAND_LABEL_BY_SCENARIO[scenario],
        poe = poe,
    )
    directory = normpath(dirname(trace_path))
    parquet = _trace_parquet_path(directory)
    if isfile(parquet)
        cached = _demand_trace_groups(
            directory,
            refyear,
            poe,
            target_years,
            source_groups,
            stats,
        )
        (; trace, source_rows) = _demand_trace_parquet_file(
            cached.metadata,
            cached.groups,
            basename(trace_path);
            stats,
        )
    else
        trace, source_rows = _trace_rows_in_years(
            ParseISP.read_csv_source(trace_path, source_spec),
            target_years,
        )
    end
    n = nrow(trace)
    return hcat(
        DataFrame(
            source_file = fill(basename(trace_path), n),
            source_row = Int.(source_rows),
            scenario_id = fill(Int(scenario_id), n),
            reference_year = fill(Int(refyear), n),
            subregion = fill(String(subregion), n),
            poe = fill(Int(poe), n),
        ),
        rename!(trace[:, 1:length(_TRACE_PARQUET_COLUMNS)], _TRACE_PARQUET_COLUMNS),
    )
end

function _isp2024_demand_profiles(
    profilespath::AbstractString,
    source_spec,
    refyear::Integer,
    poe::Integer;
    rooftop::Bool = false,
    scenario_ids = unique(Int.(keys(ParseISP.ISP24_SCENARIO_NAME_BY_ID))),
    target_years = nothing,
    source_groups = Dict(),
    stats = nothing,
)
    read(ref, subregion, scenario_id, years) = _isp2024_demand_trace_table(
        profilespath,
        source_spec,
        ref,
        poe,
        subregion,
        scenario_id;
        target_years = years,
        source_groups,
        stats,
    )
    composed = Dict{Int,GroupedDataFrame}()
    profiles = nothing
    for subregion in keys(ParseISP.NAME_BY_BUS), scenario_id in scenario_ids
        table = if refyear == 4006
            groups = get!(composed, Int(scenario_id)) do
                synthetic = _cached_isp_reftrace(
                    normpath(profilespath, ".."),
                    ISP24(),
                    target_years,
                    rooftop ? :rooftop_pv : :demand;
                    scenario = scenario_id,
                    poe,
                ) do ref, years
                    vcat(
                        [
                            read(ref, region, scenario_id, years) for
                            region in keys(ParseISP.NAME_BY_BUS)
                        ]...,
                    )
                end
                groupby(synthetic, :subregion)
            end
            DataFrame(groups[(String(subregion),)])
        else
            read(refyear, subregion, scenario_id, target_years)
        end
        rooftop && (table.area = fill(missing, nrow(table)))
        normalized = _normalize_halfhour_profiles(table; rooftop)
        if profiles === nothing
            profiles = normalized
        else
            append!(profiles, normalized; cols = :setequal)
        end
    end
    return profiles === nothing ? DataFrame() : profiles
end

function _isp2024_parquet_site_rows(stored, metadata, file)
    trace = _trace_parquet_site(stored, file)
    source_rows = _trace_parquet_source_rows(
        Date.(trace.Year, trace.Month, trace.Day),
        metadata,
        file,
    )
    return trace, source_rows
end

# NOTE: Some AEMO 2024 solar traces have fractions above 1.0, so a utility-solar pmax can
# exceed its capacity. The fractions are kept as AEMO publishes them and are not clipped to
# 1.0. For example, the RefYear 2017 traces reach 1.035 for Wagga North (SNSW) and 1.012 for
# Sun Metals (NQ). In the 2035 ODP window, LSPV_SNSW pmax in scenario 1 reaches 3,378.50 MW
# against a capacity of 3,376.88 MW.
function _isp2024_append_vre_profile!(
    profiles::DataFrame,
    loaded::AbstractDict,
    path::AbstractString,
    trace_key,
    technology::Symbol,
    spec::CsvSourceSpec;
    stored = nothing,
    parquet_metadata = nothing,
)
    cache_key = (normpath(path), String(trace_key), technology)
    haskey(loaded, cache_key) && return nothing
    source_files = nothing
    if stored isa GroupedDataFrame
        site = match(r"^(.+)_RefYear\d+\.csv$", basename(path)).captures[1]
        rows = stored[(String(site),)]
        trace = select(rows, _TRACE_PARQUET_COLUMNS)
        source_rows, source_files = rows.source_row, rows.source_file
    else
        trace, source_rows =
            stored === nothing ? (ParseISP.read_csv_source(path, spec), nothing) :
            _isp2024_parquet_site_rows(stored, parquet_metadata, basename(path))
    end
    if !isempty(trace)
        source_file = basename(path)
        schema = _utility_vre_profile_schema(
            trace,
            source_file;
            source_columns = propertynames(trace)[4:end],
        )
        for row_number = 1:nrow(trace)
            parsed = _utility_vre_profile_row(
                schema,
                trace,
                row_number,
                source_file;
                source_file = source_files === nothing ? source_file :
                              String(source_files[row_number]),
                source_row = source_rows === nothing ? row_number + 1 :
                             source_rows[row_number],
            )
            _push_utility_vre_profile!(profiles, String(trace_key), technology, parsed)
        end
    end
    loaded[cache_key] = true
    return nothing
end

"""Read one historical reference year's `technology` traces for `years`, with each row's
source file and CSV row."""
function _isp2024_vre_trace_table(profilespath, technology::Symbol, refyear, years)
    folder = joinpath(profilespath, "$(technology)_$(refyear)")
    parquet = _trace_parquet_path(folder)
    if isfile(parquet)
        dataset = _trace_parquet_dataset(parquet)
        stored = groupby(
            _read_trace_parquet(parquet; target_years = years, dataset),
            [:site_id, :ref_year],
        )
    else
        stored, dataset = nothing, nothing
    end
    parts = map(
        _trace_source_files(
            folder;
            metadata = dataset === nothing ? nothing : dataset.metadata,
        ),
    ) do file
        if stored === nothing
            trace, source_rows = _trace_rows_in_years(
                ParseISP.read_csv_source(
                    joinpath(folder, file),
                    ISP24_REFERENCE_YEAR_TRACE_SOURCE,
                ),
                years,
            )
            trace = rename!(
                trace[:, 1:length(_TRACE_PARQUET_COLUMNS)],
                _TRACE_PARQUET_COLUMNS,
            )
        else
            trace, source_rows = _isp2024_parquet_site_rows(stored, dataset.metadata, file)
        end
        site = match(r"^(.+)_RefYear\d+\.csv$", file).captures[1]
        n = nrow(trace)
        hcat(
            DataFrame(
                source_file = fill(file, n),
                source_row = Int.(source_rows),
                reference_year = fill(Int(refyear), n),
                site_id = fill(String(site), n),
            ),
            trace,
        )
    end
    return vcat(parts...)
end

"""Read 2024 `technology` availability traces of `reference_year` for `target_years`, with
each row's source file and row; `reference_year = 4006` composes them from the 2024 sequence."""
function _read_isp2024_availability_traces(
    traces_dir,
    technology::Symbol;
    reference_year::Integer,
    target_years,
)
    reference_year == 4006 || return _isp2024_vre_trace_table(
        traces_dir,
        technology,
        reference_year,
        target_years,
    )
    return _cached_isp_reftrace(
        normpath(traces_dir, ".."),
        ISP24(),
        target_years,
        technology,
    ) do ref, years
        _isp2024_vre_trace_table(traces_dir, technology, ref, years)
    end
end
