using DataFrames
using Dates

function normalised_pipeline_fixture()
    # Synthetic values define the oracle; they are not assumptions about a real plant.
    properties = (
        fuel = "Gas",
        fuel_backup = String[],
        tech = "OCGT",
        type = "OCGT",
        capacity = 100.0,
        fullout = 0.1,
        partialout = 0.0,
        derate = 0.0,
        mttrfull = 24.0,
        mttrpart = 1.0,
        id_bus = 1,
        pmin = 0.0,
        pmax = 100.0,
        rup = 100.0,
        rdw = 100.0,
        investment = false,
        active = true,
        cvar = 1.0,
        cfuel = 2.0,
        cvom = 3.0,
        fom_per_kw_year = 4.0,
        co2 = 0.0,
        slope = 0.6,
        hrate = 1.0,
        aux = 0.0,
        pfrmax = 0.0,
        g = 0.0,
        inertia = 4.0,
        ffr = false,
        pfr = true,
        res2 = false,
        res3 = false,
        powerfactor = 1.0,
        latitude = -35.0,
        longitude = 149.0,
        n = 1,
        contingency = false,
        down_time = 0.0,
        up_time = 0.0,
        last_state = 0.0,
        last_state_period = 0.0,
        last_state_output = 0.0,
        start_up_cost = 0.0,
        shut_down_cost = 0.0,
        start_up_time = 0.0,
        shut_down_time = 0.0,
    )
    generator_rows = DataFrame([
        merge(properties, (output_order = 1, asset_key = "A", name = "A", alias = "A")),
        merge(properties, (output_order = 2, asset_key = "B", name = "B", alias = "B")),
        merge(properties, (output_order = 3, asset_key = "C", name = "C", alias = "C")),
        merge(
            properties,
            (
                output_order = 4,
                asset_key = "D",
                name = "D",
                alias = "D",
                capacity = 90.0,
                pmax = 90.0,
            ),
        ),
        merge(
            properties,
            (
                output_order = 5,
                asset_key = "AGG",
                name = "Aggregate",
                alias = "AGG",
                capacity = 300.0,
                pmax = 300.0,
            ),
        ),
        merge(
            properties,
            (
                output_order = 6,
                asset_key = "INV",
                name = "Investment",
                alias = "INV",
                investment = true,
                n = 0,
            ),
        ),
    ])
    unit_evidence = DataFrame(
        member_asset_key = ["A", "B", "C", "D", "AGG", "INV"],
        source_asset_key = ["A", "B", "C", "D", "AGG", "INV"],
        site_key = fill("SYNTHETIC_SITE", 6),
        site_verified = fill(true, 6),
        representation = [
            :finite_physical_unit_fleet,
            :finite_physical_unit_fleet,
            :finite_physical_unit_fleet,
            :finite_physical_unit_fleet,
            :aggregate_capacity_block,
            :investment_archetype,
        ],
        unit_count = [1, 1, 1, 1, 1, 0],
        unit_capacity_mw = [100.0, 100.0, 100.0, 90.0, 300.0, 100.0],
        source_ref = [
            "synthetic:A",
            "synthetic:B",
            "synthetic:C",
            "synthetic:D",
            "synthetic:AGG",
            "synthetic:INV",
        ],
    )
    member_events = DataFrame(
        output_order = collect(1:12),
        asset_key = ["A", "A", "B", "B", "B", "C", "C", "C", "D", "D", "INV", "INV"],
        scenario = fill(1, 12),
        date = [
            DateTime(2028, 1, 1),
            DateTime(2029, 1, 1),
            DateTime(2028, 1, 1),
            DateTime(2028, 3, 1),
            DateTime(2029, 2, 1),
            DateTime(2028, 1, 1),
            DateTime(2028, 7, 1),
            DateTime(2029, 2, 1),
            DateTime(2028, 1, 1),
            DateTime(2028, 7, 1, 23, 30),
            DateTime(2028, 1, 1),
            DateTime(2028, 7, 1),
        ],
        value = [1, 0, 0, 1, 0, 0, 1, 0, 1, 0, 0, 2],
        source_row = Union{Missing,Int}[1, 1, 2, 2, 2, 3, 3, 3, 4, 4, 6, 6],
        event = [
            :commissioning,
            :retirement,
            :precommission,
            :commissioning,
            :retirement,
            :precommission,
            :commissioning,
            :retirement,
            :commissioning,
            :retirement,
            :precommission,
            :commissioning,
        ],
    )
    fleet_expected = DataFrame(
        date = [
            DateTime(2028, 1, 1),
            DateTime(2028, 3, 1),
            DateTime(2028, 7, 1),
            DateTime(2029, 1, 1),
            DateTime(2029, 2, 1),
        ],
        A = [1, 1, 1, 0, 0],
        B = [0, 1, 1, 1, 0],
        C = [0, 0, 1, 1, 0],
        count = [1, 2, 3, 2, 0],
        per_unit_capacity_mw = [100.0, 100.0, 100.0, 100.0, 0.0],
        installed_capacity_mw = [100.0, 200.0, 300.0, 200.0, 0.0],
    )
    window = (dstart = DateTime(2028, 6, 30), dend = DateTime(2028, 7, 1, 23, 30))
    line_initial = (fwcap = 100.0, rvcap = 80.0, n_tl = 1, n_cir = 1)
    line_history = [
        (
            date = DateTime(2028, 3, 1),
            value = (fwcap = 120.0, rvcap = 90.0, n_tl = 1, n_cir = 2),
        ),
        (
            date = DateTime(2028, 7, 1, 23, 30),
            value = (fwcap = 150.0, rvcap = 110.0, n_tl = 2, n_cir = 4),
        ),
    ]
    demand = DataFrame(subregion = ["TEST"], id_dem = [7])
    halfhour_columns = Tuple(Symbol("hh", lpad(string(i), 2, '0')) for i = 1:48)
    profiles = DataFrame([
        merge(
            (
                source_file = "synthetic_demand.csv",
                source_row = 2,
                scenario = 1,
                subregion = "TEST",
                reference_year = 2000,
                poe = 10,
                date = Date(2028, 6, 30),
            ),
            NamedTuple{halfhour_columns}(Tuple(repeat([10.0, 30.0], 24))),
        ),
        merge(
            (
                source_file = "synthetic_demand.csv",
                source_row = 3,
                scenario = 1,
                subregion = "TEST",
                reference_year = 2000,
                poe = 10,
                date = Date(2028, 7, 1),
            ),
            NamedTuple{halfhour_columns}(Tuple(repeat([20.0, 40.0], 24))),
        ),
    ])
    return (;
        generator_rows,
        unit_evidence,
        member_events,
        fleet_expected,
        window,
        line_initial,
        line_history,
        demand,
        profiles,
    )
