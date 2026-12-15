# %% [markdown]
# ## DSP
#
# Exploratory source partitions from the literal workbook. Each table set reads
# title, notes, and table separately; ranges remain visible for human review.

# %% [markdown]
# ### Sheet description
#
# Source text: title `B2:B2`; notes `B3:O5`.

# %%
dsp_description = read_text_section(
    "DSP", "sheet description", title_range="B2:B2", note_ranges=("B3:O5",)
)
show_text_section(dsp_description)

# %% [markdown]
# ### Green Energy Exports
#
# Table set: title `B7:B7`; notes `B8:B9, B17:B17`; table `B10:AG16`.

# %%
dsp_table_02 = read_table_set(
    "DSP",
    "Green Energy Exports",
    title_range="B7:B7",
    note_ranges=("B8:B9", "B17:B17"),
    table_range="B10:AG16",
)
show_table(dsp_table_02)

# %% [markdown]
# ### Winter
#
# Table set: title `B19:B19`; notes `none`; table `B20:AG26`.

# %%
dsp_table_03 = read_table_set(
    "DSP", "Winter", title_range="B19:B19", note_ranges=(), table_range="B20:AG26"
)
show_table(dsp_table_03)

# %% [markdown]
# ### Queensland
#
# Table set: title `B28:B28`; notes `B29:B29`; table `B30:AG36`.

# %%
dsp_table_04 = read_table_set(
    "DSP",
    "Queensland",
    title_range="B28:B28",
    note_ranges=("B29:B29",),
    table_range="B30:AG36",
)
show_table(dsp_table_04)

# %% [markdown]
# ### Winter
#
# Table set: title `B38:B38`; notes `none`; table `B39:AG45`.

# %%
dsp_table_05 = read_table_set(
    "DSP", "Winter", title_range="B38:B38", note_ranges=(), table_range="B39:AG45"
)
show_table(dsp_table_05)

# %% [markdown]
# ### South Australia
#
# Table set: title `B47:B47`; notes `B48:B48`; table `B49:AG55`.

# %%
dsp_table_06 = read_table_set(
    "DSP",
    "South Australia",
    title_range="B47:B47",
    note_ranges=("B48:B48",),
    table_range="B49:AG55",
)
show_table(dsp_table_06)

# %% [markdown]
# ### Winter
#
# Table set: title `B57:B57`; notes `none`; table `B58:AG64`.

# %%
dsp_table_07 = read_table_set(
    "DSP", "Winter", title_range="B57:B57", note_ranges=(), table_range="B58:AG64"
)
show_table(dsp_table_07)

# %% [markdown]
# ### Tasmania
#
# Table set: title `B66:B66`; notes `B67:B67`; table `B68:AG74`.

# %%
dsp_table_08 = read_table_set(
    "DSP",
    "Tasmania",
    title_range="B66:B66",
    note_ranges=("B67:B67",),
    table_range="B68:AG74",
)
show_table(dsp_table_08)

# %% [markdown]
# ### Winter
#
# Table set: title `B76:B76`; notes `none`; table `B77:AG83`.

# %%
dsp_table_09 = read_table_set(
    "DSP", "Winter", title_range="B76:B76", note_ranges=(), table_range="B77:AG83"
)
show_table(dsp_table_09)

# %% [markdown]
# ### Victoria
#
# Table set: title `B85:B85`; notes `B86:B86`; table `B87:AG93`.

# %%
dsp_table_10 = read_table_set(
    "DSP",
    "Victoria",
    title_range="B85:B85",
    note_ranges=("B86:B86",),
    table_range="B87:AG93",
)
show_table(dsp_table_10)

# %% [markdown]
# ### Winter
#
# Table set: title `B95:B95`; notes `none`; table `B96:AG102`.

# %%
dsp_table_11 = read_table_set(
    "DSP", "Winter", title_range="B95:B95", note_ranges=(), table_range="B96:AG102"
)
show_table(dsp_table_11)

# %% [markdown]
# ### Progressive Change
#
# Table set: title `B105:B105`; notes `B106:B107, B115:B115`; table `B108:AG114`.

# %%
dsp_table_12 = read_table_set(
    "DSP",
    "Progressive Change",
    title_range="B105:B105",
    note_ranges=("B106:B107", "B115:B115"),
    table_range="B108:AG114",
)
show_table(dsp_table_12)

# %% [markdown]
# ### Winter
#
# Table set: title `B117:B117`; notes `none`; table `B118:AG124`.

# %%
dsp_table_13 = read_table_set(
    "DSP", "Winter", title_range="B117:B117", note_ranges=(), table_range="B118:AG124"
)
show_table(dsp_table_13)

# %% [markdown]
# ### Queensland
#
# Table set: title `B126:B126`; notes `B127:B127`; table `B128:AG134`.

# %%
dsp_table_14 = read_table_set(
    "DSP",
    "Queensland",
    title_range="B126:B126",
    note_ranges=("B127:B127",),
    table_range="B128:AG134",
)
show_table(dsp_table_14)

# %% [markdown]
# ### Winter
#
# Table set: title `B136:B136`; notes `none`; table `B137:AG143`.

# %%
dsp_table_15 = read_table_set(
    "DSP", "Winter", title_range="B136:B136", note_ranges=(), table_range="B137:AG143"
)
show_table(dsp_table_15)

# %% [markdown]
# ### South Australia
#
# Table set: title `B145:B145`; notes `B146:B146`; table `B147:AG153`.

