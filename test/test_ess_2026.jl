using DataFrames
using Dates
using Test

_ess_retirement_events(root, ess, capacity, scenarios) =
    ParseISP._isp2026_ess_retirement_events(
        ParseISP._isp2026_ess_retirement_records(root, ess, capacity, scenarios),
        ess,
        capacity,
    )
_ess_capability_events(root, ess, capacity, scenarios) =
    ParseISP._isp2026_ess_capability_events(
        ParseISP._isp2026_ess_retirement_records(root, ess, capacity, scenarios),
        ess,
        capacity,
    )

function _ess_2026_fixture()
    battery = DataFrame(
        :source_row => [6, 7],
        Symbol("Technology") => ["Battery storage (4hrs storage)", "Compressed air"],
        Symbol("Maximum power (MW)") => [2, 1],
        Symbol("Energy capacity (hours)") => [4, 8],
        Symbol("Charge efficiency (%)") => [92.5, 81],
        Symbol("Discharge efficiency (%)") => [92.5, 81],
        Symbol("Allowable max state of charge (%)") => [98.8, 100],
        Symbol("Allowable min state of charge (%)") => [0, 0],
        Symbol("Round trip efficiency (%)") => [85, 0],
        Symbol("Annual degradation (%)") => [1.4, missing],
    )
    existing = DataFrame(
        :source_row => [24],
        Symbol("Power Station") => ["Snowy 2.0"],
        Symbol("Installed capacity (MW)") => [2200],
        Symbol("Storage capacity (hours)") => [159],
        Symbol("Pumping efficiency (%)") => [76],
    )
    new_entrant = DataFrame(
        :source_row => [24],
        Symbol("Power Station / Technology") => ["BOTN - Cethana - 20h"],
        Symbol("Installed capacity (MW)") => [750],
        Symbol("Storage capacity (hours)") => [20],
        Symbol("Pumping efficiency (%)") => [80],
    )
    return (; battery, existing, new_entrant)
end

function _phes_identity_fixture(inventory; status = "Existing")
    return DataFrame(
        asset_key = inventory[!, Symbol("IASR ID")],
        name = inventory[!, Symbol("Power Station")],
        fuel = "Water",
        technology = inventory[!, Symbol("Technology Type")],
        subregion = inventory[!, Symbol("Sub-region")],
        installed_capacity_mw = inventory[!, Symbol("Maximum capacity (MW)")],
        storage_capacity_mwh = inventory[!, Symbol("Storage capacity (MWh)")],
        asset_role = :exogenous,
        investment = false,
        source_section = :named_asset,
        status = status,
    )
end

_ess_xml_record(table; fields...) =
    "<$(table)>\n" *
    join(["<$(key)>$(value)</$(key)>" for (key, value) in fields], "\n") *
    "\n</$(table)>\n"

# Write a PLEXOS model whose objects carry dated "Units" rows; class 2 (Generator) reads
# property 51 and class 7 (Battery) reads property 891.
# Baseline Core storage outlook with one CNSW deep-storage bucket of `power_mw`.
function _ess_2026_core_storage(power_mw = 247.0)
    location = (
        :scenario_id => [2],
        :CDP => ["CDP4 (ODP)"],
        :Region => ["NSW"],
        :Subregion => ["CNSW"],
    )
    return (
        core_storage_capacity = DataFrame(
            location...,
            Symbol("storage category") => ["Deep utility-scale storage"],
            Symbol("2026-27") => [power_mw],
        ),
        core_storage_energy = DataFrame(
            location...,
            :Technology => ["Deep utility-scale storage"],
            Symbol("2026-27") => [6.422],
        ),
    )
end

