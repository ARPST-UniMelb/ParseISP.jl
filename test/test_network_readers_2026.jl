using XLSX
using Test

function write_network_rows!(sheet, start_row, start_column, rows)
    for (row_offset, row) in enumerate(rows), (column_offset, value) in enumerate(row)
        sheet[start_row+row_offset-1, start_column+column_offset-1] =
            value === nothing ? missing : value
    end
end

function write_network_sheet!(workbook, name, start_row, start_column, rows)
    sheet = XLSX.addsheet!(workbook, name)
    write_network_rows!(sheet, start_row, start_column, rows)
    return sheet
end

using Dates: Date

# Distinguishable placeholder values, independent of the real AEMO uplift/committed
# project figures (those are verified separately against the released workbook in
# `test_line_2026.jl`); this only exercises the raw reader's own row/column mapping.
function write_network_capacity_revision_rows!(sheet)
    #! format: off
    uplift_rows = Any[
        Any["Flow A", 101, 102, 111, 112, 121, 122, 131, 132, 141, 142, 151, 152],
        Any["Flow B", 201, 202, 211, 212, 221, 222, 231, 232, 241, 242, 251, 252],
        Any["Flow C", 301, 302, 311, 312, 321, 322, 331, 332, 341, 342, 351, 352],
        Any["Flow D", 401, 402, 411, 412, 421, 422, 431, 432, 441, 442, 451, 452],
        Any["Flow E", 501, 502, 511, 512, 521, 522, 531, 532, 541, 542, 551, 552],
        Any["Flow F", 601, 602, 611, 612, 621, 622, 631, 632, 641, 642, 651, 652],
        Any["Flow G", 701, 702, 711, 712, 721, 722, 731, 732, 741, 742, 751, 752],
        Any["Flow H", 801, 802, 811, 812, 821, 822, 831, 832, 841, 842, 851, 852],
    ]
    committed_rows = Any[
        Any["Project A", Date(2026, 1, 1)],
        Any["Project B", Date(2026, 2, 1)],
        Any["Project C", Date(2026, 3, 1)],
        Any["Project D", Date(2026, 4, 1)],
        Any["Project E", Date(2026, 5, 1)],
        Any["Project F", Date(2026, 6, 1)],
        Any["Project G", Date(2026, 7, 1)],
        Any["Project H", Date(2026, 8, 1)],
        Any["Project I", Date(2026, 9, 1)],
    ]
    #! format: on
    write_network_rows!(sheet, 53, 2, uplift_rows)
    write_network_rows!(sheet, 140, 2, committed_rows)
    return nothing
end

