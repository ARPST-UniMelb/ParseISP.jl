function _isp2026_vpp_ess_properties(
    battery::DataFrame,
    label::AbstractString;
    evidence = normalize_isp2026_ess_sources(battery, DataFrame(), DataFrame()),
)
    join_key = "VPP (aggregated ESS) - $(label)"
    matches = evidence[
        (evidence.source_family .== :battery_storage_properties) .& (String.(
            evidence.join_key,
        ) .== join_key),
        :,
    ]
    nrow(matches) == 1 || throw(
        ArgumentError(
            "2026 ISP Storage properties has $(nrow(matches)) row(s) for `$(join_key)`; " *
            "expected exactly one.",
        ),
    )
    return only(eachrow(matches))
end

function _isp2026_storage_outlook_category(
    table::DataFrame,
    column_candidates,
    category::AbstractString,
    source_label::Symbol,
)::DataFrame
    column = _isp_column(table, column_candidates, source_label; required = true)
    selected = table[String.(table[!, column]) .== category, :]
    isempty(selected) &&
        throw(ArgumentError("2026 ISP $(source_label) has no `$(category)` rows."))
    return selected
end

function _isp2026_subregion_values(
    table::DataFrame,
    subregion_col::Symbol,
    value_col::Symbol,
    label::AbstractString,
)::Dict{String,Float64}
    hasproperty(table, value_col) ||
        throw(ArgumentError("2026 ISP $(label) has no `$(value_col)` column."))
    result = Dict{String,Float64}()
    for row in eachrow(table)
        subregion = String(row[subregion_col])
        haskey(result, subregion) &&
            throw(ArgumentError("2026 ISP $(label) has duplicate `$(subregion)` rows."))
        value = row[value_col]
        value === missing && throw(
            ArgumentError(
                "2026 ISP $(label) is missing `$(value_col)` for subregion `$(subregion)`.",
            ),
        )
        result[subregion] = Float64(value)
    end
    return result
end

function _isp2026_coordinated_cer_tables(capacity_table, energy_table)
    capacity = _isp2026_storage_outlook_category(
        capacity_table,
        ("storage category",),
        "Coordinated CER storage",
        :core_storage_capacity_outlook,
    )
    energy = _isp2026_storage_outlook_category(
        energy_table,
        ("Technology",),
        "Coordinated CER storage",
        :core_storage_energy_outlook,
    )
    return capacity, energy
end

function _isp2026_coordinated_cer_baseline(baseline_capacity, baseline_energy)
    capacity, energy = _isp2026_coordinated_cer_tables(baseline_capacity, baseline_energy)
    baseline_fy = Symbol(first(_ISP26_FY_2026_2050))
    power_by_subregion =
        _isp2026_subregion_values(capacity, :Subregion, baseline_fy, "storage outlook")
    energy_by_subregion = Dict(
        subregion => value * 1000.0 for (subregion, value) in
        _isp2026_subregion_values(energy, :Subregion, baseline_fy, "storage outlook")
    )
    return power_by_subregion, energy_by_subregion
end

function _isp2026_build_vpp_ess_rows(
    prefix::AbstractString,
    properties,
    power_by_subregion::AbstractDict{String,Float64},
    energy_by_subregion::AbstractDict{String,Float64},
    bus_rows::DataFrame,
    bus_ids::AbstractDict{<:AbstractString,<:Integer};
    max_soc::Real = 1.0,
)::DataFrame
    rows = NamedTuple[]
    for bus in eachrow(sort(bus_rows, :output_order))
        subregion = String(bus.name)
        for (label, dict) in
            (("capacity", power_by_subregion), ("energy", energy_by_subregion))
            haskey(dict, subregion) || throw(
                ArgumentError(
                    "2026 ISP $(prefix) has no $(label) value for subregion `$(subregion)`.",
                ),
            )
        end
        asset_key = "$(prefix)_$(subregion)"
        push!(
            rows,
            merge(
                (output_order = length(rows) + 1,),
                _storage_ess_row_fields(
                    asset_key,
                    properties,
                    power_by_subregion[subregion],
                    power_by_subregion[subregion],
                    energy_by_subregion[subregion] * max_soc,
                    bus,
                    bus_ids[subregion];
                    tech = "BESS",
                    type = "SHALLOW",
                    class = _ESS_CLASS_CONVENTIONS.vpp,
                    investment = false,
                ),
            ),
        )
    end
    return DataFrame(rows)
