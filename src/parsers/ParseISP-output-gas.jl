"""Populate the four static gas tables using the shared persistent identity registry."""
function populate_gas_outputs!(ts::ParseISPtimeStatic, gas, registry::StaticIDRegistry)
    basin_ids = Dict{String,Int}()
    for (field, id_field) in (
        (:gas_basin, :id_gbas),
        (:gas_pipeline, :id_gpip),
        (:gas_processing, :id_gprc),
        (:gas_storage, :id_gsto),
    )
        rows = copy(getproperty(gas, field))
        allunique(rows.name) || throw(ArgumentError("Duplicate $(field) identities."))
        ids = static_ids!(registry, field, String.(rows.name))
        field == :gas_basin && (basin_ids = ids)
        rows[!, id_field] = [ids[name] for name in rows.name]
        if field == :gas_processing
            rows.id_gbas =
                [ismissing(key) ? missing : basin_ids[key] for key in rows.basin_key]
        end
        target = getfield(ts, field)
        empty!(target)
        append!(target, select(rows, propertynames(target)))
        sort!(target, id_field)
    end
    return nothing
end

"""Bind fixed source memberships to emitted Generator IDs as one row per site and generator, preserving overlapping limits.
Grouped units must have identical limit memberships before their IDs are deduplicated."""
function populate_gas_offtake!(ts, groups, generator_ids, registry, membership)
    member_ids = copy(generator_ids)
    if membership !== nothing
        for group in groupby(membership, :group_asset_key)
            signatures = [
                Set(name for (name, members) in groups if key in members) for
                key in group.member_asset_key
            ]
            allequal(signatures) || throw(
                ArgumentError(
                    "Generator group $(first(group.group_asset_key)) mixes gas-limit memberships.",
                ),
            )
            for member in group.member_asset_key
                member_ids[member] = generator_ids[first(group.group_asset_key)]
            end
        end
    end
    names = sort!(collect(keys(groups)))
    ids = static_ids!(registry, :gas_offtake, names)
    empty!(ts.gas_offtake)
    for name in names
        members = sort!(
            unique([member_ids[key] for key in groups[name] if haskey(member_ids, key)]),
        )
        for member in members
            push!(ts.gas_offtake, (ids[name], name, member))
        end
    end
    sort!(ts.gas_offtake, [:id_goft, :id_gen])
    return ids
end
