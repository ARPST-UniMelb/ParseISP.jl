# %% [markdown]
# ## Affine Heat rates
#
# Heat rate curves for large thermal units.

# %% [markdown]
# ### Existing generators — No load heat input (GJ/h) and marginal heat rate (GJ/MWh)
#
# Table set ranges: title `Affine Heat rates!B6:F6`; notes `Affine Heat rates!B3:B4`, `Affine Heat rates!B191:F192`; table `Affine Heat rates!B7:F190`.

# %%
affine_heat_rates_existing_generator_affine_heat_rates = parse_table_set(
    "Affine Heat rates",
    "Existing generators — No load heat input (GJ/h) and marginal heat rate (GJ/MWh)",
    title_range="B6:F6",
    note_ranges=("B3:B4", "B191:F192"),
    table_range="B7:F190",
)
show_table(affine_heat_rates_existing_generator_affine_heat_rates)

# %% [markdown]
# ### New entrant technologies — No load heat input (GJ/h) and marginal heat rate (GJ/MWh)
#
# Table set ranges: title `Affine Heat rates!H6:K6`; notes `Affine Heat rates!B3:B3`, `Affine Heat rates!H29:K29`; table `Affine Heat rates!H7:K28`.

# %%
affine_heat_rates_new_entrant_affine_heat_rates = parse_table_set(
    "Affine Heat rates",
    "New entrant technologies — No load heat input (GJ/h) and marginal heat rate (GJ/MWh)",
    title_range="H6:K6",
    note_ranges=("B3:B3", "H29:K29"),
    table_range="H7:K28",
)
show_table(affine_heat_rates_new_entrant_affine_heat_rates)
