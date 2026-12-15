#src # NOTE: Purpose: Compare the workbook’s capital-cost trajectories for selected renewable and storage technologies.
# # 2024 ISP: IASR build-cost trajectories by technology
#
# The IASR `Build costs` sheet supplies capital-cost trajectories for utility-scale solar, onshore and offshore wind, and battery storage.
#
# ## Workbook source
#
# | Item | Definition |
# |---|---|
# | Source | 2024 ISP Inputs and Assumptions workbook, sheet `Build costs` |
# | Technologies | Large-scale solar PV, onshore wind, fixed/floating offshore wind, and 1/2/4/8-hour batteries |
# | Scenarios | Six GenCost/ISP scenario rows retained from the workbook |
# | Projection range | Financial years 2022-23 to 2053-54 |
# | Cost unit | Workbook build cost in `$/kW` |
# | Comparison metrics | Total percentage change and CAGR-style annualised decline rate |
#
# Pumped hydro and BOTN rows are on [PHES and battery storage characteristics](storage-characteristics.md).

using DataFrames
using XLSX
using Printf
using Statistics

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP24", "pisp-downloads")

IASR_WORKBOOK = joinpath(download_root, "2024-isp-inputs-and-assumptions-workbook.xlsx")
SHEET_NAME = "Build costs"

function trim_sheet(matrix)
    rows = findall(r -> any(!ismissing, view(matrix, r, :)), axes(matrix, 1))
    cols = findall(c -> any(!ismissing, view(matrix, :, c)), axes(matrix, 2))
    (isempty(rows) || isempty(cols)) && return Matrix{Any}(undef, 0, 0)
    return matrix[1:last(rows), 1:last(cols)]
end
nothing #hide

# The keyword match selects Large scale Solar PV for "utility-scale solar", all 3 Wind rows for "onshore/offshore wind", and all 4 battery-duration variants.
# It excludes Solar Thermal (a distinct CSP technology) and pumped-hydro/BOTN rows; the latter belong to the PHES-versus-battery storage page.
TARGET_KEYWORDS = ["solar pv", "wind", "battery storage"]

is_target_technology(tech) = any(kw -> occursin(kw, lowercase(tech)), TARGET_KEYWORDS)
nothing #hide

# The sheet contains one "Build cost by technology (\$/kW)" master table with `Technology`, `Scenario`, and one column per financial year.
# Each of the 19 technologies occupies a 6-row block, one row per scenario; each block repeats the header and ends with a blank separator row.
# The code finds the header by its text, because the GenCost scenario-mapping tables above it have other shapes.
function find_master_header_row(matrix)
    nrows = size(matrix, 1)
    for r = 1:nrows
        if isequal(matrix[r, 2], "Technology") && isequal(matrix[r, 3], "Scenario")
            return r
        end
    end
    error(
        "Could not locate the \"Build cost by technology\" master header row in sheet \"$SHEET_NAME\"",
    )
end

function year_columns(matrix, header_row)
    ncols = size(matrix, 2)
    years = String[]
    col_indices = Int[]
    for c = 4:ncols
        label = matrix[header_row, c]
        label === missing && continue
        push!(years, string(label))
        push!(col_indices, c)
    end
    return years, col_indices
end

function build_cost_long_table(matrix, header_row, years, col_indices)
    rows = NamedTuple[]
    nrows = size(matrix, 1)
    for r = (header_row+1):nrows
        tech = matrix[r, 2]
        scenario = matrix[r, 3]
        (tech === missing || scenario === missing) && continue
        tech == "Technology" && continue  # repeated mini-header before each block
        for (year, c) in zip(years, col_indices)
            value = matrix[r, c]
            push!(
                rows,
                (
                    technology = String(tech),
                    scenario = String(scenario),
                    year = year,
                    cost_dollar_per_kw = value === missing ? missing : Float64(value),
                ),
            )
        end
    end
    return DataFrame(rows)
end
nothing #hide

