#src # NOTE: Purpose: Identify the source selection and meaning of the Energy Policy Targets worksheet.
# # 2026 ISP: Energy Policy Targets
#
# ## What this is
#
# `Energy Policy Targets`. Target renewable settings for NEM-wide, Queensland, New South Wales, Victoria, South Australia and Tasmania energy policy targets.

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd()) #hide
download_root = joinpath(working_directory, "data", "ISP26", "pisp-downloads") #hide
if !isdefined(Main, :WorkbookDocs) #hide
    Base.include(Main, joinpath(working_directory, "docs", "workbook_helpers.jl")) #hide
end #hide
using Main.WorkbookDocs #hide
workbook_path = #hide
    joinpath(download_root, "2026-isp-inputs-and-assumptions-workbook.xlsm") #hide
isfile(workbook_path) || error("2026 ISP inputs workbook not found: $workbook_path") #hide
ensure_workbook!(workbook_path) #hide

# ## How it is read

# ### Powering Australia Plan renewable generation share target (82%) for FY2029-30
#
# Table set ranges: title `Energy Policy Targets!C15:E15`; notes `Energy Policy Targets!B4:B5`, `Energy Policy Targets!D16:E17`, `Energy Policy Targets!D22:E30`; table `Energy Policy Targets!D19:E20`.


energy_policy_targets_powering_australia_plan_2030_target = parse_table_set(
    "Energy Policy Targets",
    "Powering Australia Plan renewable generation share target (82%) for FY2029-30";
    title_range = "C15:E15",
    note_ranges = ["B4:B5", "D16:E17", "D22:E30"],
    table_range = "D19:E20",
)
show_table(energy_policy_targets_powering_australia_plan_2030_target)

# ### Capacity Investment Scheme minimum generation capacity targets (MW) by jurisdiction for 2030
#
# Table set ranges: title `Energy Policy Targets!D55:F55`; notes `Energy Policy Targets!B4:B5`, `Energy Policy Targets!C32:F32`, `Energy Policy Targets!D33:F54`; table `Energy Policy Targets!D56:F62`.


energy_policy_targets_capacity_investment_scheme_generation_target = parse_table_set(
    "Energy Policy Targets",
    "Capacity Investment Scheme minimum generation capacity targets (MW) by jurisdiction for 2030";
    title_range = "D55:F55",
    note_ranges = ["B4:B5", "C32:F32", "D33:F54"],
    table_range = "D56:F62",
)
show_table(energy_policy_targets_capacity_investment_scheme_generation_target)

# ### Capacity Investment Scheme minimum clean dispatchable capacity targets for 2030: power (MW) and energy (MWh) by jurisdiction
#
# Table set ranges: title `Energy Policy Targets!D88:G88`; notes `Energy Policy Targets!B4:B5`, `Energy Policy Targets!C65:G65`, `Energy Policy Targets!D66:G87`; table `Energy Policy Targets!D89:G93`.


energy_policy_targets_capacity_investment_scheme_clean_dispatchable_capacity_target =
    parse_table_set(
        "Energy Policy Targets",
        "Capacity Investment Scheme minimum clean dispatchable capacity targets for 2030: power (MW) and energy (MWh) by jurisdiction";
        title_range = "D88:G88",
        note_ranges = ["B4:B5", "C65:G65", "D66:G87"],
        table_range = "D89:G93",
    )
show_table(
    energy_policy_targets_capacity_investment_scheme_clean_dispatchable_capacity_target,
)

# ### Large-scale Renewable Energy Target annual generation target (GWh)
#
# Table set ranges: title `Energy Policy Targets!D108:E108`; notes `Energy Policy Targets!B4:B5`, `Energy Policy Targets!C96:E96`, `Energy Policy Targets!D97:E107`; table `Energy Policy Targets!D109:E110`.


energy_policy_targets_large_scale_renewable_energy_target = parse_table_set(
    "Energy Policy Targets",
    "Large-scale Renewable Energy Target annual generation target (GWh)";
    title_range = "D108:E108",
    note_ranges = ["B4:B5", "C96:E96", "D97:E107"],
    table_range = "D109:E110",
)
show_table(energy_policy_targets_large_scale_renewable_energy_target)

# ### NSW Electricity Infrastructure Roadmap
#
# Three physical tables share the Roadmap policy context; each is read as its own table set.


