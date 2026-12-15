# %% [markdown]
# ## Power System Security
#
# Reflect power system constraints to reflect secure operating limits.

# %% [markdown]
# ### Coal-retirement minimum-fault-level costs
#
# Table set ranges: title `Power System Security!B4:D4`; notes none; table `Power System Security!B5:D49`.

# %%
power_system_security_coal_retirement_minimum_fault_level_costs = parse_table_set(
    "Power System Security",
    "Coal-retirement minimum-fault-level costs",
    title_range="B4:D4",
    note_ranges=(),
    table_range="B5:D49",
)
show_table(power_system_security_coal_retirement_minimum_fault_level_costs)

# %% [markdown]
# ### Efficient system-strength costs
#
# Table set ranges: title `Power System Security!B52:AE52`; notes `Power System Security!B55:AE56`; table `Power System Security!B53:AE54`.

# %%
power_system_security_efficient_system_strength_costs = parse_table_set(
    "Power System Security",
    "Efficient system-strength costs",
    title_range="B52:AE52",
    note_ranges=("B55:AE56",),
    table_range="B53:AE54",
)
show_table(power_system_security_efficient_system_strength_costs)

# %% [markdown]
# ### Synchronous unit commitment — all scenarios except for the Accelerated Transition scenario; TAS2 (column F) has no constraints per note 2
#
# Table set ranges: title `Power System Security!B58:G58`; notes `Power System Security!B59:G59`, `Power System Security!F60:F60`, `Power System Security!B90:G94`; table `Power System Security!B60:G72`.

# %%
power_system_security_synchronous_unit_commitment_all_scenarios_except_accelerated_transition = parse_table_set(
    "Power System Security",
    "Synchronous unit commitment — all scenarios except for the Accelerated Transition scenario; TAS2 (column F) has no constraints per note 2",
    title_range="B58:G58",
    note_ranges=("B59:G59", "F60:F60", "B90:G94"),
    table_range="B60:G72",
)
show_table(
    power_system_security_synchronous_unit_commitment_all_scenarios_except_accelerated_transition
)

# %% [markdown]
# ### Synchronous unit commitment — Accelerated Transition; TAS2 (column F) has no constraints per note 2
#
# Table set ranges: title `Power System Security!B74:G74`; notes `Power System Security!B75:G75`, `Power System Security!F76:F76`, `Power System Security!B90:G94`; table `Power System Security!B76:G88`.

# %%
power_system_security_synchronous_unit_commitment_accelerated_transition = parse_table_set(
    "Power System Security",
    "Synchronous unit commitment — Accelerated Transition; TAS2 (column F) has no constraints per note 2",
    title_range="B74:G74",
    note_ranges=("B75:G75", "F76:F76", "B90:G94"),
    table_range="B76:G88",
)
show_table(power_system_security_synchronous_unit_commitment_accelerated_transition)
