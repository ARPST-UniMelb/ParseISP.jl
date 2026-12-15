"""Map ISP lead-time labels to years (`Long` = 8, `Short` = 2, otherwise 4)."""
lead2year(str) = str == "Long" ? 8 : str == "Short" ? 2 : 4

"""Parse an ISP flow value, mapping `NA` to `0.0`."""
flow2num(str) = str == "NA" ? 0.0 : parse(Float64, replace(str, "," => ""))

"""Parse an ISP investment-cost token, using `9999.0` for non-network placeholders."""
inv2num(str) =
    str[1] == "Non-network option costs to be provided by interested parties" ||
    str[1] == "Anticipated project." ? 9999.0 :
    (
        length(str)<6 ? parse(Float64, replace(str[1], "," => "")) :
        parse(Float64, replace(str[1], "," => "")) +
        parse(Float64, replace(str[3], "," => ""))
    )

"""Build normalized 2024 ISP bus rows from the static NEM bus mapping."""
function _build_isp2024_bus_rows()
    rows = _empty_bus_rows()
    for (output_order, bus_name) in enumerate(keys(ParseISP.COORDINATES_BY_BUS))
        push!(
            rows,
            [
                output_order,
                String(bus_name),
                String(ParseISP.NAME_BY_BUS[bus_name]),
                true,
                Float64(ParseISP.COORDINATES_BY_BUS[bus_name][1]),
                Float64(ParseISP.COORDINATES_BY_BUS[bus_name][2]),
                ParseISP.AREA_ID_BY_NAME[Symbol(ParseISP.AREA_BY_BUS[bus_name])],
                missing,
            ],
        )
    end
    return rows
end

"""Read the 2024 ISP network capability and transmission reliability tables."""
function read_isp2024_network_sources(inputs_workbook::ISP2024InputsWorkbook)::NamedTuple
    return (
        capability = ParseISP.read_xlsx_with_header(
            inputs_workbook,
            ISP24_NETWORK_CAPABILITY_SOURCE,
        ),
        reliability = ParseISP.read_xlsx_with_header(
            inputs_workbook,
            ISP24_TRANSMISSION_RELIABILITY_SOURCE,
        ),
        uplift = _read_isp2024_network_table(
            inputs_workbook,
            :network_capability_notional_transfer_capability_uplift,
            59,
        ),
        committed_projects = _read_isp2024_network_table(
            inputs_workbook,
            :network_capability_committed_and_anticipated_project_timing,
            129,
        ),
        circuit_counts = read_line_circuit_counts(
            inputs_workbook,
            2024,
            _ISP24_LINE_KEYS_BY_FLOW_PATH,
        ),
    )
end

# The table's labels name subregions and interconnectors; Line keys name the PLEXOS Lines.
# NOTE: The two CNSW-SNW limits are limits on one corridor, so both carry its counts.
const _ISP24_LINE_KEYS_BY_FLOW_PATH = Dict(
    "CQ-NQ" => ["CQ->NQ"],
    "CQ-GG" => ["CQ->GG"],
    "CQ-SQ" => ["SQ->CQ"],
    "NNSW-SQ (Queensland-New South Wales interconnector, or QNI )" => ["QNI North"],
    "NNSW-SQ (Terranora)" => ["Terranora"],
    "CNSW-NNSW" => ["QNI South"],
    "SNSW-CNSW" => ["VNI North"],
    "CNSW-SNW" => ["CNSW->SNW North", "CNSW->SNW South"],
    "VIC-SNSW" => ["VNI South"],
    "SNSW-CSA" => ["Project EnergyConnect"],
    "VIC-SESA (Heywood)" => ["Heywood"],
    "SESA-CSA" => ["SESA->CSA"],
    "VIC-CSA (Murraylink)" => ["Murraylink"],
    "VIC-TAS" => ["Basslink"],
)

function _read_isp2024_network_table(inputs_workbook, id, first_row)
    spec = source_spec(id, 2024)
    cells = read_xlsx_cells(inputs_workbook, spec)
    table = DataFrame(cells, Symbol.(getfield.(spec.columns, :name)))
    insertcols!(table, 1, :source_row => collect(first_row:(first_row+nrow(table)-1)))
    return table
end

