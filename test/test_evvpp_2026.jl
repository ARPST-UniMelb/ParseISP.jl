using DataFrames
using Dates
using XLSX
using Test

function _write_reference_node_workbook(path, first_row, labels)
    XLSX.openxlsx(path, mode = "w") do workbook
        sheet = XLSX.addsheet!(workbook, "Network representation")
        sheet[first_row-2, 2] = "Regional reference nodes"
        for (column, value) in enumerate(["NEM region", "ISP sub-region", "Reference node"])
            sheet[first_row, column+1] = value
        end
        for (row, (region, label)) in enumerate(labels),
            (column, value) in enumerate([region, label, "Node"])

            sheet[first_row+row, column+1] = value
        end
        sheet[first_row+length(labels)+1, 2] = "Note"
    end
    return path
end

_reference_node_workbook(type, path, edition) = type(
    ParseISP.read_xlsx_sources(
        path,
        [ParseISP.source_spec(:network_representation_regional_reference_nodes, edition)];
        tables = :all,
    ),
)

@testset "Regional reference-node Buses" begin
    mktempdir() do directory
        labels_2026 = [
            "Queensland" => "Southern Queensland (SQ)",
            "New South Wales" => "Sydney, Newcastle, Wollongong (SNW)",
            "Victoria" => "Greater Melbourne and Geelong (MEL)",
            "South Australia" => "Central South Australia (CSA)",
            "Tasmania" => "Tasmania (TAS)",
        ]
        workbook = _reference_node_workbook(
            ParseISP.ISP2026InputsWorkbook,
            _write_reference_node_workbook(
                joinpath(directory, "2026.xlsx"),
                57,
                labels_2026,
            ),
            2026,
        )
        rows = ParseISP.mark_reference_buses!(
            ParseISP._isp2026_static_bus_rows(),
            workbook,
            2026,
        )
        @test Set(rows.name[rows.ref]) == Set(["SQ", "SNW", "MEL", "CSA", "TAS"])
        @test allunique(rows.id_area[rows.ref]) && count(rows.ref) == 5
        allocations = ParseISP.reference_bus_allocations(rows)
        @test Dict(zip(allocations.region, allocations.subregion)) == Dict(
            "QLD" => "SQ",
            "NSW" => "SNW",
            "VIC" => "MEL",
            "SA" => "CSA",
            "TAS" => "TAS",
        )

        labels_2024 = [
            "Queensland" => "South Queensland (SQ)",
            "New South Walks" => "Sydney, New Castle, Wollongong (SNW)",
            "Victoria" => "Victoria (VIC)",
            "South Australia" => "Central South Australia (CSA)",
            "Tasmania" => "Tasmania (TAS)",
        ]
        workbook = _reference_node_workbook(
            ParseISP.ISP2024InputsWorkbook,
            _write_reference_node_workbook(
                joinpath(directory, "2024.xlsx"),
                53,
                labels_2024,
            ),
            2024,
        )
        rows = ParseISP.mark_reference_buses!(
            ParseISP._build_isp2024_bus_rows(),
            workbook,
            2024,
        )
        @test Set(rows.name[rows.ref]) == Set(["SQ", "SNW", "VIC", "CSA", "TAS"])
        @test allunique(rows.id_area[rows.ref]) && count(rows.ref) == 5

        unknown = _reference_node_workbook(
            ParseISP.ISP2026InputsWorkbook,
            _write_reference_node_workbook(
                joinpath(directory, "unknown.xlsx"),
                57,
                ["Queensland" => "Nowhere (XX)"],
            ),
            2026,
        )
        @test_throws ArgumentError ParseISP.mark_reference_buses!(
            ParseISP._isp2026_static_bus_rows(),
            unknown,
            2026,
        )
    end
    @test !any(ParseISP._isp2024_demand_static_rows().icl)
end

const _EVVPP_TEST_SHARES = Dict("CSA" => 0.5, "NSA" => 0.3, "SESA" => 0.2)

