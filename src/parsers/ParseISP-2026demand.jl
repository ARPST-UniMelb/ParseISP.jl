"""Source-faithful 2026 ISP demand readers and static Demand normalization."""

function _isp_demand_trace_filename(
    ::Val{2026},
    directory::AbstractString,
    filename::AbstractString,
)
    folder = match(
        r"^demand_([A-Z]+)_(Slower Growth|Step Change|Accelerated Transition)$",
        basename(directory),
    )
    source = match(
        r"^(NSW|QLD|SA|TAS|VIC)_([A-Z]+)(?:_(Area[12]))?_RefYear_(\d{4})_(SLOWER_GROWTH|STEP_CHANGE|ACCELERATED_TRANSITION)_POE(10|50|90)_(OPSO_MODELLING_PVLITE|OPSO_MODELLING|PV_TOT)\.csv$",
        filename,
    )
    (folder === nothing || source === nothing) && return nothing
    state, subregion, area, reference, scenario, poe, component = source.captures
    ref = parse(Int, reference)
    valid =
        subregion == folder.captures[1] &&
        scenario == replace(uppercase(folder.captures[2]), " " => "_") &&
        2011 <= ref <= 2025 &&
        any(
            row -> row.name == subregion && row.nem_region == state,
            ISP26_BUS_CONVENTION,
        ) &&
        (area === nothing || component == "PV_TOT") &&
        (area != "Area2" || subregion in ("MEL", "SNSW", "SNW", "WNV"))
    valid || throw(
        ArgumentError("Inconsistent prepared demand source: $(directory)/$(filename)."),
    )
    return (
        component = String(component),
        area = area === nothing ? missing : String(area),
        reference_year = Int16(ref),
        poe = Int8(parse(Int, poe)),
    )
end

const _ISP26_ROOFTOP_PV_REGIONS = Set(["NSW", "QLD", "SA", "TAS", "VIC", "WEM"])

# Use the NEM market price cap (MPC) as this edition's Demand VOLL convention.
# AEMC lists the 2026–27 cap at $23,200/MWh:
# https://www.aemc.gov.au/news-centre/media-releases/aemc-updates-market-price-cap-2026-27
const _ISP26_DEMAND_VOLL_PER_MWH = 23200.0

# The AER 2025 NEM residential value of customer reliability, $43.06/kWh (AER 2025 VCR annual
# adjustment summary, table `By state/territory in $/kWh - $2025`, PDF p. 2):
# https://www.aer.gov.au/system/files/2025-12/Values%20of%20Customer%20Reliability%202025%20Annual%20Adjustment%20Summary.pdf
const _AER_2025_VCR_PER_MWH = 43060.0

# NOTE: The 2026 IASR gives no price per band. The 2026 PLEXOS models bid the three IASR bands
# per region (`DSP Bid Price`), each at its upper price, and cost Reliability Response at
# 20,300 $/MWh (`VO&M Charge` of `NSW1_DSP` and the other regional generators). As the bands
# match the IASR, ParseISP keeps the three IASR bands and costs each at its upper price.
# NOTE: Costing Reliability Response, and so EV demand reduction, at `_AER_2025_VCR_PER_MWH`
# is a maintainer decision.
# NOTE: The ISP 2024 counterpart costs each band at its lower price.
const ISP26_DSP_PRICE_BANDS = [
    "\$300-\$500" => 500.0,
    "\$500-\$7500" => 7500.0,
    "\$7500+" => 7501.0,
    "Reliability Response" => _AER_2025_VCR_PER_MWH,
]

function _isp2026_demand_scenario_id(scenario, source_id, source_row)
    try
        return isp2026_scenario_id(scenario)
    catch
        throw(
            ArgumentError(
                "Source $(source_id) has an unknown scenario label at source row $(source_row): " *
                "$(repr(scenario)).",
            ),
        )
    end
end

_isp2026_source_location(spec) = "$(spec.workbook)!$(spec.worksheet)!$(spec.cell_range)"

