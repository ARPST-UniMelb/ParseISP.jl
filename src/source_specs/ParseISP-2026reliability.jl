#! format: off
const _ISP26_RELIABILITY_YEARS = [
    "$(year)-$(lpad(string(mod(year + 1, 100)), 2, '0'))" for year in 2025:2034
]
const _ISP26_RELIABILITY_COLUMNS = ["Fuel type", "Property", _ISP26_RELIABILITY_YEARS...]
const _ISP26_NEW_RELIABILITY_COLUMNS = [
    "Fuel type", "Full outage (% of time)", "Partial outage (% of time)",
    "Full outage MTTR (hrs)", "Partial outage MTTR (hrs)",
    "Partial Outage Derating Factor (%)", "notes",
]
const _ISP26_RETIREMENT_COLUMNS = [
    "IASR ID", "Power Station", "Technology Type", "Status",
    "Expected Closure Year (Calendar year)",
]
const _ISP26_COAL_MINIMUM_COLUMNS = [
    "IASR ID", "Power Station", "Technology Type", "IASR 2023 (Backcasting)",
    "Typical Lowest Band", "Minimum Continuous Operating Level",
]
const _ISP26_GPG_MINIMUM_COLUMNS = [
    "IASR ID", "Power Station", "Technology Type", "Min Stable Level (MW)",
]
const _ISP26_NEW_GPG_MINIMUM_COLUMNS = ["Technology", "Min Stable Level (% of nameplate)"]
const _ISP26_RAMP_COLUMNS = [
    "IASR ID", "Power Station", "Technology Type", "Max Ramp Up (MW/min)",
    "Max Ramp Down (MW/min)",
]
const _ISP26_NEW_RAMP_COLUMNS = ["Technology", "Max Ramp Up (MW/min)", "Max Ramp Down (MW/min)"]
#! format: on

_isp2026_reliability_columns(names) = ColumnSpec[ColumnSpec(name = name) for name in names]

register_source_specs!(
    _isp2026_xlsx_source(
        id = :generator_reliability_long_duration,
        consumer = :read_isp2026_generator_reliability_long_duration,
        worksheet = "Generator Reliability Settings",
        cell_range = "B10:M16",
        title_range = "B9:M9",
        note_ranges = ["B5:B5"],
        description = "Generator Reliability Settings, Existing generators - Unplanned Long Duration Outages (long-duration outage factors and MTTR)",
        columns = _isp2026_reliability_columns(_ISP26_RELIABILITY_COLUMNS),
        source_family = :generation_reliability,
    ),
    _isp2026_xlsx_source(
        id = :generator_reliability_outage_rates,
        consumer = :read_isp2026_generator_reliability_outage_rates,
        worksheet = "Generator Reliability Settings",
        cell_range = "B22:M57",
        title_range = "B21:M21",
        note_ranges = ["B3:B4", "B6:B6", "B58:M60"],
        description = "Generator Reliability Settings, Existing Generators - Unplanned Outage Rates and Mean Time To Repair Hours (MTTR) - Excluding Long Duration Unplanned Outages (outage rates, derating and MTTR)",
        columns = _isp2026_reliability_columns(_ISP26_RELIABILITY_COLUMNS),
        source_family = :generation_reliability,
    ),
    _isp2026_xlsx_source(
        id = :generator_reliability_new_entrants,
        consumer = :read_isp2026_generator_reliability_new_entrants,
        worksheet = "Generator Reliability Settings",
        cell_range = "B63:H84",
        title_range = "B62:H62",
        note_ranges = ["B85:H90"],
        description = "Generator Reliability Settings, New entrant technologies (outage and MTTR assumptions)",
        columns = _isp2026_reliability_columns(_ISP26_NEW_RELIABILITY_COLUMNS),
        source_family = :generation_reliability,
    ),
    _isp2026_xlsx_source(
        id = :generator_retirement,
        consumer = :read_isp2026_generator_retirement,
        worksheet = "Retirement",
        cell_range = "B12:F738",
        title_range = "B8:F8",
        note_ranges = ["B3:B5", "B9:F10"],
        description = "Retirement, Expected closure years (calendar year; participant-submitted and technical-life estimates)",
        columns = _isp2026_reliability_columns(_ISP26_RETIREMENT_COLUMNS),
        source_family = :generation_retirement,
    ),
    _isp2026_xlsx_source(
        id = :coal_minimum_stable_level,
        consumer = :read_isp2026_coal_minimum_stable_level,
        worksheet = "Coal Min Stable Level",
        cell_range = "B12:G57",
        title_range = "B2:G2",
        note_ranges = ["B3:G8", "B10:G10", "B58:G63"],
        description = "Coal Min Stable Level, Coal generator minimum stable level",
        columns = ColumnSpec[
            ColumnSpec(name = name, unit = index > 3 ? "MW" : nothing) for
            (index, name) in enumerate(_ISP26_COAL_MINIMUM_COLUMNS)
        ],
        source_family = :generation_operation,
    ),
    _isp2026_xlsx_source(
        id = :gpg_minimum_stable_level,
        consumer = :read_isp2026_gpg_minimum_stable_level,
        worksheet = "GPG Min Stable Level",
        cell_range = "B11:E150",
        title_range = "B10:E10",
        note_ranges = ["B3:B5"],
        description = "GPG Min Stable Level, GPG Minimum Stable Level (Time-Sequential Model) — Existing GPG Generators",
        columns = _isp2026_reliability_columns(_ISP26_GPG_MINIMUM_COLUMNS),
        source_family = :generation_operation,
    ),
    _isp2026_xlsx_source(
        id = :new_gpg_minimum_stable_level,
        consumer = :read_isp2026_new_gpg_minimum_stable_level,
        worksheet = "GPG Min Stable Level",
        cell_range = "G11:H32",
        title_range = "G10:H10",
        note_ranges = ["G33:H35"],
        description = "GPG Min Stable Level, GPG Minimum Stable Level (Time-Sequential Model) — New entrant technologies (% of nameplate)",
        columns = _isp2026_reliability_columns(_ISP26_NEW_GPG_MINIMUM_COLUMNS),
        source_family = :generation_operation,
    ),
    _isp2026_xlsx_source(
        id = :generator_max_ramp_rates,
        consumer = :read_isp2026_generator_max_ramp_rates,
        worksheet = "Max Ramp Rates",
        cell_range = "B8:F191",
        title_range = "B7:F7",
        note_ranges = ["B3:B4"],
        description = "Max Ramp Rates, Maximum Ramp Rates (Time-Sequential Model) — Existing thermal generators (MW/min)",
        columns = _isp2026_reliability_columns(_ISP26_RAMP_COLUMNS),
        source_family = :generation_operation,
    ),
    _isp2026_xlsx_source(
        id = :new_generator_max_ramp_rates,
        consumer = :read_isp2026_new_generator_max_ramp_rates,
        worksheet = "Max Ramp Rates",
        cell_range = "H8:J29",
        title_range = "H7:J7",
        note_ranges = ["B4:B4", "H30:J30"],
        description = "Max Ramp Rates, Maximum Ramp Rates (Time-Sequential Model) — New entrant technologies (MW/min)",
        columns = _isp2026_reliability_columns(_ISP26_NEW_RAMP_COLUMNS),
        source_family = :generation_operation,
    ),
)
