```@meta
EditURL = "../../../../literate/isp2024/analysis/rez_resource_versus_connection_cost.jl"
```

# 2024 ISP: REZ resource potential versus connection cost

Workbook-derived REZ resource limits are compared with first-listed augmentation costs to test whether the two source dimensions move together.

## Source tables and join

| Item | Definition |
|---|---|
| Resource measure | `total_resource_limit_mw` from `Build limits` |
| Cost measure | `expected_cost_million` for the first-listed standalone option in `REZ Augmentations Options` |
| Join key | REZ identifier and name |
| Relationship metric | Pearson correlation across positive-resource joined rows |
| Screening ratio | Expected cost in million dollars divided by resource limit in MW |
| Exclusion | Genuine zero-resource rows remain in evidence but are excluded from finite ratios and correlation |

Both sheets are in the 2024 ISP Inputs and Assumptions workbook; `Renewable Energy Zones` and `REZ Costs forecast` have no resource limit or option cost.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
using DataFrames
using XLSX
using Printf
using Statistics

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP24", "pisp-downloads")

IASR_WORKBOOK = joinpath(download_root, "2024-isp-inputs-and-assumptions-workbook.xlsx")

function trim_sheet(matrix)
    rows = findall(r -> any(!ismissing, view(matrix, r, :)), axes(matrix, 1))
    cols = findall(c -> any(!ismissing, view(matrix, :, c)), axes(matrix, 2))
    (isempty(rows) || isempty(cols)) && return Matrix{Any}(undef, 0, 0)
    return matrix[1:last(rows), 1:last(cols)]
end

as_float(x::Missing) = missing
as_float(x::Real) = Float64(x)
````

```@raw html
</details>
```

Some `Build limits` cells contain text: `-` means no value, consistent with the sheet's dash convention elsewhere; `5696 (Note 14)` gives N11's offshore-floating modelled limit plus an inline footnote reference.
Note 14 (row 65) says the values are as modelled, and that the recently declared area would give 0 MW fixed and 4,452 MW floating capacity. This page keeps the modelled `5696 MW`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
function as_float(x::AbstractString)
    stripped = strip(x)
    stripped == "-" && return missing
    m = match(r"^-?[\d,]+\.?\d*", stripped)
    m === nothing && return missing
    return parse(Float64, replace(m.match, "," => ""))
end
````

```@raw html
</details>
```

`Build limits` uses a two-row merged header: row 6 has group labels and row 7 has wind sub-labels.
REZ data run from row 8 to the row before `Notes`. Onshore-wind REZs fill High and Medium MW and leave Offshore blank, and the offshore-only S10 and T4 do the reverse.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
function load_rez_resource_limits(matrix)
    rows = NamedTuple[]
    nrows = size(matrix, 1)
    for r = 8:nrows
        rez_id = matrix[r, 2]
        rez_id === missing && break  # "Notes" section starts once REZ ID runs out
        rez_id == "Notes" && break
        push!(
            rows,
            (
                rez_id = String(rez_id),
                rez_name = matrix[r, 3] === missing ? missing : String(matrix[r, 3]),
                region = matrix[r, 4] === missing ? missing : String(matrix[r, 4]),
                wind_high_mw = as_float(matrix[r, 7]),
                wind_medium_mw = as_float(matrix[r, 8]),
                wind_offshore_fixed_mw = as_float(matrix[r, 9]),
                wind_offshore_floating_mw = as_float(matrix[r, 10]),
                solar_mw = as_float(matrix[r, 11]),
            ),
        )
    end
    df = DataFrame(rows)
    # A single wind-resource figure per REZ: onshore REZs use the more permissive of the two onshore land-use assumptions (Medium, always >= High in this sheet); the two offshore-only REZs (S10, T4) have High/Medium at 0 and carry their resource in the offshore columns instead, so those are added in (they are mutually exclusive with onshore in every row observed).
    df.wind_resource_mw = [
        coalesce(row.wind_medium_mw, 0.0) +
        coalesce(row.wind_offshore_fixed_mw, 0.0) +
        coalesce(row.wind_offshore_floating_mw, 0.0) for row in eachrow(df)
    ]
    df.total_resource_limit_mw =
        df.wind_resource_mw .+ [coalesce(v, 0.0) for v in df.solar_mw]
    return df
end
````

