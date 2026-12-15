"""Source-faithful readers and source-side contracts for 2026 ISP storage."""

# Cethana's reliability label omits the storage-duration suffix used by Storage properties.
#! format: off
const _ISP26_ESS_NEW_RELIABILITY_KEYS = Dict(
    "BOTN - Cethana - 20h" => "BOTN - Cethana",
)
#! format: on

# Lower Tumut has no 2026 duration; derive it from the 2024 Tumut 3 energy
# (60000 MWh) and 2026 capacity.
# TODO: replace this fallback when a native 2026 Lower Tumut duration or energy source is available.
const _ISP26_LOWER_TUMUT_2024_EMAX_MWH = 60000.0

# NOTE: Storage properties footnote 2: "Tumut 3 only has 600MW of Pump Capacity
# (200MW x3 of 6 units)". The same 600 MW is the 2024 ISP Tumut 3 pump capacity.
const _ISP26_TUMUT3_PUMP_CAPACITY_MW = 600.0

# NOTE: the workbook labels Tumut 3 `Hydro`, so 2026 ISP builds it as six generators.
# As in 2024 ISP, ParseISP treats it as one pumped-hydro ESS instead.
const _ISP26_TUMUT3_STATION = "Tumut 3"

# Inventory station names whose Storage properties row is spelled differently.
const _ISP26_PHES_PROPERTY_STATIONS =
    Dict("Borumba Pumped Hydro" => "Borumba", _ISP26_TUMUT3_STATION => "Lower Tumut")

# Map 2026 pumped-hydro names to the 2024 `PARAMETERS_BY_PUMPED_STORAGE` keys that carry the ESS `type`.
#! format: off
const _ISP26_PHES_2024_TYPE_KEYS = Dict(
    "Snowy 2.0"             => "Snowy 2.0",
    "Lower Tumut"           => "Tumut 3",
    "Wivenhoe"              => "Wivenhoe",
    "Shoalhaven"            => "Shoalhaven",
    "Kidston"               => "Kidston ",
    "Borumba"               => "Borumba",
    "BOTN - Cethana - 20h"  => "Cethana",
)
#! format: on

# Static aggregate ESS rows use the Step Change first-modelled-year baseline;
# schedules carry scenario/FY values.
const ISP26_ESS_STATIC_BASELINE_SCENARIO = 2

# NOTE: Core Storage Capacity books these exact named assets in a different
# depth from their IASR duration class. Keep the generic duration taxonomy
# unchanged; this map is only for named Core residual accounting.
#! format: off
const _ISP26_CORE_ACCOUNTING_DEPTH_BY_ASSET = Dict(
    "Phoenix Pumped Hydro Project"   => :deep,
    "Liddell BESS"                    => :medium,
    "Eraring Big Battery 2"            => :shallow,
    "Stanwell BESS"                    => :shallow,
    "Summerfield BESS 1"               => :shallow,
    "Summerfield BESS 2"               => :shallow,
    "Baranduda BESS"                   => :shallow,
    "Kiamal BESS"                      => :shallow,
    "Mortlake Energy Hub BESS"         => :shallow,
    "Noblevale BESS"                   => :shallow,
    "Punchs Creek Solar Farm BESS"     => :medium,
)
#! format: on

# NOTE: Core first counts Waratah Super Battery in FY2027-28, although the IASR commissions
# it on 2025-01-01; FY2026-27 Core SNW shallow storage equals the other named batteries.
const _ISP26_CORE_ACCOUNTING_FIRST_FY_BY_ASSET = Dict("WTAHB1" => "2027-28")

const _ISP26_UTILITY_STORAGE_CATEGORIES = (
    shallow = "Shallow utility-scale storage",
    medium = "Medium utility-scale storage",
    deep = "Deep utility-scale storage",
)

# NOTE: ISP 2026 sources disagree on Kidston storage energy:
# Maximum capacity = 1,800 MWh, Storage properties = 6 h × 250 MW,
# while Core ODP accounts the NQ medium Kidston scheme as 2,000 MWh.
# Use 2,000 MWh for Core residual accounting.
const _ISP26_CORE_SCHEME_ENERGY_OVERRIDES_MWH = Dict("Kidston" => 2000.0)

# NOTE: ISP 2026 IASR lists 3,000 MWh on each 285 MW Wivenhoe unit,
# which would sum to 6,000 MWh. The 2026 Storage properties sheet
# defines Wivenhoe as a 570 MW, 10 h scheme, and Core ODP accounts
# 5,700 MWh in the SQ medium bucket. Preserve the 2026 unit rows but
# use the Core-aligned 10 h duration: 285 MW × 10 h = 2,850 MWh/unit.
const _ISP26_CORE_SHARED_SCHEME_DURATION_OVERRIDES_HOURS = Dict("Wivenhoe" => 10.0)

function _isp2026_storage_header_label(value)
    return replace(_isp2026_header_text(value), r"(?:[0-9¹²³⁴⁵]+)$" => "")
end

function _read_isp2026_storage_table(
    inputs_workbook::ISP2026InputsWorkbook,
    spec::XlsxSourceSpec;
    header_labels,
    units = nothing,
    header_rows::Integer = 1,
)
    cells = read_xlsx_cells(inputs_workbook, spec)
    size(cells, 2) == length(spec.columns) || throw(
        ArgumentError(
            "Source $(spec.id) returned $(size(cells, 2)) columns; expected $(length(spec.columns)).",
        ),
    )
    size(cells, 1) > header_rows || throw(
        ArgumentError(
            "Source $(spec.id) has no data rows after $(header_rows) header row(s).",
        ),
    )

    for column in axes(cells, 2)
        observed = _isp2026_storage_header_label(cells[1, column])
        expected = _isp2026_storage_header_label(header_labels[column])
        observed == expected || throw(
            ArgumentError(
                "Source $(spec.id) has an unexpected header in column $(column): " *
                "expected `$(header_labels[column])`, observed `$(cells[1, column])`.",
            ),
        )
    end
    if units !== nothing
        for column in axes(cells, 2)
            observed = lowercase(_isp2026_header_text(cells[2, column]))
            expected = lowercase(string(units[column]))
            observed == expected || throw(
                ArgumentError(
                    "Source $(spec.id) has an unexpected unit in column $(column): " *
                    "expected `$(units[column])`, observed `$(cells[2, column])`.",
                ),
            )
        end
    end

    return _isp2026_table_data_rows(cells, spec, header_rows)
end

"""Read `Storage properties!B4:J13`, including its header and units rows."""
function read_isp2026_battery_storage_properties(inputs_workbook::ISP2026InputsWorkbook)
    return _read_isp2026_storage_table(
        inputs_workbook,
        source_spec(:battery_storage_properties, 2026);
        header_labels = [
            "Technology",
            "Maximum power",
            "Energy capacity",
            "Charge efficiency",
            "Discharge efficiency",
            "Allowable max state of charge",
            "Allowable min state of charge",
            "Round trip efficiency",
            "Annual degradation",
        ],
        units = ["", "MW", "Hours", "%", "%", "%", "%", "%", "%"],
        header_rows = 2,
    )
end

