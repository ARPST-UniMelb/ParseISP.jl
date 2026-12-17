#! format: off
# NOTE: the released 2026 ISP PLEXOS model states which stations a storage feeds.
# Each entry below is one `Generator -[Head Storage]-> Storage` membership set
# taken from `2026 ISP <scenario> Model.xml`; the three scenario files carry
# identical memberships for all built units (`Hydro Tas NS flexibility` appears
# in Step Change and Accelerated Transition only, listed in
# `HYDRO2026_UNBUILT_HEAD_GENERATORS`). The key is the storage name as the trace
# filename spells it, and the XML spelling follows in a comment wherever the two
# differ. The values are static generator aliases, which the release uses as its
# own generator names.
# NOTE: Tasmania is one released storage, `Hydro TAS` (model XMLs dated 11/09/2026). Its head
# generators are the 45 Tasmanian units below, Lake Echo included, at one `Efficiency Incr` of
# 3.6 MW/m³/s, plus `Hydro Tas NS flexibility` in Step Change and Accelerated Transition. It
# reads `MonthlyNaturalInflow_Tasmania_RefYear5000_Flat.csv`, whose monthly values times 3.6
# give the 2026 ISP workbook `Hydro Scheme Inflows` "Hydro Tasmania Scheme" GWh of the paired
# hydrological year within about 1% a year (r 0.993 to 0.9999 by month).
HYDRO2026_TRACE_GENERATORS = Dict(
    "Blowering"        => ["BLOWERNG"],
    "Dartmouth"        => ["DARTM1"],
    "Eildon"           => ["EILDON1", "EILDON2"],
    "Geehi"            => ["MURRAY01", "MURRAY02", "MURRAY03", "MURRAY04", "MURRAY05",
                           "MURRAY06", "MURRAY07", "MURRAY08", "MURRAY09", "MURRAY10"],
    "Guthega"          => ["GUTHEGA1", "GUTHEGA2"],
    "Hume Dam"         => ["HUMENSW", "HUMEV"],
    "Koombaloomba Dam" => ["KAREEYA1", "KAREEYA2", "KAREEYA3", "KAREEYA4"],         # Koombooloomba Dam
    "Kuranda Weir"     => ["BARRON-1", "BARRON-2"],
    "Tasmania"         => ["BASTYAN", "CA111-1", "CA112-2", "CETHANA", "DEVILS_G", "FISHER",
                           "GO181-1", "GO182-2", "GO183-3", "JBUTTERS", "LI111-1", "LI112-2",
                           "LI113-3", "LK_ECHO", "LM111-1", "MACKNTSH", "MEADOWBK", "PO161-1",
                           "PO162-2", "PO163-3", "PO164-4", "PO165-5", "PO166-6", "REECE1",
                           "REECE2", "TA111-1", "TA111-2", "TA111-3", "TA112-4", "TA112-5",
                           "TA112-6", "TR111-1", "TR111-2", "TR112-3", "TR112-4", "TRIBUTE",
                           "TU111-1", "TU112-2", "TU113-3", "TU114-4", "TU115-5", "WI111-1",
                           "WY111-1", "WY111-2", "WY111-3"],                        # Hydro TAS
    "Tumut"            => ["TUMUT1_01", "TUMUT1_02", "TUMUT1_03", "TUMUT1_04"],
    "Tumut 2"          => ["TUMUT2_01", "TUMUT2_02", "TUMUT2_03", "TUMUT2_04"],
)

# NOTE: an inflow trace value carries the unit `m³/s`, which the released model
# states as `unit_id` 25 on the storage `Natural Inflow` property.
# NOTE: each coefficient below is the released `Efficiency Incr`, property 122 on
# the model's `System -> Generator` collection, whose `unit_id` 120 is `MW/m³/s`.
# The model carries one flat value per generator with no effective dates and no
# bands, the three scenario files agree exactly, and every generator under a
# storage carries the same value, so it is recorded once per storage.
HYDRO2026_TRACE_EFFICIENCY_MW_PER_M3S = Dict(
    "Blowering"        => 0.651,
    "Dartmouth"        => 1.441,
    "Eildon"           => 0.79,
    "Geehi"            => 4.258,
    "Guthega"          => 2.378,
    "Hume Dam"         => 0.24,
    "Koombaloomba Dam" => 3.419,
    "Kuranda Weir"     => 2.32,
    "Tasmania"         => 3.6,
    "Tumut"            => 2.81,
    "Tumut 2"          => 2.433,
)

