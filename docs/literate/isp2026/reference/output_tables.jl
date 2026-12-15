#src # NOTE: Purpose: Identify the static and schedule files, their keys, and the fields emitted by the build.
# # 2026 ISP: Output tables
#
# A build writes static asset tables once to the dataset root, shared by every reference trace and demand probability of exceedance (POE), and schedule tables to `ODP/ref<reftrace>/schedule-<tag>/`, where `<tag>` is a planning year or a date range.
# CSV and Arrow files sit side by side.

using ParseISP
using DataFrames

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
dataset_root = joinpath(working_directory, "data", "ISP26", "pisp-datasets")

include(joinpath(working_directory, "docs", "utils", "ParseISPDocUtils.jl"))
import .ParseISPDocUtils

reftrace_tag = "ref2017"
schedule_tag = "schedule-2030"
SCHEDULE_DIR = joinpath(dataset_root, "ODP", reftrace_tag, schedule_tag)

isdir(dataset_root) || error(
    "2026 ISP dataset root does not exist: $(dataset_root). Build one with " *
    "build_ISP26_datasets.",
)
nothing #hide

# `GasOfftake` is the only link table: one row per offtake site and generator.
COMPOSITE_KEYS = Dict(:gas_offtake => ["id_goft", "id_gen"])

function container_inventory(container, fields)
    rows = NamedTuple[]
    for field in fields
        table = getfield(container, field)
        table isa DataFrame || continue
        output_name = get(ParseISP.alt_names, field, string(field))
        columns = string.(names(table))
        id_columns = filter(name -> startswith(name, "id"), columns)
        relationship_ids = length(id_columns) > 1 ? id_columns[2:end] : String[]
        push!(
            rows,
            (
                output_table = output_name,
                container_field = string(field),
                primary_id = join(
                    get(
                        COMPOSITE_KEYS,
                        field,
                        isempty(id_columns) ? [] : [first(id_columns)],
                    ),
                    ", ",
                ),
                relationship_ids = join(relationship_ids, ", "),
                columns = join(columns, ", "),
            ),
        )
    end
    return DataFrame(rows)
end

INVENTORY_HEADERS =
    ["Output table", "Container field", "Primary ID", "Relationship IDs", "Columns"]

static_container = ParseISP.ParseISPtimeStatic()
schedule_container = ParseISP.ParseISPtimeVarying()
schedule_fields = ParseISP._isp_request_tables(
    Val(2026),
    collect(fieldnames(typeof(schedule_container))),
    [10],
)
nothing #hide

# ## Static asset tables
#
# Static tables hold asset identity and time-invariant attributes.
# Schedules join them through the relationship IDs.

static_tables =
    container_inventory(static_container, ParseISP._isp_static_fields(Val(2026)))
ParseISPDocUtils.markdown_code_table(INVENTORY_HEADERS, static_tables)
#-

let buses = ParseISP.ISP26_BUS_CONVENTION
    regions = unique(String(row.nem_region) for row in buses)
    region_list =
        join(regions[1:(end-1)], ", ") *
        (length(regions) > 2 ? "," : "") *
        " and " *
        regions[end]
    ParseISPDocUtils.RawMarkdown(
        "`Bus` holds $(length(buses)) sub-regional nodes in the $(length(regions)) " *
        "NEM regions, $(region_list), linked by `Line` rows.",
    )
end

# ## Schedule tables
#
# Schedule tables hold scenario- and time-dependent values.
# A POE-dependent table is written once per requested POE, with `_poe<poe>` before `_sched`.

schedule_tables = container_inventory(schedule_container, schedule_fields)
ParseISPDocUtils.markdown_code_table(INVENTORY_HEADERS, schedule_tables)
#-

let poe_tables = [ParseISP.alt_names[field] for field in ParseISP._POE_OUTPUT_FIELDS]
    ParseISPDocUtils.RawMarkdown(
        "The POE-dependent tables are " *
        join("`" .* poe_tables[1:(end-1)] .* "`", ", ") *
        ", and `$(poe_tables[end])`.",
    )
end

# !!! note "POE90"
#     Of the demand and `EVVPP` schedules, a POE90 build writes only `Demand_load_modelling_poe90_sched`, because AEMO publishes no POE90 regional `EVVPP` or `ICL` traces.
#
# [2026 ISP: Demand schedules](../../../editions/isp2026-demand-schedules.md) defines each demand and coordinated EV charging (`EVVPP`) schedule and the POEs it covers.

# ## Built-output inventory
#
# The build used for this page holds these tables.

function output_table_names(path)
    isdir(path) || error("output directory not found: $(path)")
    return unique!(
        sort!([
            splitext(file)[1] for file in readdir(path) if isfile(joinpath(path, file)) &&
                lowercase(splitext(file)[2]) in (".csv", ".arrow")
        ]),
    )
end

observed_static = output_table_names(dataset_root)
observed_schedule = output_table_names(SCHEDULE_DIR)
observed_poes = sort(
    unique(
        parse(Int, match(r"_poe(\d+)_sched$", name).captures[1]) for
        name in observed_schedule if occursin(r"_poe\d+_sched$", name)
    ),
)
isempty(observed_poes) && error("no POE-dependent schedule found in $(SCHEDULE_DIR)")

poe_fields = filter(in(ParseISP._POE_OUTPUT_FIELDS), schedule_fields)
shared_fields = filter(!in(ParseISP._POE_OUTPUT_FIELDS), schedule_fields)

expected_static = sort(static_tables.output_table)
expected_schedule = sort(
    vcat(
        [ParseISP._output_filename(field, nothing) for field in shared_fields],
        [
            ParseISP._output_filename(field, poe) for poe in observed_poes for
            field in ParseISP._isp_poe_tables(Val(2026), poe, poe_fields)
        ],
    ),
)

static_missing = setdiff(expected_static, observed_static)
static_unexpected = setdiff(observed_static, expected_static)
schedule_missing = setdiff(expected_schedule, observed_schedule)
schedule_unexpected = setdiff(observed_schedule, expected_schedule)

output_inventory = DataFrame(
    scope = ["Static tables", "Schedule tables"],
    directory = [".", "ODP/$(reftrace_tag)/$(schedule_tag)/"],
    poe = ["", join(observed_poes, ", ")],
    expected = [length(expected_static), length(expected_schedule)],
    observed = [length(observed_static), length(observed_schedule)],
    missing = [
        isempty(static_missing) ? "None" : join(static_missing, ", "),
        isempty(schedule_missing) ? "None" : join(schedule_missing, ", "),
    ],
    unexpected = [
        isempty(static_unexpected) ? "None" : join(static_unexpected, ", "),
        isempty(schedule_unexpected) ? "None" : join(schedule_unexpected, ", "),
    ],
)

isempty(static_missing) &&
isempty(static_unexpected) &&
isempty(schedule_missing) &&
isempty(schedule_unexpected) ||
    error("the selected 2026 ISP output build does not match the writer inventory")

output_inventory

# ## Schedule value semantics
#
# A schedule row's `value` holds for one asset and scenario from its `date` until the next row for that asset and scenario.
# "Overlays" means the value replaces that static field.

