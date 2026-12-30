using DataFrames
using Dates
using Test

# The build passes `reference_year`; these tests default to the edition's synthetic one.
_isp2024_generator_inflow(problems, ts, inputs; reference_year = 4006) =
    ParseISP._isp_generator_hydro_inflow(ISP24(), problems, ts, inputs; reference_year)
_isp2024_ess_inflow(problems, ts, inputs; reference_year = 4006) =
    ParseISP._isp_ess_hydro_inflow(ISP24(), problems, ts, inputs; reference_year)

function _hydro_step_assets(rows)
    assets = ParseISP._empty_hydro_assets()
    for (id_gen, capacity, group, constraint, snowy_group) in rows
        push!(
            assets,
            (
                output_order = id_gen,
                asset_key = "unit$(id_gen)",
                id_gen = id_gen,
                pmax = capacity,
                unit_count = 1,
                total_capacity_mw = capacity,
                inflow_group = group,
                constraint = constraint,
                snowy_group = snowy_group,
                dam = ismissing(snowy_group) ? missing : "Eucumbene",
                dam_share = ismissing(snowy_group) ? missing : 0.75,
                source_row = missing,
            ),
        )
    end
    return assets
end

# Read a `Hydro Climate Factor` sheet that holds `factors` by financial-year start for one area
# in scenario 1, and 0.5 everywhere else, so that a wrong area, scenario, or year shows.
function _hydro_step_climate_scalars(area, factors)
    years = 2023:2053
    labels = ["$(year)-$(lpad(mod(year + 1, 100), 2, '0'))" for year in years]
    tables = Dict{Symbol,NamedTuple}()
    for (spec, name) in zip(
        ParseISP.ISP24_HYDRO_CLIMATE_FACTOR_SOURCES,
        ("North Queensland", "South QLD, NSW, VIC", "Tasmania"),
    )
        row(scenario) = [
            scenario == "Progressive Change" && name == area ? get(factors, year, 0.5) :
            0.5 for year in years
        ]
        cells = Any[name "RCP" permutedims(labels)]
        for scenario in ("Progressive Change", "Step Change", "Green Energy Exports")
            cells = vcat(cells, Any[scenario 4.5 permutedims(row(scenario))])
        end
        tables[spec.id] = (cells = cells, title = nothing, notes = nothing)
    end
    return ParseISP.read_isp2024_hydro_climate_scalars(
        ParseISP.ISP2024InputsWorkbook(tables),
    )
end

_hydro_step_inflows(group, dates, values) = DataFrame(
    source_file = "stub.csv",
    source_row = eachindex(dates),
    scenario = 1,
    inflow_group = group,
    date = DateTime.(dates),
    equivalent_mw = Float64.(values),
)

_hydro_step_annual(years, gwh) = DataFrame(
    source_file = "stub.csv",
    source_row = eachindex(years),
    scenario = 1,
    constraint = "limit",
    financial_year_start = years,
    annual_energy_gwh = Float64.(gwh),
)

_hydro_step_problems(windows; tstep = 60) = DataFrame(
    scenario = 1,
    dstart = [DateTime(first(window)) for window in windows],
    dend = [DateTime(last(window)) for window in windows],
    tstep = tstep,
)

_hydro_no_snowy() = DataFrame(date = DateTime[], value = Float64[])

build_steps(
    problems,
    assets;
    inflows = _hydro_step_inflows("x", Date[], Float64[]),
    annual = ParseISP._empty_hydro_annual_limits(),
    snowy = _hydro_no_snowy(),
) = ParseISP.build_generator_hydro_inflow_schedule(problems, assets, inflows, annual, snowy)

"""Forward-fill one unit's step rows onto `at`."""
function _hydro_step_value_at(rows, id_column, id, at)
    unit = rows[rows[!, id_column] .== id, :]
    index = searchsortedlast(unit.date, at)
    return index == 0 ? nothing : unit.value[index]
end

