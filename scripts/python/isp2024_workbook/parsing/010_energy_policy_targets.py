# %% [markdown]
# ## Energy Policy Targets
#
# Exploratory source partitions from the literal workbook. Each table set reads
# title, notes, and table separately; ranges remain visible for human review.

# %% [markdown]
# ### Energy policies
#
# Source text: title `B2:B2`; notes `B3:B4`.

# %%
energy_policy_targets_text_01 = read_text_section(
    "Energy Policy Targets",
    "Energy policies",
    title_range="B2:B2",
    note_ranges=("B3:B4",),
)
show_text_section(energy_policy_targets_text_01)

# %% [markdown]
# ### Emission targets
#
# Source text: title `B7:B7`; notes `B8:B10`.

# %%
energy_policy_targets_text_02 = read_text_section(
    "Energy Policy Targets",
    "Emission targets",
    title_range="B7:B7",
    note_ranges=("B8:B10",),
)
show_text_section(energy_policy_targets_text_02)

# %% [markdown]
# ### Australia
#
# Source text: title `B14:B14`; notes `none`.

# %%
energy_policy_targets_text_03 = read_text_section(
    "Energy Policy Targets", "Australia", title_range="B14:B14", note_ranges=()
)
show_text_section(energy_policy_targets_text_03)

# %% [markdown]
# ### Powering Australia Plan 2030 target
#
# Table set: title `B16:B16`; notes `B17:B18`; table `B22:C23`.

# %%
energy_policy_targets_powering_australia_plan_2030_target = read_table_set(
    "Energy Policy Targets",
    "Powering Australia Plan 2030 target",
    title_range="B16:B16",
    note_ranges=("B17:B18",),
    table_range="B22:C23",
)
show_table(energy_policy_targets_powering_australia_plan_2030_target)

# %% [markdown]
# ### Formulation
#
# Source text: title `B25:B25`; notes `B26:B26`.

# %%
energy_policy_targets_text_04 = read_text_section(
    "Energy Policy Targets",
    "Formulation",
    title_range="B25:B25",
    note_ranges=("B26:B26",),
)
show_text_section(energy_policy_targets_text_04)

# %% [markdown]
# ### Source notes 5
#
# Source text: title `B31:B31`; notes `B32:B32`.

# %%
energy_policy_targets_text_05 = read_text_section(
    "Energy Policy Targets",
    "source notes 5",
    title_range="B31:B31",
    note_ranges=("B32:B32",),
)
show_text_section(energy_policy_targets_text_05)

# %% [markdown]
# ### Powering Australia Plan 2030 target — Trajectory of minimum VRE share of generation to 2029-30 (notes table: labels in B39:E39 align by column with the financial years in B35:E35)
#
# Table set: title `B34:B34`; notes `B4:B4, B19:B20, B31:B32, B35:E35, B39:E39`; table `B35:E38`.

# %%
energy_policy_targets_powering_australia_plan_minimum_vre_share = read_table_set(
    "Energy Policy Targets",
    "Powering Australia Plan 2030 target — Trajectory of minimum VRE share of generation to 2029-30 (notes table: labels in B39:E39 align by column with the financial years in B35:E35)",
    title_range="B34:B34",
    note_ranges=("B4:B4", "B19:B20", "B31:B32", "B35:E35", "B39:E39"),
    table_range="B35:E38",
)
show_table(energy_policy_targets_powering_australia_plan_minimum_vre_share)

# %% [markdown]
# ### Capacity Investment Scheme - Renewable capacity target
#
# Source text: title `B41:B41`; notes `B42:B45`.

# %%
energy_policy_targets_text_06 = read_text_section(
    "Energy Policy Targets",
    "Capacity Investment Scheme - Renewable capacity target",
    title_range="B41:B41",
    note_ranges=("B42:B45",),
)
show_text_section(energy_policy_targets_text_06)

# %% [markdown]
# ### Formulation
#
# Source text: title `B47:B47`; notes `B48:B48`.

# %%
energy_policy_targets_text_07 = read_text_section(
    "Energy Policy Targets",
    "Formulation",
    title_range="B47:B47",
    note_ranges=("B48:B48",),
)
show_text_section(energy_policy_targets_text_07)

# %% [markdown]
# ### Source notes 8
#
# Source text: title `B53:B53`; notes `B54:B54`.

# %%
energy_policy_targets_text_08 = read_text_section(
    "Energy Policy Targets",
    "source notes 8",
    title_range="B53:B53",
    note_ranges=("B54:B54",),
)
show_text_section(energy_policy_targets_text_08)

