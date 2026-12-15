```@meta
EditURL = "../../../../literate/isp2024/analysis/storage_characteristics.jl"
```

# 2024 ISP: PHES and battery storage characteristics

The source tables identify which storage-duration, efficiency, and build-limit fields are available for battery storage and pumped hydro energy storage (PHES), and which fields are not comparable across the two classes.

## Source fields

| Item | Definition |
|---|---|
| Source | 2024 ISP Inputs and Assumptions workbook |
| Property sheet | `Storage properties` |
| Build-limit sheet | `Build limits - PHES` |
| Battery duration | Energy capacity divided by maximum power where both fields are available |
| Battery efficiency | Workbook round-trip efficiency fields |
| PHES efficiency | Pumping efficiency only, with no separate charge, discharge, or round-trip field; the parser treats it as the round-trip efficiency and uses its square root for charge and for discharge |
| PHES build limits | 8-hour, 24-hour, 48-hour, and named `BOTN - Cethana` columns |

`BOTN - Cethana` is the build limit of one named scheme, not a duration class.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
using DataFrames
using Printf
using XLSX

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP24", "pisp-downloads")

IASR_WORKBOOK = joinpath(download_root, "2024-isp-inputs-and-assumptions-workbook.xlsx")

function trim_sheet(matrix)
    rows = findall(r -> any(!ismissing, view(matrix, r, :)), axes(matrix, 1))
    cols = findall(c -> any(!ismissing, view(matrix, :, c)), axes(matrix, 2))
    (isempty(rows) || isempty(cols)) && return Matrix{Any}(undef, 0, 0)
    return matrix[1:last(rows), 1:last(cols)]
end

source_string(x::Missing) = ""
source_string(x) = string(x)

function numeric_or_missing(x)
    x === missing && return missing
    x isa Real && return Float64(x)
    s = strip(string(x))
    isempty(s) && return missing
    lowercase(s) == "not applicable" && return missing
    m = match(r"^-?[\d,]+\.?\d*", s)
    m === nothing && return missing
    return parse(Float64, replace(m.match, "," => ""))
end

function property_row_lookup(matrix, row_range, property_label)
    for r in row_range
        matrix[r, 2] === property_label && return r
    end
    error("Could not locate property row \"$property_label\"")
end

