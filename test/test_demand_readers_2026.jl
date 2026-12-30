using DataFrames
using XLSX
using Test

_demand_source_names(id) = getfield.(ParseISP.source_spec(id, 2026).columns, :name)

# Keep source-dimension fixtures grouped by the geography/scenario axes they cover.
#! format: off
const _DSP_TEST_REGIONS = ["NSW", "QLD", "SA", "TAS", "VIC"]
const _DSP_TEST_BANDS = [
    "\$300-\$500", "\$500-\$7500", "\$7500+",
    "Reliability Response", "Reliability Response in % of Peak Demand*",
]
const _DEMAND_TEST_SCENARIOS = ["Slower Growth", "Step Change", "Accelerated Transition"]
#! format: on

_dsp_end_year_label(name) = string(parse(Int, name[1:4]) + 1)

function write_demand_rows!(sheet, start_row, start_column, rows)
    for (row_offset, row) in enumerate(rows), (column_offset, value) in enumerate(row)
        sheet[start_row+row_offset-1, start_column+column_offset-1] =
            value === nothing ? missing : value
    end
end

function _dsp_season_rows(season, fy_names)
    rows = Any[]
    counter = 0
    for region in _DSP_TEST_REGIONS,
        band in _DSP_TEST_BANDS,
        scenario in _DEMAND_TEST_SCENARIOS

        counter += 1
        push!(
            rows,
            Any[region, band, scenario, season, (100.0+counter .+ eachindex(fy_names))...],
        )
    end
    return rows
end

function write_demand_workbook(path)
    dsp_fy_names = _demand_source_names(:dsp_assumptions)[5:end]

    dsp_header = ["Region", "Price band", "Scenario", "Season", dsp_fy_names...]
    dsp_repeated_header = [
        "Region",
        "Price band",
        "Scenario",
        "Season",
        _dsp_end_year_label.(dsp_fy_names)...,
    ]

    dsp_rows = Any[dsp_header]
    append!(dsp_rows, _dsp_season_rows("Summer", dsp_fy_names))
    append!(dsp_rows, [Any[nothing, nothing, nothing, nothing] for _ = 1:2])
    push!(dsp_rows, Any["Winter", nothing, nothing, nothing])
    push!(dsp_rows, Any[nothing, nothing, nothing, nothing])
    push!(dsp_rows, dsp_repeated_header)
    append!(dsp_rows, _dsp_season_rows("Winter", dsp_fy_names))

    XLSX.openxlsx(path, mode = "w") do workbook
        dsp_sheet = XLSX.addsheet!(workbook, "DSP")
        write_demand_rows!(dsp_sheet, 9, 2, dsp_rows)
    end
    return path
end

@testset "2026 ISP demand-side reader" begin
    mktempdir() do directory
        workbook = write_demand_workbook(joinpath(directory, "inputs.xlsm"))

        dsp_fy_names = _demand_source_names(:dsp_assumptions)[5:end]

        sources = _isp2026_test_sources(workbook)
        dsp = ParseISP.read_isp2026_dsp(sources)
        mw_bands = _DSP_TEST_BANDS[1:4]
        @test Set(dsp[!, "Price band"]) == Set(mw_bands)
        @test nrow(dsp) ==
              2 * length(_DSP_TEST_REGIONS) * 4 * length(_DEMAND_TEST_SCENARIOS)
        # The first VIC Winter row sits 80 workbook rows below its Summer row.
        vic = dsp[
            (dsp.Region .== "VIC") .& (dsp[
                !,
                "Price band",
            ] .== mw_bands[1]) .& (dsp.Scenario .== "Step Change"),
            :,
        ]
        @test vic.Season == ["Summer", "Winter"]
        @test vic.source_row[2] == vic.source_row[1] + 80
        @test vic.scenario_id == fill(ParseISP.isp2026_scenario_id("Step Change"), 2)
        # An unknown scenario ID or label must fail rather than map to another scenario.
        @test_throws ArgumentError ParseISP.isp2026_scenario_label(4)
        @test_throws ArgumentError ParseISP.isp2026_scenario_id("Progressive Change")
        @test vic[!, dsp_fy_names[1]] == [163.0, 163.0]
    end

    # A renamed DSP header or a Winter block labelled by financial year instead of end year
    # must fail rather than misread columns or years.
    mktempdir() do directory
        dsp_fy_names = _demand_source_names(:dsp_assumptions)[5:end]
        for (cell, value) in (("C9", "Band"), ("F89", dsp_fy_names[1]))
            workbook = write_demand_workbook(joinpath(directory, "DSP-$(cell).xlsm"))
            XLSX.openxlsx(workbook, mode = "rw") do book
                book["DSP"][cell] = value
            end
            @test_throws ArgumentError ParseISP.read_isp2026_dsp(
                _isp2026_test_sources(workbook),
            )
        end
    end
end
