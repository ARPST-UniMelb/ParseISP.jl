#src # NOTE: Purpose: Identify the source selection and meaning of the Energy Policy Targets worksheet.
# # 2024 ISP: Energy Policy Targets
#
# ## What this is
#
# `Energy Policy Targets`. Target renewable settings for NEM-wide, Queensland, New South Wales, Victoria, South Australia and Tasmania energy policy targets.

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd()) #hide
download_root = joinpath(working_directory, "data", "ISP24", "pisp-downloads") #hide
if !isdefined(Main, :WorkbookDocs) #hide
    Base.include(Main, joinpath(working_directory, "docs", "workbook_helpers.jl")) #hide
end #hide
using Main.WorkbookDocs #hide
workbook_path = #hide
    joinpath(download_root, "2024-isp-inputs-and-assumptions-workbook.xlsx") #hide
isfile(workbook_path) || error("2024 ISP inputs workbook not found: $workbook_path") #hide
ensure_workbook!(workbook_path) #hide

# ## How it is read

# ### Energy policies
#
# Text source ranges: title `Energy Policy Targets!B2:B2`; notes `Energy Policy Targets!B3:B4`.

energy_policy_targets_text_01_title = read_source_range("Energy Policy Targets", "B2:B2");
energy_policy_targets_text_01_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["B3:B4"]];

# ### Emission targets
#
# Text source ranges: title `Energy Policy Targets!B7:B7`; notes `Energy Policy Targets!B8:B10`.

energy_policy_targets_text_02_title = read_source_range("Energy Policy Targets", "B7:B7");
energy_policy_targets_text_02_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["B8:B10"]];

# ### Australia
#
# Text source ranges: title `Energy Policy Targets!B14:B14`; notes none.

energy_policy_targets_text_03_title = read_source_range("Energy Policy Targets", "B14:B14");

# ### Powering Australia Plan 2030 target
#
# Table set ranges: title `Energy Policy Targets!B16:B16`; notes `Energy Policy Targets!B17:B18`; table `Energy Policy Targets!B22:C23`.

energy_policy_targets_powering_australia_plan_2030_target = parse_table_set(
    "Energy Policy Targets",
    "Powering Australia Plan 2030 target";
    title_range = "B16:B16",
    note_ranges = ["B17:B18"],
    table_range = "B22:C23",
)
show_table(energy_policy_targets_powering_australia_plan_2030_target)

# ### Formulation
#
# Text source ranges: title `Energy Policy Targets!B25:B25`; notes `Energy Policy Targets!B26:B26`.

energy_policy_targets_text_04_title = read_source_range("Energy Policy Targets", "B25:B25");
energy_policy_targets_text_04_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["B26:B26"]];

# ### Source notes 5
#
# Text source ranges: title `Energy Policy Targets!B31:B31`; notes `Energy Policy Targets!B32:B32`.

energy_policy_targets_text_05_title = read_source_range("Energy Policy Targets", "B31:B31");
energy_policy_targets_text_05_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["B32:B32"]];

# ### Powering Australia Plan 2030 target — Trajectory of minimum VRE share of generation to 2029-30 (notes table: labels in B39:E39 align by column with the financial years in B35:E35)
#
# Table set ranges: title `Energy Policy Targets!B34:B34`; notes `Energy Policy Targets!B4:B4`, `Energy Policy Targets!B19:B20`, `Energy Policy Targets!B31:B32`, `Energy Policy Targets!B35:E35`, `Energy Policy Targets!B39:E39`; table `Energy Policy Targets!B35:E38`.

energy_policy_targets_powering_australia_plan_minimum_vre_share = parse_table_set(
    "Energy Policy Targets",
    "Powering Australia Plan 2030 target — Trajectory of minimum VRE share of generation to 2029-30 (notes table: labels in B39:E39 align by column with the financial years in B35:E35)";
    title_range = "B34:B34",
    note_ranges = ["B4:B4", "B19:B20", "B31:B32", "B35:E35", "B39:E39"],
    table_range = "B35:E38",
)
show_table(energy_policy_targets_powering_australia_plan_minimum_vre_share)

