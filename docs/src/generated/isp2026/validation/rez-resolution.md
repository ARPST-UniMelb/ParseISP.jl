```@meta
EditURL = "../../../../literate/isp2026/validation/rez_resolution.jl"
```

# 2026 ISP: REZ resolution and merging to subregions

Building the 2026 ISP dataset with `spatial_resolution = :rez` writes `pisp-datasets-rez` beside `pisp-datasets`.
Utility-scale solar, wind, and split New Entrant storage keep their subregion Bus while expanding into station and renewable energy zone (REZ) rows that carry `id_rez`.
After external models modify those finer traces (for example, per-station or per-REZ derating), `merge_rez_to_subregion` aggregates the static and schedule tables back to the 15-node `:subregion` layout.

The tables below compare the 2030 `ref2017` schedules in `pisp-datasets-rez` against `pisp-datasets`, run `merge_rez_to_subregion` into `pisp-datasets-rez-merged`, and compare every static table and every POE10-coverage schedule table against `pisp-datasets`. `pisp-datasets-rez` is built for Step Change and POE10; `pisp-datasets` also carries the other two scenarios and five POE50/POE90 demand and EVVPP schedules. Static tables cover every scenario in both datasets.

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
YEAR = 2030
schedule_tag = "schedule-$(YEAR)"
SCENARIO = ParseISP.isp2026_scenario_id("Step Change")
SAMPLE_DAY = Date(YEAR, 1, 15)

isdir(dataset_root) || error(
    "2026 ISP standard dataset root does not exist: $(dataset_root). Build one with " *
    "build_ISP26_datasets.",
)
isdir(REZ_ROOT) || error(
    "2026 ISP REZ dataset root does not exist: $(REZ_ROOT). Build one with " *
    "build_ISP26_datasets(; spatial_resolution = :rez).",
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

In `pisp-datasets-rez`, each subregion's `LSPV_<bus>` and `WIND_<bus>` aggregate expands into named stations, one row per REZ outlook target, and the original subregion row carrying the remaining non-REZ bus capacity.
A built station carries its IASR nameplate as static `capacity` and `pmax`, and a station not yet built carries `0.0`; REZ target rows and the subregion remainder carry `0.0` statically and place all time-varying availability in `Generator_pmax_sched.csv` and `Generator_capacity_sched.csv`.
Every row has static `n = 1`, because these rows grow in MW through their schedules, not in unit count.

The table below groups North Queensland (`NQ`) utility-scale solar and wind rows in `pisp-datasets-rez` by row role and compares their static capacity and total Step Change energy on `2030-01-15` against the single `LSPV_NQ` and `WIND_NQ` rows in `pisp-datasets`.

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
                "2030-01-15 energy (MWh)",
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

| Technology | Group | Rows | Static `n` | Static capacity (MW) | 2030-01-15 energy (MWh) |
|:--|:--|--:|:--|--:|--:|
| Utility-scale solar | Named stations | 16 | 1 | 1048.4 | 8307.86 |
| Utility-scale solar | REZ targets | 4 | 1 | 0.0 | 870.08 |
| Utility-scale solar | Bus remainder (LSPV_NQ) | 1 | 1 | 0.0 | 0.0 |
| Utility-scale solar | Standard row (LSPV_NQ) | 1 | 1 | 1048.4 | 9177.94 |
| Wind | Named stations | 4 | 1 | 380.7 | 1778.76 |
| Wind | REZ targets | 4 | 1 | 0.0 | 0.0 |
| Wind | Bus remainder (WIND_NQ) | 1 | 1 | 0.0 | 0.0 |
| Wind | Standard row (WIND_NQ) | 1 | 1 | 380.7 | 1778.76 |


## Split New Entrant storage and `id_rez`

New Entrant utility storage parents (`STORAGE_<family>_<hours>H_<bus>`) whose REZ share is identified by Core `Large-scale storage` split that share into `STORAGE_<family>_<hours>H_<REZ>` child rows and keep the bus balance on the parent row.
All New Entrant storage rows carry `0.0` in static `capacity`, `pmax`, `lmax`, `emax`, and `emax_nom`, so their capacity lives in schedules and both static and schedule values add cleanly.
`Generator.id_rez` and `ESS.id_rez` appear only in `:rez` output, while `Electrolyser.csv` already carries `id_rez` in both resolutions.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
snw_parent = only(filter(:name => ==("STORAGE_BESS_8H_SNW"), rez_ess))
snw_child = only(filter(:name => ==("STORAGE_BESS_8H_N9b"), rez_ess))
snw_std = only(filter(:name => ==("STORAGE_BESS_8H_SNW"), std_ess))

std_epmax = ParseISP.read_table(std_sched_dir, "ESS_pmax_sched")
rez_epmax = ParseISP.read_table(rez_sched_dir, "ESS_pmax_sched")

at_start(df, id) = only(
    filter(
        r -> r.id_ess == id && r.scenario == SCENARIO && r.date == DateTime(YEAR, 1, 1),
        df,
    ),
).value
bus_mw = at_start(rez_epmax, snw_parent.id_ess)
rez_mw = at_start(rez_epmax, snw_child.id_ess)
std_mw = at_start(std_epmax, snw_std.id_ess)

(
    frame -> rename(
        frame,
        Pair.(
            names(frame),
            [
                "Scenario",
                "STORAGE_BESS_8H_SNW (MW)",
                "STORAGE_BESS_8H_N9b (MW)",
                "Standard parent (MW)",
            ],
        ),
    )
)(
    DataFrame(
        scenario = [ParseISP.isp2026_scenario_label(SCENARIO)],
        bus_row = [round(bus_mw; digits = 4)],
        n9b_row = [round(rez_mw; digits = 4)],
        standard = [round(std_mw; digits = 4)],
    ),
)
````

```@raw html
</details>
```

| Scenario | STORAGE_BESS_8H_SNW (MW) | STORAGE_BESS_8H_N9b (MW) | Standard parent (MW) |
|:--|--:|--:|--:|
| Step Change | 0.0 | 0.0 | 0.0 |


## Merging REZ datasets back to subregions

Calling `merge_rez_to_subregion` on `pisp-datasets-rez` for `reftrace = [2017]` and `schedules = [2030]` writes a merged 15-node dataset to `pisp-datasets-rez-merged`.
When the REZ traces are unmodified, every static table and the Step Change rows of every POE10-coverage schedule table in `pisp-datasets-rez-merged` match `pisp-datasets`: split `Generator` and `ESS` tables recover the standard IDs and columns (without `id_rez`), non-split static files are copied byte-for-byte, and non-split schedules match apart from their row numbers.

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
| Schedule (2030) | Generator_pmax_sched | 789606 | 789606 | 0.0 |
| Schedule (2030) | Generator_capacity_sched | 363 | 363 | 1.81899e-12 |
| Schedule (2030) | ESS_pmax_sched | 468 | 468 | 0.0 |
| Schedule (2030) | ESS_lmax_sched | 227 | 227 | 0.0 |
| Schedule (2030) | ESS_emax_sched | 227 | 227 | 0.0 |
| Schedule (2030) | ESS_capacity_sched | 197 | 197 | 0.0 |
| Schedule (unchanged) | 21 non-split POE10 tables | 21 | 21 | 0.0 |