## Value meaning, unit, and overlay relationship for each 2026 ISP schedule.
SCHEDULE_SEMANTICS = Dict(
    "Demand_load_sched" => (
        "Demand without coordinated EV charging (`EVVPP`) or interconnector losses (`ICL`).",
        "MW",
        "Overlays `Demand.load_`.",
    ),
    "Demand_load_modelling_sched" => (
        "AEMO's subregional `OPSO_MODELLING_PVLITE` demand, which includes `EVVPP`.",
        "MW",
        "Overlays `Demand.load_`.",
    ),
    "Demand_icl_sched" => (
        "AEMO's regional interconnector-loss estimate (`ICL`), on the demand row of the region's reference-node bus.",
        "MW",
        "`Demand` rows with `icl = true`.",
    ),
    "ESS_capacity_sched" =>
        ("Intrinsic power capability.", "MW", "Overlays `ESS.capacity`."),
    "ESS_emax_sched" => ("Maximum stored energy.", "MWh", "Overlays `ESS.emax`."),
    "ESS_lmax_sched" => ("Maximum charging input.", "MW", "Overlays `ESS.lmax`."),
    "ESS_n_sched" => ("Installed units.", "count", "Overlays `ESS.n`."),
    "ESS_pmax_sched" => ("Maximum discharging output.", "MW", "Overlays `ESS.pmax`."),
    "ESS_inflow_sched" =>
        ("Hydro inflow rate of one unit.", "MW per unit", "Per unit of `ESS.n`."),
    "Generator_n_sched" => ("Installed units.", "count", "Overlays `Generator.n`."),
    "Generator_capacity_sched" =>
        ("Intrinsic power capability.", "MW", "Overlays `Generator.capacity`."),
    "Generator_pmax_sched" => ("Maximum output.", "MW", "Overlays `Generator.pmax`."),
    "Generator_inflow_sched" =>
        ("Hydro inflow rate of one unit.", "MW per unit", "Per unit of `Generator.n`."),
    "Line_fwcap_sched" => (
        "[Maximum forward transfer](../tutorials/reading-schedules.md#Line-transfer-limits).",
        "MW",
        "Overlays `Line.fwcap`.",
    ),
    "Line_rvcap_sched" => ("Maximum reverse transfer.", "MW", "Overlays `Line.rvcap`."),
    "Line_n_tl_sched" => (
        "Parallel lines crossing the flow-path boundary.",
        "lines",
        "Overlays `Line.n_tl` on dates when `Line_fwcap_sched` or `Line_rvcap_sched` changes.",
    ),
    "Line_n_cir_sched" => (
        "Parallel circuits on those lines.",
        "circuits",
        "Overlays `Line.n_cir` on dates when `Line_fwcap_sched` or `Line_rvcap_sched` changes.",
    ),
    "DER_pred_sched" =>
        ("Available demand reduction.", "MW", "Overlays `DER.pred_max`."),
    "EVVPP_load_sched" => (
        "AEMO's regional `EVVPP` charging, allocated to the subregion by its share of the region's EV energy.",
        "MW",
        "`EVVPP` rows.",
    ),
    "EVVPP_energy_sched" => (
        "Coordinated EV charging energy to serve in the financial year.",
        "MWh",
        "Overlays `EVVPP.energy`.",
    ),
    "EVVPP_lmax_sched" => (
        "Coordinated EV charging power limit for the financial year.",
        "MW",
        "Overlays `EVVPP.lmax`.",
    ),
    "Demand_furnace_sched" => (
        "Green-steel arc-furnace load, spread evenly over the financial year's hours.",
        "MW",
        "`Demand` rows; does not overlay `Demand.load_`.",
    ),
    "Electrolyser_lmax_sched" => (
        "Maximum load of a flexible electrolyser in the financial year.",
        "MW",
        "Flexible `Electrolyser` rows.",
    ),
    "Electrolyser_load_sched" => (
        "Fixed (baseload) electrolyser load in the financial year.",
        "MW",
        "`Electrolyser` rows with `type = BASELOAD`.",
    ),
    "Electrolyser_energy_sched" => (
        "Energy the flexible electrolysers of one hydrogen demand must use in the calendar month; each window starts with that whole month's value.",
        "MWh per month",
        "Keys on `Electrolyser.id_hdem`.",
    ),
    "DataCentre_energy_sched" => (
        "Annual data-centre energy budget, set at each window start and updated at financial-year boundaries; partial slices are not prorated.",
        "TWh per financial year",
        "Keys on `Bus.id_area`; no static table or `Demand` overlay.",
    ),
    "GasOfftake_limit_sched" => (
        "Daily natural-gas fuel budget shared by every generator of the offtake site.",
        "GJ per day",
        "Keys on `GasOfftake.id_goft`; no static overlay.",
    ),
)

let live = schedule_tables.output_table
    stale = setdiff(Set(keys(SCHEDULE_SEMANTICS)), Set(live))
    isempty(stale) || error(
        "SCHEDULE_SEMANTICS documents schedules no longer produced: $(join(sort(collect(stale)), ", "))",
    )
    rows = Vector{String}[]
    for name in live
        haskey(SCHEDULE_SEMANTICS, name) || error(
            "schedule `$name` is produced by the build but has no documented value semantics",
        )
        meaning, unit, relationship = SCHEDULE_SEMANTICS[name]
        push!(rows, ["`$name`", meaning, unit, relationship])
    end
    (
        (headers, body) -> DataFrame([
            header => [row[index] for row in body] for (index, header) in enumerate(headers)
        ])
    )(
        ["Schedule", "`value`", "Unit", "Static link"],
        rows,
    )
end
#
# [2026 ISP: Demand schedules](../../../editions/isp2026-demand-schedules.md) relates the demand and `EVVPP` schedules to AEMO's demand trace components and the combination each kind of model reads.
# [Output data model](../../../editions/output-data-model.md#Hydro-inflow-schedules) defines the hydro inflow schedules and their conversion to MW.

# ## Derived quantities
#
# These quantities have no column.
# Compute them from the static fields, after replacing each field with its schedule value where one applies.

## Per-unit static fields used to reconstruct derived capacities.
DERIVED_QUANTITIES = [
    ("Generator", "Maximum generation output", ["pmax", "n"], "MW"),
    ("Generator", "Minimum generation output", ["pmin", "n"], "MW"),
    ("ESS", "Maximum discharging output", ["pmax", "n"], "MW"),
    ("ESS", "Maximum charging input", ["lmax", "n"], "MW"),
    ("ESS", "Minimum discharging output", ["pmin", "n"], "MW"),
    ("ESS", "Minimum charging input", ["lmin", "n"], "MW"),
    ("ESS", "Minimum stored energy", ["emin", "emax"], "MWh after dividing by 100"),
    (
        "ESS",
        "Initial stored energy at the first time step",
        ["eini", "emax"],
        "MWh after dividing by 100",
    ),
    ("Line", "Maximum forward transfer capacity", ["fwcap", "n"], "MW"),
    ("Line", "Maximum reverse transfer capacity", ["rvcap", "n"], "MW"),
]