function _isp2026_validate_fy_values(table, fy_names, spec)
    for name in fy_names
        column = Symbol(name)
        converted = Vector{Union{Missing,Float64}}(undef, nrow(table))
        for (row, value) in enumerate(table[!, column])
            if value === missing
                converted[row] = missing
            elseif value isa Real
                converted[row] = Float64(value)
            else
                throw(
                    ArgumentError(
                        "Source $(spec.id) ($(_isp2026_source_location(spec))) has a non-numeric " *
                        "value for `$(name)` at source row $(table.source_row[row]): $(repr(value)).",
                    ),
                )
            end
        end
        table[!, column] = converted
    end
    return table
end

function _isp2026_check_unique_keys(table, key_columns, source_id)
    seen = Set{Tuple}()
    for row in axes(table, 1)
        key = Tuple(table[row, column] for column in key_columns)
        key in seen && throw(
            ArgumentError(
                "Source $(source_id) has a duplicate source key at source row " *
                "$(table.source_row[row]): $(key).",
            ),
        )
        push!(seen, key)
    end
    return table
end

function _isp2026_dsp_section(cells, local_rows, names, first_source_row)
    price_bands = Set(first.(ISP26_DSP_PRICE_BANDS))
    rows = [
        (local_row, source_row) for (local_row, source_row) in
        zip(local_rows, first_source_row:(first_source_row+length(local_rows)-1)) if
        _isp_cell_text(cells[local_row, 2]) in price_bands
    ]
    columns = Pair{String,Any}[
        "source_row"=>last.(rows),
        "scenario_id"=>[
            isp2026_scenario_id(_isp_cell_text(cells[row, 3])) for (row, _) in rows
        ],
    ]
    for (column, name) in enumerate(names)
        values = [cells[row, column] for (row, _) in rows]
        push!(columns, name => column <= 4 ? _isp_cell_text.(values) : Float64.(values))
    end
    return DataFrame(columns)
end

"""Return the 2026 ISP DSP Winter calendar-year label for each Summer financial-year label."""
_isp2026_dsp_winter_labels(financial_years) = [
    string(year(financial_year_bounds(String(label)).end_exclusive)) for
    label in financial_years
]

"""Read the MW price bands of the Summer and Winter sections of `DSP!B9:AI164`, 120 source
records. The percentage-of-peak Reliability Response rows are not read."""
function read_isp2026_dsp(inputs_workbook::ISP2026InputsWorkbook)
    spec = source_spec(:dsp_assumptions, 2026)
    cells = read_xlsx_cells(inputs_workbook, spec)
    names, _ = _isp_exact_header(cells, spec)
    # The Winter section labels its columns by calendar year, the end year of the Summer
    # section's financial year in the same column.
    winter_years = [_isp_cell_text(cells[81, column]) for column = 5:length(names)]
    winter_years == _isp2026_dsp_winter_labels(names[5:end]) || throw(
        ArgumentError(
            "Source $(spec.id) ($(_isp2026_source_location(spec))) has unexpected Winter " *
            "year headers at workbook row 89: $(winter_years).",
        ),
    )
    return vcat(
        _isp2026_dsp_section(cells, 2:76, names, 10),
        _isp2026_dsp_section(cells, 82:156, names, 90),
    )
end

"""Normalize cumulative 2026 ISP DSP Bid Quantity bands to incremental MW availability.
A Winter row's period is the calendar-year label of its column."""
function normalize_isp2026_dsp_availability(table::DataFrame)::DataFrame
    fy_names = names(table)[7:end]
    bands = dsp_der_bands(ISP26_DSP_PRICE_BANDS)
    rows = NamedTuple[]
    for row in eachrow(table)
        band = dsp_band(bands, String(row["Price band"]))
        season = row.Season == "Winter" ? :winter : :summer
        for (financial_year, winter_year) in
            zip(fy_names, _isp2026_dsp_winter_labels(fy_names))
            push!(
                rows,
                (
                    source_row = Int(row.source_row),
                    scenario = Int(row.scenario_id),
                    region = String(row.Region),
                    season = season,
                    band_order = Int(band.output_order),
                    band_key = String(band.band_key),
                    period = season == :winter ? winter_year : String(financial_year),
                    value = Float64(row[financial_year]),
                ),
            )
        end
    end
    result = DataFrame(rows)
    sort!(result, [:scenario, :region, :season, :band_order, :period, :source_row])
    return incremental_dsp_availability(result)
