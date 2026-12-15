"""2026 ISP hydro inflow adapters. Source reading, unit normalisation, and identity resolution
only; every schedule row is materialised by the shared hydro builders."""

"""Reverse a trace => member-alias table into member alias => inflow group."""
function _isp2026_hydro_alias_groups(members::AbstractDict)
    groups = Dict{String,String}()
    for (trace_asset, aliases) in members
        for alias in aliases
            haskey(groups, alias) && throw(
                ArgumentError(
                    "2026 ISP hydro member $(alias) is claimed by two inflow groups: " *
                    "$(groups[alias]) and $(trace_asset).",
                ),
            )
            groups[String(alias)] = String(trace_asset)
        end
    end
    return groups
end

"""Return the released `MW/m³/s` coefficient for one Generator- or ESS-fed inflow group."""
function _isp2026_hydro_efficiency(trace_asset::AbstractString)
    coefficient = get(
        HYDRO2026_TRACE_EFFICIENCY_MW_PER_M3S,
        String(trace_asset),
        get(HYDRO2026_ESS_TRACE_EFFICIENCY_MW_PER_M3S, String(trace_asset), missing),
    )
    ismissing(coefficient) && throw(
        ArgumentError(
            "2026 ISP hydro inflow group $(trace_asset) has no published conversion " *
            "coefficient.",
        ),
    )
    return coefficient
end

"""Return a 2026 ISP hydro Generator row's unit count: 1, because each row is one IASR-ID unit
and the workbook gives no unit count."""
_isp2026_hydro_unit_count(row) = 1

"""Build shared hydro assets from 2026 rows of one unit each; `total_capacity_mw` is each unit's capacity.
Shared builders apportion group inflow by capacity, unchanged by the per-unit row shape."""
function _isp2026_hydro_assets(ts::ParseISPtimeStatic)
    hydro = sort(filter(row -> _is_hydro_generator(row.fuel), ts.gen), :id_gen)
    # A cascade-only group has inflow rows only when cascades are applied.
    generator_groups = _isp2026_hydro_alias_groups(
        merge(HYDRO2026_TRACE_GENERATORS, HYDRO2026_CASCADE_ONLY_GENERATORS),
    )
    assets = _empty_hydro_assets()
    for (output_order, row) in enumerate(eachrow(hydro))
        alias = String(row.alias)
        inflow_group = get(generator_groups, alias, missing)
        unit_count = _isp2026_hydro_unit_count(row)
        push!(
            assets,
            (
                output_order = output_order,
                asset_key = alias,
                id_gen = Int(row.id_gen),
                pmax = Float64(row.pmax),
                unit_count = unit_count,
                total_capacity_mw = Float64(row.capacity) * unit_count,
                inflow_group = inflow_group,
                # 2026 ISP names every `MaxEnergyYear` column with the same alias the
                # static generator carries, so the alias is the constraint key.
                # NOTE: a station takes an inflow trace or an annual energy limit, never
                # both. 2024 ISP assigns exactly one inflow file per generator and applies
                # a constraint name only where that file is the annual `MaxEnergyYear`
                # trace, so the two paths never write the same generator at the same hour.
                # 2026 ISP publishes a trace and an annual column for some stations, and
                # this keeps the shared exclusivity by preferring the trace.
                constraint = ismissing(inflow_group) ? alias : missing,
                # The release attributes every storage to its own generator set, so no
                # scheme aggregate needs apportioning and the shared Snowy path is unused.
                snowy_group = missing,
                dam = missing,
                dam_share = missing,
                source_row = missing,
            ),
        )
    end
    return assets
end

