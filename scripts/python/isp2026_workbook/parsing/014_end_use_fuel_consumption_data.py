# %% [markdown]
# ## End use fuel consumption data
#
# Data for end-use fuel consumption by scenario across the NEM chart, identified by multi-sectoral modelling conducted by CSIRO (Figure 1 in IASR).

# %% [markdown]
# ### End-use fuel consumption by scenario (petajoules [PJ]/year) — Slower Growth
#
# Table set ranges: title `End use fuel consumption data!B4:AF4`; notes `End use fuel consumption data!B2:B2`, `End use fuel consumption data!B39:B39`; table `End use fuel consumption data!B6:AF15`.

# %%
end_use_fuel_consumption_data_end_use_fuel_consumption_slower_growth = parse_table_set(
    "End use fuel consumption data",
    "End-use fuel consumption by scenario (petajoules [PJ]/year) — Slower Growth",
    title_range="B4:AF4",
    note_ranges=("B2:B2", "B39:B39"),
    table_range="B6:AF15",
)
show_table(end_use_fuel_consumption_data_end_use_fuel_consumption_slower_growth)

# %% [markdown]
# ### End-use fuel consumption by scenario (petajoules [PJ]/year) — Step Change
#
# Table set ranges: title `End use fuel consumption data!B4:AF4`; notes `End use fuel consumption data!B2:B2`, `End use fuel consumption data!B39:B39`; table `End use fuel consumption data!B17:AF26`.

# %%
end_use_fuel_consumption_data_end_use_fuel_consumption_step_change = parse_table_set(
    "End use fuel consumption data",
    "End-use fuel consumption by scenario (petajoules [PJ]/year) — Step Change",
    title_range="B4:AF4",
    note_ranges=("B2:B2", "B39:B39"),
    table_range="B17:AF26",
)
show_table(end_use_fuel_consumption_data_end_use_fuel_consumption_step_change)

# %% [markdown]
# ### End-use fuel consumption by scenario (petajoules [PJ]/year) — Accelerated Transition
#
# Table set ranges: title `End use fuel consumption data!B4:AF4`; notes `End use fuel consumption data!B2:B2`, `End use fuel consumption data!B39:B39`; table `End use fuel consumption data!B28:AF37`.

# %%
end_use_fuel_consumption_data_end_use_fuel_consumption_accelerated_transition = parse_table_set(
    "End use fuel consumption data",
    "End-use fuel consumption by scenario (petajoules [PJ]/year) — Accelerated Transition",
    title_range="B4:AF4",
    note_ranges=("B2:B2", "B39:B39"),
    table_range="B28:AF37",
)
show_table(
    end_use_fuel_consumption_data_end_use_fuel_consumption_accelerated_transition
)
