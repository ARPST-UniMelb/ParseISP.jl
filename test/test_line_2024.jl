using ParseISP
using DataFrames
using Dates
using Test

function _isp2024_line_test_raw()
    return (
        capability = DataFrame(
            flow_path = ["Flow path", "CQ-NQ"],
            fwd_peak = ["Forward peak", "1,500"],
            fwd_summer = ["Forward summer", "1200"],
            fwd_winter = ["Forward winter", "1400 MW"],
            rev_peak = ["Reverse peak", "900"],
            rev_summer = ["Reverse summer", "1100.0"],
            rev_winter = ["Reverse winter", "1300"],
        ),
        reliability = DataFrame(
            link = ["Heywood", "Murraylink", "Basslink", "QNI"],
            a = [0.0, 0.0, 0.0, 0.0],
            fullout = [0.1, 0.2, 0.3, 0.4],
            b = [0.0, 0.0, 0.0, 0.0],
            mttr = [10.0, 20.0, 30.0, 40.0],
        ),
        # `Network Capability!B59:H65` and `B129:C141` cells for the modelled revisions.
        uplift = DataFrame(
            :source_row => 59:65,
            Symbol("Flow path") => [
                "SNSW-CSA",
                "VIC-SESA",
                "SESA-CSA",
                "SNSW-CSA and VIC-SESA combined",
                "CNSW - SNW",
                "SNSW-CNSW",
                "CNSW-NNSW",
            ],
            Symbol("Project EnergyConnect forward (MW)") =>
                Any[800, 100, 100, "650 (Note 4)", missing, missing, missing],
            Symbol("Project EnergyConnect reverse (MW)") =>
                Any[800, 100, 100, "800 (Note 4)", missing, missing, missing],
            Symbol("WSB, SIPS and minor network augmentation forward (MW)") =>
                Any[missing, missing, missing, missing, "910\n(Note 6)", 250, 0],
            Symbol("WSB, SIPS and minor network augmentation reverse (MW)") =>
                Any[missing, missing, missing, missing, " - \n(Note 5)", 0, 300],
            Symbol("Minor network augmentation forward (MW)") =>
                Any[missing, missing, missing, missing, 250, 0, 0],
            Symbol("Minor network augmentation reverse (MW)") =>
                Any[missing, missing, missing, missing, " - \n(Note 5)", 0, 0],
        ),
        committed_projects = DataFrame(
            :source_row => 130:133,
            Symbol("Project") => [
                "Project EnergyConnect - Stage 1",
                "Project EnergyConnect - Stage 2",
                "Waratah Super Battery Network Augmentations and SIPS Control",
                "Waratah Super Battery Network Augmentation ",
            ],
            Symbol("Service date") => [
                DateTime(2024, 12, 1),
                DateTime(2027, 7, 1),
                DateTime(2025, 8, 1),
                DateTime(2025, 8, 1),
            ],
        ),
        circuit_counts = (
            counts = Dict(
                "CQ->NQ" => (n_tl = 4, n_cir = 5),
                "Project EnergyConnect" => (n_tl = 1, n_cir = 2),
            ),
            post = Dict{Tuple{String,String},NamedTuple}(),
        ),
    )
end

_isp2024_line_test_network(raw = _isp2024_line_test_raw()) =
    ParseISP.normalize_isp2024_line_inputs(
        raw,
        DataFrame(name = ["CQ", "NQ", "SNSW", "CSA"], id_bus = [1, 2, 8, 11]),
    )

# Date the Project EnergyConnect stages by the 2024 PLEXOS `EnergyConnect` Line steps; the
# other revisions are not on the test Lines.
function _isp2024_line_test_dated_revisions(network)
    pec = network.revisions[network.revisions.line_key .== "Project EnergyConnect", :]
    pec.date = [DateTime(2024, 11, 30), DateTime(2027, 3, 1), DateTime(2027, 7, 1)]
    return pec
end

