module ParseISP
using Dates
using SHA
using TOML
using DataFrames
using OrderedCollections
using XLSX
using CSV
using Arrow
import Parquet2
import Tables
export DataFrames

include("ParseISPdatamodel.jl")
include("ParseISPstructures.jl")
include("ParseISPsource_specs.jl")
include("ParseISPsource_manifests.jl")
include("ParseISPutils.jl")
include("ParseISPparameters.jl")
include("ParseISPparsers.jl")
include("ParseISPtrace_parquet.jl")
include("ParseISPoutlook_parquet.jl")
include("ParseISPsynthetic_traces.jl")
include("ParseISPscrappers.jl")

export build_pipeline,
    build_datasets,
    download_reports,
    download_assets,
    download_model,
    download_ISP24_reports,
    download_ISP26_reports,
    download_ISP24_model,
    download_ISP26_model,
    download_isp2024_assets,
    download_isp2026_assets,
    build_ISP24_datasets,
    build_ISP26_datasets,
    merge_rez_to_subregion,
    read_table
end