function battery_properties(storage_matrix)
    tech_cols = 3:7
    unit_col = 8
    property_rows = Dict(
        "Maximum power1" => property_row_lookup(storage_matrix, 5:13, "Maximum power1"),
        "Energy capacity2" =>
            property_row_lookup(storage_matrix, 5:13, "Energy capacity2"),
        "Round trip efficiency (aggregated)3" => property_row_lookup(
            storage_matrix,
            5:13,
            "Round trip efficiency (aggregated)3",
        ),
        "Charge efficiency (utility)" =>
            property_row_lookup(storage_matrix, 5:13, "Charge efficiency (utility)"),
        "Discharge efficiency (utility)" =>
            property_row_lookup(storage_matrix, 5:13, "Discharge efficiency (utility)"),
        "Round trip efficiency (utility)" => property_row_lookup(
            storage_matrix,
            5:13,
            "Round trip efficiency (utility)",
        ),
        "Annual degradation (utility)" =>
            property_row_lookup(storage_matrix, 5:13, "Annual degradation (utility)"),
        "Allowable max state of charge" =>
            property_row_lookup(storage_matrix, 5:13, "Allowable max state of charge"),
        "Allowable min state of charge" =>
            property_row_lookup(storage_matrix, 5:13, "Allowable min state of charge"),
    )

    rows = NamedTuple[]
    for c in tech_cols
        technology = String(storage_matrix[4, c])
        max_power = numeric_or_missing(storage_matrix[property_rows["Maximum power1"], c])
        energy_capacity =
            numeric_or_missing(storage_matrix[property_rows["Energy capacity2"], c])
        duration =
            (max_power === missing || energy_capacity === missing || max_power == 0) ?
            missing : energy_capacity / max_power
        push!(
            rows,
            (
                technology_label = technology,
                maximum_power_source_value = source_string(
                    storage_matrix[property_rows["Maximum power1"], c],
                ),
                maximum_power_units = source_string(
                    storage_matrix[property_rows["Maximum power1"], unit_col],
                ),
                energy_capacity_source_value = source_string(
                    storage_matrix[property_rows["Energy capacity2"], c],
                ),
                energy_capacity_units = source_string(
                    storage_matrix[property_rows["Energy capacity2"], unit_col],
                ),
                duration_hours_from_energy_to_power = duration,
                round_trip_efficiency_aggregated_source_value = source_string(
                    storage_matrix[property_rows["Round trip efficiency (aggregated)3"], c],
                ),
                round_trip_efficiency_aggregated_pct = numeric_or_missing(
                    storage_matrix[property_rows["Round trip efficiency (aggregated)3"], c],
                ),
                charge_efficiency_utility_source_value = source_string(
                    storage_matrix[property_rows["Charge efficiency (utility)"], c],
                ),
                charge_efficiency_utility_pct = numeric_or_missing(
                    storage_matrix[property_rows["Charge efficiency (utility)"], c],
                ),
                discharge_efficiency_utility_source_value = source_string(
                    storage_matrix[property_rows["Discharge efficiency (utility)"], c],
                ),
                discharge_efficiency_utility_pct = numeric_or_missing(
                    storage_matrix[property_rows["Discharge efficiency (utility)"], c],
                ),
                round_trip_efficiency_utility_source_value = source_string(
                    storage_matrix[property_rows["Round trip efficiency (utility)"], c],
                ),
                round_trip_efficiency_utility_pct = numeric_or_missing(
                    storage_matrix[property_rows["Round trip efficiency (utility)"], c],
                ),
                annual_degradation_utility_pct = numeric_or_missing(
                    storage_matrix[property_rows["Annual degradation (utility)"], c],
                ),
                allowable_max_state_of_charge_pct = numeric_or_missing(
                    storage_matrix[property_rows["Allowable max state of charge"], c],
                ),
                allowable_min_state_of_charge_pct = numeric_or_missing(
                    storage_matrix[property_rows["Allowable min state of charge"], c],
                ),
                buildable_capacity_status = "unavailable in general Build limits sheet",
            ),
        )
    end
    return DataFrame(rows)
end

function generation_and_pump_capacity(value)
    value === missing && return (missing, missing)
    value isa Real && return (Float64(value), missing)
    s = string(value)
    gen_match = match(r"([\d,]+\.?\d*)\s*\(generation\)", s)
    pump_match = match(r"([\d,]+\.?\d*)\s*\(pump\)", s)
    if gen_match !== nothing || pump_match !== nothing
        gen =
            gen_match === nothing ? missing :
            parse(Float64, replace(gen_match.captures[1], "," => ""))
        pump =
            pump_match === nothing ? missing :
            parse(Float64, replace(pump_match.captures[1], "," => ""))
        return (gen, pump)
    end
    return (numeric_or_missing(value), missing)
end

function phes_scheme_properties(storage_matrix)
    scheme_cols = 3:10
    installed_row = property_row_lookup(storage_matrix, 24:26, "Installed capacity3")
    storage_row = property_row_lookup(storage_matrix, 24:26, "Storage capacity")
    pumping_row = property_row_lookup(storage_matrix, 24:26, "Pumping efficiency")
    unit_col = 11

    rows = NamedTuple[]
    for c in scheme_cols
        scheme = storage_matrix[23, c]
        scheme === missing && continue
        generation_mw, pump_mw =
            generation_and_pump_capacity(storage_matrix[installed_row, c])
        storage_value = numeric_or_missing(storage_matrix[storage_row, c])
        storage_units = source_string(storage_matrix[storage_row, unit_col])
        duration = lowercase(storage_units) == "hours" ? storage_value : missing
        derivation =
            lowercase(storage_units) == "hours" ?
            "source storage-capacity row is already in hours; no MWh/MW conversion applied" :
            "duration not derived because storage-capacity units are not hours and no compatible energy/power pair is available"
        push!(
            rows,
            (
                scheme_label = String(scheme),
                installed_capacity_source_value = source_string(
                    storage_matrix[installed_row, c],
                ),
                installed_generation_capacity_mw = generation_mw,
                installed_pump_capacity_mw = pump_mw,
                storage_capacity_source_value = source_string(
                    storage_matrix[storage_row, c],
                ),
                storage_capacity_units = storage_units,
                duration_hours = duration,
                duration_derivation_method = derivation,
                pumping_efficiency_source_value = source_string(
                    storage_matrix[pumping_row, c],
                ),
                pumping_efficiency_pct = numeric_or_missing(storage_matrix[pumping_row, c]),
                round_trip_efficiency_status = "unavailable in inspected Storage properties source; Pumping efficiency is not round-trip efficiency",
            ),
        )
    end
    return DataFrame(rows)
