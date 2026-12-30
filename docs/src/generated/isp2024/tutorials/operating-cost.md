```@meta
EditURL = "../../../../literate/isp2024/tutorials/operating_cost.jl"
```

# 2024 ISP: Operating cost from generated and sent-out energy

A power station uses part of the electricity it generates to run its own equipment.
This part is the auxiliary load, and the rest is sent out to the grid.
With ``E_\mathrm{gen}`` MWh generated, the energy sent out is:

```math
E_\mathrm{out} = E_\mathrm{gen} \times \left(1 - \frac{\mathrm{aux}}{100}\right)
```

Fuel is burned for every MWh generated, but AEMO gives the variable operation and maintenance cost per MWh sent out.
The example calculates both costs for one liquid fuel unit, then combines them into one variable cost per MWh for a dispatch model.

## Columns and IASR worksheets

For a named unit, each of these `Generator` columns has its value in one worksheet of the 2024 ISP Inputs and Assumptions workbook:

| Column | Meaning | Unit | Based on | IASR worksheet |
|---|---|---|---|---|
| `aux` | Auxiliary load | % | MWh generated | [Auxiliary](../reference/sources/inputs_and_assumptions/auxiliary.md) |
| `hrate` | Fuel used | GJ/MWh | MWh generated | [Heat rates](../reference/sources/inputs_and_assumptions/heat-rates.md) |
| `co2` | Scope 1 emissions | kg CO₂-e/MWh | MWh generated | [Emissions intensity](../reference/sources/inputs_and_assumptions/emissions-intensity.md) |
| `cfuel` | Fuel price | \$/GJ | GJ of fuel | [Fuel Price Summary](../reference/sources/inputs_and_assumptions/fuel-price-summary.md) |
| `cvom` | Variable operation and maintenance cost | \$/MWh | MWh sent out | [Variable OPEX](../reference/sources/inputs_and_assumptions/variable-opex.md) |

ParseISP reads `co2` from `Emissions intensity`, and the other four from [Existing Gen Data Summary](../reference/sources/inputs_and_assumptions/existing-gen-data-summary.md), which copies them from the worksheets above.

`cvar` is the short-run marginal cost (SRMC) of the same summary worksheet, `cfuel × hrate + cvom`.
It adds an as-generated fuel cost to a sent-out `cvom` without considering auxiliary load.

