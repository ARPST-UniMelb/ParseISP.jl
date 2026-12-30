# TODO: Replace or extend `lead2year` and `inv2num` (parsed internally only) when
# capacity-planning expansion inputs are supported for both editions: parse split-state
# costs, real lead-time buckets or earliest in-service dates, and use `missing` rather than
# sentinel `9999.0` for non-network options.
lead2year(str) = str == "Long" ? 8 : str == "Short" ? 2 : 4

inv2num(str) =
    str[1] == "Non-network option costs to be provided by interested parties" ||
    str[1] == "Anticipated project." ? 9999.0 :
    (
        length(str)<6 ? parse(Float64, replace(str[1], "," => "")) :
        parse(Float64, replace(str[1], "," => "")) +
        parse(Float64, replace(str[3], "," => ""))
    )

# Options whose counts `_option_circuit_counts` leaves missing, keyed by Line name. Each NOTE
# names the works that cross the flow-path boundary; the rest lie inside one sub-region.
# CQ-GG Option 1 stays missing: it rebuilds Larcom Creek-Bouldercombe without naming the line
# it replaces.
const _ISP24_OPTION_CIRCUIT_COUNTS = Dict(
    # NOTE: Ross-Strathmore crosses and Strathmore-Nebo lies inside CQ. The double-circuit line
    # initially switches one side only, so its circuit count is unstated.
    "CQ-NQ Option 1" => (n_tl = 1, n_cir = missing),
    # NOTE: The double-circuit Woolooga West-CQ line crosses; Halys, Woolooga West, and
    # Woolooga lie inside SQ.
    "SQ-CQ Option 5" => (n_tl = 1, n_cir = 2),
    # NOTE: The NWNSW-Halys HVDC link crosses; NWNSW-Tamworth lies inside NNSW.
    "NNSW–SQ Option 4" => (n_tl = 1, n_cir = 1),
    # NOTE: Adds the double-circuit Hub 1-Bayswater line and rebuilds the single-circuit
    # Tamworth-Muswellbrook line (Line 88) as a double circuit.
    "CNSW-NNSW Option 3" => (n_tl = 1, n_cir = 3),
    # NOTE: The Bayswater-Hub 5 HVDC link crosses; Hub 5-Armidale lies inside NNSW.
    "CNSW-NNSW Option 4" => (n_tl = 1, n_cir = 1),
    # NOTE: The Wollar-Boggabri HVDC link crosses; Boggabri-Tamworth lies inside NNSW.
    "CNSW-NNSW Option 5" => (n_tl = 1, n_cir = 1),
    # NOTE: The double-circuit Bannaby-South Creek line crosses; the South Creek-Sydney West
    # rebuild lies inside SNW.
    "CNSW-SNW Option 2" => (n_tl = 1, n_cir = 2),
    # NOTE: One double-circuit Bannaby-Sydney West route, built in overhead and underground
    # sections.
    "CNSW-SNW Option 2b" => (n_tl = 1, n_cir = 2),
    # NOTE: Rearranging lines 39, 76, and 77 into a new switching station keeps the crossing
    # lines.
    "CNSW-SNW Option 2d" => (n_tl = 0, n_cir = 0),
    # NOTE: CNSW-SNW Options 1 and 2 together.
    "CNSW-SNW Option 3" => (n_tl = 2, n_cir = 4),
    # NOTE: CNSW-SNW Options 1 and 2d together.
    "CNSW-SNW Option 3d" => (n_tl = 1, n_cir = 2),
    # NOTE: The double-circuit Wollar South-Eraring and single-circuit Liddell-Newcastle lines
    # cross; the Eraring, Vales Point, and Eraring-Newcastle lines lie inside SNW.
    "CNSW-SNW Option 4" => (n_tl = 2, n_cir = 3),
    # NOTE: The double-circuit Eraring-Bayswater and single-circuit Liddell-Newcastle lines
    # cross; the Vales Point and Eraring-Newcastle lines lie inside SNW.
    "CNSW-SNW Option 6a" => (n_tl = 2, n_cir = 3),
    # NOTE: The double-circuit Eraring-Bayswater line crosses; Richmond Vale, Vales Point,
    # Munmorah, and Newcastle lie inside SNW.
    "CNSW-SNW Option 6b" => (n_tl = 1, n_cir = 2),
    # NOTE: Of the three 500 kV circuits, Maragle-Bannaby and Gugaa-Bannaby cross; Maragle-Gugaa
    # and the Wagga Wagga connection lie inside SNSW.
    "SNSW-CNSW Option 1" => (n_tl = 2, n_cir = 2),
    # NOTE: The double-circuit Bulgana-Kerang-Dinawan line crosses; Dinawan-Gugaa lies inside
    # SNSW.
    "VIC-SNSW Option 1 - VNI West" => (n_tl = 1, n_cir = 2),
    # NOTE: The HVDC link crosses; the 220 kV works lie inside TAS.
    "TAS-VIC Option 1" => (n_tl = 1, n_cir = 1),
    # NOTE: The HVDC link crosses; the 220 kV works lie inside TAS.
    "TAS-VIC Option 2" => (n_tl = 1, n_cir = 1),
)