# %% [markdown]
# ### Capacity Investment Scheme - Renewable capacity target — Trajectory of minimum renewable capacity target
#
# Table set: title `B56:B56`; notes `B4:B4, B41:B41, B42:B44, B53:B54`; table `B57:H58`.

# %%
energy_policy_targets_cis_renewable_minimum_capacity = read_table_set(
    "Energy Policy Targets",
    "Capacity Investment Scheme - Renewable capacity target — Trajectory of minimum renewable capacity target",
    title_range="B56:B56",
    note_ranges=("B4:B4", "B41:B41", "B42:B44", "B53:B54"),
    table_range="B57:H58",
)
show_table(energy_policy_targets_cis_renewable_minimum_capacity)

# %% [markdown]
# ### Capacity Investment Scheme - Clean dispatchable capacity target
#
# Source text: title `B60:B60`; notes `B61:B64`.

# %%
energy_policy_targets_text_09 = read_text_section(
    "Energy Policy Targets",
    "Capacity Investment Scheme - Clean dispatchable capacity target",
    title_range="B60:B60",
    note_ranges=("B61:B64",),
)
show_text_section(energy_policy_targets_text_09)

# %% [markdown]
# ### Formulation
#
# Source text: title `B66:B66`; notes `B67:B67`.

# %%
energy_policy_targets_text_10 = read_text_section(
    "Energy Policy Targets",
    "Formulation",
    title_range="B66:B66",
    note_ranges=("B67:B67",),
)
show_text_section(energy_policy_targets_text_10)

# %% [markdown]
# ### Source notes 11
#
# Source text: title `B72:B72`; notes `B73:B73`.

# %%
energy_policy_targets_text_11 = read_text_section(
    "Energy Policy Targets",
    "source notes 11",
    title_range="B72:B72",
    note_ranges=("B73:B73",),
)
show_text_section(energy_policy_targets_text_11)

# %% [markdown]
# ### Capacity Investment Scheme - Clean dispatchable capacity target — Trajectory of minimum storage capacity target
#
# Table set: title `B75:B75`; notes `B4:B4, B60:B60, B61:B64, B72:B73`; table `B76:H77`.

# %%
energy_policy_targets_cis_clean_dispatchable_minimum_storage_capacity = read_table_set(
    "Energy Policy Targets",
    "Capacity Investment Scheme - Clean dispatchable capacity target — Trajectory of minimum storage capacity target",
    title_range="B75:B75",
    note_ranges=("B4:B4", "B60:B60", "B61:B64", "B72:B73"),
    table_range="B76:H77",
)
show_table(energy_policy_targets_cis_clean_dispatchable_minimum_storage_capacity)

# %% [markdown]
# ### New South Wales
#
# Source text: title `B80:B80`; notes `B81:B84`.

# %%
energy_policy_targets_text_12 = read_text_section(
    "Energy Policy Targets",
    "New South Wales",
    title_range="B80:B80",
    note_ranges=("B81:B84",),
)
show_text_section(energy_policy_targets_text_12)

# %% [markdown]
# ### Formulation of renewable constraint
#
# Source text: title `B87:B87`; notes `B88:B88`.

# %%
energy_policy_targets_text_13 = read_text_section(
    "Energy Policy Targets",
    "Formulation of renewable constraint",
    title_range="B87:B87",
    note_ranges=("B88:B88",),
)
show_text_section(energy_policy_targets_text_13)

# %% [markdown]
# ### Source notes 14
#
# Source text: title `B93:B93`; notes `B94:B95`.

# %%
energy_policy_targets_text_14 = read_text_section(
    "Energy Policy Targets",
    "source notes 14",
    title_range="B93:B93",
    note_ranges=("B94:B95",),
)
show_text_section(energy_policy_targets_text_14)

# %% [markdown]
# ### New South Wales Electricity Infrastructure Roadmap — Trajectory of minimum VRE generation
#
# Table set: title `B97:B97`; notes `B4:B4, B81:B81, B82:B84, B93:B95, B100:B100`; table `B98:I99`.

# %%
energy_policy_targets_nsw_eir_minimum_vre_generation = read_table_set(
    "Energy Policy Targets",
    "New South Wales Electricity Infrastructure Roadmap — Trajectory of minimum VRE generation",
    title_range="B97:B97",
    note_ranges=("B4:B4", "B81:B81", "B82:B84", "B93:B95", "B100:B100"),
    table_range="B98:I99",
)
show_table(energy_policy_targets_nsw_eir_minimum_vre_generation)

# %% [markdown]
# ### Formulation of storage constraint
#
# Source text: title `B102:B102`; notes `none`.