end

function normalised_static_tables(generator_rows, edition::Integer)
    tables = (
        bus = DataFrame(
            output_order = [1],
            name = ["TEST"],
            alias = ["TEST"],
            active = [true],
            latitude = [-35.0],
            longitude = [149.0],
            id_area = [1],
            ref = [true],
            source_row = [1],
        ),
        demand = DataFrame(
            output_order = [1],
            name = ["DEM_TEST"],
            bus_name = ["TEST"],
            load_mw = [10.0],
            active = [true],
            controllable = [false],
            voll_per_mwh = [30000.0],
            price_cap_per_mwh = [23200.0],
            contingency = [false],
            icl = [false],
            source_row = [1],
        ),
        network = (
            lines = ParseISP._empty_line_rows(),
            investments = ParseISP._empty_line_rows(),
        ),
        generator = (
            rows = generator_rows,
            unit_evidence = ParseISP._generator_aggregate_unit_evidence(
                generator_rows,
                "synthetic",
            ).unit_evidence,
        ),
        storage = (
            rows = DataFrame([
                column => Any[] for column in ParseISP._ESS_NORMALIZED_COLUMNS
            ]),
        ),
        der = (
            dsp_rows = DataFrame(
                output_order = [1],
                band_key = ["DSP_BAND1"],
                cost_red_per_mwh = [1.0],
            ),
            dsp_buses = ["TEST"],
            ev_rows = DataFrame(
                output_order = Int[],
                bus_name = String[],
                name = String[],
                cost_red_per_mwh = Float64[],
            ),
        ),
    )
    edition == 2024 && return tables
    empty_static = ParseISP.ParseISPtimeStatic()
    gas = (;
        gas_pipeline = select(empty_static.gas_pipeline, Not(:id_gpip)),
        gas_processing = select(empty_static.gas_processing, Not(:id_gprc)),
        gas_storage = select(empty_static.gas_storage, Not(:id_gsto)),
        gas_basin = select(empty_static.gas_basin, Not(:id_gbas)),
        offtake_generators = ParseISP.GAS2026_OFFTAKE_GENERATORS,
    )
    gas.gas_processing.basin_key = Union{Missing,String}[]
    hydrogen = (
        rows = DataFrame(
            name = String[],
            type = String[],
            id_rez = String[],
            bus = String[],
            demand = Union{Missing,String}[],
        ),
    )
    return merge(tables, (; gas, hydrogen))
end
