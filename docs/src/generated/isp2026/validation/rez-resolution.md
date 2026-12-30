```@meta
EditURL = "../../../../literate/isp2026/validation/rez_resolution.jl"
```

# 2026 ISP: REZ resolution and merging to subregions

Building the 2026 ISP dataset with `spatial_resolution = :rez` writes `pisp-datasets-rez` beside `pisp-datasets`.
Utility-scale solar, wind, and split New Entrant storage keep their subregion bus, with separate rows for station or renewable energy zone (REZ) detail. The `id_rez` column identifies the REZ where applicable.
A study can apply derating by station or REZ, then use `merge_rez_to_subregion` to aggregate its static tables and schedules back to the 15-node `:subregion` layout.

The comparison uses the 2045 `ref2017` schedules. It compares the REZ rows with the standard rows, then compares the merged dataset, `pisp-datasets-rez-merged`, with `pisp-datasets`.
The REZ schedules cover Step Change and POE10. The standard dataset also includes the other two scenarios and five POE50 or POE90 demand and EVVPP schedules, so the comparison uses the shared schedule coverage.
The static tables cover every scenario in both datasets.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
using DataFrames
using Dates
using ParseISP

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
dataset_root = joinpath(working_directory, "data", "ISP26", "pisp-datasets")

REZ_ROOT = joinpath(dirname(dataset_root), "pisp-datasets-rez")
MERGED_ROOT = joinpath(dirname(dataset_root), "pisp-datasets-rez-merged")
REFERENCE = "ref2017"
YEAR = 2045
schedule_tag = "schedule-$(YEAR)"
SCENARIO = ParseISP.isp2026_scenario_id("Step Change")
SAMPLE_DAY = Date(YEAR, 1, 15)

isdir(dataset_root) || error(
    "2026 ISP standard dataset root does not exist: $(dataset_root). Build one with " *
    "build_datasets(ISP26()).",
)
isdir(REZ_ROOT) || error(
    "2026 ISP REZ dataset root does not exist: $(REZ_ROOT). Build one with " *
    "build_datasets(ISP26(); spatial_resolution = :rez).",
)

std_sched_dir = joinpath(dataset_root, "ODP", REFERENCE, schedule_tag)
rez_sched_dir = joinpath(REZ_ROOT, "ODP", REFERENCE, schedule_tag)

bus = ParseISP.read_table(dataset_root, "Bus")
std_gen = ParseISP.read_table(dataset_root, "Generator")
rez_gen = ParseISP.read_table(REZ_ROOT, "Generator")
std_ess = ParseISP.read_table(dataset_root, "ESS")
rez_ess = ParseISP.read_table(REZ_ROOT, "ESS")
electrolyser = ParseISP.read_table(dataset_root, "Electrolyser")
````

```@raw html
</details>
```

## Utility-scale solar and wind on one bus

In `pisp-datasets-rez`, each subregion's `LSPV_<bus>` and `WIND_<bus>` aggregate has rows for named stations, one row per REZ outlook target, and the original subregion row for remaining capacity outside the REZs.
A built station uses its IASR nameplate for static `capacity` and `pmax`. For a station yet to be built, both values are `0.0`.
REZ targets and the subregion remainder have static `capacity` and `pmax` of `0.0`.
`Generator_pmax_sched.csv` gives their available power, and `Generator_capacity_sched.csv` gives their installed capacity.
Every such row has static `n = 1`, since growth changes its scheduled MW.

For North Queensland (`NQ`), the table compares static capacity and the sum of half-hourly available energy on `2045-01-15` in Step Change.
It groups the utility-scale solar and wind rows in `pisp-datasets-rez` and compares them with the single `LSPV_NQ` and `WIND_NQ` rows in `pisp-datasets`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
nq_id = only(filter(:name => ==("NQ"), bus)).id_bus
std_gpmax = ParseISP.read_table(std_sched_dir, "Generator_pmax_sched")
rez_gpmax = ParseISP.read_table(rez_sched_dir, "Generator_pmax_sched")

day_filter(df) =
    filter(row -> Int(row.scenario) == SCENARIO && Date(row.date) == SAMPLE_DAY, df)
