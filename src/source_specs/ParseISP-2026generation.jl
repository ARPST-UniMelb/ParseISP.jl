register_source_specs!(
    XlsxSourceSpec(
        id = :hybrid_site_limits,
        edition = 2026,
        workbook = _ISP26_INPUTS_WORKBOOK,
        worksheet = "Hybrid site limits",
        cell_range = "B9:G67",
        title_range = "B8:G8",
        description = "2026 ISP hybrid site limits table.",
        columns = _isp2026_columns([
            "IASR ID",
            "Status",
            "Technology",
            "Region",
            "Site Name",
            "Connection Capacity (MW)",
        ]),
        source_family = :generation_constraints,
    ),
)

#! format: off
const _ISP26_EXISTING_GENERATION_COLUMNS = [
    "IASR ID", "Power Station", "Technology Type", "Fuel Type", "Region",
    "Sub-region", "REZ Location", "REZ ID", "Status", "Regional build cost zone",
    "Maximum capacity (MW)", "Storage capacity (MWh)", "Summer peak rating (MW)",
    "Summer typical rating (MW)", "Winter rating (MW)", "Minimum Stable Limit",
    "No-Load Heat Rate", "Marginal Heat Rate", "Pumping efficiency (%)",
    "Charge efficiency (%)", "Discharge efficiency (%)", "Allowable max state of charge (%)",
    "Allowable min state of charge (%)", "Round trip efficiency (%)", "Annual degradation (%)",
    "Max Ramp Up (MW/min)", "Max Ramp Down (MW/min)",
    "Maintenance - Proportion of time out (%)",
    "Maintenance - Equivalent average days per year on planned outage",
    "Full outage (% of time)", "Partial outage (% of time)", "Full outage MTTR (hrs)",
    "Partial outage MTTR (hrs)", "Partial Outage Derating Factor (%)", "FOM (\$/kW/annum)",
    "VOM (\$/MWh sent-out)", "Heat rate (GJ/MWh HHV s.o.)", "Fuel cost (\$/GJ)",
    "Scope 1 Emissions (kg/MWh)", "MLF", "Auxiliary load (% of nameplate capacity)",
    "SRMC (\$/MWh)", "Expected Closure Year (Calendar year)",
    "Retirement / Rehabilitation cost (\$/MW)", "Fault Level Replacement Cost (\$M)",
]

const _ISP26_SEASONAL_RATING_FINANCIAL_YEARS = [
    "$(year)-$(lpad(mod(year + 1, 100), 2, '0'))" for year = 2025:2034
]
const _ISP26_SEASONAL_RATING_WINTER_YEARS = string.(2025:2034)
const _ISP26_SEASONAL_RATING_COLUMNS = vcat(
    ["IASR ID", "Power Station", "Status", "Region"],
    ["Summer Peak $(year)" for year in _ISP26_SEASONAL_RATING_FINANCIAL_YEARS],
    ["Summer Typical $(year)" for year in _ISP26_SEASONAL_RATING_FINANCIAL_YEARS],
    ["Winter $(year)" for year in _ISP26_SEASONAL_RATING_WINTER_YEARS],
)