let asset_columns = Dict(
        row.output_table => Set(split(row.columns, ", ")) for row in eachrow(static_tables)
    )
    rows = Vector{String}[]
    for (asset, quantity, factors, unit) in DERIVED_QUANTITIES
        haskey(asset_columns, asset) ||
            error("derived quantity references unknown static table `$asset`")
        for factor in factors
            factor in asset_columns[asset] || error(
                "derived quantity `$quantity` references `$asset.$factor`, which is not a column",
            )
        end
        expression = "`" * join(factors, " × ") * "`"
        push!(rows, [asset, quantity, expression, unit])
    end
    (
        (headers, body) -> DataFrame([
            header => [row[index] for row in body] for (index, header) in enumerate(headers)
        ])
    )(
        ["Asset", "Quantity", "Expression", "Unit"],
        rows,
    )
end
#-

let ess = ParseISP.read_table(dataset_root, "ESS"),
    fmt = x -> isinteger(x) ? string(Int(x)) : string(x)

    example = first(sort(filter(row -> row.tech == "PS", ess), :id_ess))
    minimum_energy = example.emin * example.emax / 100
    ParseISPDocUtils.RawMarkdown(
        "`emin` and `eini` are percentages of `emax`. For example, the pumped-hydro `ESS` row " *
        "`$(example.alias)` has `emax = $(fmt(example.emax))` MWh and " *
        "`emin = $(fmt(example.emin))`, so its minimum stored energy is " *
        "$(fmt(example.emin)) × $(fmt(example.emax)) / 100 = " *
        "$(fmt(minimum_energy)) MWh.",
    )
end

# ## Static gas tables
#
# The 2026 build writes five gas tables beside the electricity tables, independent of scenario, POE, weather, and window; `build_isp2026_static_datasets(downloadpath = <prepared-input-root>, output_root = <dataset-root>)` writes the same static tables without schedules.
# 2024 builds have no gas tables.
#
# !!! warning "Not a gas network model"
#     The gas tables are not a connected network or a gas–electricity operational model.
#     ParseISP infers no physical inlet or outlet nodes, initial inventories, or critical-hour deliverability, and pipeline endpoints are coarse areas.
#
# The tables come from six registered ranges of the [Gas System Properties](sources/inputs_and_assumptions/gas-system-properties.md) worksheet: 40 pipelines (38 source pipelines, with DDP split into its three listed segments), 50 processing facilities, nine storage facilities, ten named basins, 19 tariffs, and ten production costs.
# Facilities and tariffs come from the 2026 GSOO, and basin reserves and resources from the Gas Bulletin Board through that GSOO.
#
# !!! note "Coverage"
#     The facility lists are incomplete, proponent-supplied lists for central and eastern Australia, including the Northern Territory.
#     Reserves are a February 2026 snapshot, not an annual trajectory.
#
# Gas IDs are persistent within each gas namespace and independent of electrical IDs.
# The 2026 ID registry has fourteen namespaces: the seven electrical ones, five gas ones (`gas_pipeline`, `gas_processing`, `gas_storage`, `gas_basin`, and `gas_offtake`), `electrolyser`, and `hydrogen_demand`; 2024 has only the seven electrical ones.
# Missing values are empty CSV fields or Arrow nulls.
# Numbers are the source TJ/day × 1,000 or PJ × 1,000,000, and only an unqualified, finite, non-negative number fills a numeric field.
# A qualified, ranged, confidential, or multi-line cell leaves the number missing and keeps the source text in the `_raw` column; `cap_raw` keeps every capacity cell.
# Basin 2P dashes become missing, and other unexpected text stops the build.
#
# !!! danger "Gas units are GJ, not MW"
#     Gas rates are in GJ/day, and inventories and reserves in GJ, the energy unit of `Generator.hrate` (GJ/MWh), `Generator.cfuel`, and basin production costs (per GJ).
#     Gas columns named like electricity columns (`capacity`, `fwcap`, `rvcap`, `lmax`, `pmax`, and `emax`) are not MW or MWh.
#
# ### `GasPipeline`
#
# | Column | Type | Source | Example | Unit |
# | --- | --- | --- | --- | --- |
# | `id_gpip` | Integer | Generated ID | | |
# | `name` | Text | Pipelines: `Name`, plus the segment for DDP | `Berwyndale Wallumbilla Pipeline (“BWP”)`; `Darling Downs Pipeline (“DDP”) DDP90` | |
# | `alias` | Nullable text | Abbreviation in `Name`, or the DDP segment, matched to Tariffs: `Pipeline` | `BWP`; `DDP90` | |
# | `status` | Text | Pipelines: `Status` | `Online` | |
# | `id_area` | Integer vector | Areas named in `Location` | `[6]` Amadeus; `[6, 1]` NGP | |
# | `area_name` | Text vector | Names paired with `id_area` | `["Northern Territory"]`; `["Northern Territory", "Queensland"]` | |
# | `id_area_from` | Integer | Forward origin area | `6` for NGP | |
# | `id_area_to` | Integer | Forward destination area | `1` for NGP | |
# | `fwcap` | Nullable real | Pipelines: `Capacity (TJ per day)` × 1,000, forward (from → to) | 365,000 for SWQP (`365 East`) | GJ/day |
# | `rvcap` | Nullable real | Same cell × 1,000, reverse (to → from) | 512,000 for SWQP (`512 West`) | GJ/day |
# | `fwdir` | Nullable text | Forward label, from the capacity cell or else the first directional tariff | `East` SWQP; `forward` LMP | |
# | `rvdir` | Nullable text | Reverse label, where the capacity cell names it | `West` SWQP | |
# | `cap_raw` | Nullable text | Capacity cell text | `350 (Summer)` then `362 (Winter)` for EGP | TJ/day where numerical |
# | `fwcvar` | Nullable real | Tariffs: `Tariff` whose `Direction` matches `fwdir`, or `Both directions` | `1.5265` SWQP `Eastern flow` | |
# | `rvcvar` | Nullable real | Same, matching `rvdir` | `1.5265` SWQP `Western flow` | |
#
# ### `GasProcessing`
#
# | Column | Type | Source | Example | Unit |
# | --- | --- | --- | --- | --- |
# | `id_gprc` | Integer | Generated ID | | |
# | `name` | Text | Processing facilities: `Name` | `Wallumbilla Gas Plant` | |
# | `status` | Text | `Status` | `Online` | |
# | `location` | Text | `Location` | `QLD` | |
# | `id_area` | Integer vector | Areas named in `Location` | `[1]` Wallumbilla | |
# | `area_name` | Text vector | Names paired with `id_area` | `["Queensland"]` | |
# | `basin` | Text | `Basin` label | `Surat` | |
# | `id_gbas` | Nullable integer | `GasBasin` reserve and resource reporting group | `Surat` → `Bowen/Surat` | |
# | `capacity` | Nullable real | `Capacity (TJ per day)` × 1,000, when an unqualified scalar | 36,000 for Wallumbilla (`36`) | GJ/day |
# | `capacity_raw` | Nullable text | Qualified or non-numerical capacity | `Commercial in confidence` for Narrabri | TJ/day where numerical |

