using DataFrames
using Test

# Keep the expected flow-path capabilities row-oriented for direct comparison.
#! format: off
const _ISP26_LINE_TEST_CAPABILITIES = (
    ("CQ-NQ", 1400, 800),
    ("CQ-GG", 1050, 1100),
    ("SQ-CQ", 850, 2100),
    ("NNSW-SQ", 950, 1450),
    ("NNSW-SQ (Terranora)", 50, 200),
    ("CNSW-NNSW", 910, 1025),
    ("CNSW-SNW-NTH", 4730, 4730),
    ("CNSW-SNW-STH", 2720, 2720),
    ("SNSW-CNSW", "2950\n(Snowy 2.0 generation or pump load <= 660)", "2,590\n"),
    ("SNSW-CSA", 150, 150),
    ("WNV-SNSW", 1000, "400 (with VNI SIPS)"),
    ("MEL-WNV", 3000, 4880),
    ("SEV-MEL", 8170, 8170),
    ("TAS-SEV", 594, 478),
    ("WNV-SESA", 650, 650),
    ("WNV-CSA (Murraylink)", 220, 200),
    ("SESA-CSA", 800, 820),
    ("CSA-NSA", 1230, 1200),
)
#! format: on

function _isp2026_line_test_capability()
    table = DataFrame(
        :source_row => collect(8:25),
        Symbol("Flow path") => String[row[1] for row in _ISP26_LINE_TEST_CAPABILITIES],
    )
    for state in ("peak", "summer", "winter")
        table[!, Symbol("Forward $(state) (MW)")] =
            Any[row[2] for row in _ISP26_LINE_TEST_CAPABILITIES]
        table[!, Symbol("Reverse $(state) (MW)")] =
            Any[row[3] for row in _ISP26_LINE_TEST_CAPABILITIES]
    end
    return table
end

function _isp2026_line_test_reliability()
    DataFrame(
        :source_row => collect(8:13),
        Symbol("Line/Flowpath") => [
            # The released workbook spells these names with en dashes; the reader must
            # match them to the hyphenated names the mapping expects.
            "Liddell \u2013 Bulli Creek (QNI) Credible Contingency",
            "Liddell \u2013 Bulli Creek (QNI) Reclassification",
            "Murraylink - Credible Contingency",
            "Basslink - Credible Contingency",
            "Mortlake - South East (VSA) Credible Contingency",
            "Mortlake - South East (VSA) Reclassification",
        ],
        Symbol("Unplanned Outage Rate (%)") =>
            [0.00287, 0.01761, 0.0132, 0.04527, 0.00028, 0.00009],
        Symbol("Mean Time to Repair") => [21.1, 3.9, 65.3, 189.5, 2.2, 4.7],
    )
end

function _isp2026_augmentation_test_options(rows)
    return DataFrame(
        :source_row => [r.source_row for r in rows],
        Symbol("Flow path") => [r.flow_path for r in rows],
        Symbol("Option name") => [r.option_name for r in rows],
        Symbol("Augmentation description") => [get(r, :description, missing) for r in rows],
        Symbol("Forward increase (MW)") => [get(r, :forward, missing) for r in rows],
        Symbol("Reverse increase (MW)") => [get(r, :reverse, missing) for r in rows],
    )
end

@testset "2026 ISP baseline Line contract" begin
    capability = _isp2026_line_test_capability()
    reliability = _isp2026_line_test_reliability()
    rows = ParseISP.normalize_isp2026_line_inputs(capability, reliability).rows
    reordered = ParseISP.normalize_isp2026_line_inputs(
        reverse(capability),
        reliability[[6, 4, 2, 5, 1, 3], :],
    ).rows

    @test isequal(rows, reordered)
    # A repeated reliability row must fail rather than pick one outage rate for the Line.
    @test_throws ArgumentError ParseISP.normalize_isp2026_line_inputs(
        capability,
        vcat(reliability, reliability[1:1, :]),
    )
    @test rows.output_order == collect(1:18)
    @test allunique(rows.line_key)
    @test rows.name == String[row[1] for row in _ISP26_LINE_TEST_CAPABILITIES]
    @test Set(rows.line_key[rows.tech .== "DC"]) ==
          Set(["BASE_NNSW_SQ_TERRANORA", "BASE_TAS_SEV", "BASE_WNV_CSA_MURRAYLINK"])

    sq_cq = only(eachrow(rows[rows.line_key .== "BASE_SQ_CQ", :]))
    @test (sq_cq.bus_from, sq_cq.bus_to) == ("SQ", "CQ")
    @test (sq_cq.fwcap_mw, sq_cq.rvcap_mw, sq_cq.capacity_mw) == (850.0, 2100.0, 2100.0)
    annotated = only(eachrow(rows[rows.line_key .== "BASE_SNSW_CNSW", :]))
    @test (annotated.fwcap_mw, annotated.rvcap_mw) == (2950.0, 2590.0)

    reliability_expected = Dict(
        "BASE_NNSW_SQ" => (0.00287, 21.1),
        "BASE_WNV_CSA_MURRAYLINK" => (0.0132, 65.3),
        "BASE_TAS_SEV" => (0.04527, 189.5),
        "BASE_WNV_SESA" => (0.00028, 2.2),
    )
    for row in eachrow(rows)
        expected = get(reliability_expected, row.line_key, (0.0, 1.0))
        @test (row.fullout, row.mttrfull_hours) == expected
    end

    bus_ids = Dict(row.name => row.output_order for row in ParseISP.ISP26_BUS_CONVENTION)
    target = ParseISP.ParseISPtimeStatic().line
    line_ids = ParseISP.populate_line_output!(
        target,
        rows,
        bus_ids,
        ParseISP.static_ids!(
            ParseISP.StaticIDRegistry(2026),
            :line,
            String.(sort(rows, :output_order).line_key),
        ),
    )
    @test line_ids == Dict(row.line_key => row.output_order for row in eachrow(rows))
    @test collect(keys(line_ids)) == rows.line_key
    @test target.id_bus_from[1] == bus_ids["CQ"]
    @test target.id_bus_to[1] == bus_ids["NQ"]
