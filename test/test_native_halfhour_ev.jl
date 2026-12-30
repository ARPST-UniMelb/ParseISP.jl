using DataFrames
using Dates
using ParseISP
using Test

function _native_ev_fixture()
    private_values = fill(100.0, 48)
    private_values[[1, 2, 48]] = [101.1, 203.2, 509.4]
    fleet_values = fill(200.0, 48)
    fleet_values[[1, 2, 48]] = [10.3, 21.1, 31.3]

    profiles = DataFrame(
        state = ["NSW", "NSW"],
        vehicle_type = ["car", "van"],
        category = ["private", "fleet"],
        charging_profile = ["home", "depot"],
        day_type = [:weekday, :weekday],
        source_row = [1, 2],
    )
    for (index, column) in enumerate(ParseISP._NORMALIZED_HALF_HOUR_COLUMNS)
        profiles[!, column] = [private_values[index], fleet_values[index]]
    end

    vehicle_numbers = DataFrame(
        scenario = [1, 1, 1, 1],
        state = fill("NSW", 4),
        vehicle_type = ["car", "van", "car", "van"],
        category = ["private", "fleet", "private", "fleet"],
        financial_year = [2024, 2024, 2025, 2025],
        number = [2.0, 4.0, 3.0, 5.0],
    )
    charging_shares = DataFrame(
        scenario = [1, 1, 1, 1],
        state = fill("NSW", 4),
        category = ["private", "fleet", "private", "fleet"],
        charging_profile = ["home", "depot", "home", "depot"],
        financial_year = [2024, 2024, 2025, 2025],
        share = [0.75, 0.5, 0.75, 0.5],
        source_row = [1, 2, 3, 4],
    )
    subregional_allocation = DataFrame(
        scenario = [1, 1, 1, 1],
        financial_year = [2024, 2024, 2025, 2025],
        state = fill("NSW", 4),
        id_bus = [1, 2, 1, 2],
        share = [0.4, 0.6, 0.25, 0.75],
        output_order = [1, 2, 1, 2],
        source_row = [1, 2, 3, 4],
    )
    der_ids = DataFrame(id_bus = [1, 2], id_der = [101, 102])

    return (; profiles, vehicle_numbers, charging_shares, subregional_allocation, der_ids)
end

function _native_ev_build(problems, fixture; kwargs...)
    return ParseISP.build_ev_der_schedule(
        problems,
        fixture.profiles,
        fixture.vehicle_numbers,
        fixture.charging_shares,
        fixture.subregional_allocation,
        fixture.der_ids;
        kwargs...,
    )
end

function _native_ev_value(rows, id_der, date)
    return only(rows.value[(rows.id_der .== id_der) .& (rows.date .== date)])
end

@testset "Native half-hour EV DER schedule" begin
    fixture = _native_ev_fixture()
    fy_problems = DataFrame(
        scenario = [1],
        dstart = [DateTime(2025, 6, 30)],
        dend = [DateTime(2025, 7, 1, 23, 30)],
    )
    half_hour = _native_ev_build(fy_problems, fixture)

    @test nrow(half_hour) == 2 * 2 * 48

    # FY2024's first source values weight to 172.25 kW before the 40/60 allocation.
    @test _native_ev_value(half_hour, 101, DateTime(2025, 6, 30, 0, 0)) == 0.069
    @test _native_ev_value(half_hour, 102, DateTime(2025, 6, 30, 0, 0)) == 0.103
    @test _native_ev_value(half_hour, 101, DateTime(2025, 6, 30, 23, 30)) == 0.331
    @test _native_ev_value(half_hour, 102, DateTime(2025, 6, 30, 23, 30)) == 0.496
    # 1 July selects FY2025 counts and its distinct 25/75 allocation shares.
    @test _native_ev_value(half_hour, 101, DateTime(2025, 7, 1, 0, 0)) == 0.063
    @test _native_ev_value(half_hour, 102, DateTime(2025, 7, 1, 0, 0)) == 0.190
    @test _native_ev_value(half_hour, 101, DateTime(2025, 7, 1, 23, 30)) == 0.306
    @test _native_ev_value(half_hour, 102, DateTime(2025, 7, 1, 23, 30)) == 0.918

    calendar_problems = DataFrame(
        scenario = [1],
        dstart = [DateTime(2025, 12, 31, 23)],
        dend = [DateTime(2026, 1, 1, 0, 30)],
    )
    calendar_boundary = _native_ev_build(calendar_problems, fixture)
    @test sort(unique(calendar_boundary.date)) == [
        DateTime(2025, 12, 31, 23, 0),
        DateTime(2025, 12, 31, 23, 30),
        DateTime(2026, 1, 1, 0, 0),
        DateTime(2026, 1, 1, 0, 30),
    ]
    @test _native_ev_value(calendar_boundary, 101, DateTime(2025, 12, 31, 23, 30)) == 0.306
    @test _native_ev_value(calendar_boundary, 102, DateTime(2026, 1, 1, 0, 0)) == 0.190

    hourly_problems = DataFrame(
        scenario = [1],
        dstart = [DateTime(2025, 6, 30)],
        dend = [DateTime(2025, 6, 30, 23)],
    )
    hourly = _native_ev_build(hourly_problems, fixture; tstep = 60)
    # The first hourly value is the adjacent-pair mean, with weights 1.5 and 2.0.
    @test _native_ev_value(hourly, 101, DateTime(2025, 6, 30, 0, 0)) == 0.104
    @test _native_ev_value(hourly, 102, DateTime(2025, 6, 30, 0, 0)) == 0.156
end

@testset "EV source financial-year labels" begin
    parse_year = ParseISP.ev_financial_year
    @test parse_year("2024-25") == 2024
    @test parse_year("2024_25") == 2024
    @test parse_year(" 2099_00 ") == 2099