# %%
energy_policy_targets_text_15 = read_text_section(
    "Energy Policy Targets",
    "Formulation of storage constraint",
    title_range="B102:B102",
    note_ranges=(),
)
show_text_section(energy_policy_targets_text_15)

# %% [markdown]
# ### Source notes 16
#
# Source text: title `B105:B105`; notes `B106:B106`.

# %%
energy_policy_targets_text_16 = read_text_section(
    "Energy Policy Targets",
    "source notes 16",
    title_range="B105:B105",
    note_ranges=("B106:B106",),
)
show_text_section(energy_policy_targets_text_16)

# %% [markdown]
# ### New South Wales Electricity Infrastructure Roadmap — Trajectory of minimum storage capacity target
#
# Table set: title `B108:B108`; notes `B4:B4, B81:B81, B83:B83, B105:B106`; table `B109:I110`.

# %%
energy_policy_targets_nsw_eir_minimum_storage_capacity = read_table_set(
    "Energy Policy Targets",
    "New South Wales Electricity Infrastructure Roadmap — Trajectory of minimum storage capacity target",
    title_range="B108:B108",
    note_ranges=("B4:B4", "B81:B81", "B83:B83", "B105:B106"),
    table_range="B109:I110",
)
show_table(energy_policy_targets_nsw_eir_minimum_storage_capacity)

# %% [markdown]
# ### Formulation of firming constraint
#
# Source text: title `B113:B113`; notes `none`.

# %%
energy_policy_targets_text_17 = read_text_section(
    "Energy Policy Targets",
    "Formulation of firming constraint",
    title_range="B113:B113",
    note_ranges=(),
)
show_text_section(energy_policy_targets_text_17)

# %% [markdown]
# ### Source notes 18
#
# Source text: title `B116:B116`; notes `B117:C120`.

# %%
energy_policy_targets_text_18 = read_text_section(
    "Energy Policy Targets",
    "source notes 18",
    title_range="B116:B116",
    note_ranges=("B117:C120",),
)
show_text_section(energy_policy_targets_text_18)

# %% [markdown]
# ### Long-term energy services agreements (LTESAs)
#
# Source text: title `B122:B122`; notes `B123:C125`.

# %%
energy_policy_targets_text_19 = read_text_section(
    "Energy Policy Targets",
    "Long-term energy services agreements (LTESAs)",
    title_range="B122:B122",
    note_ranges=("B123:C125",),
)
show_text_section(energy_policy_targets_text_19)

# %% [markdown]
# ### New South Wales Renewable Fuels Scheme
#
# Source text: title `B127:B127`; notes `B128:C129`.

# %%
energy_policy_targets_text_20 = read_text_section(
    "Energy Policy Targets",
    "New South Wales Renewable Fuels Scheme",
    title_range="B127:B127",
    note_ranges=("B128:C129",),
)
show_text_section(energy_policy_targets_text_20)

# %% [markdown]
# ### Queensland — Updated Queensland Renewable Energy Target (QRET)
#
# Table set: title `B134:B134`; notes `B133:B133, B135:C139`; table `B141:C144`.

# %%
energy_policy_targets_qret = read_table_set(
    "Energy Policy Targets",
    "Queensland — Updated Queensland Renewable Energy Target (QRET)",
    title_range="B134:B134",
    note_ranges=("B133:B133", "B135:C139"),
    table_range="B141:C144",
)
show_table(energy_policy_targets_qret)

# %% [markdown]
# ### Formulation
#
# Source text: title `B146:B146`; notes `B147:B147`.

# %%
energy_policy_targets_text_21 = read_text_section(
    "Energy Policy Targets",
    "Formulation",
    title_range="B146:B146",
    note_ranges=("B147:B147",),
)
show_text_section(energy_policy_targets_text_21)

# %% [markdown]
# ### Source notes 22
#
# Source text: title `B150:B150`; notes `B151:B151`.

# %%
energy_policy_targets_text_22 = read_text_section(
    "Energy Policy Targets",
    "source notes 22",
    title_range="B150:B150",
    note_ranges=("B151:B151",),
)
show_text_section(energy_policy_targets_text_22)

# %% [markdown]
# ### Updated Queensland Renewable Energy Target (QRET) — Trajectory of minimum VRE share of generation (notes table: labels in B156:O156 align by column with the financial years in B154:O154)
#
# Table set: title `B153:B153`; notes `B4:B4, B134:B134, B150:B151, B154:O154, B156:O156`; table `B154:O155`.