@testset "hydro inflow step rows reproduce the dense hourly reading" begin
    # A daily trace and a monthly Snowy series across the 30 June to 1 July problem split.
    windows = [
        (DateTime(2025, 6, 29), DateTime(2025, 6, 30, 23)),
        (DateTime(2025, 7, 1), DateTime(2025, 7, 2, 23)),
    ]
    problems = _hydro_step_problems(windows)
    days = Date(2025, 6, 28):Day(1):Date(2025, 7, 3)
    daily_values = [3.0, 5.0, 11.0, 11.0, 11.0, 2.0]
    snowy = DataFrame(
        date = [DateTime(2025, 6, 1), DateTime(2025, 7, 1)],
        value = [0.004, 0.007],
    )
    assets = _hydro_step_assets([
        (1, 90.0, "trace", missing, missing),
        (2, 30.0, "trace", missing, missing),
        (43, 100.0, "SNOWY_SCHEME", missing, "MURRAY"),
        (51, 300.0, "SNOWY_SCHEME", missing, "TUMUT"),
    ])
    rows = build_steps(
        problems,
        assets;
        inflows = _hydro_step_inflows("trace", days, daily_values),
        snowy,
    )
    snowy_at(hour) = month(hour) == 6 ? 0.004 : 0.007
    daily_by_day = Dict(zip(days, daily_values))
    for (dstart, dend) in windows, hour = dstart:Hour(1):dend
        daily = daily_by_day[Date(hour)]
        @test _hydro_step_value_at(rows, :id_gen, 1, hour) == daily * 0.75 / 1
        @test _hydro_step_value_at(rows, :id_gen, 2, hour) == daily * 0.25 / 1
        @test _hydro_step_value_at(rows, :id_gen, 43, hour) ==
              snowy_at(hour) * (0.25 * 0.75) * 1000.0 / 1
        @test _hydro_step_value_at(rows, :id_gen, 51, hour) ==
              snowy_at(hour) * (0.75 * 0.75) * 1000.0 / 1
    end

    @testset "each window opens with the value in force at its start" begin
        @test rows[rows.id_gen .== 43, :date] ==
              [DateTime(2025, 6, 29), DateTime(2025, 7, 1)]
        @test rows[rows.id_gen .== 2, :date] ==
              DateTime.(Date(2025, 6, 29):Day(1):Date(2025, 7, 2))
    end

    @testset "the ESS Snowy schedule reads the same way" begin
        mapping = DataFrame(
            id_ess = [59, 59],
            linked_id_gen = [51, 51],
            dam = ["Eucumbene", "Blowering"],
            dam_share = [0.75, 0.25],
            source_row = [1, 2],
        )
        ess = ParseISP.build_ess_hydro_inflow_schedule(problems, mapping, assets, snowy)
        @test ess.date == [DateTime(2025, 6, 29), DateTime(2025, 7, 1)]
        @test ess.value == [0.004, 0.007] .* (1.0 * 0.75) .* 1000.0 ./ 1
    end
end

@testset "a one-year slice opens each half-year window and writes each source interval" begin
    problems = ParseISP.build_problem_rows_year(2028, [1], Dict(1 => "Step Change"))
    assets = _hydro_step_assets([
        (1, 10.0, missing, "limit", missing),
        (2, 10.0, "monthly", missing, missing),
    ])
    months = DateTime(2027, 12, 1):Month(1):DateTime(2029, 1, 1)
    rows = build_steps(
        problems,
        assets;
        inflows = _hydro_step_inflows("monthly", months, fill(6.0, length(months))),
        annual = _hydro_step_annual([2027, 2028], [87.84, 87.6]),
    )

    @testset "a financial-year limit opens on 1 January and changes on 1 July" begin
        limit = rows[rows.id_gen .== 1, :]
        @test limit.date == [DateTime(2028, 1, 1), DateTime(2028, 7, 1)]
        # FY2027-28 holds 29 February 2028, so it has 8,784 hours; FY2028-29 has 8,760.
        @test limit.value[1] ≈ 87.84 * 1000 / 8784
        @test limit.value[2] ≈ 87.6 * 1000 / 8760
    end

    @testset "a monthly series writes the 1st of every month, repeated values included" begin
        @test rows[rows.id_gen .== 2, :date] ==
              collect(DateTime(2028, 1, 1):Month(1):DateTime(2028, 12, 1))
    end
end

