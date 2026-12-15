"""Adapt ISP 2026 Core thermal outlook and catalogue evidence to New Entrant counts."""

const _ISP26_CORE_GAS_TECHNOLOGIES =
    Set(["Flexible gas", "Mid-merit gas", "Flexible gas with CCS"])

const _ISP26_CORE_THERMAL_TECHNOLOGIES = union(
    _ISP26_CORE_GAS_TECHNOLOGIES,
    Set(["Black coal", "Brown coal", "Other renewable fuels"]),
)

const _ISP26_CORE_GAS_NAMED_TECHNOLOGIES = Dict(
    "Flexible gas" =>
        Set(["OCGT (small GT)", "OCGT (large GT)", "Reciprocating engine"]),
    "Mid-merit gas" => Set(["CCGT", "CCGT - Gas Turbine", "CCGT - Steam Turbine"]),
    "Flexible gas with CCS" => Set(["CCGT with CCS"]),
)

function _isp2026_named_gas_core_technology(technology)
    technology = _isp_optional_text(technology)
    technology === missing && return nothing
    matches = String[
        core_technology for
        (core_technology, named_technologies) in _ISP26_CORE_GAS_NAMED_TECHNOLOGIES if
        technology in named_technologies
    ]
    length(matches) <= 1 || throw(
        ArgumentError(
            "Named gas technology $(repr(technology)) maps to multiple Core gas buckets: " *
            join(sort!(matches), ", "),
        ),
    )
    return isempty(matches) ? nothing : only(matches)
end

function _isp2026_core_gas_candidate_technology(technology)
    technology == "Mid-merit gas" && return "CCGT"
    technology == "Flexible gas with CCS" && return "CCGT with CCS"
    technology == "Flexible gas" && return missing
    return nothing
end

function _isp2026_named_thermal_core_technology(technology, fuel)
    gas_technology = _isp2026_named_gas_core_technology(technology)
    gas_technology !== nothing && return gas_technology
    lowered_technology = lowercase(String(technology))
    lowered_fuel = lowercase(String(fuel))
    occursin("biomass", lowered_technology) || lowered_fuel == "biomass" ?
    "Other renewable fuels" :
    occursin("brown", lowered_technology) || occursin("brown", lowered_fuel) ?
    "Brown coal" :
    occursin("coal", lowered_technology) || occursin("coal", lowered_fuel) ? "Black coal" :
    nothing
end

function _isp2026_core_thermal_candidate(technology)
    gas_candidate = _isp2026_core_gas_candidate_technology(technology)
    gas_candidate === missing && return missing
    gas_candidate !== nothing && return (technology = gas_candidate, fuel = "Gas")
    technology == "Other renewable fuels" &&
        return (technology = "Biomass", fuel = "Biomass")
    technology in ("Black coal", "Brown coal") &&
        return (technology = String(technology), fuel = "Coal")
    return nothing
end

function _isp2026_is_thermal_new_entrant(asset)
    asset.source_section == :new_entrant_asset || return false
    asset.investment === true || return false
    return lowercase(String(asset.fuel)) in
           ("gas", "coal", "biomass", "diesel", "liquid fuel")
end

# `Flexible gas` (`missing`) builds both OCGT sizes; every other bucket builds one candidate.
_isp2026_thermal_candidate_technologies(mapping) =
    mapping === missing ? (("OCGT (large GT)", "Gas"), ("OCGT (small GT)", "Gas")) :
    ((String(mapping.technology), String(mapping.fuel)),)

function _isp2026_thermal_candidate_available(catalogue, subregion, mapping)
    mapping === nothing && return false
    return all(
        any(
            row ->
                row.source_section == :new_entrant_asset &&
                row.investment == true &&
                row.subregion == subregion &&
                row.technology == technology &&
                row.fuel == fuel,
            eachrow(catalogue),
        ) for (technology, fuel) in _isp2026_thermal_candidate_technologies(mapping)
    )
end

const _ISP26_OCGT_LARGE_UNIT_MW = 265.0
const _ISP26_OCGT_SMALL_UNIT_MW = 33.7

function _isp2026_boundary_datetime(value, source_label, field)
    value === missing && return nothing
    value isa DateTime && return value
    value isa Date && return DateTime(value)
    throw(
        ArgumentError(
            "Source $(source_label) has non-date `$(field)` value $(repr(value)).",
        ),
    )
end

