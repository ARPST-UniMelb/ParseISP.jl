using DataFrames
using Dates
using Test

const _TRACE_HALFHOUR_HEADER = vcat(["Year", "Month", "Day"], lpad.(string.(1:48), 2, '0'))

function _trace_scenario_dir(root, scenario_label, family)
    dir = joinpath(root, "2026 ISP Model", "2026 ISP $(scenario_label)", "Traces", family)
    mkpath(dir)
    return dir
end

function _halfhour_row(year, month, day; base = 1.0, missing_at = nothing)
    values = Any[year, month, day]
    for i = 1:48
        value = base + i
        missing_at !== nothing && missing_at == i && (value = missing)
        push!(values, value)
    end
    return values
end

_halfhour_rows(dstart::Date, dend::Date; base = 1.0) = [
    _halfhour_row(year(date), month(date), day(date); base = base) for
    date = dstart:Day(1):dend
]

@testset "2026 ISP model-side trace readers" begin
    mktempdir() do root
        dir = _trace_scenario_dir(root, "Slower Growth", "demand")
        _write_test_csv(
            joinpath(
                dir,
                "CNSW_RefYear_5000_SLOWER_GROWTH_POE10_OPSO_MODELLING_PVLITE.csv",
            ),
            _TRACE_HALFHOUR_HEADER,
            [_halfhour_row(2026, 7, 1), _halfhour_row(2026, 7, 2; missing_at = 5)],
        )
        _write_test_csv(
            joinpath(dir, "MEL_RefYear_5000_SLOWER_GROWTH_POE50_OPSO_MODELLING_PVLITE.csv"),
            _TRACE_HALFHOUR_HEADER,
            [_halfhour_row(2026, 7, 1)],
        )

        table = ParseISP.read_isp2026_operational_demand_traces(root, 1)
        @test Set(table.subregion) == Set(["CNSW", "MEL"])
        @test Set(table.poe) == Set([10, 50])
        @test all(==("Slower Growth"), table.scenario)
        @test ismissing(table[table.Day .== 2, Symbol("05")][1])

        normalized = ParseISP._normalize_halfhour_profiles(table)
        @test normalized.scenario == [1, 1, 1]
        @test normalized.date == [Date(2026, 7, 1), Date(2026, 7, 2), Date(2026, 7, 1)]
        @test normalized.hh01[1] == 2.0
        @test ismissing(normalized.hh05[2])
    end

    mktempdir() do root
        dir = joinpath(root, "Traces", "demand_CNSW_Slower Growth")
        mkpath(dir)
        _write_test_csv(
            joinpath(
                dir,
                "NSW_CNSW_RefYear_2017_SLOWER_GROWTH_POE10_OPSO_MODELLING_PVLITE.csv",
            ),
            _TRACE_HALFHOUR_HEADER,
            [_halfhour_row(2030, 1, 1)],
        )
        _write_test_csv(
            joinpath(
                dir,
                "NSW_CNSW_RefYear_2018_SLOWER_GROWTH_POE10_OPSO_MODELLING_PVLITE.csv",
            ),
            _TRACE_HALFHOUR_HEADER,
            [_halfhour_row(2030, 1, 1; base = 50.0)],
        )
        _write_test_csv(
            joinpath(dir, "NSW_CNSW_Area1_RefYear_2017_SLOWER_GROWTH_POE10_PV_TOT.csv"),
            _TRACE_HALFHOUR_HEADER,
            [_halfhour_row(2030, 1, 1; base = 100.0)],
        )

        demand =
            ParseISP.read_isp2026_operational_demand_traces(root, 1; reference_year = 2017)
        @test demand.subregion == ["CNSW"]
        @test demand.reference_year == [2017]

        rooftop = ParseISP.read_isp2026_distributed_pv_demand_traces(
            root,
            1;
            reference_year = 2017,
        )
        @test rooftop.subregion == ["CNSW"]
        @test rooftop.reference_year == [2017]
        @test rooftop.area == ["Area1"]
    end

    mktempdir() do root
        dir = joinpath(root, "Traces", "demand_CNSW_Slower Growth")
        mkpath(dir)
        demand_path = joinpath(
            dir,
            "NSW_CNSW_RefYear_2017_SLOWER_GROWTH_POE10_OPSO_MODELLING_PVLITE.csv",
        )
        _write_test_csv(
            demand_path,
            _TRACE_HALFHOUR_HEADER,
            _halfhour_rows(Date(2025, 7, 1), Date(2028, 12, 31)),
        )
        _write_test_csv(
            joinpath(
                dir,
                "NSW_CNSW_RefYear_2017_SLOWER_GROWTH_POE50_OPSO_MODELLING_PVLITE.csv",
            ),
            ["invalid"],
            [(1,)],
        )
        _write_test_csv(
            joinpath(
                dir,
                "NSW_CNSW_RefYear_2018_SLOWER_GROWTH_POE10_OPSO_MODELLING_PVLITE.csv",
            ),
            ["invalid"],
            [(1,)],
        )
        other_scenario = joinpath(root, "Traces", "demand_CNSW_Step Change")
        mkpath(other_scenario)
        _write_test_csv(
            joinpath(
                other_scenario,
                "NSW_CNSW_RefYear_2017_STEP_CHANGE_POE10_OPSO_MODELLING_PVLITE.csv",
            ),
            ["invalid"],
            [(1,)],
        )

        demand = ParseISP.read_isp2026_operational_demand_traces(
            root,
            1;
            reference_year = 2017,
            poe = 10,
            target_years = [2026, 2028],
        )
        # The POE50, RefYear 2018, and Step Change files are unreadable, so reading
        # them would throw. 2027 is skipped between the two target years.
        @test nrow(demand) == 365 + 366
        @test first(demand.source_row) == 186
        @test last(demand.source_row) == 1281
    end

    mktempdir() do root
        dir = joinpath(root, "Traces", "demand_CNSW_Slower Growth")
        mkpath(dir)
        for area = 1:2
            _write_test_csv(
                joinpath(
                    dir,
                    "NSW_CNSW_Area$(area)_RefYear_2017_SLOWER_GROWTH_POE10_PV_TOT.csv",
                ),
                _TRACE_HALFHOUR_HEADER,
                _halfhour_rows(Date(2025, 7, 1), Date(2028, 12, 31); base = 100.0 * area),
            )
        end
        _write_test_csv(
            joinpath(dir, "NSW_CNSW_Area1_RefYear_2017_SLOWER_GROWTH_POE50_PV_TOT.csv"),
            ["invalid"],
            [(1,)],
        )

        rooftop = ParseISP.read_isp2026_distributed_pv_demand_traces(
            root,
            1;
            reference_year = 2017,
            poe = 10,
            target_years = [2026, 2028],
        )
        @test nrow(rooftop) == 2 * (365 + 366)
        @test Set(rooftop.area) == Set(["Area1", "Area2"])

        normalized = ParseISP.normalize_isp2026_distributed_pv_demand_profiles(rooftop)
        @test nrow(normalized) == 365 + 366
        @test all(==("ALL"), normalized.area)
        @test all(==(302.0), normalized.hh01)
    end

    mktempdir() do root
        dir = _trace_scenario_dir(root, "Slower Growth", "dnsp")
        _write_test_csv(
            joinpath(dir, "MEL_CP_JEN_PAL_UE_RefYear_5000_PROGRESSIVE_CHANGE_LV_C1.csv"),
            _TRACE_HALFHOUR_HEADER,
            [_halfhour_row(2026, 7, 1)],
        )
        _write_test_csv(
            joinpath(dir, "CNSW_ESS_RefYear_5000_PROGRESSIVE_CHANGE_LV_CER_LIMIT.csv"),
            _TRACE_HALFHOUR_HEADER,
            [_halfhour_row(2026, 7, 1)],
        )

        table = ParseISP.read_isp2026_dnsp_cer_traces(root, 1)
        @test Set(table.dnsp_token) == Set(["CP_JEN_PAL_UE", "ESS"])
        @test Set(table.trace_class) == Set(["C1", "CER_LIMIT"])
        # The filename's own legacy scenario token ("PROGRESSIVE_CHANGE") does not match the
        # folder's real 2026 scenario; the reader must not surface it as `scenario`.
        @test all(==("Slower Growth"), table.scenario)
    end

    mktempdir() do root
        dir = _trace_scenario_dir(root, "Slower Growth", "gas")
        _write_test_csv(
            joinpath(dir, "GPG_Limit_Slow_Growth_S__Colongra_GPG_Limit_TJ_5000_POE10.csv"),
            ["Year", "Month", "Day", "Value"],
            [(2026, 7, 1, 40.34), (2026, 7, 2, missing)],
        )
        _write_test_csv(
            joinpath(
                dir,
                "GPG_Limit_Slow_Growth_S__Kurri Kurri_GPG_Limit_TJ_5000_POE10.csv",
            ),
            ["Year", "Month", "Day", "Value"],
            [(2026, 7, 1, -1.5)],
        )

        table = ParseISP.read_isp2026_gas_limit_traces(root, 1)
        @test Set(table.gas_region) == Set(["Colongra", "Kurri Kurri"])
        @test all(==("TJ"), table.source_unit)
        @test ismissing(table.Value[table.Day .== 2][1])
        @test any(==(-1.5), table.Value)
    end

    mktempdir() do root
        dir = _trace_scenario_dir(root, "Slower Growth", "load_subtractor")
        _write_test_csv(
            joinpath(dir, "LS_NSW_Solar_SLOWER_GROWTH_RefYear5000.csv"),
            _TRACE_HALFHOUR_HEADER,
            [_halfhour_row(2026, 7, 1)],
        )
        _write_test_csv(
            joinpath(dir, "LS_QLD_Wind_SLOWER_GROWTH_RefYear5000.csv"),
            _TRACE_HALFHOUR_HEADER,
            [_halfhour_row(2026, 7, 1)],
        )

        table = ParseISP.read_isp2026_load_subtractor_traces(root, 1)
        @test Set(table.region) == Set(["NSW", "QLD"])
        @test Set(table.technology) == Set(["Solar", "Wind"])
    end

    mktempdir() do root
        dir = _trace_scenario_dir(root, "Slower Growth", "rooftop PV")
        _write_test_csv(
            joinpath(dir, "CNSW_Area1_RefYear_5000_SLOWER_GROWTH_POE10_PV_TOT.csv"),
            _TRACE_HALFHOUR_HEADER,
            [_halfhour_row(2026, 7, 1)],
        )
        _write_test_csv(
            joinpath(dir, "MEL_Area1_RefYear_5000_SLOWER_GROWTH_POE10_PV_TOT.csv"),
            _TRACE_HALFHOUR_HEADER,
            [_halfhour_row(2026, 7, 1; base = 100.0)],
        )
        _write_test_csv(
            joinpath(dir, "MEL_Area2_RefYear_5000_SLOWER_GROWTH_POE10_PV_TOT.csv"),
            _TRACE_HALFHOUR_HEADER,
            [_halfhour_row(2026, 7, 1)],
        )

        table = ParseISP.read_isp2026_distributed_pv_demand_traces(root, 1)

        normalized = ParseISP.normalize_isp2026_distributed_pv_demand_profiles(table)
        @test normalized.area == ["Area1", "ALL"]
        @test normalized.subregion == ["CNSW", "MEL"]
        @test normalized.hh48 == [49.0, 197.0]
    end

    # A day where only one of MEL's two rooftop areas has a row must fail rather than sum a
    # partial subregion.
    mktempdir() do root
        dir = _trace_scenario_dir(root, "Slower Growth", "rooftop PV")
        _write_test_csv(
            joinpath(dir, "MEL_Area1_RefYear_5000_SLOWER_GROWTH_POE10_PV_TOT.csv"),
            _TRACE_HALFHOUR_HEADER,
            [_halfhour_row(2026, 7, 1), _halfhour_row(2026, 7, 2)],
        )
        _write_test_csv(
            joinpath(dir, "MEL_Area2_RefYear_5000_SLOWER_GROWTH_POE10_PV_TOT.csv"),
            _TRACE_HALFHOUR_HEADER,
            [_halfhour_row(2026, 7, 1)],
        )
        @test_throws ArgumentError ParseISP.normalize_isp2026_distributed_pv_demand_profiles(
            ParseISP.read_isp2026_distributed_pv_demand_traces(root, 1),
        )
    end