@testset "a gap in a source series holds the previous value" begin
    assets = _hydro_step_assets([(1, 10.0, "trace", missing, missing)])
    # Shaped like the released Kuranda Weir trace, which skips 1 July to 3 August 2041.
    inflows = _hydro_step_inflows(
        "trace",
        [Date(2041, 6, 29), Date(2041, 6, 30), Date(2041, 8, 4)],
        [9.0, 11.0, 24.0],
    )
    problems = _hydro_step_problems([
        (DateTime(2041, 6, 29), DateTime(2041, 6, 30, 23)),
        (DateTime(2041, 7, 1), DateTime(2041, 8, 5, 23)),
    ])
    rows = build_steps(problems, assets; inflows)
    @test rows.date == [
        DateTime(2041, 6, 29),
        DateTime(2041, 6, 30),
        DateTime(2041, 7, 1),
        DateTime(2041, 8, 4),
    ]
    @test rows.value == [9.0, 11.0, 11.0, 24.0]
end

@testset "daily scoping keeps the state in force at the window start" begin
    # Rows are deliberately out of date order, and scenario 2 is not requested.
    inflows = DataFrame(
        source_file = "stub.csv",
        source_row = 1:4,
        scenario = [1, 1, 1, 2],
        inflow_group = "x",
        date = [
            DateTime(2030, 3, 1),
            DateTime(2030, 1, 1),
            DateTime(2030, 2, 1),
            DateTime(2030, 1, 1),
        ],
        equivalent_mw = [3.0, 1.0, 2.0, 9.0],
    )
    original = copy(inflows)
    scope(first, last) =
        ParseISP.scope_hydro_inflows(inflows, _hydro_step_problems([(first, last)]))

    @test scope(DateTime(2030, 2, 15), DateTime(2030, 2, 20, 23)).date ==
          [DateTime(2030, 2, 1)]
    @test scope(DateTime(2030, 1, 15), DateTime(2030, 3, 5)).source_row == [1, 2, 3]
    # A window after the last row keeps that row, which still holds there.
    after = scope(DateTime(2030, 4, 1), DateTime(2030, 4, 2, 23))
    @test after.date == [DateTime(2030, 3, 1)]
    @test after.equivalent_mw == [3.0]
    @test isequal(inflows, original)

    # Two values for one group, date and scenario must fail rather than keep either.
    conflicting = vcat(
        inflows,
        DataFrame(
            source_file = "stub.csv",
            source_row = 5,
            scenario = 1,
            inflow_group = "x",
            date = DateTime(2030, 2, 1),
            equivalent_mw = 5.0,
        ),
    )
    @test_throws ArgumentError ParseISP.scope_hydro_inflows(
        conflicting,
        _hydro_step_problems([(DateTime(2030, 4, 1), DateTime(2030, 4, 2))]),
    )
end

@testset "annual scoping keeps the covering limit and the next boundary" begin
    annual = _hydro_step_annual([2031, 2028, 2029, 2030], [4.0, 1.0, 2.0, 3.0])
    original = copy(annual)
    scope(first, last) =
        ParseISP.scope_hydro_annual(annual, _hydro_step_problems([(first, last)]))

    # Calendar 2030 crosses from FY2029-30 into FY2030-31; FY2031-32 delimits the latter.
    @test scope(DateTime(2030, 1, 1), DateTime(2030, 12, 31, 23)).financial_year_start ==
          [2031, 2029, 2030]
    @test scope(DateTime(2033, 1, 1), DateTime(2033, 1, 2, 23)).financial_year_start ==
          [2031]
    @test isequal(annual, original)

    # Two limits for one financial year must fail rather than keep either.
    @test_throws ArgumentError ParseISP.scope_hydro_annual(
        vcat(annual, _hydro_step_annual([2029], [5.0])),
        _hydro_step_problems([(DateTime(2030, 1, 1), DateTime(2030, 1, 2))]),
    )
end

