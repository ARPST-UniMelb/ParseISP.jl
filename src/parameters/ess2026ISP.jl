#! format: off
# NOTE: The released 2026 ISP PLEXOS models decide which New Entrant storage options
# each scenario can build. An option is buildable once its `Max Units Built` turns
# positive, from that property's effective date. Each entry copies one such option
# from `2026 ISP <scenario> Model.xml`; `scenarios` lists the scenario IDs
# (1 Slower Growth, 2 Step Change, 3 Accelerated Transition) whose model enables it.
# A Summary Mapping candidate not listed for a scenario is not buildable there:
# Summary Mapping is a candidate catalogue, and development lead time filtering
# leaves some options out of a scenario's model (AEMO 2025 ISP Methodology §2.4.4).
# NOTE: The Core outlook sets how much New Entrant storage exists; this map only
# chooses which options can hold it, so the models' `Max Units Built` and
# `Max Power` sizes are not copied. Dropping them leaves every released scenario's
# reconstruction unchanged.
# NOTE: SNW Pumped Hydro 24 h and 48 h and V3 Battery 2 h and 8 h have no
# `Max Units Built` in any released model; they stay available with no start date.
# NOTE: MN1, NQ2, NSA1, SQ1 and SWQLD1 options exist only in the PLEXOS models, not
# in Summary Mapping; their subregion is the option's single PLEXOS Node membership.
const ISP26_NEW_ENTRANT_STORAGE_OPTIONS = [
    (asset_key = "CNSW Battery - 2h",       subregion = "CNSW", family = "BESS", duration_hours =  2.0, available_from = Date(2027, 7, 1),  scenarios = (1,)),
    (asset_key = "N3 Battery - 2h",         subregion = "CNSW", family = "BESS", duration_hours =  2.0, available_from = Date(2027, 7, 1),  scenarios = (1, 2, 3)),
    (asset_key = "CNSW Battery - 8h",       subregion = "CNSW", family = "BESS", duration_hours =  8.0, available_from = Date(2028, 7, 1),  scenarios = (1, 2, 3)),
    (asset_key = "N3 Battery - 8h",         subregion = "CNSW", family = "BESS", duration_hours =  8.0, available_from = Date(2028, 7, 1),  scenarios = (3,)),
    (asset_key = "N9a Battery - 8h",        subregion = "CNSW", family = "BESS", duration_hours =  8.0, available_from = Date(2028, 7, 1),  scenarios = (1, 2, 3)),
    (asset_key = "CNSW Pumped Hydro - 24h", subregion = "CNSW", family = "PHES", duration_hours = 24.0, available_from = Date(2035, 7, 1),  scenarios = (1, 2, 3)),
    (asset_key = "CQ Battery - 4h",         subregion = "CQ",   family = "BESS", duration_hours =  4.0, available_from = Date(2028, 7, 1),  scenarios = (2,)),
    (asset_key = "CQ Battery - 8h",         subregion = "CQ",   family = "BESS", duration_hours =  8.0, available_from = Date(2028, 7, 1),  scenarios = (1, 2, 3)),
    (asset_key = "Q4 Battery - 8h",         subregion = "CQ",   family = "BESS", duration_hours =  8.0, available_from = Date(2028, 7, 1),  scenarios = (2, 3)),
    (asset_key = "Q5 Battery - 8h",         subregion = "CQ",   family = "BESS", duration_hours =  8.0, available_from = Date(2028, 7, 1),  scenarios = (3,)),
    (asset_key = "CQ Pumped Hydro - 24h",   subregion = "CQ",   family = "PHES", duration_hours = 24.0, available_from = Date(2035, 7, 1),  scenarios = (1, 2, 3)),
    (asset_key = "CSA Battery - 2h",        subregion = "CSA",  family = "BESS", duration_hours =  2.0, available_from = Date(2027, 7, 1),  scenarios = (1, 2, 3)),
    (asset_key = "CSA Battery - 4h",        subregion = "CSA",  family = "BESS", duration_hours =  4.0, available_from = Date(2028, 7, 1),  scenarios = (1, 2, 3)),
    (asset_key = "CSA Battery - 8h",        subregion = "CSA",  family = "BESS", duration_hours =  8.0, available_from = Date(2028, 7, 1),  scenarios = (1, 2, 3)),
    (asset_key = "MN1 Battery - 8h",        subregion = "CSA",  family = "BESS", duration_hours =  8.0, available_from = Date(2028, 7, 1),  scenarios = (1, 2, 3)),
    (asset_key = "S4 Battery - 8h",         subregion = "CSA",  family = "BESS", duration_hours =  8.0, available_from = Date(2028, 7, 1),  scenarios = (3,)),
    (asset_key = "GG Battery - 4h",         subregion = "GG",   family = "BESS", duration_hours =  4.0, available_from = Date(2028, 7, 1),  scenarios = (2,)),
    (asset_key = "GG Battery - 8h",         subregion = "GG",   family = "BESS", duration_hours =  8.0, available_from = Date(2028, 7, 1),  scenarios = (1, 2, 3)),
    (asset_key = "MEL Battery - 2h",        subregion = "MEL",  family = "BESS", duration_hours =  2.0, available_from = Date(2027, 7, 1),  scenarios = (1, 2, 3)),
    (asset_key = "MEL Battery - 4h",        subregion = "MEL",  family = "BESS", duration_hours =  4.0, available_from = Date(2027, 7, 1),  scenarios = (1, 2, 3)),
    (asset_key = "N2 Battery - 2h",         subregion = "NNSW", family = "BESS", duration_hours =  2.0, available_from = Date(2027, 7, 1),  scenarios = (1, 2, 3)),
    (asset_key = "N1 Battery - 8h",         subregion = "NNSW", family = "BESS", duration_hours =  8.0, available_from = Date(2028, 7, 1),  scenarios = (3,)),
    (asset_key = "N2 Battery - 8h",         subregion = "NNSW", family = "BESS", duration_hours =  8.0, available_from = Date(2028, 7, 1),  scenarios = (1, 2, 3)),
    (asset_key = "NNSW Battery - 8h",       subregion = "NNSW", family = "BESS", duration_hours =  8.0, available_from = Date(2028, 7, 1),  scenarios = (1, 2, 3)),
    (asset_key = "NNSW Pumped Hydro - 24h", subregion = "NNSW", family = "PHES", duration_hours = 24.0, available_from = Date(2035, 7, 1),  scenarios = (1, 2, 3)),
    (asset_key = "NQ Battery - 8h",         subregion = "NQ",   family = "BESS", duration_hours =  8.0, available_from = Date(2028, 7, 1),  scenarios = (3,)),
    (asset_key = "NQ2 Battery - 8h",        subregion = "NQ",   family = "BESS", duration_hours =  8.0, available_from = Date(2028, 7, 1),  scenarios = (3,)),
    (asset_key = "NSA Battery - 4h",        subregion = "NSA",  family = "BESS", duration_hours =  4.0, available_from = Date(2028, 7, 1),  scenarios = (1, 2)),
    (asset_key = "NSA Battery - 8h",        subregion = "NSA",  family = "BESS", duration_hours =  8.0, available_from = Date(2028, 7, 1),  scenarios = (1, 2, 3)),
    (asset_key = "NSA1 Battery - 8h",       subregion = "NSA",  family = "BESS", duration_hours =  8.0, available_from = Date(2028, 7, 1),  scenarios = (2, 3)),
    (asset_key = "S8 Battery - 8h",         subregion = "NSA",  family = "BESS", duration_hours =  8.0, available_from = Date(2028, 7, 1),  scenarios = (3,)),
    (asset_key = "SESA Battery - 8h",       subregion = "SESA", family = "BESS", duration_hours =  8.0, available_from = Date(2028, 7, 1),  scenarios = (3,)),
    (asset_key = "SEV Battery - 4h",        subregion = "SEV",  family = "BESS", duration_hours =  4.0, available_from = Date(2028, 7, 1),  scenarios = (2,)),
    (asset_key = "N5 Battery - 2h",         subregion = "SNSW", family = "BESS", duration_hours =  2.0, available_from = Date(2027, 7, 1),  scenarios = (1, 2, 3)),
    (asset_key = "N4 Battery - 8h",         subregion = "SNSW", family = "BESS", duration_hours =  8.0, available_from = Date(2028, 7, 1),  scenarios = (1,)),
    (asset_key = "N5 Battery - 8h",         subregion = "SNSW", family = "BESS", duration_hours =  8.0, available_from = Date(2028, 7, 1),  scenarios = (1, 2, 3)),
    (asset_key = "SNSW Battery - 8h",       subregion = "SNSW", family = "BESS", duration_hours =  8.0, available_from = Date(2028, 7, 1),  scenarios = (1, 2, 3)),
    (asset_key = "SNW Battery - 2h",        subregion = "SNW",  family = "BESS", duration_hours =  2.0, available_from = Date(2027, 7, 1),  scenarios = (1, 2, 3)),
    (asset_key = "SNW Battery - 4h",        subregion = "SNW",  family = "BESS", duration_hours =  4.0, available_from = Date(2027, 7, 1),  scenarios = (1, 2, 3)),
    (asset_key = "N9b Battery - 8h",        subregion = "SNW",  family = "BESS", duration_hours =  8.0, available_from = Date(2028, 7, 1),  scenarios = (1, 2, 3)),
    (asset_key = "SNW Battery - 8h",        subregion = "SNW",  family = "BESS", duration_hours =  8.0, available_from = Date(2028, 7, 1),  scenarios = (1, 2, 3)),
    (asset_key = "SNW Pumped Hydro - 24h",  subregion = "SNW",  family = "PHES", duration_hours = 24.0, available_from = nothing,           scenarios = (1, 2, 3)),
    (asset_key = "SNW Pumped Hydro - 48h",  subregion = "SNW",  family = "PHES", duration_hours = 48.0, available_from = nothing,           scenarios = (1, 2, 3)),
    (asset_key = "SQ Battery - 4h",         subregion = "SQ",   family = "BESS", duration_hours =  4.0, available_from = Date(2027, 7, 1),  scenarios = (1, 2, 3)),
    (asset_key = "SQ Battery - 8h",         subregion = "SQ",   family = "BESS", duration_hours =  8.0, available_from = Date(2028, 7, 1),  scenarios = (3,)),
    (asset_key = "SQ1 Battery - 8h",        subregion = "SQ",   family = "BESS", duration_hours =  8.0, available_from = Date(2028, 7, 1),  scenarios = (3,)),
    (asset_key = "SWQLD1 Battery - 8h",     subregion = "SQ",   family = "BESS", duration_hours =  8.0, available_from = Date(2028, 7, 1),  scenarios = (2, 3)),
    (asset_key = "T3 Battery - 2h",         subregion = "TAS",  family = "BESS", duration_hours =  2.0, available_from = Date(2027, 7, 1),  scenarios = (1, 2, 3)),
    (asset_key = "TAS Battery - 4h",        subregion = "TAS",  family = "BESS", duration_hours =  4.0, available_from = Date(2027, 7, 1),  scenarios = (1, 2, 3)),
    (asset_key = "T3 Battery - 8h",         subregion = "TAS",  family = "BESS", duration_hours =  8.0, available_from = Date(2028, 7, 1),  scenarios = (1, 2, 3)),
    (asset_key = "BOTN - Cethana - 20h",    subregion = "TAS",  family = "PHES", duration_hours = 20.0, available_from = Date(2035, 7, 1),  scenarios = (1, 2, 3)),
    (asset_key = "TAS Pumped Hydro - 24h",  subregion = "TAS",  family = "PHES", duration_hours = 24.0, available_from = Date(2035, 7, 1),  scenarios = (1, 2, 3)),
    (asset_key = "TAS Pumped Hydro - 48h",  subregion = "TAS",  family = "PHES", duration_hours = 48.0, available_from = Date(2035, 7, 1),  scenarios = (3,)),
    (asset_key = "V3 Battery - 2h",         subregion = "WNV",  family = "BESS", duration_hours =  2.0, available_from = nothing,           scenarios = (1, 2, 3)),
    (asset_key = "V2 Battery - 8h",         subregion = "WNV",  family = "BESS", duration_hours =  8.0, available_from = Date(2028, 7, 1),  scenarios = (3,)),
    (asset_key = "V3 Battery - 8h",         subregion = "WNV",  family = "BESS", duration_hours =  8.0, available_from = nothing,           scenarios = (1, 2, 3)),
    (asset_key = "V4 Battery - 8h",         subregion = "WNV",  family = "BESS", duration_hours =  8.0, available_from = Date(2028, 7, 1),  scenarios = (3,)),
    (asset_key = "WNV Battery - 8h",        subregion = "WNV",  family = "BESS", duration_hours =  8.0, available_from = Date(2028, 7, 1),  scenarios = (1, 2, 3)),
    (asset_key = "WNV Pumped Hydro - 24h",  subregion = "WNV",  family = "PHES", duration_hours = 24.0, available_from = Date(2035, 7, 1),  scenarios = (1, 2, 3)),
]
#! format: on
