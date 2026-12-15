# %% [markdown]
# ## Build Costs - PEM

build_costs_pem_overview = read_text_section(
    "Build Costs - PEM", "overview", title_range="B2:E2", note_ranges=("B3:E3",)
)
show_text_section(build_costs_pem_overview)

build_costs_pem_scenario_mapping = read_table_set(
    "Build Costs - PEM",
    "scenario mapping",
    title_range="N2:Q2",
    note_ranges=(),
    table_range="N3:Q4",
)
show_table(build_costs_pem_scenario_mapping)

build_costs_pem_build_cost = read_table_set(
    "Build Costs - PEM",
    "Capital cost projections ($/kW), real 2023 dollars — Build cost ($/kW)",
    title_range="B6:AJ6",
    note_ranges=("B2:B3",),
    table_range="B7:AJ10",
)
show_table(build_costs_pem_build_cost)

build_costs_pem_formula_helpers = read_source_block(
    "Build Costs - PEM", "formula helpers", role="helper", cell_range="A6:A11"
)
show_source_block(build_costs_pem_formula_helpers)