std_day = day_filter(std_gpmax)
rez_day = day_filter(rez_gpmax)

nq_rows = NamedTuple[]
for (tech, target_name) in (("Utility-scale solar", "LSPV_NQ"), ("Wind", "WIND_NQ"))
    pieces = filter(row -> row.id_bus == nq_id && row.tech == tech, rez_gen)
    std_row = only(filter(row -> row.id_bus == nq_id && row.tech == tech, std_gen))
    rez_ids = Set(pieces.id_gen)

    piece_day = filter(row -> row.id_gen in rez_ids, rez_day)
    std_row_day = filter(row -> row.id_gen == std_row.id_gen, std_day)

    role_of(row) =
        row.name == target_name ? "Bus remainder ($(target_name))" :
        startswith(row.name, first(split(target_name, '_')) * "_") ? "REZ targets" :
        "Named stations"

    for role in ("Named stations", "REZ targets", "Bus remainder ($(target_name))")
        sub = filter(r -> role_of(r) == role, pieces)
        sub_ids = Set(sub.id_gen)
        energy_mwh =
            0.5 * sum(piece_day.value[in.(piece_day.id_gen, Ref(sub_ids))]; init = 0.0)
        push!(
            nq_rows,
            (
                technology = tech,
                group = role,
                rows = nrow(sub),
                n = join(sort(unique(sub.n)), ", "),
                static_mw = round(sum(sub.capacity; init = 0.0); digits = 2),
                day_mwh = round(energy_mwh; digits = 2),
            ),
        )
    end

    rez_static_sum = sum(pieces.capacity)
    rez_day_mwh = 0.5 * sum(piece_day.value)
    std_day_mwh = 0.5 * sum(std_row_day.value)
    push!(
        nq_rows,
        (
            technology = tech,
            group = "Standard row ($(target_name))",
            rows = 1,
            n = string(std_row.n),
            static_mw = round(std_row.capacity; digits = 2),
            day_mwh = round(std_day_mwh; digits = 2),
        ),
    )
end

(
    frame -> rename(
        frame,
        Pair.(
            names(frame),
            [
                "Technology",
                "Group",
                "Rows",
                "Static `n`",
                "Static capacity (MW)",
                "$(SAMPLE_DAY) energy (MWh)",
            ],
        ),
    )
)(
    DataFrame(nq_rows),
)
````

```@raw html
</details>
```

| Technology | Group | Rows | Static `n` | Static capacity (MW) | 2045-01-15 energy (MWh) |
|:--|:--|--:|:--|--:|--:|
| Utility-scale solar | Named stations | 16 | 1 | 1048.4 | 7041.81 |
| Utility-scale solar | REZ targets | 4 | 1 | 0.0 | 9978.21 |
| Utility-scale solar | Bus remainder (LSPV_NQ) | 1 | 1 | 0.0 | 0.0 |
| Utility-scale solar | Standard row (LSPV_NQ) | 1 | 1 | 1048.4 | 17020.0 |
| Wind | Named stations | 4 | 1 | 380.7 | 1725.3 |
| Wind | REZ targets | 4 | 1 | 0.0 | 7519.17 |
| Wind | Bus remainder (WIND_NQ) | 1 | 1 | 0.0 | 0.0 |
| Wind | Standard row (WIND_NQ) | 1 | 1 | 380.7 | 9244.47 |


## Split New Entrant storage and `id_rez`

The `Large-scale storage` rows on the Core workbook's `REZ Generation Capacity` sheet give total storage power in each REZ.
ParseISP subtracts the MW of named projects and New Entrant storage that can only be built in that REZ.
If any MW remain, exactly one New Entrant storage row with several possible locations must be eligible for that REZ.
ParseISP assigns those MW to `STORAGE_<family>_<hours>H_<REZ>`.
Once ParseISP has allocated the capacity of all eligible REZs, the balance stays on the subregion bus in `STORAGE_<family>_<hours>H_<bus>`.
These rows have static `capacity`, `pmax`, `lmax`, and `emax` of `0.0`. Their capacity comes from the schedules, so the split can be summed in both the static tables and the schedules.
`emax_nom` is `0.0` for batteries and empty for pumped hydro.
`Generator.id_rez` and `ESS.id_rez` appear only in `:rez` output, while `Electrolyser.csv` already includes `id_rez` in both resolutions.