end

@testset "2026 ISP Timeslice trace normalization" begin
    good = DataFrame(
        DATETIME = [
            "30/6/2021",
            "30/6/2021",
            "1/11/2025",
            "1/11/2025",
            "1/11/2025",
            "1/11/2025",
            "6/1/2026",
            "6/1/2026",
            "7/1/2026",
            "7/1/2026",
            "8/1/2026",
            "8/1/2026",
            "8/1/2026",
            "8/1/2026",
        ],
        NAME = [
            "SA Winter",
            "VIC Winter",
            "SA Winter",
            "SA Typical Summer",
            "VIC Winter",
            "VIC Typical Summer",
            "SA Hot Day",
            "SA Typical Summer",
            "VIC Hot Day",
            "VIC Typical Summer",
            "SA Hot Day",
            "SA Typical Summer",
            "VIC Hot Day",
            "VIC Typical Summer",
        ],
        # As in the released traces, each transition pairs a -1 activation with a
        # 0 deactivation of the state it replaces.
        TIMESLICE = [-1, -1, 0, -1, 0, -1, -1, 0, -1, 0, 0, -1, 0, -1],
    )
    norm = ParseISP.normalize_timeslice_trace(good)
    # Every region already `:winter` on the trace's first date: no row emitted.
    @test isempty(norm[norm.date .== DateTime(2021, 6, 30), :])
    @test Dict((r.date, r.nem_region) => r.state for r in eachrow(norm)) == Dict(
        (DateTime(2025, 11, 1), "SA") => :summer,
        (DateTime(2025, 11, 1), "VIC") => :summer,
        (DateTime(2026, 1, 6), "SA") => :peak,
        (DateTime(2026, 1, 7), "VIC") => :peak,
        (DateTime(2026, 1, 8), "SA") => :summer,
        (DateTime(2026, 1, 8), "VIC") => :summer,
    )

    input_root = get(
        ENV,
        "PARSEISP_2026_INPUT_ROOT",
        joinpath(@__DIR__, "..", "data", "ISP26", "pisp-downloads"),
    )
    timeslice_path =
        ParseISP.source_path(input_root, ParseISP.source_spec(:timeslice_trace, 2026))
    if ParseISP._source_trace_present(timeslice_path)
        raw = ParseISP.read_timeslice_trace(input_root, 2026)
        @test Set(string.(names(raw))) == Set(["DATETIME", "NAME", "TIMESLICE"])
        real_norm = ParseISP.normalize_timeslice_trace(raw)
        @test Set(real_norm.state) ⊆ Set([:peak, :summer, :winter])
        @test issorted(real_norm.date)
    end
end