end

@testset "Flow-path and option line and circuit counts" begin
    counts(cell) = ParseISP._flow_path_circuit_counts(cell)
    @test counts(
        "Bouldercombe-Nebo 275 kV (1 circuit)\nBroadsound-Nebo 275 kV (3 circuits)",
    ) == (n_tl = 2, n_cir = 4, post = Dict())
    # 2024 spaces its dashes, writes a soft hyphen, and once gives no number.
    @test counts(
        "Bayswater – Sydney West \u00ad330 kV (1 circuit)\nRed Cliffs – Buronga 220 kV line (circuit)",
    ) == (n_tl = 2, n_cir = 2, post = Dict())
    @test counts("Singleton - Rothbury 132 kV (1 circuit which is normally open)") ==
          (n_tl = 0, n_cir = 0, post = Dict())
    @test counts("George Town-Loy Yang HVDC cable") == (n_tl = 1, n_cir = 1, post = Dict())
    @test counts(
        "Sydenham-Moorabool 500 kV (2 circuits)\nSydenham-Bulgana 500 kV (2 circuits)-post Western Renewables Link (WRL) ",
    ) == (
        n_tl = 1,
        n_cir = 2,
        post = Dict("Western Renewables Link" => (n_tl = 1, n_cir = 2)),
    )
    @test_throws "Unrecognised flow-path line" counts("Murray-Upper Tumut 330 kV")
    @test ParseISP._flow_path_label_key("VIC –  SESA (Heywood)") == "VIC-SESA (Heywood)"

    option(text) = ParseISP._option_circuit_counts(text)
    unknown = (n_tl = missing, n_cir = missing)
    @test option(
        "• A new 275 kV double-circuit line between Calvale and Wandoan South\n• 275 kV line shunt reactors at both ends",
    ) == (n_tl = 1, n_cir = 2)
    @test option("• New 500 kV DCST line between Central and Bayswater") ==
          (n_tl = 1, n_cir = 2)
    @test option("A new 330 kV single-circuit line from Hub 10 to Braemar.") ==
          (n_tl = 1, n_cir = 1)
    @test isequal(
        option("Three new 500 kV lines from Bayswater to Newcastle."),
        (n_tl = 3, n_cir = missing),
    )
    @test option("• String the 2nd circuit between Stanwell and Broadsound 275 kV") ==
          (n_tl = 0, n_cir = 1)
    @test option("• Install a third 1000 MVA 500/220kV transformer at Rowville.") ==
          (n_tl = 0, n_cir = 0)
    @test option(
        "A Virtual Transmission Line option with a 200 MW energy storage system.",
    ) == (n_tl = 0, n_cir = 0)
    @test option(
        "• A 1,500 MW HVDC bi-pole overhead transmission line from Heywood to Krongart.\n• A new 1,500 MW HVDC bipole converter station in locality of Krongart.",
    ) == (n_tl = 1, n_cir = 1)
    # A route built in sections crosses the boundary once.
    @test option(
        "• New 500 kV double-circuit line between Halys and Auburn River substations\n• New 500 kV double-circuit line between Auburn River and Gladstone West substations",
    ) == (n_tl = 1, n_cir = 2)
    # Cut-ins, switching stations, and voltage upgrades keep the crossing lines.
    @test option(
        "• New 500 kV Halys substation\n• Raise the double-circuit line between Halys and Auburn River substations to 500 kV operation.",
    ) == (n_tl = 0, n_cir = 0)
    @test option(
        "• Mid-point switching substation on the existing Calvale–Halys 275 kV double-circuit line.",
    ) == (n_tl = 0, n_cir = 0)
    @test option(
        "Option 1:\n• A new 330 kV single-circuit line from Hub 5 to Braemar.\n(Pre-requisite: Cut-in both Tamworth-Armidale 330 kV lines to a new substation).",
    ) == (n_tl = 1, n_cir = 1)
    # A continuation line belongs to the bullet above it.
    @test option(
        "• A new 500 kV double-circuit line from Bundey to Yunta.\n• 4 x new 500 kV 50 MVAr line-connected reactors at each end of Bundey - Yunta \n500 kV lines.",
    ) == (n_tl = 1, n_cir = 2)
    for text in (
        "Rebuild Calliope River to Wurdong 275 kV line (#818) as high-capacity double-circuit line",
        "• New 500 kV double-circuit line between Halys and Auburn River\n• New 500 kV double-circuit line between Calvale and Gladstone West",
        "• A 2,000 MW bi-pole HVDC link from Wollar to Boggabri.\n• A new 330 kV AC line between Boggabri and Tamworth.",
        "Both loops:\n• CNSW-SNW Option 1.\n• CNSW-SNW Option 2.",
        missing,
    )
        @test isequal(option(text), unknown)
    end

    input_root = get(
        ENV,
        "PARSEISP_2026_INPUT_ROOT",
        joinpath(@__DIR__, "..", "data", "ISP26", "pisp-downloads"),
    )
    workbook = joinpath(input_root, "2026-isp-inputs-and-assumptions-workbook.xlsm")
    if isfile(workbook)
        released = ParseISP.read_line_circuit_counts(
            _isp2026_test_sources(workbook),
            2026,
            ParseISP._ISP26_LINE_KEYS_BY_FLOW_PATH,
        )
        @test released.counts["BASE_CQ_NQ"] == (n_tl = 4, n_cir = 6)
        @test released.counts["BASE_CNSW_SNW_NTH"] == released.counts["BASE_CNSW_SNW_STH"]
        @test released.post ==
              Dict(("BASE_MEL_WNV", "Western Renewables Link") => (n_tl = 1, n_cir = 2))
    end