end

function phes_build_limits(build_matrix)
    rows = NamedTuple[]
    for r = 10:size(build_matrix, 1)
        name = build_matrix[r, 2]
        name === missing && break
        name == "Notes:" && break
        push!(
            rows,
            (
                name = String(name),
                isp_subregion = source_string(build_matrix[r, 3]),
                region = source_string(build_matrix[r, 4]),
                phes_8hrs_storage_mw = numeric_or_missing(build_matrix[r, 5]),
                phes_24hrs_storage_mw = numeric_or_missing(build_matrix[r, 6]),
                phes_48hrs_storage_mw = numeric_or_missing(build_matrix[r, 7]),
                botn_cethana_mw = numeric_or_missing(build_matrix[r, 8]),
                botn_cethana_category_kind = "named/scheme-specific column, not a duration class",
            ),
        )
    end
    return DataFrame(rows)
end

function comparison_summary(battery_df, phes_df, build_limits_df)
    utility_rte = collect(skipmissing(battery_df.round_trip_efficiency_utility_pct))
    agg_rte = collect(skipmissing(battery_df.round_trip_efficiency_aggregated_pct))
    battery_durations = collect(skipmissing(battery_df.duration_hours_from_energy_to_power))
    phes_durations = collect(skipmissing(phes_df.duration_hours))
    phes_buildable_total =
        sum(coalesce.(build_limits_df.phes_8hrs_storage_mw, 0.0)) +
        sum(coalesce.(build_limits_df.phes_24hrs_storage_mw, 0.0)) +
        sum(coalesce.(build_limits_df.phes_48hrs_storage_mw, 0.0)) +
        sum(coalesce.(build_limits_df.botn_cethana_mw, 0.0))

    rows = [
        (
            storage_class = "Battery storage (utility)",
            source_basis = "Storage properties: Battery properties",
            duration_basis = "Energy capacity divided by Maximum power; technology labels already encode 1hr/2hrs/4hrs/8hrs storage",
            duration_range_hours = @sprintf(
                "%.1f-%.1f",
                minimum(battery_durations[1:4]),
                maximum(battery_durations[1:4])
            ),
            round_trip_efficiency_status = @sprintf(
                "available as Round trip efficiency (utility): %.0f-%.0f%%",
                minimum(utility_rte),
                maximum(utility_rte)
            ),
            pumping_efficiency_status = "not applicable to battery rows",
            buildable_capacity_status = "unavailable: general Build limits has no battery buildable-capacity field",
            headline_note = "Battery characteristics are technology-property assumptions, not regional build limits.",
        ),
        (
            storage_class = "Virtual Power Plants (aggregated ESS)",
            source_basis = "Storage properties: Battery properties",
            duration_basis = "Energy capacity divided by Maximum power for the aggregated ESS row",
            duration_range_hours = @sprintf("%.1f", battery_durations[end]),
            round_trip_efficiency_status = isempty(agg_rte) ? "unavailable" :
                                           @sprintf(
                "available as Round trip efficiency (aggregated): %.0f%%",
                first(agg_rte)
            ),
            pumping_efficiency_status = "not applicable to battery rows",
            buildable_capacity_status = "unavailable: general Build limits has no battery buildable-capacity field",
            headline_note = "The aggregated ESS row has aggregated RTE while utility battery rows have utility RTE.",
        ),
        (
            storage_class = "Pumped Hydro Energy Storage schemes",
            source_basis = "Storage properties: Pumped hydro properties",
            duration_basis = "Storage capacity row is in hours in the inspected source; no MWh/MW conversion applied",
            duration_range_hours = @sprintf(
                "%.1f-%.1f",
                minimum(phes_durations),
                maximum(phes_durations)
            ),
            round_trip_efficiency_status = "unavailable: inspected source gives Pumping efficiency only, not round-trip efficiency",
            pumping_efficiency_status = @sprintf(
                "available as Pumping efficiency: %.0f-%.0f%%",
                minimum(skipmissing(phes_df.pumping_efficiency_pct)),
                maximum(skipmissing(phes_df.pumping_efficiency_pct))
            ),
            buildable_capacity_status = @sprintf(
                "available for PHES only in Build limits - PHES: %.0f MW total across 8hr/24hr/48hr plus BOTN - Cethana",
                phes_buildable_total
            ),
            headline_note = "PHES scheme properties and PHES subregional build limits are separate keyed tables and are not force-joined.",
        ),
        (
            storage_class = "BOTN - Cethana",
            source_basis = "Build limits - PHES",
            duration_basis = "Named/scheme-specific build-limit column; not treated as a duration class",
            duration_range_hours = "not a duration-class column",
            round_trip_efficiency_status = "unavailable in inspected source",
            pumping_efficiency_status = "Cethana has Pumping efficiency in Storage properties, but that is not round-trip efficiency",
            buildable_capacity_status = @sprintf(
                "available as named column: %.0f MW",
                sum(coalesce.(build_limits_df.botn_cethana_mw, 0.0))
            ),
            headline_note = "BOTN - Cethana is retained separately from 8hrs/24hrs/48hrs PHES categories.",
        ),
    ]
    return DataFrame(rows)
