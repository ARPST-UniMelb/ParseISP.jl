function _isp2026_core_model_capacity_index(core_model_capacity, scenario_ids)
    model_index = Dict{
        Tuple{Int,Int,String},
        NamedTuple{(:installed_capacity_mw, :max_units_built_mw),Tuple{Float64,Float64}},
    }()
    model_generators = Dict{Int,Set{String}}()
    for scenario in scenario_ids
        haskey(core_model_capacity, scenario) || throw(
            ArgumentError("2026 ISP Core model capacity is missing scenario $(scenario)."),
        )
        table = core_model_capacity[scenario]
        _require_columns(
            table,
            (
                :scenario,
                :financial_year_start,
                :generator,
                :installed_capacity_mw,
                :max_units_built_mw,
            ),
            "2026 ISP Core PLEXOS generator capacity",
        )
        generators = Set{String}()
        for row in eachrow(table)
            Int(row.scenario) == scenario || throw(
                ArgumentError(
                    "2026 ISP Core model capacity row for `$(row.generator)` carries " *
                    "scenario $(row.scenario), expected $(scenario).",
                ),
            )
            generator = String(row.generator)
            push!(generators, generator)
            key = (scenario, Int(row.financial_year_start), generator)
            haskey(model_index, key) && throw(
                ArgumentError(
                    "2026 ISP Core model capacity contains duplicate identity $(key).",
                ),
            )
            installed = Float64(row.installed_capacity_mw)
            max_built = Float64(row.max_units_built_mw)
            isfinite(installed) && installed >= 0.0 || throw(
                ArgumentError(
                    "2026 ISP Core model capacity has invalid installed MW for $(key).",
                ),
            )
            isfinite(max_built) && max_built >= 0.0 || throw(
                ArgumentError(
                    "2026 ISP Core model capacity has invalid Max Units Built MW for $(key).",
                ),
            )
            model_index[key] =
                (installed_capacity_mw = installed, max_units_built_mw = max_built)
        end
        model_generators[scenario] = generators
    end
    return model_index, model_generators
end

