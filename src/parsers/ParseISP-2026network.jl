# NOTE: These IDs are ParseISP's internal numbering, reused for the 2026 ISP
# Bus contract; they are not an AEMO-published 2026 area-ID source.
# Bus output_order is ParseISP's preservation-first area -> bus contract. It
# keeps the 2024 area IDs and surviving subregion order, then places the 2026
# VIC split and new SA subregion deterministically. It is not a source
# worksheet row order.
# AEMO 2026 ISP Inputs and Assumptions, `Network representation!B26:D41`,
# defines bus identities, aliases, regions, and reference substations.
# Coordinates locate those substations in Geoscience Australia's National
# Electricity Infrastructure layer (GDA2020), DOI 10.26186/150022:
# https://services.ga.gov.au/gis/rest/services/Electricity_Infrastructure/MapServer/0.
# CSA uses Torrens Island A; ElectraNet's 2024-2028 isolator risk report
# corroborates that the AEMO 66 kV reference equipment is at Torrens Island A.
const ISP26_BUS_CONVENTION = (
    (
        output_order = 1,
        name = "NQ",
        alias = "Northern Queensland",
        nem_region = "QLD",
        reference_node = "Ross 275 kV",
        active = true,
        latitude = -19.40447583,
        longitude = 146.72660944,
        id_area = AREA_ID_BY_NAME.QLD,
    ),
    (
        output_order = 2,
        name = "CQ",
        alias = "Central Queensland",
        nem_region = "QLD",
        reference_node = "Broadsound 275 kV",
        active = true,
        latitude = -22.82070323,
        longitude = 149.40396673,
        id_area = AREA_ID_BY_NAME.QLD,
    ),
    (
        output_order = 3,
        name = "GG",
        alias = "Gladstone Grid",
        nem_region = "QLD",
        reference_node = "Calliope River 275 kV",
        active = true,
        latitude = -23.85591742,
        longitude = 151.19238386,
        id_area = AREA_ID_BY_NAME.QLD,
    ),
    (
        output_order = 4,
        name = "SQ",
        alias = "Southern Queensland",
        nem_region = "QLD",
        reference_node = "South Pine 275 kV",
        active = true,
        latitude = -27.32353959,
        longitude = 152.97009811,
        id_area = AREA_ID_BY_NAME.QLD,
    ),
    (
        output_order = 5,
        name = "NNSW",
        alias = "Northern New South Wales",
        nem_region = "NSW",
        reference_node = "Armidale 330 kV",
        active = true,
        latitude = -30.53268609,
        longitude = 151.71300103,
        id_area = AREA_ID_BY_NAME.NSW,
    ),
    (
        output_order = 6,
        name = "CNSW",
        alias = "Central New South Wales",
        nem_region = "NSW",
        reference_node = "Wellington 330 kV",
        active = true,
        latitude = -32.52715739,
        longitude = 148.96317058,
        id_area = AREA_ID_BY_NAME.NSW,
    ),
    (
        output_order = 7,
        name = "SNW",
        alias = "Sydney, Newcastle, Wollongong",
        nem_region = "NSW",
        reference_node = "Sydney West 330 kV",
        active = true,
        latitude = -33.81606379,
        longitude = 150.82795192,
        id_area = AREA_ID_BY_NAME.NSW,
    ),
    (
        output_order = 8,
        name = "SNSW",
        alias = "Southern NSW",
        nem_region = "NSW",
        reference_node = "Canberra 330 kV",
        active = true,
        latitude = -35.21877263,
        longitude = 148.99633658,
        id_area = AREA_ID_BY_NAME.NSW,
    ),
    (
        output_order = 9,
        name = "MEL",
        alias = "Greater Melbourne and Geelong",
        nem_region = "VIC",
        reference_node = "Thomastown 66 kV",
        active = true,
        latitude = -37.69368593,
        longitude = 145.00993492,
        id_area = AREA_ID_BY_NAME.VIC,
    ),
    (
        output_order = 10,
        name = "SEV",
        alias = "South East Victoria",
        nem_region = "VIC",
        reference_node = "Hazelwood 500 kV",
        active = true,
        latitude = -38.28115895,
        longitude = 146.42834713,
        id_area = AREA_ID_BY_NAME.VIC,
    ),
    (
        output_order = 11,
        name = "WNV",
        alias = "West and North Victoria",
        nem_region = "VIC",
        reference_node = "Moorabool 220 kV",
        active = true,
        latitude = -38.03698679,
        longitude = 144.29681453,
        id_area = AREA_ID_BY_NAME.VIC,
    ),
    (
        output_order = 12,
        name = "TAS",
        alias = "Tasmania",
        nem_region = "TAS",
        reference_node = "George Town 220 kV",
        active = true,
        latitude = -41.12855450,
        longitude = 146.88533268,
        id_area = AREA_ID_BY_NAME.TAS,
    ),
    (
        output_order = 13,
        name = "CSA",
        alias = "Central South Australia",
        nem_region = "SA",
        reference_node = "Torrens Island 66 kV",
        active = true,
        latitude = -34.80784814,
        longitude = 138.52315881,
        id_area = AREA_ID_BY_NAME.SA,
    ),
    (
        output_order = 14,
        name = "SESA",
        alias = "South East South Australia",
        nem_region = "SA",
        reference_node = "South East 132 kV",
        active = true,
        latitude = -37.73334959,
        longitude = 140.84043367,
        id_area = AREA_ID_BY_NAME.SA,
    ),
    (
        output_order = 15,
        name = "NSA",
        alias = "Northern South Australia",
        nem_region = "SA",
        reference_node = "Davenport 275 kV",
        active = true,
        latitude = -32.53699598,
        longitude = 137.81300750,
        id_area = AREA_ID_BY_NAME.SA,
    ),
)
const _ISP26_BUS_NAMES = getfield.(ISP26_BUS_CONVENTION, :name)
const _ISP26_BUS_NEM_REGION =
    Dict(String(row.name) => String(row.nem_region) for row in ISP26_BUS_CONVENTION)

