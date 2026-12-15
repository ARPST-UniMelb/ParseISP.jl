using DataFrames
using Dates
using ParseISP
using Test

isdefined(@__MODULE__, :utility_vre_pmax) ||
    include(joinpath(@__DIR__, "support", "utility_vre_fixtures.jl"))

@testset "Utility-VRE native half-hour schedule projection" begin
    day = Date(2040, 1, 1)
    halfhour_problems = DataFrame(
        scenario = [1],
        dstart = [DateTime(day)],
        dend = [DateTime(day) + Minute(1410)],
    )
    hourly_problems = DataFrame(
        scenario = [1],
        dstart = [DateTime(day)],
        dend = [DateTime(day) + Hour(23)],
    )

    aggregate_ids = ParseISP._empty_utility_vre_aggregate_ids()
    push!(aggregate_ids, (1, "SEV", :solar, "LSPV_SEV", 7, missing))
    existing_assets = ParseISP._empty_utility_vre_existing_assets()
    push!(existing_assets, ("E1", "SEV", missing, :solar, 20.0, "E1", 2))
    subregion_targets = ParseISP._empty_utility_vre_subregion_targets()
    push!(subregion_targets, (1, 2039, "SEV", :solar, 50.0, missing))
    rez_targets = ParseISP._empty_utility_vre_rez_targets()
    push!(rez_targets, (1, 2039, "SEV", "V8", :solar, 30.0, missing, false))

    profiles = ParseISP._empty_utility_vre_profiles()
    existing_values = repeat([0.2, 0.8], 24)
    rez_values = repeat([0.6, 0.4], 24)
    push!(profiles, ["E1", :solar, day, existing_values..., "e1.csv", 2])
    push!(profiles, ["V8", :solar, day, rez_values..., "v8.csv", 3])

    native = ParseISP.schema_to_dataframe(ParseISP.MOD_GEN_PMAX)
    ParseISP.populate_utility_vre_pmax_schedule!(
        native,
        halfhour_problems,
        aggregate_ids,
        existing_assets,
        subregion_targets,
        rez_targets,
        profiles;
        existing_capacity_by_fy = vre_capacity_by_fy(existing_assets, halfhour_problems),
    )

    # Each half-hour combines 20 MW at the existing profile and 30 MW at the REZ profile.
    expected_halfhours = repeat([20.0 * 0.2 + 30.0 * 0.6, 20.0 * 0.8 + 30.0 * 0.4], 24)
    @test native.date == DateTime(day) .+ Minute.(collect(0:30:1410))
    @test native.value ≈ expected_halfhours

    hourly = ParseISP.schema_to_dataframe(ParseISP.MOD_GEN_PMAX)
    ParseISP.populate_utility_vre_pmax_schedule!(
        hourly,
        hourly_problems,
        aggregate_ids,
        existing_assets,
        subregion_targets,
        rez_targets,
        profiles;
        existing_capacity_by_fy = vre_capacity_by_fy(existing_assets, hourly_problems),
        tstep = 60,
    )
    @test hourly.value ≈ fill((22.0 + 28.0) / 2, 24)
end