# ### `GasStorage`
#
# | Column | Type | Source | Example | Unit |
# | --- | --- | --- | --- | --- |
# | `id_gsto` | Integer | Generated ID | | |
# | `name` | Text | `Storage Facility Name` | `Newcastle Gas Storage Facility` | |
# | `status` | Text | `Status` | `Online` | |
# | `location` | Text | `Location` | `Tomago NSW` | |
# | `id_area` | Integer vector | Areas named in `Location` | `[2]` Newcastle | |
# | `area_name` | Text vector | Names paired with `id_area` | `["New South Wales"]` | |
# | `lmax` | Real | `Injection Rate into Storage (TJ/day)` × 1,000 | 11,000 for Newcastle (`11`) | GJ/day |
# | `pmax` | Nullable real | `Withdrawl Rate from Storage (TJ/day)` × 1,000, when unqualified | 120,000 for Newcastle (`120`) | GJ/day |
# | `pmax_raw` | Nullable text | Qualified withdrawal value | `87*` Dandenong; `10-120` Moomba | TJ/day where numerical |
# | `emax` | Nullable real | `Storage Capacity (PJ)` × 1,000,000, when unqualified | 1,600,000 for Newcastle (`1.6`) | GJ |
# | `emax_raw` | Nullable text | Qualified storage capacity | `Up to a maximum of 24.4` for Iona | PJ where numerical |

# ### `GasBasin`
#
# | Column | Type | Source | Example | Unit |
# | --- | --- | --- | --- | --- |
# | `id_gbas` | Integer | Generated ID | | |
# | `name` | Text | Basin reserves: `Basin (1,2)`, matched to Production costs: `Basin` | `Bass` | |
# | `reserves_2p` | Nullable real | Basin reserves: `2P` × 1,000,000, when numerical | 18,910,000 for Bass (`18.91`) | GJ |
# | `resources_2c` | Real | Basin reserves: `2C (3)` × 1,000,000 | 135,400,000 for Bass (`135.4`) | GJ |
# | `cprod_2p` | Nullable real | Production costs: `2P`, when numerical | `5.72` for Bass | |
# | `cprod_2c` | Nullable real | Production costs: `2C` | `15.82` for Bass | |
#
# ### Gas area membership
#
# `id_area` and `area_name` are vectors, even for one area, in the order the areas first appear in `Location`.
# Arrow stores them as lists; CSV joins the entries with `;` (NGP is `6;1` and `Northern Territory;Queensland`) and writes an empty list as a blank cell.
# Area IDs are QLD=1, NSW=2, VIC=3, TAS=4, SA=5, and NT=6.
# IDs 1 to 5 match the scalar `Bus.id_area`; NT is gas-only, with no electricity Bus or NT demand.
# State abbreviations and names match case-insensitively, `Outer Harbour, Adelaide` maps to South Australia ([project operator](https://veniceenergy.com/outer-harbor-lng-project/)), and an unknown label stops the build.
# `GasBasin` has no location or areas.
#
# Forward is from → to, and `fwcap`, `fwdir`, and `fwcvar` describe it; a one-area pipeline has equal endpoints.
# The seven cross-border pipelines take their endpoints from the forward label, which names where gas flows to, not from membership order:
#
# | Pipeline | Forward label | From → to | Basis |
# | --- | --- | --- | --- |
# | MSP | South | SA → NSW | Moomba-to-Sydney route; capacity `565 South` listed first |
# | VNI | South | NSW → VIC | [APA VTS route: Wollert–Culcairn](https://www.aer.gov.au/system/files/2025-12/APA%20VTS%202028-32%20-%20Reference%20service%20proposal%20-%2027%20November%202025.pdf); capacity `195 South` listed first |
# | SWQP | East | SA → QLD | Capacity `365 East` listed first; [APA: Wallumbilla–Moomba](https://www.apa.com.au/operations-and-projects/gas/gas-transmission/south-west-queensland-pipeline-swqp) |
# | PCA | West | VIC → SA | Sole tariff `Western flow`; Port Campbell–Adelaide route |
# | EGP | North | VIC → NSW | Sole tariff `Northern flow`; VIC/NSW membership |
# | NGP | South-east | NT → QLD | Sole tariff `South-eastern flow`; [Jemena: Tennant Creek–Mount Isa](https://www.jemena.com.au/gas/pipelines/Northern-Gas-Pipeline/) |
# | TGP | South | VIC → TAS | Sole tariff `Southern flow`; VIC/TAS membership |
#
# So VNI has membership `[3, 2]` but endpoints `2 → 3`, matching its 195,000 GJ/day South capacity, and PCA has `[5, 3]` but `3 → 5`.
#
# ### Direction, cost and basin reconciliation
#
# | Capacity cell | `fwcap` | `rvcap` | Example |
# | --- | --- | --- | --- |
# | Two labelled directions | First value | Second value | BWP `164 West`, `276 East` |
# | One number | The number | The number | PCA `250` |
# | Summer and winter values | Larger value | Larger value | EGP `362` |
# | DDP segment with one direction | The value | `0` | DDP90 `Southern 155` |
# | No clear capacity | Missing | Missing | Atlas `Commercial in confidence`; EO4 receipt points |
#
# Forward is the first direction label in the capacity cell (LMP uses `forward` and `reverse` literally); a cell without labels takes `fwdir` from the first directional tariff and leaves `rvdir` missing.
# Tariffs are flat, attach by direction label rather than row order, and fill both cost fields when they apply to both directions.
# Tariff names join through the pipeline aliases: Amadeus is AGP ([AEMO's Transportation Service Point Register, section 19](https://www.aemo.com.au/-/media/files/gas/pipeline-capacity/2025/tsp-register-v111.pdf?la=en#page=81)), MAP is MAPS (Moomba to Adelaide), DDP's tariff repeats on its three segments, and the DTS* system-average tariff repeats, unsplit, on its members VNI, SWP, and LMP only ([AEMO's DWGM Technical Guide, section 1.6](https://aemo.com.au/-/media/files/gas/dwgm/dwgm-technical-guide.pdf?la=en)).
# A tariff with a missing or ambiguous pipeline, an unsupported direction, or a duplicate direction stops the build.
#
# !!! warning "Production costs are not fuel prices"
#     Production costs are per GJ of sales gas at the transmission inlet and exclude transport.
#     They are not gas sale prices or delivered `Generator.cfuel`, and ParseISP applies no conversion or inflation adjustment.
#
# Basin reserves and production costs join by name, with `Beetaloo2` as Beetaloo and its footnote (2).
# Nine production costs cite Rystad Energy or earlier GSOO inputs, and Gunnedah cites `EnergyQuest (adjusted for inflation)3`.
# The reserve-header markers `(1,2)` and `(3)` have unresolved referents.
# The basin range `B133:F143` excludes the published Total (`B144:F144`: 31426.928 PJ 2P and cached 40377.634000000005 PJ 2C) and national summary (`B127:F130`: 16773 and 14654 PJ developed and undeveloped 2P, and 40378 PJ 2C), which stay unrounded in the source notes.
#
# `GasProcessing.basin` keeps the source label, and `id_gbas` links it to a basin, including the spelling variants Bowen Surat/Bowen Surat Basin, Cooper Eromanga Basin, Gippsland Basin, Otway Basin, and Bass Basin.
# `Bowen`, `Bowen Basin`, `Surat`, `Surat Basin`, `Surat Basin / Atlas`, and `Surat Basin / Roma North` link to the combined `Bowen/Surat` group without splitting its reserves among plants; the [operator](https://senexenergy.com.au/news/green-light-for-senexs-1-billion-investment-to-boost-domestic-gas-supply/) places Atlas and Roma North in the Surat Basin.
# `N/A` gets no basin.
#
# Storage `lmax` is injection, `pmax` withdrawal, and `emax` inventory.
# HUGS injection is zero; Moomba `10-120`, the Iona and HUGS bounds, and Dandenong `87*` stay qualified.
# Dandenong's possible 237 TJ/day short-period supply is non-firm, cannot last 24 hours, and is not its withdrawal value.

