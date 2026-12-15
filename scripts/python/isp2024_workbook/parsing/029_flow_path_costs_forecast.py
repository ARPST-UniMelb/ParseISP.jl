# %% [markdown]
# ## Flow Path costs forecast
#
# Exploratory source partitions from the literal workbook. Each table set reads
# title, notes, and table separately; ranges remain visible for human review.

# %% [markdown]
# ### Flow path augmentation cost forecasts (real 2023 dollars)
#
# Source text: title `B1:J1`; notes `B2:B5`.

# %%
flow_path_costs_forecast_text_01 = read_text_section(
    "Flow Path costs forecast",
    "Flow path augmentation cost forecasts (real 2023 dollars)",
    title_range="B2:J2",
    note_ranges=("B3:B5",),
)
show_text_section(flow_path_costs_forecast_text_01)

# %% [markdown]
# ### Step Change and Green Energy Exports — Central Queensland (CQ) to North Queensland (NQ) (real 2023 dollars)
#
# Table set: title `B8:B8`; notes `B2:B5, B7:B7`; table `B9:AJ11`.

# %%
flow_path_costs_forecast_step_change_green_energy_exports_cq_nq = read_table_set(
    "Flow Path costs forecast",
    "Step Change and Green Energy Exports — Central Queensland (CQ) to North Queensland (NQ) (real 2023 dollars)",
    title_range="B8:B8",
    note_ranges=("B2:B5", "B7:B7"),
    table_range="B9:AJ11",
)
show_table(flow_path_costs_forecast_step_change_green_energy_exports_cq_nq)

# %% [markdown]
# ### Step Change and Green Energy Exports — Central Queensland (CQ) to Gladstone Grid (GG) (real 2023 dollars)
#
# Table set: title `B13:B13`; notes `B2:B5, B7:B7, B78:B78`; table `B14:AJ15`.

# %%
flow_path_costs_forecast_step_change_green_energy_exports_cq_gg = read_table_set(
    "Flow Path costs forecast",
    "Step Change and Green Energy Exports — Central Queensland (CQ) to Gladstone Grid (GG) (real 2023 dollars)",
    title_range="B13:B13",
    note_ranges=("B2:B5", "B7:B7", "B78:B78"),
    table_range="B14:AJ15",
)
show_table(flow_path_costs_forecast_step_change_green_energy_exports_cq_gg)

# %% [markdown]
# ### Step Change and Green Energy Exports — Southern Queensland (SQ) to Central Queensland (CQ) (real 2023 dollars)
#
# Table set: title `B17:B17`; notes `B2:B5, B7:B7`; table `B18:AJ23`.

# %%
flow_path_costs_forecast_step_change_green_energy_exports_sq_cq = read_table_set(
    "Flow Path costs forecast",
    "Step Change and Green Energy Exports — Southern Queensland (SQ) to Central Queensland (CQ) (real 2023 dollars)",
    title_range="B17:B17",
    note_ranges=("B2:B5", "B7:B7"),
    table_range="B18:AJ23",
)
show_table(flow_path_costs_forecast_step_change_green_energy_exports_sq_cq)

# %% [markdown]
# ### Step Change and Green Energy Exports — Northern NSW (NNSW) to Southern Queensland (SQ) (real 2023 dollars)
#
# Table set: title `B25:B25`; notes `B2:B5, B7:B7, B78:B78`; table `B26:AJ31`.

# %%
flow_path_costs_forecast_step_change_green_energy_exports_nnsw_sq = read_table_set(
    "Flow Path costs forecast",
    "Step Change and Green Energy Exports — Northern NSW (NNSW) to Southern Queensland (SQ) (real 2023 dollars)",
    title_range="B25:B25",
    note_ranges=("B2:B5", "B7:B7", "B78:B78"),
    table_range="B26:AJ31",
)
show_table(flow_path_costs_forecast_step_change_green_energy_exports_nnsw_sq)