function _write_ess_units_model(path, objects)
    property_ids = Dict(2 => 51, 7 => 891)
    mkpath(dirname(path))
    open(path, "w") do io
        println(io, "<model>")
        for property_id in values(property_ids)
            print(io, _ess_xml_record("t_property"; property_id, name = "Units"))
        end
        for (id, (name, class_id, unit_rows)) in enumerate(objects)
            print(io, _ess_xml_record("t_object"; object_id = id, class_id, name))
            print(
                io,
                _ess_xml_record(
                    "t_membership";
                    membership_id = id,
                    parent_class_id = 1,
                    child_class_id = class_id,
                    child_object_id = id,
                ),
            )
            for (index, (value, date)) in enumerate(unit_rows)
                data_id = 10id + index
                print(
                    io,
                    _ess_xml_record(
                        "t_data";
                        data_id,
                        membership_id = id,
                        property_id = property_ids[class_id],
                        value,
                    ),
                )
                date === nothing || print(io, _ess_xml_record("t_date_from"; data_id, date))
            end
        end
        println(io, "</model>")
    end
end

# Write a PLEXOS model whose Generator objects carry an undated `Pump Load`.
function _write_ess_pump_load_model(path, pump_mw)
    open(path, "w") do io
        println(io, "<model>")
        print(io, _ess_xml_record("t_property"; property_id = 1, name = "Pump Load"))
        for (id, (name, value)) in enumerate(pump_mw)
            print(io, _ess_xml_record("t_object"; object_id = id, class_id = 2, name))
            print(
                io,
                _ess_xml_record(
                    "t_membership";
                    membership_id = id,
                    parent_class_id = 1,
                    child_class_id = 2,
                    child_object_id = id,
                ),
            )
            print(
                io,
                _ess_xml_record(
                    "t_data";
                    data_id = id,
                    membership_id = id,
                    property_id = 1,
                    value,
                ),
            )
        end
        println(io, "</model>")
    end
end

@testset "PLEXOS pump loads come only from the mapped pumped-hydro units" begin
    units = reduce(vcat, values(ParseISP._ISP_PHES_PLEXOS_PUMP_UNITS))
    mktempdir() do dir
        path = joinpath(dir, "model.xml")
        # A pump load outside the map, such as Tumut 3's, is not read.
        _write_ess_pump_load_model(
            path,
            [[unit => 10.0 for unit in units]; "TUMUT3_01" => 200.0],
        )
        @test ParseISP._isp_read_model_pump_loads(path) ==
              Dict(unit => 10.0 for unit in units)
        # A mapped unit without a pump load must fail rather than pump at generation.
        _write_ess_pump_load_model(path, [unit => 10.0 for unit in units[2:end]])
        @test_throws ArgumentError ParseISP._isp_read_model_pump_loads(path)
    end
end

@testset "2026 ISP shared-reservoir PHES is one scheme ESS" begin
    fixture = _ess_2026_fixture()
    shoalhaven = DataFrame(
        :source_row => [25],
        Symbol("Power Station") => ["Shoalhaven"],
        Symbol("Installed capacity (MW)") => [240.0],
        Symbol("Storage capacity (hours)") => [64.0],
        Symbol("Pumping efficiency (%)") => [70.0],
    )
    inventory = DataFrame(
        Symbol("IASR ID") => ["SHGEN01", "SHGEN02", "SHGEN03", "SHGEN04"],
        Symbol("Power Station") => fill("Shoalhaven", 4),
        Symbol("Technology Type") => fill("Pumped Hydro Storage", 4),
        Symbol("Sub-region") => fill("CNSW", 4),
        :Region => "NSW",
        Symbol("Maximum capacity (MW)") => [41.0, 41.0, 82.5, 82.5],
        Symbol("Storage capacity (MWh)") => [240.0, 240.0, 4600.0, 4600.0],
    )
    bus_rows = ParseISP._build_isp2026_bus_rows()
    bus_ids = ParseISP.bus_output_ids(bus_rows, ParseISP.StaticIDRegistry(ISP26()))
    ess_rows(core; status = "Existing") = ParseISP.normalize_isp2026_storage_rows(
        inventory,
        ParseISP.normalize_isp2026_ess_sources(
            fixture.battery,
            vcat(fixture.existing, shoalhaven),
            fixture.new_entrant,
        ),
        bus_rows,
        bus_ids;
        identity_catalogue = _phes_identity_fixture(inventory; status),
        pump_load_mw = Dict(
            "SHGEN01" => 40.0,
            "SHGEN02" => 40.0,
            "SHGEN03" => 80.0,
            "SHGEN04" => 80.0,
        ),
        core...,
    )
    rows = ess_rows(_ess_2026_core_storage())
    row = only(eachrow(rows))
    @test (row.alias, row.type, row.pmax, row.lmax, row.emax, row.n) ==
          ("Shoalhaven", "DEEP", 247.0, 240.0, 6422.0, 1)
    # A committed scheme, such as Kidston, starts at zero units like its members.
    @test only(ess_rows(_ess_2026_core_storage(); status = "Committed").n) == 0
    members = ParseISP._isp2026_ess_seasonal_members(
        rows,
        inventory,
        DataFrame(asset_key = inventory[!, Symbol("IASR ID")]),
    )
    @test collect(zip(members.asset_key, members.member_asset_key)) ==
          [("Shoalhaven", id) for id in inventory[!, Symbol("IASR ID")]]
    # Without Core ownership proof (a Core bucket of other power) the members stay
    # separate and keep their pump loads.
    @test ess_rows(_ess_2026_core_storage(999.0)).lmax == [40.0, 40.0, 80.0, 80.0]