# Per (technology, scenario), this reports the first and last available projection year and cost, the annualised (CAGR-style) decline rate between them, and the total percentage change.
function decline_summary(long_table)
    rows = NamedTuple[]
    for key_df in groupby(long_table, [:technology, :scenario])
        complete = filter(:cost_dollar_per_kw => !ismissing, key_df)
        nrow(complete) < 2 && continue
        complete = sort(complete, :year)  # "YYYY-YY" financial-year labels sort correctly as strings
        first_row = first(complete)
        last_row = last(complete)
        n_years = nrow(complete) - 1
        first_cost = first_row.cost_dollar_per_kw
        last_cost = last_row.cost_dollar_per_kw
        cagr_pct =
            first_cost > 0 ? ((last_cost / first_cost)^(1 / n_years) - 1) * 100 : missing
        total_pct_change =
            first_cost > 0 ? (last_cost - first_cost) / first_cost * 100 : missing
        push!(
            rows,
            (
                technology = first_row.technology,
                scenario = first_row.scenario,
                first_year = first_row.year,
                last_year = last_row.year,
                first_cost_dollar_per_kw = first_cost,
                last_cost_dollar_per_kw = last_cost,
                annualized_decline_rate_pct = cagr_pct,
                total_pct_change_pct = total_pct_change,
            ),
        )
    end
    return DataFrame(rows)
end
nothing #hide

# ## Build-cost source table

println("Workbook exists: ", isfile(IASR_WORKBOOK))
isfile(IASR_WORKBOOK) || error("IASR workbook not found at $IASR_WORKBOOK")

matrix = XLSX.openxlsx(IASR_WORKBOOK) do xf
    trim_sheet(xf[SHEET_NAME][:])
end
println("Trimmed \"$SHEET_NAME\" sheet shape: ", size(matrix))
nothing #hide

# ## Projection years and technology fields

header_row = find_master_header_row(matrix)
years, col_indices = year_columns(matrix, header_row)
println(
    "Master table header at row $header_row, ",
    length(years),
    " projection years: ",
    first(years),
    " .. ",
    last(years),
)
nothing #hide

# ## Technology comparison
#
# `technology_match` lists the 19 technologies on the sheet, and `is_target_technology` marks the solar, wind, and battery rows this page compares.
# The second table shows the first rows of their costs by scenario and year.

long_table = build_cost_long_table(matrix, header_row, years, col_indices)
all_technologies = unique(long_table.technology)
println(
    "Technologies found (",
    length(all_technologies),
    "): ",
    join(all_technologies, ", "),
)

matched_technologies = filter(is_target_technology, all_technologies)
println(
    "Target (solar/wind/battery) technologies matched (",
    length(matched_technologies),
    "): ",
    join(matched_technologies, ", "),
)

technology_match = DataFrame(
    technology = all_technologies,
    is_target_technology = [is_target_technology(t) ? 1 : 0 for t in all_technologies],
)
technology_match

#-

target_long = filter(:technology => is_target_technology, long_table)
println("Target-technology long-format rows: ", nrow(target_long))
first(target_long, 8)

# ## Cost trajectories

decline = decline_summary(target_long)
decline = sort(decline, :annualized_decline_rate_pct)
decline

# ## Findings
#
# - Every matched technology gets cheaper between its first and last projection year in every scenario.
# - The annualised decline ranges from about `-0.78%/yr` for fixed offshore wind under Current Policies/Progressive Change to about `-4.30%/yr` for eight-hour batteries under Global NZE by 2050/Green Energy Exports, a 5.5-fold range.
# - Large-scale solar declines fastest in the two lower-decarbonisation scenarios, and longer-duration batteries decline fastest in the four higher-decarbonisation scenarios, so the ranking depends on the scenario.
#
# Select build costs with their workbook scenario, and do not apply one decline rate to every technology.
#
# ## Limitations
#
# - The values are workbook input assumptions, not realised project costs.
# - They exclude financing, operating costs, connection costs, and construction constraints, which a study adds as separate components.
# - The annualised rate summarises the first-to-last change, not each year's step.