"""Read `Storage properties!B23:E30` for existing, committed, and anticipated pumped hydro."""
function read_isp2026_existing_pumped_hydro_storage_properties(
    inputs_workbook::ISP2026InputsWorkbook,
)
    return _read_isp2026_storage_table(
        inputs_workbook,
        source_spec(:existing_pumped_hydro_storage_properties, 2026);
        header_labels = [
            "Power Station",
            "Installed capacity (MW)",
            "Storage capacity (hours)",
            "Pumping efficiency (%)",
        ],
    )
end

"""Read `Storage properties!G23:J27` for new-entrant pumped hydro."""
function read_isp2026_new_entrant_pumped_hydro_storage_properties(
    inputs_workbook::ISP2026InputsWorkbook,
)
    return _read_isp2026_storage_table(
        inputs_workbook,
        source_spec(:new_entrant_pumped_hydro_storage_properties, 2026);
        header_labels = [
            "Power Station / Technology",
            "Installed capacity (MW)",
            "Storage capacity (hours)",
            "Pumping efficiency (%)",
        ],
    )
end

function _isp2026_ess_reliability_values(
    reliability,
    source_family,
    join_key,
    technology,
    convention,
)
    defaults = (fullout = convention.fullout, mttrfull_hours = convention.mttrfull_hours)
    reliability === nothing && return defaults
    existing =
        source_family === :existing_pumped_hydro_storage_properties &&
        technology == "Pumped Hydro"
    key =
        if source_family === :battery_storage_properties &&
           startswith(join_key, "Battery storage (")
            join_key
        elseif existing
            "Hydro"
        elseif source_family === :new_entrant_pumped_hydro_storage_properties &&
               technology == "Pumped Hydro"
            get(_ISP26_ESS_NEW_RELIABILITY_KEYS, join_key, join_key)
        else
            # The reliability source has no generic compressed-air/VPP row.
            return defaults
        end
    table = existing ? reliability.outage_rates : reliability.new_entrants
    source =
        existing ? :isp2026_generator_reliability_outage_rates :
        :isp2026_generator_reliability_new_entrants
    fuel_column = _isp_column(table, ("Fuel type",), source; required = true)
    key_rows = findall(value -> _isp2026_header_text(value) == key, table[!, fuel_column])
    if !existing
        length(key_rows) == 1 || throw(
            ArgumentError(
                "Source $(source) has $(length(key_rows)) reliability rows for `$(key)`; " *
                "ESS matching requires exactly one source row.",
            ),
        )
    end
    property_column =
        existing ? _isp_column(table, ("Property",), source; required = true) : nothing
    year_column =
        existing ? _isp_column(table, ("2025-26",), source; required = true) : nothing
    fullout, mttrfull_hours =
        map(("Full outage (% of time)", "Full outage MTTR (hrs)")) do field
            matches =
                existing ?
                filter(
                    row -> _isp2026_header_text(table[row, property_column]) == field,
                    key_rows,
                ) : key_rows
            if existing
                length(matches) == 1 || throw(
                    ArgumentError(
                        "Source $(source) has $(length(matches)) `$(field)` rows for fuel type `$(key)`; " *
                        "ESS matching requires exactly one source row.",
                    ),
                )
            end
            row = only(matches)
            value_column =
                existing ? year_column :
                _isp_column(table, (field,), source; required = true)
            _isp2026_storage_number(
                table[row, value_column],
                field,
                hasproperty(table, :source_row) ? table[row, :source_row] : row,
            )
        end
    return (; fullout, mttrfull_hours)
end

function _isp2026_storage_required_text(value, field, source_row)
    text = ismissing(value) ? "" : strip(string(value))
    isempty(text) && throw(
        ArgumentError("Missing 2026 ISP storage $(field) at source row $(source_row)."),
    )
    return text
end

_isp2026_storage_number(value, field, source_row; allow_missing = false) = _finite_value(
    value,
    "2026 ISP storage $(field) at source row $(source_row)";
    allow_missing,
)

function _isp2026_storage_fraction(value, field, source_row; allow_missing = false)
    number = _isp2026_storage_number(value, field, source_row; allow_missing)
    ismissing(number) && return missing
    0.0 <= number <= 100.0 || throw(
        ArgumentError(
            "2026 ISP storage $(field) percentage must be between 0 and 100 at source row $(source_row).",
        ),
    )
    return number / 100.0
end

function _isp2026_ess_evidence_dataframe()
    return DataFrame(
        output_order = Int[],
        source_family = Symbol[],
        source_row = Int[],
        # `join_key` is the raw source-cell text this row is looked up by within
        # its own source family: a battery technology-class label (shared by
        # every station of that class) or a named PHES station. It has no
        # relationship to a physical unit's own identity — that comes from the
        # inventory's IASR ID, resolved later in `normalize_isp2026_storage_rows`.
        join_key = String[],
        technology = String[],
        power_mw = Float64[],
        duration_hours = Union{Missing,Float64}[],
        energy_mwh = Union{Missing,Float64}[],
        charge_efficiency = Float64[],
        discharge_efficiency = Float64[],
        maximum_state_of_charge = Union{Missing,Float64}[],
        minimum_state_of_charge = Union{Missing,Float64}[],
        round_trip_efficiency = Union{Missing,Float64}[],
        annual_degradation = Union{Missing,Float64}[],
        fullout = Float64[],
        mttrfull_hours = Float64[],
    )
end

