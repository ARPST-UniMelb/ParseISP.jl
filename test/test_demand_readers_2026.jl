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
const _ROOFTOP_TEST_SUBREGIONS = [
    ("CNSW", "NSW"), ("NNSW", "NSW"), ("SNSW", "NSW"),
    ("SEV", "VIC"), ("MEL", "VIC"), ("GG", "VIC"), ("WNV", "VIC"),
    ("CQ", "QLD"), ("NQ", "QLD"), ("SQ", "QLD"),
    ("NSA", "SA"), ("CSA", "SA"), ("SESA", "SA"),
    ("TAS", "TAS"),
    ("SNW", "VIC"), ("WEM", "WEM"),
]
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

function _rooftop_rows(fy_names; base = 10.0, missing_at = nothing)
    rows = Any[]
    counter = 0
    for (subregion, region) in _ROOFTOP_TEST_SUBREGIONS, scenario in _DEMAND_TEST_SCENARIOS
        counter += 1
        values = Any[subregion, region, scenario]
        for (index, _) in enumerate(fy_names)
            push!(values, missing_at == (counter, index) ? missing : base + counter + index)
        end
        push!(rows, values)
    end
    return rows
end

function write_demand_workbook(path; capacity_missing_at = nothing)
    dsp_fy_names = _demand_source_names(:dsp_assumptions)[5:end]
    rooftop_fy_names = _demand_source_names(:rooftop_pv_capacity)[4:end]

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

    rooftop_header = ["Subregion", "Region", "Scenario", rooftop_fy_names...]
    capacity_rows = Any[rooftop_header]
    append!(
        capacity_rows,
        _rooftop_rows(rooftop_fy_names; missing_at = capacity_missing_at),
    )

    energy_rows = Any[rooftop_header]
    append!(energy_rows, _rooftop_rows(rooftop_fy_names; base = 1000.0))

    XLSX.openxlsx(path, mode = "w") do workbook
        dsp_sheet = XLSX.addsheet!(workbook, "DSP")
        write_demand_rows!(dsp_sheet, 9, 2, dsp_rows)

        rooftop_sheet = XLSX.addsheet!(workbook, "Rooftop PV")
        write_demand_rows!(rooftop_sheet, 15, 2, capacity_rows)
        write_demand_rows!(rooftop_sheet, 68, 2, energy_rows)
    end
    return path
end

@testset "2026 ISP demand-side and rooftop-PV readers" begin
    mktempdir() do directory
        workbook = write_demand_workbook(joinpath(directory, "inputs.xlsm"))

        dsp_fy_names = _demand_source_names(:dsp_assumptions)[5:end]
        rooftop_fy_names = _demand_source_names(:rooftop_pv_capacity)[4:end]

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

        capacity = ParseISP.read_isp2026_rooftop_pv_capacity(sources)
        @test capacity.source_row == collect(16:63)
        @test Set(capacity.Subregion) == Set(first.(_ROOFTOP_TEST_SUBREGIONS))
        @test capacity[1, Symbol(rooftop_fy_names[1])] == 10.0 + 1 + 1

        energy = ParseISP.read_isp2026_rooftop_pv_energy(sources)
        @test energy.source_row == collect(69:116)
        @test energy[1, Symbol(rooftop_fy_names[1])] == 1000.0 + 1 + 1
    end

    mktempdir() do directory
        rooftop_fy_names = _demand_source_names(:rooftop_pv_capacity)[4:end]
        workbook = write_demand_workbook(
            joinpath(directory, "missing-value.xlsm");
            capacity_missing_at = (5, 2),
        )

        capacity =
            ParseISP.read_isp2026_rooftop_pv_capacity(_isp2026_test_sources(workbook))
        @test ismissing(capacity[5, Symbol(rooftop_fy_names[2])])
    end

    # A renamed DSP header, a Winter block labelled by financial year instead of end year,
    # or an unknown rooftop region must fail rather than misread columns, years or regions.
    mktempdir() do directory
        dsp_fy_names = _demand_source_names(:dsp_assumptions)[5:end]
        for (reader, sheet, cell, value) in (
            (ParseISP.read_isp2026_dsp, "DSP", "C9", "Band"),
            (ParseISP.read_isp2026_dsp, "DSP", "F89", dsp_fy_names[1]),
            (ParseISP.read_isp2026_rooftop_pv_capacity, "Rooftop PV", "C16", "ZZ"),
        )
            workbook = write_demand_workbook(joinpath(directory, "$(sheet)-$(cell).xlsm"))
            XLSX.openxlsx(workbook, mode = "rw") do book
                book[sheet][cell] = value
            end
            @test_throws ArgumentError reader(_isp2026_test_sources(workbook))
        end
    end
end
