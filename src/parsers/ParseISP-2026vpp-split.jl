function _isp2026_v2g_value_by_subregion(
    table::DataFrame,
    scenario_label::AbstractString,
    financial_year::AbstractString,
)::Dict{String,Float64}
    selected = table[
        (String.(table.scenario) .== scenario_label) .& (String.(
            table.financial_year,
        ) .== financial_year),
        :,
    ]
    return _isp2026_subregion_values(
        selected,
        :subregion,
        :value,
        "V2G source ($(scenario_label), $(financial_year))",
    )
end

"""Coordinated CER storage total minus V2G, per subregion. Fails closed on a
missing subregion or a negative residual. Feeds `VPP_BATTERY_<subregion>`
(`build_isp2026_vpp_battery_ess_rows`/`_trajectories`)."""
function _isp2026_coordinated_cer_residual_by_subregion(
    total_by_subregion::AbstractDict{String,Float64},
    v2g_by_subregion::AbstractDict{String,Float64},
    label::AbstractString,
)::Dict{String,Float64}
    result = Dict{String,Float64}()
    for (subregion, total) in total_by_subregion
        haskey(v2g_by_subregion, subregion) || throw(
            ArgumentError(
                "2026 ISP V2G $(label) has no value for subregion `$(subregion)`, needed to " *
                "remove V2G from the Coordinated CER storage total.",
            ),
        )
        v2g_value = v2g_by_subregion[subregion]
        residual = total - v2g_value
        residual >= 0.0 || throw(
            ArgumentError(
                "2026 ISP Coordinated CER storage $(label) for subregion `$(subregion)` " *
                "($(total)) is smaller than its V2G component ($(v2g_value)).",
            ),
        )
        result[subregion] = residual
    end
    return result
end

function _isp2026_v2g_lookup(table::DataFrame, subregions)
    return Dict(
        (String(row.scenario), String(row.subregion), String(row.financial_year)) =>
            row.value for row in eachrow(table) if String(row.subregion) in subregions
    )
end

# AEMO Appendix A9 defines coordinated CER storage as VPP plus V2G capacity.

"""
    ParseISP.build_isp2026_v2g_ess_rows(
        battery, v2g_capacity, v2g_depth, bus_rows, bus_ids,
    ) -> DataFrame

Build one static `VPP_V2G_<subregion>` row per subregion. Pair the rows with `VPP_BATTERY_<subregion>` rows to avoid double-counting vehicle-to-grid (V2G) storage.

Supply battery properties, normalised V2G tables, bus rows, and subregion-to-bus ID mappings. Each bus needs 2025–26 Step Change capacity (`pmax` and `lmax`, MW) and depth (`emax`, MWh).
"""
function build_isp2026_v2g_ess_rows(
    battery::DataFrame,
    v2g_capacity::DataFrame,
    v2g_depth::DataFrame,
    bus_rows::DataFrame,
    bus_ids::AbstractDict{<:AbstractString,<:Integer},
)::DataFrame
    properties = _isp2026_vpp_ess_properties(battery, "V2G")
    baseline_scenario_label = isp2026_scenario_label(ISP26_ESS_STATIC_BASELINE_SCENARIO)
    baseline_fy = _ISP26_EV_SUBREGIONAL_FINANCIAL_YEARS[1]
    power_by_subregion =
        _isp2026_v2g_value_by_subregion(v2g_capacity, baseline_scenario_label, baseline_fy)
    energy_by_subregion =
        _isp2026_v2g_value_by_subregion(v2g_depth, baseline_scenario_label, baseline_fy)
    return _isp2026_build_vpp_ess_rows(
        "VPP_V2G",
        properties,
        power_by_subregion,
        energy_by_subregion,
        bus_rows,
        bus_ids,
    )
end