# ### `GasOfftake` and `GasOfftake_limit_sched`
#
# `GasOfftake` holds eleven overlapping gas-fuel groups, one row per group and generator, keyed by `(id_goft, id_gen)`: Colongra, Gippsland, Gladstone, Kurri Kurri, Melbourne, Moomba, Newcastle, Northern, NQGP, Port Campbell, and Southern.
# The memberships are the Generator → Fuel → Constraint links of the three released `2026 ISP <scenario> Model.xml` files, which agree and use an `Offtake Coefficient` of 1; ParseISP stores them as a fixed map in `src/parameters/gas2026ISP.jl`.
# [Appendix A10, Table 2 and footnotes A/17, p. 15](https://www.aemo.com.au/-/media/files/major-publications/isp/2026/appendices/a10-gas-development-projections.pdf?rev=e204886dac1c4f01a471e239723fb054&sc_lang=en#page=15) explains new-entrant locations and the aggregate Northern and Southern zones.
#
# | Column | Source | Type | Unit or example |
# | --- | --- | --- | --- |
# | `GasOfftake.id_goft` | Persistent ID per source gas-region name, repeated for each member | Integer | |
# | `GasOfftake.name` | Group name, as in the gas trace filename | Text | `Melbourne` |
# | `GasOfftake.id_gen` | Member key resolved to the emitted `Generator.id_gen` after grouping | Integer | Includes zero-count investment candidates |
# | `GasOfftake_limit_sched.id` | Schedule row ID | Integer | |
# | `GasOfftake_limit_sched.id_goft` | `GasOfftake.id_goft` | Integer | |
# | `GasOfftake_limit_sched.scenario` | Scenario ID | Integer | Step Change = 2 |
# | `GasOfftake_limit_sched.date` | Source `Year`, `Month`, and `Day`, seeded at each window start | DateTime | `2026-07-01T00:00:00` |
# | `GasOfftake_limit_sched.value` | Source `Value` (TJ) × 1,000 | Real | 567,840 GJ for that day, Step Change Melbourne on 1 July 2026 (567.84 TJ) |
#
# Colongra's units belong to Colongra, Newcastle, and Southern at once, and Northern is an aggregate constraint, not the Northern Territory or an area ID.
# The budgets limit natural-gas fuel use, not MW output: CCGT gas and steam components keep their own rows, and dual-fuel units count only natural gas, not diesel or hydrogen.
# New Entrants (both OCGT sizes, CCGT, and CCGT with CCS) join through their source Fuel memberships.
# Members of a grouped Generator must share the same gas-limit sets, or the build stops.
# Model objects absent from the IASR get no link; the model's extra Smithfield components share the limits of the emitted IASR Smithfield row.
# Every member is a `fuel = Gas` generator; a gas generator without a model gas-limit link gets no invented link, which does not mean its gas is unlimited.
# At most two `Gas` generators belong to no group:

#src # NOTE: In the inspected dataset, `Yarwun Cogen` (`id_gen = 3`, source key `YARWUN_1`) and `Brigalow GT` (`id_gen = 184`, source key `Kogan Gas`) are labelled `Gas` in IASR but have no Fuel link to a `Gas Zone Daily Offtake Limit` in the released 2026 ISP models.
let generators = ParseISP.read_table(dataset_root, "Generator"),
    offtake = ParseISP.read_table(dataset_root, "GasOfftake")

    gas = filter(row -> row.fuel == "Gas", generators)
    members = unique(offtake.id_gen)
    @assert issubset(members, gas.id_gen) #hide
    @assert 0 <= nrow(gas) - length(members) <= 2 #hide
    (
        (headers, body) -> DataFrame([
            header => [row[index] for row in body] for (index, header) in enumerate(headers)
        ])
    )(
        ["`id_gen`", "`name`", "`alias`"],
        [
            [string(row.id_gen), row.name, row.alias] for
            row in eachrow(filter(row -> !(row.id_gen in members), gas))
        ],
    )
end
#
# !!! danger "One budget per day, not per interval"
#     A daily budget caps the summed natural-gas use of every group member over all intervals of that day.
#     For Melbourne, the sum must be at most 567,840 GJ.
#     Applying 567,840 GJ in each half-hour multiplies the allowance; applying one forty-eighth per interval invents an intraday limit.
#
# Date labels set no timezone or physical gas-day boundary, and the source has no intraday delivery profile.
# Values come from `GPG_Limit_<scenario-token>__<gas-region>_GPG_Limit_TJ_5000_POE10.csv` or its Parquet copy, which AEMO publishes per site and scenario only for reference year 5000 at POE10.
#
# !!! note "One gas path for every weather year"
#     ParseISP reuses the 5000/POE10 path for every requested `reftrace` and POE.
#     Scenario and planning dates are kept, and gas does not rotate with weather years.
#     This fixed input makes weather cases comparable; it does not show that gas availability is weather-independent.
#
# Leaving `:Gas` out of `assets` (it is in the 2026 default) or setting `write_traces = false` omits the gas schedule; the static gas tables are always written.
# Each window starts with the budget in force and keeps dated changes, dropping consecutive equal values, and a [daily GJ budget](../analyses/winter-energy-limits.md#Gas:-a-daily-budget-that-is-lowest-in-winter) holds until the next row, even in hourly or half-hourly models.
# The gas Parquet inputs omit 29 February 2048, so the 28 February value holds that day: Step Change Melbourne keeps 1,525,300 GJ until 1,528,050 GJ on 1 March.
# The reader adds no missing day or interpolation; a supplied leap-day value takes effect normally.
#
# ### Generator gas consumption
#
# `Generator.hrate` is the IASR average heat rate (higher heating value), in GJ per MWh generated before the station's own use.
# A generator that burns only natural gas uses on day `d`:
#
# ```text
# Q[g, d] = hrate[g] × Σ_{t ∈ d} P[g, t] × Δt[t]        GJ = GJ/MWh × MW × h
# ```
#
# `P` is generation in MW and `Δt` the interval length in hours; drop `Δt` when output is in MWh.
# Convert sent-out `P` to generation with `aux`, the auxiliary load in percent of generation:
#
# ```text
# P_generated[g, t] = P_sent_out[g, t] / (1 − aux[g] / 100)
# ```
#
# !!! danger "Count each MWh once"
#     - When `P` already covers all `n` units of a row, do not multiply by `n` again. Grouped rows share `hrate`, `aux`, and `fuel_backup`, so one rate fits every member.
#     - CCGT gas-turbine and steam-turbine rows each have their own average `hrate`. Count each row's output once at its own rate; do not add a whole-plant output or set the steam row's gas use to zero.
#
# `hrate` is an average; the export does not use the no-load and marginal terms of the [Affine Heat rates](sources/inputs_and_assumptions/affine-heat-rates.md) worksheet.
# Only natural-gas generation counts against a `GasOfftake` budget.
# A unit with a `fuel_backup` can generate from that fuel instead; the export does not fix the split, and a dispatch model chooses it.

