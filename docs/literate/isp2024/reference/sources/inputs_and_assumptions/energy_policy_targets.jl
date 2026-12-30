#src # NOTE: Purpose: Identify the source selection and meaning of the Energy Policy Targets worksheet.
# # 2024 ISP: Energy Policy Targets
#
# ## What this is
#
# The `Energy Policy Targets` worksheet gives the federal and state targets for renewable generation, generation capacity, and storage in the 2024 ISP.
# A target for a calendar year is for the financial year that ends in that year, so a 2030 target is for FY2029–30 (`Energy Policy Targets!B3`).
# The shares are fractions, so 0.82 is 82%.
# They count all renewable generation, including hydro, biomass, and distributed PV, although AEMO's titles of the yearly tables say VRE (`B34`, `B153`, and `B211`; the technologies are in `B32`, `B151`, and `B209`).
# The QRET share is of the underlying electricity consumption in QLD (`B137`), and the other two shares are of generation (`B17` and `B193`).
#
# Some policies have no table:
#
# - **Firming capacity in NSW:** the target is 930 MW of gas, battery, and biomass capacity in the SNW subregion in FY2025–26 (`B117` and `B118`).
# - **Awarded projects:** AEMO's model includes the projects of the first NSW tender for long-term energy services agreements (`B123`) and of the VRET auctions (`B218`).
# - **Hydrogen:** AEMO's hydrogen forecasts include the NSW Renewable Fuels Scheme (`B128`) and a 250 MW electrolyser in SA, and its model includes a 200 MW hydrogen generator in SA (`B162`).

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

# ### Powering Australia Plan 2030 target
#
# The table is in `Energy Policy Targets!B22:C23`, its title is in `B16`, and its notes are in `B17:B18`.

energy_policy_targets_powering_australia_plan_2030_target = parse_table_set(
    "Energy Policy Targets",
    "Powering Australia Plan 2030 target";
    title_range = "B16:B16",
    note_ranges = ["B17:B18"],
    table_range = "B22:C23",
)
show_table(energy_policy_targets_powering_australia_plan_2030_target)

# ### Powering Australia Plan 2030 target: yearly shares
#
# The table is in `Energy Policy Targets!B35:E38`, its title is in `B34`, and its notes are in `B4`, `B19:B20`, `B31:B32`, `B35:E35`, and `B39:E39`.

energy_policy_targets_powering_australia_plan_minimum_vre_share = parse_table_set(
    "Energy Policy Targets",
    "Powering Australia Plan 2030 target: yearly shares";
    title_range = "B34:B34",
    note_ranges = ["B4:B4", "B19:B20", "B31:B32", "B35:E35", "B39:E39"],
    table_range = "B35:E38",
)
show_table(energy_policy_targets_powering_australia_plan_minimum_vre_share)

# ### Capacity Investment Scheme: renewable capacity (MW)
#
# The table is in `Energy Policy Targets!B57:H58`, its title is in `B56`, and its notes are in `B4`, `B41`, `B42:B44`, and `B53:B54`.

energy_policy_targets_cis_renewable_minimum_capacity = parse_table_set(
    "Energy Policy Targets",
    "Capacity Investment Scheme: renewable capacity (MW)";
    title_range = "B56:B56",
    note_ranges = ["B4:B4", "B41:B41", "B42:B44", "B53:B54"],
    table_range = "B57:H58",
)
show_table(energy_policy_targets_cis_renewable_minimum_capacity)

# AEMO's title calls these values a minimum (`Energy Policy Targets!B56`), but AEMO uses them as a maximum for new solar and wind capacity, which its model can exceed at a penalty (`B45` and `B54`).

# ### Capacity Investment Scheme - Clean dispatchable capacity target — Trajectory of minimum storage capacity target
#
# The table is in `Energy Policy Targets!B76:H77`, its title is in `B75`, and its notes are in `B4`, `B60`, `B61:B64`, and `B72:B73`.

energy_policy_targets_cis_clean_dispatchable_minimum_storage_capacity = parse_table_set(
    "Energy Policy Targets",
    "Capacity Investment Scheme - Clean dispatchable capacity target — Trajectory of minimum storage capacity target";
    title_range = "B75:B75",
    note_ranges = ["B4:B4", "B60:B60", "B61:B64", "B72:B73"],
    table_range = "B76:H77",
)
show_table(energy_policy_targets_cis_clean_dispatchable_minimum_storage_capacity)

