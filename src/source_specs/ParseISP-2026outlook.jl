const _ISP26_CORE_WORKBOOK = "Core scenarios/2026 ISP - {scenario} - Core.xlsx"

#! format: off
const _ISP26_FY_2026_2050 = [
    "2026-27", "2027-28", "2028-29", "2029-30", "2030-31",
    "2031-32", "2032-33", "2033-34", "2034-35", "2035-36",
    "2036-37", "2037-38", "2038-39", "2039-40", "2040-41",
    "2041-42", "2042-43", "2043-44", "2044-45", "2045-46",
    "2046-47", "2047-48", "2048-49", "2049-50",
]
#! format: on

register_source_specs!(
    _isp2026_xlsx_source(
        id = :core_capacity_outlook,
        consumer = :read_isp2026_core_outlook,
        workbook = _ISP26_CORE_WORKBOOK,
        worksheet = "Capacity",
        cell_range = "A3:AC7737",
        description = "2026 ISP core capacity outlook.",
        columns = _isp2026_outlook_columns(
            ["CDP", "Region", "Subregion", "Technology"],
            _ISP26_FY_2025_2050,
            "MW",
        ),
        source_family = :generation_outlook,
    ),
    _isp2026_xlsx_source(
        id = :core_dispatchable_built_outlook,
        consumer = :read_isp2026_core_outlook,
        workbook = _ISP26_CORE_WORKBOOK,
        worksheet = "Dispatchable Built",
        cell_range = "A3:AB6058",
        description = "Hidden sheet of cumulative dispatchable capacity built (MW) by financial year from 2026-27 in the 2026 ISP Core development paths; the first value is a total, not that year's build.",
        columns = _isp2026_outlook_columns(
            ["CDP", "Region", "subregions", "Technology"],
            _ISP26_FY_2026_2050,
            "MW",
        ),
        source_family = :generation_outlook,
    ),
    _isp2026_xlsx_source(
        id = :core_dispatchable_retired_outlook,
        consumer = :read_isp2026_core_outlook,
        workbook = _ISP26_CORE_WORKBOOK,
        worksheet = "Dispatchable Retired",
        cell_range = "A3:AB5513",
        description = "Hidden sheet of cumulative dispatchable capacity retired (MW, as negative values) by financial year from 2026-27 in the 2026 ISP Core development paths; the first value is a total.",
        columns = _isp2026_outlook_columns(
            ["CDP", "Region", "Subregions", "Technology"],
            _ISP26_FY_2026_2050,
            "MW",
        ),
        source_family = :generation_retirement,
    ),
    _isp2026_xlsx_source(
        id = :core_storage_capacity_outlook,
        consumer = :read_isp2026_core_outlook,
        workbook = _ISP26_CORE_WORKBOOK,
        worksheet = "Storage Capacity",
        cell_range = "A3:AB3432",
        description = "2026 ISP core storage capacity outlook.",
        columns = _isp2026_outlook_columns(
            ["CDP", "Region", "Subregion", "storage category"],
            _ISP26_FY_2026_2050,
            "MW",
        ),
        source_family = :storage_outlook,
    ),
    _isp2026_xlsx_source(
        id = :core_storage_energy_outlook,
        consumer = :read_isp2026_core_outlook,
        workbook = _ISP26_CORE_WORKBOOK,
        worksheet = "Storage Energy",
        cell_range = "A3:AB3420",
        description = "2026 ISP core storage energy outlook.",
        columns = _isp2026_outlook_columns(
            ["CDP", "Region", "Subregion", "Technology"],
            _ISP26_FY_2026_2050,
            "GWh",
        ),
        source_family = :storage_outlook,
    ),
    _isp2026_xlsx_source(
        id = :core_electrolyzer_capacity_outlook,
        consumer = :read_isp2026_core_outlook,
        workbook = _ISP26_CORE_WORKBOOK,
        worksheet = "Electrolyzer Capacity",
        cell_range = "A3:AC1577",
        description = "2026 ISP core electrolyzer capacity outlook.",
        columns = _isp2026_outlook_columns(
            ["CDP", "Region", "subregions", "Type", "Technology"],
            _ISP26_FY_2026_2050,
            "MW",
        ),
        source_family = :electrolyzer_outlook,
    ),
    _isp2026_xlsx_source(
        id = :core_electrolyzer_load_outlook,
        consumer = :read_isp2026_core_outlook,
        workbook = _ISP26_CORE_WORKBOOK,
        worksheet = "Electrolyzer Load",
        cell_range = "A3:AC2102",
        description = "2026 ISP core electrolyzer load outlook.",
        columns = _isp2026_outlook_columns(
            ["CDP", "Region", "subregions", "Type", "Technology"],
            _ISP26_FY_2026_2050,
            "GWh",
        ),
        source_family = :electrolyzer_outlook,
    ),
    _isp2026_xlsx_source(
        id = :core_rez_generation_capacity,
        consumer = :read_isp2026_core_outlook,
        workbook = _ISP26_CORE_WORKBOOK,
        worksheet = "REZ Generation Capacity",
        cell_range = "A3:AC8787",
        description = "2026 ISP REZ generation capacity outlook.",
        columns = _isp2026_outlook_columns(
            ["CDP", "Region", "REZ", "REZ Name", "Technology"],
            _ISP26_FY_2026_2050,
            "MW",
        ),
        source_family = :generation_outlook,
    ),
    _isp2026_xlsx_source(
        id = :core_retirements,
        consumer = :read_isp2026_core_outlook,
        workbook = _ISP26_CORE_WORKBOOK,
        worksheet = "Retirements",
        cell_range = "A3:AA632",
        description = "2026 ISP core station-level retirement capacity outlook (hidden sheet).",
        columns = _isp2026_outlook_columns(
            ["CDP", "Region", "Station"],
            _ISP26_FY_2026_2050,
            "MW",
        ),
        source_family = :generation_retirement,
    ),
    _isp2026_xlsx_source(
        id = :renewable_energy_zones,
        consumer = :read_isp2026_renewable_energy_zones,
        worksheet = "Renewable energy zones",
        cell_range = "B6:E53",
        title_range = "B3:E3",
        note_ranges = ["B4:E4", "B55:E61"],
        description = "Renewable energy zones, Candidate Renewable Energy Zones — List of Candidate Renewable Energy Zones (REZs) by NEM region and zone (IDs and names by NEM region and ISP subregion)",
        columns = _isp2026_columns(["ID", "Name", "NEM region", "ISP sub-region"]),
        source_family = :renewable_energy_zones,
    ),
)

