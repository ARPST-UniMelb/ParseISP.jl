include("structures/ParseISPstructures-df.jl")

"""An ISP edition. Pass `ISP24()`, `ISP26()`, or `ISPLatest()` as `edition`."""
abstract type ISPEdition end
"""The 2024 ISP."""
struct ISP24 <: ISPEdition end
"""The 2026 ISP."""
struct ISP26 <: ISPEdition end
"""The newest ISP edition type, an alias of `ISP26`."""
const ISPLatest = ISP26

_isp_year(::ISP24) = 2024
_isp_year(::ISP26) = 2026

export ParseISPtimeStatic, ParseISPtimeVarying, ParseISPtimeConfig, ISP24, ISP26, ISPLatest
