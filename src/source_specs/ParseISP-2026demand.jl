const _ISP26_FY_2025_2055 =
    [_ISP26_FY_2025_2050..., "2050-51", "2051-52", "2052-53", "2053-54", "2054-55"]

_isp2026_rooftop_pv_columns(unit) = ColumnSpec[
    ColumnSpec(name = "Subregion"),
    ColumnSpec(name = "Region"),
    ColumnSpec(name = "Scenario"),
    (ColumnSpec(name = name, data_type = :Real, unit = unit) for
     name in _ISP26_FY_2025_2055)...,
]

register_source_specs!(
    XlsxSourceSpec(
        id = :dsp_assumptions,
        consumer = :read_isp2026_dsp,
        edition = 2026,
        workbook = _ISP26_INPUTS_WORKBOOK,
        worksheet = "DSP",
        cell_range = "B9:AI164",
        title_range = "B2:B2",
        note_ranges = ["P2:P3", "B3:B3", "B5:B5", "B7:AI7", "B87:AI87"],
        description = "DSP, Demand Side Participation (MW) (price-band and reliability-response rows by region, scenario, season and financial year; the Reliability Response in % of Peak Demand rows are percentages, not MW)",
        columns = _isp2026_columns([
            "Region",
            "Price band",
            "Scenario",
            "Season",
            _ISP26_FY_2025_2055...,
        ]),
        source_family = :demand_side_participation,
    ),
    XlsxSourceSpec(
        id = :rooftop_pv_capacity,
        consumer = :read_isp2026_rooftop_pv_capacity,
        edition = 2026,
        workbook = _ISP26_INPUTS_WORKBOOK,
        worksheet = "Rooftop PV",
        cell_range = "B15:AH63",
        title_range = "B12:AH12",
        note_ranges = ["M2:N2", "B3:B5", "B13:AH13"],
        description = "Rooftop PV, Distributed Energy Resources: Rooftop PV — Rooftop PV (Capacity, MW degraded) behind the meter by subregion, scenario and financial year-end",
        columns = _isp2026_rooftop_pv_columns("MW degraded"),
        source_family = :rooftop_pv,
    ),
    XlsxSourceSpec(
        id = :rooftop_pv_energy,
        consumer = :read_isp2026_rooftop_pv_energy,
        edition = 2026,
        workbook = _ISP26_INPUTS_WORKBOOK,
        worksheet = "Rooftop PV",
        cell_range = "B68:AH116",
        title_range = "B65:AH65",
        note_ranges = ["M2:N2", "B3:B5", "B66:AH66"],
        description = "Rooftop PV, Distributed Energy Resources: Rooftop PV — Rooftop PV (Energy, GWh) annual behind-the-meter production by subregion, scenario and financial year",
        columns = _isp2026_rooftop_pv_columns("GWh"),
        source_family = :rooftop_pv,
    ),
)