_isp2026_ordered_buses() = sort(collect(ISP26_BUS_CONVENTION); by = row -> row.output_order)

function _build_isp2026_bus_rows()
    rows = _empty_bus_rows()
    for row in _isp2026_ordered_buses()
        push!(
            rows,
            (
                output_order = row.output_order,
                name = row.name,
                alias = row.alias,
                active = row.active,
                latitude = row.latitude,
                longitude = row.longitude,
                id_area = row.id_area,
                source_row = missing,
            ),
        )
    end
    return rows
end

# NOTE: Line output_order follows the 18 baseline flow paths in
# `Network capability!B8:B25`.
const ISP26_LINE_CONVENTION = (
    (
        output_order = 1,
        source_name = "CQ-NQ",
        line_key = "BASE_CQ_NQ",
        bus_from = "CQ",
        bus_to = "NQ",
        tech = "AC",
    ),
    (
        output_order = 2,
        source_name = "CQ-GG",
        line_key = "BASE_CQ_GG",
        bus_from = "CQ",
        bus_to = "GG",
        tech = "AC",
    ),
    (
        output_order = 3,
        source_name = "SQ-CQ",
        line_key = "BASE_SQ_CQ",
        bus_from = "SQ",
        bus_to = "CQ",
        tech = "AC",
    ),
    (
        output_order = 4,
        source_name = "NNSW-SQ",
        line_key = "BASE_NNSW_SQ",
        bus_from = "NNSW",
        bus_to = "SQ",
        tech = "AC",
    ),
    (
        output_order = 5,
        source_name = "NNSW-SQ (Terranora)",
        line_key = "BASE_NNSW_SQ_TERRANORA",
        bus_from = "NNSW",
        bus_to = "SQ",
        tech = "DC",
    ),
    (
        output_order = 6,
        source_name = "CNSW-NNSW",
        line_key = "BASE_CNSW_NNSW",
        bus_from = "CNSW",
        bus_to = "NNSW",
        tech = "AC",
    ),
    (
        output_order = 7,
        source_name = "CNSW-SNW-NTH",
        line_key = "BASE_CNSW_SNW_NTH",
        bus_from = "CNSW",
        bus_to = "SNW",
        tech = "AC",
    ),
    (
        output_order = 8,
        source_name = "CNSW-SNW-STH",
        line_key = "BASE_CNSW_SNW_STH",
        bus_from = "CNSW",
        bus_to = "SNW",
        tech = "AC",
    ),
    (
        output_order = 9,
        source_name = "SNSW-CNSW",
        line_key = "BASE_SNSW_CNSW",
        bus_from = "SNSW",
        bus_to = "CNSW",
        tech = "AC",
    ),
    (
        output_order = 10,
        source_name = "SNSW-CSA",
        line_key = "BASE_SNSW_CSA",
        bus_from = "SNSW",
        bus_to = "CSA",
        tech = "AC",
    ),
    (
        output_order = 11,
        source_name = "WNV-SNSW",
        line_key = "BASE_WNV_SNSW",
        bus_from = "WNV",
        bus_to = "SNSW",
        tech = "AC",
    ),
    (
        output_order = 12,
        source_name = "MEL-WNV",
        line_key = "BASE_MEL_WNV",
        bus_from = "MEL",
        bus_to = "WNV",
        tech = "AC",
    ),
    (
        output_order = 13,
        source_name = "SEV-MEL",
        line_key = "BASE_SEV_MEL",
        bus_from = "SEV",
        bus_to = "MEL",
        tech = "AC",
    ),
    (
        output_order = 14,
        source_name = "TAS-SEV",
        line_key = "BASE_TAS_SEV",
        bus_from = "TAS",
        bus_to = "SEV",
        tech = "DC",
    ),
    (
        output_order = 15,
        source_name = "WNV-SESA",
        line_key = "BASE_WNV_SESA",
        bus_from = "WNV",
        bus_to = "SESA",
        tech = "AC",
    ),
    (
        output_order = 16,
        source_name = "WNV-CSA (Murraylink)",
        line_key = "BASE_WNV_CSA_MURRAYLINK",
        bus_from = "WNV",
        bus_to = "CSA",
        tech = "DC",
    ),
    (
        output_order = 17,
        source_name = "SESA-CSA",
        line_key = "BASE_SESA_CSA",
        bus_from = "SESA",
        bus_to = "CSA",
        tech = "AC",
    ),
    (
        output_order = 18,
        source_name = "CSA-NSA",
        line_key = "BASE_CSA_NSA",
        bus_from = "CSA",
        bus_to = "NSA",
        tech = "AC",
    ),
)

