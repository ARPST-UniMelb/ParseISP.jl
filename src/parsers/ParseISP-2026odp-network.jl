"""Read 2026 flow-path augmentation options, filling down merged flow-path labels only.
Retain all other missing values; do not map buses or project outputs."""
function read_isp2026_flow_path_augmentation_options(inputs_workbook::ISP2026InputsWorkbook)
    spec = source_spec(:flow_path_augmentation_options, 2026)
    cells = read_xlsx_cells(inputs_workbook, spec)
    table = DataFrame([Symbol(name) => Any[] for name in getfield.(spec.columns, :name)])
    source_rows = Int[]
    current_flow_path = missing

    for row in axes(cells, 1)
        if all(ismissing, cells[row, :])
            current_flow_path = missing
            continue
        end

        option = _isp_cell_text(cells[row, 4])
        (isempty(option) || option == "Option name") && continue

        flow_path = cells[row, 1]
        isempty(_isp_cell_text(flow_path)) || (current_flow_path = flow_path)

        values = Any[cells[row, column] for column in axes(cells, 2)]
        values[1] = current_flow_path
        push!(table, values)
        push!(source_rows, row + 10)
    end

    insertcols!(table, 1, :source_row => source_rows)
    return table
end

"""
Resolve an augmentation `Flow path` such as `CQ-NQ` to its two reduced-network Bus
endpoints. 2026 ISP Bus names contain no hyphen, so the split is unambiguous.
"""
function _isp2026_augmentation_flow_path_endpoints(flow_path::AbstractString, source_row)
    parts = String.(split(flow_path, '-'; limit = 2))
    length(parts) == 2 && all(in(_ISP26_BUS_NAMES), parts) && parts[1] != parts[2] || throw(
        ArgumentError(
            "2026 ISP flow-path augmentation option `$(flow_path)` at source row " *
            "$(source_row) does not resolve to two distinct Bus endpoints.",
        ),
    )
    return (bus_from = parts[1], bus_to = parts[2])
end

"""Resolve AC/DC from an exact baseline flow-path match, otherwise require one technology across all baseline Lines on the same directed endpoints."""
function _isp2026_augmentation_flow_path_tech(
    bus_from::AbstractString,
    bus_to::AbstractString,
    flow_path,
    source_row,
)
    exact = findfirst(row -> row.source_name == flow_path, ISP26_LINE_CONVENTION)
    exact === nothing || return String(ISP26_LINE_CONVENTION[exact].tech)

    techs = unique(
        String(row.tech) for
        row in ISP26_LINE_CONVENTION if row.bus_from == bus_from && row.bus_to == bus_to
    )
    length(techs) == 1 || throw(
        ArgumentError(
            "2026 ISP flow-path augmentation option `$(flow_path)` at source row " *
            "$(source_row) has no unambiguous baseline technology for endpoints " *
            "`$(bus_from)`-`$(bus_to)`; a genuinely new corridor needs an explicit " *
            "source-backed technology before it can be represented.",
        ),
    )
    return only(techs)
end

