using Test, Dates, DataFrames

isdefined(@__MODULE__, :normalised_pipeline_fixture) ||
    include(joinpath(@__DIR__, "support", "normalised_pipeline_fixture.jl"))

function _grouping_fixture(n = 4)
    fixture = normalised_pipeline_fixture()
    rows = fixture.generator_rows[1:n, :]
    evidence =
        ParseISP._generator_unit_evidence_frame(eachrow(fixture.unit_evidence[1:n, :]))
    evidence.representation .= :finite_thermal
    histories = (
        n_events = filter(row -> row.asset_key in rows.asset_key, fixture.member_events),
        pmax_events = ParseISP._empty_identity_events(Float64),
        initial_n = Dict(key => 0 for key in rows.asset_key),
    )
    return (; rows, evidence, histories)
end

_group(f; kwargs...) = ParseISP.group_identical_generators(
    f.rows,
    f.evidence,
    f.histories;
    edition = ISP24(),
    mode = :identical,
    kwargs...,
)
const _GROUP_ABC = "group:identical-finite-thermal-v1:A|B|C"

@testset "Unit and site evidence fail closed" begin
    defaults = (
        thermal = true,
        investment = false,
        aggregate = false,
        partition = :verified,
        unit_count = 3,
        unit_capacity_mw = 100.0,
    )
    classify(changes) =
        ParseISP._generator_unit_representation(; merge(defaults, changes)...)
    for (change, expected) in (
        ((;), (:finite_thermal, :verified_unit_partition)),
        ((aggregate = true,), (:aggregate_block, :aggregate_source)),
        ((investment = true, unit_count = 0), (:investment_archetype, :candidate_unit)),
        (
            (investment = true, unit_count = 0, unit_capacity_mw = NaN),
            (:unresolved, :invalid_candidate_unit),
        ),
        ((thermal = false,), (:unresolved, :non_thermal)),
        (
            (partition = :station_total_equal_split,),
            (:unresolved, :station_total_equal_split),
        ),
    )
        @test classify(change) == expected
    end
    @test classify((unit_count = 2.5,)) == (:unresolved, :invalid_unit_count)
    @test classify((unit_capacity_mw = NaN,)) == (:unresolved, :invalid_unit_capacity)
    @test isequal(
        ParseISP._generator_site_evidence(0.0, 0.0),
        (site_key = missing, site_verified = false),
    )
    @test ParseISP._generator_site_evidence(-34.5, 139) ==
          (site_key = "-34.5,139.0", site_verified = true)
    aggregate =
        ParseISP._generator_aggregate_unit_evidence(_grouping_fixture().rows, "synthetic")
    @test all(==(:aggregate_block), aggregate.unit_evidence.representation)
end

@testset "Exact groups preserve per-unit values, lineage and count states" begin
    fixture = _grouping_fixture()
    original = deepcopy(fixture)
    result = _group(fixture)
    @test result.rows.asset_key == [_GROUP_ABC, "D"]
    @test result.rows.n == [3, 1]
    @test result.rows.capacity == result.rows.pmax == [100.0, 90.0]
    @test result.rows.name == ["A;B;C", "D"]
    @test isequal(result.rows[2, :], fixture.rows[4, :])
    oracle = normalised_pipeline_fixture().fleet_expected
    @test collect(zip(result.count_events.date, result.count_events.value)) ==
          collect(zip(oracle.date, oracle.count))
    @test result.initial_counts == Dict(_GROUP_ABC => 0, "D" => 0)
    @test isequal(fixture, original)
    # Evidence that misses a row or repeats one must fail rather than group on partial or
    # doubled unit evidence.
    @test_throws ArgumentError _group(
        merge(fixture, (evidence = fixture.evidence[1:3, :],)),
    )
    @test_throws ArgumentError _group(
        merge(fixture, (evidence = vcat(fixture.evidence, fixture.evidence[1:1, :]),)),
    )
end

@testset "Distinct material evidence or different defaults prevent grouping" begin
    fixture = _grouping_fixture(2)
    for (field, value) in
        ((:capacity, 100.5), (:rup, 5.0), (:contingency, true), (:capacity, missing))
        rows = copy(fixture.rows)
        rows[!, field] = Any[rows[!, field]...]
        rows[2, field] = value
        @test isequal(_group(merge(fixture, (; rows))).rows, rows)
    end
    for changes in ((representation = :unresolved,), (site_key = "OTHER",))
        evidence = copy(fixture.evidence)
        for (field, value) in pairs(changes)
            evidence[2, field] = value
        end
        @test isequal(_group(merge(fixture, (; evidence))).rows, fixture.rows)
    end
    details = Dict(
        key => ParseISP._generator_evidence_detail(
            basis = :verified_unit_partition,
            unknown_parameters = key == "B" ? [:rup] : Symbol[],
        ) for key in ("A", "B")
    )
    @test isequal(_group(fixture; details).rows, fixture.rows)
    shared_default = Dict(
        key => ParseISP._generator_evidence_detail(
            basis = :verified_unit_partition,
            unknown_parameters = [:rup],
        ) for key in ("A", "B")
    )
    @test _group(fixture; details = shared_default).rows.n == [2]
    events = ParseISP._empty_identity_events(Float64)
    push!(events, ParseISP._identity_event(1, "B", 1, DateTime(2040), 80.0, :reduction))
    ratings(mw; keys = ["A", "B"]) = DataFrame(
        asset_key = keys,
        rating_year = 2030,
        state = :peak,
        rating_mw = mw,
        source_row = [1, 2],
    )
    for extra in (
        (capacity_events = events,),
        (ratings = ratings([90.0, 80.0]),),
        (ratings = ratings([90.0, 80.0]; keys = ["a", "b"]),),
    )
        histories = merge(fixture.histories, extra)
        @test isequal(_group(merge(fixture, (; histories))).rows, fixture.rows)
    end
    histories = merge(fixture.histories, (ratings = ratings([90.0, 90.0]),))
    @test _group(merge(fixture, (; histories))).rows.n == [2]
    static_only = _group(
        merge(fixture, (histories = merge(fixture.histories, (n_events = missing,)),)),
    )
    @test static_only.rows.n == [2]
    @test ismissing(static_only.count_events)
