using Test, Dates, DataFrames, CSV

@testset "ISP fixed Timeslice repeats regional states by calendar date" begin
    @test ParseISP._isp_timeslice_source_year(ISP24(), 2017) == 2036
    @test ParseISP._isp_timeslice_source_year(ISP24(), 2015) == 2034
    @test ParseISP._isp_timeslice_source_year(ISP26(), 2017) == 2032
    @test ParseISP._isp_timeslice_source_year(ISP26(), 2015) == 2030

    released = DataFrame(
        date = [
            DateTime(2039, 6, 30),
            DateTime(2040, 2, 28),
            DateTime(2040, 2, 29),
            DateTime(2040, 2, 29),
            DateTime(2040, 3, 1),
            DateTime(2040, 4, 1),
            DateTime(2040, 11, 1),
        ],
        nem_region = ["NSW", "VIC", "NSW", "VIC", "NSW", "NSW", "NSW"],
        state = [:summer, :peak, :peak, :summer, :summer, :winter, :summer],
    )
    expected = [
        (DateTime(2030, 7, 1), "NSW", :summer),
        (DateTime(2031, 2, 28), "VIC", :peak),
        (DateTime(2031, 3, 1), "VIC", :summer),
        (DateTime(2031, 4, 1), "NSW", :winter),
        (DateTime(2031, 7, 1), "NSW", :summer),
        (DateTime(2031, 7, 1), "VIC", :winter),
        (DateTime(2032, 2, 28), "VIC", :peak),
        (DateTime(2032, 2, 29), "NSW", :peak),
        (DateTime(2032, 2, 29), "VIC", :summer),
        (DateTime(2032, 3, 1), "NSW", :summer),
        (DateTime(2032, 4, 1), "NSW", :winter),
    ]
    for (edition, composite, ref) in ((ISP24(), 4006, 2020), (ISP26(), 5000, 2024))
        @test ParseISP._isp_timeslice(released, edition, composite, 2030:2031) === released
        @test_throws ArgumentError ParseISP._isp_timeslice(
            released,
            edition,
            2010,
            2030:2031,
        )
        projected = ParseISP._isp_timeslice(released, edition, ref, 2030:2031)
        @test collect(zip(projected.date, projected.nem_region, projected.state)) ==
              expected
    end
    projected = ParseISP._isp_timeslice(released, ISP24(), 2020, 2030:2030)
    from_nonleap = ParseISP._repeat_timeslice_year(projected, 2030, 2035:2035)
    vic = ParseISP.timeslice_region_transitions(from_nonleap)["VIC"]
    @test ParseISP.step_value_at(vic, DateTime(2036, 2, 29), :winter) == :peak
end

@testset "Custom Timeslice replaces AEMO's calendar for every reference year" begin
    mktempdir() do root
        released = ParseISP.source_path(root, ParseISP.source_spec(:timeslice_trace, 2026))
        mkpath(dirname(released))
        write(
            released,
            "DATETIME,NAME,TIMESLICE\n02/02/2030,QLD Typical Summer,-1\n05/02/2030,QLD Winter,-1\n",
        )
        custom = joinpath(root, "custom.csv")
        write(
            custom,
            "DATETIME,NAME,TIMESLICE\n02/02/2030,QLD Hot Day,-1\n05/02/2030,QLD Typical Summer,-1\n",
        )
        windows = [(dstart = DateTime(2030, 2, 1), dend = DateTime(2030, 2, 5, 23, 30))]
        prepare(reftrace, timeslice) = ParseISP._prepare_isp_timeslice_schedules(
            root,
            ISP26(),
            (; reftrace, timeslice, effective_tables = [:ess_pmax], assets = [:ESS]),
            windows,
            nothing,
            Dict(),
        ) do rows, _, _, _
            transitions = get(ParseISP.timeslice_region_transitions(rows), "QLD", [])
            (;
                qld = [
                    ParseISP.step_value_at(transitions, DateTime(2030, 2, day), :winter) for day in (1, 2, 5)
                ]
            )
        end
        @test prepare([5000], nothing)[5000].qld == [:winter, :summer, :winter]
        custom_states = prepare([2017, 5000], custom)
        @test custom_states[2017].qld ==
              custom_states[5000].qld ==
              [:winter, :peak, :summer]
        @test_throws r"unknown region QLD1" ParseISP.normalize_timeslice_trace(
            DataFrame(DATETIME = ["02/02/2030"], NAME = ["QLD1 Hot Day"], TIMESLICE = [-1]),
        )
    end
