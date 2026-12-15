#! format: off
function _schedule_schema(id_name::AbstractString, table_name::AbstractString; value_type::AbstractString = "REAL")
    return OrderedDict(
        "id"       => "INTEGER PRIMARY KEY",
        id_name    => "INTEGER REFERENCES $table_name ($id_name)",
        "scenario" => "INTEGER NOT NULL",
        "date"     => "DATETIME NOT NULL",
        "value"    => "$value_type NOT NULL",
    )
end

# Generator schedules
MOD_GEN_PMAX = _schedule_schema("id_gen", "Generator")
MOD_GEN_CAPACITY = _schedule_schema("id_gen", "Generator")
MOD_GEN_N = _schedule_schema("id_gen", "Generator"; value_type = "INTEGER")
MOD_GEN_INFLOW = _schedule_schema("id_gen", "Generator")

# Demand schedules
MOD_DEMAND_LOAD = _schedule_schema("id_dem", "Demand")
MOD_DEMAND_LOAD_MODELLING = _schedule_schema("id_dem", "Demand")
MOD_DEMAND_ICL = _schedule_schema("id_dem", "Demand")
MOD_DATA_CENTRE_ENERGY = _schedule_schema("id_area", "Area")
MOD_DEMAND_FURNACE = _schedule_schema("id_dem", "Demand")
MOD_GAS_OFFTAKE_LIMIT_SCHED = _schedule_schema("id_goft", "GasOfftake")

# ESS schedules
MOD_ESS_PMAX = _schedule_schema("id_ess", "ESS")
MOD_ESS_CAPACITY = _schedule_schema("id_ess", "ESS")
MOD_ESS_LMAX = _schedule_schema("id_ess", "ESS")
MOD_ESS_EMAX = _schedule_schema("id_ess", "ESS")
MOD_ESS_N = _schedule_schema("id_ess", "ESS"; value_type = "INTEGER")
MOD_ESS_INFLOW = _schedule_schema("id_ess", "ESS")

# Line schedules
MOD_LINE_FWCAP = _schedule_schema("id_lin", "Line")
MOD_LINE_RVCAP = _schedule_schema("id_lin", "Line")
MOD_LINE_N_TL = _schedule_schema("id_lin", "Line"; value_type = "INTEGER")
MOD_LINE_N_CIR = _schedule_schema("id_lin", "Line"; value_type = "INTEGER")

# DER schedules
MOD_DER_PRED_MAX = _schedule_schema("id_der", "DER")

# EVVPP schedules
MOD_EVVPP_LOAD = _schedule_schema("id_evvpp", "EVVPP")
MOD_EVVPP_ENERGY = _schedule_schema("id_evvpp", "EVVPP")
MOD_EVVPP_LMAX = _schedule_schema("id_evvpp", "EVVPP")

# Electrolyser schedules
MOD_ELECTROLYSER_LMAX = _schedule_schema("id_ely", "Electrolyser")
MOD_ELECTROLYSER_LOAD = _schedule_schema("id_ely", "Electrolyser")
MOD_ELECTROLYSER_ENERGY = _schedule_schema("id_hdem", "Electrolyser")
#! format: on
