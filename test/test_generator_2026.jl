populate_generator_static(inventory; kwargs...) = ParseISP.generator_output_dataframe(
    ParseISP._build_isp2026_generator_static_rows(inventory; kwargs...),
)

# Two named assets, G2 then G1, with identity and capacity evidence.
generator_inventory_fixture() = DataFrames.DataFrame(
    Symbol("IASR ID") => ["G2", "G1"],
    Symbol("Power Station") => ["B", "A"],
    Symbol("Fuel Type") => ["Gas", "Coal"],
    Symbol("Technology Type") => ["GPG", "Steam"],
    Symbol("Status") => ["Additional", "Existing"],
    Symbol("Installed capacity (MW)") => [200, 100],
    Symbol("Maximum capacity (MW)") => [220, 110],
    :source_row => [14, 13],
)

function generator_catalogue_fixture(inventory)
    return DataFrames.DataFrame(
        asset_key = inventory[!, Symbol("IASR ID")],
        name = inventory[!, Symbol("Power Station")],
        fuel = inventory[!, Symbol("Fuel Type")],
        technology = inventory[!, Symbol("Technology Type")],
        subregion = fill("NQ", nrow(inventory)),
        static_capacity_mw = inventory[!, Symbol("Maximum capacity (MW)")],
        asset_role = :exogenous,
        investment = false,
    )
end

# The G1 row alone, with fields overridden by name.
function g1_inventory(changes::Pair...)
    inventory = generator_inventory_fixture()[2:2, :]
    for (column, value) in changes
        inventory[1, column] = value
    end
    return inventory
end

function generator_economics_fixture()
    fixed_opex = DataFrames.DataFrame(
        Symbol("IASR ID") => ["G1"],
        Symbol("Power Station") => ["A"],
        Symbol("Technology") => ["Steam"],
        Symbol("Fixed OPEX\n(\$/kW/year)4") => [9],
        :source_row => [8],
    )
    variable_opex = DataFrames.DataFrame(
        Symbol("IASR ID") => ["G1"],
        Symbol("Power Station / Technology") => ["A"],
        Symbol("Technology") => ["Steam"],
        Symbol("Variable OPEX\n(\$/MWh sent out)1,4") => [4],
        :source_row => [8],
    )
    heat_rates = DataFrames.DataFrame(
        Symbol("IASR ID") => ["G1"],
        Symbol("Power Station") => ["A"],
        Symbol("Technology") => ["Steam"],
        Symbol("Heat rate (GJ/MWh)") => [7],
        :source_row => [9],
    )
    auxiliary = DataFrames.DataFrame(
        Symbol("IASR ID") => ["G1"],
        Symbol("Power Station") => ["A"],
        Symbol("Technology") => ["Steam"],
        Symbol("Auxiliary load (% of generation)") => [6],
        :source_row => [7],
    )
    fuel_price = DataFrames.DataFrame(
        Symbol("Generator") => ["G1"],
        :Status => ["Existing"],
        :Region => ["NSW"],
        Symbol("Fuel type") => ["Black Coal"],
        Symbol("REZ/Sub-region") => ["CNSW"],
        Symbol("Fuel cost mapping") => ["A"],
        Symbol("2025-26") => [3],
        :source_row => [13],
    )
    return (; fixed_opex, variable_opex, heat_rates, auxiliary, fuel_price)
end

# NSW Core retirement rows, one per station. `leading` gives the first financial-year
# columns in order and `rest` fills every later column.
function core_retirement_fixture(scenario_id, scenario, CDP, station, leading, rest)
    core = DataFrames.DataFrame(;
        scenario_id,
        scenario,
        CDP,
        Region = "NSW",
        Station = station,
    )
    fy_names = [
        column.name for
        column in ParseISP.source_spec(:core_retirements, 2026).columns if
        column.data_type !== nothing
    ]
    for (index, name) in enumerate(fy_names)
        core[!, Symbol(name)] =
            index <= length(leading) ? leading[index] : fill(rest, nrow(core))
    end
    return core
end

