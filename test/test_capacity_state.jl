using Test
using Dates
using DataFrames
using ParseISP

isdefined(@__MODULE__, :normalised_pipeline_fixture) ||
    include(joinpath(@__DIR__, "support", "normalised_pipeline_fixture.jl"))

@testset "Finite per-unit capacity, aggregate blocks and investment counts" begin
    fixture = normalised_pipeline_fixture()
    ts = ParseISP.ParseISPtimeStatic()
    ids = Dict("A" => 1, "B" => 2, "C" => 3, "D" => 4, "AGG" => 5, "INV" => 6)
    ParseISP.append_generator_output!(ts.gen, fixture.generator_rows; ids)
    tv = ParseISP.ParseISPtimeVarying()
    ParseISP.append_generator_n_events!(tv.gen_n, fixture.member_events, ids, Set([1]))
    ParseISP._materialize_lifecycle_capabilities!(ts, tv)

    @test ts.gen.n == [1, 1, 1, 1, 1, 0]
    @test ts.gen.capacity == [100.0, 100.0, 100.0, 90.0, 300.0, 100.0]
    for (key, dates, values) in (
        ("A", [DateTime(2028, 1, 1), DateTime(2029, 1, 1)], [100.0, 0.0]),
        (
            "B",
            [DateTime(2028, 1, 1), DateTime(2028, 3, 1), DateTime(2029, 2, 1)],
            [0.0, 100.0, 0.0],
        ),
        (
            "C",
            [DateTime(2028, 1, 1), DateTime(2028, 7, 1), DateTime(2029, 2, 1)],
            [0.0, 100.0, 0.0],
        ),
        ("D", [DateTime(2028, 1, 1), fixture.window.dend], [90.0, 0.0]),
        ("INV", [DateTime(2028, 1, 1), DateTime(2028, 7, 1)], [0.0, 100.0]),
    )
        for target in (tv.gen_capacity, tv.gen_pmax)
            rows = target[target.id_gen .== ids[key], :]
            @test rows.date == dates
            @test rows.value == values
        end
    end
    @test tv.gen_n.value[tv.gen_n.id_gen .== 6] == [0, 2]
end

function _lifecycle_events(entries)
    events = ParseISP._empty_identity_events()
    for (index, (key, scenario, date, value, label)) in enumerate(entries)
        push!(events, ParseISP._identity_event(index, key, scenario, date, value, label))
    end
    return events
end

_lifecycle_rows(pairs...) = DataFrame(
    asset_key = [pair[1] for pair in pairs],
    scenario = [pair[2] for pair in pairs],
)

function _lifecycle_history(projected, key, scenario = 1)
    rows = projected[(projected.asset_key .== key) .& (projected.scenario .== scenario), :]
    return collect(zip(rows.date, rows.value))
end

@testset "Lifecycle event projection over explicit timelines" begin
    year = (dstart = DateTime(2030, 1, 1), dend = DateTime(2030, 12, 31, 23, 30))
    events = _lifecycle_events([
        ("EARLY", 1, DateTime(2029, 7, 1), 2, :commissioning),
        ("AT_START", 1, DateTime(2030, 1, 1), 3, :commissioning),
        ("FINAL", 1, DateTime(2030, 12, 31, 23, 30), 0, :retirement),
        ("CYCLE", 1, DateTime(2030, 3, 1), 2, :commissioning),
        ("CYCLE", 1, DateTime(2030, 9, 1), 0, :retirement),
    ])
    rows = _lifecycle_rows(
        ("ALWAYS", 1),
        ("EARLY", 1),
        ("AT_START", 1),
        ("FINAL", 1),
        ("CYCLE", 1),
    )
    initial = Dict(
        ("ALWAYS", 1) => 2,
        ("EARLY", 1) => 0,
        ("AT_START", 1) => 0,
        ("FINAL", 1) => 2,
        ("CYCLE", 1) => 0,
    )
    projected =
        ParseISP.project_lifecycle_events(events, rows, year; initial_values = initial)
    @test _lifecycle_history(projected, "ALWAYS") == [(DateTime(2030, 1, 1), 2)]
    @test _lifecycle_history(projected, "EARLY") == [(DateTime(2030, 1, 1), 2)]
    @test _lifecycle_history(projected, "AT_START") == [(DateTime(2030, 1, 1), 3)]
    @test _lifecycle_history(projected, "FINAL") ==
          [(DateTime(2030, 1, 1), 2), (DateTime(2030, 12, 31, 23, 30), 0)]
    @test _lifecycle_history(projected, "CYCLE") ==
          [(DateTime(2030, 1, 1), 0), (DateTime(2030, 3, 1), 2), (DateTime(2030, 9, 1), 0)]
