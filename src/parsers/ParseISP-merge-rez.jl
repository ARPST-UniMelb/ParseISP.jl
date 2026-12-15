const _REZ_VRE_TARGET_PREFIX = Dict("Utility-scale solar" => "LSPV_", "Wind" => "WIND_")
const _REZ_ESS_STATIC_SUM_COLS = (:capacity, :pmax, :lmax, :emax, :emax_nom)
const _REZ_ESS_STEP_SCHEDULES = Set((
    alt_names[:ess_pmax],
    alt_names[:ess_lmax],
    alt_names[:ess_emax],
    alt_names[:ess_capacity],
))
const _REZ_KNOWN_STATIC_STEMS = Set(alt_names[f] for f in fieldnames(ParseISPtimeStatic))
const _REZ_KNOWN_SCHEDULE_STEMS = Set(alt_names[f] for f in fieldnames(ParseISPtimeVarying))
const _REZ_POE_SCHEDULE_PREFIXES =
    Tuple(chopsuffix(alt_names[f], "_sched") * "_poe" for f in _POE_OUTPUT_FIELDS)

_is_known_static_stem(stem::AbstractString) = stem in _REZ_KNOWN_STATIC_STEMS

function _is_known_schedule_stem(stem::AbstractString)::Bool
    stem in _REZ_KNOWN_SCHEDULE_STEMS && return true
    endswith(stem, "_sched") || return false
    for prefix in _REZ_POE_SCHEDULE_PREFIXES
        startswith(stem, prefix) || continue
        digits = SubString(stem, length(prefix) + 1, length(stem) - 6)
        !isempty(digits) && all(isdigit, digits) && return true
    end
    return false
end

function _write_rez_table(path::AbstractString, df::DataFrame)::Nothing
    ext = lowercase(last(splitext(path)))
    if ext == ".csv"
        _write_csv_table(path, df)
    elseif ext == ".arrow"
        _write_arrow_table(path, df)
    else
        throw(ArgumentError("Unsupported dataset table format: $(path)."))
    end
    return nothing
end

function _normalize_tag_filter(values, prefix::AbstractString, label::AbstractString)
    values === nothing && return nothing
    result = Set{String}()
    for value in values
        text = strip(string(value))
        isempty(text) && throw(ArgumentError("$(label) filter entries must be non-empty."))
        push!(result, startswith(text, prefix) ? text : prefix * text)
    end
    return result
end

function _build_generator_rez_map(gen::DataFrame, bus_by_id::Dict{Int,String})
    id_map = Dict{Int,Int}()
    drop_ids = Set{Int}()
    grouped = Dict{Tuple{Int,String},Vector{Int}}()
    for index = 1:nrow(gen)
        tech = String(gen.tech[index])
        haskey(_REZ_VRE_TARGET_PREFIX, tech) || continue
        id_bus = Int(gen.id_bus[index])
        haskey(bus_by_id, id_bus) || throw(
            ArgumentError(
                "Generator $(gen.name[index]) (id_gen=$(gen.id_gen[index])) references " *
                "unknown id_bus=$(id_bus).",
            ),
        )
        push!(get!(grouped, (id_bus, tech), Int[]), index)
    end
    for ((id_bus, tech), indices) in grouped
        target_name = _REZ_VRE_TARGET_PREFIX[tech] * bus_by_id[id_bus]
        targets = [i for i in indices if String(gen.name[i]) == target_name]
        length(targets) == 1 || throw(
            ArgumentError(
                "Expected exactly one subregion row `$(target_name)` on id_bus=$(id_bus) " *
                "for $(tech); found $(length(targets)).",
            ),
        )
        length(indices) == 1 && continue
        target_id = Int(gen.id_gen[only(targets)])
        for i in indices
            id_gen = Int(gen.id_gen[i])
            id_map[id_gen] = target_id
            id_gen == target_id || push!(drop_ids, id_gen)
        end
    end
    return (; id_map, drop_ids)
end

