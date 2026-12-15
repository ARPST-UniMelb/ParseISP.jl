# AEMO, 2024 ISP PLEXOS Model Instructions, p. 6, Table 1:
# https://aemo.com.au/-/media/files/major-publications/isp/2024/supporting-materials/2024-isp-plexos-model-instructions.pdf?la=en
# Tokens name the financial-year ending year: 2015 means FY2014-15. FY2029-30 starts the
# 14-year cycle; FY2024-25 to FY2028-29 take its last five years, and the list ends with
# FY2051-52.
const ISP24_REFTRACE4006_SEQUENCE = (
    (reference = 2015, hydro = "2007 (Dry)", vre = 2015),
    ((reference = y, hydro = y, vre = y) for y = 2011:2023)...,
)

const ISP24_REFTRACE4006_FAMILIES = (
    demand = (clock = :reference, mode = :compose),
    solar = (clock = :vre, mode = :compose),
    wind = (clock = :vre, mode = :compose),
    rooftop_pv = (clock = :reference, mode = :compose),
    hydro = (clock = :hydro, mode = :official),
)

_isp_reftrace(::Val{2024}) = (
    reference_year = 4006,
    first_financial_year = 2024,
    last_financial_year = 2051,
    cycle_start = 2029,
    sequence = ISP24_REFTRACE4006_SEQUENCE,
    families = ISP24_REFTRACE4006_FAMILIES,
)