# %% [markdown]
# ### Step Change and Green Energy Exports — Central NSW to Northern NSW (real 2023 dollars)
#
# Table set: title `B33:B33`; notes `B2:B5, B7:B7`; table `B34:AJ39`.

# %%
flow_path_costs_forecast_step_change_green_energy_exports_cnsw_nnsw = read_table_set(
    "Flow Path costs forecast",
    "Step Change and Green Energy Exports — Central NSW to Northern NSW (real 2023 dollars)",
    title_range="B33:B33",
    note_ranges=("B2:B5", "B7:B7"),
    table_range="B34:AJ39",
)
show_table(flow_path_costs_forecast_step_change_green_energy_exports_cnsw_nnsw)

# %% [markdown]
# ### Step Change and Green Energy Exports — Central NSW (CNSW) to Sydney, Newcastle and Wollongong (SNW) (real 2023 dollars)
#
# Table set: title `B41:B41`; notes `B2:B5, B7:B7, B78:B78`; table `B42:AJ51`.

# %%
flow_path_costs_forecast_step_change_green_energy_exports_cnsw_snw = read_table_set(
    "Flow Path costs forecast",
    "Step Change and Green Energy Exports — Central NSW (CNSW) to Sydney, Newcastle and Wollongong (SNW) (real 2023 dollars)",
    title_range="B41:B41",
    note_ranges=("B2:B5", "B7:B7", "B78:B78"),
    table_range="B42:AJ51",
)
show_table(flow_path_costs_forecast_step_change_green_energy_exports_cnsw_snw)

# %% [markdown]
# ### Step Change and Green Energy Exports — Southern NSW to Central NSW (real 2023 dollars)
#
# Table set: title `B53:B53`; notes `B2:B5, B7:B7, B78:B78`; table `B54:AJ58`.

# %%
flow_path_costs_forecast_step_change_green_energy_exports_snsw_cnsw = read_table_set(
    "Flow Path costs forecast",
    "Step Change and Green Energy Exports — Southern NSW to Central NSW (real 2023 dollars)",
    title_range="B53:B53",
    note_ranges=("B2:B5", "B7:B7", "B78:B78"),
    table_range="B54:AJ58",
)
show_table(flow_path_costs_forecast_step_change_green_energy_exports_snsw_cnsw)

# %% [markdown]
# ### Step Change and Green Energy Exports — Victoria to Southern NSW (real 2023 dollars)
#
# Table set: title `B60:B60`; notes `B2:B5, B7:B7, B78:B78`; table `B61:AJ62`.

# %%
flow_path_costs_forecast_step_change_green_energy_exports_vic_snsw = read_table_set(
    "Flow Path costs forecast",
    "Step Change and Green Energy Exports — Victoria to Southern NSW (real 2023 dollars)",
    title_range="B60:B60",
    note_ranges=("B2:B5", "B7:B7", "B78:B78"),
    table_range="B61:AJ62",
)
show_table(flow_path_costs_forecast_step_change_green_energy_exports_vic_snsw)

# %% [markdown]
# ### Step Change and Green Energy Exports — Tasmania to Victoria (real 2023 dollars)
#
# Table set: title `B64:B64`; notes `B2:B5, B7:B7, B78:B78`; table `B65:AJ67`.

# %%
flow_path_costs_forecast_step_change_green_energy_exports_tas_vic = read_table_set(
    "Flow Path costs forecast",
    "Step Change and Green Energy Exports — Tasmania to Victoria (real 2023 dollars)",
    title_range="B64:B64",
    note_ranges=("B2:B5", "B7:B7", "B78:B78"),
    table_range="B65:AJ67",
)
show_table(flow_path_costs_forecast_step_change_green_energy_exports_tas_vic)

# %% [markdown]
# ### Step Change and Green Energy Exports — Victoria to South East South Australia (real 2023 dollars)
#
# Table set: title `B69:B69`; notes `B2:B5, B7:B7`; table `B70:AJ72`.