end

"""Build the `VPP_CER_<subregion>` ESS rows, each combining battery and V2G, with `active=true`, `investment=false`, and `n=1`.
Static capability uses the shared Step Change baseline; `ESS_pmax_sched`, `ESS_lmax_sched`, and `ESS_emax_sched` carry each scenario and FY.
No `ESS_n_sched` row counts this capability, and the unsupported `emax_nom`, `emax_derating_ann`, and `emax_derating_const` stay `missing`."""
function build_isp2026_coordinated_cer_ess_rows(
    battery::DataFrame,
    baseline_capacity::DataFrame,
    baseline_energy::DataFrame,
    bus_rows::DataFrame,
    bus_ids::AbstractDict{<:AbstractString,<:Integer};
    properties = _isp2026_vpp_ess_properties(battery, "Coordinated CER"),
)::DataFrame
    power_by_subregion, energy_by_subregion =
        _isp2026_coordinated_cer_baseline(baseline_capacity, baseline_energy)
    return _isp2026_build_vpp_ess_rows(
        "VPP_CER",
        properties,
        power_by_subregion,
        energy_by_subregion,
        bus_rows,
        bus_ids;
        max_soc = Float64(properties.maximum_state_of_charge),
    )
end

"""Build coordinated-CER ESS capacity/energy trajectories for each requested scenario and
modelled financial year. `emax` is the outlook energy limited to `max_soc`."""
function build_isp2026_coordinated_cer_trajectories(
    core_storage_capacity::AbstractDict{<:Integer,DataFrame},
    core_storage_energy::AbstractDict{<:Integer,DataFrame},
    bus_rows::DataFrame,
    max_soc::Real,
)::DataFrame
    subregions = String.(bus_rows.name)
    rows = NamedTuple[]
    output_order = 0
    for (scenario_id, capacity_table) in core_storage_capacity
        haskey(core_storage_energy, scenario_id) || throw(
            ArgumentError(
                "2026 ISP Coordinated CER storage energy outlook is missing scenario " *
                "$(scenario_id).",
            ),
        )
        capacity, energy = _isp2026_coordinated_cer_tables(
            select_isp2026_odp(capacity_table),
            select_isp2026_odp(core_storage_energy[scenario_id]),
        )
        capacity_by_subregion =
            Dict(String(row.Subregion) => row for row in eachrow(capacity))
        energy_by_subregion = Dict(String(row.Subregion) => row for row in eachrow(energy))
        for subregion in subregions
            haskey(capacity_by_subregion, subregion) || throw(
                ArgumentError(
                    "2026 ISP Coordinated CER storage capacity outlook has no row for " *
                    "subregion `$(subregion)`.",
                ),
            )
            haskey(energy_by_subregion, subregion) || throw(
                ArgumentError(
                    "2026 ISP Coordinated CER storage energy outlook has no row for " *
                    "subregion `$(subregion)`.",
                ),
            )
            capacity_row = capacity_by_subregion[subregion]
            energy_row = energy_by_subregion[subregion]
            asset_key = "VPP_CER_$(subregion)"
            for financial_year in _ISP26_FY_2026_2050
                fy_column = Symbol(financial_year)
                (
                    hasproperty(capacity_row, fy_column) &&
                    hasproperty(energy_row, fy_column)
                ) || continue
                power = capacity_row[fy_column]
                (power === missing) && continue
                energy_value = energy_row[fy_column]
                (energy_value === missing) && continue
                output_order += 1
                push!(
                    rows,
                    (
                        output_order = output_order,
                        asset_key = asset_key,
                        scenario = Int(scenario_id),
                        date = financial_year_bounds(financial_year).start,
                        pmax = Float64(power),
                        lmax = Float64(power),
                        emax = Float64(energy_value) * 1000.0 * max_soc,
                    ),
                )
            end
        end
    end
    return DataFrame(rows)
end