"""Normalize the three storage-property sections into ESS source evidence.

Percent fields become fractions and MW × hours becomes MWh. Lower Tumut uses the documented 2024 energy fallback when its 2026 duration is blank.
"""
function normalize_isp2026_ess_sources(
    battery::DataFrame,
    pumped_hydro_existing::DataFrame,
    pumped_hydro_new::DataFrame;
    reliability = nothing,
)::DataFrame
    evidence = _isp2026_ess_evidence_dataframe()
    convention = _ESS_REDUCED_STORAGE_CONVENTION

    for (source_family, table, name_column) in (
        (:battery_storage_properties, battery, Symbol("Technology")),
        (
            :existing_pumped_hydro_storage_properties,
            pumped_hydro_existing,
            Symbol("Power Station"),
        ),
        (
            :new_entrant_pumped_hydro_storage_properties,
            pumped_hydro_new,
            Symbol("Power Station / Technology"),
        ),
    )
        is_battery = source_family === :battery_storage_properties
        power_column = is_battery ? "Maximum power (MW)" : "Installed capacity (MW)"
        duration_column =
            is_battery ? "Energy capacity (hours)" : "Storage capacity (hours)"
        for row in eachrow(table)
            source_row = Int(row.source_row)
            join_key = _isp2026_storage_required_text(
                row[name_column],
                is_battery ? "technology" : "power station",
                source_row,
            )
            power = _isp2026_storage_number(
                row[power_column],
                is_battery ? "maximum power" : "installed capacity",
                source_row,
            )
            duration = _isp2026_storage_number(
                row[duration_column],
                "duration",
                source_row;
                allow_missing = true,
            )
            if !is_battery && join_key == "Lower Tumut" && ismissing(duration)
                duration = _ISP26_LOWER_TUMUT_2024_EMAX_MWH / power
            end
            technology = is_battery ? join_key : "Pumped Hydro"
            reliability_values = _isp2026_ess_reliability_values(
                reliability,
                source_family,
                join_key,
                technology,
                convention,
            )
            if is_battery
                charge, discharge, max_soc, min_soc, round_trip, degradation = map((
                    ("Charge efficiency (%)", "charge efficiency", false),
                    ("Discharge efficiency (%)", "discharge efficiency", false),
                    ("Allowable max state of charge (%)", "maximum state of charge", false),
                    ("Allowable min state of charge (%)", "minimum state of charge", false),
                    ("Round trip efficiency (%)", "round-trip efficiency", false),
                    ("Annual degradation (%)", "annual degradation", true),
                )) do (column, label, allow_missing)
                    _isp2026_storage_fraction(
                        row[Symbol(column)],
                        label,
                        source_row;
                        allow_missing,
                    )
                end
            else
                # NOTE: the workbook publishes one pumping efficiency per pumped-hydro asset.
                # As in 2024 ISP (`PARAMETERS_BY_PUMPED_STORAGE`), it is read as round-trip and split evenly
                # into charge and discharge.
                # NOTE: The 2026 ISP PLEXOS models disagree for the schemes they model as
                # `Battery` objects. Borumba (`QEJP - Borumba`) and Phoenix use 75% charge and
                # 99% discharge efficiency, a 74.25% round trip against the workbook's 76%;
                # new-entrant Cethana (`BOTN - Cethana - 20h`) uses 79% and 99%, 78.21% against
                # 80%. ParseISP keeps the workbook round trip. The schemes PLEXOS models as
                # `Generator` objects use a `Pump Efficiency` equal to the workbook value.
                # Listed on the docs page `2026 ISP: Known issues in AEMO inputs`.
                charge =
                    discharge = _storage_symmetric_leg_efficiency(
                        _isp2026_storage_fraction(
                            row[Symbol("Pumping efficiency (%)")],
                            "pumping efficiency",
                            source_row,
                        ),
                    )
                max_soc = min_soc = round_trip = degradation = missing
            end
            push!(
                evidence,
                (
                    output_order = 0,
                    source_family,
                    source_row,
                    join_key,
                    technology,
                    power_mw = power,
                    duration_hours = duration,
                    energy_mwh = ismissing(duration) ? missing : power * duration,
                    charge_efficiency = charge,
                    discharge_efficiency = discharge,
                    maximum_state_of_charge = max_soc,
                    minimum_state_of_charge = min_soc,
                    round_trip_efficiency = round_trip,
                    annual_degradation = degradation,
                    fullout = reliability_values.fullout,
                    mttrfull_hours = reliability_values.mttrfull_hours,
                ),
            )
        end
    end

    _isp2026_stabilize_output_order!(evidence, [:join_key, :source_family, :source_row])
    seen = Dict{String,Int}()
    for row in eachrow(evidence)
        haskey(seen, row.join_key) && throw(
            ArgumentError(
                "Duplicate 2026 ISP storage identity `$(row.join_key)` at source rows " *
                "$(seen[row.join_key]) and $(row.source_row).",
            ),
        )
        seen[row.join_key] = row.source_row
        ismissing(row.duration_hours) && throw(
            ArgumentError(
                "Missing storage duration for 2026 ISP storage asset `$(row.join_key)` " *
                "at source row $(row.source_row).",
            ),
        )
    end
    return evidence
end

"""Return invariant storage properties for `VPP (aggregated ESS) - <label>`."""
function _isp2026_vpp_ess_properties(
    battery::DataFrame,
    label::AbstractString;
    evidence = normalize_isp2026_ess_sources(battery, DataFrame(), DataFrame()),
)
    join_key = "VPP (aggregated ESS) - $(label)"
    matches = evidence[
        (evidence.source_family .== :battery_storage_properties) .& (String.(
            evidence.join_key,
        ) .== join_key),
        :,
    ]
    nrow(matches) == 1 || throw(
        ArgumentError(
            "2026 ISP Storage properties has $(nrow(matches)) row(s) for `$(join_key)`; " *
            "expected exactly one.",
        ),
    )
    return only(eachrow(matches))
end

"""Select one named storage-outlook category's rows from an already
`CDP4 (ODP)`-selected table, failing closed if the category is absent."""
function _isp2026_storage_outlook_category(
    table::DataFrame,
    column_candidates,
    category::AbstractString,
    source_label::Symbol,
)::DataFrame
    column = _isp_column(table, column_candidates, source_label; required = true)
    selected = table[String.(table[!, column]) .== category, :]
    isempty(selected) &&
        throw(ArgumentError("2026 ISP $(source_label) has no `$(category)` rows."))
    return selected
end

"""Return one `(subregion) => value` dict from a storage-outlook table for a
single named financial-year column, failing closed on a missing or duplicate
subregion value."""
function _isp2026_outlook_baseline_by_subregion(
    table::DataFrame,
    financial_year::AbstractString,
)::Dict{String,Float64}
    fy_column = Symbol(financial_year)
    hasproperty(table, fy_column) ||
        throw(ArgumentError("2026 ISP storage outlook has no `$(financial_year)` column."))
    result = Dict{String,Float64}()
    for row in eachrow(table)
        subregion = String(row.Subregion)
        haskey(result, subregion) && throw(
            ArgumentError(
                "2026 ISP storage outlook has duplicate `$(subregion)` rows for `$(financial_year)`.",
            ),
        )
        value = row[fy_column]
        value === missing && throw(
            ArgumentError(
                "2026 ISP storage outlook is missing `$(financial_year)` for subregion `$(subregion)`.",
            ),
        )
        result[subregion] = Float64(value)
    end
    return result
end

function _isp2026_coordinated_cer_baseline(baseline_capacity, baseline_energy)
    capacity = _isp2026_storage_outlook_category(
        baseline_capacity,
        ("storage category",),
        "Coordinated CER storage",
        :core_storage_capacity_outlook,
    )
    energy = _isp2026_storage_outlook_category(
        baseline_energy,
        ("Technology",),
        "Coordinated CER storage",
        :core_storage_energy_outlook,
    )
    baseline_fy = first(_ISP26_FY_2026_2050)
    power_by_subregion = _isp2026_outlook_baseline_by_subregion(capacity, baseline_fy)
    energy_by_subregion = Dict(
        subregion => value * 1000.0 for (subregion, value) in
        _isp2026_outlook_baseline_by_subregion(energy, baseline_fy)
    )
    return power_by_subregion, energy_by_subregion
end

function _isp2026_build_vpp_ess_rows(
    prefix::AbstractString,
    properties,
    power_by_subregion::AbstractDict{String,Float64},
    energy_by_subregion::AbstractDict{String,Float64},
    bus_rows::DataFrame,
    bus_ids::AbstractDict{<:AbstractString,<:Integer};
    max_soc::Real = 1.0,
)::DataFrame
    rows = NamedTuple[]
    for bus in eachrow(sort(bus_rows, :output_order))
        subregion = String(bus.name)
        for (label, dict) in
            (("capacity", power_by_subregion), ("energy", energy_by_subregion))
            haskey(dict, subregion) || throw(
                ArgumentError(
                    "2026 ISP $(prefix) has no $(label) value for subregion `$(subregion)`.",
                ),
            )
        end
        asset_key = "$(prefix)_$(subregion)"
        push!(
            rows,
            merge(
                (output_order = length(rows) + 1,),
                _storage_ess_row_fields(
                    asset_key,
                    properties,
                    power_by_subregion[subregion],
                    power_by_subregion[subregion],
                    energy_by_subregion[subregion] * max_soc,
                    bus,
                    bus_ids[subregion];
                    tech = "BESS",
                    type = "SHALLOW",
                    class = _ESS_CLASS_CONVENTIONS.vpp,
                    investment = false,
                ),
            ),
        )
    end
    return DataFrame(rows)