# Keep workbook fixture matrices row-oriented for visual comparison.
function write_network_workbook(path)
    #! format: off
    capability_rows = Any[
        Any[
            "CQ-NQ",
            1200,
            1200,
            1400,
            800,
            800,
            800,
            "Forward constraint",
            "Reverse constraint",
            "Capability note",
        ],
        Any[
            "Unknown corridor",
            1,
            2,
            3,
            4,
            5,
            6,
            "Unknown forward constraint",
            "Unknown reverse constraint",
            nothing,
        ],
    ]
    append!(
        capability_rows,
        [
            Any[
                "Path $(row)",
                row,
                row,
                row,
                row,
                row,
                row,
                "Forward constraint $(row)",
                "Reverse constraint $(row)",
                iseven(row) ? nothing : "Note $(row)",
            ] for row = 3:18
        ],
    )

    reliability_rows = Any[
        Any[
            "Line/Flowpath",
            "Implementation",
            "Unplanned Outage Rate (%)",
            "Mean Time to Repair",
        ],
        Any[
            "QNI Credible Contingency",
            "Static annual unplanned outage rate",
            0.00287,
            21.1,
        ],
        Any["QNI Reclassification", "Static annual unplanned outage rate", 0.01761, 3.9],
        Any[
            "Murraylink Credible Contingency",
            "Static annual unplanned outage rate",
            0.0132,
            65.3,
        ],
        Any[
            "Basslink Credible Contingency",
            "Static annual unplanned outage rate",
            0.04527,
            189.5,
        ],
        Any["VSA Credible Contingency", "Annual, set to 0% post PEC stage 2", 0.00028, 2.2],
        Any["VSA Reclassification", "Annual, set to 0% post PEC stage 2", 0.00009, 4.7],
    ]

    option_header = Any[
        "Flow path",
        "Development path",
        "Development driver",
        "Option name",
        "Augmentation description",
        "Pre-requisite options",
        "Forward direction power flow",
        "Notional transfer level increase (MW)",
        nothing,
        "Indicative cost estimate  (\$2025, \$ million)",
        "Cost estimate source",
        "Cost estimate class",
        "Easement length (km)",
        "Lead time or earliest in service date",
        "Additional REZ transmission capacity provided",
        "Notes",
    ]
    option_rows = Any[
        Any["Central Queensland (CQ) to North Queensland (NQ)", fill(nothing, 15)...],
        option_header,
        Any[
            fill(nothing, 7)...,
            "Forward direction",
            "Reverse direction",
            fill(nothing, 7)...,
        ],
        Any[
            "CQ-NQ",
            "South of CQ-NQ path",
            "Increase stability limits in NQ",
            "CQ-NQ Option 3",
            "String the second circuit",
            nothing,
            "CQ to NQ",
            350,
            500,
            208.948,
            "AEMO TCD",
            "Class 5b(±50%)",
            0,
            "Short: (4 years)",
            "CQ1: 600",
            nothing,
        ],
        Any[
            nothing,
            "CQ-NQ path",
            "Increase stability limits in NQ",
            "CQ-NQ Option 4",
            "Build a new double-circuit line",
            "CQ-NQ Option 3",
            nothing,
            500,
            1000,
            1850.16,
            "Powerlink",
            "Class 5b(±50%)",
            307,
            "Long: (7 years)",
            "CQ1: 1,600",
            "Option note",
        ],
    ]
    append!(option_rows, [Any[fill(nothing, 16)...] for _ = 1:(116-length(option_rows))])
    push!(
        option_rows,
        Any[
            "ZZ-ZZ",
            "Unknown path",
            "Unknown driver",
            "ZZ self-loop",
            "Unknown augmentation",
            nothing,
            "ZZ to ZZ",
            2,
            3,
            4,
            "Unknown source",
            "Unknown class",
            1,
            "1 year",
            "ZZ1: 5",
            nothing,
        ],
    )

    representation_rows = Any[
        Any["Flow path", "Line representation"],
        (
            Any[label, "Placeholder (1 circuit)"] for
            label in sort!(collect(keys(ParseISP._ISP26_LINE_KEYS_BY_FLOW_PATH)))
        )...,
    ]

    XLSX.openxlsx(path, mode = "w") do workbook
        capability_sheet =
            write_network_sheet!(workbook, "Network capability", 8, 2, capability_rows)
        write_network_capacity_revision_rows!(capability_sheet)
        write_network_sheet!(workbook, "Transmission Reliability", 7, 2, reliability_rows)
        write_network_sheet!(workbook, "Flow path augmentation options", 11, 2, option_rows)
        write_network_sheet!(
            workbook,
            "Network representation",
            5,
            2,
            representation_rows,
        )
    end
    #! format: on
    return path
end

@testset "2026 ISP network readers" begin
    mktempdir() do directory
        workbook = write_network_workbook(joinpath(directory, "inputs.xlsm"))

        sources = _isp2026_test_sources(workbook)
        network_sources = ParseISP.read_isp2026_network_sources(sources)
        capability = network_sources.capability
        @test capability.source_row == collect(8:25)
        @test capability[!, Symbol("Flow path")][1:2] == ["CQ-NQ", "Unknown corridor"]
        @test capability[1, Symbol("Forward constraint")] == "Forward constraint"
        @test capability[1, Symbol("Reverse constraint")] == "Reverse constraint"
        @test ismissing(capability[2, :Notes])

        uplift = network_sources.uplift
        @test uplift.source_row == collect(53:60)
        @test uplift[3, Symbol("HumeLink forward (MW)")] == 331
        @test uplift[3, Symbol("Western Renewables Link reverse (MW)")] == 342

        committed_projects = network_sources.committed_projects
        @test committed_projects.source_row == collect(140:148)
        @test committed_projects[5, Symbol("Service date")] == Date(2026, 5, 1)

        reliability = ParseISP.read_isp2026_transmission_reliability(sources)
        @test reliability.source_row == collect(8:13)
        @test reliability[1, Symbol("Line/Flowpath")] == "QNI Credible Contingency"
        @test reliability[2, Symbol("Unplanned Outage Rate (%)")] == 0.01761

        options = ParseISP.read_isp2026_flow_path_augmentation_options(sources)
        @test options.source_row == [14, 15, 127]
        @test options[2, Symbol("Flow path")] == "CQ-NQ"
        @test ismissing(options[2, Symbol("Power-flow direction")])
        @test options[2, Symbol("Pre-requisite options")] == "CQ-NQ Option 3"
        @test options[end, Symbol("Option name")] == "ZZ self-loop"
        @test options[end, Symbol("Power-flow direction")] == "ZZ to ZZ"

        # A renamed outage-rate header must fail rather than leave the Line without a rate.
        XLSX.openxlsx(workbook, mode = "rw") do book
            book["Transmission Reliability"]["D7"] = "Outage"
        end
        @test_throws ArgumentError ParseISP.read_isp2026_transmission_reliability(
            _isp2026_test_sources(workbook),
        )
    end
end