end

function _read_isp2026_rooftop_pv_table(
    inputs_workbook::ISP2026InputsWorkbook,
    spec::XlsxSourceSpec,
)
    cells = read_xlsx_cells(inputs_workbook, spec)
    names, _ = _isp_exact_header(cells, spec)

    data_rows = 2:size(cells, 1)
    n = length(data_rows)
    subregions = [_isp_cell_text(cells[row, 1]) for row in data_rows]
    regions = [_isp_cell_text(cells[row, 2]) for row in data_rows]
    scenarios = [_isp_cell_text(cells[row, 3]) for row in data_rows]
    first_source_row = _isp_cell_range_start_row(spec.cell_range) + 1
    source_rows = collect(first_source_row:(first_source_row+n-1))

    for (index, region) in enumerate(regions)
        region in _ISP26_ROOFTOP_PV_REGIONS || throw(
            ArgumentError(
                "Source $(spec.id) has an unknown region at source row $(source_rows[index]): " *
                "$(repr(region)).",
            ),
        )
    end
    scenario_ids = [
        _isp2026_demand_scenario_id(scenario, spec.id, source_rows[index]) for
        (index, scenario) in enumerate(scenarios)
    ]

    fy_names = names[4:end]
    columns = Pair{Symbol,Any}[
        :source_row=>source_rows,
        :scenario_id=>scenario_ids,
        :Subregion=>subregions,
        :Region=>regions,
        :Scenario=>scenarios,
    ]
    for (offset, name) in enumerate(fy_names)
        push!(columns, Symbol(name) => Any[cells[row, 3+offset] for row in data_rows])
    end
    table = DataFrame(columns; makeunique = false)

    _isp2026_validate_fy_values(table, fy_names, spec)
    _isp2026_check_unique_keys(table, [:Subregion, :Region, :Scenario], spec.id)
    return validate_source_columns(table, spec)
end

"""Read `Rooftop PV!B15:AH63`, the rooftop-PV degraded capacity table (48 records, MW)."""
read_isp2026_rooftop_pv_capacity(inputs_workbook::ISP2026InputsWorkbook) =
    _read_isp2026_rooftop_pv_table(inputs_workbook, source_spec(:rooftop_pv_capacity, 2026))

"""Read `Rooftop PV!B68:AH116`, the rooftop-PV annual energy table (48 records, GWh)."""
read_isp2026_rooftop_pv_energy(inputs_workbook::ISP2026InputsWorkbook) =
    _read_isp2026_rooftop_pv_table(inputs_workbook, source_spec(:rooftop_pv_energy, 2026))

"""Read regional annual data-centre consumption in TWh, keyed by scenario, area, and financial-year start year."""
function read_isp2026_data_centre_forecasts(
    sources::ISP2026InputsWorkbook,
)::Dict{NTuple{3,Int},Float64}
    budgets = Dict{NTuple{3,Int},Float64}()
    for scenario in ISP26_SCENARIOS
        suffix = replace(lowercase(scenario.label), " " => "_")
        spec =
            source_spec(Symbol("data_centre_forecasts_data_centre_demand_", suffix), 2026)
        raw = read_xlsx_cells(sources, spec)
        context = "Source $(spec.id) ($(_isp2026_source_location(spec)))"
        sources[spec.id].title == scenario.label ||
            throw(ArgumentError("$(context) has an unexpected scenario heading."))
        financial_years = _isp_cell_text.(raw[1, 2:end])
        financial_years == _ISP26_FY_2025_2055 ||
            throw(ArgumentError("$(context) has unexpected financial-year headers."))
        regions = _isp_cell_text.(raw[2:end, 1])
        allunique(regions) &&
        Set(regions) == Set(row.nem_region for row in ISP26_BUS_CONVENTION) ||
            throw(ArgumentError("$(context) must contain each NEM region once."))
        first_row = _isp_cell_range_start_row(spec.cell_range)
        for (index, region) in enumerate(regions),
            (column, fy) in enumerate(financial_years)

            value = raw[index+1, column+1]
            value isa Real && isfinite(value) && value >= 0 || throw(
                ArgumentError(
                    "$(context), row $(first_row+index), FY $(fy): invalid energy $(repr(value)).",
                ),
            )
            area = AREA_ID_BY_NAME[Symbol(region)]
            budgets[(scenario.id, area, year(financial_year_bounds(fy).start))] = value
        end
    end
    return budgets