@testset "2024 ISP hydro inputs read only the selected scenarios" begin
    mktempdir() do root
        group = "MonthlyNaturalInflow_Test_RefYear4006"
        limit_file = "MaxEnergyYear_LT_RefYear4006"
        descriptors = DataFrame(
            inflow_group = [group, limit_file],
            constraint = [missing, "Test Constraint"],
        )
        scenario = ParseISP.ISP24_SCENARIO_NAME_BY_ID[2]
        hydro_scenario = ParseISP.ISP24_HYDRO_LABEL_BY_SCENARIO[scenario]
        path(spec, file_name) =
            ParseISP.source_path(root, spec; scenario, file_name, hydro_scenario)
        inflow_path = path(ParseISP.ISP24_HYDRO_NATURAL_INFLOW_TRACE_SOURCE, group)
        mkpath(dirname(inflow_path))
        # A month's value repeats on every listed day.
        write(
            inflow_path,
            "Year,Month,Day,Inflows\n2030,1,1,10.0\n2030,1,2,10.0\n" *
            "2030,2,1,20.0\n2030,2,2,20.0\n",
        )
        write(
            path(ParseISP.ISP24_HYDRO_ANNUAL_ENERGY_TRACE_SOURCE, limit_file),
            "Year,Test Constraint\n2030,8.76\n2031,17.52\n",
        )

        gen = ParseISP._isp2024_hydro_inflows(descriptors, root; scenarios = [2])
        annual = ParseISP._isp2024_hydro_annual_limits(descriptors, root; scenarios = [2])
        @test gen.scenario == [2, 2]
        @test gen.date == [DateTime(2030, 1, 1), DateTime(2030, 2, 1)]
        # 1000 kg/m³ × 9.81 m/s² × 100 m × 0.9 ÷ 1e6 is 0.8829 MW per inflow unit.
        @test gen.equivalent_mw ≈ [8.829, 17.658]
        @test annual.scenario == [2, 2]
        @test annual.annual_energy_gwh == [8.76, 17.52]
        # `MaxEnergyYear` names a row by the year its financial year ends.
        @test annual.financial_year_start == [2029, 2030]

        # Two generators share one inflow file; the second has two 50 MW units.
        assets = _hydro_step_assets([
            (1, 300.0, group, missing, missing),
            (2, 100.0, group, missing, missing),
            (3, 40.0, limit_file, "Test Constraint", missing),
        ])
        assets.pmax[2] = 50.0
        assets.unit_count[2] = 2
        inputs = (; gen, annual, snowy = Dict(4006 => _hydro_no_snowy()), assets)
        problems = transform(
            _hydro_step_problems([
                (DateTime(2030, 1, 15), DateTime(2030, 2, 10, 23)),
                (DateTime(2030, 6, 30), DateTime(2030, 7, 1, 23)),
            ]),
            :scenario => ByRow(_ -> 2) => :scenario,
        )
        rows = _isp2024_generator_inflow(problems, ParseISP.ParseISPtimeStatic(), inputs)
        first_unit = rows[rows.id_gen .== 1, :]
        second_unit = rows[rows.id_gen .== 2, :]
        @test first_unit.date ==
              [DateTime(2030, 1, 15), DateTime(2030, 2, 1), DateTime(2030, 6, 30)]
        # The converted inflow splits 300/400 to the first unit and 50/400 to each other unit.
        @test first_unit.value ≈ [6.62175, 13.2435, 13.2435]
        @test second_unit.value ≈ [1.103625, 2.20725, 2.20725]
        # FY2029-30 and FY2030-31 both have 8,760 hours.
        limit = rows[rows.id_gen .== 3, :]
        @test limit.date ==
              [DateTime(2030, 1, 15), DateTime(2030, 6, 30), DateTime(2030, 7, 1)]
        @test limit.value ≈ [1.0, 1.0, 2.0]
    end
end