# Baseline Line revisions from `Network Capability!B59:H65` and the project service dates
# at `B129:C141`. Project EnergyConnect's own Line stages are written separately in
# `normalize_isp2024_line_inputs`, because the uplift table gives only its 800 MW total.
#
# NOTE: The Waratah Super Battery (WSB) uplifts come from the "WSB + SIPS + Minor network
# augmentation" columns (rows 63-65): CNSW-SNW +910 MW forward, SNSW-CNSW +250 MW forward
# and CNSW-NNSW +300 MW reverse. The timing table dates them 1 August 2025 (rows 132-133),
# but all three 2024 ISP PLEXOS models apply them from 1 July 2025. ParseISP follows PLEXOS
# and dates them from the PLEXOS Line steps.
# The CNSW-SNW 910 MW includes the 250 MW minor network augmentation (column G), whose
# Bannaby-Sydney West uprating (note 2) relieves the Southern limit's constraining line
# (row 15). The Northern limit takes the remaining 660 MW. The 2026 ISP workbook states the
# same 660/250 MW split. The PLEXOS models rate one `CNSW-SNW` Line at the sum of both
# limits.
# NOTE: The workbook gives no end to the SIPS control, but all three 2024 ISP PLEXOS
# models remove its uplifts from 1 July 2030: CNSW-SNW -660 MW, SNSW-CNSW -250 MW and
# CNSW-NNSW reverse -300 MW. ParseISP follows PLEXOS (`model_ends`). The 250 MW minor
# augmentation remains.
const _ISP24_LINE_CAPACITY_REVISIONS = (
    # NOTE: All three 2024 ISP PLEXOS models raise the `V-SA` and `SESA-CSA` Lines from
    # 650 MW to 750 MW `Max Flow`/`Min Flow` on the Stage 2 service date in every
    # Timeslice state.
    (
        flow_path_label = "VIC-SESA",
        line_key = "Heywood",
        forward_column = Symbol("Project EnergyConnect forward (MW)"),
        reverse_column = Symbol("Project EnergyConnect reverse (MW)"),
        project_label = "Project EnergyConnect - Stage 2",
    ),
    (
        flow_path_label = "SESA-CSA",
        line_key = "SESA->CSA",
        forward_column = Symbol("Project EnergyConnect forward (MW)"),
        reverse_column = Symbol("Project EnergyConnect reverse (MW)"),
        project_label = "Project EnergyConnect - Stage 2",
    ),
    (
        flow_path_label = "CNSW - SNW",
        line_key = "CNSW->SNW North",
        forward_column = Symbol("WSB, SIPS and minor network augmentation forward (MW)"),
        forward_minus_column = Symbol("Minor network augmentation forward (MW)"),
        reverse_column = Symbol("WSB, SIPS and minor network augmentation reverse (MW)"),
        # Note 5: no reverse uplift is assumed.
        reverse_note_is_zero = true,
        project_label = "Waratah Super Battery Network Augmentations and SIPS Control",
        model_line = "CNSW-SNW",
        model_ends = true,
    ),
    (
        flow_path_label = "CNSW - SNW",
        line_key = "CNSW->SNW South",
        forward_column = Symbol("Minor network augmentation forward (MW)"),
        reverse_column = Symbol("Minor network augmentation reverse (MW)"),
        reverse_note_is_zero = true,
        project_label = "Waratah Super Battery Network Augmentation",
        model_line = "CNSW-SNW",
    ),
    (
        flow_path_label = "SNSW-CNSW",
        line_key = "VNI North",
        forward_column = Symbol("WSB, SIPS and minor network augmentation forward (MW)"),
        reverse_column = Symbol("WSB, SIPS and minor network augmentation reverse (MW)"),
        project_label = "Waratah Super Battery Network Augmentations and SIPS Control",
        model_line = "SNSW-CNSW",
        model_ends = true,
    ),
    (
        flow_path_label = "CNSW-NNSW",
        line_key = "QNI South",
        forward_column = Symbol("WSB, SIPS and minor network augmentation forward (MW)"),
        reverse_column = Symbol("WSB, SIPS and minor network augmentation reverse (MW)"),
        project_label = "Waratah Super Battery Network Augmentations and SIPS Control",
        model_line = "CNSW-NNSW",
        model_ends = true,
    ),
)