end

"""Split subregional `OPSO_MODELLING_PVLITE` profiles `modelling` with the regional
`EVVPP` and `ICL` traces `regional`. Return `demand`, `OPSO_MODELLING_PVLITE − EVVPP` per
subregion, `evvpp`, the regional `EVVPP` times each subregion's EV energy share, and `icl`,
the regional `ICL` on the region's reference-node Bus only."""
function _isp2026_split_demand_components(
    modelling::DataFrame,
    regional::DataFrame,
    evvpp::NamedTuple,
)::NamedTuple
    hours = Symbol.(_TRACE_PARQUET_COLUMNS[4:end])
    traces = Dict(
        (
            Int(row.scenario_id),
            String(row.subregion),
            String(row.component),
            Date(row.Year, row.Month, row.Day),
        ) => Float64[row[hour] for hour in hours] for row in eachrow(regional)
    )
    demand = copy(modelling)
    load = copy(modelling)
    icl = copy(modelling)
    for (index, row) in enumerate(eachrow(modelling))
        scenario, subregion, date = Int(row.scenario), String(row.subregion), Date(row.date)
        region = evvpp.state[subregion]
        share = evvpp.shares[(scenario, subregion, financial_year_start_year(date))]
        charging = share .* traces[(scenario, region, "EVVPP", date)]
        losses = traces[(scenario, region, "ICL", date)]
        for (hour, column) in enumerate(_NORMALIZED_HALF_HOUR_COLUMNS)
            demand[index, column] = row[column] - charging[hour]
            load[index, column] = charging[hour]
            icl[index, column] = losses[hour]
        end
    end
    is_ref = [evvpp.ref_by_region[evvpp.state[s]] == s for s in String.(icl.subregion)]
    return (demand = demand, evvpp = load, icl = icl[is_ref, :])
end

