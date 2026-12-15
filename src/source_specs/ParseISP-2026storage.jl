#! format: off
const _ISP26_STORAGE_BATTERY_COLUMNS = [
    "Technology", "Maximum power (MW)", "Energy capacity (hours)",
    "Charge efficiency (%)", "Discharge efficiency (%)",
    "Allowable max state of charge (%)", "Allowable min state of charge (%)",
    "Round trip efficiency (%)", "Annual degradation (%)",
]
const _ISP26_EXISTING_PUMPED_HYDRO_COLUMNS = [
    "Power Station", "Installed capacity (MW)", "Storage capacity (hours)", "Pumping efficiency (%)",
]
const _ISP26_NEW_PUMPED_HYDRO_COLUMNS = [
    "Power Station / Technology", "Installed capacity (MW)", "Storage capacity (hours)", "Pumping efficiency (%)",
]
#! format: on

const _ISP26_STORAGE_UNITS = Dict(
    "Maximum power (MW)" => "MW",
    "Energy capacity (hours)" => "hours",
    "Installed capacity (MW)" => "MW",
    "Storage capacity (hours)" => "hours",
    "Charge efficiency (%)" => "%",
    "Discharge efficiency (%)" => "%",
    "Allowable max state of charge (%)" => "%",
    "Allowable min state of charge (%)" => "%",
    "Round trip efficiency (%)" => "%",
    "Annual degradation (%)" => "%",
    "Pumping efficiency (%)" => "%",
)

_isp2026_storage_columns(names) = ColumnSpec[
    ColumnSpec(
        name = name,
        data_type = name == first(names) ? nothing : :Real,
        unit = get(_ISP26_STORAGE_UNITS, name, nothing),
    ) for name in names
]

_isp2026_storage_source(; kwargs...) = _isp2026_xlsx_source(;
    worksheet = "Storage properties",
    source_family = :storage,
    kwargs...,
)

register_source_specs!(
    _isp2026_storage_source(
        id = :battery_storage_properties,
        consumer = :read_isp2026_battery_storage_properties,
        cell_range = "B4:J13",
        title_range = "B2:J2",
        note_ranges = ["B14:J19"],
        description = "Storage properties, Battery properties - Existing, Committed, Anticipated, New Entrant (battery and battery-like storage technology properties)",
        columns = _isp2026_storage_columns(_ISP26_STORAGE_BATTERY_COLUMNS),
    ),
    _isp2026_storage_source(
        id = :existing_pumped_hydro_storage_properties,
        consumer = :read_isp2026_existing_pumped_hydro_storage_properties,
        cell_range = "B23:E30",
        title_range = "B21:E21",
        note_ranges = ["B31:E34"],
        description = "Storage properties, Pumped hydro properties - Existing, Committed, Anticipated",
        columns = _isp2026_storage_columns(_ISP26_EXISTING_PUMPED_HYDRO_COLUMNS),
    ),
    _isp2026_storage_source(
        id = :new_entrant_pumped_hydro_storage_properties,
        consumer = :read_isp2026_new_entrant_pumped_hydro_storage_properties,
        cell_range = "G23:J27",
        title_range = "G21:J21",
        note_ranges = ["B35:B35"],
        description = "Storage properties, Pumped hydro properties - New Entrant",
        columns = _isp2026_storage_columns(_ISP26_NEW_PUMPED_HYDRO_COLUMNS),
    ),
)