@testset "2026 source labels project to detailed physical types" begin
    # Rows mirror 2026 Summary Mapping rows 85, 87, 127, and 166, plus sized OCGT rows.
    # The pmin, slope, and inertia columns check that relabelling keeps the 2026 values.
    cases = (
        ("NPS", "CCGT - Steam Turbine", 500.0, 100.0),
        ("TORRB1", "CCGT - Steam Turbine", 200.0, 40.0),
        ("CPSA_ST", "CCGT - Steam Turbine", 57.0, 13.1),
        ("CPSA_GT1", "CCGT - Gas Turbine", 43.7, 20.0),
        ("OCGT_L", "OCGT (large GT)", 188.0, 60.0),
        ("OCGT_S", "OCGT (small GT)", 50.0, 0.0),
        ("WHOLE", "CCGT", 100.0, 10.0),
    )
    inventory = vcat(
        [
            g1_inventory(
                "IASR ID" => key,
                "Fuel Type" => "Gas",
                "Technology Type" => technology,
            ) for (key, technology, capacity, _) in cases
        ]...,
    )
    inventory[!, Symbol("Maximum capacity (MW)")] = collect(getindex.(cases, 3))
    operation = DataFrame(
        Symbol("IASR ID") => inventory[!, Symbol("IASR ID")],
        Symbol("Minimum Stable Limit") => collect(getindex.(cases, 4)),
    )
    result = populate_generator_static(
        inventory;
        identity_catalogue = generator_catalogue_fixture(inventory),
        operation,
    )
    expected = DataFrame(
        alias = ["CPSA_GT1", "CPSA_ST", "NPS", "OCGT_L", "OCGT_S", "TORRB1", "WHOLE"],
        fuel_backup = [
            String[],
            String[],
            ["Liquid Fuel"],
            String[],
            String[],
            String[],
            String[],
        ],
        tech = ["GT", "ST", "ST", "OCGT", "OCGT", "ST", "CCGT"],
        type = [
            "CCGT-GT",
            "CCGT-ST",
            "GPST",
            "OCGT (large GT)",
            "OCGT (small GT)",
            "GPST",
            "CCGT",
        ],
        pmin = [20.0, 13.1, 100.0, 60.0, 16.5, 40.0, 10.0],
        slope = [0.4, 0.4, 0.4, 0.6, 0.6, 0.4, 0.4],
        inertia = 4.0,
    )
    @test select(result, names(expected)) == expected
end

@testset "2026 ISP Generator population" begin
    inventory = generator_inventory_fixture()
    identity_catalogue = generator_catalogue_fixture(inventory)
    economics = generator_economics_fixture()
    emissions = DataFrames.DataFrame(
        Symbol("IASR ID") => ["G1", "G2"],
        Symbol("Scope 1 emissions intensity (kg/MWh as-gen)") => [900, 500],
        :source_row => [9, 10],
    )
    result =
        populate_generator_static(inventory; identity_catalogue, emissions, economics...)
    @test result.alias == ["G1", "G2"]
    @test result.capacity == result.pmax == [110.0, 220.0]
    @test result.co2 == [900.0, 500.0]
    @test result.slope == [0.3, 0.6]
    @test result.pfrmax == [11.0, 22.0]
    @test result.start_up_cost == [11000.0, 0.0]
    # The low-level population function may be used before historical
    # commitment evidence is supplied. The publication/build paths provide
    # that evidence and do not treat these fields as deferred.
    @test all(ismissing, result.down_time)
    legacy_labels = copy(inventory)
    legacy_labels[1, Symbol("Fuel Type")] = "Liquid Fuel"
    legacy_labels[2, Symbol("Fuel Type")] = "Black Coal"
    legacy_label_result = populate_generator_static(
        legacy_labels;
        identity_catalogue = generator_catalogue_fixture(legacy_labels),
        emissions,
        economics...,
    )
    @test legacy_label_result.pmin == [0.0, 44.0]
    @test legacy_label_result.start_up_cost == [11000.0, 0.0]

    operation = DataFrames.DataFrame(
        Symbol("IASR ID") => ["G2", "G1"],
        Symbol("Min Stable Level (MW)") => [40, 20],
        Symbol("Max Ramp Up (MW/min)") => [8, 6],
        Symbol("Max Ramp Down (MW/min)") => [7, 5],
        :source_row => [52, 51],
    )
    summary_mapping = DataFrames.DataFrame(
        Symbol("IASR ID / DLT names") => ["G1", "G2"],
        Symbol("Forced outage rate") => ["Coal", "Coal"],
        :source_row => [73, 74],
    )
    reliability = DataFrames.DataFrame(
        Symbol("Fuel type") => fill("Coal", 5),
        :Property => [
            "Full outage (% of time)",
            "Partial outage (% of time)",
            "Partial Outage Derating Factor (%)",
            "Full outage MTTR (hrs)",
            "Partial outage MTTR (hrs)",
        ],
        Symbol("2025-26") => [0.25, 0.005, 0.5, 3, 1],
        :source_row => collect(80:84),
    )
    joined = populate_generator_static(
        inventory;
        identity_catalogue,
        emissions,
        operation,
        reliability,
        summary_mapping,
    )
    @test joined.pmin == [20.0, 40.0]
    @test joined.rup == [6.0, 8.0]
    @test joined.fullout == [0.25, 0.25]
    @test joined.partialout == [0.005, 0.005]
    @test joined.forate == [0.7475, 0.7475]

    with_mut = populate_generator_static(
        inventory;
        identity_catalogue,
        emissions,
        min_up_down_time = Dict("A" => 6.0),
    )
    @test with_mut.down_time == with_mut.up_time == [6.0, 0.0]

    ess_owned =
        populate_generator_static(inventory; identity_catalogue, ess_iasr_ids = ["G2"])
    @test ess_owned.alias == ["G1"]

    # Duplicate inventory IDs and orphan source properties must fail rather than duplicate
    # a Generator or silently drop source evidence.
    @test_throws ArgumentError populate_generator_static(
        vcat(inventory, inventory[1:1, :]);
        identity_catalogue,
    )
    @test_throws ArgumentError populate_generator_static(
        inventory;
        identity_catalogue,
        emissions = DataFrames.DataFrame(
            Symbol("IASR ID") => ["UNKNOWN"],
            Symbol("Scope 1 emissions intensity (kg/MWh as-gen)") => [1],
            :source_row => [99],
        ),
    )