const _ISP26_CDP_PROJECT_COLUMNS = [
    "Central to North Queensland Reinforcement (Stage 1)",
    "Gladstone Project",
    "Brisbane Area 275 kV Reinforcement",
    "Central Queensland to Southern Queensland Expansion",
    "QNI Connect",
    "Sydney Ring South power flow control option",
    "Sydney Ring North (Hunter Transmission Project)",
    "Sydney Ring South - 500 kV option (Stage 1 and Stage 2)",
    "Central-West Orana REZ Expansion",
    "Switching Station near Wondalga",
    "VNI West",
    "Western Victoria Reinforcement program",
    "Eastern Victoria Reinforcement (Option 1)",
    "Eastern Victoria Reinforcement (Option 2)",
    "Gippsland Offshore Wind Transmission Stage 1",
    "Gippsland Offshore Wind Transmission Stage 2-Phase 1",
    "Gippsland Offshore Wind Transmission Stage 2-Phase 2",
    "Northern Transmission Project ",
    "Project Marinus Stage 2",
    "North West Tasmania REZ option",
    "Central Highlands REZ option",
    "Hunter-Central Coast REZ Expansion",
    "Dubbo Distribution Project (Option 1)",
    "Dubbo Distribution Project (Option 2a)",
]

const _ISP26_CDP_COLUMN_NAMES = vcat(["CDP", "Description"], _ISP26_CDP_PROJECT_COLUMNS)
const _ISP26_AVAILABLE_CDP_COLUMN_NAMES = ["CDP"]