# NOTE: AEMO's flow-path representation table lists the CNSW-SNW lines once. The Northern and
# Southern limits (`Network capability!I14:I15`) are two limits on that one corridor, so both
# Lines carry its counts.
const _ISP26_LINE_KEYS_BY_FLOW_PATH = Dict(
    "CNSW-SNW" => ["BASE_CNSW_SNW_NTH", "BASE_CNSW_SNW_STH"],
    (
        row.source_name => [row.line_key] for
        row in ISP26_LINE_CONVENTION if !startswith(row.source_name, "CNSW-SNW-")
    )...,
)

# NOTE: `Transmission Reliability` applies to inter-regional transfer only (NER 3.9.3C;
# 2025 IASR §3.10.12), so QNI maps only to the NSW-QLD border line `BASE_NNSW_SQ` and not
# intra-regional `BASE_CNSW_NNSW` (which would also double-count independent serial outages
# across the border).
const ISP26_LINE_RELIABILITY_CONVENTION = (
    (
        source_name = "Liddell - Bulli Creek (QNI) Credible Contingency",
        line_key = "BASE_NNSW_SQ",
    ),
    (
        source_name = "Murraylink - Credible Contingency",
        line_key = "BASE_WNV_CSA_MURRAYLINK",
    ),
    (source_name = "Basslink - Credible Contingency", line_key = "BASE_TAS_SEV"),
    (
        source_name = "Mortlake - South East (VSA) Credible Contingency",
        line_key = "BASE_WNV_SESA",
    ),
)