# %%
energy_policy_targets_qret_minimum_vre_share = read_table_set(
    "Energy Policy Targets",
    "Updated Queensland Renewable Energy Target (QRET) — Trajectory of minimum VRE share of generation (notes table: labels in B156:O156 align by column with the financial years in B154:O154)",
    title_range="B153:B153",
    note_ranges=("B4:B4", "B134:B134", "B150:B151", "B154:O154", "B156:O156"),
    table_range="B154:O155",
)
show_table(energy_policy_targets_qret_minimum_vre_share)

# %% [markdown]
# ### South Australia
#
# Source text: title `B160:B160`; notes `B161:C163`.

# %%
energy_policy_targets_text_23 = read_text_section(
    "Energy Policy Targets",
    "South Australia",
    title_range="B160:B160",
    note_ranges=("B161:C163",),
)
show_text_section(energy_policy_targets_text_23)

# %% [markdown]
# ### Tasmania
#
# Source text: title `B167:B167`; notes `B168:C171`.

# %%
energy_policy_targets_text_24 = read_text_section(
    "Energy Policy Targets",
    "Tasmania",
    title_range="B167:B167",
    note_ranges=("B168:C171",),
)
show_text_section(energy_policy_targets_text_24)

# %% [markdown]
# ### Tasmania Renewable Energy Target (TRET) — GWh of renewable generation
#
# Table set: title `C173:C173`; notes `B3:B3, B168:B171, C171:C171`; table `B174:C176`.

# %%
energy_policy_targets_tret_renewable_generation = read_table_set(
    "Energy Policy Targets",
    "Tasmania Renewable Energy Target (TRET) — GWh of renewable generation",
    title_range="C173:C173",
    note_ranges=("B3:B3", "B168:B171", "C171:C171"),
    table_range="B174:C176",
)
show_table(energy_policy_targets_tret_renewable_generation)

# %% [markdown]
# ### Formulation of renewable constraint
#
# Source text: title `B178:B178`; notes `none`.

# %%
energy_policy_targets_text_25 = read_text_section(
    "Energy Policy Targets",
    "Formulation of renewable constraint",
    title_range="B178:B178",
    note_ranges=(),
)
show_text_section(energy_policy_targets_text_25)

# %% [markdown]
# ### Tasmania Renewable Energy Target (TRET) — Generation target (GWh) trajectory for the renewable constraint (notes table: labels in B186:T186 align by column with the financial years in B184:T184)
#
# Table set: title `B178:B178`; notes `B4:B4, B168:B171, C171:C171, B181:B182, B184:T184, B186:T186`; table `B184:T185`.

# %%
energy_policy_targets_tret_renewable_constraint = read_table_set(
    "Energy Policy Targets",
    "Tasmania Renewable Energy Target (TRET) — Generation target (GWh) trajectory for the renewable constraint (notes table: labels in B186:T186 align by column with the financial years in B184:T184)",
    title_range="B178:B178",
    note_ranges=(
        "B4:B4",
        "B168:B171",
        "C171:C171",
        "B181:B182",
        "B184:T184",
        "B186:T186",
    ),
    table_range="B184:T185",
)
show_table(energy_policy_targets_tret_renewable_constraint)

# %% [markdown]
# ### Victoria
#
# Source text: title `B190:B190`; notes `none`.

# %%
energy_policy_targets_text_26 = read_text_section(
    "Energy Policy Targets", "Victoria", title_range="B190:B190", note_ranges=()
)
show_text_section(energy_policy_targets_text_26)

# %% [markdown]
# ### Updated Victorian Renewable Energy Target (VRET)
#
# Table set: title `B192:B192`; notes `B3:B3, B193:C196`; table `B198:C201`.

# %%
energy_policy_targets_vret = read_table_set(
    "Energy Policy Targets",
    "Updated Victorian Renewable Energy Target (VRET)",
    title_range="B192:B192",
    note_ranges=("B3:B3", "B193:C196"),
    table_range="B198:C201",
)
show_table(energy_policy_targets_vret)

# %% [markdown]
# ### Formulation of renewable constraint
#
# Source text: title `B203:B203`; notes `none`.

# %%
energy_policy_targets_text_27 = read_text_section(
    "Energy Policy Targets",
    "Formulation of renewable constraint",
    title_range="B203:B203",
    note_ranges=(),
)
show_text_section(energy_policy_targets_text_27)

# %% [markdown]
# ### Source notes 28
#
# Source text: title `B208:B208`; notes `B209:B209`.

# %%
energy_policy_targets_text_28 = read_text_section(
    "Energy Policy Targets",
    "source notes 28",
    title_range="B208:B208",
    note_ranges=("B209:B209",),
)
show_text_section(energy_policy_targets_text_28)

