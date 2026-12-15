#! format: off
# Stable area IDs; the first five retain the NEM numbering shared by both editions.
const AREA_ID_BY_NAME = (QLD = 1, NSW = 2, VIC = 3, TAS = 4, SA = 5, NT = 6)

# Bus names
NAME_BY_BUS = OrderedDict(
    "NQ"    => "Northern Queensland",
    "CQ"    => "Central Queensland",
    "GG"    =>  "Gladstone Grid",
    "SQ"    =>  "Southern Queensland",
    "NNSW"  =>  "Northern New South Wales",
    "CNSW"  =>  "Central New South Wales",
    "SNW"   =>  "Sydney, Newcastle & Wollongong",
    "SNSW"  =>  "Southern New South Wales",
    "VIC"   =>  "Victoria",
    "TAS"   =>  "Tasmania",
    "CSA"   =>  "Central South Australia",
    "SESA"  => "South East South Australia",
)
# Keep generator identity ordering independent of dictionary iteration order.
# This affects `LSPV_`, `WIND_`, and retired-generator IDs.
LARGE_SOLAR_BUS_ORDER = ["CQ", "VIC", "NNSW", "SQ", "CSA", "NQ", "SNSW", "CNSW", "TAS", "SESA"]
LARGE_WIND_BUS_ORDER = ["CQ", "VIC", "NNSW", "SQ", "CSA", "NQ", "SNSW", "CNSW", "TAS", "SESA", "SNW"]
# Buses locations
COORDINATES_BY_BUS = OrderedDict(
    "NQ"    => [-17.79385, 145.5635],       #1
    "CQ"    =>  [-22.82420, 149.40361],     #2
    "GG"    =>  [-23.842948, 151.248803],   #3
    "SQ"    =>  [-27.476625, 153.029934],   #4
    "NNSW"  =>  [-30.504711, 151.652465],   #5
    "CNSW"  =>  [-33.483300, 150.157717],   #6
    "SNW"   =>  [-33.865, 151.209444],      #7
    "SNSW"  =>  [-35.110980, 147.359907],   #8
    "VIC"   =>  [-37.766053, 144.943397],   #9
    "TAS"   =>  [-42.880556, 147.325],      #10
    "CSA"   =>  [-34.80268, 138.52164],     #11
    "SESA"  =>  [-37.60470, 140.8373],      #12
)
# Area display names
NAME_BY_AREA = OrderedDict(
    "QLD"   =>  "Queensland",
    "NSW"   =>  "New South Wales",
    "VIC"   =>  "Victoria",
    "TAS"   =>  "Tasmania",
    "SA"    =>  "South Australia",
    "NT"    =>  "Northern Territory",
)
# Relation between areas and buses
AREA_BY_BUS = OrderedDict(
    "NQ"    =>  "QLD",
    "CQ"    =>  "QLD",
    "GG"    =>  "QLD",
    "SQ"    =>  "QLD",
    "NNSW"  =>  "NSW",
    "CNSW"  =>  "NSW",
    "SNW"   =>  "NSW",
    "SNSW"  =>  "NSW",
    "VIC"   =>  "VIC",
    "TAS"   =>  "TAS",
    "CSA"   =>  "SA",
    "SESA"  => "SA",
)

#IDs of scenarios
ISP24_SCENARIO_NAME_BY_ID = OrderedDict(
    1 => "Progressive Change",
    2 => "Step Change",
    3 => "Green Energy Exports",
)
# Scenarios
ISP24_SCENARIO_ID_BY_NAME = OrderedDict(name => id for (id, name) in ISP24_SCENARIO_NAME_BY_ID)

# Hydro inflow files mapping
ISP24_HYDRO_LABEL_BY_SCENARIO = OrderedDict(
    "Progressive Change"    => "NetZero2050",
    "Step Change"           => "StepChange",
    "Green Energy Exports"  => "HydrogenSuperpower",
)

ISP24_DEMAND_LABEL_BY_SCENARIO = OrderedDict(
    "Progressive Change"    => "PROGRESSIVE_CHANGE",
    "Step Change"           => "STEP_CHANGE",
    "Green Energy Exports"  => "HYDROGEN_EXPORT",
)
#! format: on