end

@testset "2026 ISP Generator identity comes from the canonical catalogue" begin
    inventory = g1_inventory(
        "IASR ID" => "FUTURE",
        "Power Station" => "Summary Station",
        "Status" => "Anticipated",
    )
    catalogue = DataFrames.DataFrame(
        asset_key = "FUTURE",
        name = "Canonical Station",
        fuel = "Gas",
        technology = "GPG",
        subregion = "NQ",
        asset_role = :exogenous,
        investment = false,
        installed_capacity_mw = 123.0,
        static_capacity_mw = 123.0,
        source_row = 823,
    )

    result = populate_generator_static(inventory; identity_catalogue = catalogue)
    @test result.name == ["Canonical Station"]
    @test result.pmax == [123.0]
    @test result.investment == [false]
end

@testset "2026 ISP Generator economics come from source-native sheets" begin
    inventory = g1_inventory()
    economics = generator_economics_fixture()
    result = populate_generator_static(
        inventory;
        identity_catalogue = generator_catalogue_fixture(inventory),
        economics...,
    )
    # $9/kW/year becomes $9000/MW/year; aux stays the published percent of generation;
    # fuel and VOM give 7*3 + 4 = $25/MWh.
    @test Tuple(result[1, [:cfom, :cvom, :hrate, :aux, :cfuel, :cvar]]) ==
          (9000.0, 4.0, 7.0, 6.0, 3.0, 25.0)
end

@testset "2026 ISP Generator min_up_down_time legacy fallback" begin
    using XLSX

    function _write_mut_workbook(path, sheet_name, start_row, start_col, header, rows)
        XLSX.openxlsx(path, mode = "w") do workbook
            sheet = XLSX.addsheet!(workbook, sheet_name)
            for (col_offset, value) in enumerate(header)
                sheet[start_row, start_col+col_offset-1] = value
            end
            for (row_offset, row) in enumerate(rows)
                for (col_offset, value) in enumerate(row)
                    sheet[start_row+row_offset, start_col+col_offset-1] = value
                end
            end
        end
    end

    mktempdir() do dir
        path24 = joinpath(dir, "2024-isp-inputs-and-assumptions-workbook.xlsx")
        _write_mut_workbook(
            path24,
            "Min Up&Down Times",
            8,
            2,
            [
                "Generator Station",
                "Generating Unit",
                "Technology Type",
                "Min Up/Down Time (h)",
            ],
            [
                ("StationX", "U1", "Gas", 4),
                ("StationY", "U2", "Gas", 5),
                ("Condamine", "CPSA_GT1", "CCGT - Gas Turbine", 4),
            ],
        )
        path19 = joinpath(dir, "2019-input-and-assumptions-workbook-v1-3-dec-19.xlsx")
        _write_mut_workbook(
            path19,
            "Generation limits",
            9,
            15,
            ["Generator Station", "Generating unit", "Min Up Time (hours)"],
            [("StationY", "U2b", 7), ("StationZ", "U3", 6), ("Condamine A", "CPSA", 6)],
        )

        result = ParseISP.generator_min_up_down_time(path24, path19)
        @test result == Dict(
            "StationX" => 4.0,
            "StationY" => 5.0,
            "StationZ" => 6.0,
            "Condamine A" => 4.0,
        )

        # Two units of one station with different times must fail rather than keep either.
        path24_ambiguous = joinpath(dir, "2024-ambiguous.xlsx")
        _write_mut_workbook(
            path24_ambiguous,
            "Min Up&Down Times",
            8,
            2,
            [
                "Generator Station",
                "Generating Unit",
                "Technology Type",
                "Min Up/Down Time (h)",
            ],
            [("StationX", "U1", "Gas", 4), ("StationX", "U2", "Gas", 5)],
        )
        @test_throws ArgumentError ParseISP.generator_min_up_down_time(
            path24_ambiguous,
            path19,
        )
    end
