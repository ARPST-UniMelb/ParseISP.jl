#src # NOTE: Purpose: Compare a released solar availability trace with the corresponding built half-hourly generator schedule.
# # 2026 ISP: Solar profile sanity check
#
# A released 2026 ISP utility-scale solar trace and the matching ParseISP `Generator_pmax_sched` output are both never negative and are zero at night.
# The page plots one midsummer day of each.
#
# | Evidence | Role |
# |---|---|
# | `Traces/solar_2017/Bungala_One_SAT_RefYear2017.csv` | Raw AEMO half-hourly solar capacity-factor trace |
# | `Generator.csv` | Installed utility-scale solar capacity (`pmax`) of each `LSPV_<subregion>` row |
# | `ODP/ref2017/schedule-2030/Generator_pmax_sched.csv` | Processed 30-minute utility-scale solar output in Slower Growth |


using DataFrames
using Dates
using Plots
using Statistics
using ParseISP

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP26", "pisp-downloads")
dataset_root = joinpath(working_directory, "data", "ISP26", "pisp-datasets")

isdir(download_root) || error(
    "2026 ISP download root does not exist: $(download_root). Run " *
    "download_isp2026_assets(; outdir = download_root) and " *
    "download_ISP26_model(; downloadpath = download_root) first.",
)

ASSET = "Bungala_One"
TECHNOLOGY = "SAT"
REFERENCE_YEAR = 2017
PLANNING_YEAR = 2030
SCENARIO = 1
TSTEP = 30

is_utility_solar(name) = startswith(name, "LSPV_")
halfhour_to_hour(index) = (index - 1) ÷ 2

HALF_HOUR_COLUMNS = [lpad(string(index), 2, '0') for index = 1:48]
NIGHT_HOURS = Set(vcat(0:3, 21:23))
IS_NIGHT_HALF_HOUR = [halfhour_to_hour(index) in NIGHT_HOURS for index = 1:48]
nothing #hide

# AEMO's 2026 ISP traces are indexed in NEM standard time, fixed Australian Eastern Standard Time year-round regardless of any region's daylight saving.
# Even at Tasmania's summer solstice, the longest day anywhere in the NEM's geographic footprint, sunrise is no earlier than about 04:40 and sunset no later than about 19:40 in that fixed time.
# The half-hour periods entirely inside 00:00-04:00 and 21:00-24:00 are therefore night everywhere in the NEM on every day of the year.
# `NIGHT_HOURS` and `IS_NIGHT_HALF_HOUR` mark those periods, and the twilight hours around them are not tested.

# ## Raw solar trace
#
# The 2026 ISP has one capacity-factor trace file per solar asset and technology class under `Traces/solar_2017` for reference year 2017.

available_solar_traces = ParseISP.discover_isp2026_solar_trace_files(
    download_root;
    reference_year = REFERENCE_YEAR,
)
println(
    "Discovered ",
    length(available_solar_traces),
    " released 2026 ISP solar trace files under reference year $(REFERENCE_YEAR).",
)

target_trace_files = filter(
    path -> basename(path) == "$(ASSET)_$(TECHNOLOGY)_RefYear$(REFERENCE_YEAR).csv",
    available_solar_traces,
)
length(target_trace_files) == 1 || error(
    "expected exactly one $(ASSET)_$(TECHNOLOGY) trace file under reference year " *
    "$(REFERENCE_YEAR), found $(length(target_trace_files)) among " *
    "$(length(available_solar_traces)) discovered files.",
)
nothing #hide

# `read_isp2026_solar_availability_traces` reads only the requested planning year and renames unpadded and zero-padded half-hour columns to `01` to `48`.

raw_solar = ParseISP.read_isp2026_solar_availability_traces(
    download_root;
    reference_year = REFERENCE_YEAR,
    target_years = [PLANNING_YEAR],
    files = target_trace_files,
)
println(
    "Loaded ",
    nrow(raw_solar),
    " daily rows for $(ASSET)_$(TECHNOLOGY), $(PLANNING_YEAR).",
)

first(raw_solar[:, [:asset, :technology, :reference_year, :Year, :Month, :Day]], 5)

#-

# The raw trace is a unitless capacity factor (`ParseISP.ISP26_UTILITY_VRE_SOURCE_UNIT`).
# The raw trace has a few missing half-hours. The comparison uses the available values.

raw_matrix = Matrix{Union{Missing,Float64}}(raw_solar[:, HALF_HOUR_COLUMNS])
raw_missing_count = count(ismissing, raw_matrix)
raw_night_values = vec(raw_matrix[:, IS_NIGHT_HALF_HOUR])
raw_day_values = vec(raw_matrix[:, .!IS_NIGHT_HALF_HOUR])

println(
    "Raw half-hour values: ",
    length(raw_matrix),
    " (",
    raw_missing_count,
    " missing, excluded below).",
)

@assert all(>=(0), skipmissing(raw_matrix)) "raw solar capacity factor went negative for $(ASSET)_$(TECHNOLOGY)" #hide
@assert all(==(0), skipmissing(raw_night_values)) "raw solar is nonzero at night for $(ASSET)_$(TECHNOLOGY)" #hide

println(
    "Night half-hours checked (all exactly zero): ",
    count(!ismissing, raw_night_values),
)
println(
    "Daytime half-hours with positive output: ",
    count(>(0), skipmissing(raw_day_values)),
    " of ",
    count(!ismissing, raw_day_values),
    ".",
)

# 15 January is midsummer, so it has a long daylight window.