# NOTE: The 2024 ISP Step Change PLEXOS model changes no Line `Max Flow` or `Min Flow` for
# these timing-table projects, and they have neither an uplift column nor an augmentation
# option. Project EnergyConnect Stage 1 is the first dated stage of the `Project EnergyConnect`
# Line written in `normalize_isp2024_line_inputs`.
const _ISP24_COMMITTED_PROJECTS_WITHOUT_LINE = Set([
    "CopperString 2032 (QEJP Stage 4)",
    "Central-West Orana REZ Transmission Link ( Note 3)",
    "Far North Queensland REZ (Note 3)",
    "Mortlake Turn-In",
    "Koorangie Energy Storage System (KESS)",
    "Murray River REZ and Western Victoria REZ minor augmentations",
    "Victoria Central North REZ minor augmentations",
    "Western Renewables Link",
    "South West VIC REZ minor augmentations",
])

"""Normalise 2024 ISP Line rows and their Timeslice capacity states and dated revisions from source tables."""
function normalize_isp2024_line_inputs(sources::NamedTuple, buses::DataFrame)::NamedTuple
    line_defaults = _REDUCED_NETWORK_LINE_CONVENTION
    capability = sources.capability
    reliability = sources.reliability
    parsed_lines = DataFrame(
        name = String[],
        busA = String[],
        busB = String[],
        idbusA = Int64[],
        idbusB = Int64[],
        fwd_peak = Float64[],
        fwd_summer = Float64[],
        fwd_winter = Float64[],
        rev_peak = Float64[],
        rev_summer = Float64[],
        rev_winter = Float64[],
    )
    line_aliases = [
        "CQ->NQ",
        "CQ->GG",
        "SQ->CQ",
        "QNI North",
        "Terranora",
        "QNI South",
        # NOTE: The workbook lists CNSW-SNW as separate Northern and Southern limits
        # (`Network Capability` rows 14-15; note 7 allows two limits), while the 2024 ISP
        # PLEXOS models use one `CNSW-SNW` Line rated at their sum. ParseISP keeps the two
        # workbook limits because they are the more detailed source and let an outage
        # remove one limit without the other.
        "CNSW->SNW North",
        "CNSW->SNW South",
        "VNI North",
        "VNI South",
        "Heywood",
        "SESA->CSA",
        "Murraylink",
        "Basslink",
    ]
    # Keep the reliability lookup aligned with the transmission identities above.
    #! format: off
    reliability_by_alias = Dict(
        line_aliases[11] => reliability[1, :], # Heywood
        line_aliases[13] => reliability[2, :], # Murraylink
        line_aliases[14] => reliability[3, :], # Basslink
        line_aliases[4]  => reliability[4, :], # QNI North
        line_aliases[6]  => reliability[4, :],
    )  # QNI South
    #! format: on
    for a = 2:nrow(capability)
        bus_names = split(capability[a, 1], " ")
        length(bus_names) == 1 ? bus_names = split(capability[a, 1], "-") :
        bus_names = bus_names
        if length(bus_names) > 2
            deleteat!(bus_names, 2)
        end
        bus_from = string(bus_names[1])
        bus_to = string(bus_names[2])
        line_values = [
            string(bus_from, "->", bus_to),
            bus_from,
            bus_to,
            buses[buses[!, :name] .== bus_from, :id_bus][1],
            buses[buses[!, :name] .== bus_to, :id_bus][1],
        ]
        for b = 2:ncol(capability)
            capacity_mw = parse(
                Int64,
                replace(split(string(capability[a, b]), ['.', ' ', '\n'])[1], "," => ""),
            )
            append!(line_values, capacity_mw)
        end
        push!(parsed_lines, line_values)
    end

    line_rows = _empty_line_rows()
    for a = 1:nrow(parsed_lines)
        alias = line_aliases[a]
        push!(
            line_rows,
            merge(
                _line_row_defaults(line_defaults),
                (
                    output_order = a,
                    line_key = alias,
                    name = string(parsed_lines[a, :name]),
                    alias = alias,
                    tech = "DC",
                    bus_from = string(parsed_lines[a, :busA]),
                    bus_to = string(parsed_lines[a, :busB]),
                    capacity_mw = Float64(
                        maximum([
                            parsed_lines[a, :fwd_winter],
                            parsed_lines[a, :rev_winter],
                        ]),
                    ),
                    rvcap_mw = Float64(parsed_lines[a, :rev_winter]),
                    fwcap_mw = Float64(parsed_lines[a, :fwd_winter]),
                    fullout = Float64(
                        haskey(reliability_by_alias, alias) ?
                        reliability_by_alias[alias][3] : 0,
                    ),
                    mttrfull_hours = Float64(
                        haskey(reliability_by_alias, alias) ?
                        reliability_by_alias[alias][5] : 1,
                    ),
                ),
            ),
        )
    end

    bus_name_for_id(id_bus) = begin
        matches = buses[buses.id_bus .== id_bus, :name]
        isempty(matches) && throw(
            ArgumentError("Project EnergyConnect bus id $id_bus is absent from Bus output"),
        )
        string(matches[1])
    end
    push!(
        line_rows,
        merge(
            _line_row_defaults(line_defaults),
            (
                output_order = nrow(line_rows) + 1,
                line_key = "Project EnergyConnect",
                name = "SNSW->CSA",
                alias = "Project EnergyConnect",
                tech = "DC",
                bus_from = bus_name_for_id(8),
                bus_to = bus_name_for_id(11),
                capacity_mw = 800.0,
                rvcap_mw = 800.0,
                fwcap_mw = 800.0,
            ),
        ),
    )
    states = DataFrame(
        line_key = String[],
        state = Symbol[],
        fwcap_mw = Float64[],
        rvcap_mw = Float64[],
    )
    for a = 1:nrow(parsed_lines),
        (state, fw, rv) in (
            (:peak, :fwd_peak, :rev_peak),
            (:summer, :fwd_summer, :rev_summer),
            (:winter, :fwd_winter, :rev_winter),
        )

        push!(
            states,
            (
                line_aliases[a],
                state,
                Float64(parsed_lines[a, fw]),
                Float64(parsed_lines[a, rv]),
            ),
        )
    end
    # Project EnergyConnect has no capacity before commissioning; its stages are dated
    # revisions applied in every Timeslice state.
    for state in (:peak, :summer, :winter)
        push!(states, ("Project EnergyConnect", state, 0.0, 0.0))
    end
    # NOTE: The workbook gives only Project EnergyConnect's 800 MW total. ParseISP follows the
    # `EnergyConnect` Line of all three 2024 ISP PLEXOS models: stages of 150, 350 and 300 MW
    # in every Timeslice state, dated from that Line's steps.
    revisions = vcat(
        DataFrame(
            line_key = "Project EnergyConnect",
            date = Union{Missing,DateTime}[missing, missing, missing],
            model_line = "EnergyConnect",
            state = Union{Missing,Symbol}[missing, missing, missing],
            fwcap_delta_mw = [150.0, 350.0, 300.0],
            rvcap_delta_mw = [150.0, 350.0, 300.0],
            n_tl_delta = [0, 0, 0],
            n_cir_delta = [0, 0, 0],
            source_row = Union{Missing,Int}[missing, missing, missing],
        ),
        normalize_line_capacity_revisions(
            sources.uplift,
            sources.committed_projects;
            revisions = _ISP24_LINE_CAPACITY_REVISIONS,
            count_deltas = sources.circuit_counts.post,
        ),
        vni_sips_expiry_revision("VNI South"),
    )
    assign_line_circuit_counts!(line_rows, sources.circuit_counts.counts)
    return (rows = line_rows, capacity_states = states, revisions = revisions)