function _evvpp_test_inputs(financial_years)
    shares = Dict(
        (2, subregion, fy) => share for (subregion, share) in _EVVPP_TEST_SHARES for
        fy in financial_years
    )
    state = Dict(subregion => "SA" for subregion in keys(_EVVPP_TEST_SHARES))
    return (; shares, state, ref_by_region = Dict("SA" => "CSA"))
end

_halfhour_profile_row(subregion, values; date) = merge(
    (
        source_file = "$(subregion).csv",
        source_row = 2,
        scenario = 2,
        subregion = subregion,
        reference_year = 2017,
        poe = 10,
        date = date,
    ),
    NamedTuple{ParseISP._NORMALIZED_HALF_HOUR_COLUMNS}(Tuple(Float64.(values))),
)

@testset "2026 ISP demand, EVVPP, and ICL profiles" begin
    date = Date(2030, 1, 15)
    hours = ParseISP._NORMALIZED_HALF_HOUR_COLUMNS
    modelling = DataFrame([
        _halfhour_profile_row(subregion, 1000.0 * index .+ (1:48); date) for
        (index, subregion) in enumerate(sort!(collect(keys(_EVVPP_TEST_SHARES))))
    ])
    trace_columns = Symbol.(ParseISP._TRACE_PARQUET_COLUMNS[4:end])
    regional = DataFrame(
        scenario_id = [2, 2],
        subregion = ["SA", "SA"],
        component = ["EVVPP", "ICL"],
        Year = [2030, 2030],
        Month = [1, 1],
        Day = [15, 15],
    )
    for (hour, column) in enumerate(trace_columns)
        regional[!, column] = [10.0 * hour, 3.0 - hour / 10]
    end
    split = ParseISP._isp2026_split_demand_components(
        modelling,
        regional,
        _evvpp_test_inputs([2029]),
    )
    evvpp = [regional[1, column] for column in trace_columns]
    icl = [regional[2, column] for column in trace_columns]
    total = zeros(48)
    regional_demand = zeros(48)
    regional_modelling = zeros(48)
    for (index, row) in enumerate(eachrow(modelling))
        load = [split.evvpp[index, column] for column in hours]
        demand = [split.demand[index, column] for column in hours]
        @test load ≈ _EVVPP_TEST_SHARES[row.subregion] .* evvpp
        @test demand .+ load ≈ [row[column] for column in hours]
        total .+= load
        regional_demand .+= demand
        regional_modelling .+= [row[column] for column in hours]
    end
    @test total ≈ evvpp
    # ICL sits only on the reference-node subregion, so `Demand_load + Demand_icl` summed
    # over the region is `OPSO_PVLITE = OPSO_MODELLING_PVLITE - EVVPP + ICL`.
    @test split.icl.subregion == ["CSA"]
    @test [split.icl[1, column] for column in hours] ≈ icl
    @test regional_demand ≈ regional_modelling .- evvpp
end