On `2045-01-01`, the scheduled `pmax` of `STORAGE_BESS_8H_CNSW` and its `N9a` child in `pisp-datasets-rez` adds up to the `pmax` of the single storage row in `pisp-datasets`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
cnsw_parent = only(filter(:name => ==("STORAGE_BESS_8H_CNSW"), rez_ess))
cnsw_child = only(filter(:name => ==("STORAGE_BESS_8H_N9a"), rez_ess))
cnsw_std = only(filter(:name => ==("STORAGE_BESS_8H_CNSW"), std_ess))

std_epmax = ParseISP.read_table(std_sched_dir, "ESS_pmax_sched")
rez_epmax = ParseISP.read_table(rez_sched_dir, "ESS_pmax_sched")

at_start(df, id) = only(
    filter(
        r -> r.id_ess == id && r.scenario == SCENARIO && r.date == DateTime(YEAR, 1, 1),
        df,
    ),
).value
bus_mw = at_start(rez_epmax, cnsw_parent.id_ess)
rez_mw = at_start(rez_epmax, cnsw_child.id_ess)
std_mw = at_start(std_epmax, cnsw_std.id_ess)

(
    frame -> rename(
        frame,
        Pair.(
            names(frame),
            [
                "Scenario",
                "STORAGE_BESS_8H_CNSW (MW)",
                "STORAGE_BESS_8H_N9a (MW)",
                "Standard parent (MW)",
            ],
        ),
    )
)(
    DataFrame(
        scenario = [ParseISP.isp2026_scenario_label(SCENARIO)],
        bus_row = [string(round(bus_mw; digits = 4))],
        n9a_row = [string(round(rez_mw; digits = 4))],
        standard = [string(round(std_mw; digits = 4))],
    ),
)
````

```@raw html
</details>
```

| Scenario | STORAGE_BESS_8H_CNSW (MW) | STORAGE_BESS_8H_N9a (MW) | Standard parent (MW) |
|:--|:--|:--|:--|
| Step Change | 0.0004 | 1400.0 | 1400.0004 |


## Merging REZ datasets back to subregions

Calling `merge_rez_to_subregion` on `pisp-datasets-rez` for `reftrace = [2017]` and `schedules = [2045]` writes a merged 15-node dataset to `pisp-datasets-rez-merged`.
The example sets `overwrite = true`, which replaces matching files in that folder.
With unmodified traces, the merged `Generator` and `ESS` tables have the standard IDs and columns, without `id_rez`.
Their values and the Step Change schedules for the split assets agree with the standard dataset to within rounding.
The other static files match byte for byte. The other schedules in the comparison match after excluding row numbers.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
merged_path = merge_rez_to_subregion(
    REZ_ROOT,
    MERGED_ROOT;
    reftrace = [2017],
    schedules = [YEAR],
    overwrite = true,
)

merged_sched_dir = joinpath(MERGED_ROOT, "ODP", REFERENCE, schedule_tag)

is_dataset_table(file) = lowercase(splitext(file)[2]) in (".csv", ".arrow")
std_static_files = sort([f for f in readdir(dataset_root) if is_dataset_table(f)])
merged_static_files = sort([f for f in readdir(MERGED_ROOT) if is_dataset_table(f)])

is_other_poe(file) = occursin(r"_poe(?!10_)\d+_sched\.(csv|arrow)$"i, file)
std_sched_files =
    sort([f for f in readdir(std_sched_dir) if is_dataset_table(f) && !is_other_poe(f)])
merged_sched_files = sort([f for f in readdir(merged_sched_dir) if is_dataset_table(f)])

comparison_rows = NamedTuple[]

