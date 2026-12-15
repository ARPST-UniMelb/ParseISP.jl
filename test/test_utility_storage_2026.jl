using Test, DataFrames, Dates

function core_storage_tables(subregion, power, energy)
    capacity = DataFrame(
        :CDP => fill("CDP4 (ODP)", 3),
        :Subregion => fill(subregion, 3),
        Symbol("storage category") => [
            "Shallow utility-scale storage",
            "Medium utility-scale storage",
            "Deep utility-scale storage",
        ],
    )
    energy_table = rename(copy(capacity), "storage category" => "Technology")
    for fy in ParseISP._ISP26_FY_2026_2050
        capacity[!, Symbol(fy)] = power isa Function ? power(fy) : power
        energy_table[!, Symbol(fy)] = energy isa Function ? energy(fy) : energy
    end
    return capacity, energy_table
end

named_storage(keys, subregion, depths, capacity, emax; core_depths = depths, columns...) =
    DataFrame(;
        asset_key = keys,
        subregion,
        technology_depth = depths,
        core_accounting_depth = core_depths,
        capacity = Float64.(capacity),
        emax = Float64.(emax),
        n = fill(1, length(keys)),
        columns...,
    )

count_events(keys, dates, values; scenario = 2) =
    DataFrame(asset_key = keys, scenario = scenario, date = dates, value = values)
count_events() = count_events(String[], DateTime[], Int[])

residual(residuals, financial_year, depth) = only(
    filter(row -> row.financial_year == financial_year && row.depth == depth, residuals),
)

@testset "2026 Core FY end-year seasonal Winter join" begin
    seasonal =
        DataFrame(Symbol("IASR ID") => ["WNV"], Symbol("Power Station") => ["Mortlake"])
    for year = 2025:2034
        seasonal[!, Symbol("Winter $(year)")] =
            Union{Missing,Float64}[year == 2026 ? 250.0 : year == 2027 ? 300.0 : 900.0]
    end
    fallback = 500.0
    winter(fy) =
        ParseISP._isp2026_core_fy_winter_power(seasonal, "WNV", "Mortlake", fy, fallback)
    @test winter("2026-27") == 300.0
    @test winter("2029-30") == 900.0
    @test winter("2035-36") == 900.0
    seasonal[1, Symbol("Winter 2027")] = missing
    @test winter("2026-27") == fallback
    seasonal[1, Symbol("Winter 2027")] = 0.0
    @test winter("2026-27") == 0.0
end