end

@testset "2026 ISP flow-path augmentation option normalization" begin
    rows = _isp2026_augmentation_test_options((
        (
            source_row = 14,
            flow_path = "CQ-NQ",
            option_name = "CQ-NQ Option 3",
            forward = 350,
            reverse = 500,
        ),
        (
            source_row = 39,
            flow_path = "NNSW-SQ",
            option_name = "NNSW-SQ Option 1",
            forward = 730,
            reverse = "NA",
        ),
    ))
    normalized = ParseISP.normalize_isp2026_line_augmentation_options(rows)
    @test normalized.line_key == ["NL_CQ_NQ_OPTION_3", "NL_NNSW_SQ_OPTION_1"]
    @test normalized.forward_increase_mw == [350.0, 730.0]
    @test isequal(normalized.reverse_increase_mw, [500.0, missing])
    @test normalized.tech == ["AC", "AC"]

    # The edition table settles an option whose description reads as a crossing line but
    # lies inside one sub-region.
    rows = _isp2026_augmentation_test_options((
        (
            source_row = 120,
            flow_path = "SEV-MEL",
            option_name = "SEV-MEL Option 5",
            description = "Install a second Hazelwood to Yallourn 220 kV double circuit line",
            forward = 400,
            reverse = 0,
        ),
        (
            source_row = 121,
            flow_path = "SEV-MEL",
            option_name = "SEV-MEL Option 9",
            description = "Install a new Hazelwood to Rowville 220 kV double circuit line",
            forward = 400,
            reverse = 0,
        ),
    ))
    lines = ParseISP.build_isp2026_line_augmentation_mapping(
        ParseISP.normalize_isp2026_line_augmentation_options(rows),
    )
    @test lines.n_tl == [0, 1]
    @test lines.n_cir == [0, 2]
end

