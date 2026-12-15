using ParseISP
using Test
using Dates
using Aqua

function _write_test_csv(path, header, rows)
    open(path, "w") do io
        println(io, join(header, ","))
        for row in rows
            println(
                io,
                join((value === missing ? "" : string(value) for value in row), ","),
            )
        end
    end
end

# Read a workbook fixture the way the build does, limited to the sheets it has.
function _fixture_tables(path, specs)
    sheets = ParseISP.XLSX.openxlsx(ParseISP.XLSX.sheetnames, path)
    return ParseISP.read_xlsx_sources(
        path,
        [spec for spec in specs if spec.worksheet in sheets];
        tables = :all,
    )
end

_isp2026_test_sources(path) = ParseISP.ISP2026InputsWorkbook(
    _fixture_tables(
        path,
        [
            spec for
            spec in ParseISP.source_specs(2026) if spec isa ParseISP.XlsxSourceSpec &&
                spec.workbook == ParseISP._ISP26_INPUTS_WORKBOOK
        ],
    ),
)

_isp2026_test_core(root, scenario_id) = ParseISP.ISP2026CoreWorkbook(
    scenario_id,
    _fixture_tables(
        joinpath(root, ParseISP._isp2026_core_workbook_name(scenario_id)),
        ParseISP._isp2026_core_workbook_specs(scenario_id),
    ),
)

_isp2026_test_sensitivity(root, sensitivity) = ParseISP.ISP2026SensitivityWorkbook(
    sensitivity,
    _fixture_tables(
        joinpath(root, ParseISP._isp2026_sensitivity_workbook_name(sensitivity)),
        ParseISP._isp2026_sensitivity_workbook_specs(sensitivity),
    ),
)

include(joinpath(@__DIR__, "..", "docs", "utils", "ParseISPDocUtils.jl"))
import .ParseISPDocUtils

test_files = (
    "test_static_id_registry.jl",
    "test_gas_2026.jl",
    "test_gas_schedule_2026.jl",
    "test_source_spec_metadata.jl",
    "test_outlook_parquet.jl",
    "test_reftrace.jl",
    "test_trace_parquet.jl",
    "test_source_manifests.jl",
    "test_zip_extraction.jl",
    "test_report_downloader_2024.jl",
    "test_trace_downloader_2024.jl",
    "test_trace_downloader_2026.jl",
    "test_source_downloader_2024.jl",
    "test_input_preparation_2026.jl",
    "test_buildout_defaults_documentation_2024.jl",
    "test_network_readers_2026.jl",
    "test_bus_2026.jl",
    "test_line_2026.jl",
    "test_plexos_line_dating.jl",
    "test_line_2024.jl",
    "test_demand_output_2024.jl",
    "test_demand_output_2026.jl",
    "test_der_output_2026.jl",
    "test_evvpp_2026.jl",
    "test_dsp_schedule.jl",
    "test_ev_readers_2026.jl",
    "test_generation_readers_2026.jl",
    "test_reliability_readers_2026.jl",
    "test_storage_readers_2026.jl",
    "test_ess_vpp_cer_row_contract.jl",
    "test_utility_storage_source_2024.jl",
    "test_utility_storage_2026.jl",
    "test_ess_2026.jl",
    "test_ess_2024.jl",
    "test_demand_readers_2026.jl",
    "test_data_centre_2026.jl",
    "test_hydrogen_2026.jl",
    "test_hydro_readers_2026.jl",
    "test_hydro_schedule_2026.jl",
    "test_hydro_step_schedule.jl",
    "test_solar_trace_readers_2026.jl",
    "test_wind_trace_readers_2026.jl",
    "test_model_trace_readers_2026.jl",
    "test_outlook_readers_2026.jl",
    "test_generator_2026.jl",
    "test_generator_odp_2024.jl",
    "test_generator_odp_2026.jl",
    "test_generator_builder_2026.jl",
    "test_native_halfhour_time.jl",
    "test_native_halfhour_demand.jl",
    "test_native_halfhour_vre.jl",
    "test_native_halfhour_ev.jl",
    "test_output_pipeline.jl",
    "test_capacity_state.jl",
    "test_output_writing.jl",
    "test_generator_builder_2024.jl",
    "test_generator_equivalence_inputs.jl",
    "test_time_contract_2026.jl",
    "test_merge_rez.jl",
)

@testset verbose=true showtiming=true "ParseISP.jl" begin
    @testset verbose=true showtiming=true "Tests" begin
        for file in test_files
            @testset "$file" begin
                println("TEST_FILE ", file)
                flush(stdout)
                include(file)
            end
        end
    end

    @testset verbose=true showtiming=true "Aqua" begin
        Aqua.test_unbound_args(ParseISP)
        Aqua.test_undefined_exports(ParseISP)
        Aqua.test_ambiguities(ParseISP)
        Aqua.test_stale_deps(ParseISP)
        Aqua.test_deps_compat(ParseISP)
    end
end