# NOTE: `Transmission Reliability` gives QNI and Mortlake - South East (VSA) both a credible
# contingency rate (an unplanned trip) and a reclassification rate (AEMO treating a
# non-credible outage as credible, e.g. during bushfires). A `Line` row holds one outage
# rate, so ParseISP keeps the credible contingency and drops the reclassification rows.
# AEMO applies these rates to reliability forecast modelling only.
# TODO: Add a `Line_fullout` schedule so `BASE_WNV_SESA` (`Mortlake - South East (VSA)`)
# drops from `0.00028` to `0.0` on `2027-11-01` (Project EnergyConnect Stage 2) per
# `Transmission Reliability!C12`; until then ParseISP keeps the static rate.
const _ISP26_LINE_RELIABILITY_EXCLUSIONS = (
    "Liddell - Bulli Creek (QNI) Reclassification",
    "Mortlake - South East (VSA) Reclassification",
)

const _ISP26_LINE_CAPACITY_STATES = (
    (
        state = :peak,
        forward = Symbol("Forward peak (MW)"),
        reverse = Symbol("Reverse peak (MW)"),
    ),
    (
        state = :summer,
        forward = Symbol("Forward summer (MW)"),
        reverse = Symbol("Reverse summer (MW)"),
    ),
    (
        state = :winter,
        forward = Symbol("Forward winter (MW)"),
        reverse = Symbol("Reverse winter (MW)"),
    ),
)

function _isp2026_line_capacity(value, column, source_row)
    ismissing(value) &&
        throw(ArgumentError("Missing 2026 ISP $(column) at source row $(source_row)."))
    parsed =
        _isp_capacity_value(value, "2026 ISP $(column)", source_row; nonnegative = true)
    parsed === missing && throw(
        ArgumentError("Invalid 2026 ISP $(column) `$(value)` at source row $(source_row)."),
    )
    return parsed
end

function _isp2026_line_length_km(from_lat, from_lon, to_lat, to_lon)
    latitude_delta = deg2rad(to_lat - from_lat)
    longitude_delta = deg2rad(to_lon - from_lon)
    haversine =
        sin(latitude_delta / 2)^2 +
        cos(deg2rad(from_lat)) * cos(deg2rad(to_lat)) * sin(longitude_delta / 2)^2
    return 2 * 6371.0088 * asin(sqrt(clamp(haversine, 0.0, 1.0)))
end

function _isp2026_line_reliability(reliability::DataFrame)
    required = (
        :source_row,
        Symbol("Line/Flowpath"),
        Symbol("Unplanned Outage Rate (%)"),
        Symbol("Mean Time to Repair"),
    )
    _require_columns(reliability, required, "2026 ISP transmission reliability")
    identity_to_key =
        Dict(row.source_name => row.line_key for row in ISP26_LINE_RELIABILITY_CONVENTION)
    exclusions = Set(_ISP26_LINE_RELIABILITY_EXCLUSIONS)
    joined = Dict{String,Tuple{Float64,Float64}}()
    for row in eachrow(reliability)
        source_row = _isp_optional_source_row(row.source_row, "2026 ISP Line")
        identity = _isp_cell_text(row[Symbol("Line/Flowpath")])
        identity in exclusions && continue
        haskey(identity_to_key, identity) || throw(
            ArgumentError(
                "Unknown 2026 ISP transmission reliability identity `$(identity)` at source row " *
                "$(source_row).",
            ),
        )
        line_key = identity_to_key[identity]
        haskey(joined, line_key) && throw(
            ArgumentError(
                "Ambiguous 2026 ISP transmission reliability name for `$(line_key)`.",
            ),
        )
        joined[line_key] = (
            _isp2026_line_capacity(
                row[Symbol("Unplanned Outage Rate (%)")],
                "unplanned outage rate",
                source_row,
            ),
            _isp2026_line_capacity(
                row[Symbol("Mean Time to Repair")],
                "mean time to repair",
                source_row,
            ),
        )
    end
    return joined