@testset "2024 ISP Snowy reads Table 1's year from the IASR block and 2022-23 from PLEXOS" begin
    # A minimal 2024 PLEXOS model, where Storage is class 8: storages `Murray Pondage` (10)
    # and `Tumut Pondage` (11), month timeslices M1 (21) and M7 (27), and property 1 =
    # Natural Inflow on System memberships.
    xml = """
    <model>
    <t_property>
    <property_id>1</property_id>
    <name>Natural Inflow</name>
    </t_property>
    """
    for (object_id, class_id, name) in (
        (10, 8, "Murray Pondage"),
        (11, 8, "Tumut Pondage"),
        (21, 70, "M1"),
        (27, 70, "M7"),
    )
        xml *= """
        <t_object>
        <object_id>$(object_id)</object_id>
        <class_id>$(class_id)</class_id>
        <name>$(name)</name>
        </t_object>
        """
    end
    for object_id in (10, 11)
        xml *= """
        <t_membership>
        <membership_id>$(object_id)</membership_id>
        <collection_id>1</collection_id>
        <parent_class_id>1</parent_class_id>
        <parent_object_id>0</parent_object_id>
        <child_class_id>8</child_class_id>
        <child_object_id>$(object_id)</child_object_id>
        </t_membership>
        """
    end
    # (data_id, storage, month timeslice, effective 1 July, m³/s)
    for (data_id, storage, timeslice, from, value) in (
        (1, 10, 27, 2029, 10.0),
        (2, 11, 27, 2029, 5.0),
        (3, 10, 27, 2043, 20.0),
        (4, 10, 21, 2030, 99.0),
    )
        xml *= """
        <t_data>
        <data_id>$(data_id)</data_id>
        <membership_id>$(storage)</membership_id>
        <property_id>1</property_id>
        <value>$(value)</value>
        </t_data>
        <t_date_from>
        <data_id>$(data_id)</data_id>
        <date>$(from)-07-01T00:00:00</date>
        </t_date_from>
        <t_tag>
        <data_id>$(data_id)</data_id>
        <object_id>$(timeslice)</object_id>
        </t_tag>
        """
    end
    xml *= "</model>\n"
    plexos = mktempdir() do root
        path = ParseISP._isp_model_path(root, ISP24(), 1)
        mkpath(dirname(path))
        write(path, xml)
        ParseISP._isp2024_snowy_plexos_2023(root, [1])
    end
    # PLEXOS holds Table 1's 2022-23 years, FY2028-29 and FY2042-43, in the rows dated a year
    # later; `Efficiency Incr` is 7.97904 (Murray) and 5.94864 (Tumut) MW per m³/s.
    @test sort(collect(keys(plexos[1]))) == [2028, 2042]
    @test plexos[1][2028][1] ≈ (10.0 * 7.97904 + 5.0 * 5.94864) / 1000
    @test plexos[1][2042][1] ≈ 20.0 * 7.97904 / 1000

    # Each block row's July average is its label in GW; the dry row's is 1 GW.
    block = Dict(
        [string(year) => fill(year * 744.0, 12) for year = 2011:2022]...,
        "Dry" => fill(744.0, 12),
    )
    # PLEXOS dates a 2022-23 copy one year after its Table 1 year, so the FY2028-29 copy holds
    # the 2029-30 factor, and FY2040-41 takes the 2041-42 one.
    climate_scalars = _hydro_step_climate_scalars(
        "South QLD, NSW, VIC",
        Dict(2028 => -0.1, 2029 => -0.2, 2040 => -0.6, 2041 => -0.7),
    )
    build(reference_year; climate_factor_hydro_inflow = true) =
        ParseISP.build_monthly_snowy(
            block,
            plexos;
            scenarios = [1],
            reference_year,
            climate_scalars,
            climate_factor_hydro_inflow,
        )
    snowy = build(4006)
    @test nrow(snowy) == 28 * 12
    july(table, year) = only(table.value[table.date .== DateTime(year, 7, 1)])
    # The block holds no factor, so each financial year's own applies (0.5 where not set above).
    @test july(snowy, 2024) ≈ 2019.0 * 1.5
    @test july(snowy, 2029) ≈ 0.8
    @test july(snowy, 2034) ≈ 2015.0 * 1.5
    @test july(snowy, 2043) ≈ 1.5
    @test july(snowy, 2028) ≈ plexos[1][2028][1]
    @test july(snowy, 2042) ≈ plexos[1][2042][1]

    # Reference year 2023 reads the first copy, which keeps its published value in its own year.
    fixed = build(2023)
    @test july(fixed, 2028) ≈ plexos[1][2028][1]
    @test july(fixed, 2040) ≈ plexos[1][2028][1] * 0.3 / 0.8

    # Reference year 2015 reads the dry year in every financial year.
    single = build(2015)
    @test july(single, 2029) ≈ 0.8
    @test july(single, 2040) ≈ 0.4

    # Without the option, the block stays historical and the PLEXOS copy loses its factor.
    unscaled = build(4006; climate_factor_hydro_inflow = false)
    @test july(unscaled, 2024) == 2019.0
    @test july(unscaled, 2028) ≈ plexos[1][2028][1] / 0.8
end