end

"""Build one aggregate `VPP_CER_<subregion>` identity, not separate battery/V2G rows: `active=true`, `investment=false`, `n=1`.
Static capability uses the shared Step Change baseline; scenario/FY trajectories use `ESS_pmax_sched`, `ESS_lmax_sched` and `ESS_emax_sched`.
Emit no `ESS_n_sched`: this is a capability trajectory, not a counted fleet.
Unsupported generic-BESS metadata `emax_nom`, `emax_derating_ann` and `emax_derating_const` remains `missing`."""
function build_isp2026_coordinated_cer_ess_rows(
    battery::DataFrame,
    baseline_capacity::DataFrame,
    baseline_energy::DataFrame,
    bus_rows::DataFrame,
    bus_ids::AbstractDict{<:AbstractString,<:Integer};
    properties = _isp2026_vpp_ess_properties(battery, "Coordinated CER"),
)::DataFrame
    power_by_subregion, energy_by_subregion =
        _isp2026_coordinated_cer_baseline(baseline_capacity, baseline_energy)
    return _isp2026_build_vpp_ess_rows(
        "VPP_CER",
        properties,
        power_by_subregion,
        energy_by_subregion,
        bus_rows,
        bus_ids;
        max_soc = Float64(properties.maximum_state_of_charge),
    )
end

"""Build coordinated-CER ESS capacity/energy trajectories for each requested scenario and
modelled financial year. `emax` is the outlook energy limited to `max_soc`."""
function build_isp2026_coordinated_cer_trajectories(
    core_storage_capacity::AbstractDict{<:Integer,DataFrame},
    core_storage_energy::AbstractDict{<:Integer,DataFrame},
    bus_rows::DataFrame,
    max_soc::Real,
)::DataFrame
    subregions = String.(bus_rows.name)
    rows = NamedTuple[]
    output_order = 0
    for (scenario_id, capacity_table) in core_storage_capacity
        haskey(core_storage_energy, scenario_id) || throw(
            ArgumentError(
                "2026 ISP Coordinated CER storage energy outlook is missing scenario " *
                "$(scenario_id).",
            ),
        )
        capacity = _isp2026_storage_outlook_category(
            select_isp2026_odp(capacity_table),
            ("storage category",),
            "Coordinated CER storage",
            :core_storage_capacity_outlook,
        )
        energy = _isp2026_storage_outlook_category(
            select_isp2026_odp(core_storage_energy[scenario_id]),
            ("Technology",),
            "Coordinated CER storage",
            :core_storage_energy_outlook,
        )
        capacity_by_subregion =
            Dict(String(row.Subregion) => row for row in eachrow(capacity))
        energy_by_subregion = Dict(String(row.Subregion) => row for row in eachrow(energy))
        for subregion in subregions
            haskey(capacity_by_subregion, subregion) || throw(
                ArgumentError(
                    "2026 ISP Coordinated CER storage capacity outlook has no row for " *
                    "subregion `$(subregion)`.",
                ),
            )
            haskey(energy_by_subregion, subregion) || throw(
                ArgumentError(
                    "2026 ISP Coordinated CER storage energy outlook has no row for " *
                    "subregion `$(subregion)`.",
                ),
            )
            capacity_row = capacity_by_subregion[subregion]
            energy_row = energy_by_subregion[subregion]
            asset_key = "VPP_CER_$(subregion)"
            for financial_year in _ISP26_FY_2026_2050
                fy_column = Symbol(financial_year)
                (
                    hasproperty(capacity_row, fy_column) &&
                    hasproperty(energy_row, fy_column)
                ) || continue
                power = capacity_row[fy_column]
                (power === missing) && continue
                energy_value = energy_row[fy_column]
                (energy_value === missing) && continue
                output_order += 1
                push!(
                    rows,
                    (
                        output_order = output_order,
                        asset_key = asset_key,
                        scenario = Int(scenario_id),
                        date = financial_year_bounds(financial_year).start,
                        pmax = Float64(power),
                        lmax = Float64(power),
                        emax = Float64(energy_value) * 1000.0 * max_soc,
                    ),
                )
            end
        end
    end
    return DataFrame(rows)
end

"""Return one `(subregion) => value` dict from a long-format normalized V2G
table for a single named scenario label and financial year, failing closed
on a missing or duplicate subregion value."""
function _isp2026_v2g_value_by_subregion(
    table::DataFrame,
    scenario_label::AbstractString,
    financial_year::AbstractString,
)::Dict{String,Float64}
    selected = table[
        (String.(table.scenario) .== scenario_label) .& (String.(
            table.financial_year,
        ) .== financial_year),
        :,
    ]
    result = Dict{String,Float64}()
    for row in eachrow(selected)
        subregion = String(row.subregion)
        haskey(result, subregion) && throw(
            ArgumentError(
                "2026 ISP V2G source has duplicate ($(scenario_label), $(financial_year), " *
                "$(subregion)) rows.",
            ),
        )
        value = row.value
        value === missing && throw(
            ArgumentError(
                "2026 ISP V2G source is missing a value for ($(scenario_label), " *
                "$(financial_year), $(subregion)).",
            ),
        )
        result[subregion] = Float64(value)
    end
    return result
end

"""Coordinated CER storage total minus V2G, per subregion. Fails closed on a
missing subregion or a negative residual. Feeds `VPP_BATTERY_<subregion>`
(`build_isp2026_vpp_battery_ess_rows`/`_trajectories`)."""
function _isp2026_coordinated_cer_residual_by_subregion(
    total_by_subregion::AbstractDict{String,Float64},
    v2g_by_subregion::AbstractDict{String,Float64},
    label::AbstractString,
)::Dict{String,Float64}
    result = Dict{String,Float64}()
    for (subregion, total) in total_by_subregion
        haskey(v2g_by_subregion, subregion) || throw(
            ArgumentError(
                "2026 ISP V2G $(label) has no value for subregion `$(subregion)`, needed to " *
                "remove V2G from the Coordinated CER storage total.",
            ),
        )
        v2g_value = v2g_by_subregion[subregion]
        residual = total - v2g_value
        residual >= 0.0 || throw(
            ArgumentError(
                "2026 ISP Coordinated CER storage $(label) for subregion `$(subregion)` " *
                "($(total)) is smaller than its V2G component ($(v2g_value)).",
            ),
        )
        result[subregion] = residual
    end
    return result
end

function _isp2026_v2g_lookup(table::DataFrame, subregions)
    return Dict(
        (String(row.scenario), String(row.subregion), String(row.financial_year)) =>
            row.value for row in eachrow(table) if String(row.subregion) in subregions
    )
