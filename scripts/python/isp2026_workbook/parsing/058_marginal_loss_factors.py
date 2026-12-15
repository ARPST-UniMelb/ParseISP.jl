# %% [markdown]
# ## Marginal Loss Factors
#
# Marginal loss factors for each generator.

# %% [markdown]
# ### Existing generator marginal loss factors — column G contains shadow-connection values for 10 existing rows despite the B6 note
#
# Table set ranges: title `Marginal Loss Factors!B10:G10`; notes `Marginal Loss Factors!B3:B4`, `Marginal Loss Factors!B5:B5`, `Marginal Loss Factors!B6:B6`, `Marginal Loss Factors!B8:B8`, `Marginal Loss Factors!G12:G12`, `Marginal Loss Factors!B739:G748`; table `Marginal Loss Factors!B12:G738`.

# %%
marginal_loss_factors_existing_generator_marginal_loss_factors = parse_table_set(
    "Marginal Loss Factors",
    "Existing generator marginal loss factors — column G contains shadow-connection values for 10 existing rows despite the B6 note",
    title_range="B10:G10",
    note_ranges=("B3:B4", "B5:B5", "B6:B6", "B8:B8", "G12:G12", "B739:G748"),
    table_range="B12:G738",
)
show_table(marginal_loss_factors_existing_generator_marginal_loss_factors)

# %% [markdown]
# ### New entrant generator marginal loss factors
#
# Table set ranges: title `Marginal Loss Factors!I10:M10`; notes `Marginal Loss Factors!B3:B4`, `Marginal Loss Factors!B7:B7`; table `Marginal Loss Factors!I12:M536`.

# %%
marginal_loss_factors_new_entrant_generator_marginal_loss_factors = parse_table_set(
    "Marginal Loss Factors",
    "New entrant generator marginal loss factors",
    title_range="I10:M10",
    note_ranges=("B3:B4", "B7:B7"),
    table_range="I12:M536",
)
show_table(marginal_loss_factors_new_entrant_generator_marginal_loss_factors)

# %% [markdown]
# ### New entrant electrolyser marginal loss factors
#
# Table set ranges: title `Marginal Loss Factors!O10:S10`; notes `Marginal Loss Factors!B3:B4`; table `Marginal Loss Factors!O12:S161`.

# %%
marginal_loss_factors_new_entrant_electrolyser_marginal_loss_factors = parse_table_set(
    "Marginal Loss Factors",
    "New entrant electrolyser marginal loss factors",
    title_range="O10:S10",
    note_ranges=("B3:B4",),
    table_range="O12:S161",
)
show_table(marginal_loss_factors_new_entrant_electrolyser_marginal_loss_factors)