# %% [markdown]
# ### Updated Victorian Renewable Energy Target (VRET) — Trajectory of minimum VRE share of generation (notes table: labels in B214:M214 align by column with the financial years in B212:M212)
#
# Table set: title `B211:B211`; notes `B4:B4, B208:B209, B212:M212, B214:M214`; table `B212:M213`.

# %%
energy_policy_targets_vret_minimum_vre_share = read_table_set(
    "Energy Policy Targets",
    "Updated Victorian Renewable Energy Target (VRET) — Trajectory of minimum VRE share of generation (notes table: labels in B214:M214 align by column with the financial years in B212:M212)",
    title_range="B211:B211",
    note_ranges=("B4:B4", "B208:B209", "B212:M212", "B214:M214"),
    table_range="B212:M213",
)
show_table(energy_policy_targets_vret_minimum_vre_share)

# %% [markdown]
# ### VRET Auctions
#
# Source text: title `B216:B216`; notes `B217:C220`.

# %%
energy_policy_targets_text_29 = read_text_section(
    "Energy Policy Targets",
    "VRET Auctions",
    title_range="B216:B216",
    note_ranges=("B217:C220",),
)
show_text_section(energy_policy_targets_text_29)

# %% [markdown]
# ### Victorian Energy Storage Target
#
# Table set: title `B222:B222`; notes `B3:B3, B223:C225`; table `B227:C229`.

# %%
energy_policy_targets_victorian_energy_storage_target = read_table_set(
    "Energy Policy Targets",
    "Victorian Energy Storage Target",
    title_range="B222:B222",
    note_ranges=("B3:B3", "B223:C225"),
    table_range="B227:C229",
)
show_table(energy_policy_targets_victorian_energy_storage_target)

# %% [markdown]
# ### Formulation of storage constraint
#
# Source text: title `B231:B231`; notes `none`.

# %%
energy_policy_targets_text_30 = read_text_section(
    "Energy Policy Targets",
    "Formulation of storage constraint",
    title_range="B231:B231",
    note_ranges=(),
)
show_text_section(energy_policy_targets_text_30)

# %% [markdown]
# ### Victorian Energy Storage Target — Storage target (MW) trajectory for the storage constraint (notes table: labels in B239:M239 align by column with the financial years in B237:M237)
#
# Table set: title `B231:B231`; notes `B4:B4, B234:B235, B237:M237, B239:M239`; table `B237:M238`.

# %%
energy_policy_targets_victorian_energy_storage_target_storage_constraint = read_table_set(
    "Energy Policy Targets",
    "Victorian Energy Storage Target — Storage target (MW) trajectory for the storage constraint (notes table: labels in B239:M239 align by column with the financial years in B237:M237)",
    title_range="B231:B231",
    note_ranges=("B4:B4", "B234:B235", "B237:M237", "B239:M239"),
    table_range="B237:M238",
)
show_table(energy_policy_targets_victorian_energy_storage_target_storage_constraint)

# %% [markdown]
# ### Victorian Offshore Wind Target
#
# Table set: title `B241:B241`; notes `B3:B3, B242:C244`; table `B246:C249`.

# %%
energy_policy_targets_victorian_offshore_wind_target = read_table_set(
    "Energy Policy Targets",
    "Victorian Offshore Wind Target",
    title_range="B241:B241",
    note_ranges=("B3:B3", "B242:C244"),
    table_range="B246:C249",
)
show_table(energy_policy_targets_victorian_offshore_wind_target)

# %% [markdown]
# ### Formulation of offshore wind constraint
#
# Source text: title `B251:B251`; notes `none`.

# %%
energy_policy_targets_text_31 = read_text_section(
    "Energy Policy Targets",
    "Formulation of offshore wind constraint",
    title_range="B251:B251",
    note_ranges=(),
)
show_text_section(energy_policy_targets_text_31)

# %% [markdown]
# ### Victorian Offshore Wind Target — Offshore Wind capacity target (MW) trajectory for the offshore wind constraint (notes table: labels in B259:R259 align by column with the financial years in B257:R257)
#
# Table set: title `B251:B251`; notes `B4:B4, B254:B255, B257:R257, B259:R259`; table `B257:R258`.

# %%
energy_policy_targets_victorian_offshore_wind_target_offshore_wind_constraint = read_table_set(
    "Energy Policy Targets",
    "Victorian Offshore Wind Target — Offshore Wind capacity target (MW) trajectory for the offshore wind constraint (notes table: labels in B259:R259 align by column with the financial years in B257:R257)",
    title_range="B251:B251",
    note_ranges=("B4:B4", "B254:B255", "B257:R257", "B259:R259"),
    table_range="B257:R258",
)
show_table(
    energy_policy_targets_victorian_offshore_wind_target_offshore_wind_constraint
)