"""Normalise augmentation identities: `(Flow path, Option name)` defines `line_key` as
`NL_<from>_<to>_<option>`, such as `NL_CQ_NQ_OPTION_3` for `CQ-NQ Option 3`; `Flow path` defines
endpoints. The catalogue omits technology, so use the matching baseline corridor."""
function normalize_isp2026_line_augmentation_options(table::DataFrame)::DataFrame
    required = (
        :source_row,
        Symbol("Flow path"),
        Symbol("Option name"),
        Symbol("Augmentation description"),
        Symbol("Forward increase (MW)"),
        Symbol("Reverse increase (MW)"),
    )
    _require_columns(table, required, "2026 ISP flow-path augmentation options")

    seen_keys = Dict{String,Int}()
    rows = NamedTuple[]
    for row in eachrow(table)
        source_row = Int(row.source_row)
        flow_path = _isp_cell_text(row[Symbol("Flow path")])
        isempty(flow_path) && throw(
            ArgumentError(
                "2026 ISP flow-path augmentation option is missing its Flow path at source row " *
                "$(source_row).",
            ),
        )
        endpoints = _isp2026_augmentation_flow_path_endpoints(flow_path, source_row)
        tech = _isp2026_augmentation_flow_path_tech(
            endpoints.bus_from,
            endpoints.bus_to,
            flow_path,
            source_row,
        )

        option_name = _isp_cell_text(row[Symbol("Option name")])
        isempty(option_name) && throw(
            ArgumentError(
                "2026 ISP flow-path augmentation option is missing its Option name at source row " *
                "$(source_row).",
            ),
        )

        # Most option names repeat their flow path, as in `CQ-NQ Option 3`.
        flow_path_key = _line_augmentation_sanitized_key(flow_path)
        option_key =
            chopprefix(_line_augmentation_sanitized_key(option_name), flow_path_key * "_")
        line_key = "NL_$(flow_path_key)_$(option_key)"
        haskey(seen_keys, line_key) && throw(
            ArgumentError(
                "2026 ISP flow-path augmentation options have duplicate stable key `$(line_key)` " *
                "(Flow path `$(flow_path)`, Option name `$(option_name)`) at source rows " *
                "$(seen_keys[line_key]) and $(source_row).",
            ),
        )
        seen_keys[line_key] = source_row

        # TODO: Parse capacity-planning fields (indicative capex, annual O&M, lead time,
        # earliest in-service date) for both editions once planning outputs are designed.
        push!(
            rows,
            (
                source_row = source_row,
                line_key = line_key,
                flow_path = flow_path,
                option_name = option_name,
                bus_from = endpoints.bus_from,
                bus_to = endpoints.bus_to,
                tech = tech,
                description = row[Symbol("Augmentation description")],
                forward_increase_mw = _isp_capacity_value(
                    row[Symbol("Forward increase (MW)")],
                    "forward increase",
                    source_row,
                    nonnegative = true,
                ),
                reverse_increase_mw = _isp_capacity_value(
                    row[Symbol("Reverse increase (MW)")],
                    "reverse increase",
                    source_row,
                    nonnegative = true,
                ),
            ),
        )
    end
    return DataFrame(rows)
end

# NOTE: `Flow path augmentation options!I12` applies each option's increase to every
# season, so SQ-CQ Option 7 (+685 MW forward) would take the 850 MW winter base to 1,535 MW.
# All three 2026 ISP PLEXOS models give SQ-CQ 1,100 MW in every season after the project,
# and ParseISP follows them. The project restores the network that the 2024 IASR rated at
# 1,100 MW in every season with the same Blackwall-South Pine constraint, and A5 p. 54
# footnote 108 gives 1,100 MW after its completion. Other seasons keep the IASR increase.
const _ISP26_OPTION_SEASONAL_INCREASES =
    Dict("NL_SQ_CQ_OPTION_7" => (winter = (fwcap_mw = 250.0, rvcap_mw = 0.0),))

# Committed and anticipated projects in `Network capability!B139:C148` that are rows of
# the augmentation catalogue rather than uplift-table columns. Each is built on its service
# date in every scenario and is not an investment candidate.
const _ISP26_COMMITTED_LINE_BUILDS = Dict(
    "Project Marinus Stage 1" => "TAS-SEV Option 1 (Project Marinus Stage 1)",
    # NOTE: New England REZ is anticipated (2026 ISP Table 1 footnote D) and Core `Timings`
    # also builds CNSW-NNSW Option 1 in the ODP. ParseISP builds it once, on the timing-table
    # date that all three PLEXOS models use.
    "New England REZ Network Infrastructure Project" => "CNSW-NNSW Option 1",
)