```@raw html
</details>
```

`REZ Augmentations Options` interleaves bare region subheaders, such as `QLD`, with REZ blocks.
A data row has a non-missing Option column (6). REZ ID and name appear only on the first option row and must be forward-filled to later options; for example, Q1 `Option 2` has no ID or name of its own.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
function load_rez_augmentation_options(matrix)
    rows = NamedTuple[]
    nrows = size(matrix, 1)
    current_id = missing
    current_name = missing
    for r = 12:nrows
        option = matrix[r, 4]
        option === missing && continue  # region sub-header or blank row
        option == "Option" && continue  # the header row repeats before every region block
        if matrix[r, 2] !== missing
            current_id = String(matrix[r, 2])
            current_name = matrix[r, 3] === missing ? missing : String(matrix[r, 3])
        end
        current_id === missing && continue
        push!(
            rows,
            (
                rez_id = current_id,
                rez_name = current_name,
                option = String(option),
                additional_capacity_mw = as_float(matrix[r, 6]),
                expected_cost_million = as_float(matrix[r, 7]),
                dollar_million_per_mw = as_float(matrix[r, 10]),
            ),
        )
    end
    return DataFrame(rows)
end
````

```@raw html
</details>
```

The first-listed option in sheet order, usually `Option 1`, is used as the representative augmentation for each REZ.
A REZ is excluded when that option has no numeric capacity or cost. Most exclusions are cross-references such as `See NQ-CQ subregional augmentations`; some `Option 1` rows also have blank or non-numeric capacity/cost cells.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
function primary_option_per_rez(augmentation_options)
    rows = NamedTuple[]
    excluded = NamedTuple[]
    for key_df in groupby(augmentation_options, :rez_id)
        first_row = first(key_df)
        if first_row.additional_capacity_mw === missing ||
           first_row.expected_cost_million === missing
            push!(
                excluded,
                (
                    rez_id = first_row.rez_id,
                    rez_name = first_row.rez_name,
                    option = first_row.option,
                ),
            )
            continue
        end
        push!(
            rows,
            (
                rez_id = first_row.rez_id,
                rez_name = first_row.rez_name,
                primary_option = first_row.option,
                additional_capacity_mw = first_row.additional_capacity_mw,
                expected_cost_million = first_row.expected_cost_million,
                dollar_million_per_mw = first_row.dollar_million_per_mw,
            ),
        )
    end
    return DataFrame(rows), DataFrame(excluded)
end

function pearson_correlation(x, y)
    n = length(x)
    mx, my = mean(x), mean(y)
    cov_xy = sum((x .- mx) .* (y .- my)) / (n - 1)
    sx, sy = std(x), std(y)
    return cov_xy / (sx * sy)
end

function rounded_columns(frame, columns; digits = 3)
    copy_frame = copy(frame)
    for column in columns
        copy_frame[!, column] = round.(copy_frame[!, column]; digits = digits)
    end
    return copy_frame
end
````

```@raw html
</details>
```

## Source tables

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
println("Workbook exists: ", isfile(IASR_WORKBOOK))
isfile(IASR_WORKBOOK) || error("IASR workbook not found at $IASR_WORKBOOK")

resource_matrix, augmentation_matrix = XLSX.openxlsx(IASR_WORKBOOK) do xf
    trim_sheet(xf["Build limits"][:]), trim_sheet(xf["REZ Augmentations Options"][:])
end
````

```@raw html
</details>
```

````
Workbook exists: true

````

## Resource potential and augmentation options

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
resource_limits = load_rez_resource_limits(resource_matrix)
println("REZ resource-limit rows (Build limits sheet): ", nrow(resource_limits))
resource_display = select(
    first(resource_limits, 8),
    :rez_id => Symbol("REZ ID"),
    :rez_name => Symbol("REZ name"),
    :region => Symbol("Region"),
    :wind_resource_mw => Symbol("Wind resource limit (MW)"),
    :solar_mw => Symbol("Solar resource limit (MW)"),
    :total_resource_limit_mw => Symbol("Total resource limit (MW)"),
)
resource_display
````

```@raw html
</details>
```