"""
    ParseISP.build_isp2026_v2g_trajectories(
        v2g_capacity, v2g_depth, bus_rows, scenarios,
    ) -> DataFrame

Return vehicle-to-grid limits for `VPP_V2G_<subregion>` by subregion (`bus_rows`) and scenario ID (`scenarios`), effective each 1 July.

Normalised capacity sets `pmax` and `lmax` (MW). Depth sets `emax` (MWh). A requested ISP scenario absent from either table raises an `ArgumentError`. A subregion-year missing either value is skipped.
"""
function build_isp2026_v2g_trajectories(
    v2g_capacity::DataFrame,
    v2g_depth::DataFrame,
    bus_rows::DataFrame,
    scenarios::AbstractVector{<:Integer},
)::DataFrame
    subregions = Set(String.(bus_rows.name))
    capacity_lookup = _isp2026_v2g_lookup(v2g_capacity, subregions)
    depth_lookup = _isp2026_v2g_lookup(v2g_depth, subregions)
    capacity_scenarios = Set(String.(v2g_capacity.scenario))
    depth_scenarios = Set(String.(v2g_depth.scenario))
    rows = NamedTuple[]
    output_order = 0
    requested = Set(Int.(scenarios))
    for scenario in ISP26_SCENARIOS
        scenario.id in requested || continue
        (scenario.label in capacity_scenarios && scenario.label in depth_scenarios) ||
            throw(
                ArgumentError(
                    "2026 ISP V2G source has no rows at all for requested scenario " *
                    "`$(scenario.label)`.",
                ),
            )
        for subregion in sort(collect(subregions))
            asset_key = "VPP_V2G_$(subregion)"
            for financial_year in _ISP26_EV_SUBREGIONAL_FINANCIAL_YEARS
                key = (scenario.label, subregion, financial_year)
                haskey(capacity_lookup, key) || continue
                haskey(depth_lookup, key) || continue
                power = capacity_lookup[key]
                (power === missing) && continue
                depth = depth_lookup[key]
                (depth === missing) && continue
                output_order += 1
                push!(
                    rows,
                    (
                        output_order = output_order,
                        asset_key = asset_key,
                        scenario = scenario.id,
                        date = financial_year_bounds(financial_year).start,
                        pmax = Float64(power),
                        lmax = Float64(power),
                        emax = Float64(depth),
                    ),
                )
            end
        end
    end
    return DataFrame(rows)
end

"""
    ParseISP.build_isp2026_vpp_battery_ess_rows(
        battery, baseline_capacity, baseline_energy,
        v2g_capacity, v2g_depth, bus_rows, bus_ids,
    ) -> DataFrame

Return static `VPP_BATTERY_<subregion>` rows excluding vehicle-to-grid (V2G) storage. The baseline tables are CDP4 (ODP) Step Change Core outlooks.

For 2026–27, `pmax` and `lmax` equal coordinated storage power less V2G capacity (MW). `emax` is Core energy, converted from GWh to MWh, less V2G depth, with no state-of-charge factor. Missing V2G values or negative residuals raise an `ArgumentError`.
"""
function build_isp2026_vpp_battery_ess_rows(
    battery::DataFrame,
    baseline_capacity::DataFrame,
    baseline_energy::DataFrame,
    v2g_capacity::DataFrame,
    v2g_depth::DataFrame,
    bus_rows::DataFrame,
    bus_ids::AbstractDict{<:AbstractString,<:Integer},
)::DataFrame
    properties = _isp2026_vpp_ess_properties(battery, "Coordinated CER")
    baseline_fy = first(_ISP26_FY_2026_2050)
    baseline_scenario_label = isp2026_scenario_label(ISP26_ESS_STATIC_BASELINE_SCENARIO)
    total_power_by_subregion, total_energy_by_subregion =
        _isp2026_coordinated_cer_baseline(baseline_capacity, baseline_energy)
    v2g_power_by_subregion =
        _isp2026_v2g_value_by_subregion(v2g_capacity, baseline_scenario_label, baseline_fy)
    v2g_energy_by_subregion =
        _isp2026_v2g_value_by_subregion(v2g_depth, baseline_scenario_label, baseline_fy)
    power_by_subregion = _isp2026_coordinated_cer_residual_by_subregion(
        total_power_by_subregion,
        v2g_power_by_subregion,
        "capacity",
    )
    energy_by_subregion = _isp2026_coordinated_cer_residual_by_subregion(
        total_energy_by_subregion,
        v2g_energy_by_subregion,
        "energy",
    )
    return _isp2026_build_vpp_ess_rows(
        "VPP_BATTERY",
        properties,
        power_by_subregion,
        energy_by_subregion,
        bus_rows,
        bus_ids,
    )