@testset "2024 ISP single reference years read their hydrological year" begin
    trace = "MonthlyNaturalInflow_Test_RefYear4006"
    starts = [DateTime(2029, 7, 1), DateTime(2030, 7, 1), DateTime(2031, 7, 1)]
    gen = _hydro_step_inflows(trace, starts, [7.0, 8.0, 9.0])
    annual = ParseISP._empty_hydro_annual_limits()
    # The trace holds each year's own factor, and FY2034-35 is the target year.
    climate_scalars = _hydro_step_climate_scalars(
        "Tasmania",
        Dict(2029 => -0.3, 2030 => -0.2, 2034 => -0.6),
    )
    snowy(value) = DataFrame(scenario = 1, date = [DateTime(2034, 7, 1)], value = [value])
    inputs = (
        gen,
        annual,
        snowy = Dict(4006 => snowy(0.004), 2015 => snowy(0.002), 2011 => snowy(0.003)),
        library = map(
            rows -> ParseISP._hydro_year_library(rows, ISP24()),
            map(
                rows ->
                    ParseISP._scale_hydro_climate(/, ISP24(), rows, climate_scalars),
                (; gen, annual),
            ),
        ),
        climate_scalars,
        assets = _hydro_step_assets([
            (1, 100.0, "SNOWY_SCHEME", missing, "TUMUT"),
            (2, 50.0, trace, missing, missing),
        ]),
        ess_mapping = DataFrame(
            id_ess = [9],
            linked_id_gen = [1],
            dam = ["Eucumbene"],
            dam_share = [0.75],
            source_row = [1],
        ),
    )
    problems = _hydro_step_problems([(DateTime(2034, 7, 1), DateTime(2034, 7, 1, 23))])
    build(reference_year) = _isp2024_generator_inflow(
        problems,
        ParseISP.ParseISPtimeStatic(),
        inputs;
        reference_year,
    )
    # Snowy takes the reference year's table: 0.002 GW × 0.75 dam share × 1000 for one unit.
    # Reference year 2015 reads the trace's 2006-07 dry year, FY2029-30.
    dry = build(2015)
    @test dry[dry.id_gen .== 1, :value] ≈ [1.5]
    @test dry[dry.id_gen .== 2, :value] ≈ [7.0 / 0.7 * 0.4]
    # 2010-11 is FY2030-31 in Table 1.
    wet = build(2011)
    @test wet[wet.id_gen .== 1, :value] ≈ [2.25]
    @test wet[wet.id_gen .== 2, :value] ≈ [8.0 / 0.8 * 0.4]
    # Reference year 4006 reads the trace as dated; a window after the last row keeps it.
    rolling = build(4006)
    @test rolling[rolling.id_gen .== 1, :value] ≈ [3.0]
    @test rolling[rolling.id_gen .== 2, :value] == [9.0]
    # Tumut 3 takes the same Snowy table through its linked generator.
    storage = _isp2024_ess_inflow(
        problems,
        ParseISP.ParseISPtimeStatic(),
        inputs;
        reference_year = 2015,
    )
    @test storage.value ≈ [1.5]
    # Inputs loaded without a reference year cannot serve it.
    @test_throws ArgumentError build(2012)
    @test_throws ArgumentError _isp2024_generator_inflow(
        problems,
        ParseISP.ParseISPtimeStatic(),
        merge(inputs, (library = nothing,));
        reference_year = 2011,
    )
end

@testset "2024 ISP annual limits keep AEMO's value in their own year and move to a target year's factor" begin
    annual = ParseISP._empty_hydro_annual_limits()
    # FY2029-30 and FY2043-44 hold the dry year. AEMO's `MaxEnergyYear` limit holds the factor
    # of the financial year after its own, so FY2029-30 holds -10% and FY2040-41 takes -20%.
    push!(annual, ("stub.csv", 2, 1, "HT Annual Storage Constraint", 2029, 90.0))
    push!(annual, ("stub.csv", 2, 1, "HT Annual Storage Constraint", 2043, 1.0))
    climate_scalars = _hydro_step_climate_scalars(
        "Tasmania",
        Dict(2029 => -0.3, 2030 => -0.1, 2040 => -0.4, 2041 => -0.2),
    )
    library = ParseISP._hydro_year_library(
        ParseISP._scale_hydro_climate(/, ISP24(), annual, climate_scalars),
        ISP24(),
    )
    limit(year) = only(
        ParseISP._reference_hydro_annual(
            ISP24(),
            library,
            _hydro_step_problems([(DateTime(year, 7, 1), DateTime(year + 1, 6, 30, 23))]),
            "2007 (Dry)";
            climate_scalars,
        ).annual_energy_gwh,
    )
    @test limit(2029) ≈ 90.0
    @test limit(2040) ≈ 80.0