@testset "2026 utility storage residuals" begin
    @test ParseISP.storage_depth.([2.0, 4.0, 12.0, 24.0]) ==
          [:shallow, :medium, :medium, :deep]
    @test ParseISP.isp2026_core_storage_depth("ordinary", 12.0) == :medium
    core_depth_cases = [
        ("Phoenix Pumped Hydro Project", 12.0, :medium, :deep),
        ("Liddell BESS", 2.0, :shallow, :medium),
        ("Eraring Big Battery 2", 4.0, :medium, :shallow),
        ("Stanwell BESS", 4.0, :medium, :shallow),
        ("Summerfield BESS 1", 4.0, :medium, :shallow),
        ("Summerfield BESS 2", 4.0, :medium, :shallow),
        ("Baranduda BESS", 4.0, :medium, :shallow),
        ("Kiamal BESS", 4.0, :medium, :shallow),
        ("Mortlake Energy Hub BESS", 4.0, :medium, :shallow),
        ("Noblevale BESS", 4.0, :medium, :shallow),
        ("Punchs Creek Solar Farm BESS", 1.0, :shallow, :medium),
    ]
    @test [
        (
            ParseISP.storage_depth(duration),
            ParseISP.isp2026_core_storage_depth(asset, duration),
        ) for (asset, duration, _, _) in core_depth_cases
    ] == [(technology, core) for (_, _, technology, core) in core_depth_cases]

    bus = DataFrame(name = ["B", "A"], output_order = [1, 2])
    tables = [
        core_storage_tables(name, [100.0, 200.0, 300.0], [0.2, 1.6, 7.2]) for
        name in bus.name
    ]
    capacity, energy = vcat(first.(tables)...), vcat(last.(tables)...)
    named = named_storage(["battery"], "A", [:medium], [50], [400])
    events =
        count_events(["battery", "battery"], [DateTime(2020), DateTime(2027, 7, 1)], [0, 1])
    residuals = ParseISP.build_isp2026_utility_storage_residuals(
        Dict(2 => capacity, 1 => capacity),
        Dict(2 => energy, 1 => energy),
        bus,
        named,
        events,
    )
    medium = filter(
        row -> row.subregion == "A" && row.depth == :medium && row.scenario == 2,
        residuals,
    )
    @test medium.residual_power[1:2] == [200.0, 150.0]
    @test medium.residual_energy[1:2] == [1600.0, 1200.0]

    inventory = DataFrame(
        Symbol("IASR ID") => ["battery", "snowy", "borumba"],
        Symbol("Power Station") =>
            ["Named battery", "Snowy 2.0", "Borumba Pumped Hydro"],
        Symbol("Technology Type") =>
            ["Battery storage (4hrs storage)", "Pumped Hydro", "Pumped Hydro"],
    )
    static = DataFrame(
        alias = ["battery", "snowy", "borumba"],
        type = fill("SHALLOW", 3),
        capacity = [50.0, 100.0, 100.0],
        emax = [200.0, 2000.0, 2400.0],
        n = fill(1, 3),
        id_bus = [2, 1, 1],
    )
    evidence =
        DataFrame(join_key = ["Battery storage (4hrs storage)"], duration_hours = [4.0])
    represented = ParseISP.isp2026_named_utility_storage(
        inventory,
        static,
        evidence,
        Dict("B" => 1, "A" => 2),
    )
    @test represented.asset_key == ["battery"]
    @test represented.technology_depth == [:medium]
    @test represented.core_accounting_depth == [:medium]
    @test represented.subregion == ["A"]

    qpbess = ParseISP.isp2026_named_utility_storage(
        DataFrame(
            Symbol("IASR ID") => ["QPBESS"],
            Symbol("Power Station") => ["Quorn Park BESS"],
            Symbol("Technology Type") => ["Battery storage (2hrs storage)"],
            Symbol("Sub-region") => ["A"],
        ),
        DataFrame(
            alias = ["QPBESS"],
            id_bus = [2],
            capacity = [20.0],
            emax = [42.9],
            n = [1],
        ),
        DataFrame(join_key = ["Battery storage (2hrs storage)"], duration_hours = [2.0]),
        Dict("A" => 2),
    )
    @test qpbess.technology_depth == [:shallow]
    @test qpbess.core_accounting_depth == [:shallow]

    bus.longitude = [140.0, 141.0]
    bus.latitude = [-30.0, -31.0]
    ess_evidence = DataFrame(
        source_family = [
            :battery_storage_properties,
            :battery_storage_properties,
            :new_entrant_pumped_hydro_storage_properties,
            :battery_storage_properties,
        ],
        join_key = [
            "Battery storage (2hrs storage)",
            "Battery storage (4hrs storage)",
            "Pumped Hydro (24hrs storage)",
            "Distributed Resources Batteries",
        ],
        duration_hours = [2.0, 4.0, 24.0, 2.0],
        charge_efficiency = [0.92, 0.9, 0.76, 0.99],
        discharge_efficiency = [0.92, 0.95, 1.0, 0.99],
        minimum_state_of_charge = Union{Missing,Float64}[0.0, 0.0, missing, 0.0],
        fullout = [0.015, 0.015, 0.015, 0.015],
        mttrfull_hours = [48.0, 48.0, 48.0, 48.0],
        annual_degradation = Union{Missing,Float64}[0.018, 0.014, missing, 0.018],
    )
    new_entrant_trajectories = DataFrame(
        output_order = 1:5,
        asset_key = [
            "STORAGE_BESS_2H_B",
            "STORAGE_BESS_2H_B",
            "STORAGE_MEDIUM_A",
            "STORAGE_PHES_24H_A",
            "NE_LATE_BESS_2H_B",
        ],
        scenario = [2, 3, 2, 2, 1],
        date = [
            DateTime(2026, 7, 1),
            DateTime(2040, 7, 1),
            DateTime(2026, 7, 1),
            DateTime(2026, 7, 1),
            DateTime(2030, 7, 1),
        ],
        pmax = [100.0, 150.0, 200.0, 300.0, 50.0],
        lmax = [100.0, 150.0, 200.0, 300.0, 50.0],
        emax = [164.0, 246.0, 688.0, 7200.0, 82.0],
        subregion = ["B", "B", "A", "A", "B"],
        depth = [:shallow, :shallow, :medium, :deep, :shallow],
        family = ["BESS", "BESS", "BESS", "PHES", "BESS"],
        duration_hours = [2.0, 2.0, 4.0, 24.0, 2.0],
    )
    static_rows = ParseISP.build_isp2026_utility_storage_ess_rows(
        new_entrant_trajectories,
        ess_evidence,
        bus,
        Dict("B" => 1, "A" => 2),
    )
    interleaved = ParseISP.build_isp2026_utility_storage_ess_rows(
        new_entrant_trajectories[[3, 1, 3, 2], :],
        ess_evidence,
        bus,
        Dict("B" => 1, "A" => 2),
    )
    @test collect(zip(interleaved.asset_key, interleaved.output_order)) ==
          [("STORAGE_MEDIUM_A", 1), ("STORAGE_BESS_2H_B", 2)]
    ordered = sort(static_rows, :asset_key)
    @test ordered.asset_key == [
        "NE_LATE_BESS_2H_B",
        "STORAGE_BESS_2H_B",
        "STORAGE_MEDIUM_A",
        "STORAGE_PHES_24H_A",
    ]
    @test ordered.id_bus == [1, 1, 2, 2]
    # New build carries no static MW; per-scenario trajectories carry the installed state.
    @test all(iszero, ordered.capacity) &&
          all(iszero, ordered.pmax) &&
          all(iszero, ordered.emax)
    @test ordered.emax_nom[1:3] == zeros(3)
    @test ordered.emax_derating_const[1:3] ≈ [0.18, 0.18, 0.14]
    @test ordered.tech == ["BESS", "BESS", "BESS", "PS"]
    output = ParseISP.ess_output_dataframe(static_rows; require_complete = true)
    @test Set(output.alias) == Set(new_entrant_trajectories.asset_key)
end

@testset "2026 generic BESS static rows carry no MW and released derating" begin
    durations = [1.0, 2.0, 4.0, 8.0]
    annual_rates = [0.018, 0.018, 0.014, 0.012]
    effective_fractions = [0.82, 0.82, 0.86, 0.88]
    bus = DataFrame(
        name = ["NQ"],
        output_order = [1],
        longitude = [145.0],
        latitude = [-19.0],
    )
    evidence = DataFrame(
        source_family = fill(:battery_storage_properties, 4),
        join_key = [
            "Battery storage ($(Int(duration))hrs storage)" for duration in durations
        ],
        duration_hours = durations,
        charge_efficiency = fill(0.92, 4),
        discharge_efficiency = fill(0.92, 4),
        minimum_state_of_charge = fill(0.0, 4),
        fullout = fill(0.015, 4),
        mttrfull_hours = fill(48.0, 4),
        annual_degradation = Union{Missing,Float64}[annual_rates...],
    )
    trajectories = DataFrame(
        output_order = 1:4,
        asset_key = ["BESS_$(Int(duration))H" for duration in durations],
        scenario = fill(2, 4),
        date = fill(DateTime(2026, 7, 1), 4),
        pmax = ones(4),
        lmax = [1.0, 1.0, 1.2, 1.0],
        emax = durations .* effective_fractions,
        subregion = fill("NQ", 4),
        depth = [:shallow, :shallow, :medium, :medium],
        family = fill("BESS", 4),
        duration_hours = durations,
    )
    rows = ParseISP.build_isp2026_utility_storage_ess_rows(
        trajectories,
        evidence,
        bus,
        Dict("NQ" => 1),
    )
    projected = ParseISP.ess_output_dataframe(rows; require_complete = true)
    by_alias = Dict(String(row.alias) => row for row in eachrow(projected))
    for (duration, fraction) in zip(durations, effective_fractions)
        row = by_alias["BESS_$(Int(duration))H"]
        @test (row.capacity, row.pmax, row.lmax, row.emax, row.emax_nom) == (0, 0, 0, 0, 0)
        @test row.emax_derating_const ≈ 1.0 - fraction
    end

    # A degradation rate that disagrees with the released value for its duration must fail
    # rather than pair the wrong effective fraction with that rate.
    unsupported_rate = copy(evidence)
    unsupported_rate[1, :annual_degradation] = 0.02
    @test_throws ArgumentError ParseISP.build_isp2026_utility_storage_ess_rows(
        trajectories,
        unsupported_rate,
        bus,
        Dict("NQ" => 1),
    )