for stem in ("Generator", "ESS")
    s_df = ParseISP.read_table(dataset_root, stem)
    m_df = ParseISP.read_table(MERGED_ROOT, stem)
    max_diff = 0.0
    non_float_match = true
    for col in names(s_df)
        sv, mv = s_df[!, col], m_df[!, col]
        if eltype(sv) <: Union{Missing,AbstractFloat}
            for (a, b) in zip(sv, mv)
                ismissing(a) && ismissing(b) && continue
                max_diff = max(max_diff, abs(Float64(a) - Float64(b)))
            end
        else
            non_float_match &= isequal(sv, mv)
        end
    end
    push!(
        comparison_rows,
        (
            layer = "Static",
            table = stem,
            merged_rows = nrow(m_df),
            standard_rows = nrow(s_df),
            max_abs_diff = max_diff,
        ),
    )
end

other_static = [f for f in std_static_files if !(splitext(f)[1] in ("Generator", "ESS"))]
identical_static = count(
    f -> read(joinpath(dataset_root, f)) == read(joinpath(MERGED_ROOT, f)),
    other_static,
)
push!(
    comparison_rows,
    (
        layer = "Static (unchanged)",
        table = "$(length(other_static)) non-split tables",
        merged_rows = identical_static,
        standard_rows = length(other_static),
        max_abs_diff = 0.0,
    ),
)

merged_schedule_stems = (
    ("Generator_pmax_sched", :id_gen),
    ("Generator_capacity_sched", :id_gen),
    ("ESS_pmax_sched", :id_ess),
    ("ESS_lmax_sched", :id_ess),
    ("ESS_emax_sched", :id_ess),
    ("ESS_capacity_sched", :id_ess),
)

step_change(df) = filter(:scenario => ==(SCENARIO), df)

for (stem, id_col) in merged_schedule_stems
    s_df = sort!(
        step_change(ParseISP.read_table(std_sched_dir, stem)),
        [id_col, :scenario, :date],
    )
    m_df = sort!(ParseISP.read_table(merged_sched_dir, stem), [id_col, :scenario, :date])
    max_diff = maximum(abs.(Float64.(s_df.value) .- Float64.(m_df.value)))
    push!(
        comparison_rows,
        (
            layer = "Schedule ($(YEAR))",
            table = stem,
            merged_rows = nrow(m_df),
            standard_rows = nrow(s_df),
            max_abs_diff = max_diff,
        ),
    )
end

split_sched_names = Set(first.(merged_schedule_stems))
other_sched = [f for f in std_sched_files if !(splitext(f)[1] in split_sched_names)]
function same_schedule(file)
    s_df = ParseISP.read_table(std_sched_dir, file)
    m_df = ParseISP.read_table(merged_sched_dir, file)
    :scenario in propertynames(s_df) && (s_df = step_change(s_df))
    return isequal(select(s_df, Not(:id)), select(m_df, Not(:id)))
end
identical_sched = count(same_schedule, other_sched)
push!(
    comparison_rows,
    (
        layer = "Schedule (unchanged)",
        table = "$(length(other_sched)) non-split POE10 tables",
        merged_rows = identical_sched,
        standard_rows = length(other_sched),
        max_abs_diff = 0.0,
    ),
)

(
    frame -> rename(
        frame,
        Pair.(
            names(frame),
            ["Layer", "Table", "Merged rows", "Standard rows", "Max abs difference"],
        ),
    )
)(
    DataFrame(comparison_rows),
)
````

```@raw html
</details>
```

| Layer | Table | Merged rows | Standard rows | Max abs difference |
|:--|:--|--:|--:|--:|
| Static | Generator | 334 | 334 | 9.09495e-13 |
| Static | ESS | 218 | 218 | 0.0 |
| Static (unchanged) | 11 non-split tables | 11 | 11 | 0.0 |
| Schedule (2045) | Generator_pmax_sched | 789130 | 789130 | 3.63798e-12 |
| Schedule (2045) | Generator_capacity_sched | 378 | 378 | 3.63798e-12 |
| Schedule (2045) | ESS_pmax_sched | 511 | 511 | 2.27374e-13 |
| Schedule (2045) | ESS_lmax_sched | 273 | 273 | 1.13687e-13 |
| Schedule (2045) | ESS_emax_sched | 273 | 273 | 8.67362e-19 |
| Schedule (2045) | ESS_capacity_sched | 231 | 231 | 1.13687e-13 |
| Schedule (unchanged) | 21 non-split POE10 tables | 21 | 21 | 0.0 |