end

@testset "2024 hydro inflow shares follow installed capacity and station units, not seasonal ratings or static n" begin
    # Current seasonal ratings: Bastyan 84 MW; Reece 120 MW per unit. Reece has two units in
    # `PROPERTIES_BY_STATION`, and a committed Reece would start at zero static units.
    for static_n in ([1, 2], [1, 0])
        ts = ParseISP.ParseISPtimeStatic()
        ts.gen = DataFrame(
            id_gen = [111, 222],
            name = ["Bastyan", "Reece"],
            fuel = "Water",
            capacity = [79.9, 115.6],
            pmax = [84.0, 120.0],
            n = static_n,
        )
        group = "MonthlyNaturalInflow_Anthony_Pieman_RefYear4006"
        # Installed powers: 79.9 MW and 2 x 115.6 MW. The inflow of 311.1 MW is synthetic.
        sources = (
            gen = _hydro_step_inflows(group, [Date(2025, 1, 1)], [311.1]),
            annual = ParseISP._empty_hydro_annual_limits(),
            snowy = Dict(4006 => _hydro_no_snowy()),
        )
        inputs = ParseISP._isp_bind_hydro_inflow_inputs(ISP24(), sources, ts)
        @test inputs.assets.total_capacity_mw ≈ [79.9, 231.2]
        problems = _hydro_step_problems([(DateTime(2025, 1, 1), DateTime(2025, 1, 1, 23))])
        rows = _isp2024_generator_inflow(problems, ts, inputs)
        @test rows.id_gen == [111, 222]
        @test rows.value ≈ [79.9, 115.6]
    end
end

@testset "negative inflow nets against its neighbours and conserves volume" begin
    net(values, weights) = ParseISP._hydro_net_negative_inflows!(copy(values), weights)
    volume(values, weights) = sum(values .* weights)

    @testset "a negative day widens one row each side and scales the positives" begin
        # The window holds 10 - 4 + 6 = 12 of 16 positive units, so positives scale by 0.75.
        @test net([10.0, -4.0, 6.0], [1, 1, 1]) == [7.5, 0.0, 4.5]
    end

    @testset "months of different lengths keep their volume" begin
        values = [5.0, -3.0, 2.0, 4.0]
        weights = [31, 28, 31, 30]
        netted = net(values, weights)
        @test all(>=(0), netted)
        @test volume(netted, weights) ≈ volume(values, weights)
        # The run balances within one row each side, so the fourth month is untouched.
        @test netted[4] == 4.0
    end

    @testset "a series without negative rows is unchanged" begin
        values = [1.0, 0.0, 3.0]
        @test net(values, [1, 1, 1]) == values
    end

    @testset "a series with a negative total volume is rejected" begin
        @test_throws ArgumentError net([-1.0, 0.5], [1, 1])
    end

    @testset "a daily table nets each group, weighting a gap row by the days it holds" begin
        inflows = DataFrame(
            source_file = fill("stub.csv", 6),
            source_row = [1, 2, 3, 1, 2, 3],
            scenario = fill(1, 6),
            inflow_group = ["a", "a", "a", "b", "b", "b"],
            # Group a skips 3 January, so 2 January holds for two days.
            date = DateTime.([
                Date(2030, 1, 1),
                Date(2030, 1, 2),
                Date(2030, 1, 4),
                Date(2030, 1, 1),
                Date(2030, 1, 2),
                Date(2030, 1, 3),
            ]),
            equivalent_mw = [10.0, -4.0, 6.0, 1.0, 2.0, 3.0],
        )
        ParseISP._hydro_net_negative_series!(inflows)
        # Volume 10 - 8 + 12 = 14 over 22 positive units.
        @test inflows.equivalent_mw[1:3] ≈ [10.0, 0.0, 6.0] .* [14 / 22, 1, 14 / 22]
        @test inflows.equivalent_mw[4:6] == [1.0, 2.0, 3.0]
    end
end