# These committed projects are represented as dated baseline-Line revisions.
const _ISP26_LINE_AUGMENTATION_EXCLUSIONS = (
# The released workbook includes the embedded newline in this option name.
    (flow_path = "SNSW-CNSW", option_name = "SNSW-CNSW Option 1\n(HumeLink)"),)

# Options whose counts `_option_circuit_counts` leaves missing, or reads as crossing the
# flow path when they do not. Each NOTE names the works that cross the boundary; the rest
# lie inside one sub-region.
const _ISP26_OPTION_CIRCUIT_COUNTS = Dict(
    # NOTE: Stanwell-Broadsound lies inside CQ.
    "NL_CQ_NQ_OPTION_3" => (n_tl = 0, n_cir = 0),
    # NOTE: Adds a double-circuit Broadsound-Nebo line and removes the single-circuit
    # Bouldercombe-Nebo (#821) and Broadsound-Nebo (#834) lines.
    "NL_CQ_NQ_OPTION_4" => (n_tl = -1, n_cir = 0),
    # NOTE: Adds double-circuit Calvale-Calliope River and Bouldercombe-Larcom Creek lines and
    # removes the single-circuit Bouldercombe-Calliope River line (#812).
    "NL_CQ_GG_OPTION_1" => (n_tl = 1, n_cir = 3),
    # NOTE: Gladstone West lies in CQ ("Gladstone West (CQ)" in SQ-CQ Option 3). Adds the
    # double-circuit Gladstone West-Calliope River and Gladstone West-Larcom Creek sections; #812
    # keeps crossing from Gladstone West to Calliope River.
    "NL_CQ_GG_OPTION_2" => (n_tl = 2, n_cir = 4),
    # NOTE: Decommissions the crossing Gladstone West-Calliope River section of #812; Calliope
    # River-Larcom Creek lies inside GG.
    "NL_CQ_GG_OPTION_3" => (n_tl = -1, n_cir = -1),
    # NOTE: Calliope River-Wurdong lies inside GG.
    "NL_CQ_GG_OPTION_4" => (n_tl = 0, n_cir = 0),
    # NOTE: The Halys-Auburn River-Calvale route crosses once; Calvale-Gladstone West lies
    # inside CQ.
    "NL_SQ_CQ_OPTION_3" => (n_tl = 1, n_cir = 2),
    # NOTE: Blackwall, Karana Downs, South Pine, and Rocklea lie inside SQ.
    "NL_SQ_CQ_OPTION_7" => (n_tl = 0, n_cir = 0),
    # NOTE: The Boggabri-Halys HVDC link crosses; Boggabri-Tamworth lies inside NNSW.
    "NL_NNSW_SQ_OPTION_4" => (n_tl = 1, n_cir = 1),
    # NOTE: The Central A and Central B double-circuit lines to Bayswater South cross; the
    # other lines join hubs inside NNSW.
    "NL_CNSW_NNSW_OPTION_1" => (n_tl = 2, n_cir = 4),
    # NOTE: The Bayswater-Hub 5 HVDC link crosses; Hub 5-Armidale lies inside NNSW.
    "NL_CNSW_NNSW_OPTION_4" => (n_tl = 1, n_cir = 1),
    # NOTE: The Wollar-Boggabri HVDC link crosses; Boggabri-Tamworth lies inside NNSW.
    "NL_CNSW_NNSW_OPTION_5" => (n_tl = 1, n_cir = 1),
    # NOTE: The double-circuit Bannaby-South Creek line crosses; the South Creek-Sydney West
    # rebuild lies inside SNW.
    "NL_CNSW_SNW_OPTION_3_STAGE_1" => (n_tl = 1, n_cir = 2),
    # NOTE: The double-circuit Bannaby-South Creek line crosses; the South Creek-Sydney West
    # rebuild lies inside SNW.
    "NL_CNSW_SNW_OPTION_4" => (n_tl = 1, n_cir = 2),
    # NOTE: The double-circuit Eraring-Bayswater and single-circuit Liddell-Newcastle lines
    # cross; the Vales Point and Eraring-Newcastle lines lie inside SNW.
    "NL_CNSW_SNW_OPTION_6A" => (n_tl = 2, n_cir = 3),
    # NOTE: The double-circuit Eraring-Bayswater line crosses; Richmond Vale, Vales Point,
    # Munmorah, and Newcastle lie inside SNW.
    "NL_CNSW_SNW_OPTION_6B" => (n_tl = 1, n_cir = 2),
    # NOTE: The double-circuit Bulgana-Tragowel-Dinawan line crosses; the Dinawan, Gugaa, and
    # Wagga Wagga works lie inside SNSW.
    "NL_WNV_SNSW_OPTION_1_VNI_WEST" => (n_tl = 1, n_cir = 2),
    # NOTE: The HVDC link crosses; the 220 kV works lie inside TAS.
    "NL_TAS_SEV_OPTION_1_PROJECT_MARINUS_STAGE_1" => (n_tl = 1, n_cir = 1),
    # NOTE: The HVDC link crosses; the 220 kV works lie inside TAS.
    "NL_TAS_SEV_OPTION_2_PROJECT_MARINUS_STAGE_2" => (n_tl = 1, n_cir = 1),
    # NOTE: The HVDC link crosses; the 220 kV works lie inside TAS.
    "NL_TAS_SEV_OPTION_2A_PROJECT_MARINUS_STAGE_2A" => (n_tl = 1, n_cir = 1),
    # NOTE: The double-circuit Bundey North-Yunta-Narcoona East line crosses; Narcoona
    # East-Narcoona lies inside NSA.
    "NL_CSA_NSA_OPTION_3" => (n_tl = 1, n_cir = 2),
    # NOTE: One double-circuit Bundey-Yunta-Narcoona line; Stage 2 re-connects it for 500 kV.
    "NL_CSA_NSA_OPTION_4_STAGE_1" => (n_tl = 1, n_cir = 2),
    # NOTE: Geelong-Moorabool keeps its lines; the Deer Park and Keilor works lie inside MEL.
    "NL_MEL_WNV_OPTION_1" => (n_tl = 0, n_cir = 0),
    # NOTE: Adds a third Geelong-Moorabool line without stating its circuits; the Deer Park
    # and Keilor works lie inside MEL.
    "NL_MEL_WNV_OPTION_2" => (n_tl = 1, n_cir = missing),
    # NOTE: The double-circuit Moorabool-Truganina line crosses; the Truganina, Sydenham, Deer
    # Park, and Keilor works lie inside MEL.
    "NL_MEL_WNV_OPTION_3" => (n_tl = 1, n_cir = 2),
    # NOTE: Hazelwood and Yallourn both lie in SEV.
    "NL_SEV_MEL_OPTION_5" => (n_tl = 0, n_cir = 0),
)

