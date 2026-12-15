# AEMO, 2026 ISP PLEXOS Model Instructions, p. 6, Table 1.
# Tokens name the financial-year ending year: 2015 means FY2014-15.
# NOTE: AEMO's published PLEXOS model RefYear5000 files are the authority where
# they differ from Table 1. The published demand, solar and wind files follow
# Table 1 for every asset; the rooftop PV files use 2019 for FY2039-40 and 2018
# for FY2040-41, hence the separate `rooftop_pv` clock.
const ISP26_REFTRACE5000_SEQUENCE = (
    (reference = 2015, hydro = "2007 (Dry)", vre = 2015, rooftop_pv = 2015),
    ((reference = y, hydro = y, vre = y, rooftop_pv = y) for y = 2011:2023)...,
    (reference = 2024, hydro = 2024, vre = 2024, rooftop_pv = 2019),
    (reference = 2025, hydro = 2020, vre = 2025, rooftop_pv = 2018),
)

const ISP26_REFTRACE5000_FAMILIES = (
    demand = (clock = :reference, mode = :compose),
    solar = (clock = :vre, mode = :compose),
    wind = (clock = :vre, mode = :compose),
    rooftop_pv = (clock = :rooftop_pv, mode = :compose),
    regional_demand = (clock = :reference, mode = :compose),
    hydro = (clock = :hydro, mode = :official),
    dnsp = (clock = nothing, mode = :official),
    gas = (clock = nothing, mode = :official),
    load_subtractor = (clock = nothing, mode = :official),
)

_isp_reftrace(::Val{2026}) = (
    reference_year = 5000,
    first_financial_year = 2025,
    last_financial_year = nothing,
    cycle_start = 2025,
    sequence = ISP26_REFTRACE5000_SEQUENCE,
    families = ISP26_REFTRACE5000_FAMILIES,
)
