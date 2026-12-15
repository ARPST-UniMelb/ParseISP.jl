# %% [markdown]
# ## Emissions intensity
#
# Emissions production per MWh of output for each generator or generator class.

# %% [markdown]
# ### Existing generator emissions intensity
#
# Table set ranges: title `Emissions intensity!B4:E4`; notes `Emissions intensity!B5:E5`, `Emissions intensity!B735:E744`; table `Emissions intensity!B8:E734`.

# %%
emissions_intensity_existing_generator_emissions_intensity = parse_table_set(
    "Emissions intensity",
    "Existing generator emissions intensity",
    title_range="B4:E4",
    note_ranges=("B5:E5", "B735:E744"),
    table_range="B8:E734",
)
show_table(emissions_intensity_existing_generator_emissions_intensity)

# %% [markdown]
# ### New entrant emissions intensity
#
# Table set ranges: title `Emissions intensity!G4:H4`; notes `Emissions intensity!G5:H5`; table `Emissions intensity!G8:H29`.

# %%
emissions_intensity_new_entrant_emissions_intensity = parse_table_set(
    "Emissions intensity",
    "New entrant emissions intensity",
    title_range="G4:H4",
    note_ranges=("G5:H5",),
    table_range="G8:H29",
)
show_table(emissions_intensity_new_entrant_emissions_intensity)
