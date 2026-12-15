const _ISP26_INPUTS_WORKBOOK = "2026-isp-inputs-and-assumptions-workbook.xlsm"

#! format: off
const _ISP26_FY_2025_2050 = [
    "2025-26", "2026-27", "2027-28", "2028-29", "2029-30",
    "2030-31", "2031-32", "2032-33", "2033-34", "2034-35",
    "2035-36", "2036-37", "2037-38", "2038-39", "2039-40",
    "2040-41", "2041-42", "2042-43", "2043-44", "2044-45",
    "2045-46", "2046-47", "2047-48", "2048-49", "2049-50",
]
#! format: on

_isp2026_columns(names) = ColumnSpec[ColumnSpec(name = name) for name in names]

function _isp2026_xlsx_source(;
    id,
    worksheet,
    cell_range,
    description,
    source_family,
    title_range = nothing,
    note_ranges = String[],
    workbook = _ISP26_INPUTS_WORKBOOK,
    columns = ColumnSpec[],
    consumer = nothing,
)
    return XlsxSourceSpec(;
        id,
        edition = 2026,
        workbook,
        worksheet,
        cell_range,
        title_range,
        note_ranges,
        description,
        columns,
        source_family,
        consumer,
    )
end

function _isp2026_outlook_columns(label_names, fy_names, unit)
    return ColumnSpec[
        (ColumnSpec(name = name) for name in label_names)...,
        (ColumnSpec(name = name, data_type = :Real, unit = unit) for name in fy_names)...,
    ]
end

include("ParseISP-2026generation.jl")
include("ParseISP-2026reliability.jl")
include("ParseISP-2026storage.jl")
include("ParseISP-2026hydro.jl")
include("ParseISP-2026outlook.jl")
include("ParseISP-2026network.jl")
include("ParseISP-2026demand.jl")
include("ParseISP-2026traces.jl")
include("ParseISP-2026ev.jl")

# Inputs and assumptions workbook tables, one file per sheet.
include("isp2026/inputs_and_assumptions/affine_heat_rates.jl")
include("isp2026/inputs_and_assumptions/aggregated_energy_storages.jl")
include("isp2026/inputs_and_assumptions/appliance_uptake_forecasts.jl")
include("isp2026/inputs_and_assumptions/assumptions_summary.jl")
include("isp2026/inputs_and_assumptions/auxiliary.jl")
include("isp2026/inputs_and_assumptions/battery_plug_in_evs.jl")
include("isp2026/inputs_and_assumptions/build_cost_hydrogen_pipeline.jl")
include("isp2026/inputs_and_assumptions/build_costs.jl")
include("isp2026/inputs_and_assumptions/build_limits_phes.jl")
include("isp2026/inputs_and_assumptions/build_limits_rezs.jl")
include("isp2026/inputs_and_assumptions/capacity_factors.jl")
include("isp2026/inputs_and_assumptions/carbon_budgets.jl")
include("isp2026/inputs_and_assumptions/change_log.jl")
include("isp2026/inputs_and_assumptions/coal_and_biomass_price.jl")
include("isp2026/inputs_and_assumptions/connection_cost.jl")
include("isp2026/inputs_and_assumptions/connection_cost_forecasts.jl")
include("isp2026/inputs_and_assumptions/connections_forecasts.jl")
include("isp2026/inputs_and_assumptions/data_centre_forecasts.jl")
include("isp2026/inputs_and_assumptions/desalination_demand_for_h2.jl")
include("isp2026/inputs_and_assumptions/distribution_cost_forecasts.jl")
include("isp2026/inputs_and_assumptions/distribution_network.jl")
include("isp2026/inputs_and_assumptions/economic_growth_forecasts.jl")
include("isp2026/inputs_and_assumptions/elec_retail_price_indices.jl")
include("isp2026/inputs_and_assumptions/electrification.jl")
include("isp2026/inputs_and_assumptions/embedded_energy_storages.jl")
include("isp2026/inputs_and_assumptions/end_use_fuel_consumption_data.jl")
include("isp2026/inputs_and_assumptions/energy_efficiency.jl")
include("isp2026/inputs_and_assumptions/energy_policy_targets.jl")
include("isp2026/inputs_and_assumptions/ev_v2g.jl")
include("isp2026/inputs_and_assumptions/financial_parameters.jl")
include("isp2026/inputs_and_assumptions/first_of_a_kind_premium.jl")
include("isp2026/inputs_and_assumptions/flow_path_cost_forecasts.jl")
include("isp2026/inputs_and_assumptions/fuel_cell_evs.jl")
include("isp2026/inputs_and_assumptions/fuel_price_summary.jl")
include("isp2026/inputs_and_assumptions/gas_liquid_fuel_h2_price.jl")
include("isp2026/inputs_and_assumptions/gas_system_properties.jl")
include("isp2026/inputs_and_assumptions/h2_as_fuel_for_gpg_limit.jl")
include("isp2026/inputs_and_assumptions/hydrogen_consumption_locations.jl")
include("isp2026/inputs_and_assumptions/hydrogen_demand_domestic.jl")
include("isp2026/inputs_and_assumptions/hydrogen_demand_export_commod.jl")
include("isp2026/inputs_and_assumptions/hydrogen_monthly_profiles.jl")
include("isp2026/inputs_and_assumptions/locational_cost_factors.jl")
include("isp2026/inputs_and_assumptions/maintenance.jl")
include("isp2026/inputs_and_assumptions/marginal_loss_factors.jl")
include("isp2026/inputs_and_assumptions/network_capability.jl")
include("isp2026/inputs_and_assumptions/network_losses.jl")
include("isp2026/inputs_and_assumptions/network_representation.jl")
include("isp2026/inputs_and_assumptions/new_electrolyser_data_summary.jl")
include("isp2026/inputs_and_assumptions/onsg.jl")
include("isp2026/inputs_and_assumptions/other_hydrogen_assumptions.jl")
include("isp2026/inputs_and_assumptions/power_system_security.jl")
include("isp2026/inputs_and_assumptions/pvnsg.jl")
include("isp2026/inputs_and_assumptions/regional_build_costs_summary.jl")
include("isp2026/inputs_and_assumptions/reserves.jl")
include("isp2026/inputs_and_assumptions/retirement.jl")
include("isp2026/inputs_and_assumptions/rez_augmentations_options.jl")
include("isp2026/inputs_and_assumptions/rez_cost_forecasts.jl")
include("isp2026/inputs_and_assumptions/rooftop_pv.jl")
include("isp2026/inputs_and_assumptions/scenarios.jl")
include("isp2026/inputs_and_assumptions/seasonal_ratings.jl")
include("isp2026/inputs_and_assumptions/storage_properties.jl")
include("isp2026/inputs_and_assumptions/water_for_hydrogen.jl")
