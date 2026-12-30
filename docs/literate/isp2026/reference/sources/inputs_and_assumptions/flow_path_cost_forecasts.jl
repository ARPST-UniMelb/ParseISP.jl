#src # NOTE: Purpose: Identify the source selection and meaning of the Flow path cost forecasts worksheet.
# # 2026 ISP: Flow path cost forecasts
#
# ## What this is
#
# The `Flow path cost forecasts` worksheet gives the projected cost of the [flow path augmentation options](flow-path-augmentation-options.md) in each financial year, in real 2025 dollars.
# The costs already include AEMO's projected cost changes from year to year (`Flow path cost forecasts!B3:B4`), so applying an escalation rate again counts them twice.
# Committed and anticipated projects and non-network options have no forecast.
# The cost of `CQ-NQ Option 4` is about half the \$1,850 million in `Flow path augmentation options`, because AEMO subtracts \$920 million of replacement work that the option avoids ([2026 ISP Appendix A5, p. 67](../../../../../../../data/ISP26/pisp-reports/a5-network-investments.pdf#page=67)).
# The costs of the CSA-NSA options leave out about \$23 million that ElectraNet has already spent, which `Flow path augmentation options` includes.
# [Network and transmission assumptions](../../../../shared/source-material/network-and-transmission.md) gives an overview of flow paths, their limits, and upgrade options.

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

# ### Flow-path cost forecast — Slower Growth


flow_path_cost_forecasts_flow_path_cost_forecast_slower_growth = [
    parse_table_set(
        "Flow path cost forecasts",
        "Slower Growth — CQ–NQ";
        title_range = "B11:AI11",
        note_ranges = ["B2:B2", "B3:AI8", "B10:AI10", "B324:B326"],
        table_range = "B12:AI14",
    ),
    parse_table_set(
        "Flow path cost forecasts",
        "Slower Growth — CQ–GG";
        title_range = "B16:AI16",
        note_ranges = ["B2:B2", "B3:AI8", "B10:AI10", "B324:B326"],
        table_range = "B17:AI21",
    ),
    parse_table_set(
        "Flow path cost forecasts",
        "Slower Growth — SQ–CQ";
        title_range = "B23:AI23",
        note_ranges = ["B2:B2", "B3:AI8", "B10:AI10", "B324:B326"],
        table_range = "B24:AI30",
    ),
    parse_table_set(
        "Flow path cost forecasts",
        "Slower Growth — NNSW–SQ";
        title_range = "B32:AI32",
        note_ranges = ["B2:B2", "B3:AI8", "B10:AI10", "B324:B326"],
        table_range = "B33:AI35",
    ),
    parse_table_set(
        "Flow path cost forecasts",
        "Slower Growth — CNSW–NNSW";
        title_range = "B37:AI37",
        note_ranges = ["B2:B2", "B3:AI8", "B10:AI10", "B324:B326"],
        table_range = "B38:AI41",
    ),
    parse_table_set(
        "Flow path cost forecasts",
        "Slower Growth — CNSW–SNW";
        title_range = "B43:AI43",
        note_ranges = ["B2:B2", "B3:AI8", "B10:AI10", "B324:B326"],
        table_range = "B44:AI54",
    ),
    parse_table_set(
        "Flow path cost forecasts",
        "Slower Growth — SNSW–CNSW";
        title_range = "B56:AI56",
        note_ranges = ["B2:B2", "B3:AI8", "B10:AI10", "B324:B326"],
        table_range = "B57:AI61",
    ),
    parse_table_set(
        "Flow path cost forecasts",
        "Slower Growth — WNV–SESA";
        title_range = "B63:AI63",
        note_ranges = ["B2:B2", "B3:AI8", "B10:AI10", "B324:B326"],
        table_range = "B64:AI67",
    ),
    parse_table_set(
        "Flow path cost forecasts",
        "Slower Growth — SESA–CSA";
        title_range = "B69:AI69",
        note_ranges = ["B2:B2", "B3:AI8", "B10:AI10", "B324:B326"],
        table_range = "B70:AI74",
    ),
    parse_table_set(
        "Flow path cost forecasts",
        "Slower Growth — CSA–NSA";
        title_range = "B76:AI76",
        note_ranges = ["B2:B2", "B3:AI8", "B10:AI10", "B324:B326"],
        table_range = "B77:AI82",
    ),
    parse_table_set(
        "Flow path cost forecasts",
        "Slower Growth — WNV–SNSW (workbook labels: caption WNV–SNSW; data VIC–SNSW)";
        title_range = "B84:AI84",
        note_ranges = ["B2:B2", "B3:AI8", "B10:AI10", "B324:B326"],
        table_range = "B85:AI86",
    ),
    parse_table_set(
        "Flow path cost forecasts",
        "Slower Growth — NNSW–SQ, Options 2 and 5";
        title_range = "B88:AI88",
        note_ranges = ["B2:B2", "B3:AI8", "B10:AI10", "B324:B326"],
        table_range = "B89:AI91",
    ),
    parse_table_set(
        "Flow path cost forecasts",
        "Slower Growth — TAS–SEV";
        title_range = "B93:AI93",
        note_ranges = ["B2:B2", "B3:AI8", "B10:AI10", "B324:B326"],
        table_range = "B94:AI96",
    ),
    parse_table_set(
        "Flow path cost forecasts",
        "Slower Growth — MEL–WNV";
        title_range = "B98:AI98",
        note_ranges = ["B2:B2", "B3:AI8", "B10:AI10", "B324:B326"],
        table_range = "B99:AI103",
    ),
    parse_table_set(
        "Flow path cost forecasts",
        "Slower Growth — SEV–MEL";
        title_range = "B105:AI105",
        note_ranges = ["B2:B2", "B3:AI8", "B10:AI10", "B324:B326"],
        table_range = "B106:AI111",
    ),
]
show_table(flow_path_cost_forecasts_flow_path_cost_forecast_slower_growth)