function _build_isp2024_line_investment_rows(
    buses::DataFrame,
    inputs_workbook::ISP2024InputsWorkbook,
)
    line_defaults = _REDUCED_NETWORK_LINE_CONVENTION
    augmentation_options =
        ParseISP.read_xlsx_with_header(inputs_workbook, ISP24_FLOW_PATH_AUGMENTATION_SOURCE)
    skip = ["Option Name", ""]
    parsed_options = DataFrame(
        name = String[],
        busA = String[],
        busB = String[],
        idbusA = Int64[],
        idbusB = Int64[],
        fwd = Float64[],
        rev = Float64[],
        invcost = Float64[],
        lead = Float64[],
        description = Any[],
    )
    bus_from = ""
    bus_to = ""
    for a = 1:nrow(augmentation_options)
        if ismissing(augmentation_options[a, 4]) || augmentation_options[a, 4] in skip
            continue
        end
        if !ismissing(augmentation_options[a, 6])
            bus_from = split(string(augmentation_options[a, 6]), [' '])[1]
            bus_to = split(string(augmentation_options[a, 6]), [' '])[3]
        end

        # NOTE: The 9 CNSW-SNW augmentation options publish "NA" for reverse transfer
        # increase in `Flow Path Augmentation options`, so missing/"NA" capacities map to
        # 0.0.
        fwd_mw = coalesce(
            _isp_capacity_value(
                augmentation_options[a, 7],
                "2024 ISP augmentation forward increase",
                a;
                nonnegative = true,
            ),
            0.0,
        )
        rev_mw = coalesce(
            _isp_capacity_value(
                augmentation_options[a, 8],
                "2024 ISP augmentation reverse increase",
                a;
                nonnegative = true,
            ),
            0.0,
        )

        # Project EnergyConnect is represented SNSW -> SA in the reduced network.
        line_values = [
            split(string(augmentation_options[a, 4]), ['(', '\n'])[1],
            bus_from,                                                                     # BUS_FROM_NAME
            bus_to,                                                                 # BUS_TO_NAME
            buses[buses[!, :name] .== bus_from, :id_bus][1],                                 # BUS_FROM_ID
            buses[buses[!, :name] .== bus_to, :id_bus][1],                                 # BUS_TO_ID
            fwd_mw,                                                                          # FWD POWER
            rev_mw,                                                                          # REV POWER
            ParseISP.inv2num(split(string(augmentation_options[a, 9]), ['(', '\n'])),       # INDICATIVE_COST_ESTIMATE
            ParseISP.lead2year(split(string(augmentation_options[a, 13]), ['(', '\n'])[1]),    # LEAD TIME
            augmentation_options[a, 5],                                                     # AUGMENTATION DESCRIPTION
        ]
        push!(parsed_options, line_values)
    end

    investment_rows = _empty_line_rows()
    for a = 1:nrow(parsed_options)
        line_name = string(strip(parsed_options[a, :name]))
        # TODO: Key 2024 investment Lines as `NL_<from>_<to>_<option>`, as 2026 does. The
        # `INV<a>` counter renumbers every later option when a source row is added.
        line_key = "NL_$(parsed_options[a, :idbusA])$(parsed_options[a, :idbusB])_INV$(a)"
        counts = get(
            () -> _option_circuit_counts(parsed_options[a, :description]),
            _ISP24_OPTION_CIRCUIT_COUNTS,
            line_name,
        )
        # NOTE: SQ-CQ Option 3 and NNSW-SQ Option 3 are non-network virtual transmission
        # line (VTL) options absent from Core `Timings` and lacking indicative network
        # costs in `Flow Path Augmentation options`.
        active = !(replace(line_name, '–' => '-') in ("SQ-CQ Option 3", "NNSW-SQ Option 3"))
        push!(
            investment_rows,
            merge(
                _line_row_defaults(line_defaults),
                (
                    output_order = a,
                    line_key = line_key,
                    name = line_name,
                    alias = line_key,
                    tech = "DC",
                    bus_from = string(parsed_options[a, :busA]),
                    bus_to = string(parsed_options[a, :busB]),
                    capacity_mw = Float64(
                        max(parsed_options[a, :fwd], parsed_options[a, :rev]),
                    ),
                    investment = active,
                    active = active,
                    rvcap_mw = Float64(parsed_options[a, :rev]),
                    fwcap_mw = Float64(parsed_options[a, :fwd]),
                    n_tl = counts.n_tl,
                    n_cir = counts.n_cir,
                ),
            ),
        )
    end
    return investment_rows
