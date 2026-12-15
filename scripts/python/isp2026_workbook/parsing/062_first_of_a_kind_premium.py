# %% [markdown]
# ## First-of-a-kind premium
#
# Premiums applied to emerging generation technologies to reflect the tendency of first-of-a-kind installations to exceed estimated costs.

# %% [markdown]
# ### First-of-a-kind premium factors
#
# Table set ranges: title `First-of-a-kind premium!B2:D2`; notes `First-of-a-kind premium!B3:D5`; table `First-of-a-kind premium!B7:D11`.

# %%
first_of_a_kind_premium_first_of_a_kind_premium_factors = parse_table_set(
    "First-of-a-kind premium",
    "First-of-a-kind premium factors",
    title_range="B2:D2",
    note_ranges=("B3:D5",),
    table_range="B7:D11",
)
show_table(first_of_a_kind_premium_first_of_a_kind_premium_factors)
