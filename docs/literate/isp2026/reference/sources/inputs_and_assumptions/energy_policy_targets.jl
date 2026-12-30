#src # NOTE: Purpose: Identify the source selection and meaning of the Energy Policy Targets worksheet.
# # 2026 ISP: Energy Policy Targets
#
# ## What this is
#
# The `Energy Policy Targets` worksheet gives the federal and state targets for renewable generation, generation capacity, and storage in the 2026 ISP.
# A target for a calendar year is for the financial year that ends in that year, so a 2030 target is for FY2029–30 (`Energy Policy Targets!B3`).
# The shares are fractions, so 0.82 is 82%.
# The shares of the Powering Australia Plan and the VRET count all renewable generation, including hydro, biomass, and distributed PV, although the VRET heading says VRE (`D29`, `D30`, `D288`, and `D289`).
# Between the years in the tables, AEMO interpolates the targets of TAS and VIC (`D241`, `D273`, `D299`, and `D315`).
#
# Some policies have no table:
#
# - **Awarded projects:** AEMO's model includes the projects with a NSW long-term energy services agreement (`D158`) and the projects of the VRET auctions (`D293`).
# - **Landholder payments:** AEMO adds a cost for each km of new transmission, \$200,000 in NSW, paid over 20 years in real 2022 dollars (`D201`), and \$230,000 in QLD, paid once in 2023 dollars (`D207`).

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
# The table is in `Energy Policy Targets!D19:E20`, its title is in `C15:E15`, and its notes are in `B4:B5`, `D16:E17`, and `D22:E30`.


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
# The table is in `Energy Policy Targets!D56:F62`, its title is in `D55:F55`, and its notes are in `B4:B5`, `C32:F32`, and `D33:F54`.


energy_policy_targets_capacity_investment_scheme_generation_target = parse_table_set(
    "Energy Policy Targets",
    "Capacity Investment Scheme minimum generation capacity targets (MW) by jurisdiction for 2030";
    title_range = "D55:F55",
    note_ranges = ["B4:B5", "C32:F32", "D33:F54"],
    table_range = "D56:F62",
)
show_table(energy_policy_targets_capacity_investment_scheme_generation_target)

# Only new solar and wind farms count toward these targets (`Energy Policy Targets!D51`), and in NSW only 1.1 GW of this capacity can also count toward the Electricity Infrastructure Roadmap (`D37`).

# ### Capacity Investment Scheme minimum clean dispatchable capacity targets for 2030: power (MW) and energy (MWh) by jurisdiction
#
# The table is in `Energy Policy Targets!D89:G93`, its title is in `D88:G88`, and its notes are in `B4:B5`, `C65:G65`, and `D66:G87`.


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

# Only new pumped hydro, solar thermal, and batteries of at least 2 hours count toward these targets (`Energy Policy Targets!D84`).

# ### Large-scale Renewable Energy Target annual generation target (GWh)
#
# The table is in `Energy Policy Targets!D109:E110`, its title is in `D108:E108`, and its notes are in `B4:B5`, `C96:E96`, and `D97:E107`.


energy_policy_targets_large_scale_renewable_energy_target = parse_table_set(
    "Energy Policy Targets",
    "Large-scale Renewable Energy Target annual generation target (GWh)";
    title_range = "D108:E108",
    note_ranges = ["B4:B5", "C96:E96", "D97:E107"],
    table_range = "D109:E110",
)
show_table(energy_policy_targets_large_scale_renewable_energy_target)

# The target is the same in every year until 2030 (`Energy Policy Targets!D97`).

# ### NSW Electricity Infrastructure Roadmap
#
# For the two targets in GWh, AEMO uses the legislated values (`NSW EIR`) in Slower Growth, and the trajectories of the NSW Consumer Trustee (`NSW IIO`) in the other two scenarios (`Energy Policy Targets!D117`).
# The storage target of 2,000 MW applies in every scenario.
# AEMO applies the generation target to installed capacity multiplied by average capacity factors, so curtailed energy also counts (`D128`).
# Projects that were already existing, committed, or anticipated in November 2019 do not count (`D118` and `D127`).
# Batteries of 8 hours and pumped hydro of 10 hours or more count toward the storage targets, and Snowy 2.0 does not (`D116` and `D142`).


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

# ### New South Wales REZ Access Scheme maximum connection limits (GW) by technology and REZ, with access-rights duration (years)
#
# The table is in `Energy Policy Targets!D177:I179`, its title is in `D176:I176`, and its notes are in `B4:B5`, `D162:I174`, and `D180:I185`.