# ### Capacity Investment Scheme - Renewable capacity target
#
# Text source ranges: title `Energy Policy Targets!B41:B41`; notes `Energy Policy Targets!B42:B45`.

energy_policy_targets_text_06_title = read_source_range("Energy Policy Targets", "B41:B41");
energy_policy_targets_text_06_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["B42:B45"]];

# ### Formulation
#
# Text source ranges: title `Energy Policy Targets!B47:B47`; notes `Energy Policy Targets!B48:B48`.

energy_policy_targets_text_07_title = read_source_range("Energy Policy Targets", "B47:B47");
energy_policy_targets_text_07_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["B48:B48"]];

# ### Source notes 8
#
# Text source ranges: title `Energy Policy Targets!B53:B53`; notes `Energy Policy Targets!B54:B54`.

energy_policy_targets_text_08_title = read_source_range("Energy Policy Targets", "B53:B53");
energy_policy_targets_text_08_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["B54:B54"]];

# ### Capacity Investment Scheme - Renewable capacity target — Trajectory of minimum renewable capacity target
#
# Table set ranges: title `Energy Policy Targets!B56:B56`; notes `Energy Policy Targets!B4:B4`, `Energy Policy Targets!B41:B41`, `Energy Policy Targets!B42:B44`, `Energy Policy Targets!B53:B54`; table `Energy Policy Targets!B57:H58`.

energy_policy_targets_cis_renewable_minimum_capacity = parse_table_set(
    "Energy Policy Targets",
    "Capacity Investment Scheme - Renewable capacity target — Trajectory of minimum renewable capacity target";
    title_range = "B56:B56",
    note_ranges = ["B4:B4", "B41:B41", "B42:B44", "B53:B54"],
    table_range = "B57:H58",
)
show_table(energy_policy_targets_cis_renewable_minimum_capacity)

# ### Capacity Investment Scheme - Clean dispatchable capacity target
#
# Text source ranges: title `Energy Policy Targets!B60:B60`; notes `Energy Policy Targets!B61:B64`.

energy_policy_targets_text_09_title = read_source_range("Energy Policy Targets", "B60:B60");
energy_policy_targets_text_09_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["B61:B64"]];

# ### Formulation
#
# Text source ranges: title `Energy Policy Targets!B66:B66`; notes `Energy Policy Targets!B67:B67`.

energy_policy_targets_text_10_title = read_source_range("Energy Policy Targets", "B66:B66");
energy_policy_targets_text_10_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["B67:B67"]];

# ### Source notes 11
#
# Text source ranges: title `Energy Policy Targets!B72:B72`; notes `Energy Policy Targets!B73:B73`.

energy_policy_targets_text_11_title = read_source_range("Energy Policy Targets", "B72:B72");
energy_policy_targets_text_11_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["B73:B73"]];

# ### Capacity Investment Scheme - Clean dispatchable capacity target — Trajectory of minimum storage capacity target
#
# Table set ranges: title `Energy Policy Targets!B75:B75`; notes `Energy Policy Targets!B4:B4`, `Energy Policy Targets!B60:B60`, `Energy Policy Targets!B61:B64`, `Energy Policy Targets!B72:B73`; table `Energy Policy Targets!B76:H77`.

energy_policy_targets_cis_clean_dispatchable_minimum_storage_capacity = parse_table_set(
    "Energy Policy Targets",
    "Capacity Investment Scheme - Clean dispatchable capacity target — Trajectory of minimum storage capacity target";
    title_range = "B75:B75",
    note_ranges = ["B4:B4", "B60:B60", "B61:B64", "B72:B73"],
    table_range = "B76:H77",
)
show_table(energy_policy_targets_cis_clean_dispatchable_minimum_storage_capacity)

# ### New South Wales
#
# Text source ranges: title `Energy Policy Targets!B80:B80`; notes `Energy Policy Targets!B81:B84`.

