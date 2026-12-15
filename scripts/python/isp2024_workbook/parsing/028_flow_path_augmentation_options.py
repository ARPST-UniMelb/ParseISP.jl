# %% [markdown]
# ## Flow Path Augmentation options
#
# Exploratory source partitions from the literal workbook. Each table set reads
# title, notes, and table separately; ranges remain visible for human review.

# %% [markdown]
# ### Flow path augmentation options
#
# Source text: title `B1:J1`; notes `B2:B8`.

# %%
flow_path_augmentation_options_text_01 = read_text_section(
    "Flow Path Augmentation options",
    "Flow path augmentation options",
    title_range="B2:J2",
    note_ranges=("B3:B8",),
)
show_text_section(flow_path_augmentation_options_text_01)

# %% [markdown]
# ### Central Queensland (CQ) to North Queensland (NQ)
#
# Table set: title `B10:B10`; notes `none`; table `B11:O14`.

# %%
flow_path_augmentation_options_table_01 = read_table_set(
    "Flow Path Augmentation options",
    "Central Queensland (CQ) to North Queensland (NQ)",
    title_range="B10:B10",
    note_ranges=(),
    table_range="B11:O14",
)
show_table(flow_path_augmentation_options_table_01)

# %% [markdown]
# ### Central Queensland (CQ) to Gladstone Grid (GG)
#
# Table set: title `B17:B17`; notes `none`; table `B18:O20`.

# %%
flow_path_augmentation_options_table_02 = read_table_set(
    "Flow Path Augmentation options",
    "Central Queensland (CQ) to Gladstone Grid (GG)",
    title_range="B17:B17",
    note_ranges=(),
    table_range="B18:O20",
)
show_table(flow_path_augmentation_options_table_02)

# %% [markdown]
# ### Southern Queensland (SQ) to Central Queensland (CQ)
#
# Table set: title `B22:B22`; notes `none`; table `B23:O29`.

# %%
flow_path_augmentation_options_table_03 = read_table_set(
    "Flow Path Augmentation options",
    "Southern Queensland (SQ) to Central Queensland (CQ)",
    title_range="B22:B22",
    note_ranges=(),
    table_range="B23:O29",
)
show_table(flow_path_augmentation_options_table_03)

# %% [markdown]
# ### Northern NSW (NNSW) to Southern Queensland (SQ)
#
# Table set: title `B31:B31`; notes `none`; table `B32:O38`.

# %%
flow_path_augmentation_options_table_04 = read_table_set(
    "Flow Path Augmentation options",
    "Northern NSW (NNSW) to Southern Queensland (SQ)",
    title_range="B31:B31",
    note_ranges=(),
    table_range="B32:O38",
)
show_table(flow_path_augmentation_options_table_04)

# %% [markdown]
# ### Central NSW to Northern NSW
#
# Table set: title `B40:B40`; notes `none`; table `B41:O47`.

# %%
flow_path_augmentation_options_table_05 = read_table_set(
    "Flow Path Augmentation options",
    "Central NSW to Northern NSW",
    title_range="B40:B40",
    note_ranges=(),
    table_range="B41:O47",
)
show_table(flow_path_augmentation_options_table_05)

# %% [markdown]
# ### Central NSW (CNSW) to Sydney, Newcastle and Wollongong (SNW)
#
# Table set: title `B49:B49`; notes `none`; table `B50:O62`.

# %%
flow_path_augmentation_options_table_06 = read_table_set(
    "Flow Path Augmentation options",
    "Central NSW (CNSW) to Sydney, Newcastle and Wollongong (SNW)",
    title_range="B49:B49",
    note_ranges=(),
    table_range="B50:O62",
)
show_table(flow_path_augmentation_options_table_06)

# %% [markdown]
# ### Southern NSW to Central NSW
#
# Table set: title `B64:B64`; notes `none`; table `B65:O70`.

# %%
flow_path_augmentation_options_table_07 = read_table_set(
    "Flow Path Augmentation options",
    "Southern NSW to Central NSW",
    title_range="B64:B64",
    note_ranges=(),
    table_range="B65:O70",
)
show_table(flow_path_augmentation_options_table_07)

# %% [markdown]
# ### Victoria to Southern NSW
#
# Table set: title `B72:B72`; notes `none`; table `B73:O75`.

# %%
flow_path_augmentation_options_table_08 = read_table_set(
    "Flow Path Augmentation options",
    "Victoria to Southern NSW",
    title_range="B72:B72",
    note_ranges=(),
    table_range="B73:O75",
)
show_table(flow_path_augmentation_options_table_08)

# %% [markdown]
# ### Tasmania to Victoria
#
# Table set: title `B77:B77`; notes `none`; table `B78:O81`.

# %%
flow_path_augmentation_options_table_09 = read_table_set(
    "Flow Path Augmentation options",
    "Tasmania to Victoria",
    title_range="B77:B77",
    note_ranges=(),
    table_range="B78:O81",
)
show_table(flow_path_augmentation_options_table_09)

# %% [markdown]
# ### Victoria to South East South Australia
#
# Table set: title `B84:B84`; notes `none`; table `B85:O88`.

# %%
flow_path_augmentation_options_table_10 = read_table_set(
    "Flow Path Augmentation options",
    "Victoria to South East South Australia",
    title_range="B84:B84",
    note_ranges=(),
    table_range="B85:O88",
)
show_table(flow_path_augmentation_options_table_10)

# %% [markdown]
# ### South East South Australia to Central South Australia
#
# Table set: title `B91:B91`; notes `none`; table `B92:O94`.

# %%
flow_path_augmentation_options_table_11 = read_table_set(
    "Flow Path Augmentation options",
    "South East South Australia to Central South Australia",
    title_range="B91:B91",
    note_ranges=(),
    table_range="B92:O94",
)
show_table(flow_path_augmentation_options_table_11)

# %% [markdown]
# ### Source notes 2
#
# Source text: title `B97:B97`; notes `B98:B109`.

# %%
flow_path_augmentation_options_text_02 = read_text_section(
    "Flow Path Augmentation options",
    "source notes 2",
    title_range="B97:B97",
    note_ranges=("B98:B109",),
)
show_text_section(flow_path_augmentation_options_text_02)


flow_path_augmentation_options_layout_artifact = read_source_block(
    "Flow Path Augmentation options",
    "layout artifact",
    role="helper",
    cell_range="J1:J1",
)
show_source_block(flow_path_augmentation_options_layout_artifact)