"""Set `emax` (MWh per unit) on 2026 hydro Generator rows. A workbook `Maximum capacity`
`Storage Capacity (MWh)` above zero (`workbook_mwh`, keyed by alias) takes priority. Otherwise
the PLEXOS `Head Storage` energy from `_isp_read_model_hydro_storage_energy` is split like
inflow: `energy × (capacity × units) / Σ(capacity × units) / units`, with `units` from
`_isp2026_hydro_unit_count`. A storage whose units mix the two sources throws. A unit with
neither takes its largest annual `MaxEnergyYear` energy (`annual_max_mwh`, keyed by alias)
divided by `units`. Rows with none of these get `0.0`.
NOTE: the workbook gives every conventional hydro unit a zero or blank storage capacity, so
today every value comes from PLEXOS or `MaxEnergyYear`.
NOTE: the 2025 IASR (Appendix A2.4, footnote 244) says the Kiewa units are fed from Rocky
Valley Dam, a storage large enough for an annual energy supply used flexibly through the
year, so the largest annual limit sizes their storage. Lake Echo is not named in any 2026
ISP report; it takes the same rule because it also has an annual limit and no head storage.
With `cascade_hydro_inflow=true`, a storage below others in `HYDRO2026_CASCADE_DOWNSTREAM` also
holds the volume of every storage above it, at its own efficiency, before the split; the water
it receives from them can then be held as flexibly as in the storages above."""
function _isp2026_hydro_storage_emax!(
    rows::DataFrame,
    path::AbstractString;
    workbook_mwh::AbstractDict = Dict{String,Float64}(),
    annual_max_mwh::AbstractDict = Dict{String,Float64}(),
    cascade_hydro_inflow::Bool = true,
)
    hydro = [!ismissing(row.fuel) && _is_hydro_generator(row.fuel) for row in eachrow(rows)]
    aliases = String.(rows.alias[hydro])
    allunique(aliases) ||
        throw(ArgumentError("2026 ISP hydro generator aliases are not unique."))
    row_by_alias = Dict(alias => index for (alias, index) in zip(aliases, findall(hydro)))
    emax = zeros(nrow(rows))
    for alias in aliases
        value = get(workbook_mwh, alias, 0.0)
        value > 0 && (emax[row_by_alias[alias]] = Float64(value))
    end
    storages = _isp_read_model_hydro_storage_energy(path, aliases)
    with_storage = Set(alias for storage in values(storages) for alias in storage.aliases)
    for alias in aliases
        alias in with_storage && continue
        get(workbook_mwh, alias, 0.0) > 0 && continue
        haskey(annual_max_mwh, alias) || continue
        index = row_by_alias[alias]
        emax[index] =
            Float64(annual_max_mwh[alias]) / _isp2026_hydro_unit_count(rows[index, :])
    end
    energy = Dict(name => storage.energy_mwh for (name, storage) in storages)
    cascade_hydro_inflow && _isp2026_hydro_cascade_energy!(energy, storages)
    for (name, storage) in storages
        from_workbook = [get(workbook_mwh, alias, 0.0) > 0 for alias in storage.aliases]
        all(from_workbook) && continue
        any(from_workbook) && throw(
            ArgumentError(
                "2026 ISP hydro units $(join(storage.aliases, ", ")) share one storage, but " *
                "only some have a workbook storage capacity.",
            ),
        )
        indices = [row_by_alias[alias] for alias in storage.aliases]
        units = [_isp2026_hydro_unit_count(rows[index, :]) for index in indices]
        weights = Float64.(rows.capacity[indices]) .* units
        total = sum(weights)
        total > 0 || throw(
            ArgumentError(
                "2026 ISP hydro units $(join(storage.aliases, ", ")) have zero total capacity.",
            ),
        )
        for (index, weight, unit_count) in zip(indices, weights, units)
            emax[index] = energy[name] * weight / total / unit_count
        end
    end
    rows.emax = emax
    return rows
end