@testset "2024 ISP line normalisation keeps Timeslice states and directions apart" begin
    network = _isp2024_line_test_network()
    @test network.rows.line_key == ["CQ->NQ", "Project EnergyConnect"]
    @test network.rows.bus_from == ["CQ", "SNSW"]
    @test network.rows.bus_to == ["NQ", "CSA"]
    @test network.rows.fwcap_mw == [1400.0, 800.0]
    @test network.rows.rvcap_mw == [1300.0, 800.0]
    cq = network.capacity_states[network.capacity_states.line_key .== "CQ->NQ", :]
    @test cq.state == [:peak, :summer, :winter]
    @test cq.fwcap_mw == [1500.0, 1200.0, 1400.0]
    @test cq.rvcap_mw == [900.0, 1100.0, 1300.0]
    pec = network.revisions[network.revisions.line_key .== "Project EnergyConnect", :]
    @test cumsum(pec.fwcap_delta_mw) == [150.0, 500.0, 800.0]
    @test all(==("EnergyConnect"), pec.model_line)
    # Stage 2 lifts Heywood and SESA-CSA from 650 to 750 MW. Waratah adds 660 MW North and
    # 250 MW South to CNSW-SNW, and its SIPS parts get end rows; PLEXOS dates them later.
    # The VNI SIPS ends on the IASR date.
    stage2 = DateTime(2027, 7, 1)
    @test isequal(
        select(
            network.revisions[network.revisions.line_key .!= "Project EnergyConnect", :],
            Not(:state),
        ),
        DataFrame(
            line_key = [
                "Heywood",
                "SESA->CSA",
                "CNSW->SNW North",
                "CNSW->SNW North",
                "CNSW->SNW South",
                "VNI North",
                "VNI North",
                "QNI South",
                "QNI South",
                "VNI South",
            ],
            date = Union{Missing,DateTime}[
                stage2,
                stage2,
                fill(missing, 7)...,
                DateTime(2032, 3, 31),
            ],
            model_line = Union{Missing,String}[
                missing,
                missing,
                "CNSW-SNW",
                "CNSW-SNW",
                "CNSW-SNW",
                "SNSW-CNSW",
                "SNSW-CNSW",
                "CNSW-NNSW",
                "CNSW-NNSW",
                missing,
            ],
            fwcap_delta_mw = [
                100.0,
                100.0,
                660.0,
                -660.0,
                250.0,
                250.0,
                -250.0,
                0.0,
                0.0,
                0.0,
            ],
            rvcap_delta_mw = [100.0, 100.0, 0.0, 0.0, 0.0, 0.0, 0.0, 300.0, -300.0, -150.0],
            n_tl_delta = fill(0, 10),
            n_cir_delta = fill(0, 10),
            source_row = Union{Missing,Int}[60, 61, 63, 63, 63, 64, 64, 65, 65, missing],
        ),
    )
end

@testset "2024 Project EnergyConnect binds by bus name and requires both endpoints" begin
    preseeded_buses = DataFrame(
        name = ["CQ", "NQ", "OTHER_A", "OTHER_B", "SNSW", "CSA"],
        id_bus = [1, 2, 8, 11, 20, 21],
    )
    network =
        ParseISP.normalize_isp2024_line_inputs(_isp2024_line_test_raw(), preseeded_buses)
    pec = only(eachrow(network.rows[network.rows.line_key .== "Project EnergyConnect", :]))
    @test (pec.bus_from, pec.bus_to) == ("SNSW", "CSA")

    for missing_bus in ("SNSW", "CSA")
        incomplete_buses = filter(:name => !=(missing_bus), preseeded_buses)
        @test_throws ArgumentError ParseISP.normalize_isp2024_line_inputs(
            _isp2024_line_test_raw(),
            incomplete_buses,
        )
    end
end