end

function phes_concentration(build_limits_df)
    total_8 = sum(coalesce.(build_limits_df.phes_8hrs_storage_mw, 0.0))
    total_24 = sum(coalesce.(build_limits_df.phes_24hrs_storage_mw, 0.0))
    total_48 = sum(coalesce.(build_limits_df.phes_48hrs_storage_mw, 0.0))
    total_botn = sum(coalesce.(build_limits_df.botn_cethana_mw, 0.0))
    grand_total = total_8 + total_24 + total_48 + total_botn

    rows = NamedTuple[]
    for (category, kind, total) in [
        ("8hrs storage", "duration class", total_8),
        ("24hrs storage", "duration class", total_24),
        ("48hrs storage", "duration class", total_48),
        ("BOTN - Cethana", "named/scheme-specific column", total_botn),
    ]
        push!(
            rows,
            (
                concentration_axis = "category",
                label = category,
                region = "",
                isp_subregion = "",
                category_kind = kind,
                phes_8hrs_storage_mw = category == "8hrs storage" ? total : 0.0,
                phes_24hrs_storage_mw = category == "24hrs storage" ? total : 0.0,
                phes_48hrs_storage_mw = category == "48hrs storage" ? total : 0.0,
                botn_cethana_mw = category == "BOTN - Cethana" ? total : 0.0,
                total_phes_build_limit_mw = total,
                share_of_total_phes_build_limit_pct = grand_total == 0 ? missing :
                                                      total / grand_total * 100,
            ),
        )
    end

    for row in eachrow(build_limits_df)
        subtotal =
            coalesce(row.phes_8hrs_storage_mw, 0.0) +
            coalesce(row.phes_24hrs_storage_mw, 0.0) +
            coalesce(row.phes_48hrs_storage_mw, 0.0) +
            coalesce(row.botn_cethana_mw, 0.0)
        push!(
            rows,
            (
                concentration_axis = "isp_subregion",
                label = row.name,
                region = row.region,
                isp_subregion = row.isp_subregion,
                category_kind = "subregional total across duration classes plus named BOTN - Cethana column",
                phes_8hrs_storage_mw = coalesce(row.phes_8hrs_storage_mw, 0.0),
                phes_24hrs_storage_mw = coalesce(row.phes_24hrs_storage_mw, 0.0),
                phes_48hrs_storage_mw = coalesce(row.phes_48hrs_storage_mw, 0.0),
                botn_cethana_mw = coalesce(row.botn_cethana_mw, 0.0),
                total_phes_build_limit_mw = subtotal,
                share_of_total_phes_build_limit_pct = grand_total == 0 ? missing :
                                                      subtotal / grand_total * 100,
            ),
        )
    end
    return sort(
        DataFrame(rows),
        [:concentration_axis, order(:total_phes_build_limit_mw, rev = true), :label],
    )
end
````

```@raw html
</details>
```

