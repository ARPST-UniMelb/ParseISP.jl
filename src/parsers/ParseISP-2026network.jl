"""Source-faithful readers for the 2026 ISP network input tables."""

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

"""Exact 2026 ISP baseline flow-path identities and endpoint mappings."""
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
# The sheet also sets the VSA rates to 0% after PEC stage 2; ParseISP keeps them static.
# AEMO applies these rates to reliability forecast modelling only.
const _ISP26_LINE_RELIABILITY_EXCLUSIONS = (
    "Liddell - Bulli Creek (QNI) Reclassification",
    "Mortlake - South East (VSA) Reclassification",
)

function _isp2026_line_capacity(value, column, source_row)
    ismissing(value) &&
        throw(ArgumentError("Missing 2026 ISP $(column) at source row $(source_row)."))
    parsed = if value isa Real
        Float64(value)
    else
        matched = match(r"^\s*([+-]?(?:\d[\d,]*(?:\.\d*)?|\.\d+))", string(value))
        matched === nothing && throw(
            ArgumentError(
                "Invalid 2026 ISP $(column) `$(value)` at source row $(source_row).",
            ),
        )
        result = tryparse(Float64, replace(matched.captures[1], "," => ""))
        result === nothing && throw(
            ArgumentError(
                "Invalid 2026 ISP $(column) `$(value)` at source row $(source_row).",
            ),
        )
        result
    end
    isfinite(parsed) && parsed >= 0 || throw(
        ArgumentError(
            "2026 ISP $(column) must be a finite non-negative value at source row $(source_row).",
        ),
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
        capacities = Dict(
            entry.state => (
                _isp2026_line_capacity(
                    source[entry.forward],
                    "forward $(entry.state) capability",
                    source_row,
                ),
                _isp2026_line_capacity(
                    source[entry.reverse],
                    "reverse $(entry.state) capability",
                    source_row,
                ),
            ) for entry in _ISP26_LINE_CAPACITY_STATES
        )
        for entry in _ISP26_LINE_CAPACITY_STATES
            push!(
                states,
                (String(convention.line_key), entry.state, capacities[entry.state]...),
            )
        end
        fwcap, rvcap = capacities[:winter]
        # NOTE: A baseline path without a matched reliability row uses the
        # established zero-outage, one-hour repair fallback.
        # TODO: Verify this fallback against the 2026 ISP reliability source.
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

function _read_isp2026_network_table(inputs_workbook, id, first_row)
    spec = source_spec(id, 2026)
    cells = read_xlsx_cells(inputs_workbook, spec)
    table = DataFrame(cells, Symbol.(getfield.(spec.columns, :name)))
    insertcols!(table, 1, :source_row => collect(first_row:(first_row+nrow(table)-1)))
    return table
end

"""Read the 2026 ISP network-capability records without mapping flow paths."""
read_isp2026_network_capability(inputs_workbook::ISP2026InputsWorkbook) =
    _read_isp2026_network_table(inputs_workbook, :network_capability, 8)

"""Read the 2026 ISP network-capability uplift table for committed/anticipated
projects (`Network capability!B53:N60`, below its own two-row header at B51:N52)."""
read_isp2026_network_capability_uplift(inputs_workbook::ISP2026InputsWorkbook) =
    _read_isp2026_network_table(inputs_workbook, :network_capability_uplift, 53)

"""Read the 2026 ISP committed/anticipated transmission project service-date table
(`Network capability!B140:C148`, below its own header row at B139:C139)."""
read_isp2026_network_capability_committed_projects(inputs_workbook::ISP2026InputsWorkbook) =
    _read_isp2026_network_table(
        inputs_workbook,
        :network_capability_committed_projects,
        140,
    )

"""Read the 2026 ISP transmission-reliability records without positional mapping."""
function read_isp2026_transmission_reliability(inputs_workbook::ISP2026InputsWorkbook)
    spec = source_spec(:transmission_reliability, 2026)
    table = read_xlsx_with_header(inputs_workbook, spec; validate_columns = true)
    insertcols!(table, 1, :source_row => collect(8:13))
    return table
end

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

# NOTE: The released 2026 ISP PLEXOS models change no Line `Max Flow` or `Min Flow` for these
# timing-table projects, and they have neither an uplift column nor an augmentation option.
const _ISP26_COMMITTED_PROJECTS_WITHOUT_LINE = Set([
    "CopperString",
    "Central-West Orana REZ Network Infrastructure Project",
    "Hunter-Central Coast REZ Network Infrastructure Project",
    "Victoria Central North REZ minor augmentations",
])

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

"""Build 2026 committed and anticipated Line commissioning events from the project-timing table."""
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

"""NEM region for each 2026 ISP Bus, derived from `ISP26_BUS_CONVENTION`."""
const _ISP26_BUS_NEM_REGION =
    Dict(String(row.name) => String(row.nem_region) for row in ISP26_BUS_CONVENTION)