"""Add to `energy` (MWh by PLEXOS storage name) the volume of every storage above each
generator storage in `HYDRO2026_CASCADE_DOWNSTREAM`, converted at the lower storage's
efficiency. PLEXOS names are matched to the cascade's trace spellings through the storages'
head generators. A storage above without a read volume throws."""
function _isp2026_hydro_cascade_energy!(energy::AbstractDict, storages::AbstractDict)
    groups = _isp2026_hydro_alias_groups(
        merge(HYDRO2026_TRACE_GENERATORS, HYDRO2026_CASCADE_ONLY_GENERATORS),
    )
    by_group = Dict{String,String}()
    for (name, storage) in storages
        group = unique(get(groups, alias, missing) for alias in storage.aliases)
        (length(group) == 1 && !ismissing(only(group))) || continue
        by_group[only(group)] = name
    end
    upstream = _isp2026_hydro_cascade_upstream()
    for (group, name) in by_group
        for from in _isp2026_hydro_cascade_above(upstream, group)
            haskey(by_group, from) || throw(
                ArgumentError(
                    "2026 ISP hydro storage $(name) lies below $(from), whose volume was not read.",
                ),
            )
            energy[name] +=
                storages[by_group[from]].volume_ml * 1000 * storages[name].efficiency / 3600
        end
    end
    return energy
end

"""Build the ESS asset table for the 2026 ISP static ESS units an ESS-fed inflow trace feeds.

Snowy 2.0's six units publish equal `emax`, so this currently reduces to an equal split, but
the split follows `emax` rather than assuming equality."""
function _isp2026_ess_hydro_assets(ts::ParseISPtimeStatic)
    groups = _isp2026_hydro_alias_groups(HYDRO2026_ESS_TRACE_GENERATORS)
    assets = DataFrame(inflow_group = String[], id_ess = Int[], emax = Float64[])
    for row in eachrow(ts.ess)
        alias = String(row.alias)
        haskey(groups, alias) || continue
        push!(
            assets,
            (
                inflow_group = groups[alias],
                id_ess = Int(row.id_ess),
                emax = Float64(row.emax),
            ),
        )
    end
    return assets
end

_isp2026_hydro_trace_family(file_name) =
    startswith(file_name, "DailyNaturalInflow_") ? :daily :
    startswith(file_name, "HalfHourlyNaturalInflow_") ? :half_hourly :
    startswith(file_name, "MonthlyNaturalInflow_") ? :daily_value :
    startswith(file_name, "MaxEnergyYear") ? :max_energy : :unknown

"""Read volumetric inflow rates per interval: `tstep=30` uses columns `01` at 00:00 through `48` at 23:30; `tstep=60` averages adjacent pairs at the hour start.
Released-trace verification: daily mean times seconds/day, summed over FY, reproduces `Hydro Scheme Inflows` volumes.
Dartmouth gives 94.31, 751.34 and 2329.99 GL against 94.31, 751.34 and 2329.99; Eildon's minimum gives 249.41 against 249.41."""
function _isp2026_hydro_half_hourly_rows!(inflows, table, path, group, coefficient, tstep)
    columns = [Float64.(table[!, column]) for column in _TRACE_PARQUET_COLUMNS[4:end]]
    source_row = Int[]
    scenario = Int[]
    date = DateTime[]
    equivalent_mw = Float64[]
    for row = 1:nrow(table)
        day = DateTime(Int(table.Year[row]), Int(table.Month[row]), Int(table.Day[row]))
        rates = [column[row] for column in columns]
        tstep == 60 && (rates = pair_halfhours_to_hourly(rates))
        for (offset, rate) in enumerate(rates)
            push!(source_row, row)
            push!(scenario, Int(table.scenario_id[row]))
            push!(date, day + Minute(tstep) * (offset - 1))
            push!(equivalent_mw, rate * coefficient)
        end
    end
    append!(
        inflows,
        DataFrame(
            source_file = fill(string(path), length(date)),
            source_row = source_row,
            scenario = scenario,
            inflow_group = fill(String(group), length(date)),
            date = date,
            equivalent_mw = equivalent_mw,
        ),
    )
    return nothing
end