const _ISP26_EMISSIONS_COLUMNS = [
    "IASR ID", "Power Station", "Technology",
    "Scope 1 emissions intensity (kg/MWh as-gen)",
]
const _ISP26_NEW_EMISSIONS_COLUMNS = [
    "Technology", "Scope 1 emissions intensity (kg/MWh as-gen)",
]
const _ISP26_MAXIMUM_CAPACITY_COLUMNS = [
    "IASR ID", "Power Station", "Status5", "Technology", "Region",
    "Installed capacity (MW)", "Storage Capacity (MWh)", "Commissioning date", "Policy",
]
const _ISP26_NEW_MAXIMUM_CAPACITY_COLUMNS = [
    "Technology Type", "Unit size (MW)", "Number of units", "Total plant size (MW)",
]
const _ISP26_NEW_ENTRANT_DATA_SUMMARY_COLUMNS = [
    "IASR ID", "Power Station", "Technology Type", "Fuel Type", "Region", "Sub-region",
    "REZ location", "REZ ID", "Status", "Regional build cost zone", "Maximum capacity (MW)",
    "Storage capacity (hours)", "Summer peak rating\n(% of nameplate)",
    "Summer typical rating\n(% of nameplate)", "Winter rating\n(% of nameplate)",
    "Min Stable Level \n(% of nameplate)", "No-Load  Heat Rate", "Marginal Heat Rate",
    "Pumping efficiency (%)", "Charge efficiency (%)", "Discharge efficiency (%)",
    "Allowable max state of charge (%)", "Allowable min state of charge (%)",
    "Round trip efficiency (%)", "Annual degradation (%)", "Max Ramp Up\n(MW/min)",
    "Max Ramp Down\n(MW/min)", "Maintenance - Proportion of time out (%)",
    "Maintenance - Equivalent average days per year on planned outage",
    "Full outage (% of time)", "Partial outage (% of time)", "Full outage MTTR (hrs)",
    "Partial outage MTTR (hrs)", "Partial Outage Derating Factor (%)",
    "Locational Cost Factors", "FOM (\$/kW/annum)", "VOM \n(\$/MWh sent-out)",
    "Heat rate\n(GJ/MWh HHV s.o.)", "Fuel cost (\$/GJ)1",
    "Scope 1 Emissions (kg/MWh)", "MLF", "Auxiliary load (% of nameplate capacity)",
    "SRMC (\$/MWh)", "Expected Closure Year (Calendar year)",
    "Retirement / Rehabilitation cost \n(\$/MW)", "Build cost (\$/kW)",
    "Connection cost (\$/kW)", "Efficient Level of System Strength Cost (\$/kW)",
    "Balance of Plant consumption (%)", "WACC (%)", "Total lead time (years)",
    "Economic life (years)", "Technical life (years)",
]

# Existing Gen Data Summary reads each of these directly by IASR ID via a workbook
# XLOOKUP/INDEX-MATCH formula against the sheet named in the source id below; the exact
# cell ranges here match those formulas' own lookup ranges.
const _ISP26_GENERATOR_FIXED_OPEX_COLUMNS =
    ["IASR ID", "Power Station", "Technology", "Fixed OPEX\n(\$/kW/year)4"]
const _ISP26_GENERATOR_VARIABLE_OPEX_COLUMNS =
    ["IASR ID", "Power Station / Technology", "Technology", "Variable OPEX\n(\$/MWh sent out)1,4"]
const _ISP26_GENERATOR_HEAT_RATE_COLUMNS =
    ["IASR ID", "Power Station", "Technology", "Heat rate (GJ/MWh)"]
const _ISP26_GENERATOR_AUXILIARY_LOAD_COLUMNS =
    ["IASR ID", "Power Station", "Technology", "Auxiliary load (% of generation)"]

_isp2026_fuel_price_financial_years(first_year::Integer, last_year::Integer) =
    ["$(year)-$(lpad(mod(year + 1, 100), 2, '0'))" for year = first_year:last_year]

const _ISP26_GENERATOR_FUEL_PRICE_COLUMNS = vcat(
    ["Generator", "Status", "Region", "Fuel type", "REZ/Sub-region", "Fuel cost mapping"],
    _isp2026_fuel_price_financial_years(2025, 2054),
)

const _ISP26_SUMMARY_MAPPING_COLUMNS = [
    "RowID", "IASR ID / DLT names", "Power Station", "Technology Type", "Region",
    "Sub-region", "REZ Location", "REZ ID", "Status", "Regional build cost zone",
    "Uptake", "Fuel type", "Fuel cost mapping", "Maintenance duration (%)",
    "Forced outage rate", "Partial outage (% of time)", "Mean time to repair",
    "Partial outage", "Minimum load (MW)", "Maximum capacity factor (%)",
    "FOM (\$/kW/annum)", "VOM (\$/MWh sent-out)", "Heat rate", "Pumping efficiency (%)",
    "MLF", "Auxiliary load (%)", "Connection cost", "Region (2)", "Build limit",
    "Region (3)", "Total lead time",
]
#! format: on

