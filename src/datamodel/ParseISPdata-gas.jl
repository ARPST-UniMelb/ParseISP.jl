MOD_GAS_PIPELINE = OrderedDict{String,String}(
    "id_gpip" => "INTEGER PRIMARY KEY",
    "name" => "VARCHAR(225) NOT NULL",
    "alias" => "VARCHAR(225) NULL",
    "status" => "VARCHAR(225) NOT NULL",
    "id_area" => "INTEGER[] NOT NULL",
    "area_name" => "VARCHAR(225)[] NOT NULL",
    "id_area_from" => "INTEGER REFERENCES Area (id_area)",
    "id_area_to" => "INTEGER REFERENCES Area (id_area)",
    "fwcap" => "REAL",
    "rvcap" => "REAL",
    "fwdir" => "VARCHAR(225) NULL",
    "rvdir" => "VARCHAR(225) NULL",
    "cap_raw" => "VARCHAR(225) NULL",
    "fwcvar" => "REAL",
    "rvcvar" => "REAL",
)

MOD_GAS_PROCESSING = OrderedDict{String,String}(
    "id_gprc" => "INTEGER PRIMARY KEY",
    "name" => "VARCHAR(225) NOT NULL",
    "status" => "VARCHAR(225) NOT NULL",
    "location" => "VARCHAR(225) NOT NULL",
    "id_area" => "INTEGER[] NOT NULL",
    "area_name" => "VARCHAR(225)[] NOT NULL",
    "basin" => "VARCHAR(225) NOT NULL",
    "id_gbas" => "INTEGER NULL",
    "capacity" => "REAL",
    "capacity_raw" => "VARCHAR(225) NULL",
)

MOD_GAS_STORAGE = OrderedDict{String,String}(
    "id_gsto" => "INTEGER PRIMARY KEY",
    "name" => "VARCHAR(225) NOT NULL",
    "status" => "VARCHAR(225) NOT NULL",
    "location" => "VARCHAR(225) NOT NULL",
    "id_area" => "INTEGER[] NOT NULL",
    "area_name" => "VARCHAR(225)[] NOT NULL",
    "lmax" => "REAL NOT NULL",
    "pmax" => "REAL",
    "pmax_raw" => "VARCHAR(225) NULL",
    "emax" => "REAL",
    "emax_raw" => "VARCHAR(225) NULL",
)

MOD_GAS_BASIN = OrderedDict{String,String}(
    "id_gbas" => "INTEGER PRIMARY KEY",
    "name" => "VARCHAR(225) NOT NULL",
    "reserves_2p" => "REAL",
    "resources_2c" => "REAL NOT NULL",
    "cprod_2p" => "REAL",
    "cprod_2c" => "REAL",
)

MOD_GAS_OFFTAKE = OrderedDict{String,String}(
    "id_goft" => "INTEGER NOT NULL",
    "name" => "VARCHAR(225) NOT NULL",
    "id_gen" => "INTEGER REFERENCES Generator (id_gen)",
)