| REZ ID | REZ name | Region | Wind resource limit (MW) | Solar resource limit (MW) | Total resource limit (MW) |
|:--|:--|:--|--:|--:|--:|
| Q1 | Far North QLD | QLD | 1710.0 | 1100.0 | 2810.0 |
| Q2 | North Qld Clean Energy Hub | QLD | 13900.0 | 8000.0 | 21900.0 |
| Q3 | Northern Qld | QLD | 0.0 | 3400.0 | 3400.0 |
| Q4 | Isaac | QLD | 2800.0 | 6900.0 | 9700.0 |
| Q5 | Barcaldine | QLD | 2900.0 | 8000.0 | 10900.0 |
| Q6 | Fitzroy | QLD | 2600.0 | 7533.0 | 10133.0 |
| Q7 | Wide Bay | QLD | 800.0 | 2200.0 | 3000.0 |
| Q8 | Darling Downs | QLD | 4200.0 | 6992.0 | 11192.0 |


```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
augmentation_options = load_rez_augmentation_options(augmentation_matrix)
println(
    "REZ augmentation-option rows (REZ Augmentations Options sheet): ",
    nrow(augmentation_options),
)
augmentation_display = select(
    first(augmentation_options, 8),
    :rez_id => Symbol("REZ ID"),
    :rez_name => Symbol("REZ name"),
    :option => Symbol("Option"),
    :additional_capacity_mw => Symbol("Additional capacity (MW)"),
    :expected_cost_million => Symbol("Expected cost (\$ million)"),
    :dollar_million_per_mw => Symbol("Source cost ratio (\$ million/MW)"),
)
augmentation_display
````

```@raw html
</details>
```

| REZ ID | REZ name | Option | Additional capacity (MW) | Expected cost (\$ million) | Source cost ratio (\$ million/MW) |
|:--|:--|:--|--:|--:|--:|
| Q1 | Far North QLD | Option 1 | 1290.0 | 1836.0 | 1.42326 |
| Q1 | Far North QLD | Option 2 | 1290.0 | 2780.0 | 2.15504 |
| Q2 | North Qld Clean Energy Hub | CopperString | 1500.0 | missing | missing |
| Q2 | North Qld Clean Energy Hub | Option 1 | 500.0 | 651.0 | 0.434 |
| Q2 | North Qld Clean Energy Hub | Option 2 | 1000.0 | 0.0 | 0.0 |
| Q3 | Northern Qld | See NQ-CQ subregional augmentations | missing | missing | missing |
| Q4 | Isaac | See NQ2 group constraint augmentations | missing | missing | missing |
| Q5 | Barcaldine | Option 1 | 500.0 | 1068.0 | 0.791111 |


## Join definition

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
primary_options, excluded = primary_option_per_rez(augmentation_options)
println("REZs with a usable primary (first-listed) option: ", nrow(primary_options))
println(
    "REZs excluded (first-listed option has no standalone numeric capacity/cost -- a cross-reference to a shared augmentation, or a named option with blank/non-numeric figures): ",
    nrow(excluded),
)
rename(excluded, ["REZ ID", "REZ name", "First-listed option"])
````

```@raw html
</details>
```

| REZ ID | REZ name | First-listed option |
|:--|:--|:--|
| Q2 | North Qld Clean Energy Hub | CopperString |
| Q3 | Northern Qld | See NQ-CQ subregional augmentations |
| Q4 | Isaac | See NQ2 group constraint augmentations |
| Q6 | Fitzroy | See CQ-GG subregional augmentations |
| Q7 | Wide Bay | See SQ1 group constraint augmentations |
| Q8 | Darling Downs | See SWQLD1 Transmission Limit constraint augmentations |
| N3 | Central-West Orana | Central West Orana REZ transmission link |
| N6 | Wagga Wagga | Option 1 |
| N7 | Tumut | Option 1 |
| N10 | Hunter Coast | Option 1 |
| S1 | South East SA | See S1-TBMO transmission limit constraint augmentation and VIC-SESA and SESA-SA sub-regional augmentations |
| S3 | Mid-North SA | See MN1 group constraint augmentations |
| S5 | Northern SA | See NSA1 group constraint augmentations |
| S10 | South East SA Coast | See VIC-SESA and SESA-SA sub-regional augmentations |
| V3 | Western Victoria | See V3-EAST secondary transmission limit constraint augmentations |
| V4 | South West Victoria | See SWV1 group constraint augmentations |
| V5 | Gippsland | See SEVIC1 transmission limit constraint augmentations |
| V8 | Southern Ocean | See SWV1 group constraint augmentations |
| SWV1 | Group Constraint - South West Victoria | Option 1 |


```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
joined = innerjoin(resource_limits, primary_options, on = [:rez_id, :rez_name])
joined_row_count = nrow(joined)
println("Joined REZs (resource limit + primary augmentation option): ", joined_row_count)
joined_display = select(
    first(joined, 8),
    :rez_id => Symbol("REZ ID"),
    :rez_name => Symbol("REZ name"),
    :total_resource_limit_mw => Symbol("Total resource limit (MW)"),
    :primary_option => Symbol("Primary option"),
    :additional_capacity_mw => Symbol("Additional capacity (MW)"),
    :expected_cost_million => Symbol("Expected cost (\$ million)"),
)
joined_display
````