@testset "2026 ISP Line ODP buildout events (released workbooks)" begin
    input_root = get(
        ENV,
        "PARSEISP_2026_INPUT_ROOT",
        joinpath(@__DIR__, "..", "data", "ISP26", "pisp-downloads"),
    )
    workbook = joinpath(input_root, "2026-isp-inputs-and-assumptions-workbook.xlsm")
    core_workbooks = [
        joinpath(input_root, "Core scenarios", "2026 ISP - Slower Growth - Core.xlsx"),
        joinpath(input_root, "Core scenarios", "2026 ISP - Step Change - Core.xlsx"),
        joinpath(
            input_root,
            "Core scenarios",
            "2026 ISP - Accelerated Transition - Core.xlsx",
        ),
    ]
    if isfile(workbook) && all(isfile, core_workbooks)
        options = ParseISP.normalize_isp2026_line_augmentation_options(
            ParseISP.read_isp2026_flow_path_augmentation_options(
                _isp2026_test_sources(workbook),
            ),
        )
        investments = ParseISP.build_isp2026_line_augmentation_mapping(options)
        modelled = Set(String.(investments.line_key))
        timings = Dict(
            scenario_id => ParseISP.read_isp2026_core_timings(
                ParseISP.read_isp2026_core_workbook(input_root, scenario_id),
            ) for scenario_id = 1:3
        )
        events = ParseISP.build_isp2026_line_buildout_events(timings, options, modelled)

        @test all(events.built)
        @test all(==("CDP4 (ODP)"), events.cdp)
        @test allunique(collect(zip(events.scenario, events.line_key)))

        # QNI regression: Core `Timings` `NNSW-SQ Option 2` (plain hyphen) resolves
        # to the augmentation catalogue's `NNSW-SQ Option 2`, which the workbook spells
        # with an en dash.
        qni = "NL_NNSW_SQ_OPTION_2"
        @test qni in modelled
        qni_rows = events[events.line_key .== qni, :]
        @test Dict(row.scenario => row.date for row in eachrow(qni_rows)) == Dict(
            1 => DateTime(2040, 7, 1),
            2 => DateTime(2041, 7, 1),
            3 => DateTime(2041, 7, 1),
        )

        # Independent fixtures verified directly against the released Step Change
        # (`scenario == 2`) workbook.
        cq_gg = "NL_CQ_GG_OPTION_2"
        @test events[(events.line_key .== cq_gg) .& (events.scenario .== 2), :date] ==
              [DateTime(2028, 7, 1)]
        mel_wnv = "NL_MEL_WNV_OPTION_1"
        @test events[(events.line_key .== mel_wnv) .& (events.scenario .== 2), :date] ==
              [DateTime(2028, 7, 1)]

        # `CNSW-SNW Option 2d` is selected in ODP timings but has no modelled
        # positive-capacity static Line; it must never appear as an orphan event.
        @test !("NL_CNSW_SNW_OPTION_2D" in events.line_key)

        # Committed timing-table options are built on their service date in every
        # scenario, and replace the ODP event for the same Line.
        committed = ParseISP.build_isp2026_committed_line_buildout_events(
            ParseISP.read_isp2026_network_capability_committed_projects(
                _isp2026_test_sources(workbook),
            ),
            options,
            1:3,
        )
        merged = ParseISP.merge_line_buildout_events(committed, events)
        for (line_key, date) in (
            "NL_TAS_SEV_OPTION_1_PROJECT_MARINUS_STAGE_1" => DateTime(2030, 12, 1),
            "NL_CNSW_NNSW_OPTION_1" => DateTime(2034, 1, 1),
        )
            rows = merged[merged.line_key .== line_key, :]
            @test sort(rows.scenario) == [1, 2, 3]
            @test all(==("committed"), rows.cdp)
            @test all(==(date), rows.date)
            @test !only(investments[investments.line_key .== line_key, :investment])
        end
    end
end

@testset "Committed Line builds cover every timing-table project" begin
    projects = DataFrame(
        :source_row => [1, 2],
        :Project => ["Uplift project", "New link"],
        Symbol("Service date") => [Date(2030, 1, 1), Date(2031, 1, 1)],
    )
    options = ("Corridor Option 1" => "NL_CORRIDOR_OPTION_1",)
    build(builds) = ParseISP.build_committed_line_buildout_events(
        projects,
        options,
        1:2;
        builds,
        revised_projects = Set(["Uplift project"]),
        no_line_effect = Set{String}(),
    )

    events = build(Dict("New link" => "Corridor Option 1"))
    @test events.line_key == fill("NL_CORRIDOR_OPTION_1", 2)
    @test events.date == fill(DateTime(2031, 1, 1), 2)
    @test_throws ArgumentError build(Dict{String,String}())
end

function _isp2026_line_test_network()
    (
        lines = DataFrame(
            line_key = ["TEST_CQ_NNSW"],
            bus_from = ["CQ"],
            bus_to = ["NNSW"],
            n_tl = [2],
            n_cir = [3],
        ),
        capacity_states = DataFrame(
            line_key = fill("TEST_CQ_NNSW", 3),
            state = [:peak, :summer, :winter],
            fwcap_mw = [500.0, 300.0, 350.0],
            rvcap_mw = [400.0, 250.0, 280.0],
        ),
        revisions = DataFrame(
            line_key = ["TEST_CQ_NNSW"],
            date = [DateTime(2027, 1, 1)],
            state = Union{Missing,Symbol}[missing],
            fwcap_delta_mw = [50.0],
            rvcap_delta_mw = [20.0],
            n_tl_delta = [1],
            n_cir_delta = [2],
        ),
        investments = DataFrame(
            line_key = ["NL_TEST_SELECTED"],
            bus_from = ["CQ"],
            bus_to = ["NNSW"],
            fwcap_mw = [999.0],
            rvcap_mw = [888.0],
            n_tl = [1],
            n_cir = Union{Missing,Int}[missing],
        ),
        buildout_events = DataFrame(
            line_key = ["NL_TEST_SELECTED"],
            scenario = [1],
            date = [DateTime(2029, 8, 15)],
            built = [true],
        ),
    )
end