energy_policy_targets_text_12_title = read_source_range("Energy Policy Targets", "B80:B80");
energy_policy_targets_text_12_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["B81:B84"]];

# ### Formulation of renewable constraint
#
# Text source ranges: title `Energy Policy Targets!B87:B87`; notes `Energy Policy Targets!B88:B88`.

energy_policy_targets_text_13_title = read_source_range("Energy Policy Targets", "B87:B87");
energy_policy_targets_text_13_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["B88:B88"]];

# ### Source notes 14
#
# Text source ranges: title `Energy Policy Targets!B93:B93`; notes `Energy Policy Targets!B94:B95`.

energy_policy_targets_text_14_title = read_source_range("Energy Policy Targets", "B93:B93");
energy_policy_targets_text_14_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["B94:B95"]];

# ### New South Wales Electricity Infrastructure Roadmap — Trajectory of minimum VRE generation
#
# Table set ranges: title `Energy Policy Targets!B97:B97`; notes `Energy Policy Targets!B4:B4`, `Energy Policy Targets!B81:B81`, `Energy Policy Targets!B82:B84`, `Energy Policy Targets!B93:B95`, `Energy Policy Targets!B100:B100`; table `Energy Policy Targets!B98:I99`.

energy_policy_targets_nsw_eir_minimum_vre_generation = parse_table_set(
    "Energy Policy Targets",
    "New South Wales Electricity Infrastructure Roadmap — Trajectory of minimum VRE generation";
    title_range = "B97:B97",
    note_ranges = ["B4:B4", "B81:B81", "B82:B84", "B93:B95", "B100:B100"],
    table_range = "B98:I99",
)
show_table(energy_policy_targets_nsw_eir_minimum_vre_generation)

# ### Formulation of storage constraint
#
# Text source ranges: title `Energy Policy Targets!B102:B102`; notes none.

energy_policy_targets_text_15_title =
    read_source_range("Energy Policy Targets", "B102:B102");

# ### Source notes 16
#
# Text source ranges: title `Energy Policy Targets!B105:B105`; notes `Energy Policy Targets!B106:B106`.

energy_policy_targets_text_16_title =
    read_source_range("Energy Policy Targets", "B105:B105");
energy_policy_targets_text_16_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["B106:B106"]];

# ### New South Wales Electricity Infrastructure Roadmap — Trajectory of minimum storage capacity target
#
# Table set ranges: title `Energy Policy Targets!B108:B108`; notes `Energy Policy Targets!B4:B4`, `Energy Policy Targets!B81:B81`, `Energy Policy Targets!B83:B83`, `Energy Policy Targets!B105:B106`; table `Energy Policy Targets!B109:I110`.

energy_policy_targets_nsw_eir_minimum_storage_capacity = parse_table_set(
    "Energy Policy Targets",
    "New South Wales Electricity Infrastructure Roadmap — Trajectory of minimum storage capacity target";
    title_range = "B108:B108",
    note_ranges = ["B4:B4", "B81:B81", "B83:B83", "B105:B106"],
    table_range = "B109:I110",
)
show_table(energy_policy_targets_nsw_eir_minimum_storage_capacity)

# ### Formulation of firming constraint
#
# Text source ranges: title `Energy Policy Targets!B113:B113`; notes none.

energy_policy_targets_text_17_title =
    read_source_range("Energy Policy Targets", "B113:B113");

# ### Source notes 18
#
# Text source ranges: title `Energy Policy Targets!B116:B116`; notes `Energy Policy Targets!B117:C120`.

energy_policy_targets_text_18_title =
    read_source_range("Energy Policy Targets", "B116:B116");
energy_policy_targets_text_18_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["B117:C120"]];

# ### Long-term energy services agreements (LTESAs)
#
# Text source ranges: title `Energy Policy Targets!B122:B122`; notes `Energy Policy Targets!B123:C125`.

energy_policy_targets_text_19_title =
    read_source_range("Energy Policy Targets", "B122:B122");