end

# AEMO Appendix A9 defines coordinated CER storage as VPP plus V2G capacity.

"""Build static ESS rows for `VPP_V2G_<subregion>` from V2G capacity and depth.

The rows use Step Change in V2G's first financial year, 2025-26.
`pmax` and `lmax` use the supplied capacity in MW; `emax` uses the supplied depth in MWh.
"""
function build_isp2026_v2g_ess_rows(
    battery::DataFrame,
    v2g_capacity::DataFrame,
    v2g_depth::DataFrame,
    bus_rows::DataFrame,
    bus_ids::AbstractDict{<:AbstractString,<:Integer},
)::DataFrame
    properties = _isp2026_vpp_ess_properties(battery, "V2G")
    baseline_scenario_label = isp2026_scenario_label(ISP26_ESS_STATIC_BASELINE_SCENARIO)
    baseline_fy = _ISP26_EV_SUBREGIONAL_FINANCIAL_YEARS[1]
    power_by_subregion =
        _isp2026_v2g_value_by_subregion(v2g_capacity, baseline_scenario_label, baseline_fy)
    energy_by_subregion =
        _isp2026_v2g_value_by_subregion(v2g_depth, baseline_scenario_label, baseline_fy)
    return _isp2026_build_vpp_ess_rows(
        "VPP_V2G",
        properties,
        power_by_subregion,
        energy_by_subregion,
        bus_rows,
        bus_ids,
    )
end

"""Build V2G trajectories for the requested scenario IDs and available financial years.

Each row uses `VPP_V2G_<subregion>` as its `asset_key`.
Dates are financial-year starts.
`pmax` and `lmax` are capacity in MW and `emax` is depth in MWh.
A requested scenario must have capacity and depth source rows.
"""
function build_isp2026_v2g_trajectories(
    v2g_capacity::DataFrame,
    v2g_depth::DataFrame,
    bus_rows::DataFrame,
    scenarios::AbstractVector{<:Integer},
)::DataFrame
    subregions = Set(String.(bus_rows.name))
    capacity_lookup = _isp2026_v2g_lookup(v2g_capacity, subregions)
    depth_lookup = _isp2026_v2g_lookup(v2g_depth, subregions)
    capacity_scenarios = Set(String.(v2g_capacity.scenario))
    depth_scenarios = Set(String.(v2g_depth.scenario))
    rows = NamedTuple[]
    output_order = 0
    requested = Set(Int.(scenarios))
    for scenario in ISP26_SCENARIOS
        scenario.id in requested || continue
        (scenario.label in capacity_scenarios && scenario.label in depth_scenarios) ||
            throw(
                ArgumentError(
                    "2026 ISP V2G source has no rows at all for requested scenario " *
                    "`$(scenario.label)`.",
                ),
            )
        for subregion in sort(collect(subregions))
            asset_key = "VPP_V2G_$(subregion)"
            for financial_year in _ISP26_EV_SUBREGIONAL_FINANCIAL_YEARS
                key = (scenario.label, subregion, financial_year)
                haskey(capacity_lookup, key) || continue
                haskey(depth_lookup, key) || continue
                power = capacity_lookup[key]
                (power === missing) && continue
                depth = depth_lookup[key]
                (depth === missing) && continue
                output_order += 1
                push!(
                    rows,
                    (
                        output_order = output_order,
                        asset_key = asset_key,
                        scenario = scenario.id,
                        date = financial_year_bounds(financial_year).start,
                        pmax = Float64(power),
                        lmax = Float64(power),
                        emax = Float64(depth),
                    ),
                )
            end
        end
    end
    return DataFrame(rows)
end

"""Build static ESS rows for `VPP_BATTERY_<subregion>` as coordinated-CER storage less V2G.

The rows use Step Change in 2026-27 for Core capacity, Core energy, and the matching V2G capacity and depth.
`pmax` and `lmax` are in MW; `emax` is in MWh.
Core energy is converted from GWh to MWh before V2G depth is subtracted.
This static calculation does not apply the maximum-state-of-charge factor to the Core energy total.
"""
function build_isp2026_vpp_battery_ess_rows(
    battery::DataFrame,
    baseline_capacity::DataFrame,
    baseline_energy::DataFrame,
    v2g_capacity::DataFrame,
    v2g_depth::DataFrame,
    bus_rows::DataFrame,
    bus_ids::AbstractDict{<:AbstractString,<:Integer},
)::DataFrame
    properties = _isp2026_vpp_ess_properties(battery, "Coordinated CER")
    baseline_fy = first(_ISP26_FY_2026_2050)
    baseline_scenario_label = isp2026_scenario_label(ISP26_ESS_STATIC_BASELINE_SCENARIO)
    total_power_by_subregion, total_energy_by_subregion =
        _isp2026_coordinated_cer_baseline(baseline_capacity, baseline_energy)
    v2g_power_by_subregion =
        _isp2026_v2g_value_by_subregion(v2g_capacity, baseline_scenario_label, baseline_fy)
    v2g_energy_by_subregion =
        _isp2026_v2g_value_by_subregion(v2g_depth, baseline_scenario_label, baseline_fy)
    power_by_subregion = _isp2026_coordinated_cer_residual_by_subregion(
        total_power_by_subregion,
        v2g_power_by_subregion,
        "capacity",
    )
    energy_by_subregion = _isp2026_coordinated_cer_residual_by_subregion(
        total_energy_by_subregion,
        v2g_energy_by_subregion,
        "energy",
    )
    return _isp2026_build_vpp_ess_rows(
        "VPP_BATTERY",
        properties,
        power_by_subregion,
        energy_by_subregion,
        bus_rows,
        bus_ids,
    )
end