end

@testset "Hydrological year of a single reference year" begin
    # Table 1 pairs 2014-15 demand and VRE with the 2006-07 dry year, and 2026 ISP pairs
    # 2024-25 with 2019-20.
    for edition in (ISP24(), ISP26())
        @test ParseISP._isp_hydro_year_for_reference(edition, 2015) == "2007 (Dry)"
        @test ParseISP._isp_hydro_year_for_reference(edition, 2017) == 2017
    end
    @test ParseISP._isp_hydro_year_for_reference(ISP26(), 2025) == 2020
    @test_throws ArgumentError ParseISP._isp_hydro_year_for_reference(ISP24(), 2025)
end

@testset "Hydro clock extends before the sequence starts" begin
    # The released Snowy and `MaxEnergyYear` files start before 2025-26 on the same cycle.
    @test ParseISP._isp_hydro_clock_year(ISP26(), 2024) == 2020
    # 2024 ISP: FY2029-30 is the dry year, and FY2024-25 takes 2018-19.
    @test ParseISP._isp_hydro_clock_year(ISP24(), 2029) == "2007 (Dry)"
    @test ParseISP._isp_hydro_clock_year(ISP24(), 2024) == 2019
    @test ParseISP._isp_hydro_clock_year(ISP24(), 2034) == 2015
end

@testset "Rolling reference selectors" begin
    selector(date, clock = :reference) =
        ParseISP._isp_reftrace_selector(ISP26(), date, clock)
    # Table 1: FY2025-26 takes 2015 and FY2026-27 takes 2011.
    @test selector(Date(2025, 7, 1)) == selector(Date(2026, 6, 30)) == 2015
    @test selector(Date(2026, 7, 1)) == 2011
    @test all(selector(Date(y, 7, 1)) == selector(Date(y + 16, 7, 1)) for y = 2025:2040)
    # Each clock reads its own column: rooftop PV takes 2019 in FY2039-40.
    @test selector(Date(2039, 7, 1), :rooftop_pv) == 2019
    @test [p.selector for p in ParseISP._isp_reftrace_plan(ISP26(), [2026], :demand)] == [2015, 2011]
    # The plan starts with the sequence, so 2025 holds July to December only.
    @test [p.start_date for p in ParseISP._isp_reftrace_plan(ISP26(), [2025], :demand)] == [Date(2025, 7, 1)]
    @test ParseISP._isp_reftrace_source_years(ISP26(), [2030, 2035, 2040], :wind) ==
          [2014, 2015, 2019, 2020, 2024, 2025]
    @test ParseISP._isp_reftrace_source_years(ISP26(), [2030], :hydro) == [5000]
end

function rolling_fixture(root, family, ref; target_year = 2028, asset = "Alpha", poe = 10)
    directory =
        family in (:demand, :rooftop_pv) ?
        joinpath(root, "Traces", "demand_CNSW_Step Change") :
        joinpath(root, "Traces", "$(family)_$(ref)")
    mkpath(directory)
    filename =
        family == :demand ?
        "NSW_CNSW_RefYear_$(ref)_STEP_CHANGE_POE$(poe)_OPSO_MODELLING_PVLITE.csv" :
        family == :rooftop_pv ?
        "NSW_CNSW_Area1_RefYear_$(ref)_STEP_CHANGE_POE$(poe)_PV_TOT.csv" :
        "$(asset)$(family == :solar ? "_SAT" : "")_RefYear$(ref).csv"
    origin = family in (:demand, :rooftop_pv) ? Date(2025, 7, 1) : Date(2022, 7, 1)
    dates = collect(origin:Day(1):Date(target_year, 12, 31))
    raw = DataFrame(Year = year.(dates), Month = month.(dates), Day = day.(dates))
    for hh = 1:48
        raw[!, lpad(string(hh), 2, '0')] = fill(Float64(ref-2010), length(dates))
    end
    CSV.write(joinpath(directory, filename), raw)
    return directory, joinpath(directory, filename)
end