# ### Flow-path cost forecast — Step Change


flow_path_cost_forecasts_flow_path_cost_forecast_step_change = [
    parse_table_set(
        "Flow path cost forecasts",
        "Step Change — CQ–NQ";
        title_range = "B116:AI116",
        note_ranges = ["B2:B2", "B3:AI8", "B115:AI115", "B324:B326"],
        table_range = "B117:AI119",
    ),
    parse_table_set(
        "Flow path cost forecasts",
        "Step Change — CQ–GG";
        title_range = "B121:AI121",
        note_ranges = ["B2:B2", "B3:AI8", "B115:AI115", "B324:B326"],
        table_range = "B122:AI126",
    ),
    parse_table_set(
        "Flow path cost forecasts",
        "Step Change — SQ–CQ";
        title_range = "B128:AI128",
        note_ranges = ["B2:B2", "B3:AI8", "B115:AI115", "B324:B326"],
        table_range = "B129:AI135",
    ),
    parse_table_set(
        "Flow path cost forecasts",
        "Step Change — NNSW–SQ";
        title_range = "B137:AI137",
        note_ranges = ["B2:B2", "B3:AI8", "B115:AI115", "B324:B326"],
        table_range = "B138:AI140",
    ),
    parse_table_set(
        "Flow path cost forecasts",
        "Step Change — CNSW–NNSW";
        title_range = "B142:AI142",
        note_ranges = ["B2:B2", "B3:AI8", "B115:AI115", "B324:B326"],
        table_range = "B143:AI146",
    ),
    parse_table_set(
        "Flow path cost forecasts",
        "Step Change — CNSW–SNW";
        title_range = "B148:AI148",
        note_ranges = ["B2:B2", "B3:AI8", "B115:AI115", "B324:B326"],
        table_range = "B149:AI159",
    ),
    parse_table_set(
        "Flow path cost forecasts",
        "Step Change — SNSW–CNSW";
        title_range = "B161:AI161",
        note_ranges = ["B2:B2", "B3:AI8", "B115:AI115", "B324:B326"],
        table_range = "B162:AI166",
    ),
    parse_table_set(
        "Flow path cost forecasts",
        "Step Change — WNV–SESA";
        title_range = "B168:AI168",
        note_ranges = ["B2:B2", "B3:AI8", "B115:AI115", "B324:B326"],
        table_range = "B169:AI172",
    ),
    parse_table_set(
        "Flow path cost forecasts",
        "Step Change — SESA–CSA";
        title_range = "B174:AI174",
        note_ranges = ["B2:B2", "B3:AI8", "B115:AI115", "B324:B326"],
        table_range = "B175:AI179",
    ),
    parse_table_set(
        "Flow path cost forecasts",
        "Step Change — CSA–NSA";
        title_range = "B181:AI181",
        note_ranges = ["B2:B2", "B3:AI8", "B115:AI115", "B324:B326"],
        table_range = "B182:AI187",
    ),
    parse_table_set(
        "Flow path cost forecasts",
        "Step Change — WNV–SNSW (workbook labels: caption WNV–SNSW; data VIC–SNSW)";
        title_range = "B189:AI189",
        note_ranges = ["B2:B2", "B3:AI8", "B115:AI115", "B324:B326"],
        table_range = "B190:AI191",
    ),
    parse_table_set(
        "Flow path cost forecasts",
        "Step Change — NNSW–SQ, Options 2 and 5";
        title_range = "B193:AI193",
        note_ranges = ["B2:B2", "B3:AI8", "B115:AI115", "B324:B326"],
        table_range = "B194:AI196",
    ),
    parse_table_set(
        "Flow path cost forecasts",
        "Step Change — TAS–SEV";
        title_range = "B198:AI198",
        note_ranges = ["B2:B2", "B3:AI8", "B115:AI115", "B324:B326"],
        table_range = "B199:AI201",
    ),
    parse_table_set(
        "Flow path cost forecasts",
        "Step Change — MEL–WNV";
        title_range = "B203:AI203",
        note_ranges = ["B2:B2", "B3:AI8", "B115:AI115", "B324:B326"],
        table_range = "B204:AI208",
    ),
    parse_table_set(
        "Flow path cost forecasts",
        "Step Change — SEV–MEL";
        title_range = "B210:AI210",
        note_ranges = ["B2:B2", "B3:AI8", "B115:AI115", "B324:B326"],
        table_range = "B211:AI216",
    ),
]
show_table(flow_path_cost_forecasts_flow_path_cost_forecast_step_change)