"""Build scenario and financial-year trajectories for `VPP_BATTERY_<subregion>`.

Each row is coordinated-CER storage less its matching V2G capacity and depth.
Dates are financial-year starts.
Core energy is converted from GWh to MWh and multiplied by `max_soc` before V2G depth is subtracted.
`pmax` and `lmax` are in MW; `emax` is in MWh.
"""
function build_isp2026_vpp_battery_trajectories(
    core_storage_capacity::AbstractDict{<:Integer,DataFrame},
    core_storage_energy::AbstractDict{<:Integer,DataFrame},
    v2g_capacity::DataFrame,
    v2g_depth::DataFrame,
    bus_rows::DataFrame,
    max_soc::Real,
)::DataFrame
    subregions = Set(String.(bus_rows.name))
    v2g_power_lookup = _isp2026_v2g_lookup(v2g_capacity, subregions)
    v2g_energy_lookup = _isp2026_v2g_lookup(v2g_depth, subregions)
    scenario_labels =
        Dict(id => isp2026_scenario_label(Int(id)) for id in keys(core_storage_capacity))
    financial_years =
        Dict(financial_year_bounds(fy).start => fy for fy in _ISP26_FY_2026_2050)
    # Start from the same totals and coverage checks as combined CER storage.
    # Only the battery projection subtracts V2G and rejects negative residuals.
    result = build_isp2026_coordinated_cer_trajectories(
        core_storage_capacity,
        core_storage_energy,
        bus_rows,
        max_soc,
    )
    for row in eachrow(result)
        scenario_label = scenario_labels[row.scenario]
        subregion = chopprefix(row.asset_key, "VPP_CER_")
        financial_year = financial_years[row.date]
        v2g_key = (scenario_label, subregion, financial_year)
        for (label, lookup) in
            (("capacity", v2g_power_lookup), ("depth", v2g_energy_lookup))
            haskey(lookup, v2g_key) || throw(
                ArgumentError(
                    "2026 ISP V2G $(label) has no value for ($(scenario_label), " *
                    "$(subregion), $(financial_year)), needed to remove V2G from the " *
                    "Coordinated CER storage total.",
                ),
            )
        end
        v2g_power = v2g_power_lookup[v2g_key]
        v2g_energy = v2g_energy_lookup[v2g_key]
        (v2g_power === missing || v2g_energy === missing) && throw(
            ArgumentError(
                "2026 ISP V2G capacity/depth is missing a value for " *
                "($(scenario_label), $(subregion), $(financial_year)).",
            ),
        )
        residual_power = row.pmax - Float64(v2g_power)
        residual_energy = row.emax - Float64(v2g_energy)
        (residual_power >= 0.0 && residual_energy >= 0.0) || throw(
            ArgumentError(
                "2026 ISP Coordinated CER storage total for ($(scenario_label), " *
                "$(subregion), $(financial_year)) is smaller than its V2G component.",
            ),
        )
        row.asset_key = "VPP_BATTERY_$(subregion)"
        row.pmax = row.lmax = residual_power
        row.emax = residual_energy
    end
    return result
end

"""Build commissioning events for future battery and pumped-hydro 2026 ISP ESS assets."""
function build_isp2026_ess_commissioning_events(
    inventory::DataFrame,
    capacity::DataFrame,
    scenarios::AbstractVector{<:Integer},
)::DataFrame
    return _isp2026_commissioning_events(
        inventory,
        capacity,
        scenarios,
        "ESS",
        technology ->
            startswith(technology, "Battery storage") ||
            occursin("Pumped Hydro", technology),
    )
end

function _isp2026_validate_ess_units(records, asset_key, scenario)
    states = Dict{Union{Nothing,Date},Float64}()
    positive_seen = false
    retired = false
    for record in records
        context = "2026 ISP ESS `$(asset_key)` in scenario $(scenario)"
        record.value in (0.0, 1.0) && record.date_to === nothing || throw(
            ArgumentError("$(context) has unsupported PLEXOS Units records: $(records)."),
        )
        previous = get!(states, record.date_from, record.value)
        previous == record.value ||
            throw(ArgumentError("$(context) has conflicting Units at $(record.date_from)."))
        if isone(record.value)
            retired && throw(ArgumentError("$(context) reactivates after retirement."))
            positive_seen = true
        else
            positive_seen && record.date_from !== nothing || throw(
                ArgumentError(
                    "$(context) has no positive Units state before dated retirement.",
                ),
            )
            retired = true
        end
    end
    return nothing
end

function _isp2026_ess_owner_members(owner, capacity::DataFrame)
    id_column = _isp_column(
        capacity,
        ("IASR ID",),
        :isp2026_generator_maximum_capacity;
        required = true,
    )
    power_column = _isp_column(
        capacity,
        ("Installed capacity (MW)",),
        :isp2026_generator_maximum_capacity;
        required = true,
    )
    owner_key = String(owner.alias)
    direct = findall(String.(capacity[!, id_column]) .== owner_key)
    if !isempty(direct)
        return [
            (asset_key = owner_key, power_mw = Float64(capacity[row, power_column])) for
            row in direct
        ]
    end
    station = String(owner.name)
    technology_column = _isp_column(
        capacity,
        ("Technology", "Technology Type"),
        :isp2026_generator_maximum_capacity;
        required = true,
    )
    matches = findall(
        (String.(capacity[!, Symbol("Power Station")]) .== station) .&
        occursin.("pumped hydro", lowercase.(String.(capacity[!, technology_column]))),
    )
    return [
        (
            asset_key = String(capacity[row, id_column]),
            power_mw = Float64(capacity[row, power_column]),
        ) for row in matches
    ]
end

function _isp2026_active_ess_member_keys(
    member_asset_keys,
    retirement_by_member::AbstractDict{String,DateTime},
    date::DateTime,
)
    return [
        String(member_asset_key) for member_asset_key in member_asset_keys if
        !haskey(retirement_by_member, String(member_asset_key)) ||
            retirement_by_member[String(member_asset_key)] > date
    ]
end

function _isp2026_ess_retirement_records(
    root::AbstractString,
    ess::DataFrame,
    capacity::DataFrame,
    scenarios::AbstractVector{<:Integer},
)::DataFrame
    member_owner = Dict{String,String}()
    member_power = Dict{String,Float64}()
    for owner in eachrow(ess)
        for member in _isp2026_ess_owner_members(owner, capacity)
            member_owner[member.asset_key] = String(owner.alias)
            member_power[member.asset_key] = member.power_mw
        end
    end
    isempty(member_owner) && return DataFrame(
        owner_asset_key = String[],
        member_asset_key = String[],
        scenario = Int[],
        date = DateTime[],
        power_mw = Float64[],
    )
    commissioning_dates =
        Dict(String(row."IASR ID") => row."Commissioning date" for row in eachrow(capacity))
    rows = NamedTuple[]
    for scenario in scenarios
        retirements = _isp_read_model_retirement_dates(
            _isp_model_path(root, 2026, scenario),
            Set(keys(member_owner)),
            scenario;
            class_ids = ("2", "7"),
            validate_units = _isp2026_validate_ess_units,
        )
        for retirement in eachrow(retirements)
            member_key = String(retirement."IASR ID")
            commissioning = commissioning_dates[member_key]
            ismissing(commissioning) ||
                DateTime(retirement.date) > DateTime(commissioning) ||
                throw(
                    ArgumentError(
                        "2026 ISP ESS `$(member_key)` retires at $(retirement.date), " *
                        "which does not follow commissioning at $(commissioning).",
                    ),
                )
            push!(
                rows,
                (
                    owner_asset_key = member_owner[member_key],
                    member_asset_key = member_key,
                    scenario = Int(scenario),
                    date = DateTime(retirement.date),
                    power_mw = member_power[member_key],
                ),
            )
        end
    end
    return DataFrame(rows)
end

function _isp2026_ess_retirement_events(
    records::DataFrame,
    ess::DataFrame,
    capacity::DataFrame,
)::DataFrame
    events = _empty_identity_events()
    isempty(records) && return events
    for group in groupby(records, [:owner_asset_key, :scenario])
        owner_key = String(group.owner_asset_key[1])
        owner = only(filter(row -> String(row.alias) == owner_key, eachrow(ess)))
        members =
            String.(getfield.(_isp2026_ess_owner_members(owner, capacity), :asset_key))
        retired_members = String.(group.member_asset_key)
        length(unique(retired_members)) == length(retired_members) || throw(
            ArgumentError(
                "2026 ISP ESS `$(owner_key)` has duplicate PLEXOS retirement records " *
                "in scenario $(group.scenario[1]).",
            ),
        )
        Set(retired_members) == Set(members) || continue
        push!(
            events,
            _identity_event(
                nrow(events) + 1,
                owner_key,
                Int(group.scenario[1]),
                maximum(group.date),
                0,
                :retirement,
            ),
        )
    end
    return events