function _isp2026_line_test_timeslice()
    # NSW (the baseline Line's `bus_to`, so its forward-flow region) moves
    # winter -> peak -> summer; QLD (`bus_from`, the reverse-flow region) moves
    # winter -> summer once. Distinct dates per region isolate which direction
    # each transition is supposed to affect.
    DataFrame(
        date = [DateTime(2026, 3, 1), DateTime(2026, 6, 1), DateTime(2026, 9, 1)],
        nem_region = ["QLD", "NSW", "NSW"],
        state = [:summer, :peak, :summer],
    )
end

@testset "2026 ISP Line effective-capacity resolver (synthetic)" begin
    network = _isp2026_line_test_network()
    timeslice = _isp2026_line_test_timeslice()
    resolver =
        ParseISP.line_capacity_resolver(network, timeslice, ParseISP._ISP26_BUS_NEM_REGION)

    @testset "baseline Line: forward uses bus_to's region, reverse uses bus_from's" begin
        initial, abs_events = resolver("TEST_CQ_NNSW", 1)
        @test initial == (fwcap = 350.0, rvcap = 280.0, n_tl = 2, n_cir = 3)
        @test abs_events == [
            (
                date = DateTime(2026, 3, 1),
                value = (fwcap = 350.0, rvcap = 250.0, n_tl = 2, n_cir = 3),
            ),
            (
                date = DateTime(2026, 6, 1),
                value = (fwcap = 500.0, rvcap = 250.0, n_tl = 2, n_cir = 3),
            ),
            (
                date = DateTime(2026, 9, 1),
                value = (fwcap = 300.0, rvcap = 250.0, n_tl = 2, n_cir = 3),
            ),
            # The revision adds one line with two circuits.
            (
                date = DateTime(2027, 1, 1),
                value = (fwcap = 350.0, rvcap = 270.0, n_tl = 3, n_cir = 5),
            ),
        ]

        events = ParseISP.build_line_capacity_schedule_events(
            ["TEST_CQ_NNSW"],
            [1],
            DateTime(2026, 1, 1),
            DateTime(2027, 6, 1),
            resolver,
        )
        @test events.date == [
            DateTime(2026, 1, 1),
            DateTime(2026, 3, 1),
            DateTime(2026, 6, 1),
            DateTime(2026, 9, 1),
            DateTime(2027, 1, 1),
        ]
        @test events.fwcap_mw == [350.0, 350.0, 500.0, 300.0, 350.0]
        @test events.rvcap_mw == [280.0, 250.0, 250.0, 250.0, 270.0]
    end

    @testset "Case 2: candidate augmentation Line commissions at its fixed capacity" begin
        initial, abs_events = resolver("NL_TEST_SELECTED", 1)
        # An unknown circuit count stays unknown before and after commissioning.
        @test isequal(initial, (fwcap = 0.0, rvcap = 0.0, n_tl = 0, n_cir = missing))
        @test isequal(
            abs_events,
            [(
                date = DateTime(2029, 8, 15),
                value = (fwcap = 999.0, rvcap = 888.0, n_tl = 1, n_cir = missing),
            )],
        )

        events = ParseISP.build_line_capacity_schedule_events(
            ["NL_TEST_SELECTED"],
            [1],
            DateTime(2029, 1, 1),
            DateTime(2030, 1, 1),
            resolver,
        )
        @test events.date == [DateTime(2029, 1, 1), DateTime(2029, 8, 15)]
        @test events.fwcap_mw == [0.0, 999.0]
        @test events.rvcap_mw == [0.0, 888.0]
        @test events.n_tl == [0, 1]

        # A later year requested without the commissioning year opens at the
        # already-commissioned nonzero capacity, not 0/0.
        later = ParseISP.build_line_capacity_schedule_events(
            ["NL_TEST_SELECTED"],
            [1],
            DateTime(2035, 1, 1),
            DateTime(2036, 1, 1),
            resolver,
        )
        @test later.fwcap_mw == [999.0]
        @test later.rvcap_mw == [888.0]
    end

    @testset "Case 3: unselected candidate Line stays zero for the whole horizon" begin
        initial, abs_events = resolver("NL_TEST_SELECTED", 2)
        @test isequal(initial, (fwcap = 0.0, rvcap = 0.0, n_tl = 0, n_cir = missing))
        @test isempty(abs_events)

        events = ParseISP.build_line_capacity_schedule_events(
            ["NL_TEST_SELECTED"],
            [2],
            DateTime(2026, 1, 1),
            DateTime(2050, 1, 1),
            resolver,
        )
        @test events.fwcap_mw == [0.0]
        @test events.rvcap_mw == [0.0]
    end

    @testset "unknown Line key fails closed" begin
        @test_throws ArgumentError resolver("NOT_A_LINE", 1)
    end

    @testset "mid-life range start keeps seasonal, revision and buildout state" begin
        events = ParseISP.build_line_capacity_schedule_events(
            ["TEST_CQ_NNSW", "NL_TEST_SELECTED"],
            [1, 2],
            DateTime(2026, 7, 1),
            DateTime(2029, 8, 15),
            resolver,
        )
        baseline = events[events.line_key .== "TEST_CQ_NNSW", :]
        @test baseline.scenario == [1, 1, 1, 2, 2, 2]
        @test baseline.date ==
              repeat([DateTime(2026, 7, 1), DateTime(2026, 9, 1), DateTime(2027, 1, 1)], 2)
        @test baseline.fwcap_mw == repeat([500.0, 300.0, 350.0], 2)
        @test baseline.rvcap_mw == repeat([250.0, 250.0, 270.0], 2)

        augmentation = events[events.line_key .== "NL_TEST_SELECTED", :]
        @test augmentation.scenario == [1, 1, 2]
        @test augmentation.date ==
              [DateTime(2026, 7, 1), DateTime(2029, 8, 15), DateTime(2026, 7, 1)]
        @test augmentation.fwcap_mw == [0.0, 999.0, 0.0]
        @test augmentation.rvcap_mw == [0.0, 888.0, 0.0]
    end