end

function _isp2026_baseline_capability_rows(capability::DataFrame)
    conventions = Dict(row.source_name => row for row in ISP26_LINE_CONVENTION)
    capability_rows = Dict{String,DataFrameRow}()
    for row in eachrow(capability)
        source_name = _isp_cell_text(row[Symbol("Flow path")])
        isempty(source_name) && throw(
            ArgumentError("Missing 2026 ISP Flow path at source row $(row.source_row)."),
        )
        haskey(conventions, source_name) || throw(
            ArgumentError(
                "Unknown 2026 ISP baseline flow path `$(source_name)` at source row " *
                "$(row.source_row).",
            ),
        )
        haskey(capability_rows, source_name) &&
            throw(ArgumentError("Duplicate 2026 ISP baseline flow path `$(source_name)`."))
        capability_rows[source_name] = row
    end
    missing_paths = setdiff(collect(keys(conventions)), collect(keys(capability_rows)))
    isempty(missing_paths) || throw(
        ArgumentError(
            "2026 ISP network capability is missing baseline flow paths $(sort(missing_paths)).",
        ),
    )

    return capability_rows
end

function read_isp2026_transmission_reliability(inputs_workbook::ISP2026InputsWorkbook)
    spec = source_spec(:transmission_reliability, 2026)
    table = read_xlsx_with_header(inputs_workbook, spec; validate_columns = true)
    insertcols!(table, 1, :source_row => collect(8:13))
    return table
end

"""Read the 2026 ISP baseline network source tables: flow-path capability
(`Network capability!B8:K25`), transmission reliability, committed/anticipated project
uplifts (`Network capability!B53:N60`, below its two-row header at `B51:N52`),
committed/anticipated service dates (`Network capability!B140:C148`, below its header at
`B139:C139`), and circuit counts."""
function read_isp2026_network_sources(inputs_workbook::ISP2026InputsWorkbook)::NamedTuple
    return (
        capability = _read_network_table(inputs_workbook, :network_capability, 2026),
        reliability = read_isp2026_transmission_reliability(inputs_workbook),
        uplift = _read_network_table(inputs_workbook, :network_capability_uplift, 2026),
        committed_projects = _read_network_table(
            inputs_workbook,
            :network_capability_committed_projects,
            2026,
        ),
        circuit_counts = read_line_circuit_counts(
            inputs_workbook,
            2026,
            _ISP26_LINE_KEYS_BY_FLOW_PATH,
        ),
    )
end