# Only new storage, solar thermal, hydrogen engines, and biomass count toward these targets, and AEMO has already subtracted 1,075 MW of anticipated projects (`Energy Policy Targets!B63` and `B73`).
# The targets still include the 9% share that AEMO assumes from virtual power plants (`B64`).

# ### New South Wales Electricity Infrastructure Roadmap — Trajectory of minimum VRE generation
#
# The table is in `Energy Policy Targets!B98:I99`, its title is in `B97`, and its notes are in `B4`, `B81`, `B82:B84`, `B93:B95`, and `B100`.

energy_policy_targets_nsw_eir_minimum_vre_generation = parse_table_set(
    "Energy Policy Targets",
    "New South Wales Electricity Infrastructure Roadmap — Trajectory of minimum VRE generation";
    title_range = "B97:B97",
    note_ranges = ["B4:B4", "B81:B81", "B82:B84", "B93:B95", "B100:B100"],
    table_range = "B98:I99",
)
show_table(energy_policy_targets_nsw_eir_minimum_vre_generation)

# AEMO applies the generation target to installed capacity multiplied by average capacity factors, so curtailed energy also counts (`Energy Policy Targets!B95`).
# Projects that were already existing, committed, or anticipated in November 2019 do not count (`B94` and [2023 IASR, p. 30](../../../../../../../data/ISP24/pisp-reports/2023-inputs-assumptions-and-scenarios-report.pdf#page=30)).

# ### New South Wales Electricity Infrastructure Roadmap — Trajectory of minimum storage capacity target
#
# The table is in `Energy Policy Targets!B109:I110`, its title is in `B108`, and its notes are in `B4`, `B81`, `B83`, and `B105:B106`.

energy_policy_targets_nsw_eir_minimum_storage_capacity = parse_table_set(
    "Energy Policy Targets",
    "New South Wales Electricity Infrastructure Roadmap — Trajectory of minimum storage capacity target";
    title_range = "B108:B108",
    note_ranges = ["B4:B4", "B81:B81", "B83:B83", "B105:B106"],
    table_range = "B109:I110",
)
show_table(energy_policy_targets_nsw_eir_minimum_storage_capacity)

# New batteries of 8 hours and new pumped hydro of 8 hours or more count toward this target, and Snowy 2.0 does not (`Energy Policy Targets!B83` and `B106`).

# ### Queensland — Updated Queensland Renewable Energy Target (QRET)
#
# The table is in `Energy Policy Targets!B141:C144`, its title is in `B134`, and its notes are in `B133` and `B135:C139`.

energy_policy_targets_qret = parse_table_set(
    "Energy Policy Targets",
    "Queensland — Updated Queensland Renewable Energy Target (QRET)";
    title_range = "B134:B134",
    note_ranges = ["B133:B133", "B135:C139"],
    table_range = "B141:C144",
)
show_table(energy_policy_targets_qret)

# ### Queensland Renewable Energy Target (QRET): yearly shares
#
# The table is in `Energy Policy Targets!B154:O155`, its title is in `B153`, and its notes are in `B4`, `B134`, `B150:B151`, `B154:O154`, and `B156:O156`.

energy_policy_targets_qret_minimum_vre_share = parse_table_set(
    "Energy Policy Targets",
    "Queensland Renewable Energy Target (QRET): yearly shares";
    title_range = "B153:B153",
    note_ranges = ["B4:B4", "B134:B134", "B150:B151", "B154:O154", "B156:O156"],
    table_range = "B154:O155",
)
show_table(energy_policy_targets_qret_minimum_vre_share)

# ### Tasmania Renewable Energy Target (TRET) — GWh of renewable generation
#
# The table is in `Energy Policy Targets!B174:C176`, its title is in `C173`, and its notes are in `B3`, `B168:B171`, and `C171`.

energy_policy_targets_tret_renewable_generation = parse_table_set(
    "Energy Policy Targets",
    "Tasmania Renewable Energy Target (TRET) — GWh of renewable generation";
    title_range = "C173:C173",
    note_ranges = ["B3:B3", "B168:B171", "C171:C171"],
    table_range = "B174:C176",
)
show_table(energy_policy_targets_tret_renewable_generation)

# The target counts all renewable generation in TAS that is connected to the NEM, including customer PV and non-scheduled generation (`Energy Policy Targets!B169`).