end

@testset "Built options with Timeslice states follow each direction's region" begin
    base = _isp2026_line_test_network()
    network = merge(
        base,
        (
            capacity_states = vcat(
                base.capacity_states,
                DataFrame(
                    line_key = fill("NL_TEST_SELECTED", 3),
                    state = [:peak, :summer, :winter],
                    fwcap_mw = [999.0, 999.0, 250.0],
                    rvcap_mw = [888.0, 888.0, 0.0],
                ),
            ),
            buildout_events = DataFrame(
                line_key = ["NL_TEST_SELECTED"],
                scenario = [1],
                date = [DateTime(2026, 4, 1)],
                built = [true],
            ),
        ),
    )
    resolver = ParseISP.line_capacity_resolver(
        network,
        _isp2026_line_test_timeslice(),
        ParseISP._ISP26_BUS_NEM_REGION,
    )
    initial, abs_events = resolver("NL_TEST_SELECTED", 1)
    @test (initial.fwcap, initial.rvcap, initial.n_tl) == (0.0, 0.0, 0)
    # When built, NSW (forward) is still in winter and QLD (reverse) is in summer.
    @test [(event.date, event.value.fwcap, event.value.rvcap) for event in abs_events] == [
        (DateTime(2026, 4, 1), 250.0, 888.0),
        (DateTime(2026, 6, 1), 999.0, 888.0),
        (DateTime(2026, 9, 1), 999.0, 888.0),
    ]
end

