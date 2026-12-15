_isp2024_generator_source(; kwargs...) = _isp2024_xlsx_source(;
    source_family = :generation,
    consumer = :generator_assets,
    kwargs...,
)

const ISP24_SUMMARY_MAPPING_SOURCE = _isp2024_xlsx_source(
    id = :summary_mapping,
    worksheet = "Summary Mapping",
    cell_range = "B4:AG680",
    title_range = "B2:B2",
    note_ranges = ["AA4:AA4", "B314:B314", "B372:B372"],
    description = "Summary Mapping, generator, storage, and new-entrant mapping rows; each reader takes the rows and columns it uses",
    source_family = :generation,
    consumer = :isp2024_summary_mapping_table,
)
const ISP24_EXISTING_GENERATOR_MAX_CAPACITY_SOURCE = _isp2024_generator_source(
    id = :existing_generator_maximum_capacity,
    worksheet = "Maximum capacity",
    cell_range = "B8:D260",
    title_range = "B7:B7",
    note_ranges = ["B2:B4", "B261:B263"],
    description = "Maximum capacity, Generator nameplate capacity — Existing generators (installed capacity, MW)",
)
const ISP24_COMMITTED_GENERATOR_MAX_CAPACITY_SOURCE = _isp2024_generator_source(
    id = :committed_generator_maximum_capacity,
    worksheet = "Maximum capacity",
    cell_range = "F8:I35",
    title_range = "F7:F7",
    note_ranges = ["B2:B4", "F36:F36"],
    description = "Maximum capacity, Generator nameplate capacity — Committed projects (installed capacity, MW; commissioning date)",
)
const ISP24_ANTICIPATED_GENERATOR_MAX_CAPACITY_SOURCE = _isp2024_generator_source(
    id = :anticipated_generator_maximum_capacity,
    worksheet = "Maximum capacity",
    cell_range = "K8:N24",
    title_range = "K7:K7",
    note_ranges = ["B2:B2", "K25:K25"],
    description = "Maximum capacity, Generator nameplate capacity — Anticipated projects (installed capacity, MW; indicative commissioning date)",
)
const ISP24_COAL_MINIMUM_STABLE_GENERATION_SOURCE = _isp2024_generator_source(
    id = :coal_minimum_stable_generation,
    worksheet = "Generation limits",
    cell_range = "B8:D52",
    title_range = "B7:B7",
    note_ranges = ["B4:B5"],
    description = "Generation limits, Generator operating limits — Coal minimum stable level (MW, existing generators)",
)
const ISP24_GPG_MINIMUM_STABLE_GENERATION_SOURCE = _isp2024_generator_source(
    id = :gpg_minimum_stable_generation,
    worksheet = "GPG Min Stable Level",
    cell_range = "B9:E34",
    title_range = "B8:B8",
    note_ranges = ["B3:B5"],
    description = "GPG Min Stable Level, Minimum Stable Level (Time-Sequential Model) — Existing generators (minimum stable level, MW; existing CCGT and gas-fired steam turbine units)",
)
const ISP24_GENERATOR_MIN_UP_DOWN_SOURCE = _isp2024_generator_source(
    id = :generator_minimum_up_down_times,
    worksheet = "Min Up&Down Times",
    cell_range = "B8:E25",
    title_range = "B7:B7",
    note_ranges = ["B3:B5"],
    description = "Min Up&Down Times, Minimum Up and Down Times (Time-Sequential Model) — Existing generators (minimum up/down times, hours)",
)
const ISP24_GENERATOR_RAMP_RATES_SOURCE = _isp2024_generator_source(
    id = :generator_maximum_ramp_rates,
    worksheet = "Max Ramp Rates",
    cell_range = "B8:F72",
    title_range = "B7:B7",
    note_ranges = ["B3:B5"],
    description = "Max Ramp Rates, Maximum Ramp Rates (Time-Sequential Model) — Existing generators (maximum ramp up/down rates, MW/min)",
)
const ISP24_CCGT_UNIT_MAX_CAPACITY_SOURCE = _isp2024_generator_source(
    id = :ccgt_unit_maximum_capacity,
    worksheet = "CCGT Unit Max Capacity",
    cell_range = "B7:E23",
    title_range = "B6:B6",
    note_ranges = ["B2:B4"],
    description = "CCGT Unit Max Capacity, Separate Maximum Capacities for the gas and steam turbines of CCGTs — Existing generators (maximum capacity, MW)",
)
const ISP24_GENERATOR_RETIREMENTS_SOURCE = _isp2024_generator_source(
    id = :generator_retirements,
    worksheet = "Retirement",
    cell_range = "B9:D460",
    title_range = "B5:B5",
    note_ranges = ["B3:B4", "B6:B7", "B461:B461"],
    description = "Retirement, Expected closure years (calendar year; generator units used in ISP 2024 modelling)",
)
const ISP24_EXISTING_GENERATOR_RELIABILITY_SOURCE = _isp2024_generator_source(
    id = :existing_generator_reliability,
    worksheet = "Generator Reliability Settings",
    cell_range = "B20:G28",
    title_range = "B18:B18",
    note_ranges = ["B19:G19", "B29:G36"],
    description = "Generator Reliability Settings, Existing generators Outages (Outage rates for year 2023-24) (existing generator and battery outage rates, repair times and derating factors)",
)
const ISP24_NEW_GENERATOR_RELIABILITY_SOURCE = _isp2024_generator_source(
    id = :new_generator_reliability,
    worksheet = "Generator Reliability Settings",
    cell_range = "I20:N40",
    title_range = "I18:I18",
    note_ranges = ["I19:N19", "I41:N46"],
    description = "Generator Reliability Settings, New entrant technologies (new entrant generator and storage outage rates, repair times and derating factors)",
)
const ISP24_EXISTING_GENERATOR_SUMMARY_SOURCE = _isp2024_generator_source(
    id = :existing_generator_summary,
    worksheet = "Existing Gen Data Summary",
    cell_range = "B10:U264",
    title_range = "B9:B9",
    note_ranges = ["B3:B7"],
    description = "Existing Gen Data Summary, Generator Summary - Existing, Committed and Anticipated generators — Existing generators (records used to construct generator assets)",
)
const ISP24_COMMITTED_GENERATOR_SUMMARY_SOURCE = _isp2024_generator_source(
    id = :committed_generator_summary,
    worksheet = "Existing Gen Data Summary",
    cell_range = "B268:U297",
    title_range = "B267:B267",
    note_ranges = ["B3:B7"],
    description = "Existing Gen Data Summary, Generator Summary - Existing, Committed and Anticipated generators — Committed generators (records used to construct generator assets)",
)
const ISP24_ANTICIPATED_GENERATOR_SUMMARY_SOURCE = _isp2024_generator_source(
    id = :anticipated_generator_summary,
    worksheet = "Existing Gen Data Summary",
    cell_range = "B301:U319",
    title_range = "B300:B300",
    note_ranges = ["B3:B7"],
    description = "Existing Gen Data Summary, Generator Summary - Existing, Committed and Anticipated generators — Anticipated projects (records used to construct generator assets)",
)
# The three blocks share one header layout and are stacked in worksheet order.
const ISP24_EXISTING_GENERATOR_SUMMARY_SOURCES = (
    ISP24_EXISTING_GENERATOR_SUMMARY_SOURCE,
    ISP24_COMMITTED_GENERATOR_SUMMARY_SOURCE,
    ISP24_ANTICIPATED_GENERATOR_SUMMARY_SOURCE,
)
const ISP24_ADDITIONAL_GENERATOR_SUMMARY_SOURCE = _isp2024_generator_source(
    id = :additional_generator_summary,
    worksheet = "Existing Gen Data Summary",
    cell_range = "B382:U397",
    title_range = "B381:B381",
    note_ranges = ["B3:B7"],
    description = "Existing Gen Data Summary, Generator Summary - Existing, Committed and Anticipated generators — Additional projects (rows appended to the primary generator summary)",
)
const ISP24_GENERATOR_EMISSIONS_SOURCE = _isp2024_generator_source(
    id = :generator_emissions_intensity,
    worksheet = "Emissions intensity",
    cell_range = "B7:D73",
    title_range = "B4:B4",
    note_ranges = ["B5:B5", "B74:B79"],
    description = "Emissions intensity, Existing, Committed, Anticipated, Additional generators (Scope 1 emissions intensity, kg/MWh as-generated)",
)
const ISP24_EXISTING_GENERATORS_SOURCE = _isp2024_xlsx_source(
    id = :existing_generators,
    worksheet = "Existing Gen Data Summary",
    cell_range = "B10:K264",
    title_range = "B9:B9",
    note_ranges = ["B3:B7"],
    description = "Existing Gen Data Summary, Generator Summary - Existing, Committed and Anticipated generators — Existing generators, columns B:K (used to allocate installed solar and wind capacity)",
    source_family = :generation,
    consumer = :renewable_generation_schedules,
)
const ISP24_COMMITTED_GENERATORS_SOURCE = _isp2024_xlsx_source(
    id = :committed_generators,
    worksheet = "Existing Gen Data Summary",
    cell_range = "B268:K297",
    title_range = "B267:B267",
    note_ranges = ["B3:B7"],
    description = "Existing Gen Data Summary, Generator Summary - Existing, Committed and Anticipated generators — Committed generators, columns B:K (used to allocate installed solar and wind capacity)",
    source_family = :generation,
    consumer = :renewable_generation_schedules,
)
# The existing and committed blocks share one header layout and are stacked in worksheet order.
const ISP24_EXISTING_AND_COMMITTED_GENERATORS_SOURCES =
    (ISP24_EXISTING_GENERATORS_SOURCE, ISP24_COMMITTED_GENERATORS_SOURCE)