end

@testset "2026 New Entrant BESS schedules seed each window with the state at its start" begin
    trajectories = DataFrame(
        output_order = [1, 1],
        asset_key = ["BESS_A", "BESS_A"],
        scenario = [1, 1],
        date = [DateTime(2040, 7, 1), DateTime(2041, 7, 1)],
        pmax = [10.0, 20.0],
        lmax = [12.0, 16.0],
        emax = [16.4, 32.8],
    )
    # NAMED_BESS has no New Entrant trajectory, so it must receive no seed.
    static_ess = DataFrame(
        id_ess = [1, 2],
        alias = ["BESS_A", "NAMED_BESS"],
        tech = ["BESS", "BESS"],
        investment = [true, true],
    )
    # Scenario 2 has no trajectory rows, so it opens at zero; a later range opens built.
    for (schedule_start, schedule_end, expected) in (
        (
            DateTime(2040, 1, 1),
            DateTime(2040, 12, 31, 23),
            (
                ess_capacity = [0.0, 10.0, 0.0],
                ess_pmax = [0.0, 10.0, 0.0],
                ess_lmax = [0.0, 12.0, 0.0],
                ess_emax = [0.0, 16.4, 0.0],
            ),
        ),
        (
            DateTime(2041, 6, 28),
            DateTime(2041, 7, 3, 23, 30),
            (
                ess_capacity = [10.0, 20.0, 0.0],
                ess_pmax = [10.0, 20.0, 0.0],
                ess_lmax = [12.0, 16.0, 0.0],
                ess_emax = [16.4, 32.8, 0.0],
            ),
        ),
    )
        seeded = ParseISP.seed_ess_trajectory_window_starts(
            ParseISP.slice_ess_trajectories(trajectories, schedule_start, schedule_end),
            trajectories,
            static_ess,
            [1, 2],
            schedule_start;
            asset_keys = ParseISP._isp2026_new_entrant_bess_keys(static_ess, trajectories),
        )
        @test Set(seeded.asset_key) == Set(["BESS_A"])
        tv = ParseISP.ParseISPtimeVarying()
        ids = Dict("BESS_A" => 1)
        ParseISP.populate_ess_trajectory_schedules!(
            tv.ess_pmax,
            tv.ess_lmax,
            tv.ess_emax,
            seeded,
            ids,
        )
        ParseISP.populate_ess_capacity_trajectory_schedules!(tv.ess_capacity, seeded, ids)
        change =
            schedule_start < DateTime(2040, 7, 1) ? DateTime(2040, 7, 1) :
            DateTime(2041, 7, 1)
        for (field, values) in pairs(expected)
            rows = sort(getfield(tv, field), [:scenario, :date])
            @test collect(zip(rows.scenario, rows.date)) ==
                  [(1, schedule_start), (1, change), (2, schedule_start)]
            @test rows.value == values
        end
    end
end

@testset "2026 storage Core residuals apply named PLEXOS retirement" begin
    bus = DataFrame(name = ["CSA"], output_order = [1])
    # The first four Core years (to FY2029-30) include Dalrymple; later years do not.
    early(fy) = parse(Int, first(fy, 4)) <= 2029
    capacity, energy = core_storage_tables(
        "CSA",
        fy -> [early(fy) ? 80.0 : 50.0, 0.0, 0.0],
        fy -> [early(fy) ? 0.109 : 0.100, 0.0, 0.0],
    )
    named = named_storage(
        ["DALNTH1"],
        "CSA",
        [:shallow],
        [30],
        [9];
        station = ["Dalrymple BESS"],
    )
    retirement = count_events(["DALNTH1"], [DateTime(2030, 7, 1)], [0]; scenario = 1)
    residuals = ParseISP.build_isp2026_utility_storage_residuals(
        Dict(1 => capacity),
        Dict(1 => energy),
        bus,
        named,
        retirement,
    )
    before, after =
        residual(residuals, "2029-30", :shallow), residual(residuals, "2030-31", :shallow)
    @test (before.named_power, before.named_energy) == (30.0, 9.0)
    @test (after.named_power, after.named_energy) == (0.0, 0.0)
    @test (before.residual_power, before.residual_energy) == (50.0, 100.0)
    @test (after.residual_power, after.residual_energy) == (50.0, 100.0)
end

@testset "2026 collapsed PHES Core residual follows member retirement state" begin
    members = ["SHGEN01", "SHGEN02", "SHGEN03", "SHGEN04"]
    member_power = [10.0, 20.0, 30.0, 40.0]
    ess = DataFrame(alias = ["Shoalhaven"], name = ["Shoalhaven"], output_order = [1])
    capacity = DataFrame(
        Symbol("IASR ID") => members,
        Symbol("Power Station") => fill("Shoalhaven", 4),
        :Technology => fill("Pumped Hydro", 4),
        Symbol("Installed capacity (MW)") => member_power,
        Symbol("Commissioning date") => fill(missing, 4),
    )
    retirement_records = DataFrame(
        owner_asset_key = fill("Shoalhaven", 4),
        member_asset_key = members,
        scenario = fill(1, 4),
        date = DateTime.(["2030-07-01", "2040-07-01", "2041-07-01", "2042-07-01"],),
        power_mw = member_power,
    )
    retirement_events =
        ParseISP._isp2026_ess_retirement_events(retirement_records, ess, capacity)
    @test retirement_events.date == [DateTime(2042, 7, 1)]

    bus = DataFrame(name = ["CNSW"], output_order = [1])
    core_capacity, core_energy =
        core_storage_tables("CNSW", [0.0, 0.0, 100.0], [0.0, 0.0, 1.0])
    seasonal_ratings = DataFrame(
        Symbol("IASR ID") => members,
        Symbol("Power Station") => fill("Shoalhaven", 4),
    )
    for year = 2025:2040
        seasonal_ratings[!, Symbol("Winter $(year)")] = member_power
    end
    named = named_storage(
        ["Shoalhaven"],
        "CNSW",
        [:deep],
        [100],
        [800];
        station = ["Shoalhaven"],
        core_member_asset_keys = [members],
    )
    residuals = ParseISP.build_isp2026_utility_storage_residuals(
        Dict(1 => core_capacity),
        Dict(1 => core_energy),
        bus,
        named,
        retirement_events;
        seasonal_ratings = seasonal_ratings,
        member_retirement_records = retirement_records,
    )
    no_member_retirement_records = retirement_records[1:0, :]
    no_member_retirement_events =
        ParseISP._isp2026_ess_retirement_events(no_member_retirement_records, ess, capacity)
    no_member_retirement_residuals = ParseISP.build_isp2026_utility_storage_residuals(
        Dict(1 => core_capacity),
        Dict(1 => core_energy),
        bus,
        named,
        no_member_retirement_events;
        seasonal_ratings = seasonal_ratings,
        member_retirement_records = no_member_retirement_records,
    )
    partial = residual(residuals, "2030-31", :deep)
    no_member_retirement = residual(no_member_retirement_residuals, "2030-31", :deep)
    fully_retired = residual(residuals, "2043-44", :deep)
    @test (partial.named_power, partial.named_energy) == (90.0, 800.0)
    @test (no_member_retirement.named_power, no_member_retirement.named_energy) ==
          (100.0, 800.0)
    @test (fully_retired.named_power, fully_retired.named_energy) == (0.0, 0.0)
