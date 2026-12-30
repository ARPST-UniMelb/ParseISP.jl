```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/max_ramp_rates.jl"
```

# 2024 ISP: Max Ramp Rates

## What this is

The `Max Ramp Rates` worksheet gives the maximum rates at which thermal units can raise and lower their output, for AEMO's time-sequential model.
The rates of existing coal units come from the 90th percentile of the ramp rates in their bids from April 2020 to March 2023 (`Max Ramp Rates!B3`).


## How it is read

### Existing maximum ramp rates

The table is in `Max Ramp Rates!B8:F72`, and its title is in `B7:F7`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
max_ramp_rates_existing_maximum_ramp_rates = parse_table_set(
    "Max Ramp Rates",
    "existing maximum ramp rates";
    title_range = "B7:F7",
    note_ranges = String[],
    table_range = "B8:F72",
)
show_table(max_ramp_rates_existing_maximum_ramp_rates)
````

```@raw html
</details>
```

existing maximum ramp rates: 64 rows × 5 columns [Max Ramp Rates!B8:F72] (showing first 10 of 64 rows)

| Generator Station | Generating Unit | Technology Type | Max Ramp Up (MW/min) | Max Ramp Down (MW/min) |
|:--|:--|:--|--:|--:|
| Bayswater | BW01 | Black Coal | 4 | 4 |
| Bayswater | BW02 | Black Coal | 4 | 4 |
| Bayswater | BW03 | Black Coal | 4 | 4 |
| Bayswater | BW04 | Black Coal | 4 | 4 |
| Callide B | CALL_B_1 | Black Coal | 4 | 4 |
| Callide B | CALL_B_2 | Black Coal | 4 | 4 |
| Callide C | CPP_3 | Black Coal | 4 | 4 |
| Callide C | CPP_4 | Black Coal | 4 | 4 |
| Eraring | ER01 | Black Coal | 5 | 5 |
| Eraring | ER02 | Black Coal | 5 | 5 |


### New entrant maximum ramp rates

The table is in `Max Ramp Rates!H8:J14`, its title is in `H7:J7`, and its notes are in `B4:B5` and `H15:J15`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
max_ramp_rates_new_entrant_maximum_ramp_rates = parse_table_set(
    "Max Ramp Rates",
    "new entrant maximum ramp rates";
    title_range = "H7:J7",
    note_ranges = ["B4:B5", "H15:J15"],
    table_range = "H8:J14",
)
show_table(max_ramp_rates_new_entrant_maximum_ramp_rates)
````

```@raw html
</details>
```

new entrant maximum ramp rates: 6 rows × 3 columns [Max Ramp Rates!H8:J14]

| Technology | Max Ramp Up (MW/min) | Max Ramp Down (MW/min) |
|:--|--:|--:|
| OCGT (small GT) | 22 | 22 |
| OCGT (large GT) | 22 | 22 |
| CCGT | 22 | 22 |
| CCGT with CCS | 22 | 22 |
| Biomass | 1 | 1 |
| Hydrogen reciprocating engines | 12.48 | 12.48 |


## How ParseISP uses it

ParseISP writes the rates to `Generator.rup` and `Generator.rdw`.
AEMO applies the rate of a combined-cycle station to its gas turbines only (`Max Ramp Rates!B4`), and ParseISP also gives it to the steam turbine.
Other units that the worksheet does not list have 9999 MW/min, because AEMO assumes that their ramp rate does not limit dispatch (`Max Ramp Rates!B5`).

## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