energy_policy_targets_text_19_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["B123:C125"]];

# ### New South Wales Renewable Fuels Scheme
#
# Text source ranges: title `Energy Policy Targets!B127:B127`; notes `Energy Policy Targets!B128:C129`.

energy_policy_targets_text_20_title =
    read_source_range("Energy Policy Targets", "B127:B127");
energy_policy_targets_text_20_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["B128:C129"]];

# ### Queensland — Updated Queensland Renewable Energy Target (QRET)
#
# Table set ranges: title `Energy Policy Targets!B134:B134`; notes `Energy Policy Targets!B133:B133`, `Energy Policy Targets!B135:C139`; table `Energy Policy Targets!B141:C144`.

energy_policy_targets_qret = parse_table_set(
    "Energy Policy Targets",
    "Queensland — Updated Queensland Renewable Energy Target (QRET)";
    title_range = "B134:B134",
    note_ranges = ["B133:B133", "B135:C139"],
    table_range = "B141:C144",
)
show_table(energy_policy_targets_qret)

# ### Formulation
#
# Text source ranges: title `Energy Policy Targets!B146:B146`; notes `Energy Policy Targets!B147:B147`.

energy_policy_targets_text_21_title =
    read_source_range("Energy Policy Targets", "B146:B146");
energy_policy_targets_text_21_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["B147:B147"]];

# ### Source notes 22
#
# Text source ranges: title `Energy Policy Targets!B150:B150`; notes `Energy Policy Targets!B151:B151`.

energy_policy_targets_text_22_title =
    read_source_range("Energy Policy Targets", "B150:B150");
energy_policy_targets_text_22_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["B151:B151"]];

# ### Updated Queensland Renewable Energy Target (QRET) — Trajectory of minimum VRE share of generation (notes table: labels in B156:O156 align by column with the financial years in B154:O154)
#
# Table set ranges: title `Energy Policy Targets!B153:B153`; notes `Energy Policy Targets!B4:B4`, `Energy Policy Targets!B134:B134`, `Energy Policy Targets!B150:B151`, `Energy Policy Targets!B154:O154`, `Energy Policy Targets!B156:O156`; table `Energy Policy Targets!B154:O155`.

energy_policy_targets_qret_minimum_vre_share = parse_table_set(
    "Energy Policy Targets",
    "Updated Queensland Renewable Energy Target (QRET) — Trajectory of minimum VRE share of generation (notes table: labels in B156:O156 align by column with the financial years in B154:O154)";
    title_range = "B153:B153",
    note_ranges = ["B4:B4", "B134:B134", "B150:B151", "B154:O154", "B156:O156"],
    table_range = "B154:O155",
)
show_table(energy_policy_targets_qret_minimum_vre_share)

# ### South Australia
#
# Text source ranges: title `Energy Policy Targets!B160:B160`; notes `Energy Policy Targets!B161:C163`.

energy_policy_targets_text_23_title =
    read_source_range("Energy Policy Targets", "B160:B160");
energy_policy_targets_text_23_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["B161:C163"]];

# ### Tasmania
#
# Text source ranges: title `Energy Policy Targets!B167:B167`; notes `Energy Policy Targets!B168:C171`.

energy_policy_targets_text_24_title =
    read_source_range("Energy Policy Targets", "B167:B167");
energy_policy_targets_text_24_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["B168:C171"]];

# ### Tasmania Renewable Energy Target (TRET) — GWh of renewable generation
#
# Table set ranges: title `Energy Policy Targets!C173:C173`; notes `Energy Policy Targets!B3:B3`, `Energy Policy Targets!B168:B171`, `Energy Policy Targets!C171:C171`; table `Energy Policy Targets!B174:C176`.

energy_policy_targets_tret_renewable_generation = parse_table_set(
    "Energy Policy Targets",
    "Tasmania Renewable Energy Target (TRET) — GWh of renewable generation";
    title_range = "C173:C173",
    note_ranges = ["B3:B3", "B168:B171", "C171:C171"],
    table_range = "B174:C176",
)
show_table(energy_policy_targets_tret_renewable_generation)

