# Core, IASR, and PLEXOS MW or MWh values that describe the same stock differ by source and
# Float64 noise: up to about 1e-8 MW (Core thermal 1173.89999999 MW against 1173.9 MW of named
# units) and about 1e-12 MWh (Core storage minus named storage). A gap within this tolerance
# is zero; a larger gap is a real disagreement.
const _MW_MWH_TOLERANCE = 1.0e-6

# Dimensionless values from Float64 division or summation (unit counts, energy fractions,
# shares) carry error far below this. A value this close to a rounding boundary or an expected
# value counts as equal to it.
const _RATIO_TOLERANCE = 1.0e-9

# A live map holds the file open, so Windows cannot overwrite, delete, or replace it.
_use_mmap() = !Sys.iswindows()

_read_arrow(path::AbstractString) = Arrow.Table(_use_mmap() ? path : read(path))

const _TABLE_EXTENSIONS = (".arrow", ".parquet", ".csv")

function _table_path(path::AbstractString)::Union{Nothing,String}
    ext = lowercase(last(splitext(path)))
    ext in _TABLE_EXTENSIONS && return isfile(path) ? String(path) : nothing
    for candidate_ext in _TABLE_EXTENSIONS
        candidate = path * candidate_ext
        isfile(candidate) && return candidate
    end
    return nothing
end

"""
    ParseISP.read_table(path::AbstractString) -> DataFrame
    ParseISP.read_table(dir::AbstractString, name::AbstractString) -> DataFrame

Read a ParseISP table into a mutable `DataFrame`. Pass an explicit `.arrow`, `.parquet`, or `.csv` path to require that exact file, or an extension-free stem to resolve `.arrow`, `.parquet`, then `.csv` in order.
"""
function read_table(path::AbstractString)::DataFrame
    resolved = _table_path(path)
    if resolved === nothing
        ext = lowercase(last(splitext(path)))
        msg =
            ext in _TABLE_EXTENSIONS ? "Table file not found: $(path)." :
            isfile(path) ?
            "Unsupported table format: $(path). Expected .arrow, .parquet, or .csv." :
            "Table not found for $(path) (checked .arrow, .parquet, .csv)."
        throw(ArgumentError(msg))
    end
    ext = lowercase(last(splitext(resolved)))
    ext == ".arrow" && return DataFrame(_read_arrow(resolved); copycols = true)
    ext == ".csv" && return CSV.read(resolved, DataFrame; stringtype = String)
    ds = Parquet2.Dataset(resolved; use_mmap = _use_mmap())
    return try
        DataFrame(ds; copycols = true)
    finally
        close(ds)
    end
end

read_table(dir::AbstractString, name::AbstractString)::DataFrame =
    read_table(joinpath(dir, name))

function isp2024_source_paths(; root = @__DIR__)
    spec(id) = source_spec(id, 2024)
    #! format: off
    return (
        isp2019_inputs_workbook  = source_path(root, ISP19_GENERATOR_MIN_UP_SOURCE),
        inputs_workbook          = source_path(root, spec(:network_capability)),
        ev_workbook              = source_path(root, spec(:ev_bev_phev_profile_weekend)),
        model_dir                = normpath(root, "2024 ISP Model"),
        traces_dir               = normpath(root, "Traces/"),
    )
    #! format: on
end

"""
    ParseISP.fill_problem_table_year(tc::ParseISPtimeConfig, year::Int;
        edition::ISPEdition, sce=nothing, tstep=30)

Append January–June and July–December rows to `tc.problem` per selected scenario. Return `nothing`.

Set `edition` to `ISP24()` or `ISP26()`. `sce=nothing` selects all scenarios in ID order. A vector selects and orders IDs within each block. `tstep` is 30 or 60 minutes.
"""
function fill_problem_table_year(
    tc::ParseISPtimeConfig,
    year::Int;
    edition::ISPEdition,
    sce = nothing,
    tstep::Integer = 30,
)
    labels = _isp_scenario_labels(edition)
    scenarios = sce === nothing ? sort!(collect(keys(labels))) : collect(sce)
    rows = build_problem_rows_year(year, scenarios, labels; tstep)
    append!(tc.problem, rows)
    return nothing
end

"""
    ParseISP.fill_problem_table_drange(tc::ParseISPtimeConfig, dstart::DateTime, dend::DateTime;
        edition::ISPEdition, sce=nothing, tstep=30)

Append scenario rows to `tc.problem`, splitting at each 1 July. Return `nothing`.

`dstart` and `dend` are inclusive interval starts aligned to `tstep`. `dend` cannot precede `dstart`.

Set `edition` to `ISP24()` or `ISP26()`. `sce=nothing` selects all scenarios in ID order. A vector selects and orders IDs within each block. `tstep` is 30 or 60 minutes.
"""
function fill_problem_table_drange(
    tc::ParseISPtimeConfig,
    dstart::DateTime,
    dend::DateTime;
    edition::ISPEdition,
    sce = nothing,
    tstep::Integer = 30,
)
    labels = _isp_scenario_labels(edition)
    scenarios = sce === nothing ? sort!(collect(keys(labels))) : collect(sce)
    rows = build_problem_rows_range(dstart, dend, scenarios, labels; tstep)
    append!(tc.problem, rows)
    return nothing
end