[IASR source cells](#IASR-source-cells) gives the workbook cell of each value in the example.

````julia
using DataFrames
using ParseISP
using XLSX

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
dataset_root = joinpath(working_directory, "data", "ISP24", "pisp-datasets")

isdir(dataset_root) || error(
    "2024 ISP dataset root does not exist: $(dataset_root). Build one with build_datasets(ISP24()).",
)

generator = ParseISP.read_table(dataset_root, "Generator")
````

## One unit in `Generator`

The example is `MSTUART3`, a 120 MW liquid fuel unit at Mt Stuart in Queensland.

````julia
unit = only(filter(:alias => ==("MSTUART3"), generator))

select(
    DataFrame(unit),
    [:name, :alias, :fuel, :pmax, :aux, :hrate, :co2, :cfuel, :cvom, :cvar],
)
````

| name | alias | fuel | pmax | aux | hrate | co2 | cfuel | cvom | cvar |
|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|
| Mt Stuart | MSTUART3 | Diesel | 120.0 | 0.669856 | 11.8812 | 1001.63 | 35.4315 | 12.5652 | 433.534 |


!!! note "The fuel price is for one scenario and year"
    `cfuel` is the price that `Existing Gen Data Summary` selects, Green Energy Exports in FY2041–42.
    Prices and costs are in real 2023 dollars.
    The `aux`, `hrate`, `co2`, and `cvom` of `MSTUART3` are the same for every scenario and year, so once you change `cfuel`, the calculation works for any year in which the unit runs.
    [Other generators, years, and costs](#Other-generators,-years,-and-costs) lists the cases that need more than this.

## Fuel, emissions, and cost of 100 MWh generated

Apply `hrate` and `co2` to generated energy, and `cvom` to sent-out energy.
The variable cost ``C`` is the fuel cost plus the variable operation and maintenance cost:

```math
C = \underbrace{\mathrm{cfuel} \times \mathrm{hrate} \times E_\mathrm{gen}}_{\text{fuel}} + \underbrace{\mathrm{cvom} \times E_\mathrm{out}}_{\text{operation and maintenance}}
```

````julia
generated = 100.0                            # MWh
sent_out = generated * (1 - unit.aux / 100)  # MWh

fuel_used = generated * unit.hrate           # GJ
emissions = generated * unit.co2 / 1000      # t CO₂-e

fuel_cost = fuel_used * unit.cfuel           # $
vom_cost = sent_out * unit.cvom              # $
variable_cost = fuel_cost + vom_cost         # $

DataFrame(
    "Quantity" => [
        "Energy sent out",
        "Fuel used",
        "Scope 1 emissions",
        "Fuel cost",
        "Variable operation and maintenance cost",
        "Variable cost",
    ],
    "Calculation" => [
        "`generated × (1 − aux / 100)`",
        "`generated × hrate`",
        "`generated × co2 / 1000`",
        "`fuel used × cfuel`",
        "`sent out × cvom`",
        "fuel cost + variable operation and maintenance cost",
    ],
    "Value" => round.(
        [sent_out, fuel_used, emissions, fuel_cost, vom_cost, variable_cost];
        digits = 2,
    ),
    "Unit" => ["MWh", "GJ", "t CO₂-e", "\$", "\$", "\$"],
)
````

| Quantity | Calculation | Value | Unit |
|:--|:--|--:|:--|
| Energy sent out | `generated × (1 − aux / 100)` | 99.33 | MWh |
| Fuel used | `generated × hrate` | 1188.12 | GJ |
| Scope 1 emissions | `generated × co2 / 1000` | 100.16 | t CO₂-e |
| Fuel cost | `fuel used × cfuel` | 42096.9 | \$ |
| Variable operation and maintenance cost | `sent out × cvom` | 1248.11 | \$ |
| Variable cost | fuel cost + variable operation and maintenance cost | 43345.0 | \$ |


The variable cost, like `cvar`, leaves out start-up costs, fixed costs, and any cost of emissions.

## Variable cost in a dispatch model

A dispatch model needs one cost per MWh.
Divide ``C`` by the energy generated or by the energy sent out:

```math
\begin{aligned}
\frac{C}{E_\mathrm{gen}} &= \mathrm{cfuel} \times \mathrm{hrate} + \mathrm{cvom} \times \left(1 - \frac{\mathrm{aux}}{100}\right) \\[6pt]
\frac{C}{E_\mathrm{out}} &= \frac{\mathrm{cfuel} \times \mathrm{hrate}}{1 - \mathrm{aux} / 100} + \mathrm{cvom}
\end{aligned}
```

The first cost applies to generated energy and the second to sent-out energy. Both give the same ``C``.

`P` is the power of one unit in MW, either generated or sent out.
Take every value from the same column:

| | `P` is generated | `P` is sent out |
|---|---|---|
| Variable cost (\$/MWh) | `cfuel × hrate + cvom × (1 − aux / 100)` | `cfuel × hrate / (1 − aux / 100) + cvom` |
| Fuel used (GJ/MWh) | `hrate` | `hrate / (1 − aux / 100)` |
| Scope 1 emissions (kg CO₂-e/MWh) | `co2` | `co2 / (1 − aux / 100)` |
| Maximum `P` (MW) | `pmax` | `pmax × (1 − aux / 100)` |
| Power that meets demand (MW) | `P × (1 − aux / 100)` | `P` |

AEMO's demand profiles are on a sent-out basis, so only sent-out power meets them ([2023 ISP Methodology, p. 39](../../../../../data/ISP24/pisp-reports/2023-isp-methodology.pdf#page=39)).

`pmax` and the number of units `n` change over time, so take both from the [schedules](capacity-unit-count-and-seasonal-pmax.md) for each interval.

The costs are per MWh and `P` is in MW, so the cost of one interval also needs its length ``\Delta t`` in hours:

```math
\mathrm{interval\ cost} = \mathrm{cost\ per\ MWh} \times P \times \Delta t
```

For example, 100 MW generated for half an hour is 50 MWh, so it has half of the variable cost above.

For `MSTUART3`, both costs in the first row of the table give the variable cost calculated above, but `cvar` does not:

````julia
sent_out_share = 1 - unit.aux / 100
cost_generated = unit.cfuel * unit.hrate + unit.cvom * sent_out_share
cost_sent_out = unit.cfuel * unit.hrate / sent_out_share + unit.cvom

rates = [cost_generated, cost_sent_out, unit.cvar, unit.cvar]
energy = [generated, sent_out, generated, sent_out]
totals = rates .* energy

DataFrame(
    "Cost used" => ["Generated `P`", "Sent-out `P`", "`cvar`", "`cvar`"],
    "\$/MWh" => round.(rates; digits = 4),
    "Multiplied by" => ["MWh generated", "MWh sent out", "MWh generated", "MWh sent out"],
    "MWh" => round.(energy; digits = 2),
    "Total (\$)" => round.(totals; digits = 2),
    "Error (\$)" => round.(totals .- variable_cost; digits = 2) .+ 0.0,  # -0.0 becomes 0.0
)
````

| Cost used | \$/MWh | Multiplied by | MWh | Total (\$) | Error (\$) |
|:--|--:|:--|--:|--:|--:|
| Generated `P` | 433.45 | MWh generated | 100.0 | 43345.0 | 0.0 |
| Sent-out `P` | 436.373 | MWh sent out | 99.33 | 43345.0 | 0.0 |
| `cvar` | 433.534 | MWh generated | 100.0 | 43353.4 | 8.42 |
| `cvar` | 433.534 | MWh sent out | 99.33 | 43063.0 | -281.99 |


The totals are calculated from unrounded values, so multiplying the rounded numbers in the table gives slightly different results.

- With generated energy, `cvar` is too high because it applies `cvom` to the auxiliary load.
- With sent-out energy, `cvar` is too low because it omits the fuel used for the auxiliary load.

## Cost for every generator

The same formulas apply to the whole `Generator` table.

````julia
costs = transform(
    generator,
    [:cfuel, :hrate, :cvom, :aux] =>
        ByRow((cfuel, hrate, cvom, aux) -> cfuel * hrate + cvom * (1 - aux / 100)) =>
            :cost_generated,
    [:cfuel, :hrate, :cvom, :aux] =>
        ByRow((cfuel, hrate, cvom, aux) -> cfuel * hrate / (1 - aux / 100) + cvom) =>
            :cost_sent_out,
)

examples =
    filter(:alias => in(("MSTUART3", "BW01", "LOYYB1", "TALWA1", "CG1;CG2;CG3;CG4")), costs)
select(examples, :name, :alias, :fuel, :tech, :aux, :cvar, :cost_generated, :cost_sent_out)
````

| name | alias | fuel | tech | aux | cvar | cost_generated | cost_sent_out |
|:--|:--|:--|:--|--:|--:|--:|--:|
| Bayswater | BW01 | Coal | Black Coal NSW | 5.46386 | 29.0731 | 28.7944 | 30.4586 |
| Loy Yang B | LOYYB1 | Coal | Brown Coal VIC | 8.21465 | 14.3095 | 13.9164 | 15.1619 |
| Tallawarra | TALWA1 | Natural Gas | CCGT | 1.74762 | 120.172 | 120.018 | 122.153 |
| Mt Stuart | MSTUART3 | Diesel | Diesel | 0.669856 | 433.534 | 433.45 | 436.373 |
| Colongra | CG1;CG2;CG3;CG4 | Natural Gas | OCGT | 0.614296 | 206.284 | 206.207 | 207.481 |


## Other generators, years, and costs

These cases need additional inputs or corrections.

!!! warning "Fuel price schedules by scenario and year are not yet supported"
    `cfuel` is currently one price for each generator, the Green Energy Exports price of 2041-42 for existing and planned generators and of 2047-48 for new entrants (`investment = true`).
    The exception is `Kogan Gas`, with `cfuel = 0`. The workbook reads its 2023-24 price, but prices for this unit start in 2026-27. Its `cvar` therefore has no fuel cost. Set `cfuel` before you use it.
    Use prices for the same scenario and year before you compare generators.
    For another year of the same scenario, take the price from [Fuel Price Summary](../reference/sources/inputs_and_assumptions/fuel-price-summary.md).
    For another scenario, look up the generator's `Fuel cost mapping` in `Fuel Price Summary`, and take the price from the row with that name in [Coal and Biomass price](../reference/sources/inputs_and_assumptions/coal-and-biomass-price.md) or [Gas, Liquid fuel, H2 price](../reference/sources/inputs_and_assumptions/gas-liquid-fuel-h2-price.md). Gas generators then need the formula in the biomethane warning below. `Kogan Gas` and `SA Hydrogen Turbine` need the formula in the hydrogen warning.
    The coal and biomass worksheet names its scenarios `Low price` for Green Energy Exports, `Central` for Step Change, and `High price` for Progressive Change.
    `cvar` uses the original `cfuel`. Recalculate the variable cost after you change the price.

!!! warning "A generator may not run in the year you model"
    `Generator` also lists units that close before that year or are not built yet.
    The [schedules](capacity-unit-count-and-seasonal-pmax.md) give the number of units `n` on each date, and a row with `n = 0` cannot generate.
    For example, `BW01` has a fuel price for FY2041–42, but it has `n = 0` in every scenario by then.
    `pmax` is for one unit, so the maximum power of a row is `n × pmax`.

!!! warning "Biomethane changes the fuel price and emissions of gas generators"
    AEMO assumes biomethane blending in the gas network. [GPG emissions reduction - BioM](../reference/sources/inputs_and_assumptions/gpg-emissions-reduction-biom.md) gives a factor for each scenario and year, which the workbook applies to the fuel price and emissions intensity of gas generators:

    `fuel price = gas price × factor + biomethane price × (1 − factor)`

    `emissions intensity = co2 × factor`

    The biomethane price is the `Biomethane` row of [Gas, Liquid fuel, H2 price](../reference/sources/inputs_and_assumptions/gas-liquid-fuel-h2-price.md). `cfuel` and `Fuel Price Summary` are already blended, so do not apply the price formula to them.
    CO₂ schedules by scenario and year are not yet supported. For existing and planned gas generators, `co2` excludes the factor. For new entrants, `co2` includes the Green Energy Exports factor for 2051-52, so divide by that factor before you apply another.
    The exception is `Yarwun Cogen`, with `co2 = 0`. Use its value in [Emissions intensity](../reference/sources/inputs_and_assumptions/emissions-intensity.md), then apply the factor.

!!! warning "Hydrogen changes the fuel price and emissions of two generators"
    `Kogan Gas` and `SA Hydrogen Turbine` burn a blend of natural gas and hydrogen. For these two units, use the factor in [H2 GPG_emissions reduction](../reference/sources/inputs_and_assumptions/h2-gpg-emissions-reduction.md) for your scenario and year, not the biomethane factor:

    `fuel price = gas price × factor + hydrogen price × (1 − factor)`

    `emissions intensity = co2 × factor`

    Their `co2` is for natural gas only. In FY2041–42 the factor is 0 in every scenario, so the `cfuel` of `SA Hydrogen Turbine` is the hydrogen price and its Scope 1 emissions are 0.

!!! warning "The variable cost excludes emissions cost"
    `Generator` has no emissions price, and `cvar` excludes emissions cost.
    For a price in \$/t CO₂-e, add this to the as-generated variable cost:

    `emissions intensity / 1000 × price`

    For gas and hydrogen generators, use the emissions intensity after the biomethane or hydrogen factor. For all other generators, use `co2`.
    On a sent-out basis, divide this added cost by `1 − aux / 100`.
    The 2024 workbook has no emissions price. AEMO values emissions in its cost-benefit analysis with an interim Value of Emissions Reduction ([Appendix 6, p. 23](../../../../../data/ISP24/pisp-reports/a6-cost-benefit-analysis.pdf#page=23)).

!!! warning "Heat rate increases at low output"
    `hrate` is one value for every output level. AEMO notes that a constant heat rate overestimates efficiency at low output ([2023 ISP Methodology, p. 61](../../../../../data/ISP24/pisp-reports/2023-isp-methodology.pdf#page=61)).
    For unit commitment, [Affine Heat rates](../reference/sources/inputs_and_assumptions/affine-heat-rates.md) gives a no-load heat input and a marginal heat rate, which `Generator` does not contain yet. With `P` as the generated power of one unit in MW, and `u` as its commitment status (1 online, 0 offline), the heat input in GJ/h is:

    `no-load heat input × u + marginal heat rate × P`

    For the steam turbine of a combined-cycle plant, these two values describe exhaust heat from the gas turbines, not fuel.

## IASR source cells

`iasr_cell` finds the workbook cell for one row and heading of a source table.
Four of the five worksheets list `MSTUART3` under its station, `Mt Stuart`.
`Auxiliary` gives one rate for each fuel or technology type, so its row is `Liquid Fuel`, which `Generator` names `Diesel`.

````julia
download_root = joinpath(working_directory, "data", "ISP24", "pisp-downloads")
workbook = ParseISP.read_isp2024_inputs_workbook(
    joinpath(download_root, "2024-isp-inputs-and-assumptions-workbook.xlsx");
    tables = :all,
)

function iasr_cell(id, row_name, heading)
    spec = ParseISP.source_spec(id, 2024)
    cells = workbook[id].cells
    row = findfirst(isequal(row_name), cells[:, 1])
    column = findfirst(cell -> startswith(string(cell), heading), cells[1, :])
    corner = XLSX.CellRef(String(first(split(spec.cell_range, ":"))))
    address = XLSX.CellRef(
        XLSX.row_number(corner) + row - 1,
        XLSX.column_number(corner) + column - 1,
    )
    return (
        cell = "`$(spec.worksheet)!$(address)`",
        heading = replace(cells[1, column], "\n" => " "),
        value = cells[row, column],
    )
end

auxiliary =
    :auxiliary_existing_committed_anticipated_and_additional_generators_auxiliary_load
heat_rates = :heat_rates_existing_committed_anticipated_and_additional_generators
fuel_prices = :fuel_price_summary_existing_generators
variable_opex = :variable_opex_existing_committed_anticipated_and_additional_generators

sources = [
    :aux => iasr_cell(auxiliary, "Liquid Fuel", "Auxiliary load"),
    :hrate => iasr_cell(heat_rates, "Mt Stuart", "Heat rate"),
    :co2 => iasr_cell(:generator_emissions_intensity, "Mt Stuart", "Scope 1"),
    :cfuel => iasr_cell(fuel_prices, "Mt Stuart", "2041-42"),
    :cvom => iasr_cell(variable_opex, "Mt Stuart", "Variable OPEX"),
]

DataFrame(
    "Column" => ["`$(column)`" for (column, _) in sources],
    "IASR cell" => [source.cell for (_, source) in sources],
    "IASR heading" => [source.heading for (_, source) in sources],
    "IASR value" => [source.value for (_, source) in sources],
    "`Generator` value" => [unit[column] for (column, _) in sources],
)
````

| Column | IASR cell | IASR heading | IASR value | `Generator` value |
|:--|:--|:--|--:|--:|
| `aux` | `Auxiliary!C16` | Auxiliary load (% of nameplate capacity) | 0.669856 | 0.669856 |
| `hrate` | `Heat rates!D39` | Heat rate (GJ/MWh) | 11.8812 | 11.8812 |
| `co2` | `Emissions intensity!D38` | Scope 1 emissions intensity (kg/MWh as-gen) | 1001.63 | 1001.63 |
| `cfuel` | `Fuel Price Summary!Z44` | 2041-42 | 35.4315 | 35.4315 |
| `cvom` | `Variable OPEX!D39` | Variable OPEX (\$/MWh sent out)1 | 12.5652 | 12.5652 |


Three workbook headings need care:

- `Existing Gen Data Summary!O10` labels the heat rate `HHV s.o.` ([higher heating value](../../isp2026/reference/output-tables.md#Generator-gas-consumption), sent out), but the value is the one in `Heat rates`, whose note in cell `B3` says "as-gen, High Heating Value" (as generated). `hrate` is therefore per MWh generated.
- `Auxiliary` labels its rates as a percentage of nameplate capacity. Use them as a percentage of generation, as [Generator auxiliary load](../../isp2026/reference/output-tables.md#Generator-auxiliary-load) explains.
- The `Emissions intensity` heading gives kg/MWh and does not say whether this is CO₂ or CO₂-e. For existing generators, the note in cell `B5` gives the source as the Clean Energy Regulator's facility data for FY2021–22, published in [Electricity sector emissions and generation data 2021–22](https://cer.gov.au/markets/reports-and-data/nger-reporting-data-and-registers/electricity-sector-emissions-and-generation-data-2021-22). The regulator reports Scope 1 emissions in tonnes of carbon dioxide equivalent (CO₂-e) and divides them by total generation, including the electricity that the facility uses. `co2` is therefore in kg CO₂-e per MWh generated.

## Where to go next

- [Generator auxiliary load](../../isp2026/reference/output-tables.md#Generator-auxiliary-load) gives the basis of `aux` for wind, solar, and rooftop PV.
- [Capacity, unit count, and seasonal pmax](capacity-unit-count-and-seasonal-pmax.md) gives the scheduled `pmax` and `n` that limit the dispatch.