end

@testset "2026 ISP Generator commissioning-availability events" begin
    ids = ["EXIST1", "FUT1", "FUT2A", "FUT2B", "FUTESS", "FUTVRE"]
    inventory = DataFrames.DataFrame(
        asset_key = ids,
        technology = [
            "Steam Sub Critical",
            fill("OCGT (large Gas Turbine)", 3)...,
            "Battery storage (2hrs storage)",
            "Large scale Solar PV",
        ],
        status = [
            "Existing",
            "Committed",
            "Anticipated",
            "Anticipated",
            "Committed",
            "Committed",
        ],
        source_row = 10:15,
    )
    capacity = DataFrames.DataFrame(
        "IASR ID" => ids,
        "Commissioning date" => [
            missing;
            Dates.Date.([2027, 2028, 2029, 2030, 2031], [1, 6, 3, 1, 1], 1)
        ],
        "source_row" => 30:35,
    )

    events =
        ParseISP._build_isp2026_generator_commissioning_events(inventory, capacity, [1, 2])
    # Existing units and ESS or VRE technology rows produce no events.
    @test sort(unique(events.asset_key)) == ["FUT1", "FUT2A", "FUT2B"]
    # Two future units sharing one station remain independent event targets.
    @test count(==("FUT2A"), events.asset_key) == count(==("FUT2B"), events.asset_key) == 2
    # One commissioning event per requested scenario; static `n = 0` holds before it.
    fut1 = events[events.asset_key .== "FUT1", :]
    @test fut1.date == fill(DateTime(2027, 1, 1), 2)
    @test fut1.value == [1, 1]
end

@testset "2026 ISP Core model generator retirement dates" begin
    fixture = joinpath(
        @__DIR__,
        "data",
        "isp2026",
        "core-model-generator-retirement-fixture.xml.txt",
    )
    selected = ParseISP._isp_read_model_retirement_dates(
        fixture,
        Set(["ER01", "GSTONE1", "CALL_B_1", "BDL01"]),
        2,
    )
    dates_by_id = Dict(row[Symbol("IASR ID")] => row.date for row in eachrow(selected))
    @test dates_by_id == Dict(
        "ER01" => Dates.Date(2029, 4, 30),
        "GSTONE1" => Dates.Date(2029, 3, 31),
        "CALL_B_1" => Dates.Date(2029, 7, 1),
        "BDL01" => Dates.Date(2042, 7, 1),
    )
end