register_source_specs!(
    _isp2026_xlsx_source(
        id = :core_cdps,
        consumer = :read_isp2026_core_outlook,
        workbook = _ISP26_CORE_WORKBOOK,
        worksheet = "CDPs",
        cell_range = "A3:Z38",
        description = "2026 ISP core CDP development-path catalogue.",
        columns = _isp2026_columns(_ISP26_CDP_COLUMN_NAMES),
        source_family = :cdp,
    ),
    _isp2026_xlsx_source(
        id = :core_available_cdps,
        consumer = :read_isp2026_core_outlook,
        workbook = _ISP26_CORE_WORKBOOK,
        worksheet = "Available CDPs",
        cell_range = "A3:A38",
        description = "2026 ISP core available CDP identifiers.",
        columns = _isp2026_columns(_ISP26_AVAILABLE_CDP_COLUMN_NAMES),
        source_family = :cdp,
    ),
)

# Every observed range below is the meaningful table extent verified directly against the
# supplied release; none is derived from a worksheet dimension or a computed offset.
const _ISP26_SENSITIVITY_TABLES = (
    (
        id = :constrained_delivery,
        label = "Constrained Delivery",
        workbook = "Sensitivities/2026 ISP - Step Change - Constrained Delivery.xlsx",
        capacity_range = "A3:AC3980",
        storage_capacity_range = "A3:AB1766",
        storage_energy_range = "A3:AB1754",
        rez_range = "A3:AC4520",
        cdps_range = "A3:Z21",
        available_cdps_range = "A3:A21",
    ),
    (
        id = :higher_demand,
        label = "Higher Demand",
        workbook = "Sensitivities/2026 ISP - Step Change - Higher Demand.xlsx",
        capacity_range = "A3:AC3096",
        storage_capacity_range = "A3:AB1374",
        storage_energy_range = "A3:AB1362",
        rez_range = "A3:AC3516",
        cdps_range = "A3:Z17",
        available_cdps_range = "A3:A17",
    ),
    (
        id = :higher_energy_efficiency,
        label = "Higher Energy Efficiency",
        workbook = "Sensitivities/2026 ISP - Step Change - Higher Energy Efficiency.xlsx",
        capacity_range = "A3:AC4643",
        storage_capacity_range = "A3:AB2060",
        storage_energy_range = "A3:AB2048",
        rez_range = "A3:AC5273",
        cdps_range = "A3:Z24",
        available_cdps_range = "A3:A24",
    ),
    (
        id = :lower_energy_efficiency,
        label = "Lower Energy Efficiency",
        workbook = "Sensitivities/2026 ISP - Step Change - Lower Energy Efficiency.xlsx",
        capacity_range = "A3:AC4643",
        storage_capacity_range = "A3:AB2060",
        storage_energy_range = "A3:AB2048",
        rez_range = "A3:AC5273",
        cdps_range = "A3:Z24",
        available_cdps_range = "A3:A24",
    ),
    (
        id = :no_further_cer_coordination,
        label = "No Further CER Coordination",
        workbook = "Sensitivities/2026 ISP - Step Change - No Further CER Coordination.xlsx",
        capacity_range = "A3:AC4422",
        storage_capacity_range = "A3:AB1962",
        storage_energy_range = "A3:AB1950",
        rez_range = "A3:AC5022",
        cdps_range = "A3:Z23",
        available_cdps_range = "A3:A23",
    ),
    (
        id = :no_further_vpp_uptake,
        label = "No Further VPP Uptake",
        workbook = "Sensitivities/2026 ISP - Step Change - No Further VPP Uptake.xlsx",
        capacity_range = "A3:AC4422",
        storage_capacity_range = "A3:AB1962",
        storage_energy_range = "A3:AB1950",
        rez_range = "A3:AC5022",
        cdps_range = "A3:Z23",
        available_cdps_range = "A3:A23",
    ),
)

# Every `Timings` sheet observed extent below is the meaningful table extent verified
# directly against the released Core scenario workbook; each scenario's own selected
# development-path options give it a distinct row count, so (unlike the other
# `_ISP26_CORE_WORKBOOK` tables above) one shared cell range cannot cover all three.
const _ISP26_CORE_TIMINGS_TABLES = (
    (scenario_id = 1, scenario = "Slower Growth", cell_range = "A1:F716"),
    (scenario_id = 2, scenario = "Step Change", cell_range = "A1:F853"),
    (scenario_id = 3, scenario = "Accelerated Transition", cell_range = "A1:F1055"),
)