@testset "2026 ISP EVVPP energy" begin
    mktempdir() do directory
        path = joinpath(directory, "ev.xlsx")
        types = sort!(collect(keys(ParseISP.EV_VEHICLE_CATEGORY_BY_TYPE)))
        XLSX.openxlsx(path, mode = "w") do workbook
            sheet = XLSX.addsheet!(workbook, "BEV_PHEV_Consumption (GWh)")
            sheet[5, 2] = "Step Change"
            sheet[6, 2] = "South Australia"
            for (column, value) in enumerate(["Vehicle Type", "2029-30", "2030-31"])
                sheet[7, column+1] = value
            end
            for (row, vehicle_type) in enumerate(types)
                for (column, value) in enumerate([vehicle_type, Float64(row), 2.0 * row])
                    sheet[7+row, column+1] = value
                end
            end
        end
        ev = ParseISP.ISP2026EVWorkbook(
            ParseISP.read_xlsx_sources(
                path,
                [ParseISP.source_spec(:isp2026_ev_consumption_gwh, 2026)];
                tables = :all,
            ),
        )
        scenario = ParseISP.ISP26_EV_SCENARIO_ID_BY_NAME["Step Change"]
        dynamic = Dict("Buses and Trucks" => 0.1, "Commercial" => 0.2, "Residential" => 0.3)
        shares = DataFrame([
            (
                scenario = scenario,
                state = "SA",
                category = category,
                charging_profile = profile,
                financial_year = fy,
                share = profile == "TOU Dynamic Charging" ? share : 0.9,
                source_row = 1,
            ) for (category, share) in dynamic for fy in (2029, 2030) for
            profile in ("TOU Dynamic Charging", "Unscheduled Charging")
        ])
        energy = ParseISP._isp2026_evvpp_regional_energy(ev, shares)
        expected(scale) = sum(
            scale * row * dynamic[ParseISP.EV_VEHICLE_CATEGORY_BY_TYPE[type]] for
            (row, type) in enumerate(types)
        )
        @test energy[(scenario, "SA", 2029)] ≈ expected(1.0)
        @test energy[(scenario, "SA", 2030)] ≈ expected(2.0)
    end
end

@testset "2026 ISP EVVPP charging limit" begin
    mktempdir() do root
        mkpath(joinpath(root, "Traces"))
        dates = Date(2029, 6, 29):Day(1):Date(2029, 7, 2)
        header = ["Year", "Month", "Day", ParseISP._TRACE_PARQUET_COLUMNS[4:end]...]
        # SA EVVPP peaks: POE10 100 (FY2028) and 150 (FY2029); POE50 120 and 140.
        peaks = Dict(10 => (100.0, 150.0), 50 => (120.0, 140.0))
        for region in ("NSW", "QLD", "SA", "TAS", "VIC"),
            poe in (10, 50),
            component in ("EVVPP", "ICL")

            rows = map(dates) do date
                peak = date < Date(2029, 7, 1) ? peaks[poe][1] : peaks[poe][2]
                value(hour) =
                    component == "EVVPP" &&
                    region == "SA" &&
                    hour == 20 &&
                    day(date) in (30, 1) ? peak : 1.0
                [year(date), month(date), day(date), (value(hour) for hour = 1:48)...]
            end
            _write_test_csv(
                joinpath(
                    root,
                    "Traces",
                    "$(region)_RefYear_2017_STEP_CHANGE_POE$(poe)_$(component).csv",
                ),
                header,
                rows,
            )
        end
        evvpp = _evvpp_test_inputs([2028, 2029])
        lmax = ParseISP._isp2026_evvpp_lmax(root, [2], 2017, [2028, 2029], evvpp)
        @test lmax[(2, "CSA", 2028)] ≈ 0.5 * 120.0
        @test lmax[(2, "CSA", 2029)] ≈ 0.5 * 150.0
        @test lmax[(2, "SESA", 2029)] ≈ 0.2 * 150.0
        for poe in (10, 50)
            table = ParseISP.read_isp2026_regional_demand_components(
                root,
                2;
                reference_year = 2017,
                poe,
            )
            for row in eachrow(table[table.component .== "EVVPP", :])
                fy = ParseISP.financial_year_start_year(Date(row.Year, row.Month, row.Day))
                for (subregion, share) in _EVVPP_TEST_SHARES
                    @test all(
                        share * row[Symbol(column)] <= lmax[(2, subregion, fy)] for
                        column in ParseISP._TRACE_PARQUET_COLUMNS[4:end]
                    )
                end
            end
        end
    end
end

_negative_demand_profiles(values_by_subregion; date = Date(2030, 1, 15)) = DataFrame([
    _halfhour_profile_row(subregion, values; date) for
    (subregion, values) in values_by_subregion
])