function _isp2026_thermal_named_catalogue_rows(
    catalogue::DataFrame,
    scenario_id::Integer,
    retirement_dates::AbstractDict,
)
    _require_columns(
        catalogue,
        (
            :asset_key,
            :source_section,
            :status,
            :investment,
            :technology,
            :fuel,
            :subregion,
            :seasonal_envelope_mw,
            :core_accounting_capacity_mw,
            :commissioning_date,
            :source_row,
            :capacity_source_row,
        ),
        "2026 ISP thermal canonical catalogue",
    )
    rows = NamedTuple[]
    for row in eachrow(catalogue)
        row.source_section == :named_asset || continue
        row.investment == false || continue
        # NOTE: Core `Flexible gas` includes liquid-fuel peakers; FY2025-26 NQ Flexible
        # gas is 423.5 MW, which is exactly Mt Stuart (Liquid Fuel).
        row.fuel in
        ("Gas", "Coal", "Black Coal", "Brown Coal", "Biomass", "Diesel", "Liquid Fuel") ||
            continue
        row.status in
        ("Existing", "Committed", "Anticipated", "Additional policy-supported project") ||
            continue
        core_technology = _isp2026_named_thermal_core_technology(row.technology, row.fuel)
        core_technology === nothing && continue
        capacity = row.seasonal_envelope_mw
        capacity isa Real && isfinite(capacity) && capacity >= 0 || throw(
            ArgumentError(
                "Named thermal asset $(repr(row.asset_key)) at $(_isp_source_row(catalogue, row)) " *
                "has no non-negative seasonal envelope.",
            ),
        )
        core_capacity =
            row.core_accounting_capacity_mw === missing ? nothing :
            row.core_accounting_capacity_mw
        core_capacity === nothing || (
            core_capacity isa Real && isfinite(core_capacity) && core_capacity >= 0 ||
            throw(
                ArgumentError(
                    "Named thermal asset $(repr(row.asset_key)) at $(_isp_source_row(catalogue, row)) " *
                    "has invalid Core-accounting capacity $(repr(core_capacity)).",
                ),
            )
        )
        commissioning = _isp2026_boundary_datetime(
            row.commissioning_date,
            :isp2026_summary_mapping_named_capacity,
            :commissioning_date,
        )
        retirement =
            get(retirement_dates, (Int(scenario_id), String(row.asset_key)), nothing)
        push!(
            rows,
            (
                asset_key = String(row.asset_key),
                subregion = String(row.subregion),
                core_technology = core_technology,
                capacity_mw = Float64(capacity),
                core_capacity_mw = core_capacity === nothing ? nothing :
                                   Float64(core_capacity),
                commissioning_date = commissioning,
                retirement_date = retirement,
                source_row = row.source_row,
                capacity_source_row = row.capacity_source_row,
            ),
        )
    end
    return rows
end

_isp2026_thermal_named_capacity(row) =
    row.core_capacity_mw === nothing ? row.capacity_mw : row.core_capacity_mw

function _isp2026_thermal_named_active(row, boundary::DateTime)
    active_after_retirement =
        row.retirement_date === nothing || row.retirement_date > boundary
    return (
        (row.commissioning_date === nothing || row.commissioning_date <= boundary) &&
        active_after_retirement
    )
end

function _isp2026_thermal_named_built_between(
    row,
    opening_boundary::DateTime,
    boundary::DateTime,
)
    row.commissioning_date === nothing && return 0.0
    row.commissioning_date <= opening_boundary && return 0.0
    # Core publishes annual aggregate buckets. A named event occurring in the
    # opening FY first appears in the first later bucket available to the ODP
    # accounting horizon; exact lifecycle dates remain separate source data.
    commissioning_year = year(row.commissioning_date)
    build_year =
        commissioning_year == year(opening_boundary) ? commissioning_year + 1 :
        commissioning_year
    return year(opening_boundary) < build_year <= year(boundary) ?
           _isp2026_thermal_named_capacity(row) : 0.0
end

# IASR named units set each named build and Core Built sets the bucket total. A named build
# above Core Built by up to `tolerance_mw` takes the Core value, so the bucket matches Core
# (Slower Growth SNW Flexible gas, FY 2026-27: IASR 750 MW, Core Built 749.96 MW). A larger
# gap stops the build.
function _isp2026_align_named_build_to_core(
    named_mw::Real,
    core_built_mw::Real;
    tolerance_mw::Real,
    context::AbstractString,
)
    named = Float64(named_mw)
    core = Float64(core_built_mw)
    isfinite(named) && named >= 0 || throw(
        ArgumentError(
            "Named Core-accounting build is invalid for $(context): $(named_mw) MW.",
        ),
    )
    isfinite(core) && core >= -tolerance_mw ||
        throw(ArgumentError("Core Built is invalid for $(context): $(core_built_mw) MW."))
    core = abs(core) <= tolerance_mw ? 0.0 : core
    named <= core && return named
    named - core <= tolerance_mw || throw(
        ArgumentError(
            "Named Core-accounting build exceeds the published Core Built value for " *
            "$(context): named $(named) MW, Core Built $(core) MW, tolerance " *
            "$(tolerance_mw) MW. Apply an explicit source normalisation or re-audit " *
            "the source disagreement; no numerical clamp is permitted.",
        ),
    )
    return core