for table in _ISP26_CORE_TIMINGS_TABLES
    register_source_specs!(
        _isp2026_xlsx_source(
            id = Symbol("core_timings_$(table.scenario_id)"),
            consumer = :read_isp2026_core_timings,
            workbook = "Core scenarios/2026 ISP - $(table.scenario) - Core.xlsx",
            worksheet = "Timings",
            cell_range = table.cell_range,
            description = "2026 ISP core $(table.scenario) Timings buildout schedule.",
            columns = _isp2026_columns([
                "Scenario",
                "CDP",
                "SensitivityName",
                "Line",
                "StartFYE",
                "LineName",
            ]),
            source_family = :network,
        ),
    )
end

const ISP26_SENSITIVITIES = Symbol[table.id for table in _ISP26_SENSITIVITY_TABLES]

function isp2026_sensitivity_label(id::Symbol)
    for table in _ISP26_SENSITIVITY_TABLES
        table.id == id && return table.label
    end
    throw(ArgumentError("Unknown 2026 ISP Step Change sensitivity: $(repr(id))."))
end

function _isp2026_sensitivity_spec(;
    id_suffix,
    sensitivity,
    worksheet,
    cell_range,
    columns,
    source_family,
)
    return _isp2026_xlsx_source(
        id = Symbol("sensitivity_$(sensitivity.id)_$(id_suffix)"),
        workbook = sensitivity.workbook,
        worksheet = worksheet,
        cell_range = cell_range,
        description = "2026 ISP Step Change $(sensitivity.label) sensitivity $(worksheet) table.",
        columns = columns,
        source_family = source_family,
        consumer = :read_isp2026_sensitivity_outlook,
    )
end

for sensitivity in _ISP26_SENSITIVITY_TABLES
    register_source_specs!(
        _isp2026_sensitivity_spec(
            id_suffix = :capacity,
            sensitivity = sensitivity,
            worksheet = "Capacity",
            cell_range = sensitivity.capacity_range,
            columns = _isp2026_outlook_columns(
                ["CDP", "Region", "Subregion", "Technology"],
                _ISP26_FY_2025_2050,
                "MW",
            ),
            source_family = :generation_outlook,
        ),
        _isp2026_sensitivity_spec(
            id_suffix = :storage_capacity,
            sensitivity = sensitivity,
            worksheet = "Storage Capacity",
            cell_range = sensitivity.storage_capacity_range,
            columns = _isp2026_outlook_columns(
                ["CDP", "Region", "Subregion", "storage category"],
                _ISP26_FY_2026_2050,
                "MW",
            ),
            source_family = :storage_outlook,
        ),
        _isp2026_sensitivity_spec(
            id_suffix = :storage_energy,
            sensitivity = sensitivity,
            worksheet = "Storage Energy",
            cell_range = sensitivity.storage_energy_range,
            columns = _isp2026_outlook_columns(
                ["CDP", "Region", "Subregion", "Technology"],
                _ISP26_FY_2026_2050,
                "GWh",
            ),
            source_family = :storage_outlook,
        ),
        _isp2026_sensitivity_spec(
            id_suffix = :rez_generation_capacity,
            sensitivity = sensitivity,
            worksheet = "REZ Generation Capacity",
            cell_range = sensitivity.rez_range,
            columns = _isp2026_outlook_columns(
                ["CDP", "Region", "REZ", "REZ Name", "Technology"],
                _ISP26_FY_2026_2050,
                "MW",
            ),
            source_family = :generation_outlook,
        ),
        _isp2026_sensitivity_spec(
            id_suffix = :cdps,
            sensitivity = sensitivity,
            worksheet = "CDPs",
            cell_range = sensitivity.cdps_range,
            columns = _isp2026_columns(_ISP26_CDP_COLUMN_NAMES),
            source_family = :cdp,
        ),
        _isp2026_sensitivity_spec(
            id_suffix = :available_cdps,
            sensitivity = sensitivity,
            worksheet = "Available CDPs",
            cell_range = sensitivity.available_cdps_range,
            columns = _isp2026_columns(_ISP26_AVAILABLE_CDP_COLUMN_NAMES),
            source_family = :cdp,
        ),
    )
end
