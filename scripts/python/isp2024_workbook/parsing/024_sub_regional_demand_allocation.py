# %% [markdown]
# ## Sub-regional demand allocation

sub_regional_demand_allocation_overview = read_text_section(
    "Sub-regional demand allocation",
    "overview",
    title_range="B2:B2",
    note_ranges=("B3:B10",),
)
show_text_section(sub_regional_demand_allocation_overview)

sub_regional_demand_allocation_network_representation_link = read_source_block(
    "Sub-regional demand allocation",
    "network representation link",
    role="navigation",
    cell_range="E4:E4",
)
show_source_block(sub_regional_demand_allocation_network_representation_link)

sub_regional_demand_allocation_layout_artifacts = read_source_block(
    "Sub-regional demand allocation",
    "layout artifacts",
    role="helper",
    cell_range="AI1:AI12",
)
show_source_block(sub_regional_demand_allocation_layout_artifacts)

sub_regional_demand_allocation_rooftop_pv_allocation = read_text_section(
    "Sub-regional demand allocation",
    "rooftop pv allocation",
    title_range="B13:B13",
    note_ranges=("B14:B14",),
)
show_text_section(sub_regional_demand_allocation_rooftop_pv_allocation)

# %% [markdown]
# ### Rooftop PV (Capacity, % of regional allocation) — Progressive Change
#
# Table set: title `B16:B16`; notes `B3:B3, B13:B14`; table `B17:AG32`.

# %%
sub_regional_demand_allocation_rooftop_pv_progressive_change = read_table_set(
    "Sub-regional demand allocation",
    "Rooftop PV (Capacity, % of regional allocation) — Progressive Change",
    title_range="B16:B16",
    note_ranges=("B3:B3", "B13:B14"),
    table_range="B17:AG32",
)
show_table(sub_regional_demand_allocation_rooftop_pv_progressive_change)

# %% [markdown]
# ### Rooftop PV (Capacity, % of regional allocation) — Step Change
#
# Table set: title `B34:B34`; notes `B3:B3, B13:B14`; table `B35:AG50`.

# %%
sub_regional_demand_allocation_rooftop_pv_step_change = read_table_set(
    "Sub-regional demand allocation",
    "Rooftop PV (Capacity, % of regional allocation) — Step Change",
    title_range="B34:B34",
    note_ranges=("B3:B3", "B13:B14"),
    table_range="B35:AG50",
)
show_table(sub_regional_demand_allocation_rooftop_pv_step_change)

# %% [markdown]
# ### Rooftop PV (Capacity, % of regional allocation) — Green Energy Exports
#
# Table set: title `B52:B52`; notes `B3:B3, B13:B14`; table `B53:AG68`.

# %%
sub_regional_demand_allocation_rooftop_pv_green_energy_exports = read_table_set(
    "Sub-regional demand allocation",
    "Rooftop PV (Capacity, % of regional allocation) — Green Energy Exports",
    title_range="B52:B52",
    note_ranges=("B3:B3", "B13:B14"),
    table_range="B53:AG68",
)
show_table(sub_regional_demand_allocation_rooftop_pv_green_energy_exports)

# %% [markdown]
# ### PVNSG (Capacity, % of regional allocation)
#
# Source text: title `B70:B70`; notes `B71:B71`.

# %%
sub_regional_demand_allocation_text_01 = read_text_section(
    "Sub-regional demand allocation",
    "PVNSG (Capacity, % of regional allocation)",
    title_range="B70:B70",
    note_ranges=("B71:B71",),
)
show_text_section(sub_regional_demand_allocation_text_01)

# %% [markdown]
# ### PVNSG (Capacity, % of regional allocation) — Progressive Change
#
# Table set: title `B73:B73`; notes `B3:B3, B70:B71`; table `B74:AG89`.

# %%
sub_regional_demand_allocation_pvnsg_progressive_change = read_table_set(
    "Sub-regional demand allocation",
    "PVNSG (Capacity, % of regional allocation) — Progressive Change",
    title_range="B73:B73",
    note_ranges=("B3:B3", "B70:B71"),
    table_range="B74:AG89",
)
show_table(sub_regional_demand_allocation_pvnsg_progressive_change)

# %% [markdown]
# ### PVNSG (Capacity, % of regional allocation) — Step Change
#
# Table set: title `B91:B91`; notes `B3:B3, B70:B71`; table `B92:AG107`.

# %%
sub_regional_demand_allocation_pvnsg_step_change = read_table_set(
    "Sub-regional demand allocation",
    "PVNSG (Capacity, % of regional allocation) — Step Change",
    title_range="B91:B91",
    note_ranges=("B3:B3", "B70:B71"),
    table_range="B92:AG107",
)
show_table(sub_regional_demand_allocation_pvnsg_step_change)

