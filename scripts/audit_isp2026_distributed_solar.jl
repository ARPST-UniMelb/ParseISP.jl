#!/usr/bin/env julia

# Maintainer-facing full-horizon 2026 ISP Core audit.
# This script reads an already-populated local source tree. It never invokes
# ParseISP downloaders or builders, and a missing source tree is an error.

using DataFrames
using ParseISP

const CORE_SCENARIOS = [1, 2, 3]
const CORE_SUBREGIONS = [
    "CNSW",
    "CQ",
    "CSA",
    "GG",
    "MEL",
    "NNSW",
    "NQ",
    "NSA",
    "SESA",
    "SEV",
    "SNSW",
    "SNW",
    "SQ",
    "TAS",
    "WNV",
]
const POSITIVE_ODR_SUBREGIONS = Set([
    "CNSW",
    "CQ",
    "CSA",
    "GG",
    "MEL",
    "NNSW",
    "NSA",
    "SEV",
    "SNSW",
    "SNW",
    "SQ",
    "TAS",
    "WNV",
])
const DEFAULT_DATA_ROOT = joinpath(@__DIR__, "..", "data", "ISP26", "pisp-downloads")

function parse_data_root(args::Vector{String})
    isempty(args) && return abspath(DEFAULT_DATA_ROOT)
    length(args) == 2 && args[1] == "--data-root" || error(
        "usage: julia --project=. scripts/audit_isp2026_distributed_solar.jl " *
        "[--data-root PATH]",
    )
    return abspath(args[2])
end

function build_audit_static()
    ts = ParseISP.ParseISPtimeStatic()
    ts.bus = DataFrame(name = CORE_SUBREGIONS, subregion = CORE_SUBREGIONS)
    ts.gen = DataFrame(
        name = vcat(
            ["LSPV_$subregion" for subregion in CORE_SUBREGIONS],
            ["WIND_$subregion" for subregion in CORE_SUBREGIONS],
        ),
        id_gen = collect(1:(2*length(CORE_SUBREGIONS))),
        active = fill(true, 2 * length(CORE_SUBREGIONS)),
    )
    return ts
end

function source_financial_years(table::DataFrame)
    return sort!(
        Int[
            parse(Int, first(split(column, "-"))) for
            column in names(table) if occursin(r"^\d{4}-\d{2}$", column)
        ],
    )
end

function require(condition::Bool, message::AbstractString)
    condition || error(message)
end

function run_audit(data_root::AbstractString)
    isdir(data_root) ||
        error("local 2026 ISP data root does not exist: $(relpath(data_root))")
    root = realpath(data_root)

    # These are the three released Core scenarios; sensitivities are separate
    # cases and are intentionally not included in this census.
    core_years = Dict{Int,Vector{Int}}()
    for scenario in CORE_SCENARIOS
        core = ParseISP.read_isp2026_core_workbook(root, scenario)
        capacity_years =
            source_financial_years(ParseISP.read_isp2026_core_outlook(core, :capacity))
        rez_years =
            source_financial_years(ParseISP.read_isp2026_core_outlook(core, :rez_capacity))
        core_years[scenario] = sort!(intersect(capacity_years, rez_years))
    end
    shared_years = core_years[first(CORE_SCENARIOS)]
    for scenario in CORE_SCENARIOS[2:end]
        require(
            core_years[scenario] == shared_years,
            "Core scenarios do not share the same financial-year columns",
        )
    end

    normalized = ParseISP.load_isp2026_utility_vre_schedule_inputs(
        root,
        build_audit_static(),
        CORE_SCENARIOS;
        reference_year = 2017,
        target_years = nothing,
        offshore_limits = ParseISP._isp_offshore_build_limits(
            root,
            ISP26(),
            CORE_SCENARIOS,
        ),
    )
    census = normalized.provenance.distributed_solar_census

    expected_keys = Set(
        (scenario, financial_year_start, subregion) for scenario in CORE_SCENARIOS for
        financial_year_start in shared_years for subregion in CORE_SUBREGIONS
    )
    actual_keys = Set(
        (Int(row.scenario), Int(row.financial_year_start), String(row.subregion)) for
        row in eachrow(census)
    )
    require(
        nrow(census) == length(actual_keys),
        "distributed-solar census contains duplicate scenario/FY/subregion rows",
    )
    missing_keys = setdiff(expected_keys, actual_keys)
    extra_keys = setdiff(actual_keys, expected_keys)
    require(
        isempty(missing_keys) && isempty(extra_keys),
        "distributed-solar census does not cover exactly every Core scenario, " *
        "shared financial year, and expected subregion " *
        "(missing $(length(missing_keys)), extra $(length(extra_keys)))",
    )

    positive_subregions = Set(census.subregion[census.derived_capacity_mw .> 0.0])
    require(
        positive_subregions == POSITIVE_ODR_SUBREGIONS,
        "positive ODR subregion set changed: $(sort!(collect(positive_subregions)))",
    )

    csa = census[
        (census.scenario .== 3) .& (census.financial_year_start .== 2026) .& (census.subregion .== "CSA"),
        :,
    ]
    require(nrow(csa) == 1, "missing Accelerated Transition CSA FY2026-27 census row")
    require(
        only(csa.project_capacity_mw) == 90.6,
        "CSA FY2026-27 project capacity no longer reconciles to 90.6 MW",
    )
    require(
        only(csa.derived_capacity_mw) == 0.0,
        "CSA FY2026-27 should have zero derived ODR capacity",
    )

    nnsw = census[
        (census.scenario .== 3) .& (census.financial_year_start .== 2038) .& (census.subregion .== "NNSW"),
        :,
    ]
    require(nrow(nnsw) == 1, "missing Accelerated Transition NNSW FY2038-39 census row")
    require(
        isapprox(only(nnsw.derived_capacity_mw), 1353.8790228; atol = 1e-6),
        "NNSW FY2038-39 derived ODR capacity changed",
    )

    dr_rows = normalized.rez_targets[
        startswith.(
            String.(normalized.rez_targets.rez),
            "Distributed_Resources_",
        ) .& (normalized.rez_targets.scenario .== 3) .& (normalized.rez_targets.financial_year_start .== 2035),
        :,
    ]
    snw = dr_rows[dr_rows.subregion .== "SNW", :]
    require(
        nrow(snw) == 1 && only(snw.financial_year_start) == 2035,
        "missing Accelerated Transition SNW FY2035-36 ODR target",
    )
    require(
        isapprox(only(snw.capacity_mw), 890.0; rtol = 1e-3),
        "SNW FY2035-36 ODR target changed",
    )
    tas = dr_rows[dr_rows.subregion .== "TAS", :]
    require(nrow(tas) == 1, "missing Accelerated Transition TAS FY2035-36 ODR target")
    require(
        isapprox(only(tas.capacity_mw), 448.7; rtol = 2e-3),
        "TAS FY2035-36 ODR target changed",
    )
    require(
        !any(dr_rows.fallback_average),
        "Distributed Resources targets entered the fallback average pool",
    )
    non_dr = normalized.rez_targets[
        .!startswith.(String.(normalized.rez_targets.rez), "Distributed_Resources_"),
        :,
    ]
    require(
        all(non_dr.fallback_average),
        "ordinary REZ targets are not fallback-average eligible",
    )

    println(
        "PASS: $(length(CORE_SCENARIOS)) Core scenarios × $(length(shared_years)) " *
        "shared financial years × $(length(CORE_SUBREGIONS)) subregions",
    )
    return nothing
end

run_audit(parse_data_root(ARGS))
