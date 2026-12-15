# %% [markdown]
# ## Hybrid site limits
#
# Interval-level charging/dispatch limits for sites with a combination of VRE and battery storage at one connection point.

# %% [markdown]
# ### Hybrid-site limits
#
# Contains the verified hybrid-site limit source table.
#
# Table set ranges: title `Hybrid site limits!B8:G8`; notes none; table `Hybrid site limits!B9:G67`.

# %%
hybrid_site_limits_hybrid_site_limits = parse_table_set(
    "Hybrid site limits",
    "Hybrid-site limits",
    title_range="B8:G8",
    note_ranges=(),
    table_range="B9:G67",
)
show_table(hybrid_site_limits_hybrid_site_limits)