end

@testset "Lifecycle projection keeps scenarios and windows independent" begin
    events = _lifecycle_events([
        ("UNIT", 1, DateTime(2030, 3, 1), 3, :commissioning),
        ("UNIT", 1, DateTime(2030, 7, 1), 1, :retirement),
        ("UNIT", 1, DateTime(2030, 10, 1), 0, :retirement),
    ])
    rows = _lifecycle_rows(("UNIT", 1), ("UNIT", 2))
    initial = Dict(("UNIT", 1) => 0, ("UNIT", 2) => 2)
    large = ParseISP.project_lifecycle_events(
        events,
        rows,
        (dstart = DateTime(2030, 1, 1), dend = DateTime(2030, 12, 31, 23, 30));
        initial_values = initial,
    )
    narrow = ParseISP.project_lifecycle_events(
        events,
        rows,
        (dstart = DateTime(2030, 5, 1), dend = DateTime(2030, 8, 31, 23, 30));
        initial_values = initial,
    )
    @test _lifecycle_history(large, "UNIT", 1) == [
        (DateTime(2030, 1, 1), 0),
        (DateTime(2030, 3, 1), 3),
        (DateTime(2030, 7, 1), 1),
        (DateTime(2030, 10, 1), 0),
    ]
    @test _lifecycle_history(narrow, "UNIT", 1) ==
          [(DateTime(2030, 5, 1), 3), (DateTime(2030, 7, 1), 1)]
    # The scenario without events keeps its own declared initial count.
    @test _lifecycle_history(large, "UNIT", 2) == [(DateTime(2030, 1, 1), 2)]
    @test _lifecycle_history(narrow, "UNIT", 2) == [(DateTime(2030, 5, 1), 2)]
end

@testset "Lifecycle projection rejects simultaneous conflicting states" begin
    window = (dstart = DateTime(2030, 1, 1), dend = DateTime(2030, 12, 31, 23, 30))
    rows = _lifecycle_rows(("UNIT", 1))
    initial = Dict(("UNIT", 1) => 0)
    conflicting = _lifecycle_events([
        ("UNIT", 1, DateTime(2030, 4, 1), 2, :commissioning),
        ("UNIT", 1, DateTime(2030, 4, 1), 0, :retirement),
    ])
    @test_throws ArgumentError ParseISP.project_lifecycle_events(
        conflicting,
        rows,
        window;
        initial_values = initial,
    )
    duplicate = _lifecycle_events([
        ("UNIT", 1, DateTime(2030, 4, 1), 2, :commissioning),
        ("UNIT", 1, DateTime(2030, 4, 1), 2, :buildout),
    ])
    coalesced =
        ParseISP.project_lifecycle_events(duplicate, rows, window; initial_values = initial)
    @test _lifecycle_history(coalesced, "UNIT") ==
          [(DateTime(2030, 1, 1), 0), (DateTime(2030, 4, 1), 2)]
end