function _build_ess_rez_map(ess::DataFrame, bus_by_id::Dict{Int,String})
    id_map = Dict{Int,Int}()
    drop_ids = Set{Int}()
    rename_to_parent = Dict{Int,String}()
    children_by_parent = Dict{Tuple{String,Int},Vector{Int}}()
    row_by_name_bus = Dict{Tuple{String,Int},Vector{Int}}()

    for index = 1:nrow(ess)
        name = String(ess.name[index])
        id_bus = Int(ess.id_bus[index])
        push!(get!(row_by_name_bus, (name, id_bus), Int[]), index)
        startswith(name, "STORAGE_") || continue
        haskey(bus_by_id, id_bus) || throw(
            ArgumentError(
                "ESS $(name) (id_ess=$(ess.id_ess[index])) references unknown id_bus=$(id_bus).",
            ),
        )
        m = match(r"^(STORAGE_.+)_([^_]+)$", name)
        m === nothing && continue
        bus_name = bus_by_id[id_bus]
        String(m.captures[2]) == bus_name && continue
        parent_name = "$(m.captures[1])_$(bus_name)"
        push!(get!(children_by_parent, (parent_name, id_bus), Int[]), index)
    end

    for ((parent_name, id_bus), child_indices) in children_by_parent
        parents = get(row_by_name_bus, (parent_name, id_bus), Int[])
        length(parents) <= 1 || throw(
            ArgumentError(
                "Found multiple parent ESS rows `$(parent_name)` on id_bus=$(id_bus).",
            ),
        )
        if length(parents) == 1
            target_id = Int(ess.id_ess[only(parents)])
            id_map[target_id] = target_id
        else
            # A split parent whose stock all lies in REZs has no bus row in :rez output;
            # keep its first child's row and ID as the merged subregion parent.
            target_idx = first(sort(child_indices; by = i -> Int(ess.id_ess[i])))
            target_id = Int(ess.id_ess[target_idx])
            rename_to_parent[target_id] = parent_name
        end
        for i in child_indices
            id_ess = Int(ess.id_ess[i])
            id_map[id_ess] = target_id
            id_ess == target_id || push!(drop_ids, id_ess)
        end
    end
    return (; id_map, drop_ids, rename_to_parent)
end

function _merge_static_table(
    df::DataFrame,
    id_col::Symbol,
    id_map::Dict{Int,Int},
    drop_ids::Set{Int},
    sum_cols;
    rename_to_parent::Dict{Int,String} = Dict{Int,String}(),
)::DataFrame
    present_cols = [col for col in sum_cols if col in propertynames(df)]
    sums = Dict{Tuple{Int,Symbol},Float64}()
    has_nonmissing = Set{Tuple{Int,Symbol}}()
    for row in eachrow(df)
        target = get(id_map, Int(row[id_col]), nothing)
        target === nothing && continue
        for col in present_cols
            value = row[col]
            value === missing && continue
            key = (target, col)
            push!(has_nonmissing, key)
            sums[key] = get(sums, key, 0.0) + Float64(value)
        end
    end
    keep_cols = [name for name in propertynames(df) if name != :id_rez]
    merged = df[.!(in.(Int.(df[!, id_col]), Ref(drop_ids))), keep_cols]
    if !isempty(rename_to_parent)
        merged.name = String.(merged.name)
        :alias in propertynames(merged) && (merged.alias = String.(merged.alias))
    end
    for col in present_cols
        any(key -> key[2] == col, has_nonmissing) || continue
        merged[!, col] = [v === missing ? missing : Float64(v) for v in merged[!, col]]
    end
    for index = 1:nrow(merged)
        asset_id = Int(merged[index, id_col])
        if haskey(rename_to_parent, asset_id)
            parent_name = rename_to_parent[asset_id]
            merged.name[index] = parent_name
            :alias in propertynames(merged) && (merged.alias[index] = parent_name)
        end
        for col in present_cols
            key = (asset_id, col)
            key in has_nonmissing && (merged[index, col] = sums[key])
        end
    end
    return merged
end

