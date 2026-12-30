```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/power_system_security.jl"
```

# 2026 ISP: Power System Security

## What this is

The `Power System Security` worksheet gives the minimum number of synchronous units that [AEMO's market modelling keeps online](../../../analyses/low-demand-and-synchronous-units.md#Units-AEMO-keeps-online) in each region, and two costs of system strength.
In the tables of units, the QLD, NSW, and VIC columns count coal units, and the SA column counts gas units.
The 2 in `TAS2` is a note number, and AEMO applies no minimum in Tasmania (`Power System Security!B92`).
The numbers are planning assumptions and not operational advice (`Power System Security!B91`).
A lower number does not close units, and only allows AEMO's model to retire them ([2025 IASR, p. 200](../../../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=200)).


## How it is read

### Coal-retirement minimum-fault-level costs

The table is in `Power System Security!B5:D49`, and its title is in `B4:D4`.

AEMO adds this cost to the [retirement cost](retirement.md) of the coal unit, to replace the fault current that the unit provides ([2025 IASR, p. 199](../../../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=199)).
AEMO uses the cost of synchronous condensers as an upper bound, because it expects a mixture of technologies to replace the fault current.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
power_system_security_coal_retirement_minimum_fault_level_costs = parse_table_set(
    "Power System Security",
    "Coal-retirement minimum-fault-level costs";
    title_range = "B4:D4",
    note_ranges = String[],
    table_range = "B5:D49",
)
show_table(power_system_security_coal_retirement_minimum_fault_level_costs)
````

```@raw html
</details>
```

Coal-retirement minimum-fault-level costs: 44 rows × 3 columns [Power System Security!B5:D49] (showing first 10 of 44 rows)

| DUID | Generator name | Fault Level Replacement Cost (\$M) |
|:--|:--|--:|
| BW01 | Bayswater | 112.7014 |
| BW02 | Bayswater | 116.9704 |
| BW03 | Bayswater | 116.9704 |
| BW04 | Bayswater | 116.9704 |
| CALL_B_1 | Callide B | 59.7659 |
| CALL_B_2 | Callide B | 59.7659 |
| CPP_3 | Callide C | 72.4021 |
| CPP_4 | Callide C | 71.719 |
| ER01 | Eraring | 122.9469 |
| ER02 | Eraring | 122.9469 |


### Efficient system-strength costs

The table is in `Power System Security!B53:AE54`, its title is in `B52:AE52`, and its notes are in `B55:AE56`.

AEMO adds this cost to the [connection cost](connection-cost.md) of new inverter-based resources (IBR), such as wind and solar farms, in a REZ ([2025 IASR, p. 199](../../../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=199)).

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
power_system_security_efficient_system_strength_costs = parse_table_set(
    "Power System Security",
    "Efficient system-strength costs";
    title_range = "B52:AE52",
    note_ranges = ["B55:AE56"],
    table_range = "B53:AE54",
)
show_table(power_system_security_efficient_system_strength_costs)
````

```@raw html
</details>
```

Efficient system-strength costs: 1 rows × 30 columns [Power System Security!B53:AE54]

| Value 1 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-2033 | 2033-2034 | 2034-2035 | 2035-2036 | 2036-2037 | 2037-2038 | 2038-2039 | 2039-2040 | 2040-2041 | 2041-2042 | 2042-2043 | 2043-2044 | 2044-2045 | 2045-2046 | 2046-2047 | 2047-2048 | 2048-2049 | 2049-2050 | 2050-2051 | 2051-2052 | 2052-2053 | 2053-2054 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| IBR remediation cost \$/kW | 163.2376 | 148.877 | 133.9808 | 118.0136 | 103.5935 | 88.0683 | 72.2287 | 71.4637 | 70.5457 | 69.4747 | 68.4037 | 67.2562 | 66.1087 | 65.1142 | 64.1197 | 63.5077 | 63.2017 | 62.8957 | 62.2072 | 61.7482 | 61.4422 | 61.2127 | 60.9832 | 60.8302 | 60.6772 | 60.5242 | 60.6007 | 60.3712 | 60.4477 |


### Synchronous unit commitment — all scenarios except Accelerated Transition

The table is in `Power System Security!B60:G72`, its title is in `B58:G58`, and its notes are in `B59:G59`, `F60`, and `B90:G94`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
power_system_security_synchronous_unit_commitment_all_scenarios_except_accelerated_transition =
    parse_table_set(
        "Power System Security",
        "Synchronous unit commitment — all scenarios except Accelerated Transition";
        title_range = "B58:G58",
        note_ranges = ["B59:G59", "F60:F60", "B90:G94"],
        table_range = "B60:G72",
    )
show_table(
    power_system_security_synchronous_unit_commitment_all_scenarios_except_accelerated_transition,
)
````

```@raw html
</details>
```

Synchronous unit commitment — all scenarios except Accelerated Transition: 12 rows × 6 columns [Power System Security!B60:G72] (showing first 10 of 12 rows)

| Year | QLD | NSW | VIC | TAS2 | SA |
|:--|--:|--:|--:|:--|--:|
| 2025-26 | 11 | 6 | 5 | - | 2 |
| 2026-27 | 11 | 6 | 5 | - | 2 |
| 2027-28 | 11 | 6 | 5 | - | 1 |
| 2028-29 | 9 | 5 | 3 | - | 0 |
| 2029-30 | 6 | 3 | 2 | - | 0 |
| 2030-31 | 3 | 2 | 2 | - | 0 |
| 2031-32 | 2 | 2 | 1 | - | 0 |
| 2032-33 | 1 | 1 | 1 | - | 0 |
| 2033-34 | 0 | 0 | 0 | - | 0 |
| 2034-35 | 0 | 0 | 0 | - | 0 |


### Synchronous unit commitment — Accelerated Transition

The table is in `Power System Security!B76:G88`, its title is in `B74:G74`, and its notes are in `B75:G75`, `F76`, and `B90:G94`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
power_system_security_synchronous_unit_commitment_accelerated_transition = parse_table_set(
    "Power System Security",
    "Synchronous unit commitment — Accelerated Transition";
    title_range = "B74:G74",
    note_ranges = ["B75:G75", "F76:F76", "B90:G94"],
    table_range = "B76:G88",
)
show_table(power_system_security_synchronous_unit_commitment_accelerated_transition)
````

```@raw html
</details>
```

Synchronous unit commitment — Accelerated Transition: 12 rows × 6 columns [Power System Security!B76:G88] (showing first 10 of 12 rows)

| Year | QLD | NSW | VIC | TAS2 | SA |
|:--|--:|--:|--:|:--|--:|
| 2025-26 | 11 | 6 | 5 | - | 2 |
| 2026-27 | 11 | 6 | 5 | - | 2 |
| 2027-28 | 5 | 3 | 2 | - | 1 |
| 2028-29 | 2 | 1 | 1 | - | 0 |
| 2029-30 | 1 | 0 | 0 | - | 0 |
| 2030-31 | 0 | 0 | 0 | - | 0 |
| 2031-32 | 0 | 0 | 0 | - | 0 |
| 2032-33 | 0 | 0 | 0 | - | 0 |
| 2033-2034 | 0 | 0 | 0 | - | 0 |
| 2034-2035 | 0 | 0 | 0 | - | 0 |


## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