"""Read every 2026 ISP hydro inflow trace for the requested scenarios onto one inflow table.

A trace whose storage feeds an ESS rather than a generator is read onto its own `ess`
table instead, at that ESS group's own published coefficient. A trace that resolves to
neither stops the read."""
function _isp2026_hydro_inflows(root::AbstractString, scenarios; tstep = 30)
    gen = _empty_hydro_inflows()
    ess = _empty_hydro_inflows()
    for scenario_id in scenarios
        for path in discover_isp2026_hydro_trace_files(root, scenario_id)
            file_name = basename(path)
            family = _isp2026_hydro_trace_family(file_name)
            family === :max_energy && continue
            family === :unknown && throw(
                ArgumentError(
                    "2026 ISP hydro trace $(file_name) matches no known inflow family.",
                ),
            )
            table =
                family === :daily ? read_isp2026_hydro_daily_trace(path, scenario_id) :
                family === :half_hourly ?
                read_isp2026_hydro_halfhourly_trace(path, scenario_id) :
                read_isp2026_hydro_daily_value_trace(path, scenario_id)
            hydro_asset = String(table.hydro_asset[1])
            target =
                haskey(HYDRO2026_TRACE_GENERATORS, hydro_asset) ? gen :
                haskey(HYDRO2026_ESS_TRACE_GENERATORS, hydro_asset) ? ess :
                throw(
                    ArgumentError(
                        "2026 ISP hydro trace $(file_name) names storage $(hydro_asset), " *
                        "which resolves to no generator or ESS.",
                    ),
                )
            coefficient = _isp2026_hydro_efficiency(hydro_asset)
            if family === :half_hourly
                _isp2026_hydro_half_hourly_rows!(
                    target,
                    table,
                    path,
                    hydro_asset,
                    coefficient,
                    tstep,
                )
            else
                _hydro_inflow_rows!(
                    target,
                    table,
                    path,
                    scenario_id,
                    hydro_asset,
                    value -> value * coefficient;
                    value_column = family === :daily ? :Inflows : :value,
                    month_starts = family === :daily_value,
                )
            end
        end
    end
    _isp2026_hydro_require_one_row_per_timestamp(gen)
    _isp2026_hydro_require_one_row_per_timestamp(ess)
    return (
        gen = sort!(gen, [:inflow_group, :scenario, :date]),
        ess = sort!(ess, [:inflow_group, :scenario, :date]),
    )
end

"""Return the released `MW/m³/s` coefficient of any storage in `HYDRO2026_CASCADE_DOWNSTREAM`."""
function _isp2026_hydro_cascade_efficiency(storage::AbstractString)
    for table in (
        HYDRO2026_TRACE_EFFICIENCY_MW_PER_M3S,
        HYDRO2026_ESS_TRACE_EFFICIENCY_MW_PER_M3S,
        HYDRO2026_CASCADE_ONLY_EFFICIENCY_MW_PER_M3S,
    )
        haskey(table, storage) && return table[storage]
    end
    throw(
        ArgumentError(
            "2026 ISP hydro cascade storage $(storage) has no published conversion coefficient.",
        ),
    )
end

"""Reverse `HYDRO2026_CASCADE_DOWNSTREAM` into storage => the storages directly above it."""
function _isp2026_hydro_cascade_upstream()
    upstream = Dict{String,Vector{String}}()
    for (from, to) in HYDRO2026_CASCADE_DOWNSTREAM
        push!(get!(upstream, to, String[]), String(from))
    end
    foreach(sort!, values(upstream))
    return upstream
end

"""Every storage above `storage`, however far up, each once."""
_isp2026_hydro_cascade_above(upstream, storage) = reduce(
    vcat,
    [
        [from; _isp2026_hydro_cascade_above(upstream, from)] for
        from in get(upstream, storage, String[])
    ];
    init = String[],
)