energy_policy_targets_nsw_electricity_infrastructure_roadmap = [
    parse_table_set(
        "Energy Policy Targets",
        "New South Wales Electricity Infrastructure Roadmap minimum VRE generation target (GWh) by financial year";
        title_range = "D130:N130",
        note_ranges = ["B4:B5", "D115:N128"],
        table_range = "D131:N133",
    ),
    parse_table_set(
        "Energy Policy Targets",
        "New South Wales Electricity Infrastructure Roadmap minimum storage capacity target (MW) by financial year";
        title_range = "D145:E145",
        note_ranges = ["B4:B5", "D116:J117", "D135:E142"],
        table_range = "D146:E147",
    ),
    parse_table_set(
        "Energy Policy Targets",
        "New South Wales Electricity Infrastructure Roadmap minimum storage capacity target (GWh) by financial year";
        title_range = "D151:J151",
        note_ranges = ["B4:B5", "D116:J117", "D135:J142"],
        table_range = "D152:J154",
    ),
]
show_table(energy_policy_targets_nsw_electricity_infrastructure_roadmap)

# ### Long-term energy services agreements
#
# Text-only source: title `C157:E157`; notes `D158:E159`.


energy_policy_targets_long_term_energy_services_agreements_title =
    read_source_range("Energy Policy Targets", "C157:E157")
energy_policy_targets_long_term_energy_services_agreements_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["D158:E159"]]

# ### NSW Renewable Fuels Scheme
#
# Text-only source: title `C195:E195`; notes `D196:E197`.


energy_policy_targets_nsw_renewable_fuels_scheme_title =
    read_source_range("Energy Policy Targets", "C195:E195")
energy_policy_targets_nsw_renewable_fuels_scheme_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["D196:E197"]]

# ### NSW electricity landholder payment scheme
#
# Text-only source: title `C200:E200`; notes `D201:E202`.


energy_policy_targets_nsw_electricity_landholder_payment_scheme_title =
    read_source_range("Energy Policy Targets", "C200:E200")
energy_policy_targets_nsw_electricity_landholder_payment_scheme_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["D201:E202"]]

# ### Queensland landholder payment scheme
#
# Text-only source: title `C206:E206`; notes `D207:E209`.


energy_policy_targets_queensland_landholder_payment_scheme_title =
    read_source_range("Energy Policy Targets", "C206:E206")
energy_policy_targets_queensland_landholder_payment_scheme_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["D207:E209"]]

# ### Tasmanian landholder payment scheme
#
# Text-only source: title `C262:E262`; notes `D263:E267`.


energy_policy_targets_tasmanian_landholder_payment_scheme_title =
    read_source_range("Energy Policy Targets", "C262:E262")
energy_policy_targets_tasmanian_landholder_payment_scheme_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["D263:E267"]]

# ### VRET auctions
#
# Text-only source: title `D291:E291`; notes `D292:E295`.


energy_policy_targets_vret_auctions_title =
    read_source_range("Energy Policy Targets", "D291:E291")
energy_policy_targets_vret_auctions_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["D292:E295"]]

# ### New South Wales REZ Access Scheme maximum connection limits (GW) by technology and REZ, with access-rights duration (years)
#
# Table set ranges: title `Energy Policy Targets!D176:I176`; notes `Energy Policy Targets!B4:B5`, `Energy Policy Targets!D162:I174`, `Energy Policy Targets!D180:I185`; table `Energy Policy Targets!D177:I179`.


energy_policy_targets_rez_access_scheme = parse_table_set(
    "Energy Policy Targets",
    "New South Wales REZ Access Scheme maximum connection limits (GW) by technology and REZ, with access-rights duration (years)";
    title_range = "D176:I176",
    note_ranges = ["B4:B5", "D162:I174", "D180:I185"],
    table_range = "D177:I179",
)
show_table(energy_policy_targets_rez_access_scheme)

# ### New South Wales Roadmap Tender 7 (SNW Firming) firm capacity target (MW) by financial year
#
# Table set ranges: title `Energy Policy Targets!C187:F187`; notes `Energy Policy Targets!B4:B5`, `Energy Policy Targets!D188:F190`; table `Energy Policy Targets!D192:E193`.


energy_policy_targets_nsw_roadmap_tender_7_firming = parse_table_set(
    "Energy Policy Targets",
    "New South Wales Roadmap Tender 7 (SNW Firming) firm capacity target (MW) by financial year";
    title_range = "C187:F187",
    note_ranges = ["B4:B5", "D188:F190"],
    table_range = "D192:E193",
)
show_table(energy_policy_targets_nsw_roadmap_tender_7_firming)

# ### South Australia net renewable energy generation target (100%) by financial year
#
# Table set ranges: title `Energy Policy Targets!C213:E213`; notes `Energy Policy Targets!B4:B5`, `Energy Policy Targets!D214:E215`, `Energy Policy Targets!D220:E220`; table `Energy Policy Targets!D217:E218`.