"""Re-allocate negative half-hourly demand `profiles` within each NEM region, in place.

A negative subregion becomes zero, and the region's positive subregions give up its deficit
in proportion to their demand, so the regional total is unchanged. Throws when a region's
total is negative or the region is incomplete. When anything moved, logs one summary of
half-hours, MWh and minimum MW per region and scenario, labelled by `table`,
`reference_year`, `poe` and `window`, and returns it."""
function _isp2026_reallocate_negative_demand!(
    profiles::DataFrame;
    table::Symbol,
    reference_year::Integer,
    poe::Integer,
    window = nothing,
)::DataFrame
    region_of =
        Dict(String(row.name) => String(row.nem_region) for row in ISP26_BUS_CONVENTION)
    members = Dict{String,Set{String}}()
    for (subregion, region) in region_of
        push!(get!(Set{String}, members, region), subregion)
    end
    groups = Dict{Tuple{Int,Int,String,Date},Vector{Int}}()
    for (index, row) in enumerate(eachrow(profiles))
        region = get(region_of, String(row.subregion)) do
            throw(ArgumentError("2026 ISP demand has unknown subregion $(row.subregion)."))
        end
        key = (Int(row.scenario), Int(row.poe), region, Date(row.date))
        push!(get!(Vector{Int}, groups, key), index)
    end
    totals = Dict{Tuple{String,Int},Tuple{Int,Float64,Float64}}()
    for ((scenario, group_poe, region, date), indices) in groups,
        column in _NORMALIZED_HALF_HOUR_COLUMNS

        values = profiles[indices, column]
        deficit = -sum(v for v in skipmissing(values) if v < 0; init = 0.0)
        deficit > 0 || continue
        label = "$(region), scenario $(scenario), POE $(group_poe), $(date), half-hour $(column)"
        subregions = String.(profiles.subregion[indices])
        allunique(subregions) && Set(subregions) == members[region] || throw(
            ArgumentError(
                "Negative demand in $(label) cannot be re-allocated: the profiles do not " *
                "hold each subregion of $(region) once.",
            ),
        )
        any(ismissing, values) && throw(
            ArgumentError(
                "Negative demand in $(label) cannot be re-allocated: a subregion value is missing.",
            ),
        )
        positive = sum(v for v in values if v > 0; init = 0.0)
        deficit <= positive || throw(
            ArgumentError(
                "Negative demand in $(label) cannot be re-allocated: the regional total " *
                "is $(positive - deficit) MW.",
            ),
        )
        scale = 1 - deficit / positive
        for (index, value) in zip(indices, values)
            # Rounding can leave `value * scale` a hair below zero when the total is zero.
            profiles[index, column] = value < 0 ? 0.0 : max(0.0, value * scale)
        end
        half_hours, mwh, min_mw = get(totals, (region, scenario), (0, 0.0, Inf))
        totals[(region, scenario)] =
            (half_hours + 1, mwh + deficit / 2, min(min_mw, minimum(values)))
    end
    summary = DataFrame(
        region = String[],
        scenario = Int[],
        half_hours = Int[],
        mwh = Float64[],
        min_mw = Float64[],
    )
    for ((region, scenario), (half_hours, mwh, min_mw)) in sort!(collect(totals))
        push!(summary, (region, scenario, half_hours, mwh, min_mw))
    end
    isempty(summary) || @info(
        "2026 ISP negative demand re-allocated within region",
        table,
        reference_year,
        poe,
        window,
        summary,
    )
    return summary
end

"""Return each subregion's EVVPP charging limit (MW) by `(scenario, subregion, financial
year start)` for one reference year."""
function _isp2026_evvpp_lmax(
    root::AbstractString,
    scenarios,
    reference_year::Integer,
    financial_years,
    evvpp::NamedTuple,
)::Dict{Tuple{Int,String,Int},Float64}
    # NOTE: AEMO publishes no charging limit for TOU Dynamic (EVVPP) charging. ParseISP takes
    # the financial-year maximum of the half-hourly trace, the larger of POE10 and POE50, so
    # AEMO's own profiles always fit under it. RefYear 5000 takes each financial year from
    # its source reference year.
    hours = Symbol.(_TRACE_PARQUET_COLUMNS[4:end])
    maxima = Dict{Tuple{Int,Int,Int},Dict{Tuple{String,Int},Float64}}()
    regional_maxima(scenario, source_year, poe) =
        get!(maxima, (scenario, source_year, poe)) do
            peaks = Dict{Tuple{String,Int},Float64}()
            table = read_isp2026_regional_demand_components(
                root,
                scenario;
                reference_year = source_year,
                poe,
            )
            for row in eachrow(table)
                row.component == "EVVPP" || continue
                key = (
                    String(row.subregion),
                    financial_year_start_year(Date(row.Year, row.Month, row.Day)),
                )
                peaks[key] =
                    max(get(peaks, key, 0.0), maximum(Float64(row[hour]) for hour in hours))
            end
            peaks
        end
    result = Dict{Tuple{Int,String,Int},Float64}()
    for ((scenario, subregion, financial_year), share) in evvpp.shares
        scenario in scenarios && financial_year in financial_years || continue
        source_year =
            reference_year == 5000 ?
            _isp_reftrace_selector(2026, Date(financial_year, 7, 1), :reference) :
            reference_year
        region = (evvpp.state[subregion], financial_year)
        result[(scenario, subregion, financial_year)] =
            share *
            maximum(regional_maxima(scenario, source_year, poe)[region] for poe in (10, 50))
    end
    return result
end