const _ISP26_EXISTING_GENERATION_QUALIFIERS = Dict(
    "Summer peak rating (MW)" => [(3, "2025-26")],
    "Summer typical rating (MW)" => [(3, "2032-33")],
    "Winter rating (MW)" => [(3, "2033")],
    "Full outage (% of time)" => [(2, "Full outage (% of time)"), (3, "2025-26")],
    "Partial outage (% of time)" => [(2, "Partial outage (% of time)"), (3, "2025-26")],
    "Full outage MTTR (hrs)" => [(2, "Full outage MTTR (hrs)"), (3, "2025-26")],
    "Partial outage MTTR (hrs)" => [(2, "Partial outage MTTR (hrs)"), (3, "2025-26")],
    "Partial Outage Derating Factor (%)" =>
        [(2, "Partial Outage Derating Factor (%)"), (3, "2025-26")],
    "Fuel cost (\$/GJ)" => [(2, "Step Change"), (3, "2025-26")],
    "Scope 1 Emissions (kg/MWh)" => [(2, "Accelerated Transition"), (3, "2025-26")],
)

function _isp2026_generation_column_description(name)
    qualifiers = get(_ISP26_EXISTING_GENERATION_QUALIFIERS, name, nothing)
    qualifiers === nothing && return ""
    return join(
        ["Workbook row $(row + 9): `$(value)`" for (row, value) in qualifiers],
        "; ",
    )
end

_isp2026_generation_columns(names; descriptions = Dict()) = ColumnSpec[
    ColumnSpec(name = name, description = get(descriptions, name, "")) for name in names
]

const _ISP26_EXISTING_GENERATION_COLUMN_SPECS = _isp2026_generation_columns(
    _ISP26_EXISTING_GENERATION_COLUMNS;
    descriptions = Dict(
        name => _isp2026_generation_column_description(name) for
        name in keys(_ISP26_EXISTING_GENERATION_QUALIFIERS)
    ),
)

_isp2026_numeric_tail_columns(names, unit) = ColumnSpec[
    ColumnSpec(
        name = name,
        data_type = name == last(names) ? :Real : nothing,
        unit = name == last(names) ? unit : nothing,
    ) for name in names
]

_isp2026_generation_source(; kwargs...) =
    _isp2026_xlsx_source(; source_family = :generation, kwargs...)