@testset "Utility-VRE unequal capacity weights across a financial-year boundary" begin
    june = Date(2040, 6, 30)
    july = Date(2040, 7, 1)
    halfhour_problems = DataFrame(
        scenario = [1, 1],
        dstart = [DateTime(june), DateTime(july)],
        dend = [DateTime(june) + Minute(1410), DateTime(july) + Minute(1410)],
    )
    hourly_problems = DataFrame(
        scenario = [1, 1],
        dstart = [DateTime(june), DateTime(july)],
        dend = [DateTime(june) + Hour(23), DateTime(july) + Hour(23)],
    )

    aggregate_ids = ParseISP._empty_utility_vre_aggregate_ids()
    push!(aggregate_ids, (1, "SEV", :solar, "LSPV_SEV", 7, missing))
    existing_assets = ParseISP._empty_utility_vre_existing_assets()
    push!(existing_assets, ("E1", "SEV", missing, :solar, 15.0, "E1", 2))
    push!(existing_assets, ("E2", "SEV", missing, :solar, 35.0, "E2", 3))
    subregion_targets = ParseISP._empty_utility_vre_subregion_targets()
    rez_targets = ParseISP._empty_utility_vre_rez_targets()
    # E2 retires at the start of FY2040, so only E1 remains in the July interval.
    retirements = Dict((1, "E2") => DateTime(2040, 7, 1))

    profiles = ParseISP._empty_utility_vre_profiles()
    push!(profiles, ["E1", :solar, june, (collect(1:48) ./ 100)..., "e1.csv", 2])
    push!(profiles, ["E2", :solar, june, (collect(48:-1:1) ./ 100)..., "e2.csv", 2])
    push!(profiles, ["E1", :solar, july, fill(0.4, 48)..., "e1.csv", 3])
    push!(profiles, ["E2", :solar, july, fill(0.9, 48)..., "e2.csv", 3])

    native = ParseISP.schema_to_dataframe(ParseISP.MOD_GEN_PMAX)
    ParseISP.populate_utility_vre_pmax_schedule!(
        native,
        halfhour_problems,
        aggregate_ids,
        existing_assets,
        subregion_targets,
        rez_targets,
        profiles;
        existing_retirements = retirements,
        existing_capacity_by_fy = vre_capacity_by_fy(existing_assets, halfhour_problems),
    )

    # June: 15 MW at k/100 plus 35 MW at (49 - k)/100 = (1715 - 20k)/100 MW.
    @test native.value[1:48] ≈ [(1715 - 20k) / 100 for k = 1:48]
    # July: E2 has retired, so only 15 MW at 0.4 remains.
    @test native.value[49:96] ≈ fill(6.0, 48)

    hourly = ParseISP.schema_to_dataframe(ParseISP.MOD_GEN_PMAX)
    ParseISP.populate_utility_vre_pmax_schedule!(
        hourly,
        hourly_problems,
        aggregate_ids,
        existing_assets,
        subregion_targets,
        rez_targets,
        profiles;
        existing_retirements = retirements,
        existing_capacity_by_fy = vre_capacity_by_fy(existing_assets, hourly_problems),
        tstep = 60,
    )
    # Each hour averages its two half-hours.
    @test hourly.value ≈ vcat([(1725 - 40h) / 100 for h = 1:24], fill(6.0, 24))
end

@testset "Utility-VRE existing capacity follows the per-FY lookup" begin
    june = Date(2040, 6, 30)
    july = Date(2040, 7, 1)
    problems = DataFrame(
        scenario = [1, 1],
        dstart = [DateTime(june), DateTime(july)],
        dend = [DateTime(june) + Minute(1410), DateTime(july) + Minute(1410)],
    )
    aggregate_ids = ParseISP._empty_utility_vre_aggregate_ids()
    push!(aggregate_ids, (1, "SEV", :wind, "WIND_SEV", 7, missing))
    existing_assets = ParseISP._empty_utility_vre_existing_assets()
    push!(existing_assets, ("E1", "SEV", missing, :wind, 20.0, "E1", 2))
    subregion_targets = ParseISP._empty_utility_vre_subregion_targets()
    rez_targets = ParseISP._empty_utility_vre_rez_targets()
    profiles = ParseISP._empty_utility_vre_profiles()
    push!(profiles, ["E1", :wind, june, fill(0.4, 48)..., "e1.csv", 2])
    push!(profiles, ["E1", :wind, july, fill(0.4, 48)..., "e1.csv", 3])

    native = ParseISP.schema_to_dataframe(ParseISP.MOD_GEN_PMAX)
    # FY2039 (June 30) and FY2040 (July 1) each use their own asset capacity.
    ParseISP.populate_utility_vre_pmax_schedule!(
        native,
        problems,
        aggregate_ids,
        existing_assets,
        subregion_targets,
        rez_targets,
        profiles;
        existing_capacity_by_fy = Dict((1, "E1", 2039) => 15.0, (1, "E1", 2040) => 5.0),
    )
    @test native.value ≈ vcat(fill(15.0 * 0.4, 48), fill(5.0 * 0.4, 48))
end

