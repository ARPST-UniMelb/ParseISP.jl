# %% [markdown]
# ## Distribution cost forecasts
#
# Forecast of the distribution augmentation tranche costs.

# %% [markdown]
# ### Distribution CER augmentation cost forecast per DNSP (real 2025 dollars)
#
# Table set ranges: title `Distribution cost forecasts!B5:AJ5`; notes `Distribution cost forecasts!B2:B3`; table `Distribution cost forecasts!B6:AJ84`.

# %%
distribution_cost_forecasts_distribution_cer_augmentation_cost_forecast = (
    parse_table_set(
        "Distribution cost forecasts",
        "Distribution CER augmentation cost forecast per DNSP (real 2025 dollars)",
        title_range="B5:AJ5",
        note_ranges=("B2:B3",),
        table_range="B6:AJ84",
    )
)
show_table(distribution_cost_forecasts_distribution_cer_augmentation_cost_forecast)
