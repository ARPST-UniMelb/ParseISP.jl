#! format: off
_isp2026_hydro_scheme_columns() = _isp2026_columns([
    "Reference Year (FYE)", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec",
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Annual Total",
])
#! format: on

function _isp2026_hydro_inflow_source(;
    id,
    cell_range,
    title_range,
    note_ranges,
    description,
)
    return _isp2026_xlsx_source(
        id = id,
        worksheet = "Hydro Scheme Inflows",
        cell_range = cell_range,
        title_range = title_range,
        note_ranges = note_ranges,
        description = description,
        columns = _isp2026_hydro_scheme_columns(),
        source_family = :hydro_inflows,
        consumer = :read_isp2026_hydro_scheme_inflows,
    )
end

register_source_specs!(
    _isp2026_hydro_inflow_source(
        id = :hydro_inflow_blowering,
        cell_range = "B10:O25",
        title_range = "B9:T9",
        note_ranges = ["B4:T7"],
        description = "Hydro Scheme Inflows, Hydroelectric Storage Inflows — Blowering (monthly releases/outflows used to represent hydro inflows, GL)",
    ),
    _isp2026_hydro_inflow_source(
        id = :hydro_inflow_hume,
        cell_range = "B28:O43",
        title_range = "B27:T27",
        note_ranges = ["B4:T7"],
        description = "Hydro Scheme Inflows, Hydroelectric Storage Inflows — Hume (monthly releases/outflows used to represent hydro inflows, GL)",
    ),
    _isp2026_hydro_inflow_source(
        id = :hydro_inflow_eildon,
        cell_range = "B46:O61",
        title_range = "B45:T45",
        note_ranges = ["B4:T7"],
        description = "Hydro Scheme Inflows, Hydroelectric Storage Inflows — Eildon (monthly releases/outflows used to represent hydro inflows, GL)",
    ),
    _isp2026_hydro_inflow_source(
        id = :hydro_inflow_dartmouth,
        cell_range = "B64:O79",
        title_range = "B63:T63",
        note_ranges = ["B4:T7"],
        description = "Hydro Scheme Inflows, Hydroelectric Storage Inflows — Dartmouth (monthly releases/outflows used to represent hydro inflows, GL)",
    ),
    _isp2026_hydro_inflow_source(
        id = :hydro_inflow_kareeya,
        cell_range = "B87:O102",
        title_range = "B86:T86",
        note_ranges = ["B81:T84"],
        description = "Hydro Scheme Inflows, Hydroelectric Storage Inflows — Kareeya (monthly outflows used to represent hydro inflows, GL)",
    ),
    _isp2026_hydro_inflow_source(
        id = :hydro_inflow_barron_gorge,
        cell_range = "B105:O120",
        title_range = "B104:T104",
        note_ranges = ["B81:T84", "B121:T121"],
        description = "Hydro Scheme Inflows, Hydroelectric Storage Inflows — Barron Gorge (Kuranda Weir) (monthly outflows used to represent hydro inflows, GL)",
    ),
    _isp2026_hydro_inflow_source(
        id = :hydro_inflow_tasmania,
        cell_range = "B126:O141",
        title_range = "B123:T123",
        note_ranges = ["B124:T125"],
        description = "Hydro Scheme Inflows, Hydroelectric Storage Inflows — Hydro Tasmania Scheme (monthly inflows, GWh)",
    ),
    _isp2026_hydro_inflow_source(
        id = :hydro_inflow_snowy_net,
        cell_range = "B147:O162",
        title_range = "B146:T146",
        note_ranges = ["B143:T145"],
        description = "Hydro Scheme Inflows, Hydroelectric Storage Inflows — Representative Net Inflows (Snowy Hydro scheme, GL)",
    ),
    CsvSourceSpec(
        id = :hydro_traces,
        edition = 2026,
        filename_pattern = "2026 ISP Model/2026 ISP {scenario}/Traces/hydro/*.csv",
        description = "2026 ISP model hydro natural-inflow and max-energy-year traces: a " *
                      "heterogeneous collection of daily, half-hourly, filename-labelled monthly " *
                      "(verified daily-shaped), and max-energy-year files.",
        source_family = :hydro_traces,
    ),
)
