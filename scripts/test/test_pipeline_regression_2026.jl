module ReleasedSourceAuditTests
using Test
include(joinpath(@__DIR__, "..", "audit_pipeline_regression_2026.jl"))

@testset "Released-source audit controls and hourly rate comparison" begin
    options = parse_cli_args(["--format", "arrow", "--features", "true"])
    @test options.format == :arrow
    @test options.features
    @test_throws ErrorException parse_cli_args(["--format", "invalid"])

    ts = ParseISP.ParseISPtimeStatic()
    ts.dem = DataFrame(id_dem = [1], load_ = [0.0])
    ts.der = DataFrame(id_der = [25], tech = ["EV"])
    ts.gen = DataFrame(
        id_gen = [1],
        fuel_backup = [String[]],
        n = [1],
        capacity = [100.0],
        pmax = [100.0],
    )
    halfhour = ParseISP.ParseISPtimeVarying()
    hourly = ParseISP.ParseISPtimeVarying()
    start = DateTime(2030, 6, 30)
    halfhour.dem_load = DataFrame(
        id = [1, 2],
        id_dem = [1, 1],
        scenario = [1, 1],
        date = [start, start + Minute(30)],
        value = [10.0, 30.0],
    )
    hourly.dem_load =
        DataFrame(id = [1], id_dem = [1], scenario = [1], date = [start], value = [20.0])
    for (field, source, expected) in
        ((:gen_pmax, [10.0, 30.0], 20.0), (:gen_inflow, [-6.0, 10.0], 2.0))
        setfield!(
            halfhour,
            field,
            DataFrame(
                id = [1, 2],
                id_gen = [1, 1],
                scenario = [1, 1],
                date = [start, start + Minute(30)],
                value = source,
            ),
        )
        setfield!(
            hourly,
            field,
            DataFrame(
                id = [1],
                id_gen = [1],
                scenario = [1],
                date = [start],
                value = [expected],
            ),
        )
    end
    for varying in (halfhour, hourly)
        varying.data_centre_energy = DataFrame(
            id = [1],
            id_area = [2],
            scenario = [1],
            date = [start],
            value = [3.0],
        )
    end
    ts.gas_offtake = DataFrame(id_goft = [1], name = ["Synthetic"], id_gen = [1])
    for varying in (halfhour, hourly)
        varying.gas_offtake_limit = DataFrame(
            id = [1],
            id_goft = [1],
            scenario = [1],
            date = [start],
            value = [8.0],
        )
    end
    ts.gas_pipeline = DataFrame(
        id_gpip = [1],
        id_area = [[6, 1]],
        area_name = [["Northern Territory", "Queensland"]],
        id_area_from = [6],
        id_area_to = [1],
    )
    ts.line = DataFrame(
        id_lin = [1, 2],
        fwcap = [100.0, 200.0],
        rvcap = [100.0, 200.0],
        n_tl = Union{Missing,Int}[2, missing],
        n_cir = Union{Missing,Int}[1, missing],
    )
    ts.electrolyser = DataFrame(id_ely = [1])
    for varying in (halfhour, hourly)
        varying.line_n_tl =
            DataFrame(id = [1], id_lin = [1], scenario = [1], date = [start], value = [3])
        varying.line_n_cir =
            DataFrame(id = [1], id_lin = [1], scenario = [1], date = [start], value = [2])
        varying.dem_furnace =
            DataFrame(id = [1], id_dem = [1], scenario = [1], date = [start], value = [4.0])
        varying.electrolyser_lmax =
            DataFrame(id = [1], id_ely = [1], scenario = [1], date = [start], value = [5.0])
        varying.electrolyser_load =
            DataFrame(id = [1], id_ely = [1], scenario = [1], date = [start], value = [1.5])
        varying.electrolyser_energy = DataFrame(
            id = [1],
            id_hdem = [1],
            scenario = [1],
            date = [start],
            value = [6.0],
        )
    end
    annual = (ts = ts, tv = halfhour)
    ranged = (ts = ts, tv = hourly)
    @test compare_hourly_range(annual, ranged) === nothing
    halfhour.der_pred = DataFrame(
        id = [1, 2],
        id_der = [25, 25],
        scenario = [1, 1],
        date = [start, start + Minute(30)],
        value = [10.038, 10.039],
    )
    hourly.der_pred =
        DataFrame(id = [1], id_der = [25], scenario = [1], date = [start], value = [10.039])
    @test compare_hourly_range(annual, ranged) === nothing
    hourly.der_pred.value[1] = 10.041
    @test_throws ErrorException compare_hourly_range(annual, ranged)
    hourly.der_pred.value[1] = 10.039
    hourly.data_centre_energy.value[1] = 4.0
    @test_throws ErrorException compare_hourly_range(annual, ranged)
    hourly.data_centre_energy.value[1] = 3.0
    hourly.gas_offtake_limit.value[1] = 9.0
    @test_throws ErrorException compare_hourly_range(annual, ranged)
    hourly.gas_offtake_limit.value[1] = 8.0
    hourly.gen_inflow.value[1] = 16.0
    @test_throws ErrorException compare_hourly_range(annual, ranged)

    for format in (:csv, :arrow)
        mktempdir() do root
            ParseISP.write_time_data(
                ts,
                hourly;
                varying_path = "ODP/ref2017/schedule-fixture",
                output_root = root,
                poe = 10,
                write_csv = format == :csv,
                write_arrow = format == :arrow,
            )
            if format == :arrow
                mktempdir() do reference
                    ParseISP.write_time_data(
                        ts,
                        hourly;
                        varying_path = "ODP/ref2017/schedule-fixture",
                        output_root = reference,
                        poe = 10,
                        static_fields = [
                            :bus,
                            :dem,
                            :der,
                            :ess,
                            :evvpp,
                            :gen,
                            :line,
                            :electrolyser,
                        ],
                        write_csv = false,
                        write_arrow = true,
                    )
                    @test compare_reference_outputs(root, reference) === nothing
                    Arrow.write(joinpath(reference, "Bus.arrow"), DataFrame(id_bus = [99]))
                    @test_throws ErrorException compare_reference_outputs(root, reference)
                end
            end
            loaded = read_audit_output(root, "fixture"; format)
            for (expected, actual) in ((ts, loaded.ts), (hourly, loaded.tv))
                @test all(
                    isequal(getfield(actual, field), getfield(expected, field)) for
                    field in fieldnames(typeof(expected))
                )
            end
        end
    end
end
end