@testset "2024 ISP line capability preserves decimals and rejects missing or NA cells" begin
    raw = _isp2024_line_test_raw()
    raw.capability[2, :rev_summer] = "1100.5"
    network = _isp2024_line_test_network(raw)
    cq = network.capacity_states[network.capacity_states.line_key .== "CQ->NQ", :]
    @test cq.rvcap_mw == [900.0, 1100.5, 1300.0]

    for bad_value in (missing, "NA")
        bad_raw = _isp2024_line_test_raw()
        bad_raw.capability[!, :rev_summer] = Any["Reverse summer", bad_value]
        @test_throws ArgumentError _isp2024_line_test_network(bad_raw)
    end
end

@testset "2024 ISP QNI outage rate maps only to inter-regional QNI North" begin
    base = _isp2024_line_test_raw()
    paths = ["CQ-NQ", "CQ-GG", "SQ-CQ", "NNSW-SQ", "NNSW-SQ", "CNSW-NNSW"]
    n = length(paths)
    raw = merge(
        base,
        (
            capability = DataFrame(
                flow_path = ["Flow path"; paths],
                fwd_peak = ["Forward peak"; fill("1000", n)],
                fwd_summer = ["Forward summer"; fill("1000", n)],
                fwd_winter = ["Forward winter"; fill("1000", n)],
                rev_peak = ["Reverse peak"; fill("1000", n)],
                rev_summer = ["Reverse summer"; fill("1000", n)],
                rev_winter = ["Reverse winter"; fill("1000", n)],
            ),
            circuit_counts = (
                counts = Dict(
                    k => (n_tl = 1, n_cir = 1) for k in (
                        "CQ->NQ",
                        "CQ->GG",
                        "SQ->CQ",
                        "QNI North",
                        "Terranora",
                        "QNI South",
                        "Project EnergyConnect",
                    )
                ),
                post = base.circuit_counts.post,
            ),
        ),
    )
    rows = _isp2024_line_test_network(raw).rows
    qni_north = only(eachrow(rows[rows.line_key .== "QNI North", :]))
    qni_south = only(eachrow(rows[rows.line_key .== "QNI South", :]))
    @test (qni_north.fullout, qni_north.mttrfull_hours) == (0.4, 40.0)
    @test (qni_south.fullout, qni_south.mttrfull_hours) == (0.0, 1.0)
end

@testset "2024 ISP Lines follow each direction's regional Timeslice state" begin
    line_network = _isp2024_line_test_network()
    network = merge(
        line_network,
        (
            lines = line_network.rows,
            revisions = _isp2024_line_test_dated_revisions(line_network),
            investments = DataFrame(
                line_key = String[],
                bus_from = String[],
                bus_to = String[],
                fwcap_mw = Float64[],
                rvcap_mw = Float64[],
                n_tl = Int[],
                n_cir = Int[],
            ),
            buildout_events = DataFrame(
                line_key = String[],
                scenario = Int[],
                date = DateTime[],
                built = Bool[],
            ),
        ),
    )
    # QLD changes on its own dates, so CQ->NQ (both ends in QLD) follows QLD alone. SA (the
    # receiving end of Project EnergyConnect) and NSW (its sending end) have no transitions.
    timeslice = DataFrame(
        date = [DateTime(2030, 1, 10), DateTime(2030, 1, 11), DateTime(2030, 4, 1)],
        nem_region = ["QLD", "QLD", "QLD"],
        state = [:peak, :summer, :winter],
    )
    resolver = ParseISP.line_capacity_resolver(network, timeslice, ParseISP.AREA_BY_BUS)
    events = ParseISP._window_line_events(
        ISP24(),
        (static_tables = (; network),),
        [2],
        (dstart = DateTime(2030, 1, 1), dend = DateTime(2030, 6, 30)),
        resolver,
    )

    cq = events[events.line_key .== "CQ->NQ", :]
    @test cq.date == [
        DateTime(2030, 1, 1),
        DateTime(2030, 1, 10),
        DateTime(2030, 1, 11),
        DateTime(2030, 4, 1),
    ]
    # The initial state is winter until the trace's first QLD change.
    @test cq.fwcap_mw == [1400.0, 1500.0, 1200.0, 1400.0]
    @test cq.rvcap_mw == [1300.0, 900.0, 1100.0, 1300.0]
    @test all(==(4), cq.n_tl) && all(==(5), cq.n_cir)
    pec = events[events.line_key .== "Project EnergyConnect", :]
    @test pec.date == [DateTime(2030, 1, 1)]
    @test pec.fwcap_mw == [800.0]
    @test pec.rvcap_mw == [800.0]
    @test (pec.n_tl, pec.n_cir) == ([1], [2])
    # Project EnergyConnect has no lines in service before its first stage.
    staged = ParseISP._window_line_events(
        ISP24(),
        (static_tables = (; network),),
        [2],
        (dstart = DateTime(2024, 11, 1), dend = DateTime(2024, 12, 31)),
        resolver,
    )
    staged = staged[staged.line_key .== "Project EnergyConnect", :]
    @test (staged.fwcap_mw, staged.n_tl, staged.n_cir) == ([0.0, 150.0], [0, 1], [0, 2])