"""Give each downstream storage of `HYDRO2026_CASCADE_DOWNSTREAM` the water of every storage
above it: `water(S) = own(S) + Σ water(U)` over the storages `U` directly above `S`, in m³/s,
so each storage counts once. `equivalent_mw` becomes `water(S) × Efficiency Incr(S)`. Upstream
storages keep their own rows. The water passes down as it arrives, with no release timing,
and none leaves through outlets or spillways.

Rates are read back from `equivalent_mw` with each group's coefficient, so the inputs must be
the unnetted source rates. A downstream storage with a trace takes the cascade only when every
storage above it has rows; a storage without a trace (`HYDRO2026_CASCADE_ONLY_GENERATORS`) is
created from the storages above it when they all have rows. A downstream series and the series
above it must share their scenarios and timestamps. A downstream storage with rows but an
upstream storage without them throws, as that water would be lost silently."""
function _isp2026_hydro_cascade_inflows(gen::DataFrame, ess::DataFrame)
    upstream = _isp2026_hydro_cascade_upstream()
    own = Dict{String,DataFrame}()
    for table in (gen, ess), rows in groupby(table, :inflow_group; sort = false)
        group = String(first(rows.inflow_group))
        (haskey(upstream, group) || haskey(HYDRO2026_CASCADE_DOWNSTREAM, group)) || continue
        series = sort(DataFrame(rows), [:scenario, :date])
        series.equivalent_mw ./= _isp2026_hydro_cascade_efficiency(group)
        own[group] = series
    end
    water = Dict{String,DataFrame}()
    function water_of(storage)
        haskey(water, storage) && return water[storage]
        series = haskey(own, storage) ? copy(own[storage]) : nothing
        for from in get(upstream, storage, String[])
            above = water_of(from)
            if series === nothing
                series = copy(above)
                continue
            end
            (above.scenario == series.scenario && above.date == series.date) || throw(
                ArgumentError(
                    "2026 ISP hydro cascade $(from) => $(storage) has inflow series with " *
                    "different scenarios or timestamps.",
                ),
            )
            series.equivalent_mw .+= above.equivalent_mw
        end
        water[storage] = series
        return series
    end
    composed = Dict{String,DataFrame}()
    for storage in sort(collect(keys(upstream)))
        absent = sort(
            filter(
                from -> !haskey(own, from),
                _isp2026_hydro_cascade_above(upstream, storage),
            ),
        )
        if !isempty(absent)
            haskey(own, storage) && throw(
                ArgumentError(
                    "2026 ISP hydro storage $(storage) has inflow rows, but the storages " *
                    "above it have none: $(join(absent, ", ")).",
                ),
            )
            continue
        end
        (haskey(own, storage) || haskey(HYDRO2026_CASCADE_ONLY_GENERATORS, storage)) ||
            continue
        series = copy(water_of(storage))
        series.inflow_group .= storage
        series.equivalent_mw .*= _isp2026_hydro_cascade_efficiency(storage)
        composed[storage] = series
    end
    replace_groups(table) = vcat(
        table[[!haskey(composed, String(group)) for group in table.inflow_group], :],
        (
            composed[storage] for storage in sort(collect(keys(composed))) if
            haskey(HYDRO2026_ESS_TRACE_GENERATORS, storage) == (table === ess)
        )...;
        cols = :setequal,
    )
    return (
        gen = sort!(replace_groups(gen), [:inflow_group, :scenario, :date]),
        ess = sort!(replace_groups(ess), [:inflow_group, :scenario, :date]),
    )
end

"""Require one inflow value per group/scenario/timestamp; duplicates would write each generator twice.
Each released storage has its own trace and generator set: validate uniqueness rather than aggregate duplicates."""
function _isp2026_hydro_require_one_row_per_timestamp(inflows::DataFrame)
    isempty(inflows) && return nothing
    counts = combine(groupby(inflows, [:inflow_group, :scenario, :date]), nrow => :rows)
    duplicated = counts[counts.rows .> 1, :]
    isempty(duplicated) || throw(
        ArgumentError(
            "2026 ISP hydro inflow group $(first(duplicated.inflow_group)) has " *
            "$(first(duplicated.rows)) rows on $(first(duplicated.date)) in scenario " *
            "$(first(duplicated.scenario)); expected one.",
        ),
    )
    return nothing