end

function _isp2026_gas_control_table(control, scenario_id::Integer, source_label)
    control === nothing && return nothing
    control isa AbstractDict || throw(
        ArgumentError("$(source_label) must be a scenario_id => DataFrame dictionary."),
    )
    haskey(control, Int(scenario_id)) ||
        throw(ArgumentError("$(source_label) has no table for scenario $(scenario_id)."))
    table = control[Int(scenario_id)]
    table isa DataFrame || throw(
        ArgumentError("$(source_label) scenario $(scenario_id) value must be a DataFrame."),
    )
    return table
end

"""Index one scenario's Core Built/Retired control rows by `(CDP, Region, Subregion,
Technology)` for thermal technologies; a repeated key raises."""
function _isp2026_gas_control_index(table, scenario_id::Integer, source_label)
    table === nothing && return nothing
    _require_columns(
        table,
        (:scenario_id, :CDP, :Region, :Technology),
        string(source_label),
    )
    subregion_column = _isp_column(
        table,
        (:Subregion, :Subregions, :subregions),
        source_label;
        required = true,
    )
    index = Dict{Tuple{Any,Any,Any,Any},Int}()
    for row in axes(table, 1)
        table[row, :scenario_id] == Int(scenario_id) || continue
        key = (
            table[row, :CDP],
            table[row, :Region],
            table[row, subregion_column],
            table[row, :Technology],
        )
        key[4] in _ISP26_CORE_THERMAL_TECHNOLOGIES || continue
        haskey(index, key) && throw(
            ArgumentError(
                "$(source_label) must contain exactly one row for scenario $(scenario_id), " *
                "$(join(key, " / ")); found more than one.",
            ),
        )
        index[key] = row
    end
    return index
end

function _isp2026_gas_control_value(table, row_number, financial_year, source_label)
    table === nothing && return missing
    row_number === nothing && return missing
    column = _isp_column(
        table,
        (financial_year, Symbol(financial_year)),
        source_label;
        required = false,
    )
    column === nothing && return missing
    return _isp_number(
        table[row_number, column],
        table,
        row_number,
        source_label,
        financial_year,
    )
end

function _isp2026_align_opening_named_thermal_capacity(
    rows,
    opening_boundary::DateTime,
    opening_core_mw::Real,
    financial_years::AbstractVector{<:AbstractString},
    built_table,
    built_source_row;
    tolerance_mw::Real,
    context::AbstractString,
)
    named_mw = sum(
        _isp2026_thermal_named_capacity,
        filter(row -> _isp2026_thermal_named_active(row, opening_boundary), rows);
        init = 0.0,
    )
    gap_mw = named_mw - Float64(opening_core_mw)
    gap_mw <= 0 && return (
        opening_named_mw = named_mw,
        opening_named_core_adjustment_mw = 0.0,
        deferred_named_build_mw = 0.0,
        deferred_named_build_year = nothing,
    )
    gap_mw <= tolerance_mw && return (
        opening_named_mw = Float64(opening_core_mw),
        opening_named_core_adjustment_mw = gap_mw,
        deferred_named_build_mw = 0.0,
        deferred_named_build_year = nothing,
    )
    built_source_row === nothing && throw(
        ArgumentError(
            "Named thermal opening capacity exceeds Core capacity for $(context), " *
            "but no Core Built control is available to align the published FY bucket: " *
            "named $(named_mw) MW, Core $(opening_core_mw) MW.",
        ),
    )
    # Current released 2026 data permit one opening named/Core gap to be
    # represented by one later cumulative Built bucket. If a future source
    # requires multiple deferred named events, decompose them before aligning.
    for financial_year in sort!(unique(String.(financial_years)))
        bucket_year = year(financial_year_bounds(financial_year).start)
        bucket_year > year(opening_boundary) || continue
        built_mw = _isp2026_gas_control_value(
            built_table,
            built_source_row,
            financial_year,
            :isp2026_core_dispatchable_built_outlook,
        )
        built_mw === missing && continue
        built_mw >= -tolerance_mw || throw(
            ArgumentError(
                "Core Built is negative for $(context), FY $(financial_year): " *
                "$(built_mw) MW.",
            ),
        )
        built_mw + tolerance_mw >= gap_mw || continue
        return (
            opening_named_mw = Float64(opening_core_mw),
            opening_named_core_adjustment_mw = 0.0,
            deferred_named_build_mw = gap_mw,
            deferred_named_build_year = bucket_year,
        )
    end
    throw(
        ArgumentError(
            "Named thermal opening capacity cannot be aligned to a published Core Built " *
            "financial-year bucket for $(context): named $(named_mw) MW, Core " *
            "$(opening_core_mw) MW, unexplained gap $(gap_mw) MW.",
        ),
    )