end

@testset "2024 ISP flow-path line and circuit counts (released workbook)" begin
    workbook = joinpath(
        get(
            ENV,
            "PARSEISP_2024_INPUT_ROOT",
            joinpath(@__DIR__, "..", "data", "ISP24", "pisp-downloads"),
        ),
        "2024-isp-inputs-and-assumptions-workbook.xlsx",
    )
    if isfile(workbook)
        released = ParseISP.read_line_circuit_counts(
            ParseISP.read_isp2024_inputs_workbook(workbook),
            2024,
            ParseISP._ISP24_LINE_KEYS_BY_FLOW_PATH,
        )
        @test released.counts["CQ->NQ"] == (n_tl = 4, n_cir = 5)
        @test released.counts["VNI South"] == (n_tl = 6, n_cir = 6)
        @test isempty(released.post)
    end
end

@testset "2024 ISP ODP Timings commission candidate Lines in their scenario" begin
    # Compact codes and FY-end values from Core Timings: Step Change rows 89-95,
    # Progressive Change rows 84, 90 and its unnamed counterfactual row 380.
    # IASR augmentation rows 35, 55, 67, 75, 80-81
    # supply the option names and directional MW, independently of the event builder.
    investments = DataFrame(
        line_key = ["QNI", "HUME", "VNI_WEST", "MARINUS1", "MARINUS2", "NORTH", "CONTROL"],
        name = [
            "NNSW–SQ Option 2",
            "SNSW-CNSW Option 1",
            "VIC-SNSW Option 1 - VNI West",
            "TAS-VIC Option 1",
            "TAS-VIC Option 2",
            "CQ-NQ Option 1",
            "CNSW-SNW Option 2d",
        ],
        bus_from = ["NNSW", "SNSW", "VIC", "TAS", "TAS", "CQ", "CNSW"],
        bus_to = ["SQ", "CNSW", "SNSW", "VIC", "VIC", "NQ", "SNW"],
        fwcap_mw = [1260.0, 2200.0, 1935.0, 750.0, 750.0, 1100.0, 0.0],
        rvcap_mw = [1700.0, 2200.0, 1669.0, 750.0, 750.0, 1100.0, 0.0],
        n_tl = Union{Missing,Int}[1, missing, missing, missing, missing, missing, 0],
        n_cir = Union{Missing,Int}[2, missing, missing, missing, missing, missing, 0],
        active = trues(7),
    )
    mktempdir() do root
        mkpath(joinpath(root, "Core"))
        for (scenario, rows) in (
            (
                "Progressive Change",
                [
                    ("CDP14", "HL", 2031),
                    ("CDP14", "NNSW-SQ2", 2035),
                    ("Counterfactual", "NL", 2100),
                ],
            ),
            (
                "Step Change",
                [
                    ("CDP14", "HL", 2030),
                    ("CDP14", "VNIWK", 2030),
                    ("CDP14", "ML1", 2031),
                    ("CDP14", "ML2", 2038),
                    ("CDP14", "NNSW-SQ2", 2035),
                    ("CDP13", "CQ-NQ1", 2030),
                    ("CDP14", "CNSW-SNW2d", 2030),
                    ("CDP14", "N2_1", 2031),
                ],
            ),
        )
            ParseISP.XLSX.openxlsx(
                joinpath(root, "Core", "2024 ISP - $(scenario) - Core.xlsx"),
                mode = "w",
            ) do workbook
                sheet = ParseISP.XLSX.addsheet!(workbook, "Timings")
                for (col, name) in enumerate((
                    "Scenario",
                    "CDP",
                    "SensitivityName",
                    "Line",
                    "StartFYE",
                    "LineName",
                ))
                    sheet[1, col] = name
                end
                for (row, (cdp, code, year)) in enumerate(rows)
                    line_name = code == "NL" ? missing : code
                    for (col, value) in
                        enumerate((scenario, cdp, "Fixture", code, year, line_name))
                        sheet[row+1, col] = value
                    end
                end
            end
        end
        timings = Dict(id => ParseISP.read_isp2024_core_timings(root, id) for id = 1:2)
        @test ismissing(timings[1].LineName[end])
        @test timings[2].CDP ==
              ["CDP14", "CDP14", "CDP14", "CDP14", "CDP14", "CDP13", "CDP14", "CDP14"]
        events = ParseISP.build_isp2024_line_buildout_events(timings, investments)
        @test select(events, :scenario, :line_key, :date, :source_row) == DataFrame(
            scenario = [1, 1, 2, 2, 2, 2, 2],
            line_key = ["HUME", "QNI", "HUME", "MARINUS1", "MARINUS2", "QNI", "VNI_WEST"],
            date = [
                DateTime(2030, 7, 1),
                DateTime(2034, 7, 1),
                DateTime(2029, 7, 1),
                DateTime(2030, 7, 1),
                DateTime(2037, 7, 1),
                DateTime(2034, 7, 1),
                DateTime(2029, 7, 1),
            ],
            source_row = [2, 3, 2, 4, 5, 6, 3],
        )
        baseline = _isp2024_line_test_network()
        network = merge(
            baseline,
            (
                lines = baseline.rows,
                revisions = _isp2024_line_test_dated_revisions(baseline),
                investments = investments,
                buildout_events = events,
            ),
        )
        timeslice = DataFrame(
            date = [DateTime(2029, 1, 1)],
            nem_region = ["QLD"],
            state = [:winter],
        )
        resolver = ParseISP.line_capacity_resolver(network, timeslice, ParseISP.AREA_BY_BUS)
        for (dstart, dend, dates, forward, reverse) in (
            (
                DateTime(2034, 6, 30),
                DateTime(2034, 7, 1),
                [DateTime(2034, 6, 30), DateTime(2034, 7, 1)],
                [0.0, 1260.0],
                [0.0, 1700.0],
            ),
            (
                DateTime(2034, 7, 1),
                DateTime(2034, 7, 2),
                [DateTime(2034, 7, 1)],
                [1260.0],
                [1700.0],
            ),
            (
                DateTime(2040, 1, 1),
                DateTime(2040, 1, 2),
                [DateTime(2040, 1, 1)],
                [1260.0],
                [1700.0],
            ),
        )
            schedule = ParseISP._window_line_events(
                ISP24(),
                (static_tables = (; network),),
                [2],
                (; dstart, dend),
                resolver,
            )
            qni = schedule[schedule.line_key .== "QNI", :]
            @test (qni.date, qni.fwcap_mw, qni.rvcap_mw) == (dates, forward, reverse)
            north = schedule[schedule.line_key .== "NORTH", :]
            @test (north.date, north.fwcap_mw, north.rvcap_mw) == ([dstart], [0.0], [0.0])
        end
    end
end