@testset "Rolling CSV and Parquet trace splices" begin
    # Solar and wind share the same availability-trace compositor and VRE
    # clock. Wind filename/reader semantics are covered in its focused test.
    for family in (:solar, :demand, :rooftop_pv)
        mktempdir() do root
            dirs = String[]
            for ref in (2013, 2012)
                directory, _ = rolling_fixture(root, family, ref)
                push!(dirs, directory)
            end
            reader =
                family == :solar ? ParseISP.read_isp2026_solar_availability_traces :
                family == :rooftop_pv ?
                (r; kwargs...) -> ParseISP.read_isp2026_distributed_pv_demand_traces(
                    r,
                    2;
                    poe = 10,
                    kwargs...,
                ) :
                (r; kwargs...) -> ParseISP.read_isp2026_operational_demand_traces(
                    r,
                    2;
                    poe = 10,
                    kwargs...,
                )
            table = reader(root; reference_year = 5000, target_years = [2028])
            dates = Date.(table.Year, table.Month, table.Day)
            @test dates == collect(Date(2028, 1, 1):Day(1):Date(2028, 12, 31))
            @test all(==(2.0), table[table.Month .<= 6, "01"])
            @test all(==(3.0), table[table.Month .>= 7, "48"])
            @test table.source_reference_year == ifelse.(table.Month .<= 6, 2012, 2013)
            for directory in unique(dirs)
                if family in (:demand, :rooftop_pv)
                    ParseISP._consolidate_demand_trace_csvs(directory)
                else
                    ParseISP.consolidate_trace_csvs(directory)
                end
                foreach(rm, readdir(directory; join = true))
            end
            rm(joinpath(root, "Traces", "refyear5000"); recursive = true)
            parquet = reader(root; reference_year = 5000, target_years = [2028])
            @test isequal(table, parquet)
            if family == :solar
                identities = ParseISP._read_isp_reftrace_cache(
                    ParseISP._isp_reftrace_cache_path(root, ISP26(), :solar, 2028);
                    columns = [:source_file, :asset, :technology, :source_reference_year],
                )
                @test unique(identities) == DataFrame(
                    source_file = [
                        "Alpha_SAT_RefYear2012.csv",
                        "Alpha_SAT_RefYear2013.csv",
                    ],
                    asset = ["Alpha", "Alpha"],
                    technology = ["SAT", "SAT"],
                    source_reference_year = [2012, 2013],
                )
            end
            for directory in unique(dirs)
                rm(directory * ".parquet")
            end
            @test isequal(reader(root; reference_year = 5000, target_years = [2028]), table)

            family == :demand &&
                @test ParseISP._normalize_halfhour_profiles(table).source_reference_year ==
                      table.source_reference_year
            if family == :rooftop_pv
                rooftop_normalized =
                    ParseISP.normalize_isp2026_distributed_pv_demand_profiles(table)
                @test rooftop_normalized.source_reference_year ==
                      ifelse.(month.(rooftop_normalized.date) .<= 6, 2012, 2013)
            end
        end
    end
end

@testset "POE-neutral rooftop-PV rolling cache" begin
    mktempdir() do root
        for ref in (2012, 2013), poe in (10, 50)
            rolling_fixture(root, :rooftop_pv, ref; target_year = 2028, poe)
        end

        rooftop_path = ParseISP._isp_reftrace_cache_path(
            root,
            ISP26(),
            :rooftop_pv,
            2028;
            scenario = 2,
        )
        first = ParseISP.read_isp2026_distributed_pv_demand_traces(
            root,
            2;
            reference_year = 5000,
            target_years = [2028],
            poe = 10,
        )
        @test isfile(rooftop_path)

        second = ParseISP.read_isp2026_distributed_pv_demand_traces(
            root,
            2;
            reference_year = 5000,
            target_years = [2028],
            poe = 50,
        )
        physical_columns = Not([:poe, :source_file])
        @test isequal(select(first, physical_columns), select(second, physical_columns))
        @test all(==(10), first.poe)
        @test all(==(50), second.poe)
    end
end

@testset "Official availability source origin" begin
    mktempdir() do root
        directory = joinpath(root, "Traces", "2026 ISP Solar traces", "solar")
        mkpath(directory)
        dates = collect(Date(2026, 7, 1):Day(1):Date(2027, 12, 31))
        raw = DataFrame(Year = year.(dates), Month = month.(dates), Day = day.(dates))
        for hh = 1:48
            raw[!, lpad(string(hh), 2, '0')] = ones(length(dates))
        end
        CSV.write(joinpath(directory, "Alpha_SAT_RefYear5000.csv"), raw)
        table = ParseISP.read_isp2026_solar_availability_traces(root; target_years = [2027])
        @test extrema(table.source_row) == (186, 550)
        @test nrow(table) == 365
    end
end
