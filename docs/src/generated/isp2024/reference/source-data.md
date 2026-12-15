```@meta
EditURL = "../../../../literate/isp2024/reference/source_data.jl"
```

# 2024 ISP: Source data

2024 ISP source material is organised across the inputs and assumptions workbook, the electric-vehicle workbook, generation and storage outlooks,
scenario models, and trace collections.
The 2024 parser also reads unit minimum up times from the 2019 inputs and assumptions workbook.
This reference lists the files, selections, keys, fields, and units used to describe those sources.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
using DataFrames
using ParseISP

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
include(joinpath(working_directory, "docs", "utils", "ParseISPDocUtils.jl"))
import .ParseISPDocUtils


function source_name(id)
    name = titlecase(replace(string(id), "_" => " "))
    return replace(name, "Ev" => "EV", "Rez" => "REZ", "Dsp" => "DSP", "Pv" => "PV")
end

function source_group(row)
    workbook = row.workbook_or_pattern
    if row.source_format == "csv"
        return "Model and trace files"
    elseif occursin("2023-iasr-ev-workbook", workbook)
        return "Electric-vehicle workbook"
    elseif occursin("Core/", workbook)
        return "Generation and storage outlook"
    end
    return "Inputs and assumptions workbook"
end

function source_selection(row)
    row.source_format == "csv" && return row.workbook_or_pattern
    selection =
        isempty(row.cell_range) ? row.worksheet : "$(row.worksheet)!$(row.cell_range)"
    return selection
end

SPEC_DESCRIPTIONS = Dict(
    string(spec.id) => spec.description for edition in (2019, 2024) for
    spec in ParseISP.source_specs(edition)
)

# A selection without declared columns is described by its source spec instead.
function contents(row)
    parts = String[]
    isempty(row.columns) || push!(parts, replace(row.columns, "; " => ", "))
    isempty(row.units) || push!(parts, replace(row.units, "; " => ", "))
    return isempty(parts) ? SPEC_DESCRIPTIONS[row.id] : join(parts, ". ")
end

source_rows = DataFrame([
    (
        source = source_name(row.id),
        group = source_group(row),
        path = row.workbook_or_pattern,
        selection = source_selection(row),
        keys = replace(row.keys, "; " => ", "),
        contents = contents(row),
    ) for edition in (2019, 2024) for row in ParseISPDocUtils.source_spec_rows(edition)
])

# The Keys column is shown only for tables whose sources declare keys.
function reader_table(rows)
    with_keys = any(!isempty, rows.keys)
    table = select(
        rows,
        :source,
        [:path, :selection] =>
            ByRow(
                (path, selection) ->
                    ParseISPDocUtils.code_cell(filter(!isempty, [path, selection])...),
            ) => :source_selection,
        (with_keys ? [:keys] : Symbol[])...,
        :contents,
    )
    labels = ["Source", "File and selection"]
    with_keys && push!(labels, "Keys")
    push!(labels, "Fields and units, or description")
    return rename(table, labels)
end
````

```@raw html
</details>
```

## How to read the tables