function _isp2026_apply_distributed_solar_targets!(
    subregion_targets::DataFrame,
    rez_targets::DataFrame,
    subregion_values::AbstractDict,
    core_rez_capacity::AbstractDict,
    inventory_rows,
    model_capacity_index,
    requested_fys = nothing,
)
    relevant_keys = [
        key for key in keys(subregion_values) if key[4] == :solar &&
            key[3] in _ISP26_DISTRIBUTED_SOLAR_SUBREGIONS &&
            (requested_fys === nothing || key[2] in requested_fys)
    ]
    isempty(relevant_keys) && return DataFrame()

    scenario_ids = sort!(unique([Int(key[1]) for key in relevant_keys]))
    model_index, model_generators = model_capacity_index(scenario_ids)

    rez_financial_years = Dict(
        Int(scenario) =>
            Set(_core_outlook_fy_starts(table, "isp2026_core_rez_generation_capacity"))
        for (scenario, table) in core_rez_capacity
    )
    project_records = [
        record for record in inventory_rows if
        record.technology == :solar && record.rez === missing
    ]
    guthries = filter(
        record -> record.asset_key == "Guthries Gap Solar Power Station",
        inventory_rows,
    )
    function model_generator(record, scenario::Int)
        aliases = unique([
            String(alias) for
            alias in (record.asset_key, record.station) if alias !== missing
        ])
        matches = filter(alias -> alias in model_generators[scenario], aliases)
        length(matches) == 1 || throw(
            ArgumentError(
                "2026 ISP solar project `$(record.asset_key)` maps to $(length(matches)) " *
                "Core PLEXOS generators in scenario $(scenario); expected exactly one.",
            ),
        )
        return only(matches)
    end

    function lookup_model(scenario::Int, fy::Int, name::String, label::AbstractString)
        model_key = (scenario, fy, name)
        haskey(model_index, model_key) || throw(
            ArgumentError(
                "2026 ISP Core model capacity is missing $(label) identity $(model_key).",
            ),
        )
        return model_index[model_key]
    end

    function project_model_mw(record, scenario::Int, fy::Int, label::AbstractString)
        generator = get!(model_generator_by_asset, (scenario, record.asset_key)) do
            model_generator(record, scenario)
        end
        return lookup_model(scenario, fy, generator, label).installed_capacity_mw
    end

    project_records_by_subregion = Dict{String,Vector{eltype(project_records)}}()
    for record in project_records
        push!(
            get!(project_records_by_subregion, record.subregion, eltype(project_records)[]),
            record,
        )
    end
    model_generator_by_asset = Dict{Tuple{Int,String},String}()

    subregion_target_indices = Dict(
        (
            Int(subregion_targets.scenario[index]),
            Int(subregion_targets.financial_year_start[index]),
            String(subregion_targets.subregion[index]),
            Symbol(subregion_targets.technology[index]),
        ) => index for index in axes(subregion_targets, 1)
    )

    distributed_trace_keys = Set(keys(_ISP26_DISTRIBUTED_SOLAR_PROFILE_SUBREGIONS))
    rez_capacity_by_bucket = Dict{Tuple{Int,Int,String},Float64}()
    distributed_target_index = Dict{Tuple{Int,Int,String,String},Int}()
    for index in axes(rez_targets, 1)
        Symbol(rez_targets.technology[index]) == :solar || continue
        scenario = Int(rez_targets.scenario[index])
        fy = Int(rez_targets.financial_year_start[index])
        subregion = String(rez_targets.subregion[index])
        rez = String(rez_targets.rez[index])
        if rez in distributed_trace_keys
            get!(distributed_target_index, (scenario, fy, subregion, rez), index)
        else
            bucket = (scenario, fy, subregion)
            rez_capacity_by_bucket[bucket] =
                get(rez_capacity_by_bucket, bucket, 0.0) +
                Float64(rez_targets.capacity_mw[index])
        end
    end

    odr_candidates = Dict{Tuple{Int,String},Set{String}}()
    census = DataFrame(
        scenario = Int[],
        financial_year_start = Int[],
        subregion = String[],
        total_capacity_mw = Float64[],
        rez_capacity_mw = Float64[],
        project_capacity_mw = Float64[],
        derived_capacity_mw = Float64[],
        max_units_built_mw = Float64[],
    )
    trace_by_subregion = Dict(
        subregion => trace_key for
        (trace_key, subregion) in _ISP26_DISTRIBUTED_SOLAR_PROFILE_SUBREGIONS
    )
    for key in sort!(relevant_keys)
        scenario, fy, subregion, _ = key
        fy in rez_financial_years[scenario] || continue
        project_mw = 0.0
        for record in
            get(project_records_by_subregion, subregion, eltype(project_records)[])
            project_mw += project_model_mw(record, scenario, fy, "project")
        end

        total_mw = subregion_values[key][1]
        if !isempty(guthries) && subregion in ("CQ", "SQ")
            guthries_mw = project_model_mw(only(guthries), scenario, fy, "Guthries Gap")
            total_mw += subregion == "CQ" ? guthries_mw : -guthries_mw
            subregion_targets[subregion_target_indices[key], :capacity_mw] = total_mw
        end
        rez_mw = get(rez_capacity_by_bucket, (scenario, fy, subregion), 0.0)
        raw = total_mw - rez_mw - project_mw
        candidate_names = get!(odr_candidates, (scenario, subregion)) do
            prefix = "$(subregion) SAT - Distributed Resources Area"
            filter(name -> startswith(name, prefix), model_generators[scenario])
        end
        isempty(candidate_names) && throw(
            ArgumentError(
                "2026 ISP Core model capacity has no ODR solar candidate for " *
                "scenario $(scenario), subregion $(subregion).",
            ),
        )
        max_built_mw = sum(
            lookup_model(scenario, fy, name, "ODR").max_units_built_mw for
            name in candidate_names;
            init = 0.0,
        )
        # A leftover of any size is Distributed Resources MW on the subregion's own
        # trace, up to the PLEXOS Max Units Built. A shortfall leaves it at 0 MW. The
        # utility-VRE gate resolves what remains, including any residual in subregions
        # omitted from `_ISP26_DISTRIBUTED_SOLAR_PROFILE_SUBREGIONS` (NQ and SESA).
        derived_mw =
            haskey(trace_by_subregion, subregion) ? clamp(raw, 0.0, max_built_mw) : 0.0
        push!(
            census,
            (
                scenario,
                fy,
                subregion,
                total_mw,
                rez_mw,
                project_mw,
                derived_mw,
                max_built_mw,
            ),
        )
        derived_mw > 0.0 || continue
        trace_key = trace_by_subregion[subregion]
        target_index =
            get(distributed_target_index, (scenario, fy, subregion, trace_key), nothing)
        target_index === nothing && throw(
            ArgumentError(
                "2026 ISP distributed solar trace `$(trace_key)` has no target row for " *
                "scenario $(scenario), FY $(fy), subregion $(subregion).",
            ),
        )
        rez_targets[target_index, :capacity_mw] = derived_mw
    end
    return census
end

function _isp2026_vre_inventory_columns(inventory)
    required(names) =
        _isp_column(inventory, names, :isp2026_named_asset_inventory; required = true)
    return required(_ISP26_IASR_COLUMNS),
    required(("Power Station",)),
    required(("Technology Type",))
end