end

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

        # Project EnergyConnect is represented SNSW -> SA in the reduced network.
        line_values = [
            split(string(augmentation_options[a, 4]), ['(', '\n'])[1],
            bus_from,                                                                     # BUS_FROM_NAME
            bus_to,                                                                 # BUS_TO_NAME
            buses[buses[!, :name] .== bus_from, :id_bus][1],                                 # BUS_FROM_ID
            buses[buses[!, :name] .== bus_to, :id_bus][1],                                 # BUS_TO_ID
            ParseISP.flow2num(split(string(augmentation_options[a, 7]), ['(', '\n'])[1]),    # FWD POWER
            ParseISP.flow2num(split(string(augmentation_options[a, 8]), ['(', '\n'])[1]),    # REV POWER
            ParseISP.inv2num(split(string(augmentation_options[a, 9]), ['(', '\n'])),       # INDICATIVE_COST_ESTIMATE
            ParseISP.lead2year(split(string(augmentation_options[a, 13]), ['(', '\n'])[1]),    # LEAD TIME
            augmentation_options[a, 5],                                                     # AUGMENTATION DESCRIPTION
        ]
        push!(parsed_options, line_values)
    end

    # Non-network options are deactivated because they have no investment-cost information.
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
        active = !(parsed_options[a, :name] in ("SQ-CQ Option 3", "NNSW–SQ Option 3"))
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
    cdp::AbstractString = "CDP14",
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