end

"""Build exact PLEXOS retirement events for named ESS scheme identities."""
function build_isp2026_ess_retirement_events(
    root::AbstractString,
    ess::DataFrame,
    capacity::DataFrame,
    scenarios::AbstractVector{<:Integer},
)::DataFrame
    records = _isp2026_ess_retirement_records(root, ess, capacity, scenarios)
    return _isp2026_ess_retirement_events(records, ess, capacity)
end

"""Build aggregate capability steps for PHES schemes with multiple power owners."""
function _isp2026_ess_capability_events(
    records::DataFrame,
    ess::DataFrame,
    capacity::DataFrame,
)::DataFrame
    isempty(records) && return _empty_ess_trajectory_rows()
    rows = NamedTuple[]
    for owner_group in groupby(records, :owner_asset_key)
        owner_key = String(owner_group.owner_asset_key[1])
        owner = only(filter(row -> String(row.alias) == owner_key, eachrow(ess)))
        members = _isp2026_ess_owner_members(owner, capacity)
        length(members) > 1 || continue
        for scenario_group in groupby(owner_group, :scenario)
            retirement_by_member = Dict(
                String(row.member_asset_key) => DateTime(row.date) for
                row in eachrow(scenario_group)
            )
            for date in sort(unique(DateTime.(scenario_group.date)))
                active_power = sum(
                    member.power_mw for member in members if
                    !haskey(retirement_by_member, member.asset_key) ||
                        retirement_by_member[member.asset_key] > date;
                    init = 0.0,
                )
                push!(
                    rows,
                    (
                        output_order = Int(owner.output_order),
                        asset_key = owner_key,
                        scenario = Int(scenario_group.scenario[1]),
                        date,
                        pmax = active_power,
                        # Active members keep the scheme's pump-to-generation ratio.
                        # NOTE: Scaling by the scheme's pump-to-generation ratio is exact only
                        # when every member has the same ratio; a partial retirement of members
                        # with different ratios would need the active members' own pump loads.
                        lmax = active_power * Float64(owner.lmax) / Float64(owner.capacity),
                        emax = active_power == 0.0 ? 0.0 : Float64(owner.emax),
                    ),
                )
            end
        end
    end
    return isempty(rows) ? _empty_ess_trajectory_rows() : DataFrame(rows)
end

function build_isp2026_ess_capability_events(
    root::AbstractString,
    ess::DataFrame,
    capacity::DataFrame,
    scenarios::AbstractVector{<:Integer},
)::DataFrame
    records = _isp2026_ess_retirement_records(root, ess, capacity, scenarios)
    return _isp2026_ess_capability_events(records, ess, capacity)
end

function isp2026_core_storage_depth(asset_key::AbstractString, duration_hours::Real)::Symbol
    generic_depth = storage_depth(duration_hours)
    return get(_ISP26_CORE_ACCOUNTING_DEPTH_BY_ASSET, asset_key, generic_depth)
end

function _isp2026_core_named_storage_included(
    asset_key::AbstractString,
    financial_year::AbstractString,
)::Bool
    first_financial_year = get(_ISP26_CORE_ACCOUNTING_FIRST_FY_BY_ASSET, asset_key, nothing)
    first_financial_year === nothing || financial_year >= first_financial_year
end

function _isp2026_core_scheme_member_ids(inventory::DataFrame, station::AbstractString)
    station_column = Symbol("Power Station")
    id_column = Symbol("IASR ID")
    return sort!(
        unique([
            String(row[id_column]) for row in eachrow(inventory) if
            !ismissing(row[id_column]) && strip(String(row[station_column])) == station
        ]),
    )
end

function _isp2026_apply_core_scheme_energy_overrides(
    result::DataFrame,
    inventory::DataFrame,
)::DataFrame
    member_by_station = Dict(
        station => Set(_isp2026_core_scheme_member_ids(inventory, station)) for
        station in keys(_ISP26_CORE_SCHEME_ENERGY_OVERRIDES_MWH)
    )
    output = result
    for (station, energy_mwh) in _ISP26_CORE_SCHEME_ENERGY_OVERRIDES_MWH
        members = member_by_station[station]
        indices = findall(
            asset -> String(asset) == station || String(asset) in members,
            output.asset_key,
        )
        isempty(indices) && continue
        subregions = unique(String.(output.subregion[indices]))
        depths = unique(output.core_accounting_depth[indices])
        length(subregions) == 1 && length(depths) == 1 || throw(
            ArgumentError(
                "2026 ISP Core ESS scheme `$(station)` has inconsistent member " *
                "subregions or depth classes.",
            ),
        )
        owner_index = first(indices)
        output[owner_index, :asset_key] = station
        output[owner_index, :core_member_asset_keys] = sort!(collect(members))
        output[owner_index, :capacity] = sum(output.capacity[indices])
        output[owner_index, :emax] = energy_mwh
        keep = trues(nrow(output))
        keep[setdiff(indices, [owner_index])] .= false
        output = output[keep, :]
    end
    return output
end

function _isp2026_apply_core_scheme_event_overrides(
    events::DataFrame,
    inventory::DataFrame,
)::DataFrame
    output = copy(events, copycols = true)
    for station in keys(_ISP26_CORE_SCHEME_ENERGY_OVERRIDES_MWH)
        members = Set(_isp2026_core_scheme_member_ids(inventory, station))
        member_rows = findall(asset -> String(asset) in members, output.asset_key)
        isempty(member_rows) && continue
        output[member_rows, :asset_key] .= station
        for group in groupby(output[member_rows, :], [:asset_key, :scenario, :date])
            signatures = [(row.value, row.event) for row in eachrow(group)]
            all(signature == first(signatures) for signature in signatures) || throw(
                ArgumentError(
                    "2026 ISP Core ESS scheme `$(station)` has conflicting " *
                    "member lifecycle events at $(group.date[1]).",
                ),
            )
        end
        output = unique(output, [:asset_key, :scenario, :date, :value, :event])
    end
    output.output_order = collect(1:nrow(output))
    return output
end