# %%
flow_path_costs_forecast_step_change_green_energy_exports_vic_sesa = read_table_set(
    "Flow Path costs forecast",
    "Step Change and Green Energy Exports — Victoria to South East South Australia (real 2023 dollars)",
    title_range="B69:B69",
    note_ranges=("B2:B5", "B7:B7"),
    table_range="B70:AJ72",
)
show_table(flow_path_costs_forecast_step_change_green_energy_exports_vic_sesa)

# %% [markdown]
# ### Step Change and Green Energy Exports — South East South Australia to Central South Australia (real 2023 dollars)
#
# Table set: title `B74:B74`; notes `B2:B5, B7:B7`; table `B75:AJ76`.

# %%
flow_path_costs_forecast_step_change_green_energy_exports_sesa_csa = read_table_set(
    "Flow Path costs forecast",
    "Step Change and Green Energy Exports — South East South Australia to Central South Australia (real 2023 dollars)",
    title_range="B74:B74",
    note_ranges=("B2:B5", "B7:B7"),
    table_range="B75:AJ76",
)
show_table(flow_path_costs_forecast_step_change_green_energy_exports_sesa_csa)

# %% [markdown]
# ### Step Change and Green Energy Exports — Preparatory activities (real 2023 dollars)
#
# Table set: title `B79:B79`; notes `B2:B5, B7:B7, B78:B78`; table `B80:AJ88`.

# %%
flow_path_costs_forecast_step_change_green_energy_exports_preparatory_activities = read_table_set(
    "Flow Path costs forecast",
    "Step Change and Green Energy Exports — Preparatory activities (real 2023 dollars)",
    title_range="B79:B79",
    note_ranges=("B2:B5", "B7:B7", "B78:B78"),
    table_range="B80:AJ88",
)
show_table(
    flow_path_costs_forecast_step_change_green_energy_exports_preparatory_activities
)

# %% [markdown]
# ### Step Change and Green Energy Exports — Actionable ISP projects (real 2023 dollars)
#
# Table set: title `B90:B90`; notes `B2:B5, B7:B7, B78:B78`; table `B91:AJ95`.

# %%
flow_path_costs_forecast_step_change_green_energy_exports_actionable_isp_projects = read_table_set(
    "Flow Path costs forecast",
    "Step Change and Green Energy Exports — Actionable ISP projects (real 2023 dollars)",
    title_range="B90:B90",
    note_ranges=("B2:B5", "B7:B7", "B78:B78"),
    table_range="B91:AJ95",
)
show_table(
    flow_path_costs_forecast_step_change_green_energy_exports_actionable_isp_projects
)

# %% [markdown]
# ### Progressive Change — Central Queensland (CQ) to North Queensland (NQ) (real 2023 dollars)
#
# Table set: title `B98:B98`; notes `B2:B5, B97:B97`; table `B99:AJ101`.

# %%
flow_path_costs_forecast_progressive_change_cq_nq = read_table_set(
    "Flow Path costs forecast",
    "Progressive Change — Central Queensland (CQ) to North Queensland (NQ) (real 2023 dollars)",
    title_range="B98:B98",
    note_ranges=("B2:B5", "B97:B97"),
    table_range="B99:AJ101",
)
show_table(flow_path_costs_forecast_progressive_change_cq_nq)

# %% [markdown]
# ### Progressive Change — Central Queensland (CQ) to Gladstone Grid (GG) (real 2023 dollars)
#
# Table set: title `B103:B103`; notes `B2:B5, B97:B97, B169:B169`; table `B104:AJ105`.

# %%
flow_path_costs_forecast_progressive_change_cq_gg = read_table_set(
    "Flow Path costs forecast",
    "Progressive Change — Central Queensland (CQ) to Gladstone Grid (GG) (real 2023 dollars)",
    title_range="B103:B103",
    note_ranges=("B2:B5", "B97:B97", "B169:B169"),
    table_range="B104:AJ105",
)
show_table(flow_path_costs_forecast_progressive_change_cq_gg)

