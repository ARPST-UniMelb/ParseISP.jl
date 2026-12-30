#src # NOTE: Purpose: Identify the source selection and meaning of the REZ cost forecasts worksheet.
# # 2026 ISP: REZ cost forecasts
#
# ## What this is
#
# The `REZ cost forecasts` worksheet gives the projected cost of each [REZ network upgrade](rez-augmentations-options.md), in real 2025 dollars for the whole upgrade and not per MW.
# The costs already include AEMO's projected cost changes from year to year (`REZ cost forecasts!B3:B5`), so applying an escalation rate again counts them twice.
#
# The Step Change cost of FY2025–26 is the same as the expected cost in [`REZ augmentations options`](rez-augmentations-options.md), or very close to it, except for these options:
#
# - **Option 2b of N9a and Option 2a of N9b:** this worksheet has the costs of the Draft 2026 ISP, which AEMO used in its model by mistake (`REZ cost forecasts!B48`).
#   They are \$528 million for N9a and \$599 million for N9b, and the updated costs in `REZ augmentations options` are \$327 million and \$636 million.
#   Option 2a of HCC1 is the same project as Option 2a of N9b.
# - **Option 1 of N5:** the cost is \$624 million here and \$1,140 million in `REZ augmentations options`.
# - **The four options of MN1:** the costs here leave out about \$23 million that ElectraNet has already spent, as AEMO's cost-benefit analysis does (`REZ augmentations options!I92:I95`).
#
# [Network and transmission assumptions](../../../../shared/source-material/network-and-transmission.md) describes the flow paths between subregions, whose upgrades have their own [cost forecasts](flow-path-cost-forecasts.md).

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

# ### REZ cost forecast — Slower Growth


rez_cost_forecasts_rez_cost_forecast_slower_growth = [
    parse_table_set(
        "REZ cost forecasts",
        "Slower Growth — New South Wales";
        title_range = "B12:AJ12",
        note_ranges = ["B2:B2", "B3:AJ9", "B11:AJ11", "B47:AJ48"],
        table_range = "B13:AJ46",
    ),
    parse_table_set(
        "REZ cost forecasts",
        "Slower Growth — South Australia";
        title_range = "B49:AJ49",
        note_ranges = ["B2:B2", "B3:AJ9", "B11:AJ11"],
        table_range = "B50:AJ63",
    ),
    parse_table_set(
        "REZ cost forecasts",
        "Slower Growth — Tasmania";
        title_range = "B64:AJ64",
        note_ranges = ["B2:B2", "B3:AJ9", "B11:AJ11"],
        table_range = "B65:AJ76",
    ),
    parse_table_set(
        "REZ cost forecasts",
        "Slower Growth — Victoria";
        title_range = "B77:AJ77",
        note_ranges = ["B2:B2", "B3:AJ9", "B11:AJ11"],
        table_range = "B78:AJ97",
    ),
    parse_table_set(
        "REZ cost forecasts",
        "Slower Growth — Queensland";
        title_range = "B98:AJ98",
        note_ranges = ["B2:B2", "B3:AJ9", "B11:AJ11"],
        table_range = "B99:AJ117",
    ),
]
show_table(rez_cost_forecasts_rez_cost_forecast_slower_growth)

# ### REZ cost forecast — Step Change


rez_cost_forecasts_rez_cost_forecast_step_change = [
    parse_table_set(
        "REZ cost forecasts",
        "Step Change — New South Wales";
        title_range = "B119:AJ119",
        note_ranges = ["B2:B2", "B3:AJ9", "B118:AJ118", "B154:AJ155"],
        table_range = "B120:AJ153",
    ),
    parse_table_set(
        "REZ cost forecasts",
        "Step Change — South Australia";
        title_range = "B156:AJ156",
        note_ranges = ["B2:B2", "B3:AJ9", "B118:AJ118"],
        table_range = "B157:AJ170",
    ),
    parse_table_set(
        "REZ cost forecasts",
        "Step Change — Tasmania";
        title_range = "B171:AJ171",
        note_ranges = ["B2:B2", "B3:AJ9", "B118:AJ118"],
        table_range = "B172:AJ183",
    ),
    parse_table_set(
        "REZ cost forecasts",
        "Step Change — Victoria";
        title_range = "B184:AJ184",
        note_ranges = ["B2:B2", "B3:AJ9", "B118:AJ118"],
        table_range = "B185:AJ204",
    ),
    parse_table_set(
        "REZ cost forecasts",
        "Step Change — Queensland";
        title_range = "B205:AJ205",
        note_ranges = ["B2:B2", "B3:AJ9", "B118:AJ118"],
        table_range = "B206:AJ224",
    ),
]
show_table(rez_cost_forecasts_rez_cost_forecast_step_change)

# ### REZ cost forecast — Accelerated Transition


rez_cost_forecasts_rez_cost_forecast_accelerated_transition = [
    parse_table_set(
        "REZ cost forecasts",
        "Accelerated Transition — New South Wales";
        title_range = "B226:AJ226",
        note_ranges = ["B2:B2", "B3:AJ9", "B225:AJ225", "B261:AJ262"],
        table_range = "B227:AJ260",
    ),
    parse_table_set(
        "REZ cost forecasts",
        "Accelerated Transition — South Australia";
        title_range = "B263:AJ263",
        note_ranges = ["B2:B2", "B3:AJ9", "B225:AJ225"],
        table_range = "B264:AJ277",
    ),
    parse_table_set(
        "REZ cost forecasts",
        "Accelerated Transition — Tasmania";
        title_range = "B278:AJ278",
        note_ranges = ["B2:B2", "B3:AJ9", "B225:AJ225"],
        table_range = "B279:AJ290",
    ),
    parse_table_set(
        "REZ cost forecasts",
        "Accelerated Transition — Victoria";
        title_range = "B291:AJ291",
        note_ranges = ["B2:B2", "B3:AJ9", "B225:AJ225"],
        table_range = "B292:AJ311",
    ),
    parse_table_set(
        "REZ cost forecasts",
        "Accelerated Transition — Queensland";
        title_range = "B312:AJ312",
        note_ranges = ["B2:B2", "B3:AJ9", "B225:AJ225"],
        table_range = "B313:AJ331",
    ),
]
show_table(rez_cost_forecasts_rez_cost_forecast_accelerated_transition)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