end

@testset "2026 ISP named ESS retirement lifecycle" begin
    # Unit values and dates follow the released Step Change PLEXOS model;
    # fixture IDs and capabilities are synthetic.
    names = ["Liddell BESS", "Great Western Battery", "HPR1", "SHGEN01", "NO_RETIREMENT"]
    units = [
        [(1, "2026-02-20"), (0, "2046-07-01")],
        [(1, "2028-12-31"), (0, "2053-07-01")],
        [(1, "1970-01-01"), (0, "2057-07-01")],
        [(1, nothing), (1, "1970-01-01"), (0, "2069-07-01")],
        [(1, "1970-01-01")],
    ]
    ess = DataFrame(
        alias = names,
        id_ess = 1:5,
        capacity = 10.0,
        n = 1,
        pmax = 10.0,
        lmax = 7.0,
        emax = 30.0,
    )
    inventory = DataFrame(
        Symbol("IASR ID") => names,
        Symbol("Technology Type") => [
            fill("Battery storage (4hrs storage)", 3);
            "Pumped Hydro Storage";
            "Battery storage (4hrs storage)"
        ],
        :Status => ["Committed", "Anticipated", "Existing", "Existing", "Existing"],
    )
    capacity = DataFrame(
        Symbol("IASR ID") => names,
        Symbol("Installed capacity (MW)") => fill(10.0, length(names)),
        Symbol("Commissioning date") =>
            [Date(2026, 2, 20), Date(2028, 12, 31), missing, missing, missing],
        :source_row => 1:5,
    )
    mktempdir() do root
        _write_ess_units_model(
            ParseISP._isp_model_path(root, ISP26(), 2),
            [(name, name == "SHGEN01" ? 2 : 7, rows) for (name, rows) in zip(names, units)],
        )
        retirements = _ess_retirement_events(root, ess, capacity, [2])
        @test Dict(row.asset_key => row.date for row in eachrow(retirements)) == Dict(
            "Liddell BESS" => DateTime(2046, 7, 1),
            "Great Western Battery" => DateTime(2053, 7, 1),
            "HPR1" => DateTime(2057, 7, 1),
            "SHGEN01" => DateTime(2069, 7, 1),
        )
        events = ParseISP._combine_identity_rows(
            ParseISP.build_isp2026_ess_commissioning_events(inventory, capacity, [2]),
            retirements,
        )
        prepared = (
            ts = (; ess),
            histories = (ess_events = events,),
            edition_inputs = (
                ess_capability_events = ParseISP._empty_ess_trajectory_rows(),
            ),
        )
        tv = ParseISP.ParseISPtimeVarying()
        ParseISP._populate_isp_ess_lifecycle!(
            ISP26(),
            tv,
            prepared,
            (dstart = DateTime(2069, 7, 1), dend = DateTime(2069, 12, 31)),
        )
        for table in (tv.ess_n, tv.ess_pmax, tv.ess_lmax, tv.ess_emax)
            rows = table[table.id_ess .== 4, :]
            @test rows.date == [DateTime(2069, 7, 1)]
            @test rows.value == [0]
        end
        # A resolved window may start mid-year and span a calendar-year boundary.
        tv = ParseISP.ParseISPtimeVarying()
        window = (dstart = DateTime(2045, 7, 1), dend = DateTime(2046, 12, 31, 23))
        ParseISP._populate_isp_ess_lifecycle!(ISP26(), tv, prepared, window)
        ts = ParseISP.ParseISPtimeStatic()
        ts.ess = ess
        ParseISP._materialize_lifecycle_capabilities!(ts, tv)
        for (table, values) in
            ((tv.ess_n, [1, 0]), (tv.ess_pmax, [10.0, 0.0]), (tv.ess_lmax, [7.0, 0.0]))
            rows = table[table.id_ess .== 1, :]
            @test rows.date == [DateTime(2045, 7, 1), DateTime(2046, 7, 1)]
            @test rows.value == values
        end

        # A retirement before commissioning must fail rather than leave the asset unbuilt.
        capacity[1, Symbol("Commissioning date")] = Date(2047, 1, 1)
        @test_throws ArgumentError _ess_retirement_events(root, ess, capacity, [2])

        # A unit that returns after retirement must fail rather than keep the retirement date.
        capacity[1, Symbol("Commissioning date")] = Date(2026, 2, 20)
        units[1] = [(1, "2026-02-20"), (0, "2046-07-01"), (1, "2047-07-01")]
        _write_ess_units_model(
            ParseISP._isp_model_path(root, ISP26(), 2),
            [(name, name == "SHGEN01" ? 2 : 7, rows) for (name, rows) in zip(names, units)],
        )
        @test_throws ArgumentError _ess_retirement_events(root, ess, capacity, [2])
    end