function _isp2026_core_fy_winter_power(
    seasonal_ratings::Union{Nothing,DataFrame},
    asset_key::AbstractString,
    station::AbstractString,
    financial_year::AbstractString,
    fallback_power::Real,
    ;
    member_asset_keys = nothing,
)::Float64
    seasonal_ratings === nothing && return Float64(fallback_power)
    snapshot_year = year(financial_year_bounds(financial_year).end_exclusive)
    published_years = parse.(Int, _ISP26_SEASONAL_RATING_WINTER_YEARS)
    snapshot_year < first(published_years) && return Float64(fallback_power)
    winter_year = min(snapshot_year, last(published_years))
    winter_column = Symbol("Winter $(winter_year)")
    key_matches = findall(
        value -> !ismissing(value) && strip(String(value)) == asset_key,
        seasonal_ratings[!, Symbol("IASR ID")],
    )
    matches = if member_asset_keys !== nothing
        members = sort!(unique(String.(member_asset_keys)))
        isempty(members) && throw(
            ArgumentError(
                "2026 ISP Seasonal ratings has no validated members for collapsed " *
                "Core ESS scheme `$(asset_key)`.",
            ),
        )
        member_set = Set(members)
        member_matches = findall(
            value -> !ismissing(value) && strip(String(value)) in member_set,
            seasonal_ratings[!, Symbol("IASR ID")],
        )
        matched_ids =
            strip.(String.(seasonal_ratings[member_matches, Symbol("IASR ID")]))
        length(member_matches) == length(members) && Set(matched_ids) == member_set ||
            throw(
                ArgumentError(
                    "2026 ISP Seasonal ratings does not contain exactly the validated " *
                    "members for collapsed Core ESS scheme `$(asset_key)`: " *
                    "expected $(join(members, ", ")), found $(join(sort!(unique(matched_ids)), ", ")).",
                ),
            )
        all(
            strip(String(seasonal_ratings[row, Symbol("Power Station")])) == station for
            row in member_matches
        ) || throw(
            ArgumentError(
                "2026 ISP Seasonal ratings has a validated member outside station `$(station)` " *
                "for collapsed Core ESS scheme `$(asset_key)`.",
            ),
        )
        member_matches
    elseif isempty(key_matches)
        findall(
            value -> !ismissing(value) && strip(String(value)) == station,
            seasonal_ratings[!, Symbol("Power Station")],
        )
    else
        key_matches
    end
    isempty(matches) && return Float64(fallback_power)
    member_asset_keys !== nothing &&
        any(seasonal_ratings[row, winter_column] === missing for row in matches) &&
        throw(
            ArgumentError(
                "2026 ISP Seasonal ratings has a missing Winter $(winter_year) value for " *
                "a validated member of collapsed Core ESS scheme `$(asset_key)`.",
            ),
        )
    if member_asset_keys === nothing
        length(matches) == 1 || throw(
            ArgumentError(
                "2026 ISP Seasonal ratings has $(length(matches)) rows for `$(asset_key)` " *
                "or station `$(station)`. ",
            ),
        )
    end
    value =
        member_asset_keys === nothing ? seasonal_ratings[first(matches), winter_column] :
        sum(Float64(seasonal_ratings[row, winter_column]) for row in matches)
    value === missing && return Float64(fallback_power)
    value isa Real && isfinite(value) || throw(
        ArgumentError(
            "2026 ISP Seasonal ratings has an invalid Winter $(winter_year) value for " *
            "`$(asset_key)`: $(repr(value)).",
        ),
    )
    return Float64(value)
end

function isp2026_named_utility_storage(
    inventory::DataFrame,
    named_ess::DataFrame,
    evidence::DataFrame,
    bus_ids::AbstractDict{<:AbstractString,<:Integer},
)::DataFrame
    inventory_by_key =
        Dict(String(row[Symbol("IASR ID")]) => row for row in eachrow(inventory))
    properties_by_key = Dict(String(row.join_key) => row for row in eachrow(evidence))
    bus_names = Dict(Int(id) => String(name) for (name, id) in bus_ids)
    result = DataFrame(
        asset_key = String[],
        station = String[],
        subregion = String[],
        technology_depth = Symbol[],
        core_accounting_depth = Symbol[],
        capacity = Float64[],
        emax = Float64[],
        n = Int[],
        core_member_asset_keys = Union{Missing,Vector{String}}[],
    )
    for row in eachrow(named_ess)
        asset_key = String(row.alias)
        source = get(inventory_by_key, asset_key, nothing)
        member_asset_keys = missing
        if source === nothing
            hasproperty(row, :name) &&
            hasproperty(row, :tech) &&
            String(row.tech) == "PS" || throw(
                ArgumentError(
                    "2026 ISP utility ESS `$(asset_key)` is not an IASR identity " *
                    "and is not a collapsed PHES scheme row.",
                ),
            )
            station = strip(String(row.name))
            technology = "Pumped Hydro Storage"
            members = _isp2026_core_scheme_member_ids(inventory, station)
            member_asset_keys = isempty(members) ? missing : members
        else
            station = strip(String(source[Symbol("Power Station")]))
            technology = strip(String(source[Symbol("Technology Type")]))
        end
        # Core reports these projects separately from the utility-storage depth buckets;
        # Tumut 3 is not Core storage at all (see `_ISP26_TUMUT3_STATION`).
        station in ("Snowy 2.0", "Borumba Pumped Hydro", _ISP26_TUMUT3_STATION) && continue
        property_key = startswith(technology, "Battery storage") ? technology : station
        properties = properties_by_key[property_key]
        ismissing(properties.duration_hours) && throw(
            ArgumentError(
                "2026 ISP utility storage $(row.alias) has no source duration ($(property_key)).",
            ),
        )
        energy_mwh = Float64(row.emax)
        duration_override =
            get(_ISP26_CORE_SHARED_SCHEME_DURATION_OVERRIDES_HOURS, station, nothing)
        if duration_override !== nothing
            energy_mwh = Float64(row.capacity) * duration_override
        end
        push!(
            result,
            (
                asset_key,
                station,
                bus_names[Int(row.id_bus)],
                storage_depth(properties.duration_hours),
                isp2026_core_storage_depth(String(row.alias), properties.duration_hours),
                Float64(row.capacity),
                energy_mwh,
                Int(row.n),
                member_asset_keys,
            ),
        )
    end
    return _isp2026_apply_core_scheme_energy_overrides(result, inventory)
end

function _isp2026_ess_seasonal_members(ess, inventory, seasonal)
    members =
        DataFrame(asset_key = String[], member_asset_key = String[], region = String[])
    inventory_ids =
        Dict(String(row[Symbol("IASR ID")]) => row for row in eachrow(inventory))
    rated = Set(lowercase.(String.(seasonal.asset_key)))
    for owner in eachrow(ess)
        key = String(owner.asset_key)
        source_ids =
            haskey(inventory_ids, key) ? [key] :
            _isp2026_core_scheme_member_ids(inventory, strip(String(owner.name)))
        isempty(source_ids) && continue
        for source_id in source_ids
            source = inventory_ids[source_id]
            _isp2026_is_storage_identity(source[Symbol("Technology Type")]) || throw(
                ArgumentError(
                    "ESS $(repr(key)) contains a non-storage source member $(repr(source_id)).",
                ),
            )
            lowercase(source_id) in rated || throw(
                ArgumentError(
                    "ESS $(repr(key)) has an unrated source member $(repr(source_id)).",
                ),
            )
            push!(members, (key, source_id, String(source.Region)))
        end
    end
    expected = Set(
        lowercase(String(row[Symbol("IASR ID")])) for row in eachrow(inventory) if
        _isp2026_is_storage_identity(row[Symbol("Technology Type")]) &&
            lowercase(String(row[Symbol("IASR ID")])) in rated
    )
    missing_members = setdiff(expected, Set(lowercase.(members.member_asset_key)))
    isempty(missing_members) || throw(
        ArgumentError(
            "Rated ESS source members have no output owner: $(sort!(collect(missing_members))).",
        ),
    )
    return members
end