## Storage source tables

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
println("Workbook exists: ", isfile(IASR_WORKBOOK))
isfile(IASR_WORKBOOK) || error("IASR workbook not found at $IASR_WORKBOOK")

storage_matrix, phes_limit_matrix = XLSX.openxlsx(IASR_WORKBOOK) do xf
    trim_sheet(xf["Storage properties"][:]), trim_sheet(xf["Build limits - PHES"][:])
end
println("Trimmed \"Storage properties\" sheet shape: ", size(storage_matrix))
println("Trimmed \"Build limits - PHES\" sheet shape: ", size(phes_limit_matrix))
````

```@raw html
</details>
```

````
Workbook exists: true
Trimmed "Storage properties" sheet shape: (31, 11)
Trimmed "Build limits - PHES" sheet shape: (30, 23)

````

## Battery and PHES characteristics

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
battery_df = battery_properties(storage_matrix)
battery_display = DataFrame(
    :Technology => battery_df.technology_label,
    Symbol("Duration (h)") => battery_df.duration_hours_from_energy_to_power,
    Symbol("Round-trip efficiency (%)") => [
        coalesce(utility, aggregated) for (utility, aggregated) in zip(
            battery_df.round_trip_efficiency_utility_pct,
            battery_df.round_trip_efficiency_aggregated_pct,
        )
    ],
    Symbol("Energy capacity (MWh)") => battery_df.energy_capacity_source_value,
    Symbol("Source sheet / field") =>
        fill("Storage properties / Battery properties", nrow(battery_df)),
)
battery_display
````

```@raw html
</details>
```

| Technology | Duration (h) | Round-trip efficiency (%) | Energy capacity (MWh) | Source sheet / field |
|:--|--:|--:|:--|:--|
| Battery storage (1hr storage) | 1.0 | 84.0 | 1 | Storage properties / Battery properties |
| Battery storage (2hrs storage) | 2.0 | 84.0 | 2 | Storage properties / Battery properties |
| Battery storage (4hrs storage) | 4.0 | 85.0 | 4 | Storage properties / Battery properties |
| Battery storage (8hrs storage) | 8.0 | 83.0 | 8 | Storage properties / Battery properties |
| Virtual Power Plants (aggregated ESS)4 | 2.2 | 85.0 | 2.2 | Storage properties / Battery properties |


The workbook gives energy capacity, and duration is energy capacity divided by maximum power.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
phes_scheme_df = phes_scheme_properties(storage_matrix)
phes_scheme_display = DataFrame(
    Symbol("Project / technology") => phes_scheme_df.scheme_label,
    Symbol("Generation capacity (MW)") =>
        phes_scheme_df.installed_generation_capacity_mw,
    Symbol("Pump capacity (MW)") => phes_scheme_df.installed_pump_capacity_mw,
    Symbol("Storage duration (h)") => phes_scheme_df.duration_hours,
    Symbol("Round-trip efficiency") => [
        value === missing ? "Unavailable" : "Unavailable; pumping efficiency $(value)%" for
        value in phes_scheme_df.pumping_efficiency_pct
    ],
    Symbol("Source sheet / field") =>
        fill("Storage properties / Pumped hydro properties", nrow(phes_scheme_df)),
)
phes_scheme_display
````

```@raw html
</details>
```

| Project / technology | Generation capacity (MW) | Pump capacity (MW) | Storage duration (h) | Round-trip efficiency | Source sheet / field |
|:--|--:|--:|--:|:--|:--|
| Snowy 2.01 | 2040.0 | missing | 168.0 | Unavailable; pumping efficiency 76.0% | Storage properties / Pumped hydro properties |
| Lower Tumut2 | missing | missing | missing | Unavailable; pumping efficiency 78.0% | Storage properties / Pumped hydro properties |
| Wivenhoe | 570.0 | missing | 10.0 | Unavailable; pumping efficiency 70.0% | Storage properties / Pumped hydro properties |
| Shoalhaven | 240.0 | missing | 63.5 | Unavailable; pumping efficiency 70.0% | Storage properties / Pumped hydro properties |
| Kidston3 | 250.0 | 325.0 | 6.0 | Unavailable; pumping efficiency 80.0% | Storage properties / Pumped hydro properties |
| Cethana4 | 750.0 | missing | 20.0 | Unavailable; pumping efficiency 76.0% | Storage properties / Pumped hydro properties |
| Borumba4 | 1998.0 | missing | 24.0 | Unavailable; pumping efficiency 76.0% | Storage properties / Pumped hydro properties |
| New Entrant PHES4 | missing | missing | missing | Unavailable; pumping efficiency 76.0% | Storage properties / Pumped hydro properties |