end

# NOTE: `MaxEnergyYear_RefYear5000_Flat.csv` carries a `_summer` and a `_winter` column
# beside each Trevallyn unit's unsuffixed column. The release does not state how a seasonal
# column relates to its sibling, so they are collected into `seasonal_columns` rather than
# consumed.
_isp2026_hydro_seasonal_column(name) =
    any(suffix -> endswith(String(name), suffix), HYDRO2026_MAX_ENERGY_SEASONAL_SUFFIXES)

"""Read the 2026 ISP annual energy limits, keyed by the generator alias each column names."""
function _isp2026_hydro_annual_limits(root::AbstractString, scenarios)
    annual = _empty_hydro_annual_limits()
    seasonal = Set{String}()
    for scenario_id in scenarios
        for path in discover_isp2026_hydro_trace_files(root, scenario_id)
            _isp2026_hydro_trace_family(basename(path)) === :max_energy || continue
            table = read_isp2026_hydro_max_energy_year(path, scenario_id)
            metadata = (
                :source_file,
                :source_row,
                :scenario_id,
                :scenario,
                :hydro_asset,
                :reference_year,
                :source_unit,
                :Year,
            )
            for column in propertynames(table)
                column in metadata && continue
                if _isp2026_hydro_seasonal_column(column)
                    push!(seasonal, String(column))
                    continue
                end
                _hydro_annual_rows!(annual, table, path, scenario_id, column)
            end
        end
    end
    return (annual = annual, seasonal = sort(collect(seasonal)))
end

"""Load every 2026 ISP hydro inflow input once, half-hourly traces at `tstep` minutes.

The traces are flattened over model dates and carry no reference-year or POE dimension, so
they are read once for the whole build rather than per target year.
For reference year 5000, `gen` and `ess` are read as released, and
`net_negative_hydro_inflow=true` nets negative inflow against nearby positive inflow over the
whole trace before any window is cut, so every window reads the same netted series.
When `reference_years` holds any other year, `library` keeps the source rates with each
row's financial year, which the per-reference-year builders rearrange onto the target years
and net window by window.
`cascade_hydro_inflow=true` first gives each downstream storage the water of the storages
above it (`_isp2026_hydro_cascade_inflows`), so every later step reads the combined series;
`false` keeps each storage's own trace, as the released model's storages receive it."""
function read_isp2026_hydro_inflow_sources(
    root::AbstractString,
    scenarios;
    tstep = 30,
    net_negative_hydro_inflow::Bool = true,
    cascade_hydro_inflow::Bool = true,
    reference_years = [5000],
)
    inflows = _isp2026_hydro_inflows(root, scenarios; tstep)
    if cascade_hydro_inflow
        inflows = _isp2026_hydro_cascade_inflows(inflows.gen, inflows.ess)
    end
    net_released = net_negative_hydro_inflow && 5000 in reference_years
    clock = (_, financial_year_start) -> _isp_hydro_clock_year(2026, financial_year_start)
    library =
        any(!=(5000), reference_years) ?
        (
            gen = _hydro_year_library(inflows.gen, clock; copy_rows = net_released),
            ess = _hydro_year_library(inflows.ess, clock; copy_rows = net_released),
        ) : nothing
    # NOTE: the released Poatina, Gordon, John Butters, Trevallyn, Mersey-Forth and Tumut
    # natural inflow traces hold negative rates, identical in all three scenario archives.
    # The released model sets no storage `Loss Rate` (evaporation, leakage), and no 2026 ISP
    # document explains the negative rates, so they are netted against nearby positive inflow
    # rather than passed through as negative generator inflow.
    if net_released
        _hydro_net_negative_series!(inflows.gen)
        _hydro_net_negative_series!(inflows.ess)
    end
    limits = _isp2026_hydro_annual_limits(root, scenarios)
    library === nothing ||
        (library = merge(library, (annual = _hydro_year_library(limits.annual, clock),)))
    return (
        gen = inflows.gen,
        ess = inflows.ess,
        annual = limits.annual,
        library,
        net_negative_hydro_inflow,
        cascade_hydro_inflow,
        seasonal_columns = limits.seasonal,
    )