end

@testset "Grouped states hold event-free members at their initial count and reject conflicting counts" begin
    membership =
        DataFrame(group_asset_key = ["G", "G"], member_asset_key = ["A", "B"], n = [1, 1])
    build(entries; initial = Dict("A" => 1, "B" => 0), scenarios = [1]) =
        ParseISP.build_grouped_generator_count_events(
            DataFrame(
                asset_key = first.(entries),
                scenario = getindex.(entries, 2),
                date = getindex.(entries, 3),
                value = last.(entries),
            ),
            membership;
            scenarios,
            initial_counts = initial,
        )
    first_date, last_date = DateTime(2030, 7, 1), DateTime(2030, 8, 1)
    @test build([("B", 1, first_date, 1), ("A", 1, last_date, 0)]).value == [2, 1]
    @test build([
        ("A", 1, first_date, 0),
        ("B", 1, first_date, 1),
        ("B", 1, last_date, 1),
    ]).value == [1]
    # B has no events in scenario 2, so it stays at its initial count of 0.
    @test build([("A", 2, first_date, 0)]; scenarios = [1, 2]).value == [0]
    # An unknown member, an unlisted scenario, a count above the group envelope, a negative
    # count, or two counts on one date must fail rather than build a wrong group count.
    for entries in (
        [("Z", 1, first_date, 1)],
        [("A", 3, first_date, 1)],
        [("B", 1, first_date, 2)],
        [("B", 1, first_date, -1)],
        [("B", 1, first_date, 1), ("B", 1, first_date, 0)],
    )
        @test_throws ArgumentError build(entries)
    end
    fixture = _grouping_fixture(2)
    rows = copy(fixture.rows)
    rows.n .= 2
    evidence = copy(fixture.evidence)
    evidence.unit_count .= 2
    events = ParseISP._empty_identity_events()
    push!(events, ParseISP._identity_event(1, "A", 1, first_date, 1, :retirement))
    push!(events, ParseISP._identity_event(2, "A", 1, last_date, 0, :retirement))
    histories =
        merge(fixture.histories, (n_events = events, initial_n = Dict("A" => 2, "B" => 2)))
    result = _group((; rows, evidence, histories))
    @test result.rows.n == [4] && result.rows.capacity == [100.0]
    @test result.count_events.value == [3, 2]
end

@testset "Group identity ignores row and event order" begin
    fixture = _grouping_fixture()
    left = _group(fixture)
    right = _group((
        rows = reverse(fixture.rows),
        evidence = reverse(fixture.evidence),
        histories = merge(
            fixture.histories,
            (n_events = reverse(fixture.histories.n_events),),
        ),
    ))
    @test isequal(left.rows, right.rows) && isequal(left.membership, right.membership)
    @test isequal(left.count_events, right.count_events)
end

@testset "Grouped histories reach range windows with their initial and carry-in counts" begin
    fixture = _grouping_fixture()
    histories = (
        generator_events = fixture.histories.n_events,
        generator_initial_n = fixture.histories.initial_n,
        generator_capacity_events = fixture.histories.pmax_events,
    )
    prepared = (
        static_tables = (
            generator = (rows = fixture.rows, unit_evidence = fixture.evidence),
        ),
        histories = merge(histories, (ess_events = ParseISP._empty_identity_events(),)),
        edition_inputs = (
            seasonal = Dict(
                4006 => (
                    generator_pmax_events = fixture.histories.pmax_events,
                    storage_pmax_events = nothing,
                ),
            ),
        ),
        context = (edition = ISP24(),),
    )
    grouping = ParseISP._isp_generator_grouping(prepared, :identical)
    grouped = ParseISP._isp_apply_generator_grouping(
        prepared,
        (generator_grouping = grouping.result,),
    )
    ids = ParseISP._persistent_static_ids!(
        ParseISP.StaticIDRegistry(ISP24()),
        :generator,
        grouping.static_tables.generator,
        DataFrame(name = ["TEST"], output_order = [1]),
        Dict("TEST" => 1),
    )
    ts = ParseISP.ParseISPtimeStatic()
    ParseISP.append_generator_output!(ts.gen, grouping.static_tables.generator.rows; ids)
    bound = merge(
        grouped,
        (
            artifacts = (generator_ids = ids, ess_ids = Dict{String,Int}()),
            edition_inputs = merge(
                grouped.edition_inputs,
                (schedule_static = ts, dsp = nothing, ev = nothing, hydro = nothing),
            ),
        ),
    )
    for (start, count) in ((Date(2027, 8, 1), 0), (Date(2028, 8, 1), 3))
        window = only(
            ParseISP.resolve_isp_windows(
                drange = [(start, start + Day(1))],
                scenarios = [1],
                scenario_labels = Dict(1 => "Synthetic"),
                schedule_bounds = (DateTime(2025, 1, 1), DateTime(2051, 1, 1)),
            ),
        )
        projected = ParseISP.prepare_isp_window_inputs(
            ISP24(),
            bound,
            window,
            (assets = [:Generator], scenarios = [1]),
            4006,
        )
        counts = filter(:asset_key => ==(_GROUP_ABC), projected.generator.n_events)
        @test collect(zip(counts.date, counts.value)) == [(DateTime(start), count)]
    end
end
