# Tests for scripts/ tooling itself (not `src/`). Not run by `Pkg.test()`;
# invoke directly:
#
#   julia --project=. scripts/test/runtests.jl

using Test
include(joinpath(@__DIR__, "test_pipeline_regression_2026.jl"))

include(joinpath(@__DIR__, "test_generate_isp_source_manifest.jl"))
