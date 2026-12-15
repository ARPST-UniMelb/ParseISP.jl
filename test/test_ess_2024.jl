using ParseISP
using DataFrames
using Dates
using Test

@testset "2024 ISP pumped storage pumps at the PLEXOS station pump load" begin
    properties = DataFrame(
        Property = [
            "Property",
            "Installed capacity3",
            "Storage capacity (hours)",
            "Pumping efficiency (%)",
        ],
        snowy = Any["Snowy 2.0", 2040, 159, 76],
        kidston = Any["Kidston3", "250 (generation)\n325 (pump)", 6, 80],
        borumba = Any["Borumba", 2000, 24, 76],
    )
    pump_mw_by_station = Dict("Snowy 2.0" => 1998.0, "Kidston " => 162.5)
    snowy =
        ParseISP._isp2024_pumped_storage_values(properties, "Snowy 2.0", pump_mw_by_station)
    @test (snowy.generation_mw, snowy.pump_mw) == (2040.0, 1998.0)
    # A station outside the PLEXOS pump map pumps at its installed capacity.
    borumba =
        ParseISP._isp2024_pumped_storage_values(properties, "Borumba", pump_mw_by_station)
    @test borumba.pump_mw == 2000.0
    # An IASR pump capacity takes precedence over the PLEXOS station sum.
    kidston =
        ParseISP._isp2024_pumped_storage_values(properties, "Kidston ", pump_mw_by_station)
    @test (kidston.generation_mw, kidston.pump_mw) == (250.0, 325.0)
end

@testset "2024 Additional batteries retain fixed named ownership and source MWh" begin
    names = [
        "Derby Solar Project BESS",
        "Fulham Solar Farm BESS",
        "Goulburn River BESS",
        "Horsham Solar Farm BESS",
        "Kiamal Solar Farm – Stage 2 BESS",
        "Limondale BESS",
        "Silver City Energy Storage",
        "Smithfield BESS",
    ]
    keys = copy(names)
    keys[5] = "Kiamal Solar Farm Stage 2 BESS"
    power = [85.0, 64.8, 49.0, 50.01, 150.04, 50.0, 200.0, 65.0]
    energy = [100.0, 116.0, 392.0, 100.0, 300.0, 400.0, 1600.0, 130.0]
    commissioning = fill(DateTime(2025, 7, 1), 8)
    commissioning[5] = DateTime(2026, 4, 1)
    capacity = DataFrame(
        :Project => names,
        Symbol("Installed capacity (MW)") => power,
        Symbol("Energy (MWh)") => energy,
        Symbol("Indicative commissioning date") => commissioning,
    )
    mapping = DataFrame([Symbol("column$(i)") => Any[missing for _ in names] for i = 1:27])
    mapping[!, 1] = names
    mapping[!, 2] = fill("Battery Storage", 8)
    mapping[!, 4] = ["VIC", "VIC", "CNSW", "VIC", "VIC", "SNSW", "SNSW", "SNW"]
    mapping[!, 24] = [
        "All Battery storage ($(h)hr$(h == 1 ? "" : "s") storage)" for
        h in [2, 1, 8, 2, 2, 8, 8, 2]
    ]
    properties = DataFrame(
        :Property => [
            "Charge efficiency (utility)",
            "Discharge efficiency (utility)",
            "Allowable min state of charge",
        ],
        Symbol("Battery storage (1hr storage)") =>
            [91.6515138991168, 91.6515138991168, 0.0],
        Symbol("Battery storage (2hrs storage)") =>
            [91.6515138991168, 91.6515138991168, 0.0],
        Symbol("Battery storage (8hrs storage)") =>
            [91.10433579144299, 91.10433579144299, 0.0],
    )
    reliability = DataFrame(
        technology = fill("Battery", 8),
        outage = fill(2.25, 8),
        partial = zeros(8),
        repair = fill(48.0, 8),
    )
    # Synthetic bus coordinates make the proxy join observable; they are not physical sites.
    buses = DataFrame(
        name = ["VIC", "CNSW", "SNSW", "SNW"],
        id_bus = 1:4,
        latitude = [-1.0, -2.0, -3.0, -4.0],
        longitude = [1.0, 2.0, 3.0, 4.0],
    )
    seasonal = DataFrame(
        station = names,
        asset_key = keys,
        region = ["VIC", "VIC", "NSW", "VIC", "VIC", "NSW", "NSW", "NSW"],
        source_section = :seasonal_ratings_additional_projects,
    )
    rows = ParseISP.build_isp2024_additional_bess_rows(
        capacity,
        mapping,
        properties,
        reliability,
        seasonal,
        buses,
    )
    @test rows.asset_key == keys
    @test rows.alias == keys
    @test rows.emax == energy
    @test rows.eini == zeros(8)
    @test (rows.pmax, rows.lmax) == (power, power)
    @test all(!, rows.investment) && all(==("SHALLOW"), rows.type)
    @test rows.latitude == [-1.0, -1.0, -2.0, -1.0, -1.0, -3.0, -3.0, -4.0]
    @test rows.ch_eff[[2, 3]] ≈ [0.916515, 0.911043]
    members =
        ParseISP._isp2024_ess_seasonal_members(rows, seasonal; source_stations = names)
    @test only(filter(:asset_key => ==(keys[5]), members).member_asset_key) == keys[5]
    retirements = fill(Date(2045, 7, 1), 8)
    retirements[5] = Date(2046, 7, 1)
    retirements[7] = Date(2057, 7, 1)
    models = Dict(
        key => (
            properties = Dict(
                "Units" => [
                    (value = 1.0, date_from = Date(commissioning[i])),
                    (value = 0.0, date_from = retirements[i]),
                ],
            ),
        ) for (i, key) in enumerate(keys)
    )
    events = ParseISP.build_isp2024_additional_bess_events(rows, capacity, models, [1])
    @test events.date ==
          collect(Iterators.flatten(zip(commissioning, DateTime.(retirements))))
    @test events.value == repeat([1, 0], 8)
end