The table shows PHES pumping efficiency as published, not converted to a round-trip value.

## PHES build limits

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
phes_limits_df = phes_build_limits(phes_limit_matrix)
phes_limits_display = select(
    phes_limits_df,
    :name => Symbol("Location"),
    :region => Symbol("Region"),
    :isp_subregion => Symbol("ISP sub-region"),
    :phes_8hrs_storage_mw => Symbol("8-hour limit (MW)"),
    :phes_24hrs_storage_mw => Symbol("24-hour limit (MW)"),
    :phes_48hrs_storage_mw => Symbol("48-hour limit (MW)"),
    :botn_cethana_mw => Symbol("BOTN - Cethana (MW)"),
)
phes_limits_display
````

```@raw html
</details>
```

| Location | Region | ISP sub-region | 8-hour limit (MW) | 24-hour limit (MW) | 48-hour limit (MW) | BOTN - Cethana (MW) |
|:--|:--|:--|--:|--:|--:|--:|
| Northern New South Wales | NSW | NNSW | 1275.0 | 500.0 | 500.0 | 0.0 |
| Central New South Wales | NSW | CNSW | 1750.0 | 235.0 | 83.0 | 0.0 |
| South New South Wales | NSW | SNSW | 2500.0 | 583.0 | 167.0 | 0.0 |
| Sydney, Newcastle, Wollongong | NSW | SNW | 0.0 | 0.0 | 0.0 | 0.0 |
| Northern Queensland | QLD | NQ | 1250.0 | 5278.0 | 111.0 | 0.0 |
| Central Queensland | QLD | CQ | 1000.0 | 0.0 | 89.0 | 0.0 |
| Gladstone Grid | QLD | GG | 0.0 | 0.0 | 0.0 | 0.0 |
| South Queensland | QLD | SQ | 1750.0 | 0.0 | 300.0 | 0.0 |
| Central South Australia | SA | CSA | 698.0 | 200.0 | 0.0 | 0.0 |
| South East South Australia | SA | SESA | 0.0 | 0.0 | 0.0 | 0.0 |
| Tasmania | TAS | TAS | 1625.0 | 1200.0 | 371.0 | 750.0 |
| Victoria | VIC | VIC | 2700.0 | 700.0 | 400.0 | 0.0 |


## Storage-class comparison

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
comparison_df = comparison_summary(battery_df, phes_scheme_df, phes_limits_df)
comparison_display = select(
    comparison_df,
    :storage_class => Symbol("Storage class"),
    :duration_range_hours => Symbol("Duration range (h)"),
    :round_trip_efficiency_status => Symbol("Efficiency evidence"),
    :buildable_capacity_status => Symbol("Build-limit evidence"),
)
comparison_display
````

```@raw html
</details>
```

| Storage class | Duration range (h) | Efficiency evidence | Build-limit evidence |
|:--|:--|:--|:--|
| Battery storage (utility) | 1.0-8.0 | available as Round trip efficiency (utility): 83-85% | unavailable: general Build limits has no battery buildable-capacity field |
| Virtual Power Plants (aggregated ESS) | 2.2 | available as Round trip efficiency (aggregated): 85% | unavailable: general Build limits has no battery buildable-capacity field |
| Pumped Hydro Energy Storage schemes | 6.0-168.0 | unavailable: inspected source gives Pumping efficiency only, not round-trip efficiency | available for PHES only in Build limits - PHES: 26015 MW total across 8hr/24hr/48hr plus BOTN - Cethana |
| BOTN - Cethana | not a duration-class column | unavailable in inspected source | available as named column: 750 MW |


## PHES concentration

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
concentration_df = phes_concentration(phes_limits_df)
concentration_display = select(
    first(concentration_df, min(10, nrow(concentration_df))),
    :concentration_axis => Symbol("Grouping"),
    :label => Symbol("Category or sub-region"),
    :total_phes_build_limit_mw => Symbol("PHES build limit (MW)"),
    :share_of_total_phes_build_limit_pct => Symbol("Share of total (%)"),
)
concentration_display
````