# %% [markdown]
# ### PVNSG (Capacity, % of regional allocation) — Green Energy Exports
#
# Table set: title `B109:B109`; notes `B3:B3, B70:B71`; table `B110:AG125`.

# %%
sub_regional_demand_allocation_pvnsg_green_energy_exports = read_table_set(
    "Sub-regional demand allocation",
    "PVNSG (Capacity, % of regional allocation) — Green Energy Exports",
    title_range="B109:B109",
    note_ranges=("B3:B3", "B70:B71"),
    table_range="B110:AG125",
)
show_table(sub_regional_demand_allocation_pvnsg_green_energy_exports)

# %% [markdown]
# ### Aggregated BEV and PHEV (Energy, % of regional allocation)
#
# Source text: title `B127:B127`; notes `B128:B128`.

# %%
sub_regional_demand_allocation_text_02 = read_text_section(
    "Sub-regional demand allocation",
    "Aggregated BEV and PHEV (Energy, % of regional allocation)",
    title_range="B127:B127",
    note_ranges=("B128:B128",),
)
show_text_section(sub_regional_demand_allocation_text_02)

# %% [markdown]
# ### Progressive Change
#
# Table set: title `B130:B130`; notes `none`; table `B131:AG146`.

# %%
sub_regional_demand_allocation_table_08 = read_table_set(
    "Sub-regional demand allocation",
    "Progressive Change",
    title_range="B130:B130",
    note_ranges=(),
    table_range="B131:AG146",
)
show_table(sub_regional_demand_allocation_table_08)

# %% [markdown]
# ### Step Change
#
# Table set: title `B148:B148`; notes `none`; table `B149:AG164`.

# %%
sub_regional_demand_allocation_table_09 = read_table_set(
    "Sub-regional demand allocation",
    "Step Change",
    title_range="B148:B148",
    note_ranges=(),
    table_range="B149:AG164",
)
show_table(sub_regional_demand_allocation_table_09)

# %% [markdown]
# ### Green Energy Exports
#
# Table set: title `B166:B166`; notes `none`; table `B167:AG182`.

# %%
sub_regional_demand_allocation_table_10 = read_table_set(
    "Sub-regional demand allocation",
    "Green Energy Exports",
    title_range="B166:B166",
    note_ranges=(),
    table_range="B167:AG182",
)
show_table(sub_regional_demand_allocation_table_10)

# %% [markdown]
# ### FCEV (Uptake, % of regional allocation)
#
# Source text: title `B184:B184`; notes `B185:B185`.

# %%
sub_regional_demand_allocation_text_03 = read_text_section(
    "Sub-regional demand allocation",
    "FCEV (Uptake, % of regional allocation)",
    title_range="B184:B184",
    note_ranges=("B185:B185",),
)
show_text_section(sub_regional_demand_allocation_text_03)

# %% [markdown]
# ### FCEV (Uptake, % of regional allocation) — Progressive Change
#
# Table set: title `B187:B187`; notes `B3:B3, B184:B185`; table `B188:AG203`.

# %%
sub_regional_demand_allocation_fcev_progressive_change = read_table_set(
    "Sub-regional demand allocation",
    "FCEV (Uptake, % of regional allocation) — Progressive Change",
    title_range="B187:B187",
    note_ranges=("B3:B3", "B184:B185"),
    table_range="B188:AG203",
)
show_table(sub_regional_demand_allocation_fcev_progressive_change)

# %% [markdown]
# ### FCEV (Uptake, % of regional allocation) — Step Change
#
# Table set: title `B205:B205`; notes `B3:B3, B184:B185`; table `B206:AG221`.

# %%
sub_regional_demand_allocation_fcev_step_change = read_table_set(
    "Sub-regional demand allocation",
    "FCEV (Uptake, % of regional allocation) — Step Change",
    title_range="B205:B205",
    note_ranges=("B3:B3", "B184:B185"),
    table_range="B206:AG221",
)
show_table(sub_regional_demand_allocation_fcev_step_change)

# %% [markdown]
# ### FCEV (Uptake, % of regional allocation) — Green Energy Exports
#
# Table set: title `B223:B223`; notes `B3:B3, B184:B185`; table `B224:AG239`.

# %%
sub_regional_demand_allocation_fcev_green_energy_exports = read_table_set(
    "Sub-regional demand allocation",
    "FCEV (Uptake, % of regional allocation) — Green Energy Exports",
    title_range="B223:B223",
    note_ranges=("B3:B3", "B184:B185"),
    table_range="B224:AG239",
)
show_table(sub_regional_demand_allocation_fcev_green_energy_exports)

# %% [markdown]
# ### Embedded energy storages (small-scale batteries, % of regional allocation)
#
# Source text: title `B241:B241`; notes `B242:B242`.

# %%
sub_regional_demand_allocation_text_04 = read_text_section(
    "Sub-regional demand allocation",
    "Embedded energy storages (small-scale batteries, % of regional allocation)",
    title_range="B241:B241",
    note_ranges=("B242:B242",),
)
show_text_section(sub_regional_demand_allocation_text_04)