end

@testset "2026 Waratah Core-accounting inclusion timing" begin
    bus = DataFrame(name = ["SNW"], output_order = [1])
    capacity, energy = core_storage_tables("SNW", [1000.0, 0.0, 0.0], [2.0, 0.0, 0.0])
    keys = ["WTAHB1", "NORMAL", "WITHIN_FY"]
    stations = ["Waratah Super Battery", "Normal battery", "Within FY battery"]
    named = named_storage(
        keys,
        "SNW",
        fill(:shallow, 3),
        [843.8, 25.0, 40.0],
        [1679, 20, 80];
        station = stations,
    )
    events = count_events(
        repeat(keys; inner = 2),
        DateTime.([2025, 2040, 2025, 2040, 2027, 2040], [1, 1, 1, 1, 3, 1], 1),
        [1, 0, 1, 0, 1, 0],
    )
    seasonal = DataFrame(Symbol("IASR ID") => keys, Symbol("Power Station") => stations)
    for year = 2025:2034
        seasonal[!, Symbol("Winter $(year)")] =
            [year in (2027, 2028, 2029) ? 150.0 : year >= 2030 ? 850.2 : 0.0, 25.0, 40.0]
    end
    @test !ParseISP._isp2026_core_named_storage_included("WTAHB1", "2026-27")
    @test ParseISP._isp2026_core_named_storage_included("WTAHB1", "2027-28")
    @test ParseISP._isp2026_core_named_storage_included("NORMAL", "2026-27")
    residuals = ParseISP.build_isp2026_utility_storage_residuals(
        Dict(2 => capacity),
        Dict(2 => energy),
        bus,
        named,
        events;
        seasonal_ratings = seasonal,
    )
    first_year, second_year, third_year =
        (residual(residuals, fy, :shallow) for fy in ("2026-27", "2027-28", "2029-30"))
    @test first_year.named_power == 65.0
    @test first_year.named_energy == 100.0
    @test second_year.named_power == 215.0
    @test second_year.named_energy == 1779.0
    @test third_year.named_power == 915.2
    @test third_year.named_energy == 1779.0
end

@testset "2026 Kidston Core energy exception" begin
    inventory = DataFrame(
        Symbol("IASR ID") =>
            ["Kidston Pumped Storage Hydro 1", "Kidston Pumped Storage Hydro 2"],
        Symbol("Power Station") => ["Kidston", "Kidston"],
        Symbol("Technology Type") => ["Pumped Hydro Storage", "Pumped Hydro Storage"],
        Symbol("Sub-region") => ["NQ", "NQ"],
    )
    static = DataFrame(
        alias = ["Kidston Pumped Storage Hydro 1", "Kidston Pumped Storage Hydro 2"],
        id_bus = [1, 1],
        capacity = [125.0, 125.0],
        emax = [900.0, 900.0],
        n = fill(1, 2),
    )
    evidence = DataFrame(join_key = ["Kidston"], duration_hours = [6.0])
    named =
        ParseISP.isp2026_named_utility_storage(inventory, static, evidence, Dict("NQ" => 1))
    # The Core energy exception replaces the 1,800 MWh member sum with 2,000 MWh.
    @test named.asset_key == ["Kidston"]
    @test named.technology_depth == [:medium]
    @test named.capacity == [250.0]
    @test named.emax == [2000.0]

    collapsed_named = ParseISP.isp2026_named_utility_storage(
        inventory,
        DataFrame(
            alias = ["Kidston"],
            name = ["Kidston"],
            tech = ["PS"],
            id_bus = [1],
            capacity = [250.0],
            emax = [1800.0],
            n = fill(1, 1),
        ),
        evidence,
        Dict("NQ" => 1),
    )
    @test collapsed_named.emax == [2000.0]
    @test collapsed_named.core_member_asset_keys ==
          [["Kidston Pumped Storage Hydro 1", "Kidston Pumped Storage Hydro 2"]]

    seasonal = DataFrame(
        Symbol("IASR ID") =>
            ["Kidston Pumped Storage Hydro 1", "Kidston Pumped Storage Hydro 2"],
        Symbol("Power Station") => ["Kidston", "Kidston"],
        Symbol("Winter 2027") => [100.0, 150.0],
    )
    @test ParseISP._isp2026_core_fy_winter_power(
        seasonal,
        "Kidston",
        "Kidston",
        "2026-27",
        0.0;
        member_asset_keys = only(collapsed_named.core_member_asset_keys),
    ) == 250.0
    seasonal[!, Symbol("Winter 2027")] .= 0.0
    @test ParseISP._isp2026_core_fy_winter_power(
        seasonal,
        "Kidston",
        "Kidston",
        "2026-27",
        99.0;
        member_asset_keys = only(collapsed_named.core_member_asset_keys),
    ) == 0.0
    # Ratings that cover only one collapsed member, or several rows for an unmatched
    # station, must fail rather than sum a partial or unrelated Winter power.
    @test_throws ArgumentError ParseISP._isp2026_core_fy_winter_power(
        seasonal[1:1, :],
        "Kidston",
        "Kidston",
        "2026-27",
        0.0;
        member_asset_keys = only(collapsed_named.core_member_asset_keys),
    )
    unrelated = DataFrame(
        Symbol("IASR ID") => ["OTHER1", "OTHER2"],
        Symbol("Power Station") => ["Other Station", "Other Station"],
        Symbol("Winter 2027") => [100.0, 150.0],
    )
    @test_throws ArgumentError ParseISP._isp2026_core_fy_winter_power(
        unrelated,
        "UNMATCHED",
        "Other Station",
        "2026-27",
        0.0,
    )

    bus = DataFrame(name = ["NQ"], output_order = [1])
    capacity, energy = core_storage_tables("NQ", [100.0, 250.0, 300.0], [0.2, 2.0, 7.2])
    residuals = ParseISP.build_isp2026_utility_storage_residuals(
        Dict(2 => capacity),
        Dict(2 => energy),
        bus,
        named,
        count_events(),
    )
    medium = filter(row -> row.depth == :medium, residuals)
    @test all(==(0.0), medium.residual_power)
    @test all(==(0.0), medium.residual_energy)

    member_events = DataFrame(
        output_order = [1, 2, 3, 4],
        asset_key = [
            "Kidston Pumped Storage Hydro 1",
            "Kidston Pumped Storage Hydro 1",
            "Kidston Pumped Storage Hydro 2",
            "Kidston Pumped Storage Hydro 2",
        ],
        scenario = fill(2, 4),
        date = [
            DateTime(2020, 1, 1),
            DateTime(2030, 7, 1),
            DateTime(2020, 1, 1),
            DateTime(2030, 7, 1),
        ],
        value = [0, 1, 0, 1],
        source_row = Union{Missing,Int}[missing, missing, missing, missing],
        event = fill(:commission, 4),
    )
    scheme_events =
        ParseISP._isp2026_apply_core_scheme_event_overrides(member_events, inventory)
    @test scheme_events.asset_key == ["Kidston", "Kidston"]
    @test scheme_events.value == [0, 1]