# %% [markdown]
# ### Progressive Change — Southern Queensland (SQ) to Central Queensland (CQ) (real 2023 dollars)
#
# Table set: title `B107:B107`; notes `B2:B5, B97:B97`; table `B108:AJ113`.

# %%
flow_path_costs_forecast_progressive_change_sq_cq = read_table_set(
    "Flow Path costs forecast",
    "Progressive Change — Southern Queensland (SQ) to Central Queensland (CQ) (real 2023 dollars)",
    title_range="B107:B107",
    note_ranges=("B2:B5", "B97:B97"),
    table_range="B108:AJ113",
)
show_table(flow_path_costs_forecast_progressive_change_sq_cq)

# %% [markdown]
# ### Progressive Change — Northern NSW (NNSW) to Southern Queensland (SQ) (real 2023 dollars)
#
# Table set: title `B115:B115`; notes `B2:B5, B97:B97, B169:B169`; table `B116:AJ121`.

# %%
flow_path_costs_forecast_progressive_change_nnsw_sq = read_table_set(
    "Flow Path costs forecast",
    "Progressive Change — Northern NSW (NNSW) to Southern Queensland (SQ) (real 2023 dollars)",
    title_range="B115:B115",
    note_ranges=("B2:B5", "B97:B97", "B169:B169"),
    table_range="B116:AJ121",
)
show_table(flow_path_costs_forecast_progressive_change_nnsw_sq)

# %% [markdown]
# ### Progressive Change — Central NSW to Northern NSW (real 2023 dollars)
#
# Table set: title `B123:B123`; notes `B2:B5, B97:B97`; table `B124:AJ129`.

# %%
flow_path_costs_forecast_progressive_change_cnsw_nnsw = read_table_set(
    "Flow Path costs forecast",
    "Progressive Change — Central NSW to Northern NSW (real 2023 dollars)",
    title_range="B123:B123",
    note_ranges=("B2:B5", "B97:B97"),
    table_range="B124:AJ129",
)
show_table(flow_path_costs_forecast_progressive_change_cnsw_nnsw)

# %% [markdown]
# ### Progressive Change — Central NSW (CNSW) to Sydney, Newcastle and Wollongong (SNW) (real 2023 dollars)
#
# Table set: title `B131:B131`; notes `B2:B5, B97:B97, B169:B169`; table `B132:AJ142`.

# %%
flow_path_costs_forecast_progressive_change_cnsw_snw = read_table_set(
    "Flow Path costs forecast",
    "Progressive Change — Central NSW (CNSW) to Sydney, Newcastle and Wollongong (SNW) (real 2023 dollars)",
    title_range="B131:B131",
    note_ranges=("B2:B5", "B97:B97", "B169:B169"),
    table_range="B132:AJ142",
)
show_table(flow_path_costs_forecast_progressive_change_cnsw_snw)

# %% [markdown]
# ### Progressive Change — Southern NSW to Central NSW (real 2023 dollars)
#
# Table set: title `B144:B144`; notes `B2:B5, B97:B97, B169:B169`; table `B145:AJ149`.

# %%
flow_path_costs_forecast_progressive_change_snsw_cnsw = read_table_set(
    "Flow Path costs forecast",
    "Progressive Change — Southern NSW to Central NSW (real 2023 dollars)",
    title_range="B144:B144",
    note_ranges=("B2:B5", "B97:B97", "B169:B169"),
    table_range="B145:AJ149",
)
show_table(flow_path_costs_forecast_progressive_change_snsw_cnsw)

# %% [markdown]
# ### Progressive Change — Victoria to Southern NSW (real 2023 dollars)
#
# Table set: title `B151:B151`; notes `B2:B5, B97:B97, B169:B169`; table `B152:AJ153`.