function _merge_step_series(
    piece_histories::Dict{Int,Vector{Tuple{DateTime,Float64}}},
)::Vector{Tuple{DateTime,Float64}}
    all_dates_set = Set{DateTime}()
    histories = Vector{Vector{Tuple{DateTime,Float64}}}()
    sizehint!(histories, length(piece_histories))
    for (piece_id, pairs) in piece_histories
        sort!(pairs; by = first)
        for j = 2:length(pairs)
            pairs[j][1] == pairs[j-1][1] && throw(
                ArgumentError(
                    "Duplicate schedule timestamp $(pairs[j][1]) for asset id=$(piece_id).",
                ),
            )
        end
        for (dt, _) in pairs
            push!(all_dates_set, dt)
        end
        push!(histories, pairs)
    end
    all_dates = sort!(collect(all_dates_set))
    cursors = ones(Int, length(histories))
    active = zeros(Float64, length(histories))
    result = Tuple{DateTime,Float64}[]
    sizehint!(result, length(all_dates))
    previous = nothing
    for dt in all_dates
        total = 0.0
        @inbounds for k in eachindex(histories)
            pairs = histories[k]
            c = cursors[k]
            while c <= length(pairs) && pairs[c][1] <= dt
                active[k] = pairs[c][2]
                c += 1
            end
            cursors[k] = c
            total += active[k]
        end
        # Absorb ~1e-12 MW Float64 regrouping noise between consecutive summed step totals;
        # steps differing by more than 1e-9 MW are retained.
        previous !== nothing && abs(total - previous) <= 1.0e-9 && continue
        push!(result, (dt, total))
        previous = total
    end
    return result
end

function _merge_step_schedule(
    df::DataFrame,
    id_col::Symbol,
    id_map::Dict{Int,Int},
)::DataFrame
    (isempty(df) || isempty(id_map)) && return copy(df)

    ids = Vector{Int}(df[!, id_col])
    scenarios = Vector{Int}(df.scenario)
    dates = Vector{DateTime}(df.date)
    vals = Vector{Float64}(df.value)

    keep_indices = Int[]
    grouped = Dict{Tuple{Int,Int},Dict{Int,Vector{Tuple{DateTime,Float64}}}}()
    @inbounds for i in eachindex(ids)
        orig_id = ids[i]
        target_id = get(id_map, orig_id, 0)
        if target_id == 0
            push!(keep_indices, i)
            continue
        end
        pieces = get!(grouped, (target_id, scenarios[i])) do
            Dict{Int,Vector{Tuple{DateTime,Float64}}}()
        end
        series = get!(pieces, orig_id) do
            Tuple{DateTime,Float64}[]
        end
        push!(series, (dates[i], vals[i]))
    end

    out_ids = ids[keep_indices]
    out_scenarios = scenarios[keep_indices]
    out_dates = dates[keep_indices]
    out_values = vals[keep_indices]

    for gkey in sort!(collect(keys(grouped)))
        target_id, sc = gkey
        for (dt, val) in _merge_step_series(grouped[gkey])
            push!(out_ids, target_id)
            push!(out_scenarios, sc)
            push!(out_dates, dt)
            push!(out_values, val)
        end
    end

    out = DataFrame(
        :id => zeros(Int, length(out_ids)),
        id_col => out_ids,
        :scenario => out_scenarios,
        :date => out_dates,
        :value => out_values,
    )
    sort!(out, [id_col, :scenario, :date])
    out.id = collect(1:nrow(out))
    return out
end

function _merge_dense_schedule(
    df::DataFrame,
    id_col::Symbol,
    id_map::Dict{Int,Int},
)::DataFrame
    (isempty(df) || isempty(id_map)) && return copy(df)

    mapped = [get(id_map, Int(x), 0) for x in df[!, id_col]]
    is_vre = mapped .!= 0
    keep = df[.!is_vre, [id_col, :scenario, :date, :value]]
    vre = DataFrame(
        id_col => mapped[is_vre],
        :scenario => df.scenario[is_vre],
        :date => df.date[is_vre],
        :value => df.value[is_vre],
    )
    summed = combine(groupby(vre, [id_col, :scenario, :date]), :value => sum => :value)
    out = vcat(keep, summed)
    sort!(out, [id_col, :scenario, :date])
    insertcols!(out, 1, :id => collect(1:nrow(out)))
    return out