end

"""Read a 2024 Core `Timings` sheet, preserving every CDP and its worksheet row."""
function read_isp2024_core_timings(root::AbstractString, scenario_id::Integer)
    spec = source_spec(Symbol("core_timings_$(scenario_id)"), 2024)
    return _read_core_timings_table(
        source_path(root, spec),
        spec;
        require_line_name = false,
    )
end

# Core Timings abbreviates these IASR Flow Path Augmentation options catalogue names.
# Other corridor codes omit " Option " (for example CQ-NQ Option 1 -> CQ-NQ1).
const _ISP24_LINE_TIMING_NAMES = Dict(
    "SNSW-CNSW Option 1" => "HL",
    "VIC-SNSW Option 1 - VNI West" => "VNIWK",
    "TAS-VIC Option 1" => "ML1",
    "TAS-VIC Option 2" => "ML2",
)

"""Match 2024 Core compact Line codes to existing candidate identities and build ODP commissioning events."""
function build_isp2024_line_buildout_events(
    timings_by_scenario,
    investments::DataFrame;
    cdp::AbstractString = _ISP24_ODP,
)
    options = (
        get(_ISP24_LINE_TIMING_NAMES, row.name, replace(row.name, " Option " => "")) =>
            row.line_key for row in eachrow(investments)
    )
    modelled = String[
        row.line_key for row in eachrow(investments) if
        row.active && (row.fwcap_mw > 0 || row.rvcap_mw > 0)
    ]
    return build_line_buildout_events(timings_by_scenario, options, modelled; cdp)
end

"""Check the 2024 project-timing table against the Line model. No 2024 committed or
anticipated project is an augmentation option, so this returns no events."""
function build_isp2024_committed_line_buildout_events(
    committed_projects::DataFrame,
    investments::DataFrame,
    scenarios,
)::DataFrame
    return build_committed_line_buildout_events(
        committed_projects,
        (row.name => row.line_key for row in eachrow(investments)),
        scenarios;
        builds = Dict{String,String}(),
        revised_projects = push!(
            Set(row.project_label for row in _ISP24_LINE_CAPACITY_REVISIONS),
            "Project EnergyConnect - Stage 1",
        ),
        no_line_effect = _ISP24_COMMITTED_PROJECTS_WITHOUT_LINE,
    )
end

# PLEXOS corridor Line of each 2024 augmentation option whose name differs from its flow
# path, keyed by option name first and then by flow path. Other flow paths share their
# PLEXOS Line name.
const _ISP24_PLEXOS_LINE_BY_OPTION = Dict(
    "TAS-VIC Option 1" => "Marinus_1",
    "TAS-VIC Option 2" => "Marinus_2",
    "NNSW-SQ" => "NSW1-QLD1",
    "VIC-SNSW" => "VIC1-NSW1",
    "VIC-SESA" => "V-SA",
)

"""Return `line_key => PLEXOS corridor Line` for the 2024 augmentation options."""
function isp2024_model_lines(investments::DataFrame)
    model_lines = Dict{String,String}()
    for row in eachrow(investments)
        name = replace(String(row.name), '–' => '-')
        flow_path = String(strip(first(split(name, " Option"))))
        model_lines[String(row.line_key)] = get(
            _ISP24_PLEXOS_LINE_BY_OPTION,
            name,
            get(_ISP24_PLEXOS_LINE_BY_OPTION, flow_path, flow_path),
        )
    end
    return model_lines
end