end

@testset "2024 ISP EV inputs bind to static IDs and conserve a 60/40 state total" begin
    profiles = DataFrame(
        state = ["QLD", "QLD"],
        vehicle_type = ["car", "car"],
        category = ["private", "private"],
        charging_profile = ["home", "home"],
        day_type = [:weekday, :weekend],
        source_row = [1, 2],
    )
    for column in ParseISP._NORMALIZED_HALF_HOUR_COLUMNS
        profiles[!, column] = [1.0, 1.0]
    end
    # 1000 vehicles at 1 kW each make 1 MW; scenario 2 has no vehicles.
    vehicle_numbers = DataFrame(
        scenario = [1, 2],
        state = ["QLD", "QLD"],
        vehicle_type = ["car", "car"],
        category = ["private", "private"],
        financial_year = [2025, 2025],
        number = [1000.0, 0.0],
    )
    charging_shares = DataFrame(
        scenario = [1, 2],
        state = ["QLD", "QLD"],
        category = ["private", "private"],
        charging_profile = ["home", "home"],
        financial_year = [2025, 2025],
        share = [1.0, 1.0],
        source_row = [1, 2],
    )
    allocation_source = DataFrame(
        state = fill("QLD", 4),
        subregion = ["NQ", "CQ", "NQ", "CQ"],
        scenario = [1, 1, 2, 2],
        year = fill("2025_26", 4),
        share = [0.6, 0.4, 0.6, 0.4],
    )
    ts = ParseISP.ParseISPtimeStatic()
    ts.bus = DataFrame(id_bus = [8, 9], name = ["NQ", "CQ"])
    ts.dem = DataFrame(id_dem = [3, 4], id_bus = [8, 9], name = ["DEM_NQ", "DEM_CQ"])
    ts.der = DataFrame(id_der = [21, 22], id_dem = [3, 4], tech = ["EV", "EV"])
    sources = (; profiles, vehicle_numbers, charging_shares, allocation_source)

    inputs = ParseISP._isp_bind_ev_inputs(ISP24(), sources, ts)
    @test inputs.allocations.id_bus == [8, 9, 8, 9]
    @test inputs.der_ids.id_bus == [8, 9]
    @test inputs.der_ids.id_der == [21, 22]

    problems = DataFrame(
        scenario = [1, 2],
        dstart = fill(DateTime(2025, 7, 1), 2),
        dend = fill(DateTime(2025, 7, 1, 0, 30), 2),
    )
    build(inputs, problems) = ParseISP.build_ev_der_schedule(
        problems,
        inputs.profiles,
        inputs.vehicle_numbers,
        inputs.charging_shares,
        inputs.allocations,
        inputs.der_ids,
    )
    rows = build(inputs, problems)
    first_step = rows[(rows.scenario .== 1) .& (rows.date .== DateTime(2025, 7, 1)), :]
    @test first_step.id_der == [21, 22]
    @test first_step.value == [0.6, 0.4]
    @test all(==(0.0), rows.value[rows.scenario .== 2])
end

@testset "2026 ISP EV demand reduction splits AEMO's regional EV trace" begin
    mktempdir() do root
        mkpath(joinpath(root, "Traces"))
        header = ["Year", "Month", "Day", lpad.(1:48, 2, '0')...]
        # 100 to 147 MW on 30 June and 200 to 247 MW on 1 July, in every region.
        rows = [[2029, 6, 30, 100:147...], [2029, 7, 1, 200:247...]]
        for region in ("NSW", "QLD", "SA", "TAS", "VIC")
            file = "$(region)_RefYear_2011_STEP_CHANGE_POE50_EV.csv"
            _write_test_csv(joinpath(root, "Traces", file), header, rows)
        end
        sa = Dict("CSA" => (0.5, 0.6), "NSA" => (0.3, 0.3), "SESA" => (0.2, 0.1))
        shares = Dict(
            (2, bus.name, fy) => get(sa, bus.name, (1.0, 1.0))[index] for
            bus in ParseISP.ISP26_BUS_CONVENTION for
            (index, fy) in enumerate((2028, 2029))
        )
        ev = (
            traces = ParseISP._read_isp2026_ev_traces(root, [2], [2029]),
            shares,
            der_ids = DataFrame(subregion = ["CSA", "NSA", "SESA"], id_der = [21, 22, 23]),
        )
        problems = DataFrame(
            scenario = [2, 2],
            dstart = [DateTime(2029, 6, 30), DateTime(2029, 7, 1)],
            dend = [DateTime(2029, 6, 30, 23, 30), DateTime(2029, 7, 1, 23, 30)],
        )
        function build(problems, tstep)
            target = ParseISP.schema_to_dataframe(ParseISP.MOD_DER_PRED_MAX)
            ParseISP._populate_isp_ev_der_schedule!(ISP26(), target, problems, ev, tstep)
            return target
        end
        rows = build(problems, 30)
        @test _native_ev_value(rows, 21, DateTime(2029, 6, 30)) == 50.0
        @test _native_ev_value(rows, 23, DateTime(2029, 6, 30, 23, 30)) == 29.4
        # 1 July takes the next financial year's shares.
        @test _native_ev_value(rows, 21, DateTime(2029, 7, 1)) == 120.0
        @test _native_ev_value(rows, 23, DateTime(2029, 7, 1, 23, 30)) == 24.7
        total = combine(groupby(rows, :date), :value => sum => :value)
        @test total.value ≈ [100:147; 200:247]

        problems.dend = [DateTime(2029, 6, 30, 23), DateTime(2029, 7, 1, 23)]
        @test _native_ev_value(build(problems, 60), 21, DateTime(2029, 6, 30)) == 50.25
    end
end