# %%
flow_path_costs_forecast_progressive_change_vic_snsw = read_table_set(
    "Flow Path costs forecast",
    "Progressive Change — Victoria to Southern NSW (real 2023 dollars)",
    title_range="B151:B151",
    note_ranges=("B2:B5", "B97:B97", "B169:B169"),
    table_range="B152:AJ153",
)
show_table(flow_path_costs_forecast_progressive_change_vic_snsw)

# %% [markdown]
# ### Progressive Change — Tasmania to Victoria (real 2023 dollars)
#
# Table set: title `B155:B155`; notes `B2:B5, B97:B97, B169:B169`; table `B156:AJ158`.

# %%
flow_path_costs_forecast_progressive_change_tas_vic = read_table_set(
    "Flow Path costs forecast",
    "Progressive Change — Tasmania to Victoria (real 2023 dollars)",
    title_range="B155:B155",
    note_ranges=("B2:B5", "B97:B97", "B169:B169"),
    table_range="B156:AJ158",
)
show_table(flow_path_costs_forecast_progressive_change_tas_vic)

# %% [markdown]
# ### Progressive Change — Victoria to South East South Australia (real 2023 dollars)
#
# Table set: title `B160:B160`; notes `B2:B5, B97:B97`; table `B161:AJ163`.

# %%
flow_path_costs_forecast_progressive_change_vic_sesa = read_table_set(
    "Flow Path costs forecast",
    "Progressive Change — Victoria to South East South Australia (real 2023 dollars)",
    title_range="B160:B160",
    note_ranges=("B2:B5", "B97:B97"),
    table_range="B161:AJ163",
)
show_table(flow_path_costs_forecast_progressive_change_vic_sesa)

# %% [markdown]
# ### Progressive Change — South East South Australia to Central South Australia (real 2023 dollars)
#
# Table set: title `B165:B165`; notes `B2:B5, B97:B97`; table `B166:AJ167`.

# %%
flow_path_costs_forecast_progressive_change_sesa_csa = read_table_set(
    "Flow Path costs forecast",
    "Progressive Change — South East South Australia to Central South Australia (real 2023 dollars)",
    title_range="B165:B165",
    note_ranges=("B2:B5", "B97:B97"),
    table_range="B166:AJ167",
)
show_table(flow_path_costs_forecast_progressive_change_sesa_csa)

# %% [markdown]
# ### Progressive Change — Preparatory activities (real 2023 dollars)
#
# Table set: title `B170:B170`; notes `B2:B5, B97:B97, B169:B169`; table `B171:AJ179`.

# %%
flow_path_costs_forecast_progressive_change_preparatory_activities = read_table_set(
    "Flow Path costs forecast",
    "Progressive Change — Preparatory activities (real 2023 dollars)",
    title_range="B170:B170",
    note_ranges=("B2:B5", "B97:B97", "B169:B169"),
    table_range="B171:AJ179",
)
show_table(flow_path_costs_forecast_progressive_change_preparatory_activities)

# %% [markdown]
# ### Progressive Change — Actionable ISP projects (real 2023 dollars)
#
# Table set: title `B182:B182`; notes `B2:B5, B97:B97, B169:B169`; table `B183:AJ187`.

# %%
flow_path_costs_forecast_progressive_change_actionable_isp_projects = read_table_set(
    "Flow Path costs forecast",
    "Progressive Change — Actionable ISP projects (real 2023 dollars)",
    title_range="B182:B182",
    note_ranges=("B2:B5", "B97:B97", "B169:B169"),
    table_range="B183:AJ187",
)
show_table(flow_path_costs_forecast_progressive_change_actionable_isp_projects)


flow_path_costs_forecast_layout_artifact = read_source_block(
    "Flow Path costs forecast", "layout artifact", role="helper", cell_range="J1:J1"
)
show_source_block(flow_path_costs_forecast_layout_artifact)