energy_policy_targets_south_australia_net_renewable_energy_generation_target =
    parse_table_set(
        "Energy Policy Targets",
        "South Australia net renewable energy generation target (100%) by financial year";
        title_range = "C213:E213",
        note_ranges = ["B4:B5", "D214:E215", "D220:E220"],
        table_range = "D217:E218",
    )
show_table(energy_policy_targets_south_australia_net_renewable_energy_generation_target)

# ### South Australia Firm Energy Reliability Mechanism firm energy target (MW) by financial year
#
# Table set ranges: title `Energy Policy Targets!C223:E223`; notes `Energy Policy Targets!B4:B5`, `Energy Policy Targets!D224:E226`, `Energy Policy Targets!D235:E235`; table `Energy Policy Targets!D228:E233`.


energy_policy_targets_firm_energy_reliability_mechanism = parse_table_set(
    "Energy Policy Targets",
    "South Australia Firm Energy Reliability Mechanism firm energy target (MW) by financial year";
    title_range = "C223:E223",
    note_ranges = ["B4:B5", "D224:E226", "D235:E235"],
    table_range = "D228:E233",
)
show_table(energy_policy_targets_firm_energy_reliability_mechanism)

# ### Tasmania Renewable Energy Target
#
# Two physical target tables are read separately.


energy_policy_targets_tasmania_renewable_energy_target = [
    parse_table_set(
        "Energy Policy Targets",
        "Tasmania Renewable Energy Target (TRET) renewable generation target (GWh) by calendar year";
        title_range = "E244:F244",
        note_ranges = ["B3:B3", "B4:B5", "D240:F242"],
        table_range = "D245:E247",
    ),
    parse_table_set(
        "Energy Policy Targets",
        "Tasmania Renewable Energy Target (TRET) — Financial-year generation targets (GWh) (notes table: labels in D258:F258 align by column with the financial years in D256:F256)";
        title_range = "D249:F249",
        note_ranges = ["B4:B5", "D252:F254", "D256:F256", "D258:F258"],
        table_range = "D256:F257",
    ),
]
show_table(energy_policy_targets_tasmania_renewable_energy_target)

# ### Victorian Renewable Energy Target (VRET) minimum VRE share of generation (%) by calendar year
#
# Table set ranges: title `Energy Policy Targets!D276:E276`; notes `Energy Policy Targets!B3:B3`, `Energy Policy Targets!B4:B5`, `Energy Policy Targets!D272:E274`, `Energy Policy Targets!D282:E289`, `Energy Policy Targets!D291:E295`; table `Energy Policy Targets!D277:E280`.


energy_policy_targets_victorian_renewable_energy_target = parse_table_set(
    "Energy Policy Targets",
    "Victorian Renewable Energy Target (VRET) minimum VRE share of generation (%) by calendar year";
    title_range = "D276:E276",
    note_ranges = ["B3:B3", "B4:B5", "D272:E274", "D282:E289", "D291:E295"],
    table_range = "D277:E280",
)
show_table(energy_policy_targets_victorian_renewable_energy_target)

# ### Victorian Energy Storage Target storage capacity (GW) by calendar year
#
# Table set ranges: title `Energy Policy Targets!C297:E297`; notes `Energy Policy Targets!B3:B3`, `Energy Policy Targets!B4:B5`, `Energy Policy Targets!D298:E300`, `Energy Policy Targets!D306:E310`; table `Energy Policy Targets!D302:E304`.


energy_policy_targets_victorian_energy_storage_target = parse_table_set(
    "Energy Policy Targets",
    "Victorian Energy Storage Target storage capacity (GW) by calendar year";
    title_range = "C297:E297",
    note_ranges = ["B3:B3", "B4:B5", "D298:E300", "D306:E310"],
    table_range = "D302:E304",
)
show_table(energy_policy_targets_victorian_energy_storage_target)

# ### Victorian Offshore Wind Target generation capacity (GW) by calendar year
#
# Table set ranges: title `Energy Policy Targets!C313:E313`; notes `Energy Policy Targets!B3:B3`, `Energy Policy Targets!B4:B5`, `Energy Policy Targets!D314:E316`, `Energy Policy Targets!D323:E327`; table `Energy Policy Targets!D318:E321`.


energy_policy_targets_victorian_offshore_wind_target = parse_table_set(
    "Energy Policy Targets",
    "Victorian Offshore Wind Target generation capacity (GW) by calendar year";
    title_range = "C313:E313",
    note_ranges = ["B3:B3", "B4:B5", "D314:E316", "D323:E327"],
    table_range = "D318:E321",
)
show_table(energy_policy_targets_victorian_offshore_wind_target)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