energy_policy_targets_rez_access_scheme = parse_table_set(
    "Energy Policy Targets",
    "New South Wales REZ Access Scheme maximum connection limits (GW) by technology and REZ, with access-rights duration (years)";
    title_range = "D176:I176",
    note_ranges = ["B4:B5", "D162:I174", "D180:I185"],
    table_range = "D177:I179",
)
show_table(energy_policy_targets_rez_access_scheme)

# The limits apply only to new projects, and only until the access rights end (`Energy Policy Targets!D173` and `D174`).
# Network expansion beyond the projects in the last column raises the limits ([2025 IASR, p. 36](../../../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=36)).

# ### New South Wales Roadmap Tender 7 (SNW Firming) firm capacity target (MW) by financial year
#
# The table is in `Energy Policy Targets!D192:E193`, its title is in `C187:F187`, and its notes are in `B4:B5` and `D188:F190`.


energy_policy_targets_nsw_roadmap_tender_7_firming = parse_table_set(
    "Energy Policy Targets",
    "New South Wales Roadmap Tender 7 (SNW Firming) firm capacity target (MW) by financial year";
    title_range = "C187:F187",
    note_ranges = ["B4:B5", "D188:F190"],
    table_range = "D192:E193",
)
show_table(energy_policy_targets_nsw_roadmap_tender_7_firming)

# Only new batteries of any duration, gas generators, and biomass count toward this target (`Energy Policy Targets!D188` and `D189`).

# ### South Australia net renewable energy generation target (100%) by financial year
#
# The table is in `Energy Policy Targets!D217:E218`, its title is in `C213:E213`, and its notes are in `B4:B5`, `D214:E215`, and `D220:E220`.


energy_policy_targets_south_australia_net_renewable_energy_generation_target =
    parse_table_set(
        "Energy Policy Targets",
        "South Australia net renewable energy generation target (100%) by financial year";
        title_range = "C213:E213",
        note_ranges = ["B4:B5", "D214:E215", "D220:E220"],
        table_range = "D217:E218",
    )
show_table(energy_policy_targets_south_australia_net_renewable_energy_generation_target)

# AEMO models this target as net exports from SA that are greater than its fossil-fuel generation (`Energy Policy Targets!D215`).

# ### South Australia Firm Energy Reliability Mechanism firm energy target (MW) by financial year
#
# The table is in `Energy Policy Targets!D228:E233`, its title is in `C223:E223`, and its notes are in `B4:B5`, `D224:E226`, and `D235:E235`.


energy_policy_targets_firm_energy_reliability_mechanism = parse_table_set(
    "Energy Policy Targets",
    "South Australia Firm Energy Reliability Mechanism firm energy target (MW) by financial year";
    title_range = "C223:E223",
    note_ranges = ["B4:B5", "D224:E226", "D235:E235"],
    table_range = "D228:E233",
)
show_table(energy_policy_targets_firm_energy_reliability_mechanism)

# This target is for capacity that can run for at least 8 hours at its rated output (`Energy Policy Targets!D225`).
# ElectraNet advises that at most 1 GW of additional utility-scale batteries can be connected in the CSA subregion (`D235`).

# ### Tasmania Renewable Energy Target
#
# The target counts all renewable generation in TAS that is connected to the NEM, including customer PV and non-scheduled generation (`Energy Policy Targets!D240`).
# The two tables give the same targets by calendar year and by financial year.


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
# The table is in `Energy Policy Targets!D277:E280`, its title is in `D276:E276`, and its notes are in `B3`, `B4:B5`, `D272:E274`, `D282:E289`, and `D291:E295`.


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
# The table is in `Energy Policy Targets!D302:E304`, its title is in `C297:E297`, and its notes are in `B3`, `B4:B5`, `D298:E300`, and `D306:E310`.


energy_policy_targets_victorian_energy_storage_target = parse_table_set(
    "Energy Policy Targets",
    "Victorian Energy Storage Target storage capacity (GW) by calendar year";
    title_range = "C297:E297",
    note_ranges = ["B3:B3", "B4:B5", "D298:E300", "D306:E310"],
    table_range = "D302:E304",
)
show_table(energy_policy_targets_victorian_energy_storage_target)

# Existing storage and coordinated customer batteries count toward this target, and other customer batteries do not (`Energy Policy Targets!D298` and `D310`).

# ### Victorian Offshore Wind Target generation capacity (GW) by calendar year
#
# The table is in `Energy Policy Targets!D318:E321`, its title is in `C313:E313`, and its notes are in `B3`, `B4:B5`, `D314:E316`, and `D323:E327`.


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