# Retirement dates come from the PLEXOS model XML because the Core workbook's
# `Retirements` sheet reports capacity per financial year, which cannot express
# a mid-year date such as 2029-03-31.
@testset "2026 ISP Generator retirement normalisation and events" begin
    capacity = DataFrames.DataFrame(
        "IASR ID" => ["ST01", "ST02", "ST03", "FALLBACK", "BATTERY", "NO_STATIC_ID"],
        "Technology" => [fill("Steam", 4); "Battery storage (2hrs storage)"; "Steam"],
        "Region" => "NSW",
        "Installed capacity (MW)" => [100.0, 50.0, 25.0, 80.0, 20.0, 60.0],
    )
    core = core_retirement_fixture(
        [1],
        ["Slower Growth"],
        ["CDP4 (ODP)"],
        ["ST"],
        [[175.0], [75.0], [25.0]],
        25.0,
    )
    iasr = DataFrames.DataFrame(
        "IASR ID" => ["FALLBACK", "BATTERY", "NO_STATIC_ID"],
        "Power Station" => ["Fallback Station", "Battery Station", "No Static"],
        "Technology Type" => ["Steam", "Battery storage", "Steam"],
        "Status" => "Existing",
        "Expected Closure Year (Calendar year)" => 2030,
    )
    scenarios = [(id = 1, label = "Slower Growth")]
    model_retirement_dates = DataFrames.DataFrame(
        :scenario_id => 1,
        Symbol("IASR ID") => ["ST01", "ST02", "FALLBACK", "NO_STATIC_ID"],
        :date => Dates.Date.([2027, 2028, 2030, 2030], [8, 2, 7, 12], [15, 2, 1, 31]),
    )
    normalised = ParseISP.normalize_isp2026_generator_retirements(
        capacity,
        core,
        iasr,
        scenarios;
        core_model_retirement_dates = model_retirement_dates,
    )

    @test normalised[normalised.source .== "core", Symbol("IASR ID")] == ["ST01", "ST02"]
    @test normalised[normalised.source .== "core", :date] ==
          [Dates.Date(2027, 8, 15), Dates.Date(2028, 2, 2)]
    @test normalised[normalised.source .== "iasr", Symbol("IASR ID")] ==
          ["FALLBACK", "NO_STATIC_ID"]
    @test normalised[normalised.source .== "iasr", :date] ==
          [Dates.Date(2030, 7, 1), Dates.Date(2030, 12, 31)]
    # An IASR retirement without a PLEXOS date must fail rather than use the closure year.
    @test_throws ArgumentError ParseISP.normalize_isp2026_generator_retirements(
        capacity,
        core,
        iasr,
        scenarios;
        core_model_retirement_dates = filter(
            row -> row["IASR ID"] != "FALLBACK",
            model_retirement_dates,
        ),
    )

    mktempdir() do root
        ParseISP._ensure_isp2026_retirements_aux(root; reader = _ -> normalised)
        cached = ParseISP.read_core_outlook_aux(root, ISP26(), :retirements)
        @test isequal(cached, normalised)

    end

    generator_ids = Dict("ST01" => 1, "FALLBACK" => 2)
    extra = DataFrames.DataFrame(
        :scenario_id => [1, 2],
        :CDP => ["CDP1", "CDP4 (ODP)"],
        Symbol("IASR ID") => ["ST01", "FALLBACK"],
        :date => [Dates.Date(2031, 1, 1), Dates.Date(2033, 1, 1)],
        :source => "test",
    )
    events = ParseISP._build_isp2026_generator_retirement_events(
        vcat(normalised, extra; cols = :union),
        generator_ids,
        [1, 2];
        development_path = "CDP4 (ODP)",
    )
    @test events.asset_key == ["ST01", "FALLBACK", "FALLBACK"]
    @test events.scenario == [1, 1, 2]
end

