const ISP24_INPUTS_WORKBOOK = "2024-isp-inputs-and-assumptions-workbook.xlsx"

function _isp2024_xlsx_source(;
    id,
    worksheet,
    cell_range,
    description,
    source_family,
    title_range = nothing,
    note_ranges = String[],
    workbook = ISP24_INPUTS_WORKBOOK,
    columns = ColumnSpec[],
    consumer = nothing,
)
    return XlsxSourceSpec(
        id = id,
        edition = 2024,
        workbook = workbook,
        worksheet = worksheet,
        cell_range = cell_range,
        title_range = title_range,
        note_ranges = note_ranges,
        description = description,
        columns = columns,
        source_family = source_family,
        consumer = consumer,
    )
end

include("ParseISP-2024network.jl")
include("ParseISP-2024generation.jl")
include("ParseISP-2024storage.jl")
include("ParseISP-2024outlook.jl")
include("ParseISP-2024traces.jl")
include("ParseISP-2024hydro.jl")
include("ParseISP-2024demand.jl")
include("ParseISP-2024ev.jl")
include("ParseISP-buildout.jl")

# Inputs and assumptions workbook tables, one file per sheet.
include("isp2024/inputs_and_assumptions/affine_heat_rates.jl")
include("isp2024/inputs_and_assumptions/aggregated_energy_storages.jl")
include("isp2024/inputs_and_assumptions/assumptions_summary.jl")
include("isp2024/inputs_and_assumptions/auxiliary.jl")
include("isp2024/inputs_and_assumptions/battery_plug_in_evs.jl")
include("isp2024/inputs_and_assumptions/build_costs.jl")
include("isp2024/inputs_and_assumptions/build_costs_pem.jl")
include("isp2024/inputs_and_assumptions/build_limits.jl")
include("isp2024/inputs_and_assumptions/build_limits_phes.jl")
include("isp2024/inputs_and_assumptions/capacity_factors.jl")
include("isp2024/inputs_and_assumptions/carbon_budgets.jl")
include("isp2024/inputs_and_assumptions/change_log.jl")
include("isp2024/inputs_and_assumptions/coal_and_biomass_price.jl")
include("isp2024/inputs_and_assumptions/connection_cost.jl")
include("isp2024/inputs_and_assumptions/connection_costs_forecast.jl")
include("isp2024/inputs_and_assumptions/costs_summary_pem.jl")
include("isp2024/inputs_and_assumptions/economic_growth_forecasts.jl")
include("isp2024/inputs_and_assumptions/electrification.jl")
include("isp2024/inputs_and_assumptions/embedded_energy_storages.jl")
include("isp2024/inputs_and_assumptions/emissions_intensity.jl")
include("isp2024/inputs_and_assumptions/energy_efficiency.jl")
include("isp2024/inputs_and_assumptions/energy_policy_targets.jl")
include("isp2024/inputs_and_assumptions/ev_v2g.jl")
include("isp2024/inputs_and_assumptions/existing_gen_data_summary.jl")
include("isp2024/inputs_and_assumptions/financial_parameters.jl")
include("isp2024/inputs_and_assumptions/fixed_opex.jl")
include("isp2024/inputs_and_assumptions/flow_path_costs_forecast.jl")
include("isp2024/inputs_and_assumptions/fuel_cell_evs.jl")
include("isp2024/inputs_and_assumptions/fuel_price_summary.jl")
include("isp2024/inputs_and_assumptions/gas_liquid_fuel_h2_price.jl")
include("isp2024/inputs_and_assumptions/generator_reliability_settings.jl")
include("isp2024/inputs_and_assumptions/gpg_emissions_reduction_biom.jl")
include("isp2024/inputs_and_assumptions/gpg_min_stable_level.jl")
include("isp2024/inputs_and_assumptions/h2_gpg_emissions_reduction.jl")
include("isp2024/inputs_and_assumptions/heat_rates.jl")
include("isp2024/inputs_and_assumptions/hydro_climate_factor.jl")
include("isp2024/inputs_and_assumptions/hydro_scheme_inflows.jl")
include("isp2024/inputs_and_assumptions/hydrogen_demand_domestic.jl")
include("isp2024/inputs_and_assumptions/hydrogen_demand_export_steel.jl")
include("isp2024/inputs_and_assumptions/hydrogen_export_ports.jl")
include("isp2024/inputs_and_assumptions/hydrogen_monthly_profiles.jl")
include("isp2024/inputs_and_assumptions/lead_time_and_project_life.jl")
include("isp2024/inputs_and_assumptions/locational_cost_factors.jl")
include("isp2024/inputs_and_assumptions/maintenance.jl")
include("isp2024/inputs_and_assumptions/marginal_loss_factors.jl")
include("isp2024/inputs_and_assumptions/max_ramp_rates.jl")
include("isp2024/inputs_and_assumptions/maximum_capacity.jl")
include("isp2024/inputs_and_assumptions/min_up_down_times.jl")
include("isp2024/inputs_and_assumptions/network_capability.jl")
include("isp2024/inputs_and_assumptions/network_losses.jl")
include("isp2024/inputs_and_assumptions/network_representation.jl")
include("isp2024/inputs_and_assumptions/new_entrant_data_summary.jl")
include("isp2024/inputs_and_assumptions/non_rez_assumptions.jl")
include("isp2024/inputs_and_assumptions/other_hydrogen_assumptions.jl")
include("isp2024/inputs_and_assumptions/power_system_constraints.jl")
include("isp2024/inputs_and_assumptions/pvnsg.jl")
include("isp2024/inputs_and_assumptions/regional_build_costs_summary.jl")
include("isp2024/inputs_and_assumptions/reserves.jl")
include("isp2024/inputs_and_assumptions/retirement.jl")
include("isp2024/inputs_and_assumptions/rez_augmentations_options.jl")
include("isp2024/inputs_and_assumptions/rez_costs_forecast.jl")
include("isp2024/inputs_and_assumptions/rooftop_pv.jl")
include("isp2024/inputs_and_assumptions/scenarios.jl")
include("isp2024/inputs_and_assumptions/seasonal_ratings.jl")
include("isp2024/inputs_and_assumptions/sub_regional_demand_allocation.jl")
include("isp2024/inputs_and_assumptions/variable_opex.jl")
