# %% [markdown]
# ## Flow path augmentation options
#
# Capability, cost and timing for flow path augmentation options.

# %% [markdown]
# ### Physical flow-path option tables
#
# Each repeated block is a separate table set with its own local title and two-row table header.

# %%
flow_path_augmentation_options_flow_path_augmentation_options = [
    parse_table_set(
        "Flow path augmentation options",
        "Flow-path augmentation option 01",
        title_range="B11:Q11",
        note_ranges=("B3:Q8",),
        table_range="B12:Q15",
        header_rows=2,
        expand_merged_data=True,
    ),
    parse_table_set(
        "Flow path augmentation options",
        "Flow-path augmentation option 02",
        title_range="B17:Q17",
        note_ranges=("B3:Q8",),
        table_range="B18:Q23",
        header_rows=2,
        expand_merged_data=True,
    ),
    parse_table_set(
        "Flow path augmentation options",
        "Flow-path augmentation option 03",
        title_range="B25:Q25",
        note_ranges=("B3:Q8",),
        table_range="B26:Q34",
        header_rows=2,
        expand_merged_data=True,
    ),
    parse_table_set(
        "Flow path augmentation options",
        "Flow-path augmentation option 04",
        title_range="B36:Q36",
        note_ranges=("B3:Q8",),
        table_range="B37:Q43",
        header_rows=2,
        expand_merged_data=True,
    ),
    parse_table_set(
        "Flow path augmentation options",
        "Flow-path augmentation option 05",
        title_range="B45:Q45",
        note_ranges=("B3:Q8",),
        table_range="B46:Q51",
        header_rows=2,
        expand_merged_data=True,
    ),
    parse_table_set(
        "Flow path augmentation options",
        "Flow-path augmentation option 06",
        title_range="B53:Q53",
        note_ranges=("B3:Q8",),
        table_range="B54:Q65",
        header_rows=2,
        expand_merged_data=True,
    ),
    parse_table_set(
        "Flow path augmentation options",
        "Flow-path augmentation option 07",
        title_range="B67:Q67",
        note_ranges=("B3:Q8",),
        table_range="B68:Q74",
        header_rows=2,
        expand_merged_data=True,
    ),
    parse_table_set(
        "Flow path augmentation options",
        "Flow-path augmentation option 08",
        title_range="B76:Q76",
        note_ranges=("B3:Q8",),
        table_range="B77:Q79",
        header_rows=2,
        expand_merged_data=True,
    ),
    parse_table_set(
        "Flow path augmentation options",
        "Flow-path augmentation option 09",
        title_range="B81:Q81",
        note_ranges=("B3:Q8",),
        table_range="B82:Q86",
        header_rows=2,
        expand_merged_data=True,
    ),
    parse_table_set(
        "Flow path augmentation options",
        "Flow-path augmentation option 10",
        title_range="B88:Q88",
        note_ranges=("B3:Q8",),
        table_range="B89:Q93",
        header_rows=2,
        expand_merged_data=True,
    ),
    parse_table_set(
        "Flow path augmentation options",
        "Flow-path augmentation option 11",
        title_range="B95:Q95",
        note_ranges=("B3:Q8",),
        table_range="B96:Q101",
        header_rows=2,
        expand_merged_data=True,
    ),
    parse_table_set(
        "Flow path augmentation options",
        "Flow-path augmentation option 12",
        title_range="B103:Q103",
        note_ranges=("B3:Q8",),
        table_range="B104:Q110",
        header_rows=2,
        expand_merged_data=True,
    ),
    parse_table_set(
        "Flow path augmentation options",
        "Flow-path augmentation option 13",
        title_range="B112:Q112",
        note_ranges=("B3:Q8",),
        table_range="B113:Q118",
        header_rows=2,
        expand_merged_data=True,
    ),
    parse_table_set(
        "Flow path augmentation options",
        "Flow-path augmentation option 14",
        title_range="B120:Q120",
        note_ranges=("B3:Q8",),
        table_range="B121:Q127",
        header_rows=2,
        expand_merged_data=True,
    ),
]
for table_set in flow_path_augmentation_options_flow_path_augmentation_options:
    show_table(table_set)