@testset "2026 ISP Generator retirement normalisation scopes station/CDP sets per scenario" begin
    capacity = DataFrames.DataFrame(
        "IASR ID" => ["BBB1", "AAA1", "CCC1"],
        "Technology" => "Steam",
        "Region" => "NSW",
        "Installed capacity (MW)" => [40.0, 60.0, 30.0],
    )
    # Scenario 1's Core sheet only lists station "BBB"; scenario 2's only
    # lists "AAA". Neither scenario's Core sheet mentions the other's
    # station, and each uses a CDP the other scenario never lists.
    core = core_retirement_fixture(
        [1, 2],
        ["Scenario One", "Scenario Two"],
        ["CDPY", "CDPX"],
        ["BBB", "AAA"],
        [[40.0, 60.0]],
        0.0,
    )
    iasr = DataFrames.DataFrame(
        "IASR ID" => ["AAA1", "CCC1"],
        "Power Station" => ["AAA Station", "CCC Station"],
        "Technology Type" => "Steam",
        "Status" => "Existing",
        "Expected Closure Year (Calendar year)" => 2030,
    )
    scenarios = [(id = 1, label = "Scenario One"), (id = 2, label = "Scenario Two")]
    model_retirement_dates = DataFrames.DataFrame(
        :scenario_id => [1, 2, 1, 1, 2],
        Symbol("IASR ID") => ["BBB1", "AAA1", "AAA1", "CCC1", "CCC1"],
        :date => Dates.Date.(
            [2028, 2029, 2031, 2032, 2033],
            [1, 1, 6, 3, 9],
            [1, 1, 30, 15, 1],
        ),
    )
    normalised = ParseISP.normalize_isp2026_generator_retirements(
        capacity,
        core,
        iasr,
        scenarios;
        core_model_retirement_dates = model_retirement_dates,
    )

    actual = Set(
        (row.scenario_id, row.CDP, row[Symbol("IASR ID")], row.source, row.date) for
        row in eachrow(normalised)
    )
    # AAA1/scenario 1/iasr is present only if station "AAA" from scenario 2's
    # Core sheet does not suppress scenario 1's own IASR fallback for it, and
    # CCC1 appears exactly once per scenario, each tagged with only that
    # scenario's own CDP - not the other scenario's.
    expected = Set([
        (1, "CDPY", "BBB1", "core", Dates.Date(2028, 1, 1)),
        (2, "CDPX", "AAA1", "core", Dates.Date(2029, 1, 1)),
        (1, "CDPY", "AAA1", "iasr", Dates.Date(2031, 6, 30)),
        (1, "CDPY", "CCC1", "iasr", Dates.Date(2032, 3, 15)),
        (2, "CDPX", "CCC1", "iasr", Dates.Date(2033, 9, 1)),
    ])
    @test actual == expected
end

@testset "2026 ISP Generator static rows record filled source gaps" begin
    inventory = reverse(generator_inventory_fixture())
    operation = DataFrames.DataFrame(
        Symbol("IASR ID") => ["G1", "G2"],
        Symbol("Min Stable Level (MW)") => [40, missing],
        Symbol("Max Ramp Up (MW/min)") => [3, missing],
        Symbol("Max Ramp Down (MW/min)") => [3, missing],
        :source_row => [13, 14],
    )
    summary_mapping = DataFrame(
        Symbol("IASR ID / DLT names") => ["G1", "G2"],
        Symbol("Forced outage rate") => ["Coal", "Gas"],
        :source_row => [13, 14],
    )
    reliability = DataFrame(
        Symbol("Fuel type") => repeat(["Coal", "Gas"], inner = 5),
        :Property => repeat(
            [
                "Full outage (% of time)",
                "Partial outage (% of time)",
                "Partial Outage Derating Factor (%)",
                "Full outage MTTR (hrs)",
                "Partial outage MTTR (hrs)",
            ],
            2,
        ),
        Symbol("2025-26") => [0.02, 0.01, 0.5, 30.0, 10.0, fill(missing, 5)...],
        :source_row => 13:22,
    )
    emissions = DataFrames.DataFrame(
        Symbol("IASR ID") => ["G1", "G2"],
        Symbol("Scope 1 emissions intensity (kg/MWh as-gen)") => [900, missing],
        :source_row => [9, 10],
    )
    missing_fields = Dict{String,Vector{Symbol}}()
    rows = ParseISP._build_isp2026_generator_static_rows(
        inventory;
        identity_catalogue = generator_catalogue_fixture(inventory),
        min_up_down_time = Dict("A" => 6.0),
        emissions,
        operation,
        summary_mapping,
        reliability,
        missing_fields,
    )
    @test rows.rup == [3.0, 9999.0]
    @test missing_fields["G1"] == Symbol[]
    @test sort(missing_fields["G2"]) == sort([
        :up_time,
        :down_time,
        :pmin,
        :fullout,
        :partialout,
        :derate,
        :mttrfull,
        :mttrpart,
        :rup,
        :rdw,
        :co2,
    ])
end

@testset "Generator ramp rates mirror unusable values" begin
    ramps(rup, rdw) = (r = ParseISP._generator_ramps(rup, rdw); (r.rup, r.rdw, r.unknown))
    # OsborneGT lists `Max Ramp Down (MW/min)` = 0.0 in the 2026 workbook.
    @test ramps(3.0, 0.0) == (3.0, 3.0, [:rdw])
    @test ramps(missing, 2.5) == (2.5, 2.5, [:rup])
    @test ramps(-1.0, missing) == (9999.0, 9999.0, [:rup, :rdw])
    # `Assumed sufficiently high` is the no-limit rate for its own direction only.
    high = ParseISP._isp_number("Assumed sufficiently high", nothing, 1, "test", :rdw)
    @test ramps(4.2, high) == (4.2, 9999.0, Symbol[])
    @test ramps(high, 0.0) == (9999.0, 9999.0, [:rdw])