# ### Tasmania Renewable Energy Target (TRET): yearly generation (GWh)
#
# The table is in `Energy Policy Targets!B184:T185`, its title is in `B178`, and its notes are in `B4`, `B168:B171`, `C171`, `B181:B182`, `B184:T184`, and `B186:T186`.

energy_policy_targets_tret_renewable_constraint = parse_table_set(
    "Energy Policy Targets",
    "Tasmania Renewable Energy Target (TRET): yearly generation (GWh)";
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

# ### Updated Victorian Renewable Energy Target (VRET)
#
# The table is in `Energy Policy Targets!B198:C201`, its title is in `B192`, and its notes are in `B3` and `B193:C196`.

energy_policy_targets_vret = parse_table_set(
    "Energy Policy Targets",
    "Updated Victorian Renewable Energy Target (VRET)";
    title_range = "B192:B192",
    note_ranges = ["B3:B3", "B193:C196"],
    table_range = "B198:C201",
)
show_table(energy_policy_targets_vret)

# ### Victorian Renewable Energy Target (VRET): yearly shares
#
# The table is in `Energy Policy Targets!B212:M213`, its title is in `B211`, and its notes are in `B4`, `B208:B209`, `B212:M212`, and `B214:M214`.

energy_policy_targets_vret_minimum_vre_share = parse_table_set(
    "Energy Policy Targets",
    "Victorian Renewable Energy Target (VRET): yearly shares";
    title_range = "B211:B211",
    note_ranges = ["B4:B4", "B208:B209", "B212:M212", "B214:M214"],
    table_range = "B212:M213",
)
show_table(energy_policy_targets_vret_minimum_vre_share)

# ### Victorian Energy Storage Target
#
# The table is in `Energy Policy Targets!B227:C229`, its title is in `B222`, and its notes are in `B3` and `B223:C225`.

energy_policy_targets_victorian_energy_storage_target = parse_table_set(
    "Energy Policy Targets",
    "Victorian Energy Storage Target";
    title_range = "B222:B222",
    note_ranges = ["B3:B3", "B223:C225"],
    table_range = "B227:C229",
)
show_table(energy_policy_targets_victorian_energy_storage_target)

# ### Victorian Energy Storage Target: yearly capacity (MW)
#
# The table is in `Energy Policy Targets!B237:M238`, its title is in `B231`, and its notes are in `B4`, `B234:B235`, `B237:M237`, and `B239:M239`.

energy_policy_targets_victorian_energy_storage_target_storage_constraint = parse_table_set(
    "Energy Policy Targets",
    "Victorian Energy Storage Target: yearly capacity (MW)";
    title_range = "B231:B231",
    note_ranges = ["B4:B4", "B234:B235", "B237:M237", "B239:M239"],
    table_range = "B237:M238",
)
show_table(energy_policy_targets_victorian_energy_storage_target_storage_constraint)

# Existing storage also counts toward this target (`Energy Policy Targets!B235`).
# The trajectory rises by 520 MW a year from FY2030–31 to FY2033–34 and by 1,620 MW in FY2034–35, although `B224` describes a linear path to 6,300 MW.

# ### Victorian Offshore Wind Target
#
# The table is in `Energy Policy Targets!B246:C249`, its title is in `B241`, and its notes are in `B3` and `B242:C244`.

energy_policy_targets_victorian_offshore_wind_target = parse_table_set(
    "Energy Policy Targets",
    "Victorian Offshore Wind Target";
    title_range = "B241:B241",
    note_ranges = ["B3:B3", "B242:C244"],
    table_range = "B246:C249",
)
show_table(energy_policy_targets_victorian_offshore_wind_target)

# ### Victorian Offshore Wind Target: yearly capacity (MW)
#
# The table is in `Energy Policy Targets!B257:R258`, its title is in `B251`, and its notes are in `B4`, `B254:B255`, `B257:R257`, and `B259:R259`.

energy_policy_targets_victorian_offshore_wind_target_offshore_wind_constraint =
    parse_table_set(
        "Energy Policy Targets",
        "Victorian Offshore Wind Target: yearly capacity (MW)";
        title_range = "B251:B251",
        note_ranges = ["B4:B4", "B254:B255", "B257:R257", "B259:R259"],
        table_range = "B257:R258",
    )
show_table(energy_policy_targets_victorian_offshore_wind_target_offshore_wind_constraint)

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