end

function _ess_2026_reliability_fixture()
    outage_rates = DataFrame(
        :source_row => [27, 48],
        Symbol("Fuel type") => ["Hydro", "Hydro"],
        Symbol("Property") => ["Full outage (% of time)", "Full outage MTTR (hrs)"],
        Symbol("2025-26") => [0.0596427, 60.0202],
    )
    new_entrants = DataFrame(
        :source_row => [69, 70, 71, 72, 74, 75, 76, 84],
        Symbol("Fuel type") => [
            "Battery storage (1hr storage)",
            "Battery storage (2hrs storage)",
            "Battery storage (4hrs storage)",
            "Battery storage (8hrs storage)",
            "Pumped Hydro (10hrs storage)",
            "Pumped Hydro (24hrs storage)",
            "Pumped Hydro (48hrs storage)",
            "BOTN - Cethana",
        ],
        Symbol("Full outage (% of time)") => fill(0.015, 8),
        Symbol("Full outage MTTR (hrs)") => [48, 48, 48, 48, 27, 27, 27, 27],
    )
    return (; outage_rates, new_entrants)
end

@testset "2026 ISP ESS storage transformations" begin
    fixture = _ess_2026_fixture()
    reliability = _ess_2026_reliability_fixture()
    evidence = ParseISP.normalize_isp2026_ess_sources(
        fixture.battery,
        fixture.existing,
        fixture.new_entrant,
        reliability = reliability,
    )
    @test nrow(evidence) == 4

    battery =
        only(eachrow(filter(:join_key => ==("Battery storage (4hrs storage)"), evidence)))
    @test battery.energy_mwh == 8.0
    @test battery.charge_efficiency == 0.925
    @test battery.mttrfull_hours == 48.0

    compressed_air = only(eachrow(filter(:join_key => ==("Compressed air"), evidence)))
    @test ismissing(compressed_air.annual_degradation)

    snowy = only(eachrow(filter(:join_key => ==("Snowy 2.0"), evidence)))
    @test snowy.energy_mwh == 2200.0 * 159.0
    @test snowy.charge_efficiency == snowy.discharge_efficiency == sqrt(0.76)
    @test snowy.fullout == 0.0596427
    @test snowy.mttrfull_hours == 60.0202

    cethana = only(eachrow(filter(:join_key => ==("BOTN - Cethana - 20h"), evidence)))
    @test cethana.mttrfull_hours == 27.0

    phoenix = DataFrames.DataFrame(
        :source_row => [25],
        Symbol("Power Station") => ["Phoenix Pumped Hydro Project"],
        Symbol("Installed capacity (MW)") => [500],
        Symbol("Storage capacity (hours)") => [10],
        Symbol("Pumping efficiency (%)") => [80],
    )
    phoenix_evidence = ParseISP.normalize_isp2026_ess_sources(
        fixture.battery[1:0, :],
        phoenix,
        fixture.new_entrant[1:0, :],
    )
    @test only(phoenix_evidence.charge_efficiency) ==
          only(phoenix_evidence.discharge_efficiency) ==
          sqrt(0.80)

    reordered = ParseISP.normalize_isp2026_ess_sources(
        reverse(fixture.battery),
        reverse(fixture.existing),
        fixture.new_entrant,
    )
    @test reordered.join_key == evidence.join_key