# %% [markdown]
# ### Embedded energy storages (small-scale batteries, % of regional allocation) — Progressive Change
#
# Table set: title `B244:B244`; notes `B3:B3, B9:B9, B241:B242`; table `B245:AG260`.

# %%
sub_regional_demand_allocation_embedded_energy_storages_progressive_change = read_table_set(
    "Sub-regional demand allocation",
    "Embedded energy storages (small-scale batteries, % of regional allocation) — Progressive Change",
    title_range="B244:B244",
    note_ranges=("B3:B3", "B9:B9", "B241:B242"),
    table_range="B245:AG260",
)
show_table(sub_regional_demand_allocation_embedded_energy_storages_progressive_change)

# %% [markdown]
# ### Embedded energy storages (small-scale batteries, % of regional allocation) — Step Change
#
# Table set: title `B262:B262`; notes `B3:B3, B9:B9, B241:B242`; table `B263:AG278`.

# %%
sub_regional_demand_allocation_embedded_energy_storages_step_change = read_table_set(
    "Sub-regional demand allocation",
    "Embedded energy storages (small-scale batteries, % of regional allocation) — Step Change",
    title_range="B262:B262",
    note_ranges=("B3:B3", "B9:B9", "B241:B242"),
    table_range="B263:AG278",
)
show_table(sub_regional_demand_allocation_embedded_energy_storages_step_change)

# %% [markdown]
# ### Embedded energy storages (small-scale batteries, % of regional allocation) — Green Energy Exports
#
# Table set: title `B280:B280`; notes `B3:B3, B9:B9, B241:B242`; table `B281:AG296`.

# %%
sub_regional_demand_allocation_embedded_energy_storages_green_energy_exports = read_table_set(
    "Sub-regional demand allocation",
    "Embedded energy storages (small-scale batteries, % of regional allocation) — Green Energy Exports",
    title_range="B280:B280",
    note_ranges=("B3:B3", "B9:B9", "B241:B242"),
    table_range="B281:AG296",
)
show_table(sub_regional_demand_allocation_embedded_energy_storages_green_energy_exports)

# %% [markdown]
# ### Aggregated embedded energy storages (small-scale batteries, % of regional allocation)
#
# Source text: title `B298:B298`; notes `B299:B299`.

# %%
sub_regional_demand_allocation_text_05 = read_text_section(
    "Sub-regional demand allocation",
    "Aggregated embedded energy storages (small-scale batteries, % of regional allocation)",
    title_range="B298:B298",
    note_ranges=("B299:B299",),
)
show_text_section(sub_regional_demand_allocation_text_05)

# %% [markdown]
# ### Aggregated embedded energy storages (small-scale batteries, % of regional allocation) — Progressive Change
#
# Table set: title `B301:B301`; notes `B3:B3, B9:B9, B298:B299`; table `B302:AG317`.

# %%
sub_regional_demand_allocation_aggregated_energy_storages_progressive_change = read_table_set(
    "Sub-regional demand allocation",
    "Aggregated embedded energy storages (small-scale batteries, % of regional allocation) — Progressive Change",
    title_range="B301:B301",
    note_ranges=("B3:B3", "B9:B9", "B298:B299"),
    table_range="B302:AG317",
)
show_table(sub_regional_demand_allocation_aggregated_energy_storages_progressive_change)

# %% [markdown]
# ### Aggregated embedded energy storages (small-scale batteries, % of regional allocation) — Step Change
#
# Table set: title `B319:B319`; notes `B3:B3, B9:B9, B298:B299`; table `B320:AG335`.

# %%
sub_regional_demand_allocation_aggregated_energy_storages_step_change = read_table_set(
    "Sub-regional demand allocation",
    "Aggregated embedded energy storages (small-scale batteries, % of regional allocation) — Step Change",
    title_range="B319:B319",
    note_ranges=("B3:B3", "B9:B9", "B298:B299"),
    table_range="B320:AG335",
)
show_table(sub_regional_demand_allocation_aggregated_energy_storages_step_change)

# %% [markdown]
# ### Aggregated embedded energy storages (small-scale batteries, % of regional allocation) — Green Energy Exports
#
# Table set: title `B337:B337`; notes `B3:B3, B9:B9, B298:B299`; table `B338:AG353`.

# %%
sub_regional_demand_allocation_aggregated_energy_storages_green_energy_exports = read_table_set(
    "Sub-regional demand allocation",
    "Aggregated embedded energy storages (small-scale batteries, % of regional allocation) — Green Energy Exports",
    title_range="B337:B337",
    note_ranges=("B3:B3", "B9:B9", "B298:B299"),
    table_range="B338:AG353",
)
show_table(
    sub_regional_demand_allocation_aggregated_energy_storages_green_energy_exports
)