@testset "2026 ISP negative demand is re-allocated within its region" begin
    reallocate!(profiles) = ParseISP._isp2026_reallocate_negative_demand!(
        profiles;
        table = :dem_load,
        reference_year = 2017,
        poe = 10,
    )
    # The first half-hour of SESA is negative; the rest of SA and all of TAS are positive.
    sa = [
        "CSA" => [1000.0; fill(100.0, 47)],
        "NSA" => fill(200.0, 48),
        "SESA" => [-300.0; fill(50.0, 47)],
    ]
    profiles = _negative_demand_profiles([sa; "TAS" => fill(900.0, 48)])
    source = copy(profiles)
    summary = @test_logs (:info, r"re-allocated within region") reallocate!(profiles)
    column = first(ParseISP._NORMALIZED_HALF_HOUR_COLUMNS)
    # The 300 MW deficit scales CSA and NSA by 1 - 300 / 1200, keeping the SA total of 900 MW.
    @test profiles[!, column] == [750.0, 150.0, 0.0, 900.0]
    @test sum(profiles[1:3, column]) == sum(source[1:3, column])
    rest = collect(ParseISP._NORMALIZED_HALF_HOUR_COLUMNS[2:end])
    @test profiles[:, rest] == source[:, rest]
    @test summary == DataFrame(
        region = ["SA"],
        scenario = [2],
        half_hours = [1],
        mwh = [150.0],
        min_mw = [-300.0],
    )

    positive = _negative_demand_profiles([sa[1], sa[2], "SESA" => fill(50.0, 48)])
    unchanged = copy(positive)
    @test isempty(@test_logs reallocate!(positive))
    @test positive == unchanged

    @testset "a deficit that the region cannot absorb is rejected" begin
        @test_throws r"regional total" reallocate!(
            _negative_demand_profiles([
                "CSA" => fill(100.0, 48),
                "NSA" => fill(100.0, 48),
                "SESA" => fill(-300.0, 48),
            ]),
        )
        @test_throws r"regional total" reallocate!(
            _negative_demand_profiles(["TAS" => fill(-1.0, 48)]),
        )
    end

    @testset "a region with a missing subregion is rejected" begin
        @test_throws r"each subregion of SA" reallocate!(
            _negative_demand_profiles([
                "CSA" => fill(1000.0, 48),
                "SESA" => fill(-300.0, 48),
            ]),
        )
        withmissing = _negative_demand_profiles(sa)
        allowmissing!(withmissing, column)
        withmissing[2, column] = missing
        @test_throws r"missing" reallocate!(withmissing)
    end
end

@testset "2026 ISP POE90 demand tables" begin
    tables = [
        :gen_pmax,
        :dem_load,
        :dem_load_modelling,
        :dem_icl,
        :evvpp_load,
        :evvpp_energy,
        :evvpp_lmax,
    ]
    only_poe90 =
        @test_logs (:warn, r"not supported for POE90") ParseISP._isp_request_tables(
            Val(2026),
            tables,
            [90],
        )
    @test only_poe90 == [:gen_pmax, :dem_load_modelling]
    @test ParseISP._isp_request_tables(Val(2026), tables, [10, 50]) == tables
    @test ParseISP._isp_poe_tables(Val(2026), 90, tables) ==
          [:gen_pmax, :dem_load_modelling, :evvpp_energy, :evvpp_lmax]
    @test ParseISP._isp_request_tables(Val(2024), tables, [10]) == [:gen_pmax, :dem_load]
    @test ParseISP._output_filename(:evvpp_load, 50) == "EVVPP_load_poe50_sched"
    @test ParseISP._output_filename(:dem_icl, 50) == "Demand_icl_poe50_sched"
    @test ParseISP._output_filename(:dem_load_modelling, 90) ==
          "Demand_load_modelling_poe90_sched"
    @test ParseISP._output_filename(:evvpp_lmax, 10) == "EVVPP_lmax_sched"
    @test !(:evvpp in ParseISP._isp_static_fields(Val(2024)))
end