function _isp2026_vre_inventory_context(inventory::DataFrame, identity, target_buckets)
    iasr_column, station_column, technology_column =
        _isp2026_vre_inventory_columns(inventory)
    source = :isp2026_named_asset_inventory
    subregion_column = _isp_column(inventory, ("Sub-region",), source; required = true)
    status_column = _isp_column(inventory, ("Status",), source; required = true)
    rez_id_column = _isp_column(inventory, ("REZ ID",), source)
    rez_name_column = _isp_column(inventory, ("REZ Location", "REZ Name"), source)
    inventory_rows = NamedTuple[]
    rez_location_mismatches = DataFrame(
        asset_key = String[],
        source_row = Union{Missing,Int}[],
        rez_id = String[],
        source_location = String[],
        canonical_location = Union{Missing,String}[],
        mapped_rez_id = Union{Missing,String}[],
        reason = Symbol[],
    )
    not_applicable = ("-", "Non-REZ", "N/A", "None", "Not Applicable")
    seen_inventory_ids = Set{String}()
    for row in axes(inventory, 1)
        crosswalk = _isp2026_vre_inventory_crosswalk(inventory[row, technology_column])
        crosswalk === nothing && continue
        asset_key = _isp2026_key(inventory[row, iasr_column], inventory, row, source)
        asset_key in seen_inventory_ids && throw(
            ArgumentError(
                "2026 ISP inventory contains duplicate VRE IASR identity `$(asset_key)`. ",
            ),
        )
        push!(seen_inventory_ids, asset_key)
        subregion = _isp_optional_text(inventory[row, subregion_column])
        subregion === missing && throw(
            ArgumentError(
                "2026 ISP VRE inventory identity `$(asset_key)` has no Sub-region.",
            ),
        )
        source_subregion = String(subregion)
        raw_rez =
            rez_id_column === nothing ? missing :
            _isp_optional_text(inventory[row, rez_id_column])
        # Guthries Gap is the released Q6 row labelled SQ; canonical Q6/Fitzroy is CQ.
        # Only this identity is corrected; raw source rows remain unchanged.
        subregion =
            if asset_key == "Guthries Gap Solar Power Station" &&
               isequal(raw_rez, "Q6") &&
               source_subregion == "SQ"
                "CQ"
            else
                source_subregion
            end
        bucket = (String(subregion), crosswalk.schedule_technology)
        bucket in target_buckets || throw(
            ArgumentError(
                "2026 ISP VRE inventory identity `$(asset_key)` maps to unsupported " *
                "bucket $(bucket).",
            ),
        )
        station = _isp_optional_text(inventory[row, station_column])
        status = _isp_optional_text(inventory[row, status_column])
        rez = missing
        if raw_rez !== missing && !(raw_rez in not_applicable)
            haskey(identity.by_id, String(raw_rez)) || throw(
                ArgumentError(
                    "2026 ISP VRE inventory identity `$(asset_key)` references unknown REZ `$(raw_rez)`. ",
                ),
            )
            rez = String(raw_rez)
        end
        raw_name =
            rez_name_column === nothing ? missing :
            _isp_optional_text(inventory[row, rez_name_column])
        # HAYMSF1 reports Q10 with location Isaac while canonical Q10 is Collinsville.
        # The validated REZ ID remains authoritative and the source label is retained.
        if raw_name !== missing && !in(String(raw_name), not_applicable)
            name = String(raw_name)
            push_mismatch(reason, mapped_rez_id = missing) = push!(
                rez_location_mismatches,
                (
                    asset_key = asset_key,
                    source_row = _utility_vre_source_row(inventory, row),
                    rez_id = String(rez),
                    source_location = name,
                    canonical_location = identity.by_id[rez].name,
                    mapped_rez_id = mapped_rez_id,
                    reason = reason,
                ),
            )
            if name in identity.ambiguous_names
                rez === missing && throw(
                    ArgumentError(
                        "2026 ISP VRE inventory identity `$(asset_key)` references ambiguous REZ name `$(raw_name)` without a REZ ID. ",
                    ),
                )
                push_mismatch(:ambiguous_source_location)
            else
                mapped_name = get(identity.by_name, name, nothing)
                if mapped_name === nothing
                    rez === missing && throw(
                        ArgumentError(
                            "2026 ISP VRE inventory identity `$(asset_key)` references unknown REZ name `$(raw_name)`. ",
                        ),
                    )
                    push_mismatch(:unknown_source_location)
                elseif rez === missing
                    rez = mapped_name
                elseif rez != mapped_name
                    push_mismatch(
                        :source_location_maps_to_different_rez,
                        String(mapped_name),
                    )
                end
            end
        end
        rez !== missing && identity.by_id[rez].subregion == String(subregion) ||
            rez === missing ||
            throw(
                ArgumentError(
                    "2026 ISP VRE inventory identity `$(asset_key)` maps to REZ `$(rez)` in " *
                    "subregion `$(identity.by_id[rez].subregion)`, not `$(subregion)`. ",
                ),
            )
        capacity_mw =
            status == "Existing" ?
            _core_outlook_mw(
                _isp2026_value(
                    inventory,
                    row,
                    _ISP26_GENERATOR_FIELDS.pmax,
                    :isp2026_named_asset_inventory,
                    :capacity_mw,
                ),
                inventory,
                row,
                "isp2026_named_asset_inventory",
                :capacity_mw,
            ) : missing
        push!(
            inventory_rows,
            (
                asset_key = asset_key,
                station = station,
                subregion = String(subregion),
                technology = crosswalk.schedule_technology,
                status = status,
                rez = rez,
                capacity_mw = capacity_mw,
                source_row = _utility_vre_source_row(inventory, row),
            ),
        )
    end
    return (
        inventory_rows = inventory_rows,
        rez_location_mismatches = rez_location_mismatches,
    )
end