end

"""
    ParseISP.build_isp2026_vpp_battery_trajectories(
        core_storage_capacity, core_storage_energy,
        v2g_capacity, v2g_depth, bus_rows, max_soc,
    ) -> DataFrame

Return `VPP_BATTERY_<subregion>` limits at each financial-year start. Core dictionaries map scenario IDs to storage outlooks.

`pmax` and `lmax` equal coordinated storage power less vehicle-to-grid (V2G) power (MW). `emax` is Core energy, converted from GWh to MWh, times the maximum state-of-charge fraction `max_soc`, less V2G depth (MWh). Missing V2G values or negative residuals raise an `ArgumentError`.
"""
function build_isp2026_vpp_battery_trajectories(
    core_storage_capacity::AbstractDict{<:Integer,DataFrame},
    core_storage_energy::AbstractDict{<:Integer,DataFrame},
    v2g_capacity::DataFrame,
    v2g_depth::DataFrame,
    bus_rows::DataFrame,
    max_soc::Real,
)::DataFrame
    subregions = Set(String.(bus_rows.name))
    v2g_power_lookup = _isp2026_v2g_lookup(v2g_capacity, subregions)
    v2g_energy_lookup = _isp2026_v2g_lookup(v2g_depth, subregions)
    scenario_labels =
        Dict(id => isp2026_scenario_label(Int(id)) for id in keys(core_storage_capacity))
    financial_years =
        Dict(financial_year_bounds(fy).start => fy for fy in _ISP26_FY_2026_2050)
    # Start from the same totals and coverage checks as combined CER storage.
    # Only the battery projection subtracts V2G and rejects negative residuals.
    result = build_isp2026_coordinated_cer_trajectories(
        core_storage_capacity,
        core_storage_energy,
        bus_rows,
        max_soc,
    )
    for row in eachrow(result)
        scenario_label = scenario_labels[row.scenario]
        subregion = chopprefix(row.asset_key, "VPP_CER_")
        financial_year = financial_years[row.date]
        v2g_key = (scenario_label, subregion, financial_year)
        for (label, lookup) in
            (("capacity", v2g_power_lookup), ("depth", v2g_energy_lookup))
            haskey(lookup, v2g_key) || throw(
                ArgumentError(
                    "2026 ISP V2G $(label) has no value for ($(scenario_label), " *
                    "$(subregion), $(financial_year)), needed to remove V2G from the " *
                    "Coordinated CER storage total.",
                ),
            )
        end
        v2g_power = v2g_power_lookup[v2g_key]
        v2g_energy = v2g_energy_lookup[v2g_key]
        (v2g_power === missing || v2g_energy === missing) && throw(
            ArgumentError(
                "2026 ISP V2G capacity/depth is missing a value for " *
                "($(scenario_label), $(subregion), $(financial_year)).",
            ),
        )
        residual_power = row.pmax - Float64(v2g_power)
        residual_energy = row.emax - Float64(v2g_energy)
        (residual_power >= 0.0 && residual_energy >= 0.0) || throw(
            ArgumentError(
                "2026 ISP Coordinated CER storage total for ($(scenario_label), " *
                "$(subregion), $(financial_year)) is smaller than its V2G component.",
            ),
        )
        row.asset_key = "VPP_BATTERY_$(subregion)"
        row.pmax = row.lmax = residual_power
        row.emax = residual_energy
    end
    return result
end
