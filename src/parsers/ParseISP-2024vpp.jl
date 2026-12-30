"""Read the VPP column of the 2024 IASR battery `Storage properties` table. Efficiencies and
`max_soc` are fractions; `min_soc_percent` stays in percent, the unit of `eini` and `emin`."""
function _isp2024_vpp_properties(bess_properties::DataFrame)::NamedTuple
    column = only(
        filter(name -> startswith(name, "Virtual Power Plants"), names(bess_properties)),
    )
    percent(label) = Float64(
        only(
            bess_properties[startswith.(String.(bess_properties.Property), label), column],
        ),
    )
    # NOTE: The IASR gives VPPs only an aggregated round-trip efficiency; charge and discharge
    # each take its square root.
    efficiency = _storage_symmetric_leg_efficiency(
        percent("Round trip efficiency (aggregated)") / 100,
    )
    return (
        ch_eff = efficiency,
        dch_eff = efficiency,
        max_soc = percent("Allowable max state of charge") / 100,
        min_soc_percent = percent("Allowable min state of charge"),
    )
end

function _isp2024_vpp_subregion_outlooks(
    capacity::DataFrame,
    energy::DataFrame,
    scenario_column::Symbol,
    scenario_value,
)
    filtered_capacity = filter(
        row ->
            row[scenario_column] == scenario_value &&
            row.CDP == _ISP24_ODP &&
            row[Symbol("storage category")] == "Coordinated CER storage",
        capacity,
    )
    filtered_energy = filter(
        row ->
            row[scenario_column] == scenario_value &&
            row.CDP == _ISP24_ODP &&
            row.Technology == "Coordinated CER storage",
        energy,
    )
    return (
        power = Dict(
            group.Subregion[1] => first(eachrow(group)) for
            group in groupby(filtered_capacity, :Subregion; sort = false)
        ),
        energy = Dict(
            group.Subregion[1] => first(eachrow(group)) for
            group in groupby(filtered_energy, :Subregion; sort = false)
        ),
    )
end

"""Build coordinated-CER storage rows from the 2024 ISP VPP capacity and energy outlooks.
`emax` is the outlook energy limited to the allowable maximum state of charge."""
function _build_isp2024_vpp_rows(
    buses::DataFrame,
    storage_capacity_outlook::DataFrame,
    storage_energy_outlook::DataFrame,
    properties::NamedTuple,
)
    sc = collect(keys(ParseISP.ISP24_SCENARIO_ID_BY_NAME))[2]
    power_by_bus, energy_by_bus = _isp2024_vpp_subregion_outlooks(
        storage_capacity_outlook,
        storage_energy_outlook,
        :scenario,
        sc,
    )
    row_properties = (
        charge_efficiency = properties.ch_eff,
        discharge_efficiency = properties.dch_eff,
        minimum_state_of_charge = Float64(properties.min_soc_percent) / 100,
        fullout = _ESS_REDUCED_STORAGE_CONVENTION.fullout,
        mttrfull_hours = _ESS_REDUCED_STORAGE_CONVENTION.mttrfull_hours,
    )
    vpp_rows = NamedTuple[]
    vpp_class = _ESS_CLASS_CONVENTIONS.vpp
    for st in keys(ParseISP.COORDINATES_BY_BUS)
        bus_id = buses[buses[!, :name] .== st, :id_bus][1]
        data_cap = power_by_bus[st][Symbol("2024-25")]
        data_ene = energy_by_bus[st][Symbol("2024-25")] * 1000 * properties.max_soc
        bus = (
            longitude = ParseISP.COORDINATES_BY_BUS[st][2],
            latitude = ParseISP.COORDINATES_BY_BUS[st][1],
        )
        fields = _storage_ess_row_fields(
            "VPP_CER_$(st)",
            row_properties,
            data_cap,
            data_cap,
            data_ene,
            bus,
            bus_id;
            tech = "BESS",
            type = "SHALLOW",
            class = vpp_class,
            investment = false,
            initial_energy_percent = properties.min_soc_percent,
        )
        push!(
            vpp_rows,
            merge(
                (output_order = length(vpp_rows) + 1,),
                fields,
                (emin = properties.min_soc_percent, source_row = missing),
            ),
        )
    end
    return select!(
        DataFrame(vpp_rows),
        Not(:emax_nom, :emax_derating_ann, :emax_derating_const),
    )
end

function _build_isp2024_vpp_trajectories(
    probs::DataFrame,
    storage_capacity_outlook::DataFrame,
    storage_energy_outlook::DataFrame,
    max_soc::Real,
)
    trajectories = DataFrame(
        output_order = Int[],
        asset_key = String[],
        scenario = Int[],
        date = DateTime[],
        pmax = Union{Missing,Float64}[],
        lmax = Union{Missing,Float64}[],
        emax = Union{Missing,Float64}[],
        source_row = Union{Missing,Int}[],
    )
    identity_count = length(keys(ParseISP.COORDINATES_BY_BUS))
    outlooks = Dict{Int,NamedTuple}()
    for p = 1:nrow(probs)
        scid = Int(probs[p, :scenario])
        dstart = probs[p, :dstart]
        yr = financial_year_start_year(Date(dstart))
        power_by_bus, energy_by_bus = get!(outlooks, scid) do
            _isp2024_vpp_subregion_outlooks(
                storage_capacity_outlook,
                storage_energy_outlook,
                :scenario_id,
                scid,
            )
        end
        financial_year = Symbol("$(yr)-$(string(yr+1)[3:end])")
        for (st_index, st) in enumerate(keys(ParseISP.COORDINATES_BY_BUS))
            data_cap = power_by_bus[st][financial_year]
            data_ene = energy_by_bus[st][financial_year] * 1000 * max_soc

            push!(
                trajectories,
                (
                    output_order = (p - 1) * identity_count + st_index,
                    asset_key = "VPP_CER_$(st)",
                    scenario = scid,
                    date = dstart,
                    pmax = Float64(data_cap),
                    lmax = Float64(data_cap),
                    emax = Float64(data_ene),
                    source_row = missing,
                ),
            )
        end
    end
    return trajectories
end