end

function _isp2026_gas_control_source_row(table, row_number)
    table === nothing && return missing
    row_number === nothing && return missing
    return hasproperty(table, :source_row) ? table[row_number, :source_row] : missing
end

"""Build 2026 ODP thermal residuals per scenario, subregion, and Core technology. The Core `Capacity` outlook sets each total, the IASR Summary Mapping named and fixed units fill it first, and the residual becomes New Entrant MW.
Core-accounting contributions place future commissioning in FY buckets; opening-FY events enter the first later available bucket.
Exact active-at-boundary capacity remains separate provenance, not the residual subtraction basis; exact PLEXOS dates still govern individual lifecycles.
An opening named total above Core by up to `named_build_alignment_tolerance_mw` uses the Core value and stays in `opening_named_core_adjustment_mw`.
Optional Core-accounting fields are source-normalisation metadata, not another identity system or a generic FY-shift rule.
Optional `dispatchable_built`/`dispatchable_retired` are independent controls: retain initial cumulative values and derive built deltas only between adjacent available years, never instead of Capacity residuals.
`Flexible gas` remains an aggregate OCGT bucket until shared thermal integerisation assigns small/large units.
A residual within `_MW_MWH_TOLERANCE` of zero counts as zero, and a more negative residual raises an error with source context. The Core `Capacity`, `Built`, and `Retired` checks use the same tolerance."""
function build_isp2026_thermal_odp_residual_table(
    catalogue::DataFrame,
    core_capacity::AbstractDict{<:Integer,<:DataFrame},
    retirements::Union{Nothing,DataFrame} = nothing;
    financial_years::AbstractVector{<:AbstractString} = String[],
    dispatchable_built = nothing,
    dispatchable_retired = nothing,
    named_build_alignment_tolerance_mw::Real = 0.1,
)
    tolerance = _MW_MWH_TOLERANCE
    named_build_alignment_tolerance_mw >= 0 ||
        throw(ArgumentError("named_build_alignment_tolerance_mw must be non-negative."))
    isempty(core_capacity) && throw(ArgumentError("core_capacity must not be empty."))
    retirement_dates = _isp_retirement_lookup(retirements)
    requested_years = String.(financial_years)
    rows = NamedTuple[]
    for (scenario_id, table) in sort!(collect(core_capacity); by = first)
        _require_columns(
            table,
            (:scenario_id, :scenario, :CDP, :Subregion, :Technology),
            "2026 ISP ODP thermal Core capacity",
        )
        all(==(Int(scenario_id)), table.scenario_id) || throw(
            ArgumentError(
                "Core thermal capacity scenario $(scenario_id) contains mismatched `scenario_id` values.",
            ),
        )
        all(==(_ISP26_ODP), table.CDP) || throw(
            ArgumentError(
                "Core thermal capacity scenario $(scenario_id) contains a development path other than " *
                "$(repr(_ISP26_ODP)).",
            ),
        )
        years =
            isempty(requested_years) ?
            [
                String(name) for name in propertynames(table) if
                match(r"^\d{4}-\d{2}$", String(name)) !== nothing
            ] : requested_years
        isempty(years) && throw(
            ArgumentError(
                "Core thermal capacity scenario $(scenario_id) has no financial-year columns.",
            ),
        )
        built_table = _isp2026_gas_control_table(
            dispatchable_built,
            scenario_id,
            :isp2026_core_dispatchable_built_outlook,
        )
        retired_table = _isp2026_gas_control_table(
            dispatchable_retired,
            scenario_id,
            :isp2026_core_dispatchable_retired_outlook,
        )
        built_index = _isp2026_gas_control_index(
            built_table,
            scenario_id,
            :isp2026_core_dispatchable_built_outlook,
        )
        retired_index = _isp2026_gas_control_index(
            retired_table,
            scenario_id,
            :isp2026_core_dispatchable_retired_outlook,
        )
        named_catalogue_rows =
            _isp2026_thermal_named_catalogue_rows(catalogue, scenario_id, retirement_dates)
        opening_financial_year = minimum(years)
        opening_boundary = financial_year_bounds(opening_financial_year).start
        opening_core_column = _isp_column(
            table,
            (opening_financial_year, Symbol(opening_financial_year)),
            :isp2026_core_capacity_outlook;
            required = true,
        )
        seen_buckets = Set{Tuple{String,String,String}}()
        for source_row in axes(table, 1)
            region = _isp_optional_text(table[source_row, :Region])
            subregion = _isp_optional_text(table[source_row, :Subregion])
            technology = _isp_optional_text(table[source_row, :Technology])
            region === missing && continue
            subregion === missing && continue
            technology in _ISP26_CORE_THERMAL_TECHNOLOGIES || continue
            bucket = (String(region), String(subregion), String(technology))
            bucket in seen_buckets && throw(
                ArgumentError(
                    "Core gas capacity scenario $(scenario_id) contains duplicate " *
                    "$(bucket) rows at $(_isp_source_row(table, source_row)).",
                ),
            )
            push!(seen_buckets, bucket)
            thermal_candidate = _isp2026_core_thermal_candidate(technology)
            candidate_technology =
                thermal_candidate === missing || thermal_candidate === nothing ?
                thermal_candidate : thermal_candidate.technology
            candidate_available = _isp2026_thermal_candidate_available(
                catalogue,
                String(subregion),
                thermal_candidate,
            )
            matching_catalogue = filter(
                row -> row.subregion == subregion && row.core_technology == technology,
                named_catalogue_rows,
            )
            opening_named = filter(
                row -> _isp2026_thermal_named_active(row, opening_boundary),
                matching_catalogue,
            )
            opening_named_mw =
                sum(_isp2026_thermal_named_capacity, opening_named; init = 0.0)
            control_key = (String(table[source_row, :CDP]), bucket...)
            built_source_row =
                built_index === nothing ? nothing : get(built_index, control_key, nothing)
            retired_source_row =
                retired_index === nothing ? nothing :
                get(retired_index, control_key, nothing)
            opening_core_capacity_mw = _isp_number(
                table[source_row, opening_core_column],
                table,
                source_row,
                :isp2026_core_capacity_outlook,
                :opening_core_capacity_mw,
            )
            opening_core_capacity_mw === missing && throw(
                ArgumentError(
                    "Core gas capacity opening value is missing for scenario $(scenario_id), " *
                    "subregion $(repr(subregion)), technology $(repr(technology)) at " *
                    "$(_isp_source_row(table, source_row)).",
                ),
            )
            # A missing control row represents no published change for that
            # technology. Use the aggregate accounting layer when either control
            # exists; an absent counterpart is zero, while a missing later-year
            # value in an existing row remains an error.
            use_aggregate_controls =
                built_source_row !== nothing || retired_source_row !== nothing
            opening_named_alignment =
                use_aggregate_controls ?
                _isp2026_align_opening_named_thermal_capacity(
                    matching_catalogue,
                    opening_boundary,
                    opening_core_capacity_mw,
                    years,
                    built_table,
                    built_source_row;
                    tolerance_mw = named_build_alignment_tolerance_mw,
                    context = "scenario $(scenario_id), $(region)/$(subregion)/$(technology)",
                ) : nothing
            opening_named_mw =
                opening_named_alignment === nothing ? opening_named_mw :
                opening_named_alignment.opening_named_mw
            opening_named_core_adjustment_mw =
                opening_named_alignment === nothing ? 0.0 :
                opening_named_alignment.opening_named_core_adjustment_mw
            for financial_year in years
                fy_column = _isp_column(
                    table,
                    (financial_year, Symbol(financial_year)),
                    :isp2026_core_capacity_outlook;
                    required = true,
                )
                core_capacity_mw = _isp_number(
                    table[source_row, fy_column],
                    table,
                    source_row,
                    :isp2026_core_capacity_outlook,
                    :core_capacity_mw,
                )
                core_capacity_mw === missing && throw(
                    ArgumentError(
                        "Core gas capacity is missing for scenario $(scenario_id), " *
                        "subregion $(repr(subregion)), technology $(repr(technology)), " *
                        "FY $(financial_year) at $(_isp_source_row(table, source_row)).",
                    ),
                )
                boundary = financial_year_bounds(financial_year).start
                matching_named = filter(
                    row -> _isp2026_thermal_named_active(row, boundary),
                    matching_catalogue,
                )
                named_fixed_active_core_mw =
                    sum(_isp2026_thermal_named_capacity, matching_named; init = 0.0)
                named_fixed_active_exact_mw = named_fixed_active_core_mw
                named_future_build_cumulative_mw = sum(
                    row -> _isp2026_thermal_named_built_between(
                        row,
                        opening_boundary,
                        boundary,
                    ),
                    matching_catalogue;
                    init = 0.0,
                )
                named_retirement_exact_cumulative_mw = sum(
                    row ->
                        row.retirement_date !== nothing &&
                        opening_boundary < row.retirement_date <= boundary &&
                        (
                            row.commissioning_date === nothing ||
                            row.commissioning_date <= row.retirement_date
                        ) ? _isp2026_thermal_named_capacity(row) : 0.0,
                    matching_catalogue;
                    init = 0.0,
                )
                dispatchable_built_mw = _isp2026_gas_control_value(
                    built_table,
                    built_source_row,
                    financial_year,
                    :isp2026_core_dispatchable_built_outlook,
                )
                dispatchable_retired_mw = _isp2026_gas_control_value(
                    retired_table,
                    retired_source_row,
                    financial_year,
                    :isp2026_core_dispatchable_retired_outlook,
                )
                if use_aggregate_controls
                    aggregate_built_mw =
                        financial_year == opening_financial_year ||
                        built_source_row === nothing ? 0.0 : dispatchable_built_mw
                    aggregate_retired_mw =
                        financial_year == opening_financial_year ||
                        retired_source_row === nothing ? 0.0 : dispatchable_retired_mw
                    (aggregate_built_mw === missing || aggregate_retired_mw === missing) &&
                        throw(
                            ArgumentError(
                                "Core thermal aggregate controls are missing for scenario $(scenario_id), " *
                                "subregion $(repr(subregion)), technology $(repr(technology)), " *
                                "FY $(financial_year).",
                            ),
                        )
                    initial_residual_mw =
                        Float64(opening_core_capacity_mw) - opening_named_mw
                    deferred_named_build_mw =
                        opening_named_alignment === nothing ||
                        opening_named_alignment.deferred_named_build_year === nothing ||
                        year(boundary) < opening_named_alignment.deferred_named_build_year ?
                        0.0 : opening_named_alignment.deferred_named_build_mw
                    named_future_build_core_accounting_mw =
                        _isp2026_align_named_build_to_core(
                            named_future_build_cumulative_mw + deferred_named_build_mw,
                            aggregate_built_mw;
                            tolerance_mw = named_build_alignment_tolerance_mw,
                            context = "scenario $(scenario_id), $(region)/$(subregion)/$(technology), FY $(financial_year)",
                        )
                    named_retirement_core_accounting_mw =
                        retired_source_row === nothing ?
                        -named_retirement_exact_cumulative_mw :
                        Float64(aggregate_retired_mw)
                    named_fixed_core_accounting_mw =
                        opening_named_mw +
                        named_future_build_core_accounting_mw +
                        named_retirement_core_accounting_mw
                    residual_mw = Float64(core_capacity_mw) - named_fixed_core_accounting_mw
                    named_retirement_cumulative_mw = -named_retirement_core_accounting_mw
                    core_identity_discrepancy_mw =
                        dispatchable_built_mw === missing ||
                        dispatchable_retired_mw === missing ? missing :
                        Float64(core_capacity_mw) - (
                            Float64(opening_core_capacity_mw) +
                            Float64(aggregate_built_mw) +
                            Float64(aggregate_retired_mw)
                        )
                    built_decomposition_discrepancy_mw =
                        dispatchable_built_mw === missing ||
                        retired_source_row === nothing ? missing :
                        Float64(aggregate_built_mw) - (
                            named_future_build_core_accounting_mw + residual_mw -
                            initial_residual_mw
                        )
                else
                    initial_residual_mw =
                        Float64(core_capacity_mw) - named_fixed_active_core_mw
                    named_fixed_core_accounting_mw = named_fixed_active_core_mw
                    residual_mw = initial_residual_mw
                    named_future_build_core_accounting_mw = named_future_build_cumulative_mw
                    named_retirement_cumulative_mw = named_retirement_exact_cumulative_mw
                    core_identity_discrepancy_mw =
                        dispatchable_built_mw === missing ||
                        dispatchable_retired_mw === missing ? missing :
                        Float64(core_capacity_mw) -
                        (opening_named_mw + dispatchable_built_mw + dispatchable_retired_mw)
                    built_decomposition_discrepancy_mw =
                        dispatchable_built_mw === missing ? missing :
                        dispatchable_built_mw -
                        (named_future_build_cumulative_mw + residual_mw)
                end
                if residual_mw < -tolerance
                    throw(
                        ArgumentError(
                            "Negative ISP 2026 ODP thermal residual: scenario $(scenario_id) " *
                            "($(table[source_row, :scenario])), subregion $(repr(subregion)), " *
                            "technology $(repr(technology)), FY $(financial_year), " *
                            "Core $(core_capacity_mw) MW, named/fixed $(named_fixed_core_accounting_mw) MW, " *
                            "residual $(residual_mw) MW at $(_isp_source_row(table, source_row)).",
                        ),
                    )
                end
                residual_mw = abs(residual_mw) <= tolerance ? 0.0 : residual_mw
                if !candidate_available
                    residual_mw > tolerance && throw(
                        ArgumentError(
                            "Positive ISP 2026 ODP thermal residual has no source-backed " *
                            "New Entrant candidate: scenario $(scenario_id), " *
                            "$(region)/$(subregion)/$(technology), FY $(financial_year), " *
                            "residual $(residual_mw) MW.",
                        ),
                    )
                end
                # These diagnostics are arithmetic reconstruction checks. They are not
                # independent source validation when the corresponding value is defined
                # from the same Core control used in the reconstruction.
                retirement_control_discrepancy_mw = if dispatchable_retired_mw === missing
                    missing
                else
                    dispatchable_retired_mw + named_retirement_cumulative_mw
                end
                for (label, discrepancy) in (
                    :core_identity_discrepancy_mw => core_identity_discrepancy_mw,
                    :retirement_control_discrepancy_mw => retirement_control_discrepancy_mw,
                    :built_decomposition_discrepancy_mw =>
                        built_decomposition_discrepancy_mw,
                )
                    discrepancy === missing ||
                        abs(discrepancy) <= tolerance ||
                        throw(
                            ArgumentError(
                                "ISP 2026 ODP thermal $(label) exceeds tolerance for scenario " *
                                "$(scenario_id) ($(table[source_row, :scenario])), " *
                                "$(region)/$(subregion)/$(technology), FY $(financial_year): " *
                                "$(discrepancy) MW; Core source $(_isp_source_row(table, source_row)), " *
                                "built source $(_isp_source_row(built_table, built_source_row)), " *
                                "retired source $(_isp_source_row(retired_table, retired_source_row)).",
                            ),
                        )
                end
                named_fixed_asset_keys =
                    join(sort!(getfield.(matching_named, :asset_key)), "|")
                named_fixed_source_rows = join(
                    sort!([
                        "$(row.asset_key):mapping=$(row.source_row),capacity=$(row.capacity_source_row)"
                        for row in matching_named
                    ],),
                    "|",
                )
                push!(
                    rows,
                    (
                        scenario_id = Int(scenario_id),
                        scenario = String(table[source_row, :scenario]),
                        CDP = String(table[source_row, :CDP]),
                        region = String(region),
                        subregion = String(subregion),
                        core_technology = String(technology),
                        candidate_technology = candidate_technology,
                        financial_year = financial_year,
                        availability_date = boundary,
                        core_capacity_mw = Float64(core_capacity_mw),
                        core_opening_capacity_mw = Float64(opening_core_capacity_mw),
                        opening_named_core_adjustment_mw = opening_named_core_adjustment_mw,
                        named_fixed_active_mw = named_fixed_core_accounting_mw,
                        named_fixed_active_exact_mw = named_fixed_active_exact_mw,
                        initial_residual_mw = initial_residual_mw,
                        residual_mw = residual_mw,
                        named_future_build_cumulative_mw = named_future_build_cumulative_mw,
                        named_future_build_core_accounting_mw = named_future_build_core_accounting_mw,
                        named_retirement_cumulative_mw = named_retirement_cumulative_mw,
                        dispatchable_built_mw = dispatchable_built_mw,
                        dispatchable_retired_mw = dispatchable_retired_mw,
                        core_identity_discrepancy_mw = core_identity_discrepancy_mw,
                        retirement_control_discrepancy_mw = retirement_control_discrepancy_mw,
                        built_decomposition_discrepancy_mw = built_decomposition_discrepancy_mw,
                        core_source_row = _isp2026_gas_control_source_row(
                            table,
                            source_row,
                        ),
                        dispatchable_built_source_row = _isp2026_gas_control_source_row(
                            built_table,
                            built_source_row,
                        ),
                        dispatchable_retired_source_row = _isp2026_gas_control_source_row(
                            retired_table,
                            retired_source_row,
                        ),
                        named_fixed_asset_keys = named_fixed_asset_keys,
                        named_fixed_source_rows = named_fixed_source_rows,
                    ),
                )
            end
        end
    end
    result = DataFrame(rows)
    isempty(result) &&
        throw(ArgumentError("Core capacity contains no ODP thermal technology rows."))
    return sort!(
        result,
        [:scenario_id, :region, :subregion, :core_technology, :financial_year],
    )