@testset "2026 ISP baseline Line revisions and SEV-MEL post-Yallourn capacity" begin
    uplift = DataFrame(
        :source_row => [53, 55, 56, 57, 58, 59, 60],
        Symbol("Flow path") => [
            "SNSW - CSA (Project EnergyConnect Stage 2)",
            "CNSW – SNW Northern limit",
            "CNSW – SNW Southern limit",
            "SNSW - CNSW",
            "CNSW – NNSW",
            "MEL - WNV",
            "SEV - MEL",
        ],
        Symbol("Project EnergyConnect Stage 2 forward (MW)") =>
            [650, missing, missing, missing, missing, missing, missing],
        Symbol("Project EnergyConnect Stage 2 reverse (MW)") =>
            [650, missing, missing, missing, missing, missing, missing],
        Symbol("Waratah Super Battery network augmentations and SIPS forward (MW)") =>
            [missing, "660 (Note 3)", "250 (Note 3)", "250 (Note 3)", 0, missing, missing],
        Symbol("Waratah Super Battery network augmentations and SIPS reverse (MW)") =>
            [missing, "(Note 4)", "(Note 4)", 0, "300 (Note 3)", missing, missing],
        Symbol("Waratah Super Battery network augmentations without SIPS forward (MW)") => [missing, missing, 250, 0, 0, missing, missing],
        Symbol("Waratah Super Battery network augmentations without SIPS reverse (MW)") => [missing, missing, missing, 0, 0, missing, missing],
        Symbol("HumeLink forward (MW)") =>
            [missing, missing, missing, 2200, missing, missing, missing],
        Symbol("HumeLink reverse (MW)") =>
            [missing, missing, missing, 2200, missing, missing, missing],
        Symbol("Western Renewables Link forward (MW)") =>
            [missing, missing, missing, missing, missing, "695 (Note 5)", missing],
        Symbol("Western Renewables Link reverse (MW)") =>
            [missing, missing, missing, missing, missing, "695 (Note 6)", missing],
        Symbol("Latrobe Valley reconfiguration forward (MW)") =>
            [missing, missing, missing, missing, missing, missing, "-1775 (Note 7)"],
        Symbol("Latrobe Valley reconfiguration reverse (MW)") =>
            [missing, missing, missing, missing, missing, missing, missing],
    )
    committed = DataFrame(
        :source_row => [141, 142, 145],
        Symbol("Project") =>
            ["Project EnergyConnect Stage 2", "Humelink", "Western Renewables Link"],
        Symbol("Service date") =>
            [Date(2027, 11, 1), Date(2027, 12, 1), Date(2029, 11, 1)],
    )
    wrl_counts = Dict(("BASE_MEL_WNV", "Western Renewables Link") => (n_tl = 1, n_cir = 2))
    revisions = ParseISP.normalize_line_capacity_revisions(
        uplift,
        committed;
        revisions = ParseISP._ISP26_LINE_CAPACITY_REVISIONS,
        count_deltas = wrl_counts,
    )
    @test_throws "match no capacity revision" ParseISP.normalize_line_capacity_revisions(
        uplift,
        committed;
        revisions = ParseISP._ISP26_LINE_CAPACITY_REVISIONS,
        count_deltas = Dict(("BASE_MEL_WNV", "Humelink") => (n_tl = 1, n_cir = 2)),
    )
    # Latrobe and Waratah name their PLEXOS corridor Line and stay undated until
    # `resolve_model_line_dates`; the SIPS uplifts also get an end row.
    @test isequal(
        revisions,
        DataFrame(
            line_key = [
                "BASE_SNSW_CSA",
                "BASE_SNSW_CNSW",
                "BASE_MEL_WNV",
                "BASE_SEV_MEL",
                "BASE_CNSW_SNW_STH",
                "BASE_CNSW_SNW_NTH",
                "BASE_CNSW_SNW_NTH",
                "BASE_SNSW_CNSW",
                "BASE_SNSW_CNSW",
                "BASE_CNSW_NNSW",
                "BASE_CNSW_NNSW",
            ],
            date = Union{Missing,DateTime}[
                DateTime(2027, 11, 1),
                DateTime(2027, 12, 1),
                DateTime(2029, 11, 1),
                fill(missing, 8)...,
            ],
            model_line = Union{Missing,String}[
                missing,
                missing,
                missing,
                "SEV-MEL",
                "CNSW-SNW",
                "CNSW-SNW",
                "CNSW-SNW",
                "SNSW-CNSW",
                "SNSW-CNSW",
                "CNSW-NNSW",
                "CNSW-NNSW",
            ],
            state = Union{Missing,Symbol}[fill(missing, 11)...],
            fwcap_delta_mw = [
                650.0,
                2200.0,
                695.0,
                -1775.0,
                250.0,
                660.0,
                -660.0,
                250.0,
                -250.0,
                0.0,
                0.0,
            ],
            rvcap_delta_mw = [
                650.0,
                2200.0,
                695.0,
                0.0,
                0.0,
                0.0,
                0.0,
                0.0,
                0.0,
                300.0,
                -300.0,
            ],
            n_tl_delta = [0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0],
            n_cir_delta = [0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0],
            source_row = [53, 57, 59, 60, 56, 55, 55, 57, 57, 58, 58],
        ),
    )
    network = merge(
        _isp2026_line_test_network(),
        (
            lines = DataFrame(
                line_key = ["BASE_SEV_MEL"],
                bus_from = ["SEV"],
                bus_to = ["MEL"],
                n_tl = [5],
                n_cir = [10],
            ),
            capacity_states = DataFrame(
                line_key = fill("BASE_SEV_MEL", 3),
                state = [:peak, :summer, :winter],
                fwcap_mw = [7100.0, 7430.0, 8170.0],
                rvcap_mw = [7100.0, 7430.0, 8170.0],
            ),
            # All three released PLEXOS models step SEV-MEL on 2028-07-01.
            revisions = transform(
                revisions[revisions.line_key .== "BASE_SEV_MEL", :],
                :date => (_ -> DateTime(2028, 7, 1)) => :date,
            ),
        ),
    )
    timeslice = DataFrame(
        date = [
            DateTime(2028, 6, 1),
            DateTime(2028, 6, 15),
            DateTime(2028, 6, 30),
            DateTime(2028, 7, 2),
            DateTime(2028, 7, 3),
        ],
        nem_region = fill("VIC", 5),
        state = [:peak, :summer, :winter, :peak, :summer],
    )
    resolver =
        ParseISP.line_capacity_resolver(network, timeslice, ParseISP._ISP26_BUS_NEM_REGION)
    # The three released PLEXOS models give these absolute Max Flow values from
    # 1 July 2028; Min Flow retains the original VIC Timeslice limits.
    events = ParseISP.build_line_capacity_schedule_events(
        ["BASE_SEV_MEL"],
        [1],
        DateTime(2028, 6, 1),
        DateTime(2028, 7, 3),
        resolver,
    )
    @test (events.date, events.fwcap_mw, events.rvcap_mw) == (
        [
            DateTime(2028, 6, 1),
            DateTime(2028, 6, 15),
            DateTime(2028, 6, 30),
            DateTime(2028, 7, 1),
            DateTime(2028, 7, 2),
            DateTime(2028, 7, 3),
        ],
        [7100.0, 7430.0, 8170.0, 6395.0, 5325.0, 5655.0],
        [7100.0, 7430.0, 8170.0, 8170.0, 7100.0, 7430.0],
    )
    later = ParseISP.build_line_capacity_schedule_events(
        ["BASE_SEV_MEL"],
        [1],
        DateTime(2028, 7, 2, 12),
        DateTime(2028, 7, 3),
        resolver,
    )
    @test (later.date, later.fwcap_mw, later.rvcap_mw) == (
        [DateTime(2028, 7, 2, 12), DateTime(2028, 7, 3)],
        [5325.0, 5655.0],
        [7100.0, 7430.0],
    )
