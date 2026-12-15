# %% [markdown]
# ## Transmission Reliability
#
# Defines the outage rates modelled to key flowpaths in the ESOO.

# %% [markdown]
# ### Transmission unplanned outage rates
#
# Contains the verified header row 7 and data rows 8–13.
#
# Table set ranges: title `Transmission Reliability!B6:E6`; notes none; table `Transmission Reliability!B7:E13`.

# %%
transmission_reliability_transmission_unplanned_outage_rates = parse_table_set(
    "Transmission Reliability",
    "Transmission unplanned outage rates",
    title_range="B6:E6",
    note_ranges=(),
    table_range="B7:E13",
    expected_rows=6,
    expected_cols=4,
)
show_table(transmission_reliability_transmission_unplanned_outage_rates)