```@raw html
</details>
```

| REZ ID | REZ name | Total resource limit (MW) | Primary option | Additional capacity (MW) | Expected cost (\$ million) |
|:--|:--|--:|:--|--:|--:|
| Q1 | Far North QLD | 2810.0 | Option 1 | 1290.0 | 1836.0 |
| Q5 | Barcaldine | 10900.0 | Option 1 | 500.0 | 1068.0 |
| Q9 | Banana | 8600.0 | Option 1 | 3000.0 | 1078.0 |
| N2 | New England | 8585.0 | Option 1 | 1000.0 | 370.0 |
| N4 | Broken Hill | 11800.0 | Option 1 | 1750.0 | 5098.0 |
| N5 | South West NSW | 5156.0 | Option 1 | 2500.0 | 1418.0 |
| N8 | Cooma-Monaro | 200.0 | Option 1 | 150.0 | 202.0 |
| N9 | Hunter-Central Coast | 1516.0 | Option 1 | 950.0 | 307.0 |


## Derived comparison

N12 (Illawarra) has a `0 MW` total resource limit, because its wind and solar limits are both 0.
It stays in the join, shown separately, and is left out of the correlation and the cost-per-MW ranking, where its ratio is undefined.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
zero_resource_rez = filter(:total_resource_limit_mw => iszero, joined)
zero_resource_exclusion_count = nrow(zero_resource_rez)
joined = filter(:total_resource_limit_mw => (v -> v > 0), joined)
zero_resource_rez[:, [:rez_id, :rez_name, :total_resource_limit_mw, :expected_cost_million]]
````

```@raw html
</details>
```

| rez_id | rez_name | total_resource_limit_mw | expected_cost_million |
|:--|:--|--:|--:|
| N12 | Illawarra | 0.0 | 814.0 |


```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
correlation =
    pearson_correlation(joined.total_resource_limit_mw, joined.expected_cost_million)
correlation_summary = DataFrame(
    method = ["Pearson correlation"],
    coefficient = [correlation],
    usable_row_count = [nrow(joined)],
    zero_resource_exclusion_count = [zero_resource_exclusion_count],
    joined_row_count = [joined_row_count],
    source_column_x = ["total_resource_limit_mw"],
    source_column_y = ["expected_cost_million"],
)
DataFrame(
    Metric = [
        "Pearson correlation",
        "Usable joined rows",
        "Zero-resource exclusions",
        "All joined rows",
    ],
    Value = Any[correlation, nrow(joined), zero_resource_exclusion_count, joined_row_count],
)
````

```@raw html
</details>
```

| Metric | Value |
|:--|--:|
| Pearson correlation | 0.0159535 |
| Usable joined rows | 22 |
| Zero-resource exclusions | 1 |
| All joined rows | 23 |


```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
joined.cost_per_resource_mw = joined.expected_cost_million ./ joined.total_resource_limit_mw
ranking = sort(joined, :cost_per_resource_mw)
ranking = select(
    ranking,
    [
        :rez_id,
        :rez_name,
        :total_resource_limit_mw,
        :expected_cost_million,
        :dollar_million_per_mw,
        :cost_per_resource_mw,
    ],
)
nrow(ranking)
````

```@raw html
</details>
```

````
22
````

Lowest cost per MW of workbook-derived resource potential:

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
first(rounded_columns(ranking, [:cost_per_resource_mw]; digits = 4), 6)
````

```@raw html
</details>
```