@testset "Projected counts keep per-unit capability semantics" begin
    window = (dstart = DateTime(2030, 1, 1), dend = DateTime(2030, 12, 31, 23, 30))
    ids = Dict("ROW3" => 1, "INV" => 2, "SEASONAL" => 3)
    ts = ParseISP.ParseISPtimeStatic()
    ts.gen = DataFrame(
        id_gen = [1, 2, 3],
        n = [3, 0, 1],
        capacity = [100.0, 100.0, 100.0],
        pmax = [100.0, 100.0, 100.0],
        investment = [false, true, false],
    )
    events = _lifecycle_events([
        ("ROW3", 1, DateTime(2029, 7, 1), 2, :commissioning),
        ("INV", 1, DateTime(2030, 7, 1), 2, :buildout),
        ("SEASONAL", 1, DateTime(2030, 3, 1), 0, :retirement),
        ("SEASONAL", 1, DateTime(2030, 6, 1), 1, :commissioning),
    ])
    rows = _lifecycle_rows(("ROW3", 1), ("INV", 1), ("SEASONAL", 1))
    counts = ParseISP.project_lifecycle_events(
        events,
        rows,
        window;
        initial_values = Dict(("ROW3", 1) => 0, ("INV", 1) => 0, ("SEASONAL", 1) => 1),
    )
    # The intrinsic seasonal rating changes while the unit is out of service.
    pmax_events = ParseISP._empty_identity_events(Float64)
    for (index, (date, value)) in
        enumerate(((DateTime(2029, 10, 1), 100.0), (DateTime(2030, 4, 1), 70.0)))
        push!(
            pmax_events,
            ParseISP._identity_event(index, "SEASONAL", 1, date, value, :seasonal_rating),
        )
    end
    intrinsic = ParseISP.project_lifecycle_events(
        pmax_events,
        _lifecycle_rows(("SEASONAL", 1)),
        window;
        initial_values = Dict(("SEASONAL", 1) => 100.0),
    )
    @test _lifecycle_history(intrinsic, "SEASONAL") ==
          [(DateTime(2030, 1, 1), 100.0), (DateTime(2030, 4, 1), 70.0)]

    tv = ParseISP.ParseISPtimeVarying()
    ParseISP.append_generator_n_events!(tv.gen_n, counts, ids, Set([1]))
    ParseISP.append_generator_pmax_events!(tv.gen_pmax, intrinsic, ids, Set([1]))
    ParseISP._materialize_lifecycle_capabilities!(ts, tv)
    history(table, id) =
        collect(zip(table.date[table.id_gen .== id], table.value[table.id_gen .== id]))
    @test history(tv.gen_n, 1) == [(DateTime(2030, 1, 1), 2)]
    @test history(tv.gen_capacity, 1) == [(DateTime(2030, 1, 1), 100.0)]
    @test history(tv.gen_n, 2) == [(DateTime(2030, 1, 1), 0), (DateTime(2030, 7, 1), 2)]
    @test history(tv.gen_capacity, 2) ==
          [(DateTime(2030, 1, 1), 0.0), (DateTime(2030, 7, 1), 100.0)]
    @test history(tv.gen_pmax, 3) == [
        (DateTime(2030, 1, 1), 100.0),
        (DateTime(2030, 3, 1), 0.0),
        (DateTime(2030, 6, 1), 70.0),
    ]
end

@testset "Member ratings retain surviving MW in aggregate and per-unit outputs" begin
    start, partial, summer, finish = DateTime(2040, 6, 30),
    DateTime(2040, 7, 1),
    DateTime(2040, 11, 1),
    DateTime(2040, 12, 1)
    assets = DataFrame(output_order = [1], asset_key = ["Scheme"], n = [2])
    members = DataFrame(asset_key = "Scheme", member_asset_key = ["A", "B"], region = "NSW")
    # Repeated non-member rows must stay outside the member rating index.
    seasonal = DataFrame(
        asset_key = ["A", "A", "B", "B", "OTHER", "OTHER"],
        rating_year = 2034,
        state = [:winter, :summer, :winter, :summer, :winter, :winter],
        rating_mw = [20.0, 18.0, 80.0, 75.0, 0.0, 9.0],
        source_row = 1:6,
    )
    retired =
        DataFrame(member_asset_key = ["B", "A"], scenario = 1, date = [partial, finish])
    slices =
        DataFrame(date = [start, summer], nem_region = "NSW", state = [:winter, :summer])
    events = ParseISP._member_seasonal_pmax_events(
        assets,
        members,
        seasonal,
        retired,
        slices,
        [1],
        start,
        finish,
        DateTime[],
    )
    @test collect(zip(events.date, events.value)) ==
          collect(zip([start, partial, summer, finish], [100.0, 20.0, 18.0, 0.0]))
end

@testset "Seasonal factors apply once to changing installed stock" begin
    start, winter, growth =
        DateTime(2026, 3, 31, 23, 30), DateTime(2026, 4, 1), DateTime(2026, 7, 1)
    stock = DataFrame(
        asset_key = "STOCK",
        scenario = 1,
        date = [DateTime(2025, 7, 1), growth],
        pmax = [100.0, 200.0],
        family = "BESS",
        duration_hours = 4.0,
        subregion = "REGION",
    )
    factors = DataFrame(
        technology = "Battery storage (4hrs storage)",
        state = [:summer, :winter],
        factor = [1.0, 0.8],
        source_row = 1,
    )
    slices = DataFrame(
        date = [DateTime(2025, 11, 1), winter],
        nem_region = "NSW",
        state = [:summer, :winter],
    )
    events = ParseISP._storage_stock_seasonal_pmax_events(
        stock,
        factors,
        Dict(),
        Dict("REGION" => "NSW"),
        slices,
        [1],
        start,
        growth,
        [growth],
    )
    @test collect(zip(events.date, events.value)) ==
          [(start, 100.0), (winter, 80.0), (growth, 160.0)]
end