let generators = ParseISP.read_table(dataset_root, "Generator"),
    fmt = x -> string(round(x; digits = 4))

    example = only(eachrow(filter(row -> row.alias == "CG1", generators)))
    @assert example.fuel == "Gas" #hide
    sent_out = example.hrate / (1 - example.aux / 100)
    ParseISPDocUtils.RawMarkdown(
        "For example, `CG1` ($(example.name)) has " *
        "`hrate = $(fmt(example.hrate))` GJ/MWh and `aux = $(fmt(example.aux))`. " *
        "One MWh generated uses $(fmt(example.hrate)) GJ of natural gas, and one MWh sent out uses " *
        "$(fmt(example.hrate)) / (1 − $(fmt(example.aux)) / 100) = $(fmt(sent_out)) GJ.",
    )
end

# ## Generator auxiliary load
#
# `Generator.aux` is the electricity a station uses on site, in percent of generation as published in the IASR `Auxiliary` sheet.
# `hrate` and `pmax` stay on the as-generated basis, so sent-out power is `P_sent_out = P_generated × (1 − aux / 100)`.
# For example, 100 MW from a small 2026 new-entrant OCGT with `aux = 1.5` sends out 98.5 MW ([2026 Auxiliary worksheet](sources/inputs_and_assumptions/auxiliary.md#New-entrant-auxiliary-load), cells `G7:H7`).
# Named units take their IASR ID's value, and candidates their technology's value.
#
# !!! note "2024 and 2026 bases"
#     The [2024 Auxiliary worksheet](../../isp2024/reference/sources/inputs_and_assumptions/auxiliary.md) labels its rates as a percentage of nameplate capacity, and the [2026 Auxiliary worksheet](sources/inputs_and_assumptions/auxiliary.md) as a percentage of generation.
#     Both released PLEXOS models use them as Generator `Aux Incr`, the auxiliary use per unit of generation, so use dispatched generation as the basis in either edition.
#     AEMO describes the conversion in the [2023 ISP Methodology, p. 39](../../../../../data/ISP24/pisp-reports/2023-isp-methodology.pdf#page=39) and [2025 ISP Methodology, p. 40](../../../../../data/ISP26/pisp-reports/2025-isp-methodology.pdf#page=40).
#
# ### Wind and utility-scale solar
#
# The released PLEXOS models use the wind and solar traces as Generator `Rating`, the capacity available for dispatch, and apply `Aux Incr` to the resulting gross dispatch.
# A 100 MW 2026 wind aggregate at a 0.5 capacity factor generates up to 50 MW; with `aux = 3` it sends out 48.5 MW, or 38.8 MW at a curtailed 40 MW.
# Use an availability schedule in MW directly as the gross upper bound.
# Imported sent-out dispatch is already net of the station's own use.
# The released XML sets this basis; the public trace instructions do not state the metering and loss adjustments behind individual source profiles.
# See [2024 ISP PLEXOS Model Instructions](../../../../../data/ISP24/pisp-reports/2024-isp-plexos-model-instructions.pdf#page=1) and [2026 ISP PLEXOS Model Instructions, Table 2](../../../../../data/ISP26/pisp-reports/2026-isp-plexos-model-instructions.pdf#page=7).
#
# In 2024 the wind and solar aggregates take the new-entrant rates, which equal the existing technology rates.
# In 2026 they take the new-entrant 3% for onshore wind and 2.9% for large-scale solar, because new-entrant capacity outgrows the existing units over the planning horizon.
# These rates apply to the whole aggregate, including existing capacity, for which the worksheet gives 0.891% (wind) and 0.374% (solar), and to any offshore wind capacity, whose own new-entrant rate is 4%.
# See the [2026 Auxiliary worksheet](sources/inputs_and_assumptions/auxiliary.md) for the named and new-entrant rates.
#
# ### Rooftop PV and small embedded solar
#
# Rooftop PV generators have `aux = 0` in both editions, because the IASR gives them no value.
# In the 2024 PLEXOS methodology, rooftop PV and small PV non-scheduled generation (PVNSG) reduce demand.
# In the released 2026 Step Change XML, the rooftop and PVNSG Generator objects read `PV_TOT` ratings and have no `Aux Incr`.
# `PV_TOT` is total embedded PV generation, including rooftop and PVNSG; its published definition states no auxiliary or behind-the-meter self-consumption deduction.
# The workbook's 2.9% rate for Distributed Resources Solar applies to the distributed solar candidates in the solar aggregate.
#
# !!! danger "Count embedded PV once"
#     When you use [explicit rooftop PV generators](../tutorials/rooftop-pv-generators.md), balance them against the matching demand component.
#
# ## Core static field meanings
#
# The inventory above lists every static column; the tables below define the core fields.
#
# Static `capacity` and `pmax` do not depend on the requested simulation years.
# For a rated existing unit, static `pmax` is its highest IASR rating for FY2026-27 (Summer Peak, Summer Typical, and Winter 2026).
# The IASR uses nameplate power for operating costs and seasonal ratings for dispatch, so `pmax` can exceed `capacity`.
#
# For [named generators and storage](../../../concepts.md#Existing,-committed,-anticipated,-and-New-Entrant-assets), static `n` counts the units the IASR classifies as existing.
# Committed, anticipated, and additional projects have static `n = 0`, even when the simulation starts after commissioning.
# On a given scenario and date, use the latest `Generator_n_sched` or `ESS_n_sched` value on or before that date, or static `n` when none applies.
# The scheduled count falls to 0 when the last unit retires.
#
# !!! danger "Resource adequacy studies"
#     Use `Generator_pmax_sched` and `ESS_pmax_sched` for the availability in each interval; both hold zero before commissioning.
#     `Generator_capacity_sched` and `ESS_capacity_sched` record changes in installed power, such as partial retirements.