end

@testset "2026 ISP Line effective-capacity schedule (released workbooks and traces)" begin
    input_root = get(
        ENV,
        "PARSEISP_2026_INPUT_ROOT",
        joinpath(@__DIR__, "..", "data", "ISP26", "pisp-downloads"),
    )
    workbook = joinpath(input_root, "2026-isp-inputs-and-assumptions-workbook.xlsm")
    timeslice_spec = ParseISP.source_spec(:timeslice_trace, 2026)

    timeslice_path = ParseISP.source_path(input_root, timeslice_spec)
    if isfile(workbook) && ParseISP._source_trace_present(timeslice_path)
        result = ParseISP.build_isp2026_static_datasets(;
            downloadpath = input_root,
            generator_grouping = :none,
            output_root = nothing,
            write_csv = false,
            write_arrow = false,
        )
        timeslice = ParseISP.normalize_timeslice_trace(
            ParseISP.read_timeslice_trace(input_root, 2026),
        )
        resolver = ParseISP.line_capacity_resolver(
            result.network,
            timeslice,
            ParseISP._ISP26_BUS_NEM_REGION,
        )

        # Case 0: `WNV-CSA (Murraylink)` forward/reverse Peak differ from Summer, and
        # the real trace's SA/VIC Hot Day events land on different dates, so this
        # fails if the implementation applies same-date toggles one at a time, maps
        # Hot Day to Summer instead of Peak, uses one region's Timeslice for both
        # directions, reverses the receiving-end convention, or loses the state
        # already in force at the requested slice start.
        murraylink = "BASE_WNV_CSA_MURRAYLINK"
        @test murraylink in result.network.lines.line_key
        events = ParseISP.build_line_capacity_schedule_events(
            [murraylink],
            [1],
            DateTime(2026, 1, 5),
            DateTime(2026, 1, 8),
            resolver,
        )
        @test events.date == [
            DateTime(2026, 1, 5),
            DateTime(2026, 1, 6),
            DateTime(2026, 1, 7),
            DateTime(2026, 1, 8),
        ]
        @test events.fwcap_mw == [220.0, 165.0, 165.0, 220.0]
        @test events.rvcap_mw == [200.0, 200.0, 100.0, 200.0]

        # Case 8: Project EnergyConnect Stage 2 applies a committed +650 MW forward
        # and reverse revision to `BASE_SNSW_CSA` from its released service date,
        # on the same `id_lin` (independent of the production revision helper).
        pec = "BASE_SNSW_CSA"
        @test pec in result.network.lines.line_key
        pec_events = ParseISP.build_line_capacity_schedule_events(
            [pec],
            [1],
            DateTime(2027, 10, 1),
            DateTime(2027, 12, 1),
            resolver,
        )
        service_date = DateTime(2027, 11, 1)
        before = pec_events[pec_events.date .< service_date, :]
        at_or_after = pec_events[pec_events.date .>= service_date, :]
        @test !isempty(before) && !isempty(at_or_after)
        @test at_or_after.fwcap_mw[1] == before.fwcap_mw[end] + 650.0
        @test at_or_after.rvcap_mw[1] == before.rvcap_mw[end] + 650.0

        # The remaining two committed/anticipated revisions the acceptance
        # criteria name reuse the identical resolver code path; check both
        # directly rather than trusting that PEC alone generalizes. Unlike PEC's
        # Murraylink corridor, `BASE_MEL_WNV`'s two ends both sit in VIC, so its
        # 2029-11-01 service date lands on the same day as a real, independent
        # VIC Timeslice transition: the schedule's step there legitimately
        # reflects both drivers merged together (`line_capacity_resolver`'s
        # same-timestamp collision handling), so only the change point itself is
        # asserted here, not a fixed arithmetic delta.
        for (line_key, date) in (
            ("BASE_SNSW_CNSW", DateTime(2027, 12, 1)),
            ("BASE_MEL_WNV", DateTime(2029, 11, 1)),
        )
            @test line_key in result.network.lines.line_key
            window = ParseISP.build_line_capacity_schedule_events(
                [line_key],
                [1],
                date - Month(1),
                date + Month(1),
                resolver,
            )
            revision_before = window[window.date .< date, :]
            revision_at = window[window.date .== date, :]
            @test !isempty(revision_before) && !isempty(revision_at)
            @test revision_at.fwcap_mw[1] != revision_before.fwcap_mw[end] ||
                  revision_at.rvcap_mw[1] != revision_before.rvcap_mw[end]
        end
    end
end
