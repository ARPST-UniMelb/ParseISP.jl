const _ISP26_CORE_THERMAL_TECHNOLOGIES = Set([
    "Flexible gas",
    "Mid-merit gas",
    "Flexible gas with CCS",
    "Black coal",
    "Brown coal",
    "Other renewable fuels",
])

const _ISP26_NAMED_GAS_CORE_TECHNOLOGY = Dict(
    "OCGT (small GT)" => "Flexible gas",
    "OCGT (large GT)" => "Flexible gas",
    "Reciprocating engine" => "Flexible gas",
    "CCGT" => "Mid-merit gas",
    "CCGT - Gas Turbine" => "Mid-merit gas",
    "CCGT - Steam Turbine" => "Mid-merit gas",
    "CCGT with CCS" => "Flexible gas with CCS",
)

function _isp2026_named_thermal_core_technology(technology, fuel)
    text = _isp_optional_text(technology)
    if text !== missing
        gas_technology = get(_ISP26_NAMED_GAS_CORE_TECHNOLOGY, text, nothing)
        gas_technology !== nothing && return gas_technology
    end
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
    technology == "Flexible gas" && return missing
    technology == "Mid-merit gas" && return (technology = "CCGT", fuel = "Gas")
    technology == "Flexible gas with CCS" &&
        return (technology = "CCGT with CCS", fuel = "Gas")
    technology == "Other renewable fuels" &&
        return (technology = "Biomass", fuel = "Biomass")
    technology in ("Black coal", "Brown coal") &&
        return (technology = String(technology), fuel = "Coal")
    return nothing
end

# `Flexible gas` (`missing`) builds both OCGT sizes; every other bucket builds one candidate.
_isp2026_thermal_candidate_technologies(mapping) =
    mapping === missing ? (("OCGT (large GT)", "Gas"), ("OCGT (small GT)", "Gas")) :
    ((String(mapping.technology), String(mapping.fuel)),)

const _ISP26_THERMAL_EXPECTED_UNIT_MW = Dict(
    "OCGT (large GT)" => 265.0,
    "OCGT (small GT)" => 33.7,
    "CCGT" => 409.0,
    "CCGT with CCS" => 409.0,
    "Biomass" => 30.0,
)

