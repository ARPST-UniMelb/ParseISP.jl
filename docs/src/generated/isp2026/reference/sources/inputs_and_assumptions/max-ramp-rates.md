```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/max_ramp_rates.jl"
```

# 2026 ISP: Max Ramp Rates

## What this is

The `Max Ramp Rates` worksheet gives the maximum rates at which each thermal unit can raise and lower its output, for AEMO's time-sequential model.
The rates of existing units come from the highest ramp rates observed between January 2024 and July 2025 (`Max Ramp Rates!B3`).
[Generator operating assumptions](../../../../shared/source-material/generator-operation.md) lists the other operating limits of thermal units.


## How it is read

### Existing thermal generator maximum ramp rates

The table is in `Max Ramp Rates!B8:F191`, and its title is in `B7:F7`.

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

The table is in `Max Ramp Rates!H8:J29`, its title is in `H7:J7`, and its notes are in `H30:J30`.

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

ParseISP writes the rates to `Generator.rup` and `Generator.rdw`.
`Assumed sufficiently high` means that the ramp rate does not limit half-hourly dispatch (`Max Ramp Rates!B4`), and ParseISP writes it as 9999 MW/min.
ParseISP also gives 9999 MW/min to hydro units, which the worksheet does not list.
The worksheet gives `OsborneGT` a ramp-down rate of 0, and ParseISP uses its ramp-up rate instead ([Known issues in AEMO inputs](../../known-issues-in-aemo-inputs.md#Generation)).

## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
