"""Synthetic reference traces (2024 RefYear4006, 2026 RefYear5000): each edition's sequence
picks a historical reference year per financial year, and the trace for a target year joins
those years' rows."""

"""Sequence row for the financial year that starts on 1 July `financial_year_start`."""
function _isp_reftrace_row(edition::Integer, financial_year_start::Integer)
    reftrace = _isp_reftrace(Val(Int(edition)))
    offset = Int(financial_year_start) - reftrace.cycle_start
    return reftrace.sequence[mod(offset, length(reftrace.sequence))+1]
end

# NOTE: the released hydro files run before the sequence's first financial year. 2026 ISP's
# RefYear5000 Snowy monthly traces start in FY2020-21, and Tasmania monthly and `MaxEnergyYear`
# start in FY2019-20; their earlier years repeat the same 16-year cycle (`MaxEnergyYear`
# exactly, the Snowy and Tasmania traces by volume). 2024 ISP's RefYear4006 `MaxEnergyYear`
# starts in FY2019-20, and its rows before FY2024-25 match the rows 14 years later within 3.1%.
# The hydro clock therefore runs backwards on the cycle rather than rejecting those dates.
"""Hydrological reference year of the financial year from 1 July `financial_year_start`."""
_isp_hydro_clock_year(edition::Integer, financial_year_start::Integer) =
    _isp_reftrace_row(edition, financial_year_start).hydro

# NOTE: Table 1 of both editions' PLEXOS Model Instructions (p. 6) pairs 2014-15 demand and VRE
# with the 2006-07 dry year, as the reference year "most similar in profile to the 2006-07
# year" (footnote 2). 2026 ISP also pairs 2024-25 with 2019-20 hydrology, which was "the next
# most similar in profile" because 2024-25 hydrology was unavailable (footnote 3).
# NOTE: a single-reference-year build follows those pairings, so `reftrace=2015` takes the
# 2006-07 dry-year inflow even though the traces also carry 2014-15 hydrology (2024 ISP
# FY2034-35, 2026 ISP FY2030-31), and 2026 ISP's `reftrace=2025` takes the 2019-20 inflow.
"""Return the hydrological reference year `edition`'s Table 1 pairs with `reference_year`."""
function _isp_hydro_year_for_reference(edition::Integer, reference_year::Integer)
    reference = Int(reference_year)
    sequence = _isp_reftrace(Val(Int(edition))).sequence
    for row in sequence
        row.reference == reference && row.hydro != reference && return row.hydro
    end
    any(row -> row.reference == reference, sequence) && return reference
    throw(
        ArgumentError(
            "Reference year $(reference) has no hydrological year in the $(edition) ISP " *
            "rolling reference years sequence.",
        ),
    )
end

"""Historical reference year that `clock` takes for `date` in `edition`'s sequence."""
function _isp_reftrace_selector(edition::Integer, date::Date, clock::Symbol)
    start = month(date) >= 7 ? year(date) : year(date) - 1
    return getproperty(_isp_reftrace_row(edition, start), clock)
end

"""Half-year periods of `years` within the sequence, with each period's source reference
year for `family`."""
function _isp_reftrace_plan(edition::Integer, years, family::Symbol)
    reftrace = _isp_reftrace(Val(Int(edition)))
    first_date = Date(reftrace.first_financial_year, 7, 1)
    last_date =
        reftrace.last_financial_year === nothing ? nothing :
        Date(reftrace.last_financial_year + 1, 6, 30)
    policy = getproperty(reftrace.families, family)
    return [
        (
            start_date = a,
            end_date = b,
            clock = policy.clock,
            mode = policy.mode,
            selector = policy.clock === nothing ? nothing :
                       _isp_reftrace_selector(edition, a, policy.clock),
        ) for y in sort!(unique(Int.(years))) for
        (a, b) in ((Date(y, 1, 1), Date(y, 6, 30)), (Date(y, 7, 1), Date(y, 12, 31))) if
        a >= first_date && (last_date === nothing || b <= last_date)
    ]
end

function _isp_reftrace_source_years(edition::Integer, years, family::Symbol)
    plan = _isp_reftrace_plan(edition, years, family)
    return first(plan).mode === :compose ? sort!(unique(Int[p.selector for p in plan])) :
           [_isp_reftrace(Val(Int(edition))).reference_year]
end

