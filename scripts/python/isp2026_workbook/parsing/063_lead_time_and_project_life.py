# %% [markdown]
# ## Lead time and project life
#
# Modelled limitations impacting build timings within the expansion modelling.

# %% [markdown]
# ### Lead times and project lives
#
# Table set ranges: title `Lead time and project life!B2:H2`; notes `Lead time and project life!B3:H4`, `Lead time and project life!B28:H35`; table `Lead time and project life!B6:H27`.

# %%
lead_time_and_project_life_lead_times_and_project_lives = parse_table_set(
    "Lead time and project life",
    "Lead times and project lives",
    title_range="B2:H2",
    note_ranges=("B3:H4", "B28:H35"),
    table_range="B6:H27",
)
show_table(lead_time_and_project_life_lead_times_and_project_lives)