sample_day = filter(row -> row.Month == 1 && row.Day == 15, raw_solar)
nrow(sample_day) == 1 || error(
    "expected exactly one $(PLANNING_YEAR)-01-15 row for $(ASSET)_$(TECHNOLOGY), " *
    "found $(nrow(sample_day)).",
)
sample_day_values = Vector{Union{Missing,Float64}}(sample_day[1, HALF_HOUR_COLUMNS])
half_hour_labels = collect(0.5:0.5:24.0)

plot(
    half_hour_labels,
    sample_day_values;
    label = "Raw trace CF",
    color = :darkorange,
    linewidth = 2,
    xlabel = "Hour of day (NEM standard time)",
    ylabel = "Capacity factor",
    title = "$(ASSET) $(TECHNOLOGY) — $(PLANNING_YEAR)-01-15 raw trace",
    legend = :topright,
)

# ## Processed solar output
#
# Each `LSPV_<subregion>` row of `Generator.csv` is the utility-scale solar of one subregion, and the page uses the first one with positive installed capacity (`pmax`).

solar_generators = sort(
    filter(:name => is_utility_solar, ParseISP.read_table(dataset_root, "Generator")),
    :name,
)
nrow(solar_generators) > 0 ||
    error("2026 ISP static Generator output contains no utility-scale solar (LSPV_) rows.")

target_index = findfirst(>(0), solar_generators.pmax)
target_gen = solar_generators[target_index, :]
println("Selected generator: ", target_gen.name, " (pmax = ", target_gen.pmax, " MW).")

select(solar_generators, [:id_gen, :name, :pmax, :active])

#-

# `Generator_pmax_sched.value` is the available output in MW for each 30-minute interval, dated at the interval start.
# For this example, dividing the scheduled MW by the generator's static `pmax` gives a capacity factor comparable to the raw trace.

gen_pmax_schedule = ParseISP.read_table(
    joinpath(dataset_root, "ODP", "ref$(REFERENCE_YEAR)", "schedule-$(PLANNING_YEAR)"),
    "Generator_pmax_sched",
)
target_schedule = sort(
    filter(
        row -> row.id_gen == target_gen.id_gen && row.scenario == SCENARIO,
        gen_pmax_schedule,
    ),
    :date,
)
nrow(target_schedule) > 0 || error(
    "2026 ISP Generator_pmax_sched has no rows for generator $(target_gen.name), " *
    "scenario $(SCENARIO), year $(PLANNING_YEAR).",
)

output_values = target_schedule.value
output_hours = Dates.hour.(target_schedule.date)
output_is_night = in.(output_hours, Ref(NIGHT_HOURS))

println(
    "Processed $(TSTEP)-minute values: ",
    length(output_values),
    " for ",
    target_gen.name,
    ".",
)

@assert all(>=(0), output_values) "output solar availability went negative for $(target_gen.name)" #hide
@assert all(==(0), output_values[output_is_night]) "output solar availability is nonzero at night for $(target_gen.name)" #hide

println("Night intervals checked (all exactly zero): ", count(output_is_night))
println(
    "Daytime intervals with positive output: ",
    count(>(0), output_values[.!output_is_night]),
    " of ",
    count(.!output_is_night),
    ".",
)

# The plot below shows the same midsummer day of the processed output.

output_sample_day =
    filter(row -> Dates.month(row.date) == 1 && Dates.day(row.date) == 15, target_schedule)
nrow(output_sample_day) == 24 * 60 ÷ TSTEP || error(
    "expected $(24 * 60 ÷ TSTEP) $(TSTEP)-minute rows for $(target_gen.name) on $(PLANNING_YEAR)-01-15, " *
    "found $(nrow(output_sample_day)).",
)
sort!(output_sample_day, :date)
output_sample_cf = output_sample_day.value ./ target_gen.pmax

plot(
    Dates.hour.(output_sample_day.date) .+ Dates.minute.(output_sample_day.date) ./ 60 .+
    TSTEP / 60,
    output_sample_cf;
    label = "Processed CF ($(target_gen.name))",
    color = :steelblue,
    linewidth = 2,
    marker = :circle,
    markersize = 3,
    xlabel = "Hour of day (NEM standard time)",
    ylabel = "Capacity factor",
    title = "$(target_gen.name) — $(PLANNING_YEAR)-01-15 processed output",
    legend = :topright,
)

# ## Annual mean capacity factor
#
# The raw trace is one solar farm and the processed output is one subregion, so the table compares their annual means only.

comparison_summary = DataFrame(
    series = [
        "Raw trace ($(ASSET)_$(TECHNOLOGY))",
        "Processed output ($(target_gen.name))",
    ],
    annual_mean_cf = [
        mean(skipmissing(raw_matrix)),
        mean(output_values ./ target_gen.pmax),
    ],
)
comparison_summary

#-

# ## Results
#
# - Every raw half-hour value for `Bungala_One_SAT` in 2030 is non-negative, and every value inside the night window (00:00 to 04:00 and 21:00 to 24:00 NEM standard time) is zero.
# - Every processed 30-minute value of the selected generator in 2030 is non-negative and zero inside the same night window, so the ParseISP transform adds no night-time output.
# - The night window is a fixed NEM-wide bound, not a sunrise and sunset calculation for one place and date.
# - The same checks apply to any other `LSPV_<subregion>` row, scenario, or planning year, and to wind through the `WIND_<subregion>` rows and `read_isp2026_wind_availability_traces`.
