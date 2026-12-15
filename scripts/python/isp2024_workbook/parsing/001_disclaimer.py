# %% [markdown]
# ## Disclaimer
#
# Exploratory source partitions from the literal workbook. Each table set reads
# title, notes, and table separately; ranges remain visible for human review.

# %% [markdown]
# ### Disclaimer
#
# Source text: title `B2:B2`; notes `none`.

# %%
disclaimer_text_01 = read_text_section(
    "Disclaimer", "Disclaimer", title_range="B2:B2", note_ranges=()
)
show_text_section(disclaimer_text_01)

# %% [markdown]
# ### Source notes 2
#
# Source text: title `B4:B4`; notes `B5:B5`.

# %%
disclaimer_text_02 = read_text_section(
    "Disclaimer", "source notes 2", title_range="B4:B4", note_ranges=("B5:B5",)
)
show_text_section(disclaimer_text_02)

# %% [markdown]
# ### Source notes 3
#
# Source text: title `B7:B7`; notes `B8:B9`.

# %%
disclaimer_text_03 = read_text_section(
    "Disclaimer", "source notes 3", title_range="B7:B7", note_ranges=("B8:B9",)
)
show_text_section(disclaimer_text_03)

# %% [markdown]
# ### Source notes 4
#
# Source text: title `B11:B11`; notes `B12:B14`.

# %%
disclaimer_text_04 = read_text_section(
    "Disclaimer", "source notes 4", title_range="B11:B11", note_ranges=("B12:B14",)
)
show_text_section(disclaimer_text_04)

# %% [markdown]
# ### Source notes 5
#
# Source text: title `B16:B16`; notes `B17:B17`.

# %%
disclaimer_text_05 = read_text_section(
    "Disclaimer", "source notes 5", title_range="B16:B16", note_ranges=("B17:B17",)
)
show_text_section(disclaimer_text_05)

# %% [markdown]
# ### Source notes 6
#
# Source text: title `B19:B19`; notes `B20:B21`.

# %%
disclaimer_text_06 = read_text_section(
    "Disclaimer", "source notes 6", title_range="B19:B19", note_ranges=("B20:B21",)
)
show_text_section(disclaimer_text_06)

# %% [markdown]
# ### Source notes 7
#
# Source text: title `B23:B23`; notes `B24:B24`.

# %%
disclaimer_text_07 = read_text_section(
    "Disclaimer", "source notes 7", title_range="B23:B23", note_ranges=("B24:B24",)
)
show_text_section(disclaimer_text_07)

# %% [markdown]
# ### Source notes 8
#
# Source text: title `B26:B26`; notes `B27:B30`.

# %%
disclaimer_text_08 = read_text_section(
    "Disclaimer", "source notes 8", title_range="B26:B26", note_ranges=("B27:B30",)
)
show_text_section(disclaimer_text_08)