# NOTE: HumeLink is a committed uplift of the SNSW-CNSW flow-path Line rather than an option
# row. Of its three new 500 kV circuits (SNSW-CNSW Option 1 in `Flow path augmentation
# options`), Maragle-Bannaby and Gugaa-Bannaby cross the boundary; Maragle-Gugaa and the
# Gugaa-Wagga Wagga line lie inside SNSW.
const _ISP26_COMMITTED_COUNT_DELTAS =
    Dict(("BASE_SNSW_CNSW", "Humelink") => (n_tl = 2, n_cir = 2))

"""Append positive-capacity options as independent Lines with normalised endpoints/technology.
Committed builds are not investment candidates. Use reduced-network geometry defaults because
the catalogue gives no candidate geometry."""
function build_isp2026_line_augmentation_mapping(options::DataFrame)::DataFrame
    excluded = Set(
        (String(row.flow_path), String(row.option_name)) for
        row in _ISP26_LINE_AUGMENTATION_EXCLUSIONS
    )
    committed = Set(_line_augmentation_sanitized_key.(values(_ISP26_COMMITTED_LINE_BUILDS)))
    row_defaults = _line_row_defaults()
    normalized = _empty_line_rows()
    for row in eachrow(sort(options, :source_row))
        (String(row.flow_path), String(row.option_name)) in excluded && continue
        fwcap_mw = coalesce(row.forward_increase_mw, 0.0)
        rvcap_mw = coalesce(row.reverse_increase_mw, 0.0)
        (fwcap_mw > 0.0 || rvcap_mw > 0.0) || continue
        counts = get(
            () -> _option_circuit_counts(row.description),
            _ISP26_OPTION_CIRCUIT_COUNTS,
            String(row.line_key),
        )
        push!(
            normalized,
            merge(
                row_defaults,
                (
                    output_order = 19 + nrow(normalized),
                    line_key = String(row.line_key),
                    name = String(row.option_name),
                    alias = String(row.line_key),
                    tech = String(row.tech),
                    bus_from = String(row.bus_from),
                    bus_to = String(row.bus_to),
                    capacity_mw = max(fwcap_mw, rvcap_mw),
                    fwcap_mw = fwcap_mw,
                    rvcap_mw = rvcap_mw,
                    investment = !(
                        _line_augmentation_sanitized_key(String(row.option_name)) in
                        committed
                    ),
                    active = true,
                    n_tl = counts.n_tl,
                    n_cir = counts.n_cir,
                    source_row = Int(row.source_row),
                ),
            ),
        )
    end
    return normalized