## Core field meanings for each 2026 ISP static table.
AREA_ID_TEXT =
    let areas = sort(
            unique([
                (row.nem_region, row.id_area) for row in ParseISP.ISP26_BUS_CONVENTION
            ]);
            by = last,
        )
        labels = ["`$(id)` $(area)" for (area, id) in areas]
        join(labels[1:(end-1)], ", ") * ", and " * labels[end]
    end
static_columns =
    Dict(row.output_table => split(row.columns, ", ") for row in eachrow(static_tables))

FIELD_MEANINGS = Dict(
    "Bus" => [
        "id_bus" => "Bus ID.",
        "active" => "`true` when active.",
        "id_area" => "NEM market-area ID: $(AREA_ID_TEXT).",
        "ref" => "`true` on the bus holding its region's [reference node](../../../editions/output-data-model.md#Reference-node-buses-and-interconnector-losses).",
    ],
    "Demand" => [
        "id_dem" => "Demand ID.",
        "load_" => "Static load in MW; the demand schedules give the time-varying load.",
        "id_bus" => "Connected bus.",
        "active" => "`true` when active.",
        "controllable" => "`true` when controllable.",
        "voll" => "Value of lost load in `\$/MWh` ([convention](../../../editions/output-data-model.md#Demand-VOLL-convention)).",
        "icl" => "`true` on the demand row of each region's reference-node bus, the rows `Demand_icl_poe<poe>_sched` covers.",
    ],
    "DER" => [
        "id_der" => "DER ID.",
        "name" => "DER name.",
        "tech" => "Technology or service, such as `DSP` (demand-side participation).",
        "id_dem" => "Attached demand row.",
        "active" => "`true` when active.",
        "capacity" => "Service capacity in MW.",
        "reduct" => "`true` when the service reduces load.",
        "pred_max" => "Maximum predicted load reduction in MW.",
        "cost_red" => "Load-reduction cost in `\$/MWh`.",
    ],
    "ESS" => [
        "id_ess" => "Storage ID.",
        "tech" => "Technology, such as `BESS` (battery) or `PS` (pumped storage).",
        "type" => "Duration category, such as shallow, medium, or deep.",
        "capacity" => "Rated discharging power per unit in MW; pumped storage can have a higher `lmax`.",
        "investment" => "`true` for a New Entrant whose build the development path decides.",
        "active" => "`true` when active.",
        "id_bus" => "Connected bus.",
        "ch_eff" => "Charging efficiency, as a fraction.",
        "dch_eff" => "Discharging efficiency, as a fraction.",
        "eini" => "Initial stored energy, in percent of `emax`.",
        "emin" => "Minimum stored energy, in percent of `emax`.",
        "emax" => "Maximum stored energy in MWh.",
        "emax_nom" => "Nominal stored energy in MWh before the generic BESS lifetime-average derating; 0 for New Entrant BESS, whose energy is in the schedules; empty without that derating.",
        "emax_derating_ann" => "AEMO annual energy degradation, as a fraction per year; empty without that derating.",
        "emax_derating_const" => "Constant lifetime-average energy derating, as a fraction, so `emax = emax_nom × (1 - emax_derating_const)`; empty without that derating.",
        "pmin" => "Minimum discharging power per unit in MW.",
        "pmax" => "Available discharging power per unit in MW; rated power for unrated and unbuilt units.",
        "lmin" => "Minimum charging power per unit in MW.",
        "lmax" => "Maximum charging power per unit in MW.",
        "fullout" => "Full forced-outage rate, as a fraction of time.",
        "partialout" => "Partial forced-outage rate, as a fraction of time.",
        "mttrfull" => "Mean time to repair a full outage, in hours.",
        "mttrpart" => "Mean time to repair a partial outage, in hours.",
        "n" => "Existing units of named storage; New Entrant and aggregate rows have 1, even at 0 MW.",
        "ffr" => "Fast frequency response flag.",
        "pfr" => "Primary frequency response flag.",
        "res2" => "Secondary reserve flag.",
        "res3" => "Tertiary or regulation reserve flag.",
        "powerfactor" => "Power factor.",
        "contingency" => "Contingency.",
    ],
    "Generator" => [
        "id_gen" => "Generator ID.",
        "fuel" => "Fuel category.",
        "fuel_backup" => "List of fuels burnt instead of `fuel`, empty when none. Gas offtake limits count natural gas only, and no source limits liquid fuel.",
        "tech" => "Technology.",
        "type" => "Type or planning classification.",
        "forate" => "Aggregate forced-outage parameter.",
        "fullout" => "Full forced-outage rate, as a fraction of time.",
        "partialout" => "Partial forced-outage rate, as a fraction of time.",
        "derate" => "Capacity lost in a partial outage, as a fraction of rating; `0.2` leaves 80%.",
        "mttrfull" => "Mean time to repair a full outage, in hours.",
        "mttrpart" => "Mean time to repair a partial outage, in hours.",
        "id_bus" => "Connected bus.",
        "capacity" => "Installed nameplate power per unit in MW (IASR `Maximum capacity` sheet for named generators).",
        "pmin" => "Minimum output per unit in MW.",
        "pmax" => "Available output per unit in MW; nameplate power for unrated and unbuilt units.",
        "rup" => "Ramp-up rate in MW/min.",
        "rdw" => "Ramp-down rate in MW/min.",
        "investment" => "`true` for a New Entrant whose build the development path decides.",
        "active" => "`true` when active.",
        "cvar" => "Variable cost in `\$/MWh`.",
        "cfuel" => "Fuel cost in `\$/GJ`.",
        "cvom" => "Variable operation and maintenance cost in `\$/MWh`.",
        "cfom" => "Fixed operation and maintenance cost in `\$/MW/yr`.",
        "co2" => "CO2 emissions intensity in kgCO2/MWh.",
        "hrate" => "Heat rate in GJ/MWh.",
        "aux" => "[Auxiliary load](#Generator-auxiliary-load) in percent of generation.",
        "pfrmax" => "Frequency-response headroom in MW.",
        "ffr" => "Fast frequency response flag.",
        "pfr" => "Primary frequency response flag.",
        "res2" => "Secondary reserve flag.",
        "res3" => "Tertiary or regulation reserve flag.",
        "n" => "Existing units of a named generator; thermal New Entrants have 0, and each wind, solar, or rooftop PV aggregate has 1.",
        "down_time" => "Minimum down time in hours.",
        "up_time" => "Minimum up time in hours.",
        "start_up_cost" => "Startup cost in dollars.",
        "shut_down_cost" => "Shutdown cost in dollars.",
        "start_up_time" => "Startup time in hours.",
        "shut_down_time" => "Shutdown time in hours.",
        "emax" => "Stored energy per unit in MWh for hydro ([how it is filled](hydro-storage-and-cascades.md#How-Generator.emax-is-filled)).",
        "powerfactor" => "Power factor.",
        "contingency" => "Contingency.",
    ],
    "Line" => [
        "id_lin" => "Line or transfer-corridor ID.",
        "tech" => "Technology.",
        "capacity" => "Maximum capacity in MW.",
        "id_bus_from" => "[Forward origin bus](../analyses/network-map.md#Line-endpoint-coordinates).",
        "id_bus_to" => "Forward destination bus.",
        "investment" => "`true` for an investment record.",
        "active" => "`true` when active.",
        "fwcap" => "[Maximum forward transfer](sources/inputs_and_assumptions/network-capability.md#Flow-path-transfer-capability) per unit in MW.",
        "rvcap" => "Maximum reverse transfer per unit in MW.",
        "fullout" => "[Unplanned full-outage rate](sources/inputs_and_assumptions/transmission-reliability.md#Transmission-unplanned-outage-rates) of one credible contingency, as a fraction of time.",
        "mttrfull" => "Mean time to repair after the contingency, in hours.",
        "n" => "Maximum line units or parallel elements available.",
        "n_tl" => "Parallel transmission lines crossing the flow-path boundary ([counting rules](#Line-and-circuit-counts)).",
        "n_cir" => "Parallel circuits on those lines ([counting rules](#Line-and-circuit-counts)).",
    ],
    "EVVPP" => [
        "id_evvpp" => "Coordinated EV charging ID.",
        "name" => "`EVVPP_<subregion>`, one row per bus.",
        "id_bus" => "Charging bus.",
        "active" => "`true` when active.",
        "lmax" => "0 MW; `EVVPP_lmax_sched` gives the charging power limit.",
        "energy" => "0 MWh; `EVVPP_energy_sched` gives the energy to serve.",
    ],
    "Electrolyser" => [
        "id_ely" => "Electrolyser ID.",
        "name" => "`Purchaser` name in the 2026 ISP PLEXOS models.",
        "type" => "`BASELOAD` for a fixed load; `DOMESTIC` or `COMMODITIES` for a flexible electrolyser making domestic or green-commodity hydrogen.",
        "id_bus" => "Supply bus.",
        "id_rez" => "Renewable energy zone, such as `N3`.",
        "id_hdem" => "Hydrogen demand that a flexible electrolyser serves, repeated on each member row; empty for baseload rows.",
    ],
)