register_source_specs!(
    ISP24_SUMMARY_MAPPING_SOURCE,
    ISP24_EXISTING_GENERATOR_MAX_CAPACITY_SOURCE,
    ISP24_COMMITTED_GENERATOR_MAX_CAPACITY_SOURCE,
    ISP24_ANTICIPATED_GENERATOR_MAX_CAPACITY_SOURCE,
    ISP24_COAL_MINIMUM_STABLE_GENERATION_SOURCE,
    ISP24_GPG_MINIMUM_STABLE_GENERATION_SOURCE,
    ISP24_GENERATOR_MIN_UP_DOWN_SOURCE,
    ISP24_GENERATOR_RAMP_RATES_SOURCE,
    ISP24_CCGT_UNIT_MAX_CAPACITY_SOURCE,
    ISP24_GENERATOR_RETIREMENTS_SOURCE,
    ISP24_EXISTING_GENERATOR_RELIABILITY_SOURCE,
    ISP24_NEW_GENERATOR_RELIABILITY_SOURCE,
    ISP24_EXISTING_GENERATOR_SUMMARY_SOURCES...,
    ISP24_ADDITIONAL_GENERATOR_SUMMARY_SOURCE,
    ISP24_GENERATOR_EMISSIONS_SOURCE,
    ISP24_EXISTING_AND_COMMITTED_GENERATORS_SOURCES...,
)

const ISP24_THERMAL_CORE_BUILT_SOURCE = XlsxSourceSpec(
    id = :thermal_core_dispatchable_built,
    edition = 2024,
    workbook = "Core/{core_workbook}",
    worksheet = "Dispatchable Built",
    cell_range = "A3:AG5000",
    source_family = :generation_outlook,
    consumer = :read_isp2024_thermal_core_controls,
    description = "Cumulative dispatchable capacity built in the 2024 Core development paths.",
)
const ISP24_THERMAL_CORE_RETIRED_SOURCE = XlsxSourceSpec(
    id = :thermal_core_dispatchable_retired,
    edition = 2024,
    workbook = "Core/{core_workbook}",
    worksheet = "Dispatchable Retired",
    cell_range = "A3:AG5000",
    source_family = :generation_outlook,
    consumer = :read_isp2024_thermal_core_controls,
    description = "Cumulative dispatchable capacity retired in the 2024 Core development paths.",
)

register_source_specs!(ISP24_THERMAL_CORE_BUILT_SOURCE, ISP24_THERMAL_CORE_RETIRED_SOURCE)