register_source_specs!(
    _isp2026_generation_source(
        id = :existing_generator_summary,
        worksheet = "Existing Gen Data Summary",
        cell_range = "B10:AT738",
        title_range = "B2:AT2",
        note_ranges = ["B3:AT7"],
        description = "2026 ISP unit-level existing generation inventory and attributes.",
        columns = _ISP26_EXISTING_GENERATION_COLUMN_SPECS,
    ),
    _isp2026_generation_source(
        id = :seasonal_ratings,
        consumer = :read_isp2026_seasonal_ratings,
        worksheet = "Seasonal ratings",
        cell_range = "B43:AI770",
        title_range = "B42:AI42",
        note_ranges = ["B3:B7", "F43:AI44"],
        description = "Seasonal ratings, Seasonal ratings (available for dispatch in each season) — Existing, Committed, Anticipated, and Additional generators (annual Summer Peak, Summer Typical and Winter ratings; summer columns are labelled by financial year and winter columns by calendar year)",
        columns = [
            ColumnSpec(
                name = name,
                data_type = i > 4 ? :Real : nothing,
                unit = i > 4 ? "MW" : nothing,
            ) for (i, name) in enumerate(_ISP26_SEASONAL_RATING_COLUMNS)
        ],
    ),
    _isp2026_generation_source(
        id = :generator_emissions_intensity,
        consumer = :read_isp2026_generator_emissions_intensity,
        worksheet = "Emissions intensity",
        cell_range = "B8:E734",
        title_range = "B4:E4",
        note_ranges = ["B5:E5", "G5:H5", "B735:E744"],
        description = "Emissions intensity, Existing, Committed, Anticipated, Additional generators (Scope 1 emissions intensity, kg/MWh as-generated)",
        columns = _isp2026_numeric_tail_columns(
            _ISP26_EMISSIONS_COLUMNS,
            "kg/MWh as-generated",
        ),
    ),
    _isp2026_generation_source(
        id = :new_entrant_emissions_intensity,
        consumer = :read_isp2026_new_entrant_emissions_intensity,
        worksheet = "Emissions intensity",
        cell_range = "G8:H29",
        title_range = "G4:H4",
        note_ranges = ["G5:H5"],
        description = "Emissions intensity, New entrant technologies (emissions intensity)",
        columns = _isp2026_numeric_tail_columns(
            _ISP26_NEW_EMISSIONS_COLUMNS,
            "kg/MWh as-generated",
        ),
    ),
    _isp2026_generation_source(
        id = :generator_maximum_capacity,
        consumer = :read_isp2026_generator_maximum_capacity,
        worksheet = "Maximum capacity",
        cell_range = "B10:J736",
        title_range = "B9:J9",
        note_ranges = ["B2:B6", "B737:J750"],
        description = "Maximum capacity, Generator nameplate capacity — Existing, Committed, Anticipated, and Additional generators (nameplate capacity, MW; storage energy capacity, MWh; for operational-cost calculations)",
        columns = _isp2026_generation_columns(_ISP26_MAXIMUM_CAPACITY_COLUMNS),
    ),
    _isp2026_generation_source(
        id = :generator_seasonal_ratings,
        consumer = :read_isp2026_generator_seasonal_ratings,
        worksheet = "Seasonal ratings",
        cell_range = "B43:AI770",
        title_range = "B42:AI42",
        note_ranges = ["B3:B7", "F43:AI44"],
        description = "Seasonal ratings, Seasonal ratings (available for dispatch in each season) — Existing, Committed, Anticipated, and Additional generators (named-generator summer-peak, summer-typical and winter ratings by year; summer columns are labelled by financial year and winter columns by calendar year)",
    ),
    _isp2026_generation_source(
        id = :new_entrant_maximum_capacity,
        consumer = :read_isp2026_new_entrant_maximum_capacity,
        worksheet = "Maximum capacity",
        cell_range = "L10:O31",
        title_range = "L9:O9",
        note_ranges = ["B7:B7", "L32:O32"],
        description = "Maximum capacity, Generator nameplate capacity — New generation technologies (unit size, number of units and total plant capacity, MW)",
        columns = ColumnSpec[
            ColumnSpec(
                name = name,
                data_type = i in (2, 4) ? :Real : i == 3 ? :Integer : nothing,
                unit = i in (2, 4) ? "MW" : nothing,
            ) for (i, name) in enumerate(_ISP26_NEW_MAXIMUM_CAPACITY_COLUMNS)
        ],
    ),
    _isp2026_generation_source(
        id = :new_entrant_data_summary,
        worksheet = "New Entrant Data Summary",
        cell_range = "B9:BB535",
        title_range = "B2:BB2",
        note_ranges = ["B3:BB5"],
        description = "2026 ISP candidate-level new-entrant generation and storage technical and cost summary.",
        columns = ColumnSpec[
            ColumnSpec(
                name = name,
                data_type = name == "Maximum capacity (MW)" ? :Real : nothing,
                unit = name == "Maximum capacity (MW)" ? "MW" : nothing,
            ) for name in _ISP26_NEW_ENTRANT_DATA_SUMMARY_COLUMNS
        ],
    ),
    _isp2026_generation_source(
        id = :generator_fixed_opex,
        consumer = :read_isp2026_generator_fixed_opex,
        worksheet = "Fixed OPEX",
        cell_range = "B6:E733",
        title_range = "B5:E5",
        note_ranges = ["B2:B3", "B734:E739"],
        description = "Fixed OPEX, Fixed operating and maintenance cost (real 2025 dollars) — Existing, Committed, Anticipated, and Additional generators (\$/kW/year)",
        columns = _isp2026_generation_columns(_ISP26_GENERATOR_FIXED_OPEX_COLUMNS),
    ),
    _isp2026_generation_source(
        id = :generator_variable_opex,
        consumer = :read_isp2026_generator_variable_opex,
        worksheet = "Variable OPEX",
        cell_range = "B6:E733",
        title_range = "B5:E5",
        note_ranges = ["B2:B3", "B734:E738"],
        description = "Variable OPEX, Variable operating and maintenance cost (real 2025 dollars) — Existing, Committed, Anticipated, and Additional generators (\$/MWh sent out)",
        columns = _isp2026_generation_columns(_ISP26_GENERATOR_VARIABLE_OPEX_COLUMNS),
    ),
    _isp2026_generation_source(
        id = :generator_heat_rates,
        consumer = :read_isp2026_generator_heat_rates,
        worksheet = "Heat rates",
        cell_range = "B8:E734",
        title_range = "B7:E7",
        note_ranges = ["B3:B4", "B735:E740"],
        description = "Heat rates, Existing, Committed, Anticipated, and Additional generators (GJ/MWh, as-generated HHV)",
        columns = _isp2026_generation_columns(_ISP26_GENERATOR_HEAT_RATE_COLUMNS),
    ),
    _isp2026_generation_source(
        id = :generator_fuel_price,
        consumer = :read_isp2026_generator_fuel_price,
        worksheet = "Fuel Price Summary",
        cell_range = "B12:AK738",
        title_range = "B11:AK11",
        note_ranges = ["B2:B3", "B7:C9"],
        description = "Fuel Price Summary, Fuel Price (\$/GJ) — Existing generators (existing, committed, anticipated and additional generators, for the workbook's selected scenario)",
        columns = _isp2026_generation_columns(_ISP26_GENERATOR_FUEL_PRICE_COLUMNS),
    ),
    _isp2026_generation_source(
        id = :new_entrant_fixed_opex,
        consumer = :build_isp2026_new_entrant_economics,
        worksheet = "Fixed OPEX",
        cell_range = "G6:H28",
        title_range = "G5:I5",
        note_ranges = ["B2:B3", "G29:I32"],
        description = "Fixed OPEX, Fixed operating and maintenance cost (real 2025 dollars) — New entrant technologies (base value, \$/kW/year, before the locational cost factor)",
    ),
    _isp2026_generation_source(
        id = :new_entrant_variable_opex,
        consumer = :build_isp2026_new_entrant_economics,
        worksheet = "Variable OPEX",
        cell_range = "G6:H28",
        title_range = "G5:H5",
        note_ranges = ["B2:B3", "G29:H32"],
        description = "Variable OPEX, Variable operating and maintenance cost (real 2025 dollars) — New entrant technologies (base value, \$/MWh sent out, before the locational cost factor)",
    ),
    _isp2026_generation_source(
        id = :new_entrant_heat_rates,
        consumer = :build_isp2026_new_entrant_economics,
        worksheet = "Heat rates",
        cell_range = "H8:I29",
        title_range = "H7:I7",
        note_ranges = ["B3:B4", "H30:I31"],
        description = "Heat rates, New entrant technologies (GJ/MWh, as-generated HHV)",
    ),
    _isp2026_generation_source(
        id = :new_entrant_fuel_price,
        consumer = :build_isp2026_new_entrant_economics,
        worksheet = "Fuel Price Summary",
        cell_range = "B744:AK1268",
        title_range = "B743:AK743",
        note_ranges = ["B2:B3", "B7:C9"],
        description = "Fuel Price Summary, Fuel Price (\$/GJ) — New entrant generators (candidate fuel price for the workbook's selected scenario)",
    ),
    _isp2026_generation_source(
        id = :new_entrant_locational_cost_factors,
        consumer = :build_isp2026_new_entrant_economics,
        worksheet = "Locational Cost Factors",
        cell_range = "B162:X227",
        title_range = "B161:X161",
        note_ranges = ["B3:B6"],
        description = "Locational Cost Factors, Locational cost factors — Technology-specific locational cost factors by build-cost zone",
    ),
    _isp2026_generation_source(
        id = :gpg_biomethane_emissions_factor,
        consumer = :build_isp2026_new_entrant_economics,
        worksheet = "GPG emissions reduction - BioM",
        cell_range = "B8:AF11",
        title_range = "B2:AF2",
        note_ranges = ["B3:AF6", "B12:AF12"],
        description = "GPG emissions reduction - BioM, Gas-powered generation emissions factor (due to biomethane blending) by scenario and financial year",
    ),
    _isp2026_generation_source(
        id = :lead_time_and_project_life,
        consumer = :build_isp2026_new_entrant_economics,
        worksheet = "Lead time and project life",
        cell_range = "B6:H27",
        title_range = "B2:H2",
        note_ranges = ["B3:H4", "B28:H35"],
        description = "Lead time and project life, new-entrant development and total lead times, construction time, and economic and technical lives (years); header footnotes map C to 1-2, D to 3, F to 4 and 7, G to 5, and H to 6",
    ),
)