end

function _isp2026_thermal_candidate_properties(
    catalogue::DataFrame,
    subregion::AbstractString,
    technology::AbstractString,
    fuel::Union{Nothing,AbstractString} = nothing,
)
    _require_columns(
        catalogue,
        (
            :asset_key,
            :source_section,
            :investment,
            :fuel,
            :subregion,
            :technology,
            :unit_size_mw,
            :source_row,
            :new_capacity_source_row,
        ),
        "2026 ISP thermal New Entrant candidate properties",
    )
    matches = [
        row for row in axes(catalogue, 1) if
        catalogue[row, :source_section] == :new_entrant_asset &&
            catalogue[row, :investment] == true &&
            (fuel === nothing || catalogue[row, :fuel] == fuel) &&
            catalogue[row, :technology] == technology
    ]
    isempty(matches) && throw(
        ArgumentError(
            "2026 ISP thermal candidate properties have no source row for $(repr(technology)); " *
            "the aggregate Core bucket in $(repr(subregion)) cannot be unitised.",
        ),
    )
    local_matches = [row for row in matches if catalogue[row, :subregion] == subregion]
    matches = isempty(local_matches) ? matches : local_matches
    units = Float64[]
    for row in matches
        unit = catalogue[row, :unit_size_mw]
        unit isa Real && isfinite(unit) && unit > 0 || throw(
            ArgumentError(
                "2026 ISP thermal candidate $(repr(catalogue[row, :asset_key])) has no positive " *
                "source unit size at source row $(catalogue[row, :source_row]).",
            ),
        )
        ismissing(catalogue[row, :source_row]) && throw(
            ArgumentError(
                "2026 ISP thermal candidate $(repr(catalogue[row, :asset_key])) has no Summary " *
                "Mapping source row.",
            ),
        )
        ismissing(catalogue[row, :new_capacity_source_row]) && throw(
            ArgumentError(
                "2026 ISP thermal candidate $(repr(catalogue[row, :asset_key])) has no Maximum " *
                "capacity source row.",
            ),
        )
        push!(units, Float64(unit))
    end
    unit = first(units)
    allequal(units) || throw(
        ArgumentError(
            "2026 ISP thermal candidate properties have conflicting unit sizes for " *
            "$(repr(technology)): $(units).",
        ),
    )
    expected = Dict(
        "OCGT (large GT)" => _ISP26_OCGT_LARGE_UNIT_MW,
        "OCGT (small GT)" => _ISP26_OCGT_SMALL_UNIT_MW,
        "CCGT" => 409.0,
        "CCGT with CCS" => 409.0,
        "Biomass" => 30.0,
    )
    if haskey(expected, technology)
        unit == expected[technology] || throw(
            ArgumentError(
                "2026 ISP thermal candidate properties give $(unit) MW for " *
                "$(repr(technology)); expected the source-native " *
                "$(expected[technology]) MW unit.",
            ),
        )
    end
    ordered = sort(matches; by = row -> String(catalogue[row, :asset_key]))
    return (
        unit_size_mw = unit,
        candidate_keys = String.(catalogue[ordered, :asset_key]),
        asset_keys = join(String.(catalogue[ordered, :asset_key]), "|"),
        source_rows = join(
            [
                "$(catalogue[row, :asset_key]):mapping=$(catalogue[row, :source_row]),capacity=$(catalogue[row, :new_capacity_source_row])"
                for row in ordered
            ],
            "|",
        ),
    )