end

@testset "2026 Wivenhoe Core energy override" begin
    inventory = DataFrame(
        Symbol("IASR ID") => ["W/HOE#1", "W/HOE#2"],
        Symbol("Power Station") => ["Wivenhoe", "Wivenhoe"],
        Symbol("Technology Type") => ["Pumped Hydro Storage", "Pumped Hydro Storage"],
        Symbol("Sub-region") => ["SQ", "SQ"],
    )
    static = DataFrame(
        alias = ["W/HOE#1", "W/HOE#2"],
        id_bus = [1, 1],
        capacity = [285.0, 285.0],
        emax = [3000.0, 3000.0],
        n = fill(1, 2),
    )
    evidence = DataFrame(join_key = ["Wivenhoe"], duration_hours = [10.0])
    named =
        ParseISP.isp2026_named_utility_storage(inventory, static, evidence, Dict("SQ" => 1))
    # The Core override is 10 h at each unit's 285 MW, not the static 3,000 MWh.
    @test named.emax == [2850.0, 2850.0]

    bus = DataFrame(name = ["SQ"], output_order = [1])
    capacity, energy = core_storage_tables("SQ", [100.0, 770.0, 300.0], [0.2, 7.5566, 7.2])
    residuals = ParseISP.build_isp2026_utility_storage_residuals(
        Dict(2 => capacity),
        Dict(2 => energy),
        bus,
        named_storage(
            ["W/HOE#1", "W/HOE#2", "Supernode BESS 1", "Supernode BESS 2"],
            "SQ",
            fill(:medium, 4),
            [285, 285, 100, 100],
            [2850.0, 2850.0, 618.6, 1238.0],
        ),
        count_events(),
    )
    medium = filter(row -> row.depth == :medium, residuals)
    @test all(energy -> isapprox(energy, 0.0; atol = 1.0e-6), medium.residual_energy)
end

@testset "2026 Phoenix Core depth exception" begin
    bus = DataFrame(name = ["CNSW"], output_order = [1])
    inventory = DataFrame(
        Symbol("IASR ID") => ["Phoenix Pumped Hydro Project"],
        Symbol("Power Station") => ["Phoenix Pumped Hydro Project"],
        Symbol("Technology Type") => ["Pumped Hydro Storage"],
        Symbol("Sub-region") => ["CNSW"],
    )
    static = DataFrame(
        alias = ["Phoenix Pumped Hydro Project"],
        id_bus = [1],
        capacity = [810.0],
        emax = [9720.0],
        n = fill(1, 1),
    )
    evidence =
        DataFrame(join_key = ["Phoenix Pumped Hydro Project"], duration_hours = [12.0])
    named = ParseISP.isp2026_named_utility_storage(
        inventory,
        static,
        evidence,
        Dict("CNSW" => 1),
    )
    @test named.technology_depth == [:medium]
    @test named.core_accounting_depth == [:deep]

    deep_active(fy) = parse(Int, first(fy, 4)) >= 2032
    capacity, energy = core_storage_tables(
        "CNSW",
        fy -> [100.0, 4720.0, deep_active(fy) ? 1057.0 : 247.0],
        fy -> [0.2, 20.7484, deep_active(fy) ? 16.142 : 6.422],
    )
    phoenix = "Phoenix Pumped Hydro Project"
    named = named_storage(
        ["medium", "Shoalhaven", phoenix],
        "CNSW",
        [:medium, :deep, :deep],
        [4224.5, 247.0, 810.0],
        [19748.4, 6422.0, 9720.0],
    )
    events =
        count_events([phoenix, phoenix], [DateTime(2020), DateTime(2032, 7, 1)], [0, 1])
    diagnostics = ParseISP.build_isp2026_utility_storage_residuals(
        Dict(2 => capacity),
        Dict(2 => energy),
        bus,
        named,
        events,
    )
    medium = filter(
        row ->
            row.depth == :medium &&
            row.scenario == 2 &&
            row.financial_year in ["2031-32", "2032-33"],
        diagnostics,
    )
    deep = filter(
        row ->
            row.depth == :deep &&
            row.scenario == 2 &&
            row.financial_year in ["2031-32", "2032-33"],
        diagnostics,
    )
    @test medium.residual_power == [495.5, 495.5]
    @test medium.residual_energy == [1000.0, 1000.0]
    @test deep.residual_power == [0.0, 0.0]
    @test deep.residual_energy == [0.0, 0.0]