@testset "Utility-VRE clips derived REZ residuals when existing plus REZ exceed the Core total" begin
    day = Date(2040, 1, 1)
    problems = DataFrame(
        scenario = [1],
        dstart = [DateTime(day)],
        dend = [DateTime(day) + Minute(1410)],
    )
    aggregate_ids = ParseISP._empty_utility_vre_aggregate_ids()
    push!(aggregate_ids, (1, "NQ", :solar, "LSPV_NQ", 7, missing))
    existing_assets = ParseISP._empty_utility_vre_existing_assets()
    push!(existing_assets, ("E1", "NQ", missing, :solar, 100.0, "E1", 2))
    subregion_targets = ParseISP._empty_utility_vre_subregion_targets()
    push!(subregion_targets, (1, 2039, "NQ", :solar, 300.0, missing))
    rez_targets = ParseISP._empty_utility_vre_rez_targets()
    push!(rez_targets, (1, 2039, "NQ", "Q1", :solar, 150.0, missing, true))
    push!(rez_targets, (1, 2039, "NQ", "Q2", :solar, 100.0, missing, true))
    push!(rez_targets, (1, 2039, "NQ", "Q3", :solar, 50.0, missing, false))
    profiles = ParseISP._empty_utility_vre_profiles()
    push!(profiles, ["E1", :solar, day, fill(0.5, 48)..., "e1.csv", 2])
    push!(profiles, ["Q1", :solar, day, fill(0.6, 48)..., "q1.csv", 3])
    push!(profiles, ["Q2", :solar, day, fill(0.2, 48)..., "q2.csv", 4])
    push!(profiles, ["Q3", :solar, day, fill(1.0, 48)..., "q3.csv", 5])

    native = ParseISP.schema_to_dataframe(ParseISP.MOD_GEN_PMAX)
    ParseISP.populate_utility_vre_pmax_schedule!(
        native,
        problems,
        aggregate_ids,
        existing_assets,
        subregion_targets,
        rez_targets,
        profiles;
        existing_capacity_by_fy = vre_capacity_by_fy(existing_assets, problems),
    )

    # Net build 200 MW against 300 MW of REZ targets: the explicit Q3 (50 MW) stays whole and
    # the derived Q1 and Q2 (250 MW) are clipped to 150 MW, a factor of 0.6.
    @test native.value ≈ fill(100 * 0.5 + 50 * 1.0 + 0.6 * (150 * 0.6 + 100 * 0.2), 48)
end

@testset "Utility-VRE gate throws instead of missing the Core total" begin
    day = Date(2040, 1, 1)
    problems = DataFrame(
        scenario = [1],
        dstart = [DateTime(day)],
        dend = [DateTime(day) + Minute(1410)],
    )
    aggregate_ids = ParseISP._empty_utility_vre_aggregate_ids()
    push!(aggregate_ids, (1, "SEV", :wind, "WIND_SEV", 7, missing))
    existing_assets = ParseISP._empty_utility_vre_existing_assets()
    push!(existing_assets, ("E1", "SEV", missing, :wind, 100.0, "E1", 2))
    profiles = ParseISP._empty_utility_vre_profiles()
    push!(profiles, ["E1", :wind, day, fill(0.5, 48)..., "e1.csv", 2])
    push!(profiles, ["V8_WFX", :wind, day, fill(0.7, 48)..., "v8.csv", 3])

    function schedule(core_mw, rez_targets)
        subregion_targets = ParseISP._empty_utility_vre_subregion_targets()
        push!(subregion_targets, (1, 2039, "SEV", :wind, core_mw, missing))
        native = ParseISP.schema_to_dataframe(ParseISP.MOD_GEN_PMAX)
        ParseISP.populate_utility_vre_pmax_schedule!(
            native,
            problems,
            aggregate_ids,
            existing_assets,
            subregion_targets,
            rez_targets,
            profiles;
            existing_capacity_by_fy = vre_capacity_by_fy(existing_assets, problems),
        )
        return native
    end
    explicit_target(mw) = push!(
        ParseISP._empty_utility_vre_rez_targets(),
        (1, 2039, "SEV", "V8_WFX", :wind, mw, missing, false),
    )

    # A 20 MW leftover with no fallback REZ profile would otherwise be dropped.
    @test_throws r"No fallback availability profile" schedule(
        120.0,
        ParseISP._empty_utility_vre_rez_targets(),
    )
    @test_throws r"No fallback availability profile" schedule(
        100.001,
        ParseISP._empty_utility_vre_rez_targets(),
    )
    # The explicit row exceeds the 50 MW net build and has nothing to clip; it would
    # otherwise put the total 10 MW above Core.
    @test_throws r"exceed the subregion net build" schedule(150.0, explicit_target(60.0))
    @test_throws r"exceed the subregion net build" schedule(100.05, explicit_target(0.051))

    # Differences below `_MW_MWH_TOLERANCE` are rounding, as in 2026 SNSW solar for FY2026-27
    # (net build 4.5e-13 MW, explicit target 6.8e-13 MW): neither gate throws.
    @test schedule(100.0 + 2.0e-13, ParseISP._empty_utility_vre_rez_targets()).value ≈
          fill(100 * 0.5, 48)
    @test schedule(100.0 + 5.0e-13, explicit_target(7.0e-13)).value ≈ fill(100 * 0.5, 48)