# %%
dsp_table_16 = read_table_set(
    "DSP",
    "South Australia",
    title_range="B145:B145",
    note_ranges=("B146:B146",),
    table_range="B147:AG153",
)
show_table(dsp_table_16)

# %% [markdown]
# ### Winter
#
# Table set: title `B155:B155`; notes `none`; table `B156:AG162`.

# %%
dsp_table_17 = read_table_set(
    "DSP", "Winter", title_range="B155:B155", note_ranges=(), table_range="B156:AG162"
)
show_table(dsp_table_17)

# %% [markdown]
# ### Tasmania
#
# Table set: title `B164:B164`; notes `B165:B165`; table `B166:AG172`.

# %%
dsp_table_18 = read_table_set(
    "DSP",
    "Tasmania",
    title_range="B164:B164",
    note_ranges=("B165:B165",),
    table_range="B166:AG172",
)
show_table(dsp_table_18)

# %% [markdown]
# ### Winter
#
# Table set: title `B174:B174`; notes `none`; table `B175:AG181`.

# %%
dsp_table_19 = read_table_set(
    "DSP", "Winter", title_range="B174:B174", note_ranges=(), table_range="B175:AG181"
)
show_table(dsp_table_19)

# %% [markdown]
# ### Victoria
#
# Table set: title `B183:B183`; notes `B184:B184`; table `B185:AG191`.

# %%
dsp_table_20 = read_table_set(
    "DSP",
    "Victoria",
    title_range="B183:B183",
    note_ranges=("B184:B184",),
    table_range="B185:AG191",
)
show_table(dsp_table_20)

# %% [markdown]
# ### Winter
#
# Table set: title `B193:B193`; notes `none`; table `B194:AG200`.

# %%
dsp_table_21 = read_table_set(
    "DSP", "Winter", title_range="B193:B193", note_ranges=(), table_range="B194:AG200"
)
show_table(dsp_table_21)

# %% [markdown]
# ### Step Change
#
# Table set: title `B203:B203`; notes `B204:B205, B213:B213`; table `B206:AG212`.

# %%
dsp_table_22 = read_table_set(
    "DSP",
    "Step Change",
    title_range="B203:B203",
    note_ranges=("B204:B205", "B213:B213"),
    table_range="B206:AG212",
)
show_table(dsp_table_22)

# %% [markdown]
# ### Winter
#
# Table set: title `B215:B215`; notes `none`; table `B216:AG222`.

# %%
dsp_table_23 = read_table_set(
    "DSP", "Winter", title_range="B215:B215", note_ranges=(), table_range="B216:AG222"
)
show_table(dsp_table_23)

# %% [markdown]
# ### Queensland
#
# Table set: title `B224:B224`; notes `B225:B225`; table `B226:AG232`.

# %%
dsp_table_24 = read_table_set(
    "DSP",
    "Queensland",
    title_range="B224:B224",
    note_ranges=("B225:B225",),
    table_range="B226:AG232",
)
show_table(dsp_table_24)

# %% [markdown]
# ### Winter
#
# Table set: title `B234:B234`; notes `none`; table `B235:AG241`.

# %%
dsp_table_25 = read_table_set(
    "DSP", "Winter", title_range="B234:B234", note_ranges=(), table_range="B235:AG241"
)
show_table(dsp_table_25)

# %% [markdown]
# ### South Australia
#
# Table set: title `B243:B243`; notes `B244:B244`; table `B245:AG251`.

# %%
dsp_table_26 = read_table_set(
    "DSP",
    "South Australia",
    title_range="B243:B243",
    note_ranges=("B244:B244",),
    table_range="B245:AG251",
)
show_table(dsp_table_26)

# %% [markdown]
# ### Winter
#
# Table set: title `B253:B253`; notes `none`; table `B254:AG260`.

# %%
dsp_table_27 = read_table_set(
    "DSP", "Winter", title_range="B253:B253", note_ranges=(), table_range="B254:AG260"
)
show_table(dsp_table_27)

# %% [markdown]
# ### Tasmania
#
# Table set: title `B262:B262`; notes `B263:B263`; table `B264:AG270`.

# %%
dsp_table_28 = read_table_set(
    "DSP",
    "Tasmania",
    title_range="B262:B262",
    note_ranges=("B263:B263",),
    table_range="B264:AG270",
)
show_table(dsp_table_28)

# %% [markdown]
# ### Winter
#
# Table set: title `B272:B272`; notes `none`; table `B273:AG279`.

# %%
dsp_table_29 = read_table_set(
    "DSP", "Winter", title_range="B272:B272", note_ranges=(), table_range="B273:AG279"
)
show_table(dsp_table_29)

# %% [markdown]
# ### Victoria
#
# Table set: title `B281:B281`; notes `B282:B282`; table `B283:AG289`.

# %%
dsp_table_30 = read_table_set(
    "DSP",
    "Victoria",
    title_range="B281:B281",
    note_ranges=("B282:B282",),
    table_range="B283:AG289",
)
show_table(dsp_table_30)

# %% [markdown]
# ### Winter
#
# Table set: title `B291:B291`; notes `none`; table `B292:AG298`.

# %%
dsp_table_31 = read_table_set(
    "DSP", "Winter", title_range="B291:B291", note_ranges=(), table_range="B292:AG298"
)
show_table(dsp_table_31)