| rez_id | rez_name | total_resource_limit_mw | expected_cost_million | dollar_million_per_mw | cost_per_resource_mw |
|:--|:--|--:|--:|--:|--:|
| T4 | North Tasmania Coast | 40550.0 | 206.0 | 0.151471 | 0.0051 |
| V7 | Gippsland Coast | 59996.0 | 684.0 | 0.342 | 0.0114 |
| S8 | Eastern Eyre Peninsula | 6700.0 | 100.0 | 0.333333 | 0.0149 |
| S2 | Riverland | 5000.0 | 100.0 | 0.142857 | 0.02 |
| N2 | New England | 8585.0 | 370.0 | 0.37 | 0.0431 |
| T3 | Central Highlands | 2650.0 | 201.0 | 0.628986 | 0.0758 |


Highest cost per MW of workbook-derived resource potential:

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
last(rounded_columns(ranking, [:cost_per_resource_mw]; digits = 4), 6)
````

```@raw html
</details>
```

| rez_id | rez_name | total_resource_limit_mw | expected_cost_million | dollar_million_per_mw | cost_per_resource_mw |
|:--|:--|--:|--:|--:|--:|
| N5 | South West NSW | 5156.0 | 1418.0 | 0.5672 | 0.275 |
| T1 | North East Tasmania | 1300.0 | 400.0 | 0.5 | 0.3077 |
| N4 | Broken Hill | 11800.0 | 5098.0 | 2.91314 | 0.432 |
| S4 | Yorke Peninsula | 1000.0 | 566.0 | 1.25778 | 0.566 |
| Q1 | Far North QLD | 2810.0 | 1836.0 | 1.42326 | 0.6534 |
| N8 | Cooma-Monaro | 200.0 | 202.0 | 1.34667 | 1.01 |


## Comparison findings

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
coefficient = only(correlation_summary.coefficient)
usable_rows = only(correlation_summary.usable_row_count)
joined_rows = only(correlation_summary.joined_row_count)
zero_exclusions = only(correlation_summary.zero_resource_exclusion_count)
most_cost_efficient = first(ranking)
least_cost_efficient = last(ranking)
largest_expected_cost = ranking[argmax(ranking.expected_cost_million), :]

@printf(
    "Pearson coefficient %.3f from %d usable rows (%d joined rows, %d zero-resource exclusion).\n",
    coefficient,
    usable_rows,
    joined_rows,
    zero_exclusions,
)
@printf(
    "Largest expected cost: %s (%s), \$%.0fM.\n",
    largest_expected_cost.rez_id,
    largest_expected_cost.rez_name,
    largest_expected_cost.expected_cost_million,
)
@printf(
    "Most cost-efficient: %s (%s), %.4f \$M per MW of resource.\n",
    most_cost_efficient.rez_id,
    most_cost_efficient.rez_name,
    most_cost_efficient.cost_per_resource_mw,
)
@printf(
    "Least cost-efficient: %s (%s), %.4f \$M per MW of resource.\n",
    least_cost_efficient.rez_id,
    least_cost_efficient.rez_name,
    least_cost_efficient.cost_per_resource_mw,
)
````

```@raw html
</details>
```

````
Pearson coefficient 0.016 from 22 usable rows (23 joined rows, 1 zero-resource exclusion).
Largest expected cost: N4 (Broken Hill), $5098M.
Most cost-efficient: T4 (North Tasmania Coast), 0.0051 $M per MW of resource.
Least cost-efficient: N8 (Cooma-Monaro), 1.0100 $M per MW of resource.

````

- The Pearson coefficient is `0.016` across the 22 of the 23 joined rows with a positive resource limit, so resource limit and augmentation cost have almost no linear relationship.
- N4 (Broken Hill) has the largest first-listed expected cost at `$5,098M`.
- T4 (North Tasmania Coast) has the lowest cost per MW at about `$0.0051M/MW`, and N8 (Cooma-Monaro) the highest at `$1.0100M/MW`.

Cost per MW is a screening measure of these two fields, not the economic value of developing a REZ, so a study keeps resource potential and augmentation cost as separate inputs unless an economic model combines them.

## Limitations

- The cost is the first-listed standalone option, not a least-cost development path.
- The ratio leaves out energy yield, technology mix, sequencing, network interactions, financing, operating costs, and system benefits.
- Pearson correlation measures only linear association.