end

@testset "Utility-VRE REZ-resolution rows sum to the subregion row" begin
    day = Date(2040, 1, 1)
    problems = DataFrame(
        scenario = [1],
        dstart = [DateTime(day)],
        dend = [DateTime(day) + Minute(1410)],
    )
    aggregate_ids = ParseISP._empty_utility_vre_aggregate_ids()
    push!(aggregate_ids, (1, "SEV", :solar, "LSPV_SEV", 7, missing))
    # A 20 MW station in V8, whose 30 MW REZ total leaves 10 MW to build; V6 has no MW.
    existing_assets = ParseISP._empty_utility_vre_existing_assets()
    push!(existing_assets, ("E1", "SEV", "V8", :solar, 20.0, "E1", 2))
    subregion_targets = ParseISP._empty_utility_vre_subregion_targets()
    push!(subregion_targets, (1, 2039, "SEV", :solar, 50.0, missing))
    rez_targets = ParseISP._empty_utility_vre_rez_targets()
    push!(rez_targets, (1, 2039, "SEV", "V8", :solar, 30.0, missing, true))
    push!(rez_targets, (1, 2039, "SEV", "V6", :solar, 0.0, missing, true))
    e1, v8, v6 = repeat([0.2, 0.8], 24), repeat([0.6, 0.4], 24), repeat([0.1, 0.3], 24)
    profiles = ParseISP._empty_utility_vre_profiles()
    push!(profiles, ["E1", :solar, day, e1..., "e1.csv", 2])
    push!(profiles, ["V8", :solar, day, v8..., "v8.csv", 3])
    push!(profiles, ["V6", :solar, day, v6..., "v6.csv", 4])
    pieces = DataFrame(
        aggregate = fill("LSPV_SEV", 3),
        asset_key = ["E1", "LSPV_V8", "LSPV_V6"],
        id_gen = [11, 12, 13],
    )
    capacity_by_fy = vre_capacity_by_fy(existing_assets, problems)
    pmax(pieces) = begin
        result = ParseISP.schema_to_dataframe(ParseISP.MOD_GEN_PMAX)
        ParseISP.populate_utility_vre_pmax_schedule!(
            result,
            problems,
            aggregate_ids,
            existing_assets,
            subregion_targets,
            rez_targets,
            profiles;
            existing_capacity_by_fy = capacity_by_fy,
            pieces,
        )
        result
    end
    capacity(pieces) = begin
        result = ParseISP.schema_to_dataframe(ParseISP.MOD_GEN_CAPACITY)
        ParseISP.populate_utility_vre_capacity_schedule!(
            result,
            problems,
            aggregate_ids,
            existing_assets,
            subregion_targets;
            pieces,
            rez_targets,
            profiles,
            existing_capacity_by_fy = capacity_by_fy,
        )
        result
    end

    split = pmax(pieces)
    values(id) = split.value[split.id_gen .== id]
    # The remaining 20 MW take the average of the V8 and V6 profiles.
    @test values(11) == 20.0 .* e1
    @test values(12) == 10.0 .* v8
    @test values(13) == zeros(48)
    @test values(7) ≈ 20.0 .* (v8 .+ v6) ./ 2
    @test sum(values.([11, 12, 13, 7])) ≈ pmax(nothing).value
    @test capacity(pieces).value == [20.0, 10.0, 0.0, 20.0]
    @test capacity(pieces).id_gen == [11, 12, 13, 7]
    @test capacity(nothing).value == [50.0]

    # V8 has MW but no row of its own.
    @test_throws r"has MW but no REZ-resolution Generator row" pmax(pieces[[1, 3], :])
    @test_throws r"has MW but no REZ-resolution Generator row" capacity(pieces[[1, 3], :])
end