end

function _discover_schedule_dirs(
    input_root::AbstractString;
    reftrace_filter::Union{Nothing,Set{String}},
    schedule_filter::Union{Nothing,Set{String}},
)::Vector{String}
    dirs = String[]
    for (root, subdirs, _) in walkdir(input_root)
        for sub in subdirs
            startswith(sub, "schedule-") || continue
            ref_tag = basename(root)
            reftrace_filter !== nothing && !(ref_tag in reftrace_filter) && continue
            schedule_filter !== nothing && !(sub in schedule_filter) && continue
            push!(dirs, joinpath(root, sub))
        end
    end
    sort!(dirs)
    return dirs
end

"""Merge a REZ-resolution (`spatial_resolution=:rez`) dataset at `input_root` into the
15-node `:subregion` layout under `output_root` (default `"<input_root>-merged"`).

Only supported ParseISP static (`ParseISPtimeStatic`) and schedule (`ParseISPtimeVarying`
and per-POE) files in `.csv` or `.arrow` format are processed; other files in `input_root`
are ignored:
- Utility solar (`Utility-scale solar`) and wind (`Wind`) `Generator` rows sum by
  `(id_bus, tech)` onto their `LSPV_<bus>` or `WIND_<bus>` row (preserving its standard
  `id_gen`), and `Generator.id_rez` is removed.
- Split `STORAGE_<family>_<hours>H_<REZ>` `ESS` rows merge onto their
  `STORAGE_<family>_<hours>H_<bus>` parent (preserving its `id_ess` when present), and
  `ESS.id_rez` is removed.
- `Generator_pmax_sched` sums VRE piece traces per `(id_gen, scenario, date)` without
  coalescing timestamps; `Generator_capacity_sched` and
  `ESS_{pmax,lmax,emax,capacity}_sched` sum step schedules over the union of change dates
  and coalesce consecutive equal values.
- All other supported static and schedule files present in `input_root` are copied
  unchanged.

Set `static_root` (default `input_root`) to the base REZ dataset when merging a partial
schedule directory that omits `Bus`, `Generator`, and `ESS`. Optional `reftrace` (for
example `[2017]` or `["ref2017"]`) and `schedules` (for example `[2030]`,
`["schedule-2030"]`, or `["schedule-28062030-03072030"]`) restrict which schedule windows
are processed. Existing files in `output_root` are kept unless `overwrite=true`. Returns
`output_root`."""
function merge_rez_to_subregion(
    input_root::AbstractString,
    output_root::AbstractString = "$(rstrip(String(input_root), ('/', '\\')))-merged";
    static_root::AbstractString = input_root,
    reftrace::Union{Nothing,AbstractVector} = nothing,
    schedules::Union{Nothing,AbstractVector} = nothing,
    overwrite::Bool = false,
)::String
    isdir(input_root) ||
        throw(ArgumentError("Input dataset directory does not exist: $(input_root)."))
    isdir(static_root) ||
        throw(ArgumentError("Static dataset directory does not exist: $(static_root)."))
    abspath(input_root) == abspath(output_root) && throw(
        ArgumentError("output_root must differ from input_root: $(abspath(input_root))."),
    )
    abspath(static_root) == abspath(output_root) && throw(
        ArgumentError("output_root must differ from static_root: $(abspath(static_root))."),
    )

    bus_path = _table_path(joinpath(static_root, alt_names[:bus]))
    bus_path === nothing &&
        throw(ArgumentError("Static dataset has no Bus.csv or Bus.arrow: $(static_root)."))
    bus = read_table(bus_path)
    bus_by_id = Dict(Int(row.id_bus) => String(row.name) for row in eachrow(bus))

    gen_path = _table_path(joinpath(static_root, alt_names[:gen]))
    ess_path = _table_path(joinpath(static_root, alt_names[:ess]))
    gen_ref = gen_path === nothing ? nothing : read_table(gen_path)
    ess_ref = ess_path === nothing ? nothing : read_table(ess_path)

    has_id_rez =
        (gen_ref !== nothing && :id_rez in propertynames(gen_ref)) ||
        (ess_ref !== nothing && :id_rez in propertynames(ess_ref))
    has_id_rez || throw(
        ArgumentError(
            "Static dataset at $(static_root) does not look like a REZ-resolution dataset " *
            "(neither Generator nor ESS has an `id_rez` column).",
        ),
    )

    gen_plan =
        gen_ref === nothing ? (; id_map = Dict{Int,Int}(), drop_ids = Set{Int}()) :
        _build_generator_rez_map(gen_ref, bus_by_id)
    ess_plan =
        ess_ref === nothing ?
        (;
            id_map = Dict{Int,Int}(),
            drop_ids = Set{Int}(),
            rename_to_parent = Dict{Int,String}(),
        ) : _build_ess_rez_map(ess_ref, bus_by_id)

    reftrace_filter = _normalize_tag_filter(reftrace, "ref", "reftrace")
    schedule_filter = _normalize_tag_filter(schedules, "schedule-", "schedules")
    schedule_dirs = _discover_schedule_dirs(input_root; reftrace_filter, schedule_filter)
    if (reftrace_filter !== nothing || schedule_filter !== nothing) &&
       isempty(schedule_dirs)
        throw(
            ArgumentError(
                "No schedule directories matched reftrace=$(repr(reftrace)) and " *
                "schedules=$(repr(schedules)) under $(input_root).",
            ),
        )
    end

    # Merge or copy supported top-level static tables present in input_root.
    for entry in sort(readdir(input_root))
        src = joinpath(input_root, entry)
        isfile(src) || continue
        stem, ext = splitext(entry)
        lowercase(ext) in (".csv", ".arrow") && _is_known_static_stem(stem) || continue
        dst = joinpath(output_root, entry)
        isfile(dst) && !overwrite && continue
        mkpath(output_root)
        if stem == alt_names[:gen]
            merged = _merge_static_table(
                read_table(src),
                :id_gen,
                gen_plan.id_map,
                gen_plan.drop_ids,
                (:capacity, :pmax),
            )
            _write_rez_table(dst, merged)
        elseif stem == alt_names[:ess]
            merged = _merge_static_table(
                read_table(src),
                :id_ess,
                ess_plan.id_map,
                ess_plan.drop_ids,
                _REZ_ESS_STATIC_SUM_COLS;
                rename_to_parent = ess_plan.rename_to_parent,
            )
            _write_rez_table(dst, merged)
        else
            cp(src, dst; force = true)
        end
    end

    # Merge or copy supported schedule tables in each selected schedule directory.
    for src_dir in schedule_dirs
        dst_dir = joinpath(output_root, relpath(src_dir, input_root))
        for entry in sort(readdir(src_dir))
            src = joinpath(src_dir, entry)
            isfile(src) || continue
            stem, ext = splitext(entry)
            lowercase(ext) in (".csv", ".arrow") && _is_known_schedule_stem(stem) ||
                continue
            dst = joinpath(dst_dir, entry)
            isfile(dst) && !overwrite && continue
            mkpath(dst_dir)
            if stem == alt_names[:gen_pmax]
                merged = _merge_dense_schedule(read_table(src), :id_gen, gen_plan.id_map)
                _write_rez_table(dst, merged)
            elseif stem == alt_names[:gen_capacity]
                merged = _merge_step_schedule(read_table(src), :id_gen, gen_plan.id_map)
                _write_rez_table(dst, merged)
            elseif stem in _REZ_ESS_STEP_SCHEDULES
                merged = _merge_step_schedule(read_table(src), :id_ess, ess_plan.id_map)
                _write_rez_table(dst, merged)
            else
                cp(src, dst; force = true)
            end
        end
    end

    return String(output_root)
end