end

@testset "2026 named utility storage above Core stops the build" begin
    bus = DataFrame(name = ["SQ"], output_order = [1])
    capacity, energy = core_storage_tables("SQ", [100.0, 200.0, 300.0], [0.2, 1.6, 7.2])
    residuals(named) = ParseISP.build_isp2026_utility_storage_residuals(
        Dict(2 => capacity),
        Dict(2 => energy),
        bus,
        named,
        count_events(),
    )

    valid_medium = filter(
        row -> row.depth == :medium,
        residuals(named_storage(["medium"], "SQ", [:medium], [100], [800])),
    )
    @test valid_medium.residual_power[1] == 100.0
    @test valid_medium.residual_energy[1] == 800.0

    # Named storage above Core in any depth stops the build, including when another depth
    # holds the difference (medium 400 MWh short, deep 400 MWh over).
    for named in (
        named_storage(
            ["shallow", "medium", "deep"],
            "SQ",
            [:shallow, :medium, :deep],
            [100, 250, 250],
            [200, 2000, 6800],
        ),
        named_storage(["medium", "deep"], "SQ", [:medium, :deep], [250, 400], [2000, 8000]),
        named_storage(["medium"], "SQ", [:medium], [150], [9_000]),
    )
        @test_throws ArgumentError residuals(named)
    end
end

function new_entrant_catalogue(
    keys,
    technology,
    subregion,
    durations;
    annual_degradation = fill(missing, length(keys)),
    technical_life_years = fill(missing, length(keys)),
)
    n = length(keys)
    return DataFrame(
        source_section = :new_entrant_asset,
        asset_key = keys,
        name = keys,
        technology = technology isa AbstractString ? fill(technology, n) : technology,
        subregion = subregion,
        rez_id = "Not Applicable",
        duration_hours = Float64.(durations),
        annual_degradation = Union{Missing,Float64}[annual_degradation...],
        technical_life_years = Union{Missing,Float64}[technical_life_years...],
        unit_size_mw = 1.0,
        plant_size_mw = 1.0,
    )
end

storage_residuals(subregion, depth, financial_years, power, energy; scenario = 1) =
    DataFrame(
        scenario = scenario,
        financial_year = financial_years,
        subregion = subregion,
        depth = depth,
        residual_power = Float64.(power),
        residual_energy = Float64.(energy),
    )

storage_options(
    keys,
    durations;
    subregion = "SQ",
    available_from = fill(missing, length(keys)),
) = DataFrame(
    scenario = 1,
    candidate_asset_key = keys,
    subregion = subregion,
    depth = ParseISP.storage_depth.(durations),
    family = "BESS",
    duration_hours = Float64.(durations),
    available_from = Union{Missing,Date}[available_from...],
)

