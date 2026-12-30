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
        uplift = _read_network_table(
            inputs_workbook,
            :network_capability_notional_transfer_capability_uplift,
            2024,
        ),
        committed_projects = _read_network_table(
            inputs_workbook,
            :network_capability_committed_and_anticipated_project_timing,
            2024,
        ),
        circuit_counts = read_line_circuit_counts(
            inputs_workbook,
            2024,
            _ISP24_LINE_KEYS_BY_FLOW_PATH,
        ),
    )
end

function _isp2024_line_capacity(value, column, source_row)
    ismissing(value) &&
        throw(ArgumentError("Missing 2024 ISP $(column) at source row $(source_row)."))
    parsed =
        _isp_capacity_value(value, "2024 ISP $(column)", source_row; nonnegative = true)
    parsed === missing && throw(
        ArgumentError("Invalid 2024 ISP $(column) `$(value)` at source row $(source_row)."),
    )
    return parsed
end

function normalize_isp2024_line_inputs(sources::NamedTuple, buses::DataFrame)::NamedTuple
    line_defaults = _REDUCED_NETWORK_LINE_CONVENTION
    capability = sources.capability
    reliability = sources.reliability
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
    # NOTE: `Transmission Reliability` applies to inter-regional transfer only (NER 3.9.3C;
    # 2023 IASR §3.10.11). QNI maps only to the NSW-QLD border line `QNI North` (`NNSW-SQ`)
    # and not intra-regional `QNI South` (`CNSW-NNSW`), avoiding independent double-counting
    # across two serial lines.
    #! format: off
    reliability_by_alias = Dict(
        line_aliases[11] => reliability[1, :], # Heywood
        line_aliases[13] => reliability[2, :], # Murraylink
        line_aliases[14] => reliability[3, :], # Basslink
        line_aliases[4]  => reliability[4, :], # QNI North
    )
    #! format: on
    # Each row names its buses as `from-to` or `from to`, then gives forward peak, summer and
    # winter limits, then reverse limits, in MW.
    line_rows = _empty_line_rows()
    states = DataFrame(
        line_key = String[],
        state = Symbol[],
        fwcap_mw = Float64[],
        rvcap_mw = Float64[],
    )
    for (output_order, a) in enumerate(2:nrow(capability))
        names_ = split(capability[a, 1], " ")
        length(names_) == 1 && (names_ = split(capability[a, 1], "-"))
        length(names_) > 2 && deleteat!(names_, 2)
        bus_from, bus_to = string(names_[1]), string(names_[2])
        fw_peak, fw_summer, fw_winter, rv_peak, rv_summer, rv_winter = (
            _isp2024_line_capacity(capability[a, col], label, a) for (col, label) in (
                (2, "forward peak (MW)"),
                (3, "forward summer (MW)"),
                (4, "forward winter (MW)"),
                (5, "reverse peak (MW)"),
                (6, "reverse summer (MW)"),
                (7, "reverse winter (MW)"),
            )
        )
        alias = line_aliases[output_order]
        outage = get(reliability_by_alias, alias, nothing)
        push!(
            line_rows,
            merge(
                _line_row_defaults(line_defaults),
                (
                    output_order = output_order,
                    line_key = alias,
                    name = "$(bus_from)->$(bus_to)",
                    alias = alias,
                    tech = "DC",
                    bus_from = bus_from,
                    bus_to = bus_to,
                    capacity_mw = max(fw_winter, rv_winter),
                    rvcap_mw = rv_winter,
                    fwcap_mw = fw_winter,
                    fullout = Float64(outage === nothing ? 0 : outage[3]),
                    mttrfull_hours = Float64(outage === nothing ? 1 : outage[5]),
                ),
            ),
        )
        for (state, fw, rv) in (
            (:peak, fw_peak, rv_peak),
            (:summer, fw_summer, rv_summer),
            (:winter, fw_winter, rv_winter),
        )
            push!(states, (alias, state, fw, rv))
        end
    end

    for bus_name in ("SNSW", "CSA")
        any(isequal(bus_name), buses.name) || throw(
            ArgumentError(
                "Project EnergyConnect bus $(bus_name) is absent from Bus output",
            ),
        )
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
                bus_from = "SNSW",
                bus_to = "CSA",
                capacity_mw = 800.0,
                rvcap_mw = 800.0,
                fwcap_mw = 800.0,
            ),
        ),
    )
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