"""Build the 18 baseline 2026 ISP Lines and their Peak, Summer, and Winter forward/reverse
capacity states from the Network capability table. Static Line rows use the AEMO PLEXOS
winter rating."""
function normalize_isp2026_line_inputs(capability::DataFrame, reliability::DataFrame)
    required = (
        :source_row,
        Symbol("Flow path"),
        (
            column for entry in _ISP26_LINE_CAPACITY_STATES for
            column in (entry.forward, entry.reverse)
        )...,
    )
    _require_columns(capability, required, "2026 ISP network capability")

    capability_rows = _isp2026_baseline_capability_rows(capability)
    reliability_by_key = _isp2026_line_reliability(reliability)
    bus_by_name = Dict(row.name => row for row in ISP26_BUS_CONVENTION)
    rows = _empty_line_rows()
    states = DataFrame(
        line_key = String[],
        state = Symbol[],
        fwcap_mw = Float64[],
        rvcap_mw = Float64[],
    )
    row_defaults = _line_row_defaults()
    for convention in sort(collect(ISP26_LINE_CONVENTION); by = row -> row.output_order)
        source = capability_rows[convention.source_name]
        source_row = _isp_optional_source_row(source.source_row, "2026 ISP Line")
        fwcap = rvcap = 0.0
        for entry in _ISP26_LINE_CAPACITY_STATES
            fw = _isp2026_line_capacity(
                source[entry.forward],
                "forward $(entry.state) capability",
                source_row,
            )
            rv = _isp2026_line_capacity(
                source[entry.reverse],
                "reverse $(entry.state) capability",
                source_row,
            )
            push!(states, (String(convention.line_key), entry.state, fw, rv))
            entry.state === :winter && ((fwcap, rvcap) = (fw, rv))
        end
        # NOTE: AEMO's `Transmission Reliability` sheet publishes outage rates for only 4
        # inter-regional corridors (2025 IASR §3.10.12); all other baseline paths default
        # to `(0.0, 1.0)` (zero forced outage, one-hour repair).
        fullout, mttrfull = get(reliability_by_key, convention.line_key, (0.0, 1.0))
        # Line endpoints use the AEMO reference buses at their GA substation coordinates.
        from_bus = bus_by_name[convention.bus_from]
        to_bus = bus_by_name[convention.bus_to]
        push!(
            rows,
            merge(
                row_defaults,
                (
                    output_order = Int(convention.output_order),
                    line_key = String(convention.line_key),
                    name = String(convention.source_name),
                    alias = String(convention.source_name),
                    tech = String(convention.tech),
                    bus_from = String(convention.bus_from),
                    bus_to = String(convention.bus_to),
                    capacity_mw = max(fwcap, rvcap),
                    rvcap_mw = rvcap,
                    fwcap_mw = fwcap,
                    fullout = fullout,
                    mttrfull_hours = mttrfull,
                    latitude = string(from_bus.latitude, ";", to_bus.latitude),
                    longitude = string(from_bus.longitude, ";", to_bus.longitude),
                    length = _isp2026_line_length_km(
                        from_bus.latitude,
                        from_bus.longitude,
                        to_bus.latitude,
                        to_bus.longitude,
                    ),
                    source_row = source_row,
                ),
            ),
        )
    end
    return (rows = rows, capacity_states = states)
end

