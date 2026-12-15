using DataFrames
using Dates
using Test

function _native_halfhour_test_profiles(values_by_date; rooftop::Bool = false)
    rows = NamedTuple[]
    for (index, (date, values)) in enumerate(values_by_date)
        profile = merge(
            (
                source_file = "manual_trace_$(index).csv",
                source_row = index + 1,
                scenario = 1,
                subregion = "TEST",
                reference_year = 2000,
                poe = 10,
                date = date,
            ),
            NamedTuple{ParseISP._NORMALIZED_HALF_HOUR_COLUMNS}(Tuple(values)),
        )
        rooftop && (profile = merge(profile, (area = "all",)))
        push!(rows, profile)
    end
    return DataFrame(reverse(rows))
end

function _native_halfhour_test_target(id_field::Symbol)
    return DataFrame([
        :id => Int[],
        id_field => Int[],
        :scenario => Int[],
        :date => DateTime[],
        :value => Float64[],
    ])
end

@testset "Native half-hour demand and rooftop-PV schedules" begin
    demand_day_1 = zeros(48)
    demand_day_1[[1, 2, 47, 48]] = [1.0, 3.0, 6.0, 10.0]
    demand_day_2 = zeros(48)
    demand_day_2[[1, 2, 47, 48]] = [12.0, 16.0, 20.0, 28.0]
    demand_profiles = _native_halfhour_test_profiles([
        (Date(2020, 12, 31), demand_day_1),
        (Date(2021, 1, 1), demand_day_2),
    ],)
    demand_ids = DataFrame(subregion = ["TEST"], id_dem = [7])
    halfhour_problems = DataFrame(
        scenario = [1],
        dstart = [DateTime(2020, 12, 31)],
        dend = [DateTime(2021, 1, 1, 23, 30)],
    )

    demand_30 = _native_halfhour_test_target(:id_dem)
    ParseISP.populate_demand_load_schedule!(
        demand_30,
        halfhour_problems,
        demand_ids,
        demand_profiles;
        reference_year = 2000,
        poe = 10,
    )
    @test demand_30.value == vcat(demand_day_1, demand_day_2)
    @test demand_30.date ==
          collect(DateTime(2020, 12, 31):Minute(30):DateTime(2021, 1, 1, 23, 30))

    hourly_problems = DataFrame(
        scenario = [1],
        dstart = [DateTime(2020, 12, 31)],
        dend = [DateTime(2021, 1, 1, 23)],
    )
    demand_60 = _native_halfhour_test_target(:id_dem)
    ParseISP.populate_demand_load_schedule!(
        demand_60,
        hourly_problems,
        demand_ids,
        demand_profiles;
        reference_year = 2000,
        poe = 10,
        tstep = 60,
    )
    expected_demand_hourly = zeros(48)
    expected_demand_hourly[[1, 24, 25, 48]] = [2.0, 8.0, 14.0, 24.0]
    @test demand_60.value == expected_demand_hourly
    @test demand_60.date == collect(DateTime(2020, 12, 31):Hour(1):DateTime(2021, 1, 1, 23))

    rooftop_day_1 = zeros(48)
    rooftop_day_1[[1, 2, 47, 48]] = [1.123456, 3.765432, 6.123456, 10.654321]
    rooftop_day_2 = zeros(48)
    rooftop_day_2[[1, 2, 47, 48]] = [12.123456, 16.987654, 20.246824, 28.753184]
    rooftop_profiles = _native_halfhour_test_profiles(
        [(Date(2020, 12, 31), rooftop_day_1), (Date(2021, 1, 1), rooftop_day_2)];
        rooftop = true,
    )
    generator_ids = DataFrame(subregion = ["TEST"], id_gen = [9])

    rooftop_30 = _native_halfhour_test_target(:id_gen)
    ParseISP.populate_rooftop_pv_schedule!(
        rooftop_30,
        halfhour_problems,
        generator_ids,
        rooftop_profiles;
        reference_year = 2000,
        poe = 10,
    )
    # Rooftop-PV values round to four decimal places.
    @test rooftop_30.value[[1, 2, 47, 48, 49, 50, 95, 96]] ==
          [1.1235, 3.7654, 6.1235, 10.6543, 12.1235, 16.9877, 20.2468, 28.7532]

    rooftop_60 = _native_halfhour_test_target(:id_gen)
    ParseISP.populate_rooftop_pv_schedule!(
        rooftop_60,
        hourly_problems,
        generator_ids,
        rooftop_profiles;
        reference_year = 2000,
        poe = 10,
        tstep = 60,
    )
    expected_rooftop_hourly = zeros(48)
    expected_rooftop_hourly[[1, 24, 25, 48]] = [2.4444, 8.3889, 14.5556, 24.5]
    @test rooftop_60.value == expected_rooftop_hourly
end

@testset "Demand and rooftop-PV schedule identity maps" begin
    function id_map_static(;
        buses = ["B", "A"],
        demand = ["DEM_A", "DEM_B"],
        generators = ["RTPV_B", "COAL_X", "RTPV_A"],
    )
        ts = ParseISP.ParseISPtimeStatic()
        ts.bus = DataFrame(name = buses)
        ts.dem = DataFrame(name = demand, id_dem = collect(4:(3+length(demand))))
        ts.gen = DataFrame(name = generators, id_gen = collect(eachindex(generators)))
        return ts
    end
    ts = id_map_static()
    demand_ids, subregions = ParseISP.demand_schedule_ids(ts)
    @test subregions == ["B", "A"]
    @test demand_ids == DataFrame(subregion = ["B", "A"], id_dem = [5, 4])
    @test ParseISP.rooftop_schedule_ids(ts, subregions) ==
          DataFrame(subregion = ["B", "A"], id_gen = [1, 3])

    # A Demand without a Bus, a duplicate Demand or a duplicate Bus must fail rather than
    # drop or double a subregion's load.
    @test_throws ArgumentError ParseISP.demand_schedule_ids(
        id_map_static(demand = ["DEM_A", "DEM_B", "DEM_C"]),
    )
    @test_throws ArgumentError ParseISP.demand_schedule_ids(
        id_map_static(demand = ["DEM_A", "DEM_B", "DEM_A"]),
    )
    @test_throws ArgumentError ParseISP.demand_schedule_ids(
        id_map_static(buses = ["B", "A", "B"]),
    )
    # A missing or duplicate rooftop Generator must fail rather than drop or double rooftop PV.
    @test_throws ArgumentError ParseISP.rooftop_schedule_ids(
        id_map_static(generators = ["RTPV_B", "COAL_X"]),
        subregions,
    )
    @test_throws ArgumentError ParseISP.rooftop_schedule_ids(
        id_map_static(generators = ["RTPV_B", "RTPV_A", "RTPV_A"]),
        subregions,
    )
end