# ### Formulation of renewable constraint
#
# Text source ranges: title `Energy Policy Targets!B178:B178`; notes none.

energy_policy_targets_text_25_title =
    read_source_range("Energy Policy Targets", "B178:B178");

# ### Tasmania Renewable Energy Target (TRET) — Generation target (GWh) trajectory for the renewable constraint (notes table: labels in B186:T186 align by column with the financial years in B184:T184)
#
# Table set ranges: title `Energy Policy Targets!B178:B178`; notes `Energy Policy Targets!B4:B4`, `Energy Policy Targets!B168:B171`, `Energy Policy Targets!C171:C171`, `Energy Policy Targets!B181:B182`, `Energy Policy Targets!B184:T184`, `Energy Policy Targets!B186:T186`; table `Energy Policy Targets!B184:T185`.

energy_policy_targets_tret_renewable_constraint = parse_table_set(
    "Energy Policy Targets",
    "Tasmania Renewable Energy Target (TRET) — Generation target (GWh) trajectory for the renewable constraint (notes table: labels in B186:T186 align by column with the financial years in B184:T184)";
    title_range = "B178:B178",
    note_ranges = [
        "B4:B4",
        "B168:B171",
        "C171:C171",
        "B181:B182",
        "B184:T184",
        "B186:T186",
    ],
    table_range = "B184:T185",
)
show_table(energy_policy_targets_tret_renewable_constraint)

# ### Victoria
#
# Text source ranges: title `Energy Policy Targets!B190:B190`; notes none.

energy_policy_targets_text_26_title =
    read_source_range("Energy Policy Targets", "B190:B190");

# ### Updated Victorian Renewable Energy Target (VRET)
#
# Table set ranges: title `Energy Policy Targets!B192:B192`; notes `Energy Policy Targets!B3:B3`, `Energy Policy Targets!B193:C196`; table `Energy Policy Targets!B198:C201`.

energy_policy_targets_vret = parse_table_set(
    "Energy Policy Targets",
    "Updated Victorian Renewable Energy Target (VRET)";
    title_range = "B192:B192",
    note_ranges = ["B3:B3", "B193:C196"],
    table_range = "B198:C201",
)
show_table(energy_policy_targets_vret)

# ### Formulation of renewable constraint
#
# Text source ranges: title `Energy Policy Targets!B203:B203`; notes none.

energy_policy_targets_text_27_title =
    read_source_range("Energy Policy Targets", "B203:B203");

# ### Source notes 28
#
# Text source ranges: title `Energy Policy Targets!B208:B208`; notes `Energy Policy Targets!B209:B209`.

energy_policy_targets_text_28_title =
    read_source_range("Energy Policy Targets", "B208:B208");
energy_policy_targets_text_28_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["B209:B209"]];

# ### Updated Victorian Renewable Energy Target (VRET) — Trajectory of minimum VRE share of generation (notes table: labels in B214:M214 align by column with the financial years in B212:M212)
#
# Table set ranges: title `Energy Policy Targets!B211:B211`; notes `Energy Policy Targets!B4:B4`, `Energy Policy Targets!B208:B209`, `Energy Policy Targets!B212:M212`, `Energy Policy Targets!B214:M214`; table `Energy Policy Targets!B212:M213`.

energy_policy_targets_vret_minimum_vre_share = parse_table_set(
    "Energy Policy Targets",
    "Updated Victorian Renewable Energy Target (VRET) — Trajectory of minimum VRE share of generation (notes table: labels in B214:M214 align by column with the financial years in B212:M212)";
    title_range = "B211:B211",
    note_ranges = ["B4:B4", "B208:B209", "B212:M212", "B214:M214"],
    table_range = "B212:M213",
)
show_table(energy_policy_targets_vret_minimum_vre_share)

# ### VRET Auctions
#
# Text source ranges: title `Energy Policy Targets!B216:B216`; notes `Energy Policy Targets!B217:C220`.