end

"""Bind already-read 2026 ISP hydro sources to one static build's Generator and ESS rows."""
function _isp2026_bind_hydro_inflow_inputs(hydro_inputs::NamedTuple, ts::ParseISPtimeStatic)
    assets = _isp2026_hydro_assets(ts)
    ess_assets = _isp2026_ess_hydro_assets(ts)
    return merge(hydro_inputs, (; assets, ess_assets))
end

"""
Reject a window that starts before the first released inflow row. The scoped table would
otherwise open such a window at its first source row rather than at the window start.
"""
function _isp2026_hydro_require_window_start(hydro_inputs::NamedTuple, window::NamedTuple)
    for (label, inflows) in (("generator", hydro_inputs.gen), ("ESS", hydro_inputs.ess))
        isempty(inflows) && continue
        first_date = minimum(inflows.date)
        first_date <= window.dstart || throw(
            ArgumentError(
                "2026 ISP $(label) hydro inflow traces start on $(first_date), after " *
                "the start of window $(window.tag) at $(window.dstart).",
            ),
        )
    end
    return nothing
end

"""Require every published Generator/ESS member of each storage before capacity/`emax` apportionment; partial membership would overallocate water.
`_hydro_require_grouped_assets` separately rejects inflow groups with no static member."""
function _isp2026_hydro_require_complete_groups(ts::ParseISPtimeStatic)
    present_gen =
        Set(String(row.alias) for row in eachrow(ts.gen) if _is_hydro_generator(row.fuel))
    present_ess = Set(String(row.alias) for row in eachrow(ts.ess))
    incomplete = String[]
    for (members, present) in (
        (merge(HYDRO2026_TRACE_GENERATORS, HYDRO2026_CASCADE_ONLY_GENERATORS), present_gen),
        (HYDRO2026_ESS_TRACE_GENERATORS, present_ess),
    )
        for (trace_asset, aliases) in members
            absent =
                sort([String(alias) for alias in aliases if !(String(alias) in present)])
            (isempty(absent) || length(absent) == length(aliases)) && continue
            push!(incomplete, "$(trace_asset) is missing $(join(absent, ", "))")
        end
    end
    isempty(incomplete) || throw(
        ArgumentError(
            "2026 ISP hydro inflow groups are missing units the released model " *
            "attributes to them: " *
            join(sort(incomplete), "; ") *
            ".",
        ),
    )
    return nothing
end

"""Split one 2026 ISP ESS-fed inflow group's equivalent MW across its units by `emax`."""
function _isp2026_ess_append_inflows!(id_ess, scenario, date, value, assets, inflows)
    for group in unique(String.(assets.inflow_group))
        group_assets = assets[String.(assets.inflow_group) .== group, :]
        total_emax = sum(Float64.(group_assets.emax))
        total_emax > 0 || throw(
            ArgumentError("2026 ISP ESS hydro inflow group $(group) has zero total emax"),
        )
        group_inflows = inflows[String.(inflows.inflow_group) .== group, :]
        for inflow in eachrow(group_inflows)
            for asset in eachrow(group_assets)
                share = Float64(asset.emax) / total_emax
                push!(id_ess, Int(asset.id_ess))
                push!(scenario, Int(inflow.scenario))
                push!(date, DateTime(inflow.date))
                push!(value, Float64(inflow.equivalent_mw) * share)
            end
        end
    end
    return nothing
end