end

"""Read one core scenario's `Timings` buildout schedule, one row per selected development-path
option per CDP. It keeps every published CDP, and `build_isp2026_line_buildout_events` selects
one CDP, the ODP by default."""
read_isp2026_core_timings(core::ISP2026CoreWorkbook) = _read_isp2026_core_table(
    core,
    Symbol("core_timings_$(core.scenario_id)"),
    _read_core_timings_table,
)

"""Normalise Core `Timings` for ODP augmentation Lines using punctuation-insensitive canonical option names.
Each positive-capacity Line gets one `built=true` event per scenario; duplicate `(scenario, line_key)` events fail."""
function build_isp2026_line_buildout_events(
    timings_by_scenario,
    options::DataFrame,
    modelled_line_keys;
    cdp::AbstractString = _ISP26_ODP,
)::DataFrame
    return build_line_buildout_events(
        timings_by_scenario,
        (row.option_name => row.line_key for row in eachrow(options)),
        modelled_line_keys;
        cdp,
    )
end

function build_isp2026_committed_line_buildout_events(
    committed_projects::DataFrame,
    options::DataFrame,
    scenarios,
)::DataFrame
    return build_committed_line_buildout_events(
        committed_projects,
        (row.option_name => row.line_key for row in eachrow(options)),
        scenarios;
        builds = _ISP26_COMMITTED_LINE_BUILDS,
        revised_projects = Set(row.project_label for row in _ISP26_LINE_CAPACITY_REVISIONS),
        no_line_effect = _ISP26_COMMITTED_PROJECTS_WITHOUT_LINE,
    )
end

# PLEXOS corridor Line of each augmentation `Flow path` whose name differs; other flow
# paths share their PLEXOS Line name.
const _ISP26_PLEXOS_LINE_BY_FLOW_PATH = Dict(
    "NNSW-SQ" => "NSW1-QLD1",
    "WNV-SNSW" => "VIC1-NSW1",
    "TAS-SEV" => "Marinus",
    "WNV-SESA" => "V-SA",
)

"""Return `line_key => PLEXOS corridor Line` for the 2026 augmentation options."""
isp2026_model_lines(options::DataFrame) = Dict(
    String(row.line_key) => get(
        _ISP26_PLEXOS_LINE_BY_FLOW_PATH,
        String(row.flow_path),
        String(row.flow_path),
    ) for row in eachrow(options)
)