end

@testset "2026 ISP named ESS investment is section identity, not property provenance" begin
    # A named (Existing/Committed/Anticipated) ESS asset must remain `investment = false`
    # even when its physical properties are sourced from the new-entrant PHES property
    # table. Every row `normalize_isp2026_storage_rows` builds today comes from the named/fixed
    # `Existing Gen Data Summary` inventory only.
    fixture = _ess_2026_fixture()
    reliability = _ess_2026_reliability_fixture()
    bus_rows = ParseISP._build_isp2026_bus_rows()
    bus_ids = ParseISP.bus_output_ids(bus_rows, ParseISP.StaticIDRegistry(ISP26()))

    inventory = DataFrames.DataFrame(
        Symbol("IASR ID") => ["Snowy 2.0", "BOTN - Cethana - 20h"],
        Symbol("Power Station") => ["Snowy 2.0", "BOTN - Cethana - 20h"],
        Symbol("Technology Type") => ["Pumped Hydro Storage", "Pumped Hydro Storage"],
        Symbol("Sub-region") => ["TAS", "TAS"],
        Symbol("Maximum capacity (MW)") => [missing, missing],
        Symbol("Storage capacity (MWh)") => [missing, missing],
    )
    rows = ParseISP.normalize_isp2026_storage_rows(
        inventory,
        ParseISP.normalize_isp2026_ess_sources(
            fixture.battery,
            fixture.existing,
            fixture.new_entrant;
            reliability = reliability,
        ),
        bus_rows,
        bus_ids;
        identity_catalogue = _phes_identity_fixture(inventory),
        pump_load_mw = Dict{String,Float64}(),
        _ess_2026_core_storage()...,
    )
    @test all(.!rows.investment)

    @testset "named PHES static contract" begin
        by_alias = Dict(String(row.alias) => row for row in eachrow(rows))
        snowy = by_alias["Snowy 2.0"]
        cethana = by_alias["BOTN - Cethana - 20h"]

        @test all(==("DEEP"), rows.type)
        @test (snowy.pmax, cethana.pmax) == (2200.0, 750.0)
        @test snowy.emax == 2200.0 * 159.0
        @test cethana.emax == 750.0 * 20.0
    end
end

@testset "2026 ISP named ESS identity comes from the canonical catalogue" begin
    fixture = _ess_2026_fixture()
    bus_rows = ParseISP._build_isp2026_bus_rows()
    bus_ids = ParseISP.bus_output_ids(bus_rows, ParseISP.StaticIDRegistry(ISP26()))
    inventory = DataFrame(
        Symbol("IASR ID") => ["FUTURE_ESS"],
        Symbol("Power Station") => ["Summary Battery"],
        Symbol("Technology Type") => ["Battery storage (4hrs storage)"],
        Symbol("Sub-region") => ["NQ"],
        Symbol("Maximum capacity (MW)") => [99.0],
        Symbol("Storage capacity (MWh)") => [99.0],
    )
    catalogue = DataFrame(
        :asset_key => ["FUTURE_ESS"],
        :name => ["Canonical Battery"],
        :fuel => ["Battery"],
        :technology => ["Battery storage (4hrs storage)"],
        :subregion => ["NQ"],
        :asset_role => [:exogenous],
        :investment => [false],
        :installed_capacity_mw => [12.0],
        :storage_capacity_mwh => [48.0],
        :source_row => [823],
        :source_section => [:named_asset],
        :status => ["Committed"],
    )
    rows = ParseISP.normalize_isp2026_storage_rows(
        inventory,
        ParseISP.normalize_isp2026_ess_sources(
            fixture.battery,
            fixture.existing,
            fixture.new_entrant;
            reliability = nothing,
        ),
        bus_rows,
        bus_ids;
        pump_load_mw = Dict{String,Float64}(),
        identity_catalogue = catalogue,
        _ess_2026_core_storage()...,
    )
    @test rows.name == ["Canonical Battery"]
    @test rows.capacity == [12.0]
    @test rows.emax == [48.0]
    @test rows.n == [0]
