const ISP24_VPP_CAPACITY_WORKBOOK = "Auxiliary/StorageCapacityOutlook_2024_ISP.xlsx"
const ISP24_VPP_ENERGY_WORKBOOK = "Auxiliary/StorageEnergyOutlook_2024_ISP.xlsx"

_isp2024_storage_source(; kwargs...) =
    _isp2024_xlsx_source(; source_family = :storage, consumer = :storage_assets, kwargs...)

const ISP24_BESS_PROPERTIES_SOURCE = _isp2024_storage_source(
    id = :bess_storage_properties,
    worksheet = "Storage properties",
    cell_range = "B4:H13",
    title_range = "B2:B2",
    note_ranges = ["B14:B18"],
    description = "Storage properties, Battery properties (efficiency, duration and operating-property assumptions)",
)
const ISP24_PUMPED_STORAGE_PROPERTIES_SOURCE = _isp2024_storage_source(
    id = :pumped_storage_properties,
    worksheet = "Storage properties",
    cell_range = "B22:K26",
    title_range = "B20:B20",
    note_ranges = ["B27:B31"],
    description = "Storage properties, Pumped hydro properties (operating-property assumptions)",
)
const ISP24_BESS_MAX_CAPACITY_SOURCE = _isp2024_storage_source(
    id = :bess_maximum_capacity,
    worksheet = "Maximum capacity",
    cell_range = "P8:U62",
    title_range = "P7:P7",
    note_ranges = ["B2:B2", "P63:P64"],
    description = "Maximum capacity, Generator nameplate capacity — Existing, Committed and Anticipated batteries (installed capacity, MW; energy, MWh)",
)
const ISP24_VPP_CAPACITY_SOURCE = _isp2024_xlsx_source(
    id = :vpp_capacity_outlook,
    workbook = ISP24_VPP_CAPACITY_WORKBOOK,
    worksheet = "{scenario}",
    cell_range = "A1:AG1769",
    description = "Scenario-specific coordinated CER storage capacity outlook.",
    source_family = :storage,
    consumer = :coordinated_cer_storage,
)
const ISP24_VPP_ENERGY_SOURCE = _isp2024_xlsx_source(
    id = :vpp_energy_outlook,
    workbook = ISP24_VPP_ENERGY_WORKBOOK,
    worksheet = "{scenario}",
    cell_range = "A1:AG1769",
    description = "Scenario-specific coordinated CER storage energy outlook.",
    source_family = :storage,
    consumer = :coordinated_cer_storage,
)

const ISP24_CORE_STORAGE_ENERGY_SOURCE = XlsxSourceSpec(
    id = :core_storage_energy_outlook,
    edition = 2024,
    workbook = "Core/{core_workbook}",
    worksheet = "Storage Energy",
    cell_range = "A3:AG5000",
    description = "Scenario storage-energy outlook from an AEMO 2024 ISP core workbook.",
    source_family = :storage_outlook,
    consumer = :build_storage_outlook_aux,
)
const ISP24_CORE_STORAGE_CAPACITY_SOURCE = XlsxSourceSpec(
    id = :core_storage_capacity_outlook,
    edition = 2024,
    workbook = "Core/{core_workbook}",
    worksheet = "Storage Capacity",
    cell_range = "A3:AG5000",
    description = "Scenario storage-capacity outlook from an AEMO 2024 ISP core workbook.",
    source_family = :storage_outlook,
    consumer = :build_storage_outlook_aux,
)

register_source_specs!(
    ISP24_BESS_PROPERTIES_SOURCE,
    ISP24_PUMPED_STORAGE_PROPERTIES_SOURCE,
    ISP24_BESS_MAX_CAPACITY_SOURCE,
    ISP24_VPP_CAPACITY_SOURCE,
    ISP24_VPP_ENERGY_SOURCE,
    ISP24_CORE_STORAGE_ENERGY_SOURCE,
    ISP24_CORE_STORAGE_CAPACITY_SOURCE,
)