function field_glossary(table)
    haskey(static_columns, table) || error("unknown static table `$table`")
    live = Set(static_columns[table])
    rows = Vector{String}[]
    for (field, meaning) in FIELD_MEANINGS[table]
        field in live || error("`$table.$field` is documented but is not a column")
        push!(rows, ["`$field`", meaning])
    end
    (
        (headers, body) -> DataFrame([
            header => [row[index] for row in body] for (index, header) in enumerate(headers)
        ])
    )(
        ["Field", "Meaning"],
        rows,
    )
end
nothing #hide

# ### `Bus`

field_glossary("Bus")

# ### `Demand`

field_glossary("Demand")

# ### `DER`
#
# [2026 ISP: Demand reductions in `DER`](../../../editions/isp2026-der.md) explains the DSP and EV rows and how a model uses them.

field_glossary("DER")
#-

let der = ParseISP.read_table(dataset_root, "DER")
    response = der.cost_red[endswith.(der.name, "_DSP_BANDRR")]
    ev = der.cost_red[der.tech .== "EV"]
    @assert response == fill(43_060, 5) #hide
    @assert ev == fill(43_060, 15) #hide
    price = only(unique(vcat(response, ev)))
    ParseISPDocUtils.RawMarkdown(
        "The $(length(response)) regional reliability response rows and $(length(ev)) " *
        "subregional EV rows share a `cost_red` of $(Int(price)) AUD/MWh.",
    )
end

# ### `ESS`

field_glossary("ESS")

# #### Generic BESS energy derating
#
# Generic New Entrant BESS rows have static `emax` and `emax_nom` of 0.
# `ESS_emax_sched` holds AEMO's lifetime-average effective energy, and nominal energy on a date is `ESS_pmax_sched` × duration.
# `emax_derating_ann` and `emax_derating_const` hold the factors by duration from the 2025 Inputs, Assumptions and Scenarios Report (p. 143) and the 2026 PLEXOS model.

ParseISPDocUtils.bess_derating_table(ParseISP._ISP26_NEW_ENTRANT_BESS_ENERGY_CONTRACT)

# ### `Generator`

field_glossary("Generator")

# ### `Line`

field_glossary("Line")

# #### Line and circuit counts
#
# `n_tl` starts from the lines the IASR [Network representation](sources/inputs_and_assumptions/network-representation.md#Sub-regional-flow-path-representation) table `Network representation!B5:C22` lists for the flow path, without the circuit it marks normally open (Singleton-Rothbury 132 kV on CNSW-SNW).
# A line marked "-post" a project (Sydenham-Bulgana 500 kV, post Western Renewables Link) joins the counts on that project's commissioning date, through `Line_n_tl_sched` and `Line_n_cir_sched`.
# The SNSW-CNSW row lists no HumeLink line; its schedules add HumeLink's two crossing circuits, Maragle-Bannaby and Gugaa-Bannaby, on HumeLink's commissioning date.
# An augmentation option adds the crossing lines in its `Augmentation description` in the [Flow path augmentation options](sources/inputs_and_assumptions/flow-path-augmentation-options.md) table `Flow path augmentation options!B11:Q127`, less those it removes, judged by the side of the boundary each named substation lies on.
# A route built in sections counts once and an HVDC link as one line; works inside one sub-region, transformers, and reactive plant add none.
# CQ-NQ Option 4 replaces two crossing single-circuit lines with one double-circuit line, so it gives -1.
# A corridor's count is its flow-path row plus each option built on it.
#
# `n_cir` takes the "(N circuits)" count beside each flow-path line, and an HVDC cable is one line and one circuit.
# For an option, a double-circuit or DCST line gives two circuits, and a single-circuit or SCST line or an HVDC link one; stringing a circuit on existing towers, or rebuilding a crossing single-circuit line as a double circuit, adds one.
# Both counts are empty where the description does not settle them.

# ### `EVVPP`

field_glossary("EVVPP")

# ### `Electrolyser`

field_glossary("Electrolyser")

# [Output data model](../../../editions/output-data-model.md#Electrolysers-and-arc-furnaces) explains how a model uses the `Electrolyser` schedules.

# A full outage removes the unit from service.
# A partial outage leaves it at a reduced capability set by the partial-outage and derating fields.
# Mean time to repair is the average restoration time after each outage state.
# [Output data model](../../../editions/output-data-model.md#Capacity-schedules-and-nullable-ESS-fields) lists which `ESS` fields can be empty.

# ## Using the output tables
#
# - A schedule overlays its static table. To rebuild a system state, select the scenario and timestamp, join the schedule to its static table, and replace only the scheduled quantity.
# - ID columns, not row order, link the tables.
# - `scenario` and `date` are part of every schedule key, even when an analysis shows one scenario or period.
# - Power, transfer limits, and inflow rates are in MW, storage and EV charging energy in MWh, data-centre annual energy in TWh, and unit-count schedules in counts.
#
# !!! danger "Solar and wind availability"
#     Do not normalise solar and wind schedules by static `Generator.pmax` without the modelling convention in [Assumptions and scope](@ref).