end

@testset "2026 ISP ESS duration falls back to storage energy" begin
    fixture = _ess_2026_fixture()

    lower_tumut = DataFrame(
        :source_row => [25],
        Symbol("Power Station") => ["Lower Tumut"],
        Symbol("Installed capacity (MW)") => [1800],
        Symbol("Storage capacity (hours)") => [missing],
        Symbol("Pumping efficiency (%)") => [78],
    )
    lower_evidence = ParseISP.normalize_isp2026_ess_sources(
        fixture.battery,
        vcat(fixture.existing, lower_tumut),
        fixture.new_entrant,
    )
    lower = only(eachrow(filter(:join_key => ==("Lower Tumut"), lower_evidence)))
    @test lower.duration_hours == 60000.0 / 1800.0
    @test isapprox(lower.energy_mwh, 60000.0; atol = 1e-9)

    # A storage without a duration and without the energy fallback must fail rather than
    # build with no energy.
    missing_duration = copy(fixture.existing)
    allowmissing!(missing_duration, Symbol("Storage capacity (hours)"))
    missing_duration[1, Symbol("Storage capacity (hours)")] = missing
    @test_throws ArgumentError ParseISP.normalize_isp2026_ess_sources(
        fixture.battery,
        missing_duration,
        fixture.new_entrant,
    )
end

@testset "2026 ISP ESS commissioning selects future storage" begin
    inventory = DataFrames.DataFrame(
        Symbol("IASR ID") => ["EXIST1", "FUT1", "FUTPHES", "FUTGEN"],
        Symbol("Technology Type") => [
            "Battery storage (2hrs storage)",
            "Battery storage (4hrs storage)",
            "Pumped Hydro Storage",
            "OCGT (large Gas Turbine)",
        ],
        :Status => ["Existing", "Committed", "Anticipated", "Committed"],
        :source_row => 10:13,
    )
    capacity = DataFrames.DataFrame(
        Symbol("IASR ID") => inventory[!, Symbol("IASR ID")],
        Symbol("Commissioning date") => Union{Missing,Dates.Date}[
            missing,
            Dates.Date("2027-01-01"),
            Dates.Date("2028-06-01"),
            Dates.Date("2030-01-01"),
        ],
        :source_row => 30:33,
    )
    events = ParseISP.build_isp2026_ess_commissioning_events(inventory, capacity, [1, 2])
    @test sort(unique(events.asset_key)) == ["FUT1", "FUTPHES"]
end