end

"""Unitise 2026 thermal residuals into the IASR New Entrant candidates of each Core bucket."""
function build_isp2026_thermal_odp_integerisation_table(
    residual::DataFrame,
    candidate_properties::DataFrame;
    candidate_identities = nothing,
)
    pools = Dict{Tuple{String,String},Dict}()
    pool(source) =
        get!(pools, (String(source.subregion), String(source.core_technology))) do
            mapping = _isp2026_core_thermal_candidate(source.core_technology)
            mapping === nothing && throw(
                ArgumentError(
                    "Unsupported Core thermal technology $(repr(source.core_technology)).",
                ),
            )
            Dict(
                technology => merge(
                    _isp2026_thermal_candidate_properties(
                        candidate_properties,
                        String(source.subregion),
                        technology,
                        fuel,
                    ),
                    (max_units_built = Inf,),
                ) for (technology, fuel) in _isp2026_thermal_candidate_technologies(mapping)
            )
        end
    return _thermal_odp_integerisation_table(residual, pool; candidate_identities)
end

"""Build source-backed thermal integerisation rows from aggregate Core residuals."""
function build_isp2026_thermal_odp_integerisation_table(
    catalogue::DataFrame,
    core_capacity::AbstractDict{<:Integer,<:DataFrame};
    retirements::Union{Nothing,DataFrame} = nothing,
    financial_years::AbstractVector{<:AbstractString} = String[],
    dispatchable_built = nothing,
    dispatchable_retired = nothing,
    candidate_identities = nothing,
)
    residual = build_isp2026_thermal_odp_residual_table(
        catalogue,
        core_capacity,
        retirements;
        financial_years,
        dispatchable_built,
        dispatchable_retired,
    )
    return build_isp2026_thermal_odp_integerisation_table(
        residual,
        catalogue;
        candidate_identities,
    )
end

"""Build Core-FY unit-count events for canonical thermal Generator rows."""
function build_isp2026_thermal_odp_generator_n_events(
    integerisation::DataFrame;
    precommission_date::DateTime = _ISP26_GENERATOR_PRECOMMISSION_DATE,
    kwargs...,
)
    return _thermal_generator_n_events(integerisation; precommission_date, kwargs...)
end