end

@testset "2026 ISP Generator unit evidence verifies one-unit rows" begin
    rows = DataFrames.DataFrame(
        asset_key = ["BW01", "NEW_OCGT", "NOPLACE"],
        name = ["Bayswater", "OCGT candidate", "Nowhere"],
        fuel = ["Black coal", "Gas", "Gas"],
        investment = [false, true, false],
        n = [1, 0, 1],
        capacity = Union{Missing,Float64}[660.0, 60.0, missing],
    )
    catalogue = DataFrames.DataFrame(
        asset_key = ["NOPLACE", "BW01", "NEW_OCGT"],
        name = ["Zero Station", "Bayswater", "OCGT candidate"],
        source_row = [12, 10, 400],
        capacity_source_row = Union{Missing,Int}[52, 50, missing],
        new_capacity_source_row = Union{Missing,Int}[missing, missing, 7],
    )
    stations = Dict(
        "Bayswater" => [4, "Coal", "Coal", "Steam", -32.39, 150.95],
        "Zero Station" => [1, "Natural Gas", "OCGT", "OCGT", 0.0, 0.0],
    )
    result = ParseISP._isp2026_generator_unit_evidence(
        rows,
        catalogue;
        missing_fields = Dict("BW01" => [:rup]),
        stations,
    )
    evidence = result.unit_evidence
    @test evidence.member_asset_key == ["BW01", "NEW_OCGT", "NOPLACE"]
    @test evidence.representation == [:finite_thermal, :investment_archetype, :unresolved]
    @test result.details["BW01"].basis == :verified_unit_partition
    @test evidence.unit_count == [1, 0, 1]
    @test isequal(evidence.unit_capacity_mw, [660.0, 60.0, NaN])
    @test evidence.site_verified == [true, false, true]
    @test isequal(
        evidence.site_key,
        ["-32.39,150.95", missing, "isp2026:station:Zero Station"],
    )
    @test result.details["BW01"].unknown_parameters == [:rup]
    @test result.details["NOPLACE"].unknown_parameters == [:capacity]
end


@testset "2026 candidate ratings preserve nominal capacity at a season boundary" begin
    # Seasonal ratings C12:E13 are percentage points; Maximum capacity M12 is265 MW.
    raw = Any[
        "Technology Type" "Summer Peak" "Summer Typical" "Winter";
        "OCGT (small GT)" 94.44 97.2 99.92;
        "OCGT (large GT)" 86.38 92.22 98.52
    ]
    source = ParseISP.ISP2026InputsWorkbook(
        Dict{Symbol,NamedTuple}(
            :seasonal_ratings_new_generation_technology_seasonal_ratings =>
                (cells = raw,),
        ),
    )
    factors = ParseISP.read_isp2026_technology_seasonal_ratings(source)
    # TAS has no Timeslice row, so its candidate stays at the Winter rating.
    generators = DataFrames.DataFrame(
        output_order = [1, 2],
        asset_key = ["THERMAL", "TAS THERMAL"],
        pmax = [265.0, 265.0],
        capacity = [265.0, 265.0],
        n = [2, 1],
    )
    candidates = DataFrames.DataFrame(
        asset_key = ["THERMAL", "TAS THERMAL"],
        technology = ["OCGT (large GT)", "OCGT (large GT)"],
        unit_size_mw = [265.0, 265.0],
        region = ["NSW", "TAS"],
    )
    slices = DataFrames.DataFrame(
        date = [DateTime(2026, 3, 31), DateTime(2026, 4, 1), DateTime(2026, 11, 1)],
        nem_region = "NSW",
        state = [:peak, :winter, :summer],
    )
    events = ParseISP._thermal_candidate_seasonal_pmax_events(
        generators,
        candidates,
        factors,
        slices,
        [1],
        DateTime(2026, 3, 31),
        DateTime(2026, 11, 1),
        [DateTime(2026, 7, 1)],
    )
    @test events.value ≈ [228.907, 261.078, 244.383, 261.078]
    @test events.source_row == [13, 13, 13, 13]
    @test (generators.capacity, generators.n) == ([265.0, 265.0], [2, 1])
end