"""Build 2026 ODP thermal residuals per scenario, subregion, Core technology, and FY. The Core `Capacity` outlook sets each total, the IASR Summary Mapping named and fixed units fill it first, and the residual becomes New Entrant MW.
`Flexible gas` stays one OCGT bucket until shared thermal integerisation assigns small/large units.

Without Core `Built` or `Retired` rows (`dispatchable_built`, `dispatchable_retired`), the units active at each FY start fill the total.

With either row, each build counts from the FY starting in its commissioning calendar year, never the opening FY, and a Core `Retired` row replaces unit retirements.
Named opening totals and builds up to `named_build_alignment_tolerance_mw` above Core take the Core value, and `opening_named_core_adjustment_mw` keeps the opening gap.
`named_fixed_active_exact_mw` keeps the MW active at each FY start by exact dates.

A residual within `_MW_MWH_TOLERANCE` of zero counts as zero. A more negative residual, or a Core `Capacity`, `Built`, or `Retired` mismatch beyond that tolerance, raises an error with source context."""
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
    available_candidates = Set(
        (row.subregion, row.technology, row.fuel) for row in eachrow(catalogue) if
        row.source_section == :new_entrant_asset && row.investment == true
    )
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
            String.(
                _core_outlook_fy_columns(
                    table,
                    "Core thermal capacity scenario $(scenario_id)",
                ),
            ) : requested_years
        built_table, built_index = _isp2026_gas_control_index(
            dispatchable_built,
            scenario_id,
            :isp2026_core_dispatchable_built_outlook,
        )
        retired_table, retired_index = _isp2026_gas_control_index(
            dispatchable_retired,
            scenario_id,
            :isp2026_core_dispatchable_retired_outlook,
        )
        named_catalogue_rows =
            _isp2026_thermal_named_catalogue_rows(catalogue, scenario_id, retirement_dates)
        named_by_bucket = Dict{Tuple{String,String},Vector{NamedTuple}}()
        for row in named_catalogue_rows
            push!(
                get!(named_by_bucket, (row.subregion, row.core_technology), NamedTuple[]),
                row,
            )
        end
        fy_columns = Dict(
            fy => _isp_column(
                table,
                (fy, Symbol(fy)),
                :isp2026_core_capacity_outlook;
                required = true,
            ) for fy in years
        )
        fy_boundaries = Dict(fy => financial_year_bounds(fy).start for fy in years)
        opening_financial_year = minimum(years)
        opening_boundary = fy_boundaries[opening_financial_year]
        opening_core_column = fy_columns[opening_financial_year]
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
            candidate_available =
                thermal_candidate !== nothing && all(
                    (String(subregion), tech, fuel) in available_candidates for
                    (tech, fuel) in
                    _isp2026_thermal_candidate_technologies(thermal_candidate)
                )
            matching_catalogue =
                get(named_by_bucket, (String(subregion), String(technology)), NamedTuple[])
            opening_named_mw = sum(
                row ->
                    _isp2026_thermal_named_active(row, opening_boundary) ?
                    row.capacity_mw : 0.0,
                matching_catalogue;
                init = 0.0,
            )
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
                    opening_named_mw,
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
                core_capacity_mw = _isp_number(
                    table[source_row, fy_columns[financial_year]],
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
                boundary = fy_boundaries[financial_year]
                matching_named = filter(
                    row -> _isp2026_thermal_named_active(row, boundary),
                    matching_catalogue,
                )
                named_fixed_active_exact_mw =
                    sum(row -> row.capacity_mw, matching_named; init = 0.0)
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
                        ) ? row.capacity_mw : 0.0,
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
                        Float64(core_capacity_mw) - named_fixed_active_exact_mw
                    named_fixed_core_accounting_mw = named_fixed_active_exact_mw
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
                residual_mw < -tolerance && throw(
                    ArgumentError(
                        "Negative 2026 ISP ODP thermal residual: scenario $(scenario_id) " *
                        "($(table[source_row, :scenario])), subregion $(repr(subregion)), " *
                        "technology $(repr(technology)), FY $(financial_year), " *
                        "Core $(core_capacity_mw) MW, named/fixed $(named_fixed_core_accounting_mw) MW, " *
                        "residual $(residual_mw) MW at $(_isp_source_row(table, source_row)).",
                    ),
                )
                residual_mw = abs(residual_mw) <= tolerance ? 0.0 : residual_mw
                !candidate_available &&
                    residual_mw > tolerance &&
                    throw(
                        ArgumentError(
                            "Positive 2026 ISP ODP thermal residual has no source-backed " *
                            "New Entrant candidate: scenario $(scenario_id), " *
                            "$(region)/$(subregion)/$(technology), FY $(financial_year), " *
                            "residual $(residual_mw) MW.",
                        ),
                    )
                # These diagnostics are arithmetic reconstruction checks. They are not
                # independent source validation when the corresponding value is defined
                # from the same Core control used in the reconstruction.
                retirement_control_discrepancy_mw =
                    dispatchable_retired_mw === missing ? missing :
                    dispatchable_retired_mw + named_retirement_cumulative_mw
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
                                "2026 ISP ODP thermal $(label) exceeds tolerance for scenario " *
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
                        core_source_row = _thermal_source_row(table, source_row),
                        dispatchable_built_source_row = _thermal_source_row(
                            built_table,
                            built_source_row,
                        ),
                        dispatchable_retired_source_row = _thermal_source_row(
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
    if haskey(_ISP26_THERMAL_EXPECTED_UNIT_MW, technology)
        unit == _ISP26_THERMAL_EXPECTED_UNIT_MW[technology] || throw(
            ArgumentError(
                "2026 ISP thermal candidate properties give $(unit) MW for " *
                "$(repr(technology)); expected the source-native " *
                "$(_ISP26_THERMAL_EXPECTED_UNIT_MW[technology]) MW unit.",
            ),
        )
    end
    ordered = sort(matches; by = row -> String(catalogue[row, :asset_key]))
    candidate_keys = String.(catalogue[ordered, :asset_key])
    return (
        unit_size_mw = unit,
        candidate_keys = candidate_keys,
        asset_keys = join(candidate_keys, "|"),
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
