# %% [markdown]
# ## Financial parameters
#
# Exploratory source partitions from the literal workbook. Each table set reads
# title, notes, and table separately; ranges remain visible for human review.

# %% [markdown]
# ### Discount rate
#
# Table set: title `B2:B2`; notes `B3:B5, B10:B10`; table `B7:E9`.

# %%
financial_parameters_discount_rate = read_table_set(
    "Financial parameters",
    "Discount rate",
    title_range="B2:B2",
    note_ranges=("B3:B5", "B10:B10"),
    table_range="B7:E9",
)
show_table(financial_parameters_discount_rate)

# %% [markdown]
# ### Value of customer reliability (VCR)
#
# Table set: title `B12:B12`; notes `B13:B14, B19:B21`; table `B16:G17`.

# %%
financial_parameters_value_of_customer_reliability = read_table_set(
    "Financial parameters",
    "Value of customer reliability (VCR)",
    title_range="B12:B12",
    note_ranges=("B13:B14", "B19:B21"),
    table_range="B16:G17",
)
show_table(financial_parameters_value_of_customer_reliability)

# %% [markdown]
# ### Source notes 1
#
# Source text: title `B19:B19`; notes `B20:B21`.

# %%
financial_parameters_text_01 = read_text_section(
    "Financial parameters",
    "source notes 1",
    title_range="B19:B19",
    note_ranges=("B20:B21",),
)
show_text_section(financial_parameters_text_01)