# NOTE: `Tantangara` is the one released inflow trace whose storage feeds an ESS rather
# than a generator (`Talbingo` feeds an ESS only because ParseISP moves Tumut 3 to ESS,
# see below). It is deliberately absent from both tables above, so it plays no part
# in the shared per-generator apportionment.
# NOTE: `Tantangara`'s `Head Storage` members are `SNO2PH01` to `SNO2PH06`, the six Snowy
# 2.0 units, taken from the same released membership table as the generator groups above.
# NOTE: `Talbingo`'s released members are `TUMUT3_01` to `TUMUT3_06`. ParseISP builds
# Tumut 3 as one pumped-hydro ESS, as in 2024 ISP, so the trace feeds that ESS's alias.
HYDRO2026_ESS_TRACE_GENERATORS = Dict(
    "Tantangara" => ["SNO2PH01", "SNO2PH02", "SNO2PH03", "SNO2PH04", "SNO2PH05", "SNO2PH06"],
    "Talbingo"   => ["Tumut 3"],
)

# NOTE: these are the released `Efficiency Incr` values in MW/m³/s, the same
# `System -> Generator` collection property as the generator coefficients above.
HYDRO2026_ESS_TRACE_EFFICIENCY_MW_PER_M3S = Dict("Tantangara" => 5.713, "Talbingo" => 1.325)

# NOTE: the released model connects storages through water. A generator's `Tail Storage`
# and a `Waterway`'s `Storage From`/`Storage To` memberships carry an upstream storage's
# releases into the storage below. Each entry is upstream => downstream, spelled as the
# trace filenames spell them:
# - Geehi => Murray 2 Pondage: Murray 1 tailrace.
# - Tumut => Tumut 2: Upper Tumut 1 tailrace, `Tumut River Outlet`, `Tumut River Spillway`.
# - Tumut 2 => Talbingo: Upper Tumut 2 tailrace, `Tumut 2 River Outlet`, `Tumut 2 Spillway`.
# - Tantangara => Talbingo: Snowy 2.0 tailrace. The model also offers the unlimited
#   `Indirect - Tantangara to Tumut` waterway; the 2025 IASR (p. 218) expects little transfer
#   to Tumut once Snowy 2.0 runs, so the Snowy 2.0 route is taken for every date.
# The other memberships carry water out of the modelled system or close a pumped loop
# (Shoalhaven, Kidston, Wivenhoe, Talbingo => Jounama Pondage).
HYDRO2026_CASCADE_DOWNSTREAM = Dict(
    "Geehi"            => "Murray 2 Pondage",
    "Tumut"            => "Tumut 2",
    "Tumut 2"          => "Talbingo",
    "Tantangara"       => "Talbingo",
)

# NOTE: `Murray 2 Pondage` is the head storage of `MURRAY11` to `MURRAY14` and has no
# natural inflow trace, so it receives only the water released from Geehi. Its released
# `Efficiency Incr` is 2.493 MW/m³/s.
HYDRO2026_CASCADE_ONLY_GENERATORS = Dict(
    "Murray 2 Pondage" => ["MURRAY11", "MURRAY12", "MURRAY13", "MURRAY14"],
)
HYDRO2026_CASCADE_ONLY_EFFICIENCY_MW_PER_M3S = Dict("Murray 2 Pondage" => 2.493)

# NOTE: `Hydro Tas NS flexibility` is a released PLEXOS-only generator (50 MW from
# 2030-12-01, `Mark-up` 1000) that the workbook does not list, so ParseISP builds no row for
# it. It is a head generator of `Hydro TAS`, and `Hydro TAS`'s water and storage stay with the
# built Tasmanian units.
HYDRO2026_UNBUILT_HEAD_GENERATORS = ["Hydro Tas NS flexibility"]

# NOTE: `MaxEnergyYear_RefYear5000_Flat.csv` names its columns with the same
# aliases the static generator table carries, so annual limits resolve by an
# exact alias join and need no name table. This replaces the constraint-name
# indirection 2024 ISP needs, where five Tasmanian stations share one
# `HT Annual Storage Constraint` column.
# NOTE: eight columns carry a `_summer` or `_winter` suffix on the four Trevallyn
# units. They match no alias, 2024 ISP has no seasonal annual-limit equivalent,
# and the release does not say how they combine with the unsuffixed column.
# TODO: consume the seasonal Trevallyn columns once their relationship to the
# unsuffixed column is stated by a source.
HYDRO2026_MAX_ENERGY_SEASONAL_SUFFIXES = ["_summer", "_winter"]

# NOTE: the 2026 ISP workbook labels every conventional hydro station `Hydro`, so the
# Reservoir / Run-of-River / Pumped-Storage category and turbine type come from the
# 2024 ISP `PROPERTIES_BY_STATION` table. These are the 2026 station names that 2024 ISP spells differently.
ISP24_STATION_BY_ISP26_HYDRO_STATION = Dict(
    "Bogong / Mackay" => "Bogong / MacKay",
    "Devils Gate"     => "Devils gate",
)
# Meadowbank's turbine was replaced with an Andritz Kaplan unit in 2015:
# https://en.wikipedia.org/wiki/Meadowbank_Power_Station
HYDRO2026_TURBINE_OVERRIDES = Dict("Meadowbank" => "Kaplan")
#! format: on
