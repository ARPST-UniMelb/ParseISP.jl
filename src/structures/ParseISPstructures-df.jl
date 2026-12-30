"""
    ParseISPtimeConfig(; problem)

Create a mutable configuration. `problem` defaults to an empty `DataFrame` with the problem schema. `ParseISP.fill_problem_table_year` and `ParseISP.fill_problem_table_drange` append rows.
"""
Base.@kwdef mutable struct ParseISPtimeConfig
    problem::DataFrame = schema_to_dataframe(MOD_PROBLEM)
end

"""
    ParseISPtimeStatic(; <keyword arguments>)

Create mutable static asset tables, one field per output table. Each field defaults to an empty `DataFrame` with its prescribed columns. `dem`, `ess`, `der`, and `evvpp` hold demand, storage, distributed resource, and EV fleet records.
"""
Base.@kwdef mutable struct ParseISPtimeStatic
    bus::DataFrame = schema_to_dataframe(MOD_BUS)
    dem::DataFrame = schema_to_dataframe(MOD_DEMAND)
    ess::DataFrame = schema_to_dataframe(MOD_ESS)
    gen::DataFrame = schema_to_dataframe(MOD_GEN)
    line::DataFrame = schema_to_dataframe(MOD_LINE)
    der::DataFrame = schema_to_dataframe(MOD_DER)
    evvpp::DataFrame = schema_to_dataframe(MOD_EVVPP)
    gas_pipeline::DataFrame = schema_to_dataframe(MOD_GAS_PIPELINE)
    gas_processing::DataFrame = schema_to_dataframe(MOD_GAS_PROCESSING)
    gas_storage::DataFrame = schema_to_dataframe(MOD_GAS_STORAGE)
    gas_basin::DataFrame = schema_to_dataframe(MOD_GAS_BASIN)
    gas_offtake::DataFrame = schema_to_dataframe(MOD_GAS_OFFTAKE)
    electrolyser::DataFrame = schema_to_dataframe(MOD_ELECTROLYSER)
end

"""
    ParseISPtimeVarying(; <keyword arguments>)

Create mutable schedule tables, one field per schedule output, such as `gen_pmax` for `Generator_pmax_sched`. Each field defaults to an empty `DataFrame` with its prescribed columns.
"""
Base.@kwdef mutable struct ParseISPtimeVarying
    dem_load::DataFrame = schema_to_dataframe(MOD_DEMAND_LOAD)
    dem_load_modelling::DataFrame = schema_to_dataframe(MOD_DEMAND_LOAD_MODELLING)
    dem_icl::DataFrame = schema_to_dataframe(MOD_DEMAND_ICL)
    ess_capacity::DataFrame = schema_to_dataframe(MOD_ESS_CAPACITY)
    ess_emax::DataFrame = schema_to_dataframe(MOD_ESS_EMAX)
    ess_lmax::DataFrame = schema_to_dataframe(MOD_ESS_LMAX)
    ess_n::DataFrame = schema_to_dataframe(MOD_ESS_N)
    ess_pmax::DataFrame = schema_to_dataframe(MOD_ESS_PMAX)
    ess_inflow::DataFrame = schema_to_dataframe(MOD_ESS_INFLOW)
    gen_n::DataFrame = schema_to_dataframe(MOD_GEN_N)
    gen_capacity::DataFrame = schema_to_dataframe(MOD_GEN_CAPACITY)
    gen_pmax::DataFrame = schema_to_dataframe(MOD_GEN_PMAX)
    gen_inflow::DataFrame = schema_to_dataframe(MOD_GEN_INFLOW)
    line_fwcap::DataFrame = schema_to_dataframe(MOD_LINE_FWCAP)
    line_rvcap::DataFrame = schema_to_dataframe(MOD_LINE_RVCAP)
    line_n_tl::DataFrame = schema_to_dataframe(MOD_LINE_N_TL)
    line_n_cir::DataFrame = schema_to_dataframe(MOD_LINE_N_CIR)
    der_pred::DataFrame = schema_to_dataframe(MOD_DER_PRED_MAX)
    evvpp_load::DataFrame = schema_to_dataframe(MOD_EVVPP_LOAD)
    evvpp_energy::DataFrame = schema_to_dataframe(MOD_EVVPP_ENERGY)
    evvpp_lmax::DataFrame = schema_to_dataframe(MOD_EVVPP_LMAX)
    data_centre_energy::DataFrame = schema_to_dataframe(MOD_DATA_CENTRE_ENERGY)
    gas_offtake_limit::DataFrame = schema_to_dataframe(MOD_GAS_OFFTAKE_LIMIT_SCHED)
    dem_furnace::DataFrame = schema_to_dataframe(MOD_DEMAND_FURNACE)
    electrolyser_lmax::DataFrame = schema_to_dataframe(MOD_ELECTROLYSER_LMAX)
    electrolyser_load::DataFrame = schema_to_dataframe(MOD_ELECTROLYSER_LOAD)
    electrolyser_energy::DataFrame = schema_to_dataframe(MOD_ELECTROLYSER_ENERGY)
end
