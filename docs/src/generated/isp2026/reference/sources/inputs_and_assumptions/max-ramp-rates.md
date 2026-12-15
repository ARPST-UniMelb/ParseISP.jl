```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/max_ramp_rates.jl"
```

# 2026 ISP: Max Ramp Rates

## What this is

`Max Ramp Rates`. Maximum rates of change for thermal unit output up and down.
[Generator operating assumptions](../../../../shared/source-material/generator-operation.md) explains the subject and how ParseISP uses it.


## How it is read

### Existing thermal generator maximum ramp rates

Table set ranges: title `Max Ramp Rates!B7:F7`; notes none; table `Max Ramp Rates!B8:F191`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
max_ramp_rates_existing_thermal_generator_maximum_ramp_rates = parse_table_set(
    "Max Ramp Rates",
    "Existing thermal generator maximum ramp rates";
    title_range = "B7:F7",
    note_ranges = String[],
    table_range = "B8:F191",
)
show_table(max_ramp_rates_existing_thermal_generator_maximum_ramp_rates)
````

```@raw html
</details>
```

Existing thermal generator maximum ramp rates: 183 rows × 5 columns [Max Ramp Rates!B8:F191] (showing first 10 of 183 rows)

| IASR ID | Power Station | Technology Type | Max Ramp Up (MW/min) | Max Ramp Down (MW/min) |
|:--|:--|:--|:--|:--|
| ANGAS1 | Angaston | Reciprocating engine | Assumed sufficiently high | Assumed sufficiently high |
| ANGAS2 | Angaston | Reciprocating engine | Assumed sufficiently high | Assumed sufficiently high |
| BDL01 | Bairnsdale | OCGT (small GT) | 9 | 5 |
| BDL02 | Bairnsdale | OCGT (small GT) | 9 | 7.2 |
| BARCALDN | Barcaldine Power Station | OCGT (small GT) | 3.3 | 3.3 |
| BIPS1_01 | Barker Inlet Power Station | Reciprocating engine | 5 | 4.25 |
| BIPS1_02 | Barker Inlet Power Station | Reciprocating engine | 5 | 4.25 |
| BIPS1_03 | Barker Inlet Power Station | Reciprocating engine | 5 | 4.25 |
| BIPS1_04 | Barker Inlet Power Station | Reciprocating engine | 5 | 4.25 |
| BIPS1_05 | Barker Inlet Power Station | Reciprocating engine | 5 | 4.25 |


### New entrant maximum ramp rates

Table set ranges: title `Max Ramp Rates!H7:J7`; notes `Max Ramp Rates!H30:J30`; table `Max Ramp Rates!H8:J29`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
max_ramp_rates_new_entrant_maximum_ramp_rates = parse_table_set(
    "Max Ramp Rates",
    "New entrant maximum ramp rates";
    title_range = "H7:J7",
    note_ranges = ["H30:J30"],
    table_range = "H8:J29",
)
show_table(max_ramp_rates_new_entrant_maximum_ramp_rates)
````

```@raw html
</details>
```

New entrant maximum ramp rates: 21 rows × 3 columns [Max Ramp Rates!H8:J29] (showing first 10 of 21 rows)

| Technology | Max Ramp Up (MW/min) | Max Ramp Down (MW/min) |
|:--|:--|:--|
| OCGT (small GT) | 87 | 87 |
| OCGT (large GT) | 22 | 22 |
| CCGT | 22 | 22 |
| CCGT with CCS | 22 | 22 |
| Biomass | 1 | 1 |
| Large scale Solar PV | Assumed sufficiently high | Assumed sufficiently high |
| Solar Thermal (16hrs storage) | 6 | 6 |
| Battery storage (1hr storage) | Assumed sufficiently high | Assumed sufficiently high |
| Battery storage (2hrs storage) | Assumed sufficiently high | Assumed sufficiently high |
| Battery storage (4hrs storage) | Assumed sufficiently high | Assumed sufficiently high |


## How ParseISP uses it

`static`. Read by `read_isp2026_generator_max_ramp_rates`.

## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
