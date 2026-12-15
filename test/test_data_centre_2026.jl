using DataFrames
using Dates
using Test
using XLSX

function _data_centre_test_workbook(path; missing_energy = false, swapped_heading = false)
    XLSX.openxlsx(path, mode = "w") do workbook
        sheet = XLSX.addsheet!(workbook, "Data Centre Forecasts")
        for (heading_row, label) in
            zip((10, 18, 26), ("Slower Growth", "Step Change", "Accelerated Transition"))
            sheet[heading_row, 2] = label
            for (column, fy) in enumerate(ParseISP._ISP26_FY_2025_2055)
                sheet[heading_row+1, column+2] = fy
            end
            for (row, region) in enumerate(("NSW", "QLD", "SA", "TAS", "VIC"))
                sheet[heading_row+1+row, 2] = region
                for column = 3:32
                    sheet[heading_row+1+row, column] = 0.08556086
                end
            end
        end
        # NSW Step Change examples and the repeated QLD Slower Growth budget are from the released workbook.
        sheet[20, 3] = 3.3110531
        sheet[20, 4] = missing_energy ? missing : 4.1014234
        sheet[20, 5] = 5.282944400000001
        sheet[20, 6] = 6.5225644
        swapped_heading && (sheet[10, 2] = "Step Change")
    end
    specs = [
        s for s in ParseISP.source_specs(2026) if s isa ParseISP.XlsxSourceSpec &&
            s.consumer == :read_isp2026_data_centre_forecasts
    ]
    return ParseISP.ISP2026InputsWorkbook(ParseISP.read_xlsx_sources(path, specs))
end

@testset "2026 ISP area-keyed annual data-centre energy" begin
    mktempdir() do root
        budgets = ParseISP.read_isp2026_data_centre_forecasts(
            _data_centre_test_workbook(joinpath(root, "inputs.xlsx")),
        )
        @test length(budgets) == 450
        @test [budgets[(2, 2, fy)] for fy = 2025:2028] == [3.3110531, 4.1014234, 5.282944400000001, 6.5225644]
        for keyword in (:missing_energy, :swapped_heading)
            path = joinpath(root, "$(keyword).xlsx")
            @test_throws ArgumentError ParseISP.read_isp2026_data_centre_forecasts(
                _data_centre_test_workbook(path; keyword => true),
            )
        end

        prepared = (
            artifacts = (;),
            ts = ParseISP.ParseISPtimeStatic(),
            edition_inputs = (
                data_centre_energy = budgets,
                schedule_static = ParseISP.ParseISPtimeStatic(),
            ),
        )
        for (start, stop, dates, values) in (
            ("15-03-2027", "30-06-2027", [DateTime(2027, 3, 15)], [4.1014234]),
            (
                "15-03-2027",
                "10-09-2027",
                [DateTime(2027, 3, 15), DateTime(2027, 7, 1)],
                [4.1014234, 5.282944400000001],
            ),
            ("10-08-2027", "10-09-2027", [DateTime(2027, 8, 10)], [5.282944400000001]),
        )
            window = only(
                ParseISP.resolve_isp_windows(;
                    years = nothing,
                    drange = [(start, stop)],
                    scenarios = [2],
                    scenario_labels = Dict(2 => "Step Change"),
                    tstep = 30,
                    schedule_bounds = (DateTime(2026, 7, 1), DateTime(2050, 7, 1)),
                ),
            )
            tv = ParseISP.ParseISPtimeVarying()
            ParseISP.populate_isp_common_window!(
                tv,
                prepared,
                (;),
                window,
                (assets = Symbol[], effective_tables = [:data_centre_energy]),
            )
            rows = tv.data_centre_energy
            @test issorted(rows, [:id_area, :scenario, :date])
            nsw = filter(:id_area => ==(2), rows)
            @test nsw.date == dates
            @test nsw.value == values
        end
    end
end