# Baseline Line revisions use `Network capability!B53:N60` and the project service dates
# at `B139:C148`. The WNV-SESA row is unmodelled: its uplift cells are a bare "(Note 2)"
# cross-reference to the Project EnergyConnect Stage 2 row rather than an independent value,
# and the released PLEXOS models give its `V-SA` Line no Stage 2 uplift.
#
# NOTE: The timing table has no Waratah Super Battery (WSB) row, so WSB revisions are dated
# from the PLEXOS Lines. In all three released models the augmentation without SIPS raises
# CNSW-SNW by 250 MW, and the SIPS control adds 660 MW to CNSW-SNW, 250 MW forward to
# SNSW-CNSW and 300 MW reverse to CNSW-NNSW until a later step removes it. The workbook's
# 250 MW Southern-limit cell in the SIPS column is the same augmentation as the without-SIPS
# cell, not an extra 250 MW: the models' single CNSW-SNW Line rises by 910 MW in total.
const _ISP26_LINE_CAPACITY_REVISIONS = (
    (
        flow_path_label = "SNSW - CSA (Project EnergyConnect Stage 2)",
        line_key = "BASE_SNSW_CSA",
        forward_column = Symbol("Project EnergyConnect Stage 2 forward (MW)"),
        reverse_column = Symbol("Project EnergyConnect Stage 2 reverse (MW)"),
        project_label = "Project EnergyConnect Stage 2",
    ),
    (
        flow_path_label = "SNSW - CNSW",
        line_key = "BASE_SNSW_CNSW",
        forward_column = Symbol("HumeLink forward (MW)"),
        reverse_column = Symbol("HumeLink reverse (MW)"),
        project_label = "Humelink",
    ),
    (
        flow_path_label = "MEL - WNV",
        line_key = "BASE_MEL_WNV",
        forward_column = Symbol("Western Renewables Link forward (MW)"),
        reverse_column = Symbol("Western Renewables Link reverse (MW)"),
        project_label = "Western Renewables Link",
    ),
    # NOTE: `Network capability!M60` reduces SEV-MEL by 1775 MW in every season, as all
    # three released 2026 ISP PLEXOS models do, while Note 7 (`B70`) and A5 p. 61 give
    # 1175/1560/2000 MW for peak/summer/winter. ParseISP follows `M60` and the models. The
    # timing table has no Latrobe row, so the date comes from the PLEXOS `SEV-MEL` step
    # (the joint Yallourn retirement and Latrobe Valley reconfiguration model state). The
    # models keep the reverse limit unchanged, matching the blank cell at `N60`.
    (
        flow_path_label = "SEV - MEL",
        line_key = "BASE_SEV_MEL",
        forward_column = Symbol("Latrobe Valley reconfiguration forward (MW)"),
        reverse_column = Symbol("Latrobe Valley reconfiguration reverse (MW)"),
        reverse_blank_is_zero = true,
        project_label = "Latrobe Valley reconfiguration",
        model_line = "SEV-MEL",
    ),
    (
        flow_path_label = "CNSW - SNW Southern limit",
        line_key = "BASE_CNSW_SNW_STH",
        forward_column = Symbol(
            "Waratah Super Battery network augmentations without SIPS forward (MW)",
        ),
        reverse_column = Symbol(
            "Waratah Super Battery network augmentations without SIPS reverse (MW)",
        ),
        reverse_blank_is_zero = true,
        project_label = "Waratah Super Battery network augmentations",
        model_line = "CNSW-SNW",
    ),
    (
        flow_path_label = "CNSW - SNW Northern limit",
        line_key = "BASE_CNSW_SNW_NTH",
        forward_column = Symbol(
            "Waratah Super Battery network augmentations and SIPS forward (MW)",
        ),
        reverse_column = Symbol(
            "Waratah Super Battery network augmentations and SIPS reverse (MW)",
        ),
        # Note 4: no reverse uplift is assumed.
        reverse_note_is_zero = true,
        project_label = "Waratah Super Battery SIPS control",
        model_line = "CNSW-SNW",
        model_ends = true,
    ),
    (
        flow_path_label = "SNSW - CNSW",
        line_key = "BASE_SNSW_CNSW",
        forward_column = Symbol(
            "Waratah Super Battery network augmentations and SIPS forward (MW)",
        ),
        reverse_column = Symbol(
            "Waratah Super Battery network augmentations and SIPS reverse (MW)",
        ),
        project_label = "Waratah Super Battery SIPS control",
        model_line = "SNSW-CNSW",
        model_ends = true,
    ),
    (
        flow_path_label = "CNSW - NNSW",
        line_key = "BASE_CNSW_NNSW",
        forward_column = Symbol(
            "Waratah Super Battery network augmentations and SIPS forward (MW)",
        ),
        reverse_column = Symbol(
            "Waratah Super Battery network augmentations and SIPS reverse (MW)",
        ),
        project_label = "Waratah Super Battery SIPS control",
        model_line = "CNSW-NNSW",
        model_ends = true,
    ),
)

# NOTE: The released 2026 ISP PLEXOS models change no Line `Max Flow` or `Min Flow` for these
# timing-table projects, and they have neither an uplift column nor an augmentation option.
const _ISP26_COMMITTED_PROJECTS_WITHOUT_LINE = Set([
    "CopperString",
    "Central-West Orana REZ Network Infrastructure Project",
    "Hunter-Central Coast REZ Network Infrastructure Project",
    "Victoria Central North REZ minor augmentations",
])
