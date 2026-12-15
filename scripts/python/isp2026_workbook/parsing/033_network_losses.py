# %% [markdown]
# ## Network losses
#
# Proportion of interconnector losses applied to regional reference nodes and loss equations.

# %% [markdown]
# ### Inter-regional existing flow-path loss equations and regional loss proportions
#
# Table set ranges: title `Network losses!B5:J5`; notes `Network losses!B2:J3`, `Network losses!B6:J6`, `Network losses!B26:J28`; table `Network losses!B7:J24`.

# %%
network_losses_existing_flow_path_loss_equations = parse_table_set(
    "Network losses",
    "Inter-regional existing flow-path loss equations and regional loss proportions",
    title_range="B5:J5",
    note_ranges=("B2:J3", "B6:J6", "B26:J28"),
    table_range="B7:J24",
)
show_table(network_losses_existing_flow_path_loss_equations)

# %% [markdown]
# ### Inter-regional committed and anticipated project loss equations and regional loss proportions
#
# Table set ranges: title `Network losses!B30:J30`; notes `Network losses!B2:J3`, `Network losses!B31:J32`; table `Network losses!B33:J34`.

# %%
network_losses_committed_and_anticipated_project_loss_equations = parse_table_set(
    "Network losses",
    "Inter-regional committed and anticipated project loss equations and regional loss proportions",
    title_range="B30:J30",
    note_ranges=("B2:J3", "B31:J32"),
    table_range="B33:J34",
)
show_table(network_losses_committed_and_anticipated_project_loss_equations)

# %% [markdown]
# ### Inter-regional development-option loss equations and regional loss proportions
#
# Table set ranges: title `Network losses!B36:J36`; notes `Network losses!B2:J3`, `Network losses!B37:J37`; table `Network losses!B39:J88`.

# %%
network_losses_development_option_loss_equations = parse_table_set(
    "Network losses",
    "Inter-regional development-option loss equations and regional loss proportions",
    title_range="B36:J36",
    note_ranges=("B2:J3", "B37:J37"),
    table_range="B39:J88",
)
show_table(network_losses_development_option_loss_equations)