@testset "2026 ISP shared-reservoir PHES lifecycle capabilities" begin
    member_names = ["SHGEN01", "SHGEN02", "SHGEN03", "SHGEN04"]
    member_power = [41.0, 41.0, 82.5, 82.5]
    retirement_dates = Dict(
        "SHGEN01" => "2040-07-01",
        "SHGEN02" => "2041-07-01",
        "SHGEN03" => "2042-07-01",
        "SHGEN04" => "2043-07-01",
    )
    ess = DataFrame(
        alias = ["Shoalhaven"],
        name = ["Shoalhaven"],
        output_order = [1],
        pmax = [247.0],
        capacity = [247.0],
        lmax = [247.0],
        emax = [6422.0],
    )
    capacity = DataFrame(
        Symbol("IASR ID") => member_names,
        Symbol("Power Station") => fill("Shoalhaven", 4),
        Symbol("Technology") => fill("Pumped Hydro", 4),
        Symbol("Installed capacity (MW)") => member_power,
        Symbol("Commissioning date") => fill(missing, 4),
    )
    write_model(root, retired_members) = _write_ess_units_model(
        ParseISP._isp_model_path(root, ISP26(), 2),
        [
            (
                name,
                2,
                haskey(retired_members, name) ?
                [(1, "1970-01-01"), (0, retired_members[name])] : [(1, "1970-01-01")],
            ) for name in member_names
        ],
    )

    mktempdir() do root
        write_model(root, retirement_dates)
        retirement = _ess_retirement_events(root, ess, capacity, [2])
        @test retirement.asset_key == ["Shoalhaven"]
        @test retirement.date == [DateTime(2043, 7, 1)]

        capability = _ess_capability_events(root, ess, capacity, [2])
        @test capability.pmax == [206.0, 165.0, 82.5, 0.0]
        @test capability.emax == [6422.0, 6422.0, 6422.0, 0.0]
    end

    mktempdir() do root
        write_model(
            root,
            Dict(
                "SHGEN01" => retirement_dates["SHGEN01"],
                "SHGEN02" => retirement_dates["SHGEN02"],
            ),
        )
        retirement = _ess_retirement_events(root, ess, capacity, [2])
        capability = _ess_capability_events(root, ess, capacity, [2])
        @test isempty(retirement)
        @test capability.pmax == [206.0, 165.0]
        @test capability.emax == [6422.0, 6422.0]
    end
end

@testset "2026 ISP Kidston capability steps keep its pump load ratio" begin
    members = ["Kidston Pumped Storage Hydro 1", "Kidston Pumped Storage Hydro 2"]
    ess = DataFrame(
        alias = ["Kidston"],
        name = ["Kidston"],
        output_order = [1],
        pmax = [250.0],
        capacity = [250.0],
        lmax = [325.0],
        emax = [2000.0],
    )
    capacity = DataFrame(
        Symbol("IASR ID") => members,
        Symbol("Power Station") => fill("Kidston", 2),
        Symbol("Technology") => fill("Pumped Hydro", 2),
        Symbol("Installed capacity (MW)") => [125.0, 125.0],
        Symbol("Commissioning date") => fill(missing, 2),
    )
    mktempdir() do root
        _write_ess_units_model(
            ParseISP._isp_model_path(root, ISP26(), 2),
            [
                (members[1], 2, [(1, "1970-01-01"), (0, "2060-07-01")]),
                (members[2], 2, [(1, "1970-01-01")]),
            ],
        )
        capability = _ess_capability_events(root, ess, capacity, [2])
        @test capability.pmax == [125.0]
        @test capability.lmax == [162.5]
    end
end

@testset "ESS rows sort new entrants and then VPP after existing assets" begin
    bus_rows = DataFrame(name = ["NQ", "CQ"], output_order = [1, 2])
    bus_ids = Dict("NQ" => 1, "CQ" => 2)
    rows = DataFrame(
        output_order = 1:6,
        asset_key = ["CQ_NEW", "NQ_OLD", "CQ_PS", "VPP_CER_NQ", "NQ_NEW", "CQ_OLD"],
        name = [
            "CQ Battery - 4h",
            "Old NQ",
            "CQ Pumped Hydro",
            "VPP_CER_NQ",
            "NQ Battery - 4h",
            "Old CQ",
        ],
        tech = ["BESS", "BESS", "PS", "BESS", "BESS", "BESS"],
        type = ["MEDIUM", "SHALLOW", "DEEP", "SHALLOW", "MEDIUM", "SHALLOW"],
        investment = [true, false, false, false, true, false],
        id_bus = [2, 1, 2, 1, 1, 2],
    )
    sorted = ParseISP._static_sort_ess_rows(rows, bus_rows, bus_ids)
    @test sorted.asset_key ==
          ["NQ_OLD", "CQ_OLD", "CQ_PS", "NQ_NEW", "CQ_NEW", "VPP_CER_NQ"]
end