```@raw html
</details>
```

| Grouping | Category or sub-region | PHES build limit (MW) | Share of total (%) |
|:--|:--|--:|--:|
| category | 8hrs storage | 14548.0 | 55.9216 |
| category | 24hrs storage | 8696.0 | 33.4269 |
| category | 48hrs storage | 2021.0 | 7.7686 |
| category | BOTN - Cethana | 750.0 | 2.88295 |
| isp_subregion | Northern Queensland | 6639.0 | 25.5199 |
| isp_subregion | Tasmania | 3946.0 | 15.1682 |
| isp_subregion | Victoria | 3800.0 | 14.607 |
| isp_subregion | South New South Wales | 3250.0 | 12.4928 |
| isp_subregion | Northern New South Wales | 2275.0 | 8.74495 |
| isp_subregion | Central New South Wales | 2068.0 | 7.94926 |


## Summary metrics

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
total_phes_build_limit =
    sum(coalesce.(phes_limits_df.phes_8hrs_storage_mw, 0.0)) +
    sum(coalesce.(phes_limits_df.phes_24hrs_storage_mw, 0.0)) +
    sum(coalesce.(phes_limits_df.phes_48hrs_storage_mw, 0.0)) +
    sum(coalesce.(phes_limits_df.botn_cethana_mw, 0.0))
category_rows = filter(:concentration_axis => ==("category"), concentration_df)
subregion_rows = filter(:concentration_axis => ==("isp_subregion"), concentration_df)
top_category = first(category_rows)
top_subregion = first(subregion_rows)

@printf(
    "Battery rows: %d; PHES scheme rows: %d; PHES build-limit rows: %d\n",
    nrow(battery_df),
    nrow(phes_scheme_df),
    nrow(phes_limits_df)
)
@printf("Total PHES build limit: %.0f MW\n", total_phes_build_limit)
@printf(
    "Largest PHES category: %s (%.0f MW, %.1f%% of total)\n",
    top_category.label,
    top_category.total_phes_build_limit_mw,
    top_category.share_of_total_phes_build_limit_pct
)
@printf(
    "Largest PHES ISP sub-region: %s/%s (%.0f MW, %.1f%% of total)\n",
    top_subregion.region,
    top_subregion.isp_subregion,
    top_subregion.total_phes_build_limit_mw,
    top_subregion.share_of_total_phes_build_limit_pct
)
println(
    "PHES round-trip efficiency: unavailable in inspected source; pumping efficiency is reported separately.",
)
println("Battery buildable capacity: unavailable in general Build limits; not fabricated.")

DataFrame(
    Metric = [
        "Battery rows",
        "PHES scheme rows",
        "PHES build-limit rows",
        "Total PHES build limit (MW)",
        "Largest category",
        "Largest ISP sub-region",
    ],
    Value = Any[
        nrow(battery_df),
        nrow(phes_scheme_df),
        nrow(phes_limits_df),
        total_phes_build_limit,
        top_category.label,
        "$(top_subregion.region)/$(top_subregion.isp_subregion)",
    ],
)
````

```@raw html
</details>
```

| Metric | Value |
|:--|:--|
| Battery rows | 5 |
| PHES scheme rows | 8 |
| PHES build-limit rows | 12 |
| Total PHES build limit (MW) | 26015.0 |
| Largest category | 8hrs storage |
| Largest ISP sub-region | QLD/NQ |


## Findings

- Utility batteries span `1-8` hours with round-trip efficiencies of `83-85%`.
- PHES schemes span `6-168` hours, and the workbook gives only their pumping efficiency.
- The PHES build limits total `26,015 MW`, of which the 8-hour class is `14,548 MW` or `55.9%`, and Northern Queensland has the largest subregional total at `6,639 MW` or `25.5%`.

Battery properties, PHES scheme properties, and PHES build limits are separate tables, so compare them only through fields that the workbook gives on a common basis.
A study that needs a common assumption, such as a PHES round-trip efficiency, states it as its own assumption.

## Limitations

- The build-limit table on this page has no battery build limit, and this page infers none.
- A duration-class build limit is not one scheme's energy capacity or a feasible project pipeline.
