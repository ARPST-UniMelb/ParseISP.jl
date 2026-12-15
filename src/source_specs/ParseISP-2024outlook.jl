const ISP24_CONDENSED_CAPACITY_WORKBOOK = "Auxiliary/CapacityOutlook2024_Condensed.xlsx"
const ISP24_REZ_CAPACITY_WORKBOOK_PATTERN = "Auxiliary/2024 ISP - {scenario} - Core_REZCAP.xlsx"

const ISP24_RENEWABLE_ENERGY_ZONES_SOURCE = _isp2024_xlsx_source(
    id = :renewable_energy_zones,
    worksheet = "Renewable Energy Zones",
    cell_range = "B7:G50",
    title_range = "B2:B2",
    note_ranges = ["B3:B5", "B52:B59"],
    description = "Renewable Energy Zones, Candidate Renewable Energy Zones (identifiers, names, NEM/NTNDP zones, ISP subregions and regional cost-zone mappings)",
    source_family = :renewable_energy_zones,
    consumer = :renewable_generation_schedules,
)
const ISP24_CONDENSED_CAPACITY_OUTLOOK_SOURCE = _isp2024_xlsx_source(
    id = :condensed_capacity_outlook,
    workbook = ISP24_CONDENSED_CAPACITY_WORKBOOK,
    worksheet = "CapacityOutlook",
    cell_range = "A1:G14356",
    description = "Condensed scenario capacity outlook generated from the AEMO core workbooks.",
    columns = ColumnSpec[
        ColumnSpec(name = "Scenario"),
        ColumnSpec(name = "Subregion"),
        ColumnSpec(name = "Technology"),
        ColumnSpec(name = "date"),
        ColumnSpec(name = "value", data_type = :Real, unit = "MW"),
    ],
    source_family = :generation_outlook,
    consumer = :renewable_generation_schedules,
)
const ISP24_AUXILIARY_REZ_CAPACITY_SOURCE = _isp2024_xlsx_source(
    id = :auxiliary_rez_generation_capacity,
    workbook = ISP24_REZ_CAPACITY_WORKBOOK_PATTERN,
    worksheet = "REZ Generation Capacity",
    cell_range = "A1:AG2238",
    description = "Scenario-specific REZ generation capacities generated from the AEMO core workbooks.",
    columns = ColumnSpec[
        ColumnSpec(name = "CDP"),
        ColumnSpec(name = "REZ"),
        ColumnSpec(name = "Technology"),
    ],
    source_family = :generation_outlook,
    consumer = :renewable_generation_schedules,
)

const ISP24_CORE_CAPACITY_SOURCE = XlsxSourceSpec(
    id = :core_capacity_outlook,
    edition = 2024,
    workbook = "Core/{core_workbook}",
    worksheet = "Capacity",
    cell_range = "A3:AG5000",
    description = "Scenario generation-capacity outlook from an AEMO 2024 ISP core workbook.",
    source_family = :generation_outlook,
    consumer = :build_capacity_outlook_aux,
)
const ISP24_CORE_REZ_CAPACITY_SOURCE = XlsxSourceSpec(
    id = :core_rez_generation_capacity,
    edition = 2024,
    workbook = "Core/{core_workbook}",
    worksheet = "REZ Generation Capacity",
    cell_range = "A3:AG5000",
    description = "Scenario REZ generation-capacity table from an AEMO 2024 ISP core workbook.",
    source_family = :generation_outlook,
    consumer = :build_rez_capacity_aux,
)

register_source_specs!(
    ISP24_RENEWABLE_ENERGY_ZONES_SOURCE,
    ISP24_CONDENSED_CAPACITY_OUTLOOK_SOURCE,
    ISP24_AUXILIARY_REZ_CAPACITY_SOURCE,
    ISP24_CORE_CAPACITY_SOURCE,
    ISP24_CORE_REZ_CAPACITY_SOURCE,
)

# Meaningful Timings extents in the released 2024 Core scenario workbooks.
for table in (
    (scenario_id = 1, scenario = "Progressive Change", cell_range = "A1:F380"),
    (scenario_id = 2, scenario = "Step Change", cell_range = "A1:F403"),
    (scenario_id = 3, scenario = "Green Energy Exports", cell_range = "A1:F452"),
)
    register_source_specs!(
        XlsxSourceSpec(
            id = Symbol("core_timings_$(table.scenario_id)"),
            edition = 2024,
            workbook = "Core/2024 ISP - $(table.scenario) - Core.xlsx",
            worksheet = "Timings",
            cell_range = table.cell_range,
            description = "2024 ISP Core $(table.scenario) Line buildout timings for every published CDP.",
            columns = [
                ColumnSpec(name = name) for name in
                ("Scenario", "CDP", "SensitivityName", "Line", "StartFYE", "LineName")
            ],
            source_family = :network,
            consumer = :read_isp2024_core_timings,
        ),
    )
end