# NOTE: Every 2026 ISP Tasmanian daily trace skips 2042-06-28 and the Kuranda Weir half-hourly
# trace skips 2041-07-01 to 2041-08-03, in all three scenarios; the shared step schedule holds
# the previous row.
"""Build the 2026 ISP Generator hydro inflow schedule through the shared builder.

`hydro_inputs` holds the loaded sources and the `assets` bound from the same static build by
`_isp2026_bind_hydro_inflow_inputs`. `reference_year=5000` reads the released rolling sequence. Any other reference year reads
the hydrological year paired with it in Table 1 of the 2026 ISP PLEXOS Model Instructions
(for example, 2015 reads the 2006-07 dry year) in every target year."""
function build_isp2026_generator_hydro_inflow(
    problems::DataFrame,
    ts::ParseISPtimeStatic,
    hydro_inputs::NamedTuple;
    reference_year::Integer = 5000,
)
    # The release attributes each storage to its own generator set, so the shared Snowy
    # apportionment receives no rows.
    snowy = DataFrame(date = DateTime[], value = Float64[])
    assets = hydro_inputs.assets
    # Checked against the whole inflow table rather than the scoped one, so an orphaned
    # group is caught whichever window is asked for.
    _hydro_require_grouped_assets(assets, hydro_inputs.gen, "2026 ISP")
    if reference_year == 5000
        inflows = scope_hydro_inflows(hydro_inputs.gen, problems)
        annual = scope_hydro_annual(hydro_inputs.annual, problems)
    else
        hydro_year = _reference_hydro_year(hydro_inputs, 2026, reference_year)
        inflows = _reference_hydro_inflows(
            hydro_inputs.library.gen,
            problems,
            hydro_year;
            net = hydro_inputs.net_negative_hydro_inflow,
        )
        annual = _reference_hydro_annual(hydro_inputs.library.annual, problems, hydro_year)
    end
    return build_generator_hydro_inflow_schedule(problems, assets, inflows, annual, snowy)
end

# NOTE: the released model makes `Tantangara` the head storage of Snowy 2.0, whose members are
# `SNO2PH01` to `SNO2PH06`, and publishes its `Efficiency Incr` as 5.713 MW per m³/s.
# `HYDRO2026_ESS_TRACE_GENERATORS` and `HYDRO2026_ESS_TRACE_EFFICIENCY_MW_PER_M3S` carry that
# membership and coefficient the same way the generator-side tables above do.
"""Build 2026 ESS inflow with the shared writer, splitting Snowy 2.0 inflow across its units by `emax`.
Tantangara has no linked generator or dam share; the 2024 aggregate-Snowy `build_ess_hydro_inflow_schedule` apportionment does not apply.
`reference_year` selects the inflow as in `build_isp2026_generator_hydro_inflow`."""
function build_isp2026_ess_hydro_inflow(
    problems::DataFrame,
    ts::ParseISPtimeStatic,
    hydro_inputs::NamedTuple;
    reference_year::Integer = 5000,
)
    assets = hydro_inputs.ess_assets
    # Checked against the whole inflow table rather than the scoped one, so an orphaned
    # group is caught whichever window is asked for.
    _hydro_require_grouped_assets(assets, hydro_inputs.ess, "2026 ISP", "ESS unit")
    inflows =
        reference_year == 5000 ? scope_hydro_inflows(hydro_inputs.ess, problems) :
        _reference_hydro_inflows(
            hydro_inputs.library.ess,
            problems,
            _reference_hydro_year(hydro_inputs, 2026, reference_year);
            net = hydro_inputs.net_negative_hydro_inflow,
        )
    id_ess = Int[]
    scenario = Int[]
    date = DateTime[]
    value = Float64[]
    _isp2026_ess_append_inflows!(id_ess, scenario, date, value, assets, inflows)
    raw = _hydro_schedule_dataframe(:id_ess, id_ess, scenario, date, value)
    return _hydro_filter_problems(raw, problems, :id_ess)
end
