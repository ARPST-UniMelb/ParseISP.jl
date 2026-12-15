register_source_specs!(
    _isp2026_xlsx_source(
        id = :hydrogen_demand_domestic_hydrogen_demand,
        consumer = :read_isp2026_hydrogen_inputs,
        worksheet = "Hydrogen demand - Domestic",
        cell_range = "B8:AH53",
        title_range = "B2:AH2",
        note_ranges = ["B3:AH6"],
        description = "Hydrogen demand - Domestic, Total additional REZ-based electrolytic domestic hydrogen consumption, excluding Green commodities (Mt of H2/annum) by NEM ISP subregion, region and scenario for financial years 2025-26 to 2054-55",
        source_family = :inputs_and_assumptions,
    ),
)