# ### Flow-path cost forecast — Accelerated Transition


flow_path_cost_forecasts_flow_path_cost_forecast_accelerated_transition = [
    parse_table_set(
        "Flow path cost forecasts",
        "Accelerated Transition — CQ–NQ";
        title_range = "B221:AI221",
        note_ranges = ["B2:B2", "B3:AI8", "B220:AI220", "B324:B326"],
        table_range = "B222:AI224",
    ),
    parse_table_set(
        "Flow path cost forecasts",
        "Accelerated Transition — CQ–GG";
        title_range = "B226:AI226",
        note_ranges = ["B2:B2", "B3:AI8", "B220:AI220", "B324:B326"],
        table_range = "B227:AI231",
    ),
    parse_table_set(
        "Flow path cost forecasts",
        "Accelerated Transition — SQ–CQ";
        title_range = "B233:AI233",
        note_ranges = ["B2:B2", "B3:AI8", "B220:AI220", "B324:B326"],
        table_range = "B234:AI240",
    ),
    parse_table_set(
        "Flow path cost forecasts",
        "Accelerated Transition — NNSW–SQ";
        title_range = "B242:AI242",
        note_ranges = ["B2:B2", "B3:AI8", "B220:AI220", "B324:B326"],
        table_range = "B243:AI245",
    ),
    parse_table_set(
        "Flow path cost forecasts",
        "Accelerated Transition — CNSW–NNSW";
        title_range = "B247:AI247",
        note_ranges = ["B2:B2", "B3:AI8", "B220:AI220", "B324:B326"],
        table_range = "B248:AI251",
    ),
    parse_table_set(
        "Flow path cost forecasts",
        "Accelerated Transition — CNSW–SNW";
        title_range = "B253:AI253",
        note_ranges = ["B2:B2", "B3:AI8", "B220:AI220", "B324:B326"],
        table_range = "B254:AI264",
    ),
    parse_table_set(
        "Flow path cost forecasts",
        "Accelerated Transition — SNSW–CNSW";
        title_range = "B266:AI266",
        note_ranges = ["B2:B2", "B3:AI8", "B220:AI220", "B324:B326"],
        table_range = "B267:AI271",
    ),
    parse_table_set(
        "Flow path cost forecasts",
        "Accelerated Transition — WNV–SESA";
        title_range = "B273:AI273",
        note_ranges = ["B2:B2", "B3:AI8", "B220:AI220", "B324:B326"],
        table_range = "B274:AI277",
    ),
    parse_table_set(
        "Flow path cost forecasts",
        "Accelerated Transition — SESA–CSA";
        title_range = "B279:AI279",
        note_ranges = ["B2:B2", "B3:AI8", "B220:AI220", "B324:B326"],
        table_range = "B280:AI284",
    ),
    parse_table_set(
        "Flow path cost forecasts",
        "Accelerated Transition — CSA–NSA";
        title_range = "B286:AI286",
        note_ranges = ["B2:B2", "B3:AI8", "B220:AI220", "B324:B326"],
        table_range = "B287:AI292",
    ),
    parse_table_set(
        "Flow path cost forecasts",
        "Accelerated Transition — WNV–SNSW (workbook labels: caption WNV–SNSW; data VIC–SNSW)";
        title_range = "B294:AI294",
        note_ranges = ["B2:B2", "B3:AI8", "B220:AI220", "B324:B326"],
        table_range = "B295:AI296",
    ),
    parse_table_set(
        "Flow path cost forecasts",
        "Accelerated Transition — NNSW–SQ, Options 2 and 5";
        title_range = "B298:AI298",
        note_ranges = ["B2:B2", "B3:AI8", "B220:AI220", "B324:B326"],
        table_range = "B299:AI301",
    ),
    parse_table_set(
        "Flow path cost forecasts",
        "Accelerated Transition — TAS–SEV";
        title_range = "B303:AI303",
        note_ranges = ["B2:B2", "B3:AI8", "B220:AI220", "B324:B326"],
        table_range = "B304:AI306",
    ),
    parse_table_set(
        "Flow path cost forecasts",
        "Accelerated Transition — MEL–WNV";
        title_range = "B308:AI308",
        note_ranges = ["B2:B2", "B3:AI8", "B220:AI220", "B324:B326"],
        table_range = "B309:AI313",
    ),
    parse_table_set(
        "Flow path cost forecasts",
        "Accelerated Transition — SEV–MEL";
        title_range = "B315:AI315",
        note_ranges = ["B2:B2", "B3:AI8", "B220:AI220", "B324:B326"],
        table_range = "B316:AI321",
    ),
]
show_table(flow_path_cost_forecasts_flow_path_cost_forecast_accelerated_transition)


# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