energy_policy_targets_text_29_title =
    read_source_range("Energy Policy Targets", "B216:B216");
energy_policy_targets_text_29_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["B217:C220"]];

# ### Victorian Energy Storage Target
#
# Table set ranges: title `Energy Policy Targets!B222:B222`; notes `Energy Policy Targets!B3:B3`, `Energy Policy Targets!B223:C225`; table `Energy Policy Targets!B227:C229`.

energy_policy_targets_victorian_energy_storage_target = parse_table_set(
    "Energy Policy Targets",
    "Victorian Energy Storage Target";
    title_range = "B222:B222",
    note_ranges = ["B3:B3", "B223:C225"],
    table_range = "B227:C229",
)
show_table(energy_policy_targets_victorian_energy_storage_target)

# ### Formulation of storage constraint
#
# Text source ranges: title `Energy Policy Targets!B231:B231`; notes none.

energy_policy_targets_text_30_title =
    read_source_range("Energy Policy Targets", "B231:B231");

# ### Victorian Energy Storage Target — Storage target (MW) trajectory for the storage constraint (notes table: labels in B239:M239 align by column with the financial years in B237:M237)
#
# Table set ranges: title `Energy Policy Targets!B231:B231`; notes `Energy Policy Targets!B4:B4`, `Energy Policy Targets!B234:B235`, `Energy Policy Targets!B237:M237`, `Energy Policy Targets!B239:M239`; table `Energy Policy Targets!B237:M238`.

energy_policy_targets_victorian_energy_storage_target_storage_constraint = parse_table_set(
    "Energy Policy Targets",
    "Victorian Energy Storage Target — Storage target (MW) trajectory for the storage constraint (notes table: labels in B239:M239 align by column with the financial years in B237:M237)";
    title_range = "B231:B231",
    note_ranges = ["B4:B4", "B234:B235", "B237:M237", "B239:M239"],
    table_range = "B237:M238",
)
show_table(energy_policy_targets_victorian_energy_storage_target_storage_constraint)

# ### Victorian Offshore Wind Target
#
# Table set ranges: title `Energy Policy Targets!B241:B241`; notes `Energy Policy Targets!B3:B3`, `Energy Policy Targets!B242:C244`; table `Energy Policy Targets!B246:C249`.

energy_policy_targets_victorian_offshore_wind_target = parse_table_set(
    "Energy Policy Targets",
    "Victorian Offshore Wind Target";
    title_range = "B241:B241",
    note_ranges = ["B3:B3", "B242:C244"],
    table_range = "B246:C249",
)
show_table(energy_policy_targets_victorian_offshore_wind_target)

# ### Formulation of offshore wind constraint
#
# Text source ranges: title `Energy Policy Targets!B251:B251`; notes none.

energy_policy_targets_text_31_title =
    read_source_range("Energy Policy Targets", "B251:B251");

# ### Victorian Offshore Wind Target — Offshore Wind capacity target (MW) trajectory for the offshore wind constraint (notes table: labels in B259:R259 align by column with the financial years in B257:R257)
#
# Table set ranges: title `Energy Policy Targets!B251:B251`; notes `Energy Policy Targets!B4:B4`, `Energy Policy Targets!B254:B255`, `Energy Policy Targets!B257:R257`, `Energy Policy Targets!B259:R259`; table `Energy Policy Targets!B257:R258`.

energy_policy_targets_victorian_offshore_wind_target_offshore_wind_constraint =
    parse_table_set(
        "Energy Policy Targets",
        "Victorian Offshore Wind Target — Offshore Wind capacity target (MW) trajectory for the offshore wind constraint (notes table: labels in B259:R259 align by column with the financial years in B257:R257)";
        title_range = "B251:B251",
        note_ranges = ["B4:B4", "B254:B255", "B257:R257", "B259:R259"],
        table_range = "B257:R258",
    )
show_table(energy_policy_targets_victorian_offshore_wind_target_offshore_wind_constraint)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