const _ISP26_SUMMARY_MAPPING_SECTIONS = (
    (
        id = :summary_mapping_named_assets,
        source_section = :named_asset,
        range = "B4:AF732",
        title_row = 2,
        consumer = :build_isp2026_asset_catalogue,
        note_ranges = ["B733:AF733"],
        title = "Summary Mapping - Existing, Committed, Anticipated",
    ),
    (
        id = :summary_mapping_cer,
        source_section = :cer,
        range = "B737:AF786",
        title_row = 734,
        consumer = :read_isp2026_generator_summary_mapping,
        note_ranges = String[],
        title = "Summary Mapping - Consumer Energy Resources",
    ),
    (
        id = :summary_mapping_new_entrant_assets,
        source_section = :new_entrant_asset,
        range = "B793:AF1316",
        title_row = 790,
        consumer = :build_isp2026_asset_catalogue,
        note_ranges = String[],
        title = "Summary Mapping - New Entrant",
    ),
    (
        id = :summary_mapping_new_entrant_electrolysers,
        source_section = :new_entrant_electrolyser,
        range = "B1322:AF1381",
        title_row = 1319,
        consumer = :read_isp2026_generator_summary_mapping,
        note_ranges = String[],
        title = "Summary Mapping - New Entrant Electrolysers",
    ),
)

for section in _ISP26_SUMMARY_MAPPING_SECTIONS
    register_source_specs!(
        _isp2026_xlsx_source(
            id = section.id,
            worksheet = "Summary Mapping",
            cell_range = section.range,
            title_range = "C$(section.title_row):C$(section.title_row)",
            note_ranges = section.note_ranges,
            consumer = section.consumer,
            description = section.id == :summary_mapping_named_assets ?
                          "Summary Mapping, Summary Mapping - Existing, Committed, Anticipated (existing, committed, anticipated and Additional policy-supported project records; shared three-row header at B4:AF6)" :
                          "Summary Mapping, $(section.title) (shared three-row header at B4:AF6)",
            columns = _isp2026_generation_columns(_ISP26_SUMMARY_MAPPING_COLUMNS),
            source_family = :generation,
        ),
    )
end