@testset "2026 New Entrant storage reconstruction" begin
    options = ParseISP.isp2026_new_entrant_storage_options([1, 3])
    @test Set(options.scenario) == Set([1, 3])
    @test options.depth == ParseISP.storage_depth.(options.duration_hours)

    sq = new_entrant_catalogue(
        ["NE4", "NE8", "NE10"],
        [
            "Battery storage (4hrs storage)",
            "Battery storage (8hrs storage)",
            "Pumped Hydro (10hrs storage)",
        ],
        "SQ",
        [4, 8, 10];
        annual_degradation = [0.014, 0.012, missing],
        technical_life_years = [20.0, 20.0, missing],
    )
    candidates = ParseISP.build_isp2026_new_entrant_storage_candidates(sq[1:2, :])
    @test candidates.depth == [:medium, :medium]
    @test candidates.operational_emax_per_mw == [3.44, 7.04]
    csa = new_entrant_catalogue(
        ["CSA Battery - 1h", "CSA Battery - 2h", "CSA Battery - 3h"],
        [
            "Battery storage (1hr storage)",
            "Battery storage (2hrs storage)",
            "Battery storage (3hrs storage)",
        ],
        "CSA",
        [1, 2, 3];
        annual_degradation = fill(0.018, 3),
        technical_life_years = fill(15.0, 3),
    )
    tas = new_entrant_catalogue(
        ["BOTN_CETHANA", "TAS PHES - 24h", "TAS PHES - 48h"],
        "Pumped Hydro storage",
        "TAS",
        [20, 24, 48],
    )
    cq = new_entrant_catalogue(
        [
            "CQ Battery - 4h",
            "Q4 Battery - 4h",
            "Q5 Battery - 4h",
            "Q6 Battery - 4h",
            "Q9 Battery - 4h",
            "CQ Battery - 8h",
            "CQ Pumped Hydro - 10h",
        ],
        [
            fill("Battery storage (4hrs storage)", 5);
            "Battery storage (8hrs storage)";
            "Pumped Hydro (10hrs storage)"
        ],
        "CQ",
        [4, 4, 4, 4, 4, 8, 10];
        annual_degradation = [fill(0.014, 5); 0.012; missing],
        technical_life_years = [fill(20.0, 6); missing],
    )
    sq_20mw = storage_residuals("SQ", :medium, ["2026-27"], [20], [120])
    dated = storage_options(
        ["NE4", "NE8"],
        [4, 8];
        available_from = [Date(2028, 7, 1), Date(2026, 7, 1)],
    )
    tas_deep(scenario) =
        storage_residuals("TAS", :deep, ["2049-50"], [100], [3000]; scenario)
    ic, ambiguous = :identified_candidate, :ambiguous

    # Each row is (financial year, candidate keys, stock MW, status); stock comes from
    # solving the residual MW and MWh against the candidate durations.
    for case in (
        (;
            label = "Core stock by FY selects the exact-duration mix",
            catalogue = sq[1:2, :],
            residuals = storage_residuals(
                "SQ",
                :medium,
                ["2026-27", "2027-28", "2028-29"],
                [300, 400, 400],
                [2400, 2400, 2400];
                scenario = 2,
            ),
            rows = [
                ("2026-27", "NE8", 300.0, ic),
                ("2027-28", "NE4", 200.0, ic),
                ("2027-28", "NE8", 200.0, ic),
                ("2028-29", "NE4", 200.0, ic),
                ("2028-29", "NE8", 200.0, ic),
            ],
        ),
        (;
            label = "Zero-duration coefficients leave no row or trajectory",
            catalogue = sq,
            residuals = storage_residuals("SQ", :medium, ["2026-27"], [25], [100]),
            rows = [("2026-27", "NE4", 25.0, ic)],
            trajectory = [("NE4", "BESS", 25.0)],
        ),
        (;
            label = "BESS and PHES sharing a depth pool stay separate",
            catalogue = sq[[1, 3], :],
            residuals = storage_residuals("SQ", :medium, ["2026-27"], [140], [800]),
            rows = [("2026-27", "NE10", 40.0, ic), ("2026-27", "NE4", 100.0, ic)],
            trajectory = [("NE10", "PHES", 40.0), ("NE4", "BESS", 100.0)],
        ),
        (;
            label = "Allowed options narrow a three-duration pool",
            catalogue = sq,
            residuals = sq_20mw,
            options = storage_options(["NE4", "NE8"], [4, 8]),
            rows = [("2026-27", "NE4", 10.0, ic), ("2026-27", "NE8", 10.0, ic)],
        ),
        (;
            label = "Options before their available date leave the pool infeasible",
            catalogue = sq,
            residuals = sq_20mw,
            options = dated,
            rows = [("2026-27", "", missing, :infeasible)],
        ),
        (;
            label = "Each FY solves with the options available then",
            catalogue = sq,
            residuals = storage_residuals(
                "SQ",
                :medium,
                ["2026-27", "2027-28", "2028-29"],
                [20, 0, 20],
                [160, 0, 120],
            ),
            options = dated,
            rows = [
                ("2026-27", "NE8", 20.0, ic),
                ("2027-28", "NE8", 0.0, ic),
                ("2028-29", "NE4", 10.0, ic),
                ("2028-29", "NE8", 10.0, ic),
            ],
        ),
        (;
            label = "An allowed PLEXOS-only option without a catalogue row is a candidate",
            catalogue = sq,
            residuals = sq_20mw,
            options = storage_options(["NE4", "SWQLD1 Battery - 8h"], [4, 8]),
            rows = [
                ("2026-27", "NE4", 10.0, ic),
                ("2026-27", "SWQLD1 Battery - 8h", 10.0, ic),
            ],
            emax = [
                10.0 * 4.0 * (1.0 - 0.014 * 20.0 / 2.0),
                10.0 * 8.0 * (1.0 - 0.012 * 20.0 / 2.0),
            ],
        ),
        (;
            label = "CQ 2044-45 Core increment uses the remaining 8 h candidate",
            catalogue = cq,
            residuals = storage_residuals(
                "CQ",
                :medium,
                ["2043-44", "2044-45"],
                [0, 1000],
                [-4.547473508864641e-13, 8000],
            ),
            options = storage_options(
                ["CQ Battery - 8h"],
                [8];
                subregion = "CQ",
                available_from = [Date(2028, 7, 1)],
            ),
            rows = [("2044-45", "CQ Battery - 8h", 1000.0, ic)],
        ),
        (;
            label = "Ambiguous duration stock remains unresolved",
            catalogue = csa,
            residuals = storage_residuals("CSA", :shallow, ["2026-27"], [3.25], [4]),
            rows = [("2026-27", key, missing, ambiguous) for key in csa.asset_key],
        ),
        (;
            label = "TAS Accelerated Transition deep uses the stated 24/48 h attribution",
            catalogue = tas,
            residuals = tas_deep(3),
            rows = [
                ("2049-50", "TAS PHES - 24h", 75.0, :identified_approximation),
                ("2049-50", "TAS PHES - 48h", 25.0, :identified_approximation),
            ],
            trajectory = [
                ("TAS PHES - 24h", "PHES", 75.0),
                ("TAS PHES - 48h", "PHES", 25.0),
            ],
        ),
        (;
            label = "Other scenarios keep TAS deep stock ambiguous",
            catalogue = tas,
            residuals = tas_deep(2),
            rows = [("2049-50", key, missing, ambiguous) for key in tas.asset_key],
        ),
        (;
            label = "Same-duration candidates resolve as one duration aggregate",
            catalogue = new_entrant_catalogue(
                ["CSA Battery A - 2h", "CSA Battery B - 2h"],
                "Battery storage (2hrs storage)",
                "CSA",
                [2, 2];
                annual_degradation = fill(0.018, 2),
                technical_life_years = fill(15.0, 2),
            ),
            residuals = storage_residuals("CSA", :shallow, ["2026-27"], [10], [20]),
            options = storage_options(
                ["CSA Battery A - 2h", "CSA Battery B - 2h"],
                [2, 2];
                subregion = "CSA",
            ),
            rows = [(
                "2026-27",
                "CSA Battery A - 2h;CSA Battery B - 2h",
                10.0,
                :identified_duration_aggregate,
            )],
            trajectory = [("STORAGE_BESS_2H_CSA", "BESS", 10.0)],
        ),
        (;
            label = "A retired candidate keeps an identified zero-stock row",
            catalogue = csa,
            residuals = storage_residuals(
                "CSA",
                :shallow,
                ["2026-27", "2027-28"],
                [20, 0],
                [40, 0],
            ),
            options = storage_options(["CSA Battery - 2h"], [2]; subregion = "CSA"),
            rows = [
                ("2026-27", "CSA Battery - 2h", 20.0, ic),
                ("2027-28", "CSA Battery - 2h", 0.0, ic),
            ],
        ),
        (;
            label = "Shallow 1 h and 2 h BESS stay duration-resolved",
            catalogue = csa[1:2, :],
            residuals = storage_residuals("CSA", :shallow, ["2026-27"], [50], [70]),
            rows = [
                ("2026-27", "CSA Battery - 1h", 30.0, ic),
                ("2026-27", "CSA Battery - 2h", 20.0, ic),
            ],
            trajectory = [
                ("CSA Battery - 1h", "BESS", 30.0),
                ("CSA Battery - 2h", "BESS", 20.0),
            ],
        ),
        # Named Cethana keeps its identity; agreeing anonymous 24 h candidates share one bucket.
        (;
            label = "Named and anonymous deep PHES",
            catalogue = new_entrant_catalogue(
                ["BOTN_CETHANA", "P24A", "P24B"],
                "Pumped Hydro",
                "C",
                [20, 24, 24],
            ),
            residuals = storage_residuals("C", :deep, ["2026-27"], [850], [17200]),
            rows = [
                ("2026-27", "BOTN_CETHANA", 800.0, ic),
                ("2026-27", "P24A;P24B", 50.0, :identified_duration_aggregate),
            ],
            trajectory = [
                ("BOTN_CETHANA", "PHES", 800.0),
                ("STORAGE_PHES_24H_C", "PHES", 50.0),
            ],
        ),
        (;
            label = "An empty candidate pool is skipped, not failed",
            catalogue = csa,
            residuals = storage_residuals("Z", :shallow, ["2026-27"], [0], [0]),
            rows = [("2026-27", "", 0.0, :identified)],
            trajectory = [],
        ),
    )
        @testset "$(case.label)" begin
            reconstruction = ParseISP.build_isp2026_new_entrant_storage_reconstruction(
                case.residuals,
                case.catalogue;
                options = get(case, :options, nothing),
            )
            stock(value) = ismissing(value) ? missing : round(value; digits = 6)
            @test isequal(
                sort([
                    (
                        row.financial_year,
                        row.candidate_asset_keys,
                        stock(row.stock_mw),
                        row.allocation_status,
                    ) for row in eachrow(reconstruction)
                ]),
                sort(case.rows),
            )
            haskey(case, :emax) && @test reconstruction.operational_emax ≈ case.emax
            if haskey(case, :trajectory)
                trajectories =
                    ParseISP._new_entrant_storage_trajectories_from_reconstruction(
                        reconstruction,
                    )
                @test isequal(
                    sort([
                        (row.asset_key, row.family, stock(row.pmax)) for
                        row in eachrow(trajectories)
                    ]),
                    case.trajectory,
                )
            end
        end
    end

    # A residual that the pool's candidate durations cannot reproduce must fail at
    # materialisation rather than drop or invent stock: no candidate at all, power without
    # energy, energy without power, and 2 h of medium energy against 4 h and 8 h candidates.
    for (catalogue, subregion, depth, power, energy) in (
        (csa, "Z", :shallow, 50, 100),
        (sq[1:2, :], "SQ", :medium, 100, 0),
        (sq[1:2, :], "SQ", :medium, 0, 400),
        (sq[1:2, :], "SQ", :medium, 495.5, 1000),
    )
        unresolved = ParseISP.build_isp2026_new_entrant_storage_reconstruction(
            storage_residuals(subregion, depth, ["2026-27"], [power], [energy]),
            catalogue,
        )
        @test_throws ArgumentError ParseISP._new_entrant_storage_trajectories_from_reconstruction(
            unresolved,
        )
    end
