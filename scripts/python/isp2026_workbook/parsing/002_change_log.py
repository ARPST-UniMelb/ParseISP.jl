# %% [markdown]
# ## Change Log
#
# Records changes made across workbook releases.

# %% [markdown]
# ### version history
#
# Records workbook versions, dates, changes, and supporting detail.
#
# Table set ranges: title `Change Log!B2:D2`; notes none; table `Change Log!B3:D657`.

# %%
change_log_workbook_change_log = parse_table_set(
    "Change Log",
    "version history",
    title_range="B2:D2",
    note_ranges=(),
    table_range="B3:D657",
)
show_table(change_log_workbook_change_log)