The 2024 PLEXOS Model Instructions describe the scenario models and the demand, hydro, load-subtracter, solar, timeslice, and wind traces supplied with the release
([p. 5](../../../../../data/ISP24/pisp-reports/2024-isp-plexos-model-instructions.pdf#page=5) and [p. 7](../../../../../data/ISP24/pisp-reports/2024-isp-plexos-model-instructions.pdf#page=7)).
The tables below identify the file or pattern, the selected worksheet or folder, and the keys, fields, and units recorded for each source.
A source without declared fields is shown with its description.

## Inputs and assumptions workbook

The workbook covers generation, storage, reliability, retirement, network,
renewable energy zones, hydro, demand-side participation, and supporting mappings.
See the [workbook overview](sources/inputs_and_assumptions/overview.md) for every worksheet in workbook order.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
inputs_rows = filter(row -> row.group == "Inputs and assumptions workbook", source_rows)
reader_table(inputs_rows)
````

```@raw html
</details>
```

| Source | File and selection | Fields and units, or description |
|:--|:--|:--|
| Legacy Generator Minimum Up Time | `2019-input-and-assumptions-workbook-v1-3-dec-19.xlsx` — `Generation limits!O9:Q69` | Generator Station, Generating unit, Min Up Time (hours). Min Up Time (hours)=h |
| Additional Generator Summary | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Existing Gen Data Summary!B382:U397` | Existing Gen Data Summary, Generator Summary - Existing, Committed and Anticipated generators — Additional projects (rows appended to the primary generator summary) |
| Affine Heat Rates Committed Anticipated Affine Heat Rates | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Affine Heat rates!B188:F193` | Affine Heat rates, committed anticipated affine heat rates |
| Affine Heat Rates Existing Affine Heat Rates | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Affine Heat rates!B7:F184` | Affine Heat rates, existing affine heat rates |
| Affine Heat Rates New Entrant Affine Heat Rates | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Affine Heat rates!H7:K13` | Affine Heat rates, new entrant affine heat rates |
| Aggregated Energy Storages Degraded Mwh Aggregation Trajectories | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Aggregated energy storages!B68:AF71` | Aggregated energy storages, Aggregated embedded energy storages (small-scale batteries, degraded MWh) — Aggregation trajectories (MWh) |
| Aggregated Energy Storages Degraded Mwh Green Energy Exports | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Aggregated energy storages!B60:AF65` | Aggregated energy storages, Aggregated embedded energy storages (small-scale batteries, degraded MWh) — Green Energy Exports |
| Aggregated Energy Storages Degraded Mwh Progressive Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Aggregated energy storages!B44:AF49` | Aggregated energy storages, Aggregated embedded energy storages (small-scale batteries, degraded MWh) — Progressive Change |
| Aggregated Energy Storages Degraded Mwh Step Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Aggregated energy storages!B52:AF57` | Aggregated energy storages, Aggregated embedded energy storages (small-scale batteries, degraded MWh) — Step Change |
| Aggregated Energy Storages Mw Aggregation Trajectories | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Aggregated energy storages!B34:AF37` | Aggregated energy storages, Aggregated embedded energy storages (small-scale batteries, MW) — Aggregation trajectories (MW) |
| Aggregated Energy Storages Mw Green Energy Exports | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Aggregated energy storages!B26:AF31` | Aggregated energy storages, Aggregated embedded energy storages (small-scale batteries, MW) — Green Energy Exports |
| Aggregated Energy Storages Mw Progressive Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Aggregated energy storages!B10:AF15` | Aggregated energy storages, Aggregated embedded energy storages (small-scale batteries, MW) — Progressive Change |
| Aggregated Energy Storages Mw Step Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Aggregated energy storages!B18:AF23` | Aggregated energy storages, Aggregated embedded energy storages (small-scale batteries, MW) — Step Change |
| Anticipated Generator Maximum Capacity | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Maximum capacity!K8:N24` | Maximum capacity, Generator nameplate capacity — Anticipated projects (installed capacity, MW; indicative commissioning date) |
| Anticipated Generator Summary | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Existing Gen Data Summary!B301:U319` | Existing Gen Data Summary, Generator Summary - Existing, Committed and Anticipated generators — Anticipated projects (records used to construct generator assets) |
| Assumptions Summary Supporting Materials | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Assumptions Summary!B110:E133` | Assumptions Summary, supporting materials |
| Assumptions Summary Version History | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Assumptions Summary!B7:D28` | Assumptions Summary, version history |
| Assumptions Summary Worksheet Descriptions | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Assumptions Summary!B34:E107` | Assumptions Summary, worksheet descriptions |
| Auxiliary Existing Committed Anticipated And Additional Generators Auxiliary Load | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Auxiliary!B8:C20` | Auxiliary, existing, committed, anticipated, and additional generators auxiliary load |
| Auxiliary New Entrant Auxiliary Load | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Auxiliary!E8:F27` | Auxiliary, new entrant auxiliary load |
| Auxiliary REZ Generation Capacity | `Auxiliary/2024 ISP - {scenario} - Core_REZCAP.xlsx` — `REZ Generation Capacity!A1:AG2238` | CDP, REZ, Technology |
| Battery And Plug In EVs Consultant Forecast Mapping | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Battery & Plug-in EVs!B8:E9` | Battery & Plug-in EVs, Consultant forecast mapping |
| Battery And Plug In EVs Energy Green Energy Exports | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Battery & Plug-in EVs!B31:AH36` | Battery & Plug-in EVs, Aggregated BEV and PHEV (Energy, GWh) — Green Energy Exports |
| Battery And Plug In EVs Energy Progressive Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Battery & Plug-in EVs!B15:AH20` | Battery & Plug-in EVs, Aggregated BEV and PHEV (Energy, GWh) — Progressive Change |
| Battery And Plug In EVs Energy Step Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Battery & Plug-in EVs!B23:AH28` | Battery & Plug-in EVs, Aggregated BEV and PHEV (Energy, GWh) — Step Change |
| Battery And Plug In EVs Uptake Green Energy Exports | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Battery & Plug-in EVs!B58:AH63` | Battery & Plug-in EVs, Aggregated BEV and PHEV (Uptake, Number of vehicles) — Green Energy Exports |
| Battery And Plug In EVs Uptake Progressive Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Battery & Plug-in EVs!B42:AH47` | Battery & Plug-in EVs, Aggregated BEV and PHEV (Uptake, Number of vehicles) — Progressive Change |
| Battery And Plug In EVs Uptake Step Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Battery & Plug-in EVs!B50:AH55` | Battery & Plug-in EVs, Aggregated BEV and PHEV (Uptake, Number of vehicles) — Step Change |
| Bess Maximum Capacity | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Maximum capacity!P8:U62` | Maximum capacity, Generator nameplate capacity — Existing, Committed and Anticipated batteries (installed capacity, MW; energy, MWh) |
| Bess Storage Properties | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Storage properties!B4:H13` | Storage properties, Battery properties (efficiency, duration and operating-property assumptions) |
| Build Costs By Technology Battery Storage 1Hr Storage | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Build costs!A145:AI151` | Build costs, Build cost by technology (\$/kW) — Battery storage (1hr storage) |
| Build Costs By Technology Battery Storage 2Hrs Storage | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Build costs!A153:AI159` | Build costs, Build cost by technology (\$/kW) — Battery storage (2hrs storage) |
| Build Costs By Technology Battery Storage 4Hrs Storage | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Build costs!A161:AI167` | Build costs, Build cost by technology (\$/kW) — Battery storage (4hrs storage) |
| Build Costs By Technology Battery Storage 8Hrs Storage | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Build costs!A169:AI175` | Build costs, Build cost by technology (\$/kW) — Battery storage (8hrs storage) |
| Build Costs By Technology Biomass | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Build costs!A121:AI127` | Build costs, Build cost by technology (\$/kW) — Biomass |
| Build Costs By Technology Botn Cethana | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Build costs!A219:AI223` | Build costs, Build cost by technology (\$/kW) — BOTN - Cethana |
| Build Costs By Technology Ccgt | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Build costs!A97:AI103` | Build costs, Build cost by technology (\$/kW) — CCGT |
| Build Costs By Technology Ccgt With Ccs | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Build costs!A105:AI111` | Build costs, Build cost by technology (\$/kW) — CCGT with CCS |
| Build Costs By Technology Hydrogen Reciprocating Engines | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Build costs!A113:AI119` | Build costs, Build cost by technology (\$/kW) — Hydrogen reciprocating engines |
| Build Costs By Technology Large Scale Solar PV | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Build costs!A129:AI135` | Build costs, Build cost by technology (\$/kW) — Large scale Solar PV |
| Build Costs By Technology Ocgt Large Gt | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Build costs!A89:AI95` | Build costs, Build cost by technology (\$/kW) — OCGT (large GT) |
| Build Costs By Technology Ocgt Small Gt | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Build costs!A81:AI87` | Build costs, Build cost by technology (\$/kW) — OCGT (small GT) |
| Build Costs By Technology Pumped Hydro 24Hrs Storage | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Build costs!A207:AI211` | Build costs, Build cost by technology (\$/kW) — Pumped Hydro (24hrs storage) |
| Build Costs By Technology Pumped Hydro 48Hrs Storage | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Build costs!A213:AI217` | Build costs, Build cost by technology (\$/kW) — Pumped Hydro (48hrs storage) |
| Build Costs By Technology Pumped Hydro 8Hrs Storage | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Build costs!A201:AI205` | Build costs, Build cost by technology (\$/kW) — Pumped Hydro (8hrs storage) |
| Build Costs By Technology Solar Thermal | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Build costs!A137:AI143` | Build costs, Build cost by technology (\$/kW) — Solar Thermal (15hrs Storage) |
| Build Costs By Technology Wind | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Build costs!A177:AI183` | Build costs, Build cost by technology (\$/kW) — Wind |
| Build Costs By Technology Wind Offshore Fixed | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Build costs!A185:AI191` | Build costs, Build cost by technology (\$/kW) — Wind - offshore (fixed) |
| Build Costs By Technology Wind Offshore Floating | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Build costs!A193:AI199` | Build costs, Build cost by technology (\$/kW) — Wind - offshore (floating) |
| Build Costs Current Policies | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Build costs!A15:AI30` | Build costs, Build costs - Current Policies (\$/kW) |
| Build Costs Gencost Mapping | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Build costs!I3:L4` | Build costs, GenCost scenario mapping |
| Build Costs Global Nze By 2050 | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Build costs!A53:AI68` | Build costs, Build costs - Global NZE by 2050 (\$/kW) |
| Build Costs Global Nze Post 2050 | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Build costs!A34:AI49` | Build costs, Build costs - Global NZE post 2050 (\$/kW) |
| Build Costs Pem Build Cost | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Build Costs - PEM!B7:AJ10` | Build Costs - PEM, Capital cost projections (\$/kW), real 2023 dollars — Build cost (\$/kW) |
| Build Costs Pem Scenario Mapping | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Build Costs - PEM!N3:Q4` | Build Costs - PEM, scenario mapping |
| Build Costs Pumped Hydro Energy Storage | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Build costs!A72:AI76` | Build costs, Build costs - Pumped hydro energy storage (\$/kW) |
| Build Limits Initial | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Build limits!B6:Y50` | Build limits, Initial Build limits (MW) |
| Build Limits Phes Initial | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Build limits - PHES!B8:H21` | Build limits - PHES, Initial Build limits - Pumped Hydro Energy Storage (PHES) (MW) |
| Build Limits REZ Group Constraints Summary | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Build limits!B86:I126` | Build limits, REZ Group Constraints Summary |
| Build Limits REZ Secondary Transmission Limit Summary | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Build limits!B154:I179` | Build limits, REZ Secondary Transmission Limit Summary |
| Build Limits REZ Transmission Limit Constraint Summary | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Build limits!B133:I146` | Build limits, REZ Transmission Limit Constraint Summary |
| Build Limits REZ Transmission Modifiers | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Build limits!B70:I79` | Build limits, REZ transmission modifiers due to committed and anticipated network augmentations |
| Buildout Schedule | `ParseISP-buildouts/buildouts.xlsx` — `buildout_1` | tech, subregion, year, capacity, n. capacity=MW |
| Capacity Factors Offshore Fixed | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Capacity Factors !B94:R102` | Capacity Factors, Capacity factors for new large-scale renewables — Offshore Wind - Fixed |
| Capacity Factors Offshore Floating | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Capacity Factors !T94:AJ102` | Capacity Factors, Capacity factors for new large-scale renewables — Offshore Wind - Floating |
| Capacity Factors Solar PV | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Capacity Factors !B51:R91` | Capacity Factors, Capacity factors for new large-scale renewables — Solar PV |
| Capacity Factors Solar Thermal | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Capacity Factors !T51:AJ91` | Capacity Factors, Capacity factors for new large-scale renewables — Solar Thermal (15hrs storage) |
| Capacity Factors Wind High | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Capacity Factors !B8:R48` | Capacity Factors, Capacity factors for new large-scale renewables — Wind High |
| Capacity Factors Wind Medium | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Capacity Factors !T8:AJ48` | Capacity Factors, Capacity factors for new large-scale renewables — Wind Medium |
| Carbon Budgets Cumulative Nem Wide | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Carbon Budgets!B7:E10` | Carbon Budgets, Cumulative NEM-wide carbon budgets |
| Carbon Budgets Cumulative State Based | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Carbon Budgets!B21:E25` | Carbon Budgets, Cumulative state-based carbon budgets |
| Ccgt Unit Maximum Capacity | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `CCGT Unit Max Capacity!B7:E23` | CCGT Unit Max Capacity, Separate Maximum Capacities for the gas and steam turbines of CCGTs — Existing generators (maximum capacity, MW) |
| Change Log Version History | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Change Log!B3:D442` | Change Log, version history |
| Coal And Biomass Price All Scenarios | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Coal and Biomass price!B64:AI67` | Coal and Biomass price, Biomass price — All scenarios (No updates) |
| Coal And Biomass Price Green Energy Exports | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Coal and Biomass price!A45:AI60` | Coal and Biomass price, Coal price (\$/GJ, real 2023 dollars) — Green Energy Exports |
| Coal And Biomass Price Mapping | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Coal and Biomass price!H5:K6` | Coal and Biomass price, consultant scenario mapping from modelling scenario to fuel cost scenario |
| Coal And Biomass Price Progressive Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Coal and Biomass price!A9:AI24` | Coal and Biomass price, Coal price (\$/GJ, real 2023 dollars) — Progressive Change |
| Coal And Biomass Price Step Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Coal and Biomass price!A27:AI42` | Coal and Biomass price, Coal price (\$/GJ, real 2023 dollars) — Step Change |
| Coal Minimum Stable Generation | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Generation limits!B8:D52` | Generation limits, Generator operating limits — Coal minimum stable level (MW, existing generators) |
| Committed Generator Maximum Capacity | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Maximum capacity!F8:I35` | Maximum capacity, Generator nameplate capacity — Committed projects (installed capacity, MW; commissioning date) |
| Committed Generator Summary | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Existing Gen Data Summary!B268:U297` | Existing Gen Data Summary, Generator Summary - Existing, Committed and Anticipated generators — Committed generators (records used to construct generator assets) |
| Committed Generators | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Existing Gen Data Summary!B268:K297` | Existing Gen Data Summary, Generator Summary - Existing, Committed and Anticipated generators — Committed generators, columns B:K (used to allocate installed solar and wind capacity) |
| Condensed Capacity Outlook | `Auxiliary/CapacityOutlook2024_Condensed.xlsx` — `CapacityOutlook!A1:G14356` | Scenario, Subregion, Technology, date, value. value=MW |
| Connection Cost Other Generation Regional | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Connection cost!B59:Q64` | Connection cost, Initial connection costs (\$/kW) — Other generation - regional connection costs derived from connection voltage1 (\$/kW) |
| Connection Cost Wind And Solar | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Connection cost!B7:I51` | Connection cost, Initial connection costs (\$/kW) — Connection Costs for Wind and Solar |
| Connection Costs Forecast Progressive Change Non REZ | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Connection Costs forecast!B143:AM145` | Connection Costs forecast, Progressive Change Scenario — Non-REZ connection costs |
| Connection Costs Forecast Progressive Change System Strength Services | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Connection Costs forecast!B135:AM139` | Connection Costs forecast, Progressive Change Scenario — System strength services cost options |
| Connection Costs Forecast Progressive Change Wind And Solar | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Connection Costs forecast!B82:AM126` | Connection Costs forecast, Progressive Change Scenario — Connection Costs for Wind and Solar |
| Connection Costs Forecast Step Change Green Energy Non REZ | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Connection Costs forecast!B71:AM73` | Connection Costs forecast, Step Change/ Green Energy Scenario — Non-REZ connection costs |
| Connection Costs Forecast Step Change Green Energy System Strength Services | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Connection Costs forecast!B63:AM67` | Connection Costs forecast, Step Change/ Green Energy Scenario — System strength services cost options |
| Connection Costs Forecast Step Change Green Energy Wind And Solar | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Connection Costs forecast!B10:AM54` | Connection Costs forecast, Step Change/ Green Energy Scenario — Connection Costs for Wind and Solar |
| Costs Summary Pem Build Cost Selection | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Costs Summary - PEM!B58:C59` | Costs Summary - PEM, Hydrogen technology build costs, after application of locational cost factors (\$/kW) — technology and scenario drop-down selection |
| Costs Summary Pem Build Costs By Location | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Costs Summary - PEM!B61:AL73` | Costs Summary - PEM, Hydrogen technology build costs, after application of locational cost factors (\$/kW) — build costs by location for the saved drop-down selection (B59:C59) |
| Costs Summary Pem Fixed Opex | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Costs Summary - PEM!B79:AL91` | Costs Summary - PEM, Hydrogen technology Fixed OPEX, after application of locational cost factors (\$/kW/year) — for the saved drop-down selection (B59:C59) |
| Costs Summary Pem Locational Cost Factors | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Costs Summary - PEM!B9:F24` | Costs Summary - PEM, Locational cost factors |
| Costs Summary Pem Technology Cost Breakdown Ratios | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Costs Summary - PEM!B36:F37` | Costs Summary - PEM, Technology cost breakdown ratios |
| Costs Summary Pem Technology Specific Locational Cost Factors | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Costs Summary - PEM!B44:C50` | Costs Summary - PEM, Technology-specific locational cost factors |
| Costs Summary Pem Variable Opex | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Costs Summary - PEM!B98:Q100` | Costs Summary - PEM, Hydrogen technology Variable OPEX, after application of locational cost factors (workbook unit conflict: caption B96 states \$/MWh sent out; column header C98 states \$/kW/year) |
| DSP Green Energy Exports Nsw Summer | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `DSP!B10:AG15` | DSP, Demand Side Participation (MW) — Green Energy Exports, New South Wales, Summer (columns are financial years) |
| DSP Green Energy Exports Nsw Winter | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `DSP!B20:AG25` | DSP, Demand Side Participation (MW) — Green Energy Exports, New South Wales, Winter (columns are calendar years) |
| DSP Green Energy Exports Qld Summer | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `DSP!B30:AG35` | DSP, Demand Side Participation (MW) — Green Energy Exports, Queensland, Summer (columns are financial years) |
| DSP Green Energy Exports Qld Winter | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `DSP!B39:AG44` | DSP, Demand Side Participation (MW) — Green Energy Exports, Queensland, Winter (columns are calendar years) |
| DSP Green Energy Exports Sa Summer | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `DSP!B49:AG54` | DSP, Demand Side Participation (MW) — Green Energy Exports, South Australia, Summer (columns are financial years) |
| DSP Green Energy Exports Sa Winter | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `DSP!B58:AG63` | DSP, Demand Side Participation (MW) — Green Energy Exports, South Australia, Winter (columns are calendar years) |
| DSP Green Energy Exports Tas Summer | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `DSP!B68:AG73` | DSP, Demand Side Participation (MW) — Green Energy Exports, Tasmania, Summer (columns are financial years) |
| DSP Green Energy Exports Tas Winter | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `DSP!B77:AG82` | DSP, Demand Side Participation (MW) — Green Energy Exports, Tasmania, Winter (columns are calendar years) |
| DSP Green Energy Exports Vic Summer | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `DSP!B87:AG92` | DSP, Demand Side Participation (MW) — Green Energy Exports, Victoria, Summer (columns are financial years) |
| DSP Green Energy Exports Vic Winter | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `DSP!B96:AG101` | DSP, Demand Side Participation (MW) — Green Energy Exports, Victoria, Winter (columns are calendar years) |
| DSP Progressive Change Nsw Summer | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `DSP!B108:AG113` | DSP, Demand Side Participation (MW) — Progressive Change, New South Wales, Summer (columns are financial years) |
| DSP Progressive Change Nsw Winter | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `DSP!B118:AG123` | DSP, Demand Side Participation (MW) — Progressive Change, New South Wales, Winter (columns are calendar years) |
| DSP Progressive Change Qld Summer | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `DSP!B128:AG133` | DSP, Demand Side Participation (MW) — Progressive Change, Queensland, Summer (columns are financial years) |
| DSP Progressive Change Qld Winter | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `DSP!B137:AG142` | DSP, Demand Side Participation (MW) — Progressive Change, Queensland, Winter (columns are calendar years) |
| DSP Progressive Change Sa Summer | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `DSP!B147:AG152` | DSP, Demand Side Participation (MW) — Progressive Change, South Australia, Summer (columns are financial years) |
| DSP Progressive Change Sa Winter | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `DSP!B156:AG161` | DSP, Demand Side Participation (MW) — Progressive Change, South Australia, Winter (columns are calendar years) |
| DSP Progressive Change Tas Summer | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `DSP!B166:AG171` | DSP, Demand Side Participation (MW) — Progressive Change, Tasmania, Summer (columns are financial years) |
| DSP Progressive Change Tas Winter | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `DSP!B175:AG180` | DSP, Demand Side Participation (MW) — Progressive Change, Tasmania, Winter (columns are calendar years) |
| DSP Progressive Change Vic Summer | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `DSP!B185:AG190` | DSP, Demand Side Participation (MW) — Progressive Change, Victoria, Summer (columns are financial years) |
| DSP Progressive Change Vic Winter | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `DSP!B194:AG199` | DSP, Demand Side Participation (MW) — Progressive Change, Victoria, Winter (columns are calendar years) |
| DSP Step Change Nsw Summer | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `DSP!B206:AG211` | DSP, Demand Side Participation (MW) — Step Change, New South Wales, Summer (columns are financial years) |
| DSP Step Change Nsw Winter | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `DSP!B216:AG221` | DSP, Demand Side Participation (MW) — Step Change, New South Wales, Winter (columns are calendar years) |
| DSP Step Change Qld Summer | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `DSP!B226:AG231` | DSP, Demand Side Participation (MW) — Step Change, Queensland, Summer (columns are financial years) |
| DSP Step Change Qld Winter | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `DSP!B235:AG240` | DSP, Demand Side Participation (MW) — Step Change, Queensland, Winter (columns are calendar years) |
| DSP Step Change Sa Summer | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `DSP!B245:AG250` | DSP, Demand Side Participation (MW) — Step Change, South Australia, Summer (columns are financial years) |
| DSP Step Change Sa Winter | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `DSP!B254:AG259` | DSP, Demand Side Participation (MW) — Step Change, South Australia, Winter (columns are calendar years) |
| DSP Step Change Tas Summer | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `DSP!B264:AG269` | DSP, Demand Side Participation (MW) — Step Change, Tasmania, Summer (columns are financial years) |
| DSP Step Change Tas Winter | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `DSP!B273:AG278` | DSP, Demand Side Participation (MW) — Step Change, Tasmania, Winter (columns are calendar years) |
| DSP Step Change Vic Summer | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `DSP!B283:AG288` | DSP, Demand Side Participation (MW) — Step Change, Victoria, Summer (columns are financial years) |
| DSP Step Change Vic Winter | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `DSP!B292:AG297` | DSP, Demand Side Participation (MW) — Step Change, Victoria, Winter (columns are calendar years) |
| Economic Growth Forecasts Consultant Forecast Mapping | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Economic Growth Forecasts!B8:E9` | Economic Growth Forecasts, Consultant forecast mapping |
| Economic Growth Forecasts Gross State Product Green Energy Exports | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Economic Growth Forecasts!B30:AG35` | Economic Growth Forecasts, Gross State Product (\$ millions, real 2022-23) — Green Energy Exports |
| Economic Growth Forecasts Gross State Product Progressive Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Economic Growth Forecasts!B14:AG19` | Economic Growth Forecasts, Gross State Product (\$ millions, real 2022-23) — Progressive Change |
| Economic Growth Forecasts Gross State Product Step Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Economic Growth Forecasts!B22:AG27` | Economic Growth Forecasts, Gross State Product (\$ millions, real 2022-23) — Step Change |
| Economic Growth Forecasts Household Disposable Income Green Energy Exports | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Economic Growth Forecasts!B56:AG61` | Economic Growth Forecasts, Household Disposable Income (\$ millions, real 2022-23) — Green Energy Exports |
| Economic Growth Forecasts Household Disposable Income Progressive Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Economic Growth Forecasts!B40:AG45` | Economic Growth Forecasts, Household Disposable Income (\$ millions, real 2022-23) — Progressive Change |
| Economic Growth Forecasts Household Disposable Income Step Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Economic Growth Forecasts!B48:AG53` | Economic Growth Forecasts, Household Disposable Income (\$ millions, real 2022-23) — Step Change |
| Electrification Alternatives Sensitivity | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Electrification!B37:AG42` | Electrification, Electrification (TWh) — Electrification Alternatives (Sensitivity) |
| Electrification Consultant Forecast Mapping | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Electrification!B9:F10` | Electrification, Consultant forecast mapping |
| Electrification Green Energy Exports | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Electrification!B29:AG34` | Electrification, Electrification (TWh) — Green Energy Exports |
| Electrification Progressive Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Electrification!B13:AG18` | Electrification, Electrification (TWh) — Progressive Change |
| Electrification Step Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Electrification!B21:AG26` | Electrification, Electrification (TWh) — Step Change |
| Embedded Energy Storages Battery Power Green Energy Exports | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Embedded energy storages!B32:AH37` | Embedded energy storages, Battery power (MW) of Embedded battery installations by NEM region — Green Energy Exports |
| Embedded Energy Storages Battery Power Progressive Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Embedded energy storages!B16:AH21` | Embedded energy storages, Battery power (MW) of Embedded battery installations by NEM region — Progressive Change |
| Embedded Energy Storages Battery Power Step Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Embedded energy storages!B24:AH29` | Embedded energy storages, Battery power (MW) of Embedded battery installations by NEM region — Step Change |
| Embedded Energy Storages Consultant Forecast Mapping | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Embedded energy storages!B6:E7` | Embedded energy storages, Consultant forecast mapping |
| Embedded Energy Storages Storage Capacity Green Energy Exports | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Embedded energy storages!B61:AH66` | Embedded energy storages, Storage capacity (degraded MWh) of Embedded battery installations by NEM region — Green Energy Exports |
| Embedded Energy Storages Storage Capacity Progressive Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Embedded energy storages!B45:AH50` | Embedded energy storages, Storage capacity (degraded MWh) of Embedded battery installations by NEM region — Progressive Change |
| Embedded Energy Storages Storage Capacity Step Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Embedded energy storages!B53:AH58` | Embedded energy storages, Storage capacity (degraded MWh) of Embedded battery installations by NEM region — Step Change |
| Emissions Intensity New Entrant Emissions Intensity | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Emissions intensity!F7:G26` | Emissions intensity, new entrant emissions intensity |
| Energy Efficiency Business Green Energy Exports | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Energy Efficiency!B63:AG68` | Energy Efficiency, Business Energy Efficiency (GWh) — Green Energy Exports |
| Energy Efficiency Business Progressive Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Energy Efficiency!B47:AG52` | Energy Efficiency, Business Energy Efficiency (GWh) — Progressive Change |
| Energy Efficiency Business Reduced Sensitivity | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Energy Efficiency!B71:AG76` | Energy Efficiency, Business Energy Efficiency (GWh) — Reduced Energy Efficiency (Sensitivity) |
| Energy Efficiency Business Step Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Energy Efficiency!B55:AG60` | Energy Efficiency, Business Energy Efficiency (GWh) — Step Change |
| Energy Efficiency Consultant Forecast Mapping | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Energy Efficiency!B7:F8` | Energy Efficiency, Consultant forecast mapping |
| Energy Efficiency Residential Green Energy Exports | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Energy Efficiency!B29:AG34` | Energy Efficiency, Residential Energy Efficiency (GWh) — Green Energy Exports |
| Energy Efficiency Residential Progressive Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Energy Efficiency!B13:AG18` | Energy Efficiency, Residential Energy Efficiency (GWh) — Progressive Change |
| Energy Efficiency Residential Reduced Sensitivity | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Energy Efficiency!B37:AG42` | Energy Efficiency, Residential Energy Efficiency (GWh) — Reduced Energy Efficiency (Sensitivity) |
| Energy Efficiency Residential Step Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Energy Efficiency!B21:AG26` | Energy Efficiency, Residential Energy Efficiency (GWh) — Step Change |
| Energy Policy Targets Cis Clean Dispatchable Minimum Storage Capacity | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Energy Policy Targets!B76:H77` | Energy Policy Targets, Capacity Investment Scheme - Clean dispatchable capacity target — Trajectory of minimum storage capacity target |
| Energy Policy Targets Cis Renewable Minimum Capacity | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Energy Policy Targets!B57:H58` | Energy Policy Targets, Capacity Investment Scheme - Renewable capacity target — Trajectory of minimum renewable capacity target |
| Energy Policy Targets Nsw Eir Minimum Storage Capacity | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Energy Policy Targets!B109:I110` | Energy Policy Targets, New South Wales Electricity Infrastructure Roadmap — Trajectory of minimum storage capacity target |
| Energy Policy Targets Nsw Eir Minimum Vre Generation | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Energy Policy Targets!B98:I99` | Energy Policy Targets, New South Wales Electricity Infrastructure Roadmap — Trajectory of minimum VRE generation |
| Energy Policy Targets Powering Australia Plan 2030 Target | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Energy Policy Targets!B22:C23` | Energy Policy Targets, Powering Australia Plan 2030 target |
| Energy Policy Targets Powering Australia Plan Minimum Vre Share | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Energy Policy Targets!B35:E38` | Energy Policy Targets, Powering Australia Plan 2030 target — Trajectory of minimum VRE share of generation to 2029-30 (notes table: labels in B39:E39 align by column with the financial years in B35:E35) |
| Energy Policy Targets Qret | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Energy Policy Targets!B141:C144` | Energy Policy Targets, Queensland — Updated Queensland Renewable Energy Target (QRET) |
| Energy Policy Targets Qret Minimum Vre Share | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Energy Policy Targets!B154:O155` | Energy Policy Targets, Updated Queensland Renewable Energy Target (QRET) — Trajectory of minimum VRE share of generation (notes table: labels in B156:O156 align by column with the financial years in B154:O154) |
| Energy Policy Targets Tret Renewable Constraint | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Energy Policy Targets!B184:T185` | Energy Policy Targets, Tasmania Renewable Energy Target (TRET) — Generation target (GWh) trajectory for the renewable constraint (notes table: labels in B186:T186 align by column with the financial years in B184:T184) |
| Energy Policy Targets Tret Renewable Generation | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Energy Policy Targets!B174:C176` | Energy Policy Targets, Tasmania Renewable Energy Target (TRET) — GWh of renewable generation |
| Energy Policy Targets Victorian Energy Storage Target | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Energy Policy Targets!B227:C229` | Energy Policy Targets, Victorian Energy Storage Target |
| Energy Policy Targets Victorian Energy Storage Target Storage Constraint | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Energy Policy Targets!B237:M238` | Energy Policy Targets, Victorian Energy Storage Target — Storage target (MW) trajectory for the storage constraint (notes table: labels in B239:M239 align by column with the financial years in B237:M237) |
| Energy Policy Targets Victorian Offshore Wind Target | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Energy Policy Targets!B246:C249` | Energy Policy Targets, Victorian Offshore Wind Target |
| Energy Policy Targets Victorian Offshore Wind Target Offshore Wind Constraint | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Energy Policy Targets!B257:R258` | Energy Policy Targets, Victorian Offshore Wind Target — Offshore Wind capacity target (MW) trajectory for the offshore wind constraint (notes table: labels in B259:R259 align by column with the financial years in B257:R257) |
| Energy Policy Targets Vret | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Energy Policy Targets!B198:C201` | Energy Policy Targets, Updated Victorian Renewable Energy Target (VRET) |
| Energy Policy Targets Vret Minimum Vre Share | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Energy Policy Targets!B212:M213` | Energy Policy Targets, Updated Victorian Renewable Energy Target (VRET) — Trajectory of minimum VRE share of generation (notes table: labels in B214:M214 align by column with the financial years in B212:M212) |
| EV Subregional Demand Allocation | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Sub-regional demand allocation!B127:AG182` | Sub-regional demand allocation, Regional --> Sub-regional demand allocations — Aggregated BEV and PHEV (Energy, % of regional allocation) by subregion, scenario and financial year |
| EV V2G Battery Characteristics | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `EV V2G!B8:C9` | EV V2G, Distributed Energy Resources: Vehicle to Grid battery characteristics |
| EV V2G Consultant Forecast Mapping | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `EV V2G!B12:E13` | EV V2G, Consultant forecast mapping |
| EV V2G Vehicle To Grid | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `EV V2G!B18:F468` | EV V2G, Vehicle to grid (Capacity and depth) |
| Existing Gen Data Summary Existing Committed And Anticipated Batteries | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Existing Gen Data Summary!B322:U378` | Existing Gen Data Summary, Existing, Committed and Anticipated batteries |
| Existing Generator Maximum Capacity | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Maximum capacity!B8:D260` | Maximum capacity, Generator nameplate capacity — Existing generators (installed capacity, MW) |
| Existing Generator Reliability | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Generator Reliability Settings!B20:G28` | Generator Reliability Settings, Existing generators Outages (Outage rates for year 2023-24) (existing generator and battery outage rates, repair times and derating factors) |
| Existing Generator Summary | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Existing Gen Data Summary!B10:U264` | Existing Gen Data Summary, Generator Summary - Existing, Committed and Anticipated generators — Existing generators (records used to construct generator assets) |
| Existing Generators | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Existing Gen Data Summary!B10:K264` | Existing Gen Data Summary, Generator Summary - Existing, Committed and Anticipated generators — Existing generators, columns B:K (used to allocate installed solar and wind capacity) |
| Financial Parameters Discount Rate | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Financial parameters!B7:E9` | Financial parameters, Discount rate |
| Financial Parameters Value Of Customer Reliability | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Financial parameters!B16:G17` | Financial parameters, Value of customer reliability (VCR) |
| Fixed Opex Existing Committed Anticipated And Additional Generators | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Fixed OPEX!B6:D77` | Fixed OPEX, existing, committed, anticipated, and additional generators (\$/kW/year, real 2023 dollars) |
| Fixed Opex New Entrant Fixed Opex | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Fixed OPEX!F6:U26` | Fixed OPEX, new entrant technologies after applying locational cost factors (\$/kW sent out/year, real 2023 dollars) |
| Flow Path Augmentation Options | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Flow Path Augmentation options!B11:N94` | Flow Path Augmentation options, Flow path augmentation options (forward/reverse capability increments, MW; indicative cost estimates, \$2023 million; lead times) |
| Flow Path Costs Forecast Progressive Change Actionable Isp Projects | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Flow Path costs forecast!B183:AJ187` | Flow Path costs forecast, Progressive Change — Actionable ISP projects (real 2023 dollars) |
| Flow Path Costs Forecast Progressive Change Cnsw Nnsw | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Flow Path costs forecast!B124:AJ129` | Flow Path costs forecast, Progressive Change — Central NSW to Northern NSW (real 2023 dollars) |
| Flow Path Costs Forecast Progressive Change Cnsw Snw | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Flow Path costs forecast!B132:AJ142` | Flow Path costs forecast, Progressive Change — Central NSW (CNSW) to Sydney, Newcastle and Wollongong (SNW) (real 2023 dollars) |
| Flow Path Costs Forecast Progressive Change Cq Gg | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Flow Path costs forecast!B104:AJ105` | Flow Path costs forecast, Progressive Change — Central Queensland (CQ) to Gladstone Grid (GG) (real 2023 dollars) |
| Flow Path Costs Forecast Progressive Change Cq Nq | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Flow Path costs forecast!B99:AJ101` | Flow Path costs forecast, Progressive Change — Central Queensland (CQ) to North Queensland (NQ) (real 2023 dollars) |
| Flow Path Costs Forecast Progressive Change Nnsw Sq | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Flow Path costs forecast!B116:AJ121` | Flow Path costs forecast, Progressive Change — Northern NSW (NNSW) to Southern Queensland (SQ) (real 2023 dollars) |
| Flow Path Costs Forecast Progressive Change Preparatory Activities | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Flow Path costs forecast!B171:AJ179` | Flow Path costs forecast, Progressive Change — Preparatory activities (real 2023 dollars) |
| Flow Path Costs Forecast Progressive Change Sesa Csa | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Flow Path costs forecast!B166:AJ167` | Flow Path costs forecast, Progressive Change — South East South Australia to Central South Australia (real 2023 dollars) |
| Flow Path Costs Forecast Progressive Change Snsw Cnsw | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Flow Path costs forecast!B145:AJ149` | Flow Path costs forecast, Progressive Change — Southern NSW to Central NSW (real 2023 dollars) |
| Flow Path Costs Forecast Progressive Change Sq Cq | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Flow Path costs forecast!B108:AJ113` | Flow Path costs forecast, Progressive Change — Southern Queensland (SQ) to Central Queensland (CQ) (real 2023 dollars) |
| Flow Path Costs Forecast Progressive Change Tas Vic | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Flow Path costs forecast!B156:AJ158` | Flow Path costs forecast, Progressive Change — Tasmania to Victoria (real 2023 dollars) |
| Flow Path Costs Forecast Progressive Change Vic Sesa | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Flow Path costs forecast!B161:AJ163` | Flow Path costs forecast, Progressive Change — Victoria to South East South Australia (real 2023 dollars) |
| Flow Path Costs Forecast Progressive Change Vic Snsw | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Flow Path costs forecast!B152:AJ153` | Flow Path costs forecast, Progressive Change — Victoria to Southern NSW (real 2023 dollars) |
| Flow Path Costs Forecast Step Change Green Energy Exports Actionable Isp Projects | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Flow Path costs forecast!B91:AJ95` | Flow Path costs forecast, Step Change and Green Energy Exports — Actionable ISP projects (real 2023 dollars) |
| Flow Path Costs Forecast Step Change Green Energy Exports Cnsw Nnsw | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Flow Path costs forecast!B34:AJ39` | Flow Path costs forecast, Step Change and Green Energy Exports — Central NSW to Northern NSW (real 2023 dollars) |
| Flow Path Costs Forecast Step Change Green Energy Exports Cnsw Snw | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Flow Path costs forecast!B42:AJ51` | Flow Path costs forecast, Step Change and Green Energy Exports — Central NSW (CNSW) to Sydney, Newcastle and Wollongong (SNW) (real 2023 dollars) |
| Flow Path Costs Forecast Step Change Green Energy Exports Cq Gg | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Flow Path costs forecast!B14:AJ15` | Flow Path costs forecast, Step Change and Green Energy Exports — Central Queensland (CQ) to Gladstone Grid (GG) (real 2023 dollars) |
| Flow Path Costs Forecast Step Change Green Energy Exports Cq Nq | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Flow Path costs forecast!B9:AJ11` | Flow Path costs forecast, Step Change and Green Energy Exports — Central Queensland (CQ) to North Queensland (NQ) (real 2023 dollars) |
| Flow Path Costs Forecast Step Change Green Energy Exports Nnsw Sq | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Flow Path costs forecast!B26:AJ31` | Flow Path costs forecast, Step Change and Green Energy Exports — Northern NSW (NNSW) to Southern Queensland (SQ) (real 2023 dollars) |
| Flow Path Costs Forecast Step Change Green Energy Exports Preparatory Activities | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Flow Path costs forecast!B80:AJ88` | Flow Path costs forecast, Step Change and Green Energy Exports — Preparatory activities (real 2023 dollars) |
| Flow Path Costs Forecast Step Change Green Energy Exports Sesa Csa | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Flow Path costs forecast!B75:AJ76` | Flow Path costs forecast, Step Change and Green Energy Exports — South East South Australia to Central South Australia (real 2023 dollars) |
| Flow Path Costs Forecast Step Change Green Energy Exports Snsw Cnsw | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Flow Path costs forecast!B54:AJ58` | Flow Path costs forecast, Step Change and Green Energy Exports — Southern NSW to Central NSW (real 2023 dollars) |
| Flow Path Costs Forecast Step Change Green Energy Exports Sq Cq | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Flow Path costs forecast!B18:AJ23` | Flow Path costs forecast, Step Change and Green Energy Exports — Southern Queensland (SQ) to Central Queensland (CQ) (real 2023 dollars) |
| Flow Path Costs Forecast Step Change Green Energy Exports Tas Vic | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Flow Path costs forecast!B65:AJ67` | Flow Path costs forecast, Step Change and Green Energy Exports — Tasmania to Victoria (real 2023 dollars) |
| Flow Path Costs Forecast Step Change Green Energy Exports Vic Sesa | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Flow Path costs forecast!B70:AJ72` | Flow Path costs forecast, Step Change and Green Energy Exports — Victoria to South East South Australia (real 2023 dollars) |
| Flow Path Costs Forecast Step Change Green Energy Exports Vic Snsw | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Flow Path costs forecast!B61:AJ62` | Flow Path costs forecast, Step Change and Green Energy Exports — Victoria to Southern NSW (real 2023 dollars) |
| Fuel Cell EVs Green Energy Exports | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Fuel cell EVs!B28:AH33` | Fuel cell EVs, FCEV (Uptake, Number of vehicles) — Green Energy Exports |
| Fuel Cell EVs Mapping | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Fuel cell EVs!B6:E7` | Fuel cell EVs, consultant forecast mapping |
| Fuel Cell EVs Progressive Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Fuel cell EVs!B12:AH17` | Fuel cell EVs, FCEV (Uptake, Number of vehicles) — Progressive Change |
| Fuel Cell EVs Step Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Fuel cell EVs!B20:AH25` | Fuel cell EVs, FCEV (Uptake, Number of vehicles) — Step Change |
| Fuel Price Summary Additional Projects | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Fuel Price Summary!B375:AL388` | Fuel Price Summary, Fuel Price (\$/GJ) — Additional projects |
| Fuel Price Summary Anticipated Projects | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Fuel Price Summary!B298:AL314` | Fuel Price Summary, Fuel Price (\$/GJ) — Anticipated projects |
| Fuel Price Summary Committed Generators | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Fuel Price Summary!B268:AL295` | Fuel Price Summary, Fuel Price (\$/GJ) — Committed generators |
| Fuel Price Summary Consultant Mapping | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Fuel Price Summary!I7:Q10` | Fuel Price Summary, consultant scenario mapping |
| Fuel Price Summary Existing Committed And Anticipated Batteries | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Fuel Price Summary!B318:AL372` | Fuel Price Summary, Fuel Price (\$/GJ) — Existing, Committed and Anticipated batteries |
| Fuel Price Summary Existing Generators | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Fuel Price Summary!B13:AL265` | Fuel Price Summary, Fuel Price (\$/GJ) — Existing generators |
| Fuel Price Summary New Entrant | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Fuel Price Summary!B392:AL680` | Fuel Price Summary, Fuel Price (\$/GJ) — New Entrant |
| Fuel Price Summary Selected Scenarios | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Fuel Price Summary!B7:C10` | Fuel Price Summary, selected fuel-price scenarios |
| Gas Liquid Fuel H2 Price Biomethane Price | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Gas, Liquid fuel, H2 price!B224:AI228` | Gas, Liquid fuel, H2 price, Biomethane price (\$/GJ, real 2023 dollars) |
| Gas Liquid Fuel H2 Price Gas Powered Generation Green Energy Exports | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Gas, Liquid fuel, H2 price!B114:AI163` | Gas, Liquid fuel, H2 price, Gas powered generation fuel costs (\$/GJ, real July 2023 dollars) — Green Energy Exports |
| Gas Liquid Fuel H2 Price Gas Powered Generation Progressive Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Gas, Liquid fuel, H2 price!B62:AI111` | Gas, Liquid fuel, H2 price, Gas powered generation fuel costs (\$/GJ, real July 2023 dollars) — Progressive Change |
| Gas Liquid Fuel H2 Price Gas Powered Generation Step Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Gas, Liquid fuel, H2 price!B10:AI59` | Gas, Liquid fuel, H2 price, Gas powered generation fuel costs (\$/GJ, real July 2023 dollars) — Step Change |
| Gas Liquid Fuel H2 Price Hydrogen Price | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Gas, Liquid fuel, H2 price!B214:AI218` | Gas, Liquid fuel, H2 price, Hydrogen price (\$/GJ, real 2023 dollars) |
| Gas Liquid Fuel H2 Price Industrial Green Energy Exports | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Gas, Liquid fuel, H2 price!B189:AI195` | Gas, Liquid fuel, H2 price, Industrial fuel costs (\$/GJ, real July 2023 dollars) — Green Energy Exports |
| Gas Liquid Fuel H2 Price Industrial Progressive Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Gas, Liquid fuel, H2 price!B180:AI186` | Gas, Liquid fuel, H2 price, Industrial fuel costs (\$/GJ, real July 2023 dollars) — Progressive Change |
| Gas Liquid Fuel H2 Price Industrial Step Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Gas, Liquid fuel, H2 price!B171:AI177` | Gas, Liquid fuel, H2 price, Industrial fuel costs (\$/GJ, real July 2023 dollars) — Step Change |
| Gas Liquid Fuel H2 Price Liquid Fuel All Modelling Scenarios | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Gas, Liquid fuel, H2 price!B203:AI207` | Gas, Liquid fuel, H2 price, Liquid fuel price (\$/GJ, real 2023 dollars) — All modelling scenarios |
| Gas Liquid Fuel H2 Price Mapping | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Gas, Liquid fuel, H2 price!G4:L7` | Gas, Liquid fuel, H2 price, consultant scenario mapping |
| Generator Emissions Intensity | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Emissions intensity!B7:D73` | Emissions intensity, Existing, Committed, Anticipated, Additional generators (Scope 1 emissions intensity, kg/MWh as-generated) |
| Generator Maximum Ramp Rates | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Max Ramp Rates!B8:F72` | Max Ramp Rates, Maximum Ramp Rates (Time-Sequential Model) — Existing generators (maximum ramp up/down rates, MW/min) |
| Generator Minimum Up Down Times | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Min Up&Down Times!B8:E25` | Min Up&Down Times, Minimum Up and Down Times (Time-Sequential Model) — Existing generators (minimum up/down times, hours) |
| Generator Reliability Settings Existing Long Duration Outages | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Generator Reliability Settings!B10:D14` | Generator Reliability Settings, existing long-duration outages |
| Generator Reliability Settings Full Outage Rate Forecast | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Generator Reliability Settings!B51:L56` | Generator Reliability Settings, Outage rate projections — Existing generators Full Outage Rate Forecast (%) |
| Generator Reliability Settings Partial Outage Rate Forecast | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Generator Reliability Settings!B59:L64` | Generator Reliability Settings, Outage rate projections — Existing generators Partial Outage Rate Forecast (%) |
| Generator Retirements | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Retirement!B9:D460` | Retirement, Expected closure years (calendar year; generator units used in ISP 2024 modelling) |
| Gpg Emissions Reduction Biom Factor | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `GPG emissions reduction - BioM!B8:AH11` | GPG emissions reduction - BioM, Gas fired generation emissions reduction factor from biomethane |
| Gpg Min Stable Level New Entrant Minimum Stable Levels | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `GPG Min Stable Level!G9:H12` | GPG Min Stable Level, new entrant minimum stable levels (% of nameplate) |
| Gpg Minimum Stable Generation | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `GPG Min Stable Level!B9:E34` | GPG Min Stable Level, Minimum Stable Level (Time-Sequential Model) — Existing generators (minimum stable level, MW; existing CCGT and gas-fired steam turbine units) |
| H2 Gpg Emissions Reduction Kogan Gas | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `H2 GPG_emissions reduction !A8:AH11` | H2 GPG_emissions reduction, Gas fired generation emissions reduction factor from hydrogen — Kogan Gas |
| H2 Gpg Emissions Reduction Sa Hydrogen Turbine | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `H2 GPG_emissions reduction !A15:AH18` | H2 GPG_emissions reduction, Gas fired generation emissions reduction factor from hydrogen — SA Hydrogen Turbine |
| Heat Rates Existing Committed Anticipated And Additional Generators | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Heat rates!B8:D69` | Heat rates, existing, committed, anticipated, and additional generators |
| Heat Rates New Entrant Heat Rates | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Heat rates!F8:G14` | Heat rates, new entrant heat rates |
| Hydro Climate Factor Median North Queensland | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Hydro Climate Factor!B8:AH11` | Hydro Climate Factor, Median Projections — North Queensland |
| Hydro Climate Factor Median South Qld Nsw Vic | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Hydro Climate Factor!B13:AH16` | Hydro Climate Factor, Median Projections — South QLD, NSW, VIC |
| Hydro Climate Factor Median Tasmania | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Hydro Climate Factor!B18:AH21` | Hydro Climate Factor, Median Projections — Tasmania |
| Hydro Scheme Inflows | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Hydro Scheme Inflows!B34:N47` | Reference Year (FYE), Jul, Aug, Sep, Oct, Nov, Dec, Jan, Feb, Mar, Apr, May, Jun |
| Hydro Scheme Inflows Queensland And Victoria Schemes | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Hydro Scheme Inflows!B6:O11` | Hydro Scheme Inflows, Hydroelectric Storage Inflows (GWh) — Queensland and Victoria schemes |
| Hydro Scheme Inflows Tasmania | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Hydro Scheme Inflows!B69:O82` | Hydro Scheme Inflows, Hydroelectric Storage Inflows (GWh) — Tasmania |
| Hydrogen Demand Domestic Consultant Forecast Mapping | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Hydrogen demand - Domestic!B9:E10` | Hydrogen demand - Domestic, Total additional domestic hydrogen consumption per NEM ISP subregions, excluding for Green Steel (Mt of H2) — Consultant forecast mapping |
| Hydrogen Demand Domestic Electrification Alternatives Sensitivity | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Hydrogen demand - Domestic!B52:AI61` | Hydrogen demand - Domestic, Total additional domestic hydrogen consumption per NEM ISP subregions, excluding for Green Steel (Mt of H2) — Electrification Alternatives Sensitivity |
| Hydrogen Demand Domestic Green Energy Exports | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Hydrogen demand - Domestic!B39:AI48` | Hydrogen demand - Domestic, Total additional domestic hydrogen consumption per NEM ISP subregions, excluding for Green Steel (Mt of H2) — Green Energy Exports |
| Hydrogen Demand Domestic Progressive Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Hydrogen demand - Domestic!B13:AI22` | Hydrogen demand - Domestic, Total additional domestic hydrogen consumption per NEM ISP subregions, excluding for Green Steel (Mt of H2) — Progressive Change |
| Hydrogen Demand Domestic Step Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Hydrogen demand - Domestic!B26:AI35` | Hydrogen demand - Domestic, Total additional domestic hydrogen consumption per NEM ISP subregions, excluding for Green Steel (Mt of H2) — Step Change |
| Hydrogen Demand Export And Steel Consultant Forecast Mapping | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Hydrogen demand_Export&Steel!B8:E9` | Hydrogen demand_Export&Steel, Consultant forecast mapping |
| Hydrogen Demand Export And Steel Export Green Energy Exports | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Hydrogen demand_Export&Steel!B20:AH21` | Hydrogen demand_Export&Steel, Total hydrogen export from NEM electrolysers (Mt of H2) — Green Energy Exports |
| Hydrogen Demand Export And Steel Export Progressive Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Hydrogen demand_Export&Steel!B12:AH13` | Hydrogen demand_Export&Steel, Total hydrogen export from NEM electrolysers (Mt of H2) — Progressive Change |
| Hydrogen Demand Export And Steel Export Step Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Hydrogen demand_Export&Steel!B16:AH17` | Hydrogen demand_Export&Steel, Total hydrogen export from NEM electrolysers (Mt of H2) — Step Change |
| Hydrogen Demand Export And Steel Green Steel Electricity Green Energy Exports | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Hydrogen demand_Export&Steel!B36:AH37` | Hydrogen demand_Export&Steel, Electricity demand for green steel production (TWh) — Green Energy Exports |
| Hydrogen Demand Export And Steel Green Steel Hydrogen Green Energy Exports | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Hydrogen demand_Export&Steel!B27:AH28` | Hydrogen demand_Export&Steel, Additional hydrogen demand for green steel production (Mt of H2) — Green Energy Exports |
| Hydrogen Export Ports | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Hydrogen export ports!B9:C14` | Hydrogen export ports, Export Ports |
| Hydrogen Monthly Profiles Consultant Forecast Mapping | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Hydrogen monthly profiles!B8:E9` | Hydrogen monthly profiles, NEM monthly hydrogen consumption profiles — Consultant forecast mapping |
| Hydrogen Monthly Profiles Green Energy Exports | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Hydrogen monthly profiles!B44:AH56` | Hydrogen monthly profiles, NEM monthly hydrogen consumption profiles — Green Energy Exports |
| Hydrogen Monthly Profiles Progressive Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Hydrogen monthly profiles!B12:AH24` | Hydrogen monthly profiles, NEM monthly hydrogen consumption profiles — Progressive Change |
| Hydrogen Monthly Profiles Step Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Hydrogen monthly profiles!B28:AH40` | Hydrogen monthly profiles, NEM monthly hydrogen consumption profiles — Step Change |
| Lead Time And Project Life | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Lead time and project life!B7:H26` | Lead time and project life, development, construction and total lead times, and economic and technical lives by technology (years) |
| Locational Cost Factors | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Locational Cost Factors!B11:G26` | Locational Cost Factors, Locational cost factors |
| Locational Cost Factors Technology Cost Breakdown Ratios | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Locational Cost Factors!B33:F48` | Locational Cost Factors, Technology cost breakdown ratios |
| Locational Cost Factors Technology Specific | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Locational Cost Factors!B55:U82` | Locational Cost Factors, Technology-specific locational cost factors |
| Maintenance Existing Generator Maintenance | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Maintenance!B7:D19` | Maintenance, Maintenance rate (% of year out of service) and equivalent average planned-outage days per year — Existing generators |
| Maintenance New Entrant Maintenance | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Maintenance!G7:I26` | Maintenance, Maintenance rate (% of year out of service) and equivalent average planned-outage days per year — New entrant technologies |
| Marginal Loss Factors Additional Projects | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Marginal Loss Factors!U8:X21` | Marginal Loss Factors, additional projects |
| Marginal Loss Factors Anticipated Projects | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Marginal Loss Factors!M8:O24` | Marginal Loss Factors, anticipated projects |
| Marginal Loss Factors Batteries | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Marginal Loss Factors!Q8:S62` | Marginal Loss Factors, batteries |
| Marginal Loss Factors Committed Projects | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Marginal Loss Factors!E8:G35` | Marginal Loss Factors, committed projects |
| Marginal Loss Factors Existing Generators | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Marginal Loss Factors!B8:C260` | Marginal Loss Factors, existing generators |
| Marginal Loss Factors Generic New Entrants | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Marginal Loss Factors!I8:K103` | Marginal Loss Factors, generic new entrants |
| Max Ramp Rates New Entrant Maximum Ramp Rates | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Max Ramp Rates!H8:J14` | Max Ramp Rates, new entrant maximum ramp rates |
| Maximum Capacity Additional | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Maximum capacity!W8:AB21` | Maximum capacity, Generator nameplate capacity — Additional projects |
| Maximum Capacity New Technologies | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Maximum capacity!AD8:AG27` | Maximum capacity, Generator nameplate capacity — New generation technologies |
| Min Up Down Times New Entrant Minimum Up And Down Times | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Min Up&Down Times!G8:H12` | Min Up&Down Times, new entrant minimum up and down times in hours |
| Network Capability | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Network Capability!B6:H21` | Network Capability, Flow Path Transfer Capability (MW) (forward and reverse peak, summer-typical and winter-reference transfer capabilities for ISP flow paths) |
| Network Capability Basslink Static Daily Energy Throughput Limit | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Network Capability!B111:C123` | Network Capability, Basslink Static Daily Energy Throughput Limit |
| Network Capability Committed And Anticipated Project Timing | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Network Capability!B129:C141` | Project, Service date |
| Network Capability Common Reference Temperature And Summer Typical Temperature | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Network Capability!B77:E82` | Network Capability, Common reference temperature and summer typical temperature |
| Network Capability Interconnector Transfer Capability | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Network Capability!B39:J46` | Network Capability, Interconnector Transfer Capability (MW) |
| Network Capability Notional Transfer Capability Uplift | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Network Capability!B59:H65` | Flow path, Project EnergyConnect forward (MW), Project EnergyConnect reverse (MW), WSB, SIPS and minor network augmentation forward (MW), WSB, SIPS and minor network augmentation reverse (MW), Minor network augmentation forward (MW), Minor network augmentation reverse (MW) |
| Network Capability Vic Sa Murraylink | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Network Capability!B89:D104` | Network Capability, Transfer Capability - Dynamic - Temperature dependent — VIC – SA (Murraylink) (Note 1) |
| Network Losses Committed Anticipated Projects | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Network losses!B27:I31` | Network losses, committed anticipated projects |
| Network Losses Development Options | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Network losses!B38:I105` | Network losses, development options |
| Network Losses Existing Flow Paths | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Network losses!B7:I20` | Network losses, existing flow paths |
| Network Representation Regional Reference Nodes | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Network representation!B53:D58` | Network representation, regional reference nodes |
| Network Representation Regional Topology Representation | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Network representation!B39:D49` | Network representation, regional topology representation |
| Network Representation Sub Regional Flow Path Representation | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Network representation!B3:C17` | Network representation, sub-regional flow-path representation |
| Network Representation Sub Regional Load And Generation Representation | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Network representation!B63:D75` | Network representation, sub-regional load and generation representation |
| Network Representation Sub Regional Reference Nodes | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Network representation!B21:D33` | Network representation, sub-regional reference nodes |
| New Entrant Data Summary Generators | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `New Entrant Data Summary!B9:X299` | New Entrant Data Summary, New entrant generators |
| New Generator Reliability | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Generator Reliability Settings!I20:N40` | Generator Reliability Settings, New entrant technologies (new entrant generator and storage outage rates, repair times and derating factors) |
| Non REZ Assumptions Candidates For Connection Of Vre Outside REZs | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Non-REZ Assumptions!B8:H11` | Non-REZ Assumptions, Candidates for connection of VRE outside REZs |
| Non REZ Assumptions Connection Costs For Wind And Solar Outside REZs | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Non-REZ Assumptions!B15:I17` | Non-REZ Assumptions, Connection Costs for Wind and Solar outside REZs |
| Other Hydrogen Assumptions Ammonia Conversion Electricity Adjustment | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Other hydrogen assumptions!B15:AH16` | Other hydrogen assumptions, electricity consumption rate adjustments to include conversion to ammonia (kWh/kg H2) |
| Other Hydrogen Assumptions Electrolyser Baseload By Application | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Other hydrogen assumptions!B21:C23` | Other hydrogen assumptions, electrolysers baseload (%) by domestic and export applications |
| Other Hydrogen Assumptions Electrolyser Electricity Consumption Rate | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Other hydrogen assumptions!B10:AH11` | Other hydrogen assumptions, electrolysers electricity consumption rate (kWh/kg H2) |
| Other Hydrogen Assumptions Hydrogen Heat Content | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Other hydrogen assumptions!B5:C6` | Other hydrogen assumptions, hydrogen heat content |
| Other Hydrogen Assumptions Pem Electrolyser Technical Parameters | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Other hydrogen assumptions!B27:H28` | Other hydrogen assumptions, PEM Electrolyser technical parameters |
| Power System Constraints All Scenarios Except Green Energy Exports | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Power System Constraints!B7:G20` | Power System Constraints, Synchronous Generating Units — Synchronous unit commitment requirement, all scenarios except Green Energy Exports |
| Power System Constraints Green Energy Exports | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Power System Constraints!B23:G36` | Power System Constraints, Synchronous Generating Units — Synchronous unit commitment requirement, Green Energy Exports |
| Pumped Storage Properties | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Storage properties!B22:K26` | Storage properties, Pumped hydro properties (operating-property assumptions) |
| PVnsg Capacity Green Energy Exports | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `PVNSG!B30:AG35` | PVNSG, Capacity (MW) — Green Energy Exports |
| PVnsg Capacity Progressive Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `PVNSG!B14:AG19` | PVNSG, Capacity (MW) — Progressive Change |
| PVnsg Capacity Step Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `PVNSG!B22:AG27` | PVNSG, Capacity (MW) — Step Change |
| PVnsg Consultant Forecast Mapping | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `PVNSG!B7:E8` | PVNSG, consultant forecast mapping |
| PVnsg Energy Green Energy Exports | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `PVNSG!B57:AG62` | PVNSG, Energy (GWh) — Green Energy Exports |
| PVnsg Energy Progressive Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `PVNSG!B41:AG46` | PVNSG, Energy (GWh) — Progressive Change |
| PVnsg Energy Step Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `PVNSG!B49:AG54` | PVNSG, Energy (GWh) — Step Change |
| Regional Build Costs Summary Large Scale Renewables Build Costs | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Regional Build Costs Summary!B12:AM55` | Regional Build Costs Summary, Large-scale renewables — regional build costs (\$/kW, real 2023 dollars) for the saved drop-down selection (B10:C10) |
| Regional Build Costs Summary Large Scale Renewables Selection | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Regional Build Costs Summary!B9:C10` | Regional Build Costs Summary, Large-scale renewables — technology and scenario drop-down selection |
| Regional Build Costs Summary Thermal Generation And Storage Build Costs | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Regional Build Costs Summary!B63:AM75` | Regional Build Costs Summary, Thermal generation and storage — regional build costs (\$/kW, real 2023 dollars) for the saved drop-down selection (B61:C61) |
| Regional Build Costs Summary Thermal Generation And Storage Selection | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Regional Build Costs Summary!B60:C61` | Regional Build Costs Summary, Thermal generation and storage — technology and scenario drop-down selection |
| Renewable Energy Zones | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Renewable Energy Zones!B7:G50` | Renewable Energy Zones, Candidate Renewable Energy Zones (identifiers, names, NEM/NTNDP zones, ISP subregions and regional cost-zone mappings) |
| Reserves Initial Regional Reserve | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Reserves!B8:C13` | Reserves, Initial regional reserve |
| Retirement Costs | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Retirement!H9:I16` | Retirement, retirement costs |
| REZ Augmentations Options Nsw | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `REZ Augmentations Options!B37:M66` | REZ Augmentations Options, NSW |
| REZ Augmentations Options Qld | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `REZ Augmentations Options!B11:M34` | REZ Augmentations Options, QLD |
| REZ Augmentations Options Sa | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `REZ Augmentations Options!B69:M91` | REZ Augmentations Options, SA |
| REZ Augmentations Options Tas | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `REZ Augmentations Options!B93:M102` | REZ Augmentations Options, TAS |
| REZ Augmentations Options Vic | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `REZ Augmentations Options!B105:M126` | REZ Augmentations Options, VIC |
| REZ Costs Forecast Progressive Change Nsw | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `REZ Costs forecast!B167:AK196` | REZ Costs forecast, Progressive Change Scenario — NSW |
| REZ Costs Forecast Progressive Change Preparatory Activities | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `REZ Costs forecast!B263:AK273` | REZ Costs forecast, Progressive Change Scenario — Preparatory activities |
| REZ Costs Forecast Progressive Change Qld | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `REZ Costs forecast!B143:AK164` | REZ Costs forecast, Progressive Change Scenario — QLD |
| REZ Costs Forecast Progressive Change Sa | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `REZ Costs forecast!B199:AK221` | REZ Costs forecast, Progressive Change Scenario — SA |
| REZ Costs Forecast Progressive Change Tas | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `REZ Costs forecast!B224:AK234` | REZ Costs forecast, Progressive Change Scenario — TAS |
| REZ Costs Forecast Progressive Change Vic | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `REZ Costs forecast!B237:AK258` | REZ Costs forecast, Progressive Change Scenario — VIC |
| REZ Costs Forecast Step Change Green Energy Nsw | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `REZ Costs forecast!B33:AK62` | REZ Costs forecast, Step Change/ Green Energy Scenario — NSW |
| REZ Costs Forecast Step Change Green Energy Preparatory Activities | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `REZ Costs forecast!B129:AJ139` | REZ Costs forecast, Step Change/ Green Energy Scenario — Preparatory activities |
| REZ Costs Forecast Step Change Green Energy Qld | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `REZ Costs forecast!B9:AK30` | REZ Costs forecast, Step Change/ Green Energy Scenario — QLD |
| REZ Costs Forecast Step Change Green Energy Sa | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `REZ Costs forecast!B65:AK87` | REZ Costs forecast, Step Change/ Green Energy Scenario — SA |
| REZ Costs Forecast Step Change Green Energy Tas | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `REZ Costs forecast!B90:AK100` | REZ Costs forecast, Step Change/ Green Energy Scenario — TAS |
| REZ Costs Forecast Step Change Green Energy Vic | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `REZ Costs forecast!B103:AK124` | REZ Costs forecast, Step Change/ Green Energy Scenario — VIC |
| Rooftop PV Capacity Green Energy Exports | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Rooftop PV!B30:AG35` | Rooftop PV, Rooftop PV (Capacity, MW) — Green Energy Exports |
| Rooftop PV Capacity Progressive Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Rooftop PV!B14:AG19` | Rooftop PV, Rooftop PV (Capacity, MW) — Progressive Change |
| Rooftop PV Capacity Step Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Rooftop PV!B22:AG27` | Rooftop PV, Rooftop PV (Capacity, MW) — Step Change |
| Rooftop PV Consultant Forecast Mapping | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Rooftop PV!B7:E8` | Rooftop PV, consultant forecast mapping |
| Rooftop PV Energy Green Energy Exports | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Rooftop PV!B57:AG62` | Rooftop PV, Rooftop PV (Energy, GWh) — Green Energy Exports |
| Rooftop PV Energy Progressive Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Rooftop PV!B41:AG46` | Rooftop PV, Rooftop PV (Energy, GWh) — Progressive Change |
| Rooftop PV Energy Step Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Rooftop PV!B49:AG54` | Rooftop PV, Rooftop PV (Energy, GWh) — Step Change |
| Scenarios Scenario Definitions | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Scenarios!B5:E29` | Scenarios, scenario definitions |
| Seasonal Ratings Additional Projects | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Seasonal ratings!B612:AH626` | Seasonal ratings, Additional projects |
| Seasonal Ratings Anticipated Projects | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Seasonal ratings!B534:AH551` | Seasonal ratings, Anticipated projects |
| Seasonal Ratings Committed Generators | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Seasonal ratings!B495:AH531` | Seasonal ratings, Committed generators 1 |
| Seasonal Ratings Existing Committed And Anticipated Batteries | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Seasonal ratings!B554:AH609` | Seasonal ratings, Existing, Committed and Anticipated batteries |
| Seasonal Ratings Existing Generators | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Seasonal ratings!B41:AH492` | Seasonal ratings, Existing generators |
| Seasonal Ratings New Generation Technologies | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Seasonal ratings!B12:E31` | Seasonal ratings, New generation technologies |
| Sub Regional Demand Allocation Aggregated Energy Storages Green Energy Exports | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Sub-regional demand allocation!B338:AG353` | Sub-regional demand allocation, Aggregated embedded energy storages (small-scale batteries, % of regional allocation) — Green Energy Exports |
| Sub Regional Demand Allocation Aggregated Energy Storages Progressive Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Sub-regional demand allocation!B302:AG317` | Sub-regional demand allocation, Aggregated embedded energy storages (small-scale batteries, % of regional allocation) — Progressive Change |
| Sub Regional Demand Allocation Aggregated Energy Storages Step Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Sub-regional demand allocation!B320:AG335` | Sub-regional demand allocation, Aggregated embedded energy storages (small-scale batteries, % of regional allocation) — Step Change |
| Sub Regional Demand Allocation Embedded Energy Storages Green Energy Exports | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Sub-regional demand allocation!B281:AG296` | Sub-regional demand allocation, Embedded energy storages (small-scale batteries, % of regional allocation) — Green Energy Exports |
| Sub Regional Demand Allocation Embedded Energy Storages Progressive Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Sub-regional demand allocation!B245:AG260` | Sub-regional demand allocation, Embedded energy storages (small-scale batteries, % of regional allocation) — Progressive Change |
| Sub Regional Demand Allocation Embedded Energy Storages Step Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Sub-regional demand allocation!B263:AG278` | Sub-regional demand allocation, Embedded energy storages (small-scale batteries, % of regional allocation) — Step Change |
| Sub Regional Demand Allocation Fcev Green Energy Exports | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Sub-regional demand allocation!B224:AG239` | Sub-regional demand allocation, FCEV (Uptake, % of regional allocation) — Green Energy Exports |
| Sub Regional Demand Allocation Fcev Progressive Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Sub-regional demand allocation!B188:AG203` | Sub-regional demand allocation, FCEV (Uptake, % of regional allocation) — Progressive Change |
| Sub Regional Demand Allocation Fcev Step Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Sub-regional demand allocation!B206:AG221` | Sub-regional demand allocation, FCEV (Uptake, % of regional allocation) — Step Change |
| Sub Regional Demand Allocation PVnsg Green Energy Exports | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Sub-regional demand allocation!B110:AG125` | Sub-regional demand allocation, PVNSG (Capacity, % of regional allocation) — Green Energy Exports |
| Sub Regional Demand Allocation PVnsg Progressive Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Sub-regional demand allocation!B74:AG89` | Sub-regional demand allocation, PVNSG (Capacity, % of regional allocation) — Progressive Change |
| Sub Regional Demand Allocation PVnsg Step Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Sub-regional demand allocation!B92:AG107` | Sub-regional demand allocation, PVNSG (Capacity, % of regional allocation) — Step Change |
| Sub Regional Demand Allocation Rooftop PV Green Energy Exports | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Sub-regional demand allocation!B53:AG68` | Sub-regional demand allocation, Rooftop PV (Capacity, % of regional allocation) — Green Energy Exports |
| Sub Regional Demand Allocation Rooftop PV Progressive Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Sub-regional demand allocation!B17:AG32` | Sub-regional demand allocation, Rooftop PV (Capacity, % of regional allocation) — Progressive Change |
| Sub Regional Demand Allocation Rooftop PV Step Change | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Sub-regional demand allocation!B35:AG50` | Sub-regional demand allocation, Rooftop PV (Capacity, % of regional allocation) — Step Change |
| Summary Mapping | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Summary Mapping!B4:AG680` | Summary Mapping, generator, storage, and new-entrant mapping rows; each reader takes the rows and columns it uses |
| Transmission Reliability | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Transmission Reliability!B7:G11` | Transmission Reliability, Transmission outage rates (outage-rate and repair-time assumptions for four inter-regional lines in Reliability Forecast modelling) |
| Variable Opex Existing Committed Anticipated And Additional Generators | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Variable OPEX!B6:D77` | Variable OPEX, existing, committed, anticipated, and additional generators (\$/MWh sent out, real 2023 dollars) |
| Variable Opex New Entrant Variable Opex | `2024-isp-inputs-and-assumptions-workbook.xlsx` — `Variable OPEX!F6:U26` | Variable OPEX, new entrant technologies after applying locational cost factors (\$/MWh sent out, real 2023 dollars) |
| Vpp Capacity Outlook | `Auxiliary/StorageCapacityOutlook_2024_ISP.xlsx` — `{scenario}!A1:AG1769` | Scenario-specific coordinated CER storage capacity outlook. |
| Vpp Energy Outlook | `Auxiliary/StorageEnergyOutlook_2024_ISP.xlsx` — `{scenario}!A1:AG1769` | Scenario-specific coordinated CER storage energy outlook. |


## Electric-vehicle workbook

The 2023 IASR EV workbook contains vehicle numbers, charging shares, and weekday and weekend charging profiles.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
vehicle_rows = filter(row -> row.group == "Electric-vehicle workbook", source_rows)
reader_table(vehicle_rows)
````

```@raw html
</details>
```

| Source | File and selection | Fields and units, or description |
|:--|:--|:--|
| Bev Numbers | `2023-iasr-ev-workbook.xlsx` — `BEV_Numbers!B:AZ` | BEV numbers by scenario, state, vehicle type and year. |
| EV Bev Phev Charge Type | `2023-iasr-ev-workbook.xlsx` — `BEV_PHEV_Charge_Type (%)!B:BF` | BEV and PHEV charging-type shares by state, scenario, category and year. |
| EV Bev Phev Profile Weekday | `2023-iasr-ev-workbook.xlsx` — `BEV_PHEV_Profile_kW (Weekday)!B:AY` | Weekday BEV and PHEV charging profiles by state and vehicle type. |
| EV Bev Phev Profile Weekend | `2023-iasr-ev-workbook.xlsx` — `BEV_PHEV_Profile_kW (Weekend)!B:AY` | Weekend BEV and PHEV charging profiles by state and vehicle type. |
| Phev Numbers | `2023-iasr-ev-workbook.xlsx` — `PHEV_Numbers!B:AZ` | PHEV numbers by scenario, state, vehicle type and year. |


## Generation and storage outlook

Core outlook workbooks provide generation capacity, storage power, storage energy, and renewable-energy-zone capacity tables.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
outlook_rows = filter(row -> row.group == "Generation and storage outlook", source_rows)
reader_table(outlook_rows)
````

```@raw html
</details>
```

| Source | File and selection | Fields and units, or description |
|:--|:--|:--|
| Core Capacity Outlook | `Core/{core_workbook}` — `Capacity!A3:AG5000` | Scenario generation-capacity outlook from an AEMO 2024 ISP core workbook. |
| Core REZ Generation Capacity | `Core/{core_workbook}` — `REZ Generation Capacity!A3:AG5000` | Scenario REZ generation-capacity table from an AEMO 2024 ISP core workbook. |
| Core Storage Capacity Outlook | `Core/{core_workbook}` — `Storage Capacity!A3:AG5000` | Scenario storage-capacity outlook from an AEMO 2024 ISP core workbook. |
| Core Storage Energy Outlook | `Core/{core_workbook}` — `Storage Energy!A3:AG5000` | Scenario storage-energy outlook from an AEMO 2024 ISP core workbook. |
| Core Timings 1 | `Core/2024 ISP - Progressive Change - Core.xlsx` — `Timings!A1:F380` | Scenario, CDP, SensitivityName, Line, StartFYE, LineName |
| Core Timings 2 | `Core/2024 ISP - Step Change - Core.xlsx` — `Timings!A1:F403` | Scenario, CDP, SensitivityName, Line, StartFYE, LineName |
| Core Timings 3 | `Core/2024 ISP - Green Energy Exports - Core.xlsx` — `Timings!A1:F452` | Scenario, CDP, SensitivityName, Line, StartFYE, LineName |
| Thermal Core Dispatchable Built | `Core/{core_workbook}` — `Dispatchable Built!A3:AG5000` | Cumulative dispatchable capacity built in the 2024 Core development paths. |
| Thermal Core Dispatchable Retired | `Core/{core_workbook}` — `Dispatchable Retired!A3:AG5000` | Cumulative dispatchable capacity retired in the 2024 Core development paths. |


## Model and trace files

Scenario models and trace collections provide demand, hydro, load-subtractor, solar, timeslice, and wind time series ([2024 ISP PLEXOS Model Instructions, p. 7](../../../../../data/ISP24/pisp-reports/2024-isp-plexos-model-instructions.pdf#page=7)).
Each demand folder holds `*_OPSO_MODELLING_PVLITE.csv`, modelling demand before the embedded-PV reduction, and `*_PV_TOT.csv`, rooftop PV plus PVNSG.
Demand filenames carry `POE10` or `POE50`.
The traces cover reference years 2011 to 2023 and the rolling composite `RefYear4006`, which repeats a sequence of 14 historical weather years ([p. 5](../../../../../data/ISP24/pisp-reports/2024-isp-plexos-model-instructions.pdf#page=5)).

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
trace_rows = filter(row -> row.group == "Model and trace files", source_rows)
reader_table(trace_rows)
````

```@raw html
</details>
```

| Source | File and selection | Keys | Fields and units, or description |
|:--|:--|:--|:--|
| Distributed PV Demand Trace | `demand_{subregion}_{scenario}/{subregion}_RefYear_{reference_year}_{scenario_code}_POE{poe}_PV_TOT.csv` — `demand_{subregion}_{scenario}/{subregion}_RefYear_{reference_year}_{scenario_code}_POE{poe}_PV_TOT.csv` | Year, Month, Day | Year, Month, Day |
| Existing Solar Trace | `solar_{reference_year}/{generator_file}` — `solar_{reference_year}/{generator_file}` | Year, Month, Day | Year, Month, Day |
| Existing Wind Trace | `wind_{reference_year}/{generator_file}` — `wind_{reference_year}/{generator_file}` | Year, Month, Day | Year, Month, Day |
| Hydro Annual Energy Limit Trace | `2024 ISP {scenario}/Traces/hydro/{file_name}_{hydro_scenario}.csv` — `2024 ISP {scenario}/Traces/hydro/{file_name}_{hydro_scenario}.csv` | Year | Year |
| Hydro Natural Inflow Trace | `2024 ISP {scenario}/Traces/hydro/{file_name}_{hydro_scenario}.csv` — `2024 ISP {scenario}/Traces/hydro/{file_name}_{hydro_scenario}.csv` | Year, Month, Day | Year, Month, Day, Inflows |
| Operational Demand Trace | `demand_{subregion}_{scenario}/{subregion}_RefYear_{reference_year}_{scenario_code}_POE{poe}_OPSO_MODELLING_PVLITE.csv` — `demand_{subregion}_{scenario}/{subregion}_RefYear_{reference_year}_{scenario_code}_POE{poe}_OPSO_MODELLING_PVLITE.csv` | Year, Month, Day | Year, Month, Day |
| Reference Year Trace | `Traces/{technology}_{reference_year}/{trace_file}` — `Traces/{technology}_{reference_year}/{trace_file}` | Year, Month, Day | Year, Month, Day |
| REZ Solar Trace | `solar_{reference_year}/{rez_trace_file}` — `solar_{reference_year}/{rez_trace_file}` | Year, Month, Day | Year, Month, Day |
| REZ Wind Trace | `wind_{reference_year}/{rez_trace_file}` — `wind_{reference_year}/{rez_trace_file}` | Year, Month, Day | Year, Month, Day |
| Timeslice Trace | `timeslice/timeslice_RefYear4006.csv` — `timeslice/timeslice_RefYear4006.csv` | DATETIME, NAME | DATETIME, NAME, TIMESLICE |


## Reports

ParseISP downloads these reports, in this order, with `ParseISP.download_ISP24_reports`.
Each row links the downloaded PDF and the AEMO publication.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
report_rows = [
    Any[
        target.title,
        "[$(target.filename)](../../../../../data/ISP24/pisp-reports/$(target.filename)#page=1) · [AEMO]($(target.url))",
    ] for target in ParseISP.ISP2024ReportDownloader.report_targets()
]
(
    (headers, body) -> DataFrame([
        header => [row[index] for row in body] for (index, header) in enumerate(headers)
    ])
)(
    ["Report", "PDF and AEMO publication"],
    report_rows,
)
````

```@raw html
</details>
```

| Report | PDF and AEMO publication |
|:--|:--|
| 2024 ISP PLEXOS Model Instructions | [2024-isp-plexos-model-instructions.pdf](../../../../../data/ISP24/pisp-reports/2024-isp-plexos-model-instructions.pdf#page=1) · [AEMO](https://www.aemo.com.au/-/media/files/major-publications/isp/2024/supporting-materials/2024-isp-plexos-model-instructions.pdf?la=en) |
| 2024 Integrated System Plan | [2024-integrated-system-plan.pdf](../../../../../data/ISP24/pisp-reports/2024-integrated-system-plan.pdf#page=1) · [AEMO](https://www.aemo.com.au/-/media/files/major-publications/isp/2024/2024-integrated-system-plan-isp.pdf?la=en) |
| 2023 Inputs, Assumptions and Scenarios Report | [2023-inputs-assumptions-and-scenarios-report.pdf](../../../../../data/ISP24/pisp-reports/2023-inputs-assumptions-and-scenarios-report.pdf#page=1) · [AEMO](https://www.aemo.com.au/-/media/files/major-publications/isp/2023/2023-inputs-assumptions-and-scenarios-report.pdf?la=en) |
| Addendum to the 2023 Inputs Assumptions and Scenarios Report | [addendum-to-2023-inputs-assumptions-and-scenarios-report.pdf](../../../../../data/ISP24/pisp-reports/addendum-to-2023-inputs-assumptions-and-scenarios-report.pdf#page=1) · [AEMO](https://www.aemo.com.au/-/media/files/major-publications/isp/2023/addendum-to-2023-inputs-assumptions-and-scenarios-report.pdf?la=en) |
| ISP Methodology (30 June 2023) | [2023-isp-methodology.pdf](../../../../../data/ISP24/pisp-reports/2023-isp-methodology.pdf#page=1) · [AEMO](https://www.aemo.com.au/-/media/files/stakeholder_consultation/consultations/nem-consultations/2023/isp-methodology-2023/isp-methodology_june-2023.pdf?la=en) |
| A2 Generation and Storage Development Opportunities | [a2-generation-and-storage-development-opportunities.pdf](../../../../../data/ISP24/pisp-reports/a2-generation-and-storage-development-opportunities.pdf#page=1) · [AEMO](https://www.aemo.com.au/-/media/files/major-publications/isp/2024/appendices/a2-generation-and-storage-development-opportunities.pdf?la=en) |
| A3 Renewable Energy Zones | [a3-renewable-energy-zones.pdf](../../../../../data/ISP24/pisp-reports/a3-renewable-energy-zones.pdf#page=1) · [AEMO](https://www.aemo.com.au/-/media/files/major-publications/isp/2024/appendices/a3-renewable-energy-zones.pdf?rev=12a046694eac41dc99031c43bbce35e0&sc_lang=en) |
| A4 System Operability | [a4-system-operability.pdf](../../../../../data/ISP24/pisp-reports/a4-system-operability.pdf#page=1) · [AEMO](https://www.aemo.com.au/-/media/files/major-publications/isp/2024/appendices/a4-system-operability.pdf?la=en) |
| A6 Cost Benefit Analysis | [a6-cost-benefit-analysis.pdf](../../../../../data/ISP24/pisp-reports/a6-cost-benefit-analysis.pdf#page=1) · [AEMO](https://www.aemo.com.au/-/media/files/major-publications/isp/2024/appendices/a6-cost-benefit-analysis.pdf?la=en) |
| A7 System Security | [a7-system-security.pdf](../../../../../data/ISP24/pisp-reports/a7-system-security.pdf#page=1) · [AEMO](https://www.aemo.com.au/-/media/files/major-publications/isp/2024/appendices/a7-system-security.pdf?la=en) |
| 2024 Integrated System Plan - Overview | [2024-integrated-system-plan-overview.pdf](../../../../../data/ISP24/pisp-reports/2024-integrated-system-plan-overview.pdf#page=1) · [AEMO](https://www.aemo.com.au/-/media/files/major-publications/isp/2024/2024-integrated-system-plan-overview.pdf?rev=ac883f3706bc449ca4cd64da6cb25175&sc_lang=en) |
| 2024 ISP Publication Webinar Presentation | [2024-isp-publication-webinar-presentation.pdf](../../../../../data/ISP24/pisp-reports/2024-isp-publication-webinar-presentation.pdf#page=1) · [AEMO](https://www.aemo.com.au/-/media/files/major-publications/isp/2024/2024-isp-publication-webinar-presentation.pdf?rev=392d12bc130f48fab67051f86977e939&sc_lang=en) |
| A1 Stakeholder Engagement | [a1-stakeholder-engagement.pdf](../../../../../data/ISP24/pisp-reports/a1-stakeholder-engagement.pdf#page=1) · [AEMO](https://www.aemo.com.au/-/media/files/major-publications/isp/2024/appendices/a1-stakeholder-engagement.pdf?rev=21f03a266f854bccb1faa82485de094f&sc_lang=en) |
| A5 Network Investments | [a5-network-investments.pdf](../../../../../data/ISP24/pisp-reports/a5-network-investments.pdf#page=1) · [AEMO](https://www.aemo.com.au/-/media/files/major-publications/isp/2024/appendices/a5-network-investments.pdf?rev=330abdf826cd4310a05f16fdeafd98d3&sc_lang=en) |
| A8 Social Licence | [a8-social-licence.pdf](../../../../../data/ISP24/pisp-reports/a8-social-licence.pdf#page=1) · [AEMO](https://www.aemo.com.au/-/media/files/major-publications/isp/2024/appendices/a8-social-licence.pdf?rev=ab35f15c9fcf4303a43a3ec4acbb3dca&sc_lang=en) |
| 2024 ISP Consultation Summary Report | [2024-isp-consultation-summary-report.pdf](../../../../../data/ISP24/pisp-reports/2024-isp-consultation-summary-report.pdf#page=1) · [AEMO](https://www.aemo.com.au/-/media/files/major-publications/isp/2024/supporting-materials/2024-isp-consultation-summary-report.pdf?rev=9e901f2b861843ccbd8673ebb6e7819b&sc_lang=en) |
| Summary of Consumer Risk Preferences Project | [summary-of-consumer-risk-preferences-project.pdf](../../../../../data/ISP24/pisp-reports/summary-of-consumer-risk-preferences-project.pdf#page=1) · [AEMO](https://www.aemo.com.au/-/media/files/stakeholder_consultation/consultations/nem-consultations/2023/draft-2024-isp-consultation/supporting-materials/summary-of-consumer-risk-preferences-project.pdf?rev=573eb60f837c4c58bdef452f425da215&sc_lang=en) |
| Attachment 1 Deloitte Report - Consumer Risk Preferences | [attachment-1-deloitte-report-consumer-risk-preferences.pdf](../../../../../data/ISP24/pisp-reports/attachment-1-deloitte-report-consumer-risk-preferences.pdf#page=1) · [AEMO](https://www.aemo.com.au/-/media/files/stakeholder_consultation/consultations/nem-consultations/2023/draft-2024-isp-consultation/supporting-materials/attachment-1-deloitte-report-consumer-risk-preferences.pdf?rev=ac0acb36290d439cbf3d6c4690ac39f2&sc_lang=en) |
| Attachment 2 Antenna Report - Consumer Risk Preferences | [attachment-2-antenna-report-consumer-risk-preferences.pdf](../../../../../data/ISP24/pisp-reports/attachment-2-antenna-report-consumer-risk-preferences.pdf#page=1) · [AEMO](https://www.aemo.com.au/-/media/files/stakeholder_consultation/consultations/nem-consultations/2023/draft-2024-isp-consultation/supporting-materials/attachment-2-antenna-report-consumer-risk-preferences.pdf?rev=67c875994d514ff295a22188b07ec078&sc_lang=en) |
| 2024 ISP Delphi Panel - Overview | [2024-isp-delphi-panel-overview.pdf](../../../../../data/ISP24/pisp-reports/2024-isp-delphi-panel-overview.pdf#page=1) · [AEMO](https://www.aemo.com.au/-/media/files/major-publications/isp/2023/2024-isp-delphi-panel---overview.pdf?rev=299bd33e7faf43f1b1e5654aadbbe423&sc_lang=en) |
| The Australian Electricity Workforce for the 2024 ISP: Projections to 2050 | [2024-isp-workforce-projections-nem.pdf](../../../../../data/ISP24/pisp-reports/2024-isp-workforce-projections-nem.pdf#page=1) · [AEMO](https://www.aemo.com.au/-/media/files/major-publications/isp/2024/electricity-sector-workforce-projections/nem-2024-workforce_final.pdf?rev=5640af2eadd448cba44f1fb3a61bc9e3&sc_lang=en) |
| Electricity Workforce Projections for the 2024 ISP: New South Wales | [2024-isp-workforce-projections-nsw.pdf](../../../../../data/ISP24/pisp-reports/2024-isp-workforce-projections-nsw.pdf#page=1) · [AEMO](https://www.aemo.com.au/-/media/files/major-publications/isp/2024/electricity-sector-workforce-projections/focus-on-nsw_2024.pdf?rev=de6545e01db84720b6645356b4dd0053&sc_lang=en) |
| Electricity Workforce Projections for the 2024 ISP: Queensland | [2024-isp-workforce-projections-qld.pdf](../../../../../data/ISP24/pisp-reports/2024-isp-workforce-projections-qld.pdf#page=1) · [AEMO](https://www.aemo.com.au/-/media/files/major-publications/isp/2024/electricity-sector-workforce-projections/focus-on-qld-2024_final.pdf?rev=7414890c9a684c5db75f64790ff76afb&sc_lang=en) |
| Electricity Workforce Projections for the 2024 ISP: South Australia | [2024-isp-workforce-projections-sa.pdf](../../../../../data/ISP24/pisp-reports/2024-isp-workforce-projections-sa.pdf#page=1) · [AEMO](https://www.aemo.com.au/-/media/files/major-publications/isp/2024/electricity-sector-workforce-projections/focus-on-sa-2024_final.pdf?rev=4db5b7bfc983460b9c658680693ccb56&sc_lang=en) |
| Electricity Workforce Projections for the 2024 ISP: Tasmania | [2024-isp-workforce-projections-tas.pdf](../../../../../data/ISP24/pisp-reports/2024-isp-workforce-projections-tas.pdf#page=1) · [AEMO](https://www.aemo.com.au/-/media/files/major-publications/isp/2024/electricity-sector-workforce-projections/focus-on-tas-2024_final.pdf?rev=252f6df93f6a43a79c3df0dff145874d&sc_lang=en) |
| Electricity Workforce Projections for the 2024 ISP: Victoria | [2024-isp-workforce-projections-vic.pdf](../../../../../data/ISP24/pisp-reports/2024-isp-workforce-projections-vic.pdf#page=1) · [AEMO](https://www.aemo.com.au/-/media/files/major-publications/isp/2024/electricity-sector-workforce-projections/focus-on-vic-2024_final.pdf?rev=7f4f554dc25c4dff91e05d896bc76288&sc_lang=en) |
| Aurecon 2022 Costs and Technical Parameters Review | [aurecon-2022-cost-and-technical-parameter-review.pdf](../../../../../data/ISP24/pisp-reports/aurecon-2022-cost-and-technical-parameter-review.pdf#page=1) · [AEMO](https://www.aemo.com.au/-/media/files/stakeholder_consultation/consultations/nem-consultations/2022/2023-inputs-assumptions-and-scenarios-consultation/supporting-materials-for-2023/aurecon-2022-cost-and-technical-parameter-review.pdf) |