end

@testset "New Entrant storage REZ split" begin
    when = DateTime(2030, 7, 1)
    parent(key, subregion, pmax; date = when, duration = 8.0) = (
        output_order = 0,
        asset_key = key,
        scenario = 1,
        date,
        pmax,
        lmax = pmax,
        emax = 7.0 * pmax,
        subregion,
        depth = :medium,
        family = "BESS",
        duration_hours = duration,
    )
    trajectories = DataFrame([
        parent("STORAGE_BESS_8H_CNSW", "CNSW", 0.0; date = DateTime(2029, 7, 1)),
        parent("STORAGE_BESS_8H_CNSW", "CNSW", 100.0),
        parent("T3 Battery - 8h", "TAS", 20.0),
    ])
    option(key, subregion, rez; duration = 8.0) = (
        scenario = 1,
        candidate_asset_key = key,
        subregion,
        depth = :medium,
        family = "BESS",
        duration_hours = duration,
        available_from = Date(2028, 7, 1),
        rez,
    )
    options = DataFrame([
        option("CNSW Battery - 8h", "CNSW", missing),
        option("N3 Battery - 8h", "CNSW", "N3"),
        option("N9a Battery - 8h", "CNSW", "N9a"),
        option("T3 Battery - 8h", "TAS", "T3"),
    ])
    core = Dict((1, 2030, "N3") => 30.0, (1, 2030, "N9a") => 25.0, (1, 2030, "T3") => 20.0)
    named = Dict((1, 2030, "N9a") => 5.0)
    split(core, named; trajectories = trajectories, options = options) =
        ParseISP._new_entrant_storage_rez_trajectories(trajectories, options, core, named)

    result = split(core, named)
    rows(key) = result.trajectories[result.trajectories.asset_key .== key, :]
    # N3 takes its Core 30 MW, N9a its Core 25 MW less 5 MW named, and the bus keeps the rest;
    # a child has a zero row wherever the parent has one.
    @test rows("STORAGE_BESS_8H_N3").pmax == [0.0, 30.0]
    @test rows("STORAGE_BESS_8H_N9a").pmax == [0.0, 20.0]
    @test rows("STORAGE_BESS_8H_CNSW").pmax == [0.0, 50.0]
    @test rows("STORAGE_BESS_8H_N3").emax == [0.0, 210.0]
    @test rows("STORAGE_BESS_8H_N3").subregion == ["CNSW", "CNSW"]
    @test rows("T3 Battery - 8h").pmax == [20.0]
    @test result.rez_ids == Dict(
        "STORAGE_BESS_8H_N3" => "N3",
        "STORAGE_BESS_8H_N9a" => "N9a",
        "T3 Battery - 8h" => "T3",
    )

    @test_throws r"needs 75.0 MW of .STORAGE_BESS_8H_CNSW., which has 70.0 MW left" split(
        merge(core, Dict((1, 2030, "N9a") => 80.0)),
        named,
    )
    @test_throws r"exceeds its Core storage" split(core, Dict((1, 2030, "N9a") => 30.0))
    @test_throws r"for 0 multi-location parents" split(
        merge(core, Dict((1, 2030, "S1") => 5.0)),
        named,
    )
    sharing = vcat(
        trajectories,
        DataFrame([parent("STORAGE_BESS_2H_CNSW", "CNSW", 10.0; duration = 2.0)]),
    )
    sharing_options = vcat(
        options,
        DataFrame([
            option("CNSW Battery - 2h", "CNSW", missing; duration = 2.0),
            option("N3 Battery - 2h", "CNSW", "N3"; duration = 2.0),
        ]),
    )
    @test_throws r"for 2 multi-location parents" split(
        core,
        named;
        trajectories = sharing,
        options = sharing_options,
    )
end
