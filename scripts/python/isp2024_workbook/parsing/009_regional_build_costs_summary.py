# %% [markdown]
# ## Regional Build Costs Summary
#
# Exploratory source partitions from the literal workbook. Each table set reads
# title, notes, and table separately; ranges remain visible for human review.

# %% [markdown]
# ### Source notes 1
#
# Source text: title `B2:B2`; notes `B3:B5`.

# %%
regional_build_costs_summary_text_01 = read_text_section(
    "Regional Build Costs Summary",
    "source notes 1",
    title_range="B2:B2",
    note_ranges=("B3:B5",),
)
show_text_section(regional_build_costs_summary_text_01)

# %% [markdown]
# ### Large-scale renewables — technology and scenario drop-down selection
#
# Table set: title `B7:B7`; notes `none`; table `B9:C10`.

# %%
regional_build_costs_summary_large_scale_renewables_selection = read_table_set(
    "Regional Build Costs Summary",
    "Large-scale renewables — technology and scenario drop-down selection",
    title_range="B7:B7",
    note_ranges=(),
    table_range="B9:C10",
)
show_table(regional_build_costs_summary_large_scale_renewables_selection)

# %% [markdown]
# ### Large-scale renewables — regional build costs ($/kW, real 2023 dollars) for the saved drop-down selection (B10:C10)
#
# Table set: title `None`; notes `B2:B4`; table `B12:AM55`.

# %%
regional_build_costs_summary_large_scale_renewables_build_costs = read_table_set(
    "Regional Build Costs Summary",
    "Large-scale renewables — regional build costs ($/kW, real 2023 dollars) for the saved drop-down selection (B10:C10)",
    title_range=None,
    note_ranges=("B2:B4",),
    table_range="B12:AM55",
)
show_table(regional_build_costs_summary_large_scale_renewables_build_costs)

# %% [markdown]
# ### Workbook helper list
#
# The isolated `AY` list is an Excel helper headed "Do not delete", not part of
# the regional build-cost table.

# %%
regional_build_costs_summary_helper = read_source_block(
    "Regional Build Costs Summary",
    "technology helper list",
    role="helper",
    cell_range="AY18:AY39",
)
show_source_block(regional_build_costs_summary_helper)

# %% [markdown]
# ### Thermal generation and storage — technology and scenario drop-down selection
#
# Table set: title `B58:B58`; notes `none`; table `B60:C61`.

# %%
regional_build_costs_summary_thermal_generation_and_storage_selection = read_table_set(
    "Regional Build Costs Summary",
    "Thermal generation and storage — technology and scenario drop-down selection",
    title_range="B58:B58",
    note_ranges=(),
    table_range="B60:C61",
)
show_table(regional_build_costs_summary_thermal_generation_and_storage_selection)

# %% [markdown]
# ### Thermal generation and storage — regional build costs ($/kW, real 2023 dollars) for the saved drop-down selection (B61:C61)
#
# Table set: title `None`; notes `B2:B4`; table `B63:AM75`.

# %%
regional_build_costs_summary_thermal_generation_and_storage_build_costs = read_table_set(
    "Regional Build Costs Summary",
    "Thermal generation and storage — regional build costs ($/kW, real 2023 dollars) for the saved drop-down selection (B61:C61)",
    title_range=None,
    note_ranges=("B2:B4",),
    table_range="B63:AM75",
)
show_table(regional_build_costs_summary_thermal_generation_and_storage_build_costs)