"""Reference years whose source traces a build of `years` must extract: each requested
historical year, and for the synthetic year the source years of every target year whose
per-year cache is missing."""
function _isp_reftrace_extraction_years(edition::Integer, root, years, request)
    reftrace = _isp_reftrace(Val(Int(edition)))
    tables = request.effective_tables
    any(in(tables), (:dem_load, :dem_load_modelling, :gen_pmax)) || return Int[]
    required = Int[]
    need(family, target) =
        append!(required, _isp_reftrace_source_years(edition, [target], family))
    cached(family, target; kwargs...) =
        isfile(_isp_reftrace_cache_path(root, edition, family, target; kwargs...))
    for ref in request.reftrace
        ref == reftrace.reference_year || (push!(required, ref); continue)
        for target in years
            if any(in(tables), (:dem_load, :dem_load_modelling))
                all(
                    cached(:demand, target; scenario, poe) for
                    scenario in request.scenarios, poe in request.effective_poes
                ) || need(:demand, target)
            end
            # EVVPP charging limits read whole financial years from the source reference years.
            :dem_load in tables &&
                hasproperty(reftrace.families, :regional_demand) &&
                need(:regional_demand, target)
            if :gen_pmax in tables
                all(
                    cached(:rooftop_pv, target; scenario) for scenario in request.scenarios
                ) || need(:rooftop_pv, target)
                for family in (:solar, :wind)
                    cached(family, target) || need(family, target)
                end
            end
        end
    end
    return sort!(unique(required))
end

function _isp_reftrace_cache_path(
    root,
    edition::Integer,
    family,
    year;
    scenario = nothing,
    poe = nothing,
)
    stem = string(family)
    if family in (:demand, :regional_demand)
        stem *= "_scenario$(scenario)_poe$(poe)"
    elseif family === :rooftop_pv
        stem *= "_scenario$(scenario)"
    end
    reference_year = _isp_reftrace(Val(Int(edition))).reference_year
    return joinpath(root, "Traces", "refyear$(reference_year)", "$(stem)_$(year).parquet")
end

function _read_isp_reftrace_cache(path; columns = nothing)
    dataset = Parquet2.Dataset(path; use_mmap = _use_mmap())
    table = DataFrame(columns === nothing ? dataset : Parquet2.select(dataset, columns...))
    for column in (
        :source_row,
        :reference_year,
        :source_reference_year,
        :Year,
        :Month,
        :Day,
        :scenario_id,
        :poe,
    )
        hasproperty(table, column) && (table[!, column] = Int.(table[!, column]))
    end
    return table
end

function _write_isp_reftrace_cache(path, table)
    mkpath(dirname(path))
    temporary, io = mktemp(dirname(path))
    close(io)
    try
        Parquet2.writefile(temporary, table; compression_codec = :zstd)
        Base.Filesystem.rename(temporary, path)
    finally
        isfile(temporary) && rm(temporary)
    end
    return path
end

"""Read `family`'s synthetic trace for `target_years`, composing and caching each missing
year from `read_source(reference_year, years)`."""
function _cached_isp_reftrace(
    read_source,
    root,
    edition::Integer,
    target_years,
    family;
    scenario = nothing,
    poe = nothing,
)
    years = sort!(unique(Int.(target_years)))
    paths = Dict(
        y => _isp_reftrace_cache_path(root, edition, family, y; scenario, poe) for
        y in years
    )
    missing_years = filter(y -> !isfile(paths[y]), years)
    if !isempty(missing_years)
        composed = _compose_isp_reftrace(read_source, edition, missing_years, family)
        for y in missing_years
            _write_isp_reftrace_cache(paths[y], filter(:Year => ==(y), composed))
        end
    end
    tables = [_read_isp_reftrace_cache(paths[y]) for y in years]
    if family === :rooftop_pv && poe !== nothing
        for table in tables
            table.poe .= Int(poe)
            table.source_file =
                replace.(String.(table.source_file), r"_POE\d+_" => "_POE$(poe)_")
        end
    end
    return sort!(vcat(tables...), [:Year, :Month, :Day, :source_file])
end

"""Join each plan period's rows from its source reference year, per asset, relabelled as the
synthetic reference year with the source year in `source_reference_year`."""
function _compose_isp_reftrace(read_source, edition::Integer, target_years, family::Symbol)
    plan = _isp_reftrace_plan(edition, target_years, family)
    reference_year = _isp_reftrace(Val(Int(edition))).reference_year
    fragments = DataFrame[]
    for ref in _isp_reftrace_source_years(edition, target_years, family)
        periods = filter(p -> p.selector == ref, plan)
        table = read_source(ref, sort!(unique(year(p.start_date) for p in periods)))
        dates = Date.(table.Year, table.Month, table.Day)
        for period in periods
            part = table[period.start_date .<= dates .<= period.end_date, :]
            part.source_reference_year = copy(part.reference_year)
            part.reference_year .= reference_year
            push!(fragments, part)
        end
    end
    return sort!(vcat(fragments...), [:Year, :Month, :Day, :source_file])
end
