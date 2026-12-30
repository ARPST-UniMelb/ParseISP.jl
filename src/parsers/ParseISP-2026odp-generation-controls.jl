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
        raw_commissioning = row.commissioning_date
        commissioning =
            raw_commissioning === missing ? nothing :
            raw_commissioning isa DateTime ? raw_commissioning :
            raw_commissioning isa Date ? DateTime(raw_commissioning) :
            throw(
                ArgumentError(
                    "Source isp2026_summary_mapping_named_capacity has non-date " *
                    "`commissioning_date` value $(repr(raw_commissioning)).",
                ),
            )

        retirement =
            get(retirement_dates, (Int(scenario_id), String(row.asset_key)), nothing)
        push!(
            rows,
            (
                asset_key = String(row.asset_key),
                subregion = String(row.subregion),
                core_technology = core_technology,
                capacity_mw = Float64(core_capacity === nothing ? capacity : core_capacity),
                commissioning_date = commissioning,
                retirement_date = retirement,
                source_row = row.source_row,
                capacity_source_row = row.capacity_source_row,
            ),
        )
    end
    return rows
end

_isp2026_thermal_named_active(row, boundary::DateTime) =
    (row.commissioning_date === nothing || row.commissioning_date <= boundary) &&
    (row.retirement_date === nothing || row.retirement_date > boundary)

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
    return year(opening_boundary) < build_year <= year(boundary) ? row.capacity_mw : 0.0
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

"""Index one scenario's Core Built/Retired control rows by `(CDP, Region, Subregion,
Technology)` for thermal technologies; a repeated key raises."""
function _isp2026_gas_control_index(control, scenario_id::Integer, source_label)
    control === nothing && return (nothing, nothing)
    control isa AbstractDict || throw(
        ArgumentError("$(source_label) must be a scenario_id => DataFrame dictionary."),
    )
    haskey(control, Int(scenario_id)) ||
        throw(ArgumentError("$(source_label) has no table for scenario $(scenario_id)."))
    table = control[Int(scenario_id)]
    table isa DataFrame || throw(
        ArgumentError("$(source_label) scenario $(scenario_id) value must be a DataFrame."),
    )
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
    return (table, index)
end

function _isp2026_gas_control_value(table, row_number, financial_year, source_label)
    (table === nothing || row_number === nothing) && return missing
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
    named_mw::Real,
    opening_boundary::DateTime,
    opening_core_mw::Real,
    financial_years::AbstractVector{<:AbstractString},
    built_table,
    built_source_row;
    tolerance_mw::Real,
    context::AbstractString,
)
    gap_mw = Float64(named_mw) - Float64(opening_core_mw)
    gap_mw <= 0 && return (
        opening_named_mw = Float64(named_mw),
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
