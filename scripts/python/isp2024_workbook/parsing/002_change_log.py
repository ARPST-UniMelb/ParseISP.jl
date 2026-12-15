# %% [markdown]
# ## Change Log

change_log_version_history = read_table_set(
    "Change Log",
    "version history",
    title_range="B2:D2",
    note_ranges=(),
    table_range="B3:D442",
)
show_table(change_log_version_history)
