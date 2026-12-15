#! format: off
# Mapping of ParseISP hydro generator name to Hydro files (4006)
TRACE_FILE_BY_HYDRO_STATION = Dict(
    "Barron Gorge" => "MaxEnergyYear_LT_RefYear4006",
    "Bastyan" => "MonthlyNaturalInflow_Anthony_Pieman_RefYear4006",
    "Blowering" => "MaxEnergyYear_LT_RefYear4006",
    "Bogong / MacKay" => "MaxEnergyYear_LT_RefYear4006",
    "Catagunya / Liapootah / Wayatinah" => "MonthlyNaturalInflow_Lower_Derwent_RefYear4006",
    "Cethana" => "MonthlyNaturalInflow_MF_Low_RefYear4006",
    "Dartmouth" => "MaxEnergyYear_LT_RefYear4006",
    "Devils gate" => "MonthlyNaturalInflow_MF_Low_RefYear4006",
    "Eildon" => "MaxEnergyYear_LT_RefYear4006",
    "Fisher" => "MonthlyNaturalInflow_MF_Top_RefYear4006",
    "Gordon" => "MaxEnergyYear_LT_RefYear4006",
    "Guthega" => "MaxEnergyYear_LT_RefYear4006",
    "Hume Dam NSW" => "MaxEnergyYear_LT_RefYear4006",
    "Hume Dam VIC" => "MaxEnergyYear_LT_RefYear4006",
    "John Butters" => "MaxEnergyYear_LT_RefYear4006",
    "Kareeya" => "MaxEnergyYear_LT_RefYear4006",
    "Lake Echo" => "MaxEnergyYear_LT_RefYear4006",
    "Lemonthyme / Wilmot" => "MonthlyNaturalInflow_MF_Top_RefYear4006",
    "Mackintosh" => "MonthlyNaturalInflow_Anthony_Pieman_RefYear4006",
    "Meadowbank" => "MonthlyNaturalInflow_Lower_Derwent_RefYear4006",
    "Murray 1" => "SNOWY_SCHEME",
    "Murray 2" => "SNOWY_SCHEME",
    "Poatina" => "MaxEnergyYear_LT_RefYear4006",
    "Reece" => "MonthlyNaturalInflow_Anthony_Pieman_RefYear4006",
    "Tarraleah" => "MonthlyNaturalInflow_Tarraleah_RefYear4006",
    "Trevallyn" => "MaxEnergyYear_LT_RefYear4006",
    "Tribute" => "MonthlyNaturalInflow_Anthony_Pieman_RefYear4006",
    "Tungatinah" => "MonthlyNaturalInflow_Tungatinah_RefYear4006",
    "Upper Tumut" => "SNOWY_SCHEME",
    "West Kiewa" => "MaxEnergyYear_LT_RefYear4006",
)

# Constraints from MaxEnergyYear_LT
CONSTRAINT_BY_HYDRO_STATION = Dict(
    "Barron Gorge" => "Barron Gorge Constraint",
    "Blowering" => "Blowering Constraint",
    "Bogong / MacKay" => "Bogong - Mackay Constraint",
    "Dartmouth" => "Dartmouth Constraint",
    "Eildon" => "Eildon Constraint",
    "Guthega" => "Guthega Constraint",
    "Gordon" => "HT Annual Storage Constraint",
    "John Butters" => "HT Annual Storage Constraint",
    "Lake Echo" => "HT Annual Storage Constraint",
    "Poatina" => "HT Annual Storage Constraint",
    "Trevallyn" => "HT Annual Storage Constraint",
    "Hume Dam NSW" => "Hume Dam NSW Constraint",
    "Hume Dam VIC" => "Hume Dam VIC Constraint",
    "Kareeya" => "Kareeya Constraint",
    "West Kiewa" => "West Kiewa Constraint"
)

# NOTE: 2024 ISP turns a natural-inflow trace value into an equivalent power
# through the hydraulic expression `density * gravity * head * efficiency`,
# evaluated with a water density of 1000 kg/m^3, a gravitational acceleration of
# 9.81 m/s^2, a head of 100 m, and a conversion efficiency of 0.9.
# NOTE: the head and the efficiency are uniform. Every 2024 ISP hydro asset in
# every scheme is converted with the same 100 m drop and the same 0.9, regardless
# of the station's real head, and neither figure comes from a published AEMO
# input. The `Inflows` column this expression consumes carries no declared unit in
# its own trace file.
# TODO: replace the uniform head and efficiency with the equivalent published
# per-generator coefficient once the 2024 ISP release is confirmed to carry one
# and the resulting change to 2024 ISP output is accepted.
const HYDRO2024_INFLOW_WATER_DENSITY_KG_PER_M3 = 1000.0
const HYDRO2024_INFLOW_GRAVITY_M_PER_S2        = 9.81
const HYDRO2024_INFLOW_UNIFORM_HEAD_M          = 100.0
const HYDRO2024_INFLOW_UNIFORM_EFFICIENCY      = 0.9

# NOTE: AEMO's 2024 ISP PLEXOS model holds the Snowy natural inflow as the storage property
# `Natural Inflow`, in m³/s, on `Murray Pondage` and `Tumut Pondage` only. Each coefficient is
# the released `Efficiency Incr`, in MW per m³/s, of the storage's `Head Storage` generators
# (`MURRAY01` to `MURRAY14`; `TUMUT1_01` to `TUMUT2_04`). Every one of them carries the same
# flat, undated value in all three scenario files. ParseISP reads these storages only for the
# 2022-23 hydrological year, which the IASR Snowy block lacks.
HYDRO2024_SNOWY_EFFICIENCY_MW_PER_M3S = Dict(
    "Murray Pondage" => 7.97904,
    "Tumut Pondage"  => 5.94864,
)

# Dam shares sourced from
# https://www.snowyhydro.com.au/wp-content/uploads/2020/09/SH1771_Snowy-fact-sheet_website.pdf
# https://www.waternsw.com.au/documents/publications/education/our-dams/blowering/Blowering-Dam-Fact-Sheet.pdf
# Shared total is 6428 GL; Snowy scheme from AEMO data is formed by Blowering (1628 GL) and Eucumbene (4800 GL) and
DAM_SHARES = Dict(
    "Blowering" => 1628 / 6428, # Gigalitres
    "Eucumbene" => 4800 / 6428, # Gigalitres
)

# Dams feeding specific generators
HYDRO_DAMS_GENS = Dict(
    "Murray 1" => "Eucumbene",
    "Murray 2" => "Eucumbene",
    "Upper Tumut" => "Eucumbene",
)

SNOWY_HYDRO_GROUPS = Dict(
    "MURRAY" => ["Murray 1", "Murray 2"],
    "TUMUT"  => ["Upper Tumut"]
)

# Dams feeding specific pumped storage units
HYDRO_DAMS_STORAGE = Dict(
    "Tumut 3" => ["Eucumbene", "Blowering"]
)

HYDRO_STORAGE_GEN = Dict(
    "Tumut 3" => "Upper Tumut" # Upper Tumut releases used for Tumut 3 pumping
)
#! format: on
