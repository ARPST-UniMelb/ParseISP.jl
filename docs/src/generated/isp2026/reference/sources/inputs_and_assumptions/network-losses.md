```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/network_losses.jl"
```

# 2026 ISP: Network losses

## What this is

The `Network losses` worksheet gives the equations for the power that is lost on each flow path, and how the losses are divided between its two subregions.
In the equations, `CQ-NQt` is one symbol, the flow from CQ to NQ, and all flows are in MW (`Network losses!B28`).
The equation of an option with the same symbol, such as `CQ-NQ Option 4`, is for the total flow of the flow path after the option is built, although the option has its own row in `Line`.
The `10-4` and `10-3` in the equations of Terranora, Murraylink, and Basslink are powers of ten.
AEMO used the average demand forecast for FY2029–30 in the equations, so they depend only on the flow (`Network losses!B27`).
`Demand_icl_poe<poe>_sched` is AEMO's own estimate of interconnector losses, so a model that adds it to demand and also calculates losses from these equations counts the interconnector losses twice ([Choosing demand schedules](../../../../../editions/isp2026-demand-schedules.md#Choosing-demand-schedules)).
[Network and transmission assumptions](../../../../shared/source-material/network-and-transmission.md) gives an overview of flow paths, their limits, and upgrade options.


## How it is read

### Existing flow paths

The table is in `Network losses!B7:J24`, its title is in `B5:J5`, and its notes are in `B2:J3`, `B6:J6`, and `B26:J28`.

The equation of `CNSW-SNW` is for the total flow of the ParseISP lines `CNSW-SNW-NTH` and `CNSW-SNW-STH`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
network_losses_existing_flow_path_loss_equations = parse_table_set(
    "Network losses",
    "Existing flow paths";
    title_range = "B5:J5",
    note_ranges = ["B2:J3", "B6:J6", "B26:J28"],
    table_range = "B7:J24",
)
show_table(network_losses_existing_flow_path_loss_equations)
````

```@raw html
</details>
```

Existing flow paths: 17 rows × 8 columns [Network losses!B7:J24] (showing first 10 of 17 rows)

| Flow Path | Interconnector/Flow path Name | From region/sub-region | To region/Subregion | Loss Equation | MLF Equation | From region loss proportion | To region loss proportion |
|:--|:--|:--|:--|:--|:--|--:|--:|
| CQ-NQ | Central Queensland (CQ) to North Queensland (NQ) | CQ | NQ | '= 0.0298 \*CQ-NQt + 6.0892e-05\*CQ-NQt^2 | '= 1.0298 + 1.2178e-04\*CQ-NQt | 0.2467 | 0.7533 |
| SQ-CQ | Southern Queensland (SQ) to Central Queensland (CQ) | SQ | CQ | '= -0.0441 \*SQ-CQt + 4.4756e-05\*SQ-CQt^2 | '= 0.9559 + 8.9513e-05\*SQ-CQt | 0.3183 | 0.6817 |
| CQ-GG | Central Queensland (CQ) to Gladstone Grid (GG) | CQ | GG | '= 0.0031 \*CQ-GGt + 4.5523e-05\*CQ-GGt^2 | '= 1.0031 + 9.1047e-05\*CQ-GGt | 0.282 | 0.718 |
| NNSW-SQ | Northern New South Wales (NNSW) to Southern Queensland (SQ)  (QNI) | NNSW | SQ | '= 0.0390 \*NNSW-SQt + 4.8125e-05\*NNSW-SQt^2 | '= 1.0390 + 9.6250e-05\*NNSW-SQt | 0.7183 | 0.2817 |
| CNSW-NNSW | Central New South Wales (CNSW) to Northern New South Wales (NNSW) | CNSW | NNSW | '= -0.0626 \*CNSW-NNSWt + 7.9013e-05\*CNSW-NNSWt^2 | = 0.9428 + 2.95e-05\*CNSW-NNSWt | 0.7164 | 0.2836 |
| SNSW-CNSW | Southern New South Wales (SNSW) to Central New South Wales (CNSW) | SNSW | CNSW | '= -0.0475 \*SNSW-CNSWt + 3.3162e-05\*SNSW-CNSWt^2 | '= 0.9525 + 6.6323e-05\*SNSW-CNSWt | 0.2803 | 0.7197 |
| SNSW-CSA | SNSW-CSA | SNSW | CSA | '= 0.0287 \*SNSW-CSAt + 9.9203e-05\*SNSW-CSAt^2 | '= 1.0287 + 1.9841e-04\*SNSW-CSAt | 0.6686 | 0.3314 |
| CNSW-SNW | Central New South Wales (CNSW) to Sydney, Newcastle and Wollongong (SNW) | CNSW | SNW | '= -0.0695 \*CNSW-SNWt + 1.4326e-05\*CNSW-SNWt^2 | '= 0.9305 + 2.8652e-05\*CNSW-SNWt | 0.5335 | 0.4665 |
| WNV-SNSW | WNV-SNSW | WNV | SNSW | '= -0.1453 \*WNV-SNSWt + 5.9747e-05\*WNV-SNSWt^2 | '= 0.8547 + 1.1949e-04\*WNV-SNSWt | 0.3583 | 0.6417 |
| MEL-WNV | MEL-WNV | MEL | WNV | '= -0.0070 \*MEL-WNVt + 8.1329e-06\*MEL-WNVt^2 | '= 0.9930 + 1.6266e-05\*MEL-WNVt | 0.8058 | 0.1942 |


### Committed and anticipated projects

The table is in `Network losses!B33:J34`, its title is in `B30:J30`, and its notes are in `B2:J3` and `B31:J32`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
network_losses_committed_and_anticipated_project_loss_equations = parse_table_set(
    "Network losses",
    "Committed and anticipated projects";
    title_range = "B30:J30",
    note_ranges = ["B2:J3", "B31:J32"],
    table_range = "B33:J34",
)
show_table(network_losses_committed_and_anticipated_project_loss_equations)
````

```@raw html
</details>
```

Committed and anticipated projects: 1 rows × 8 columns [Network losses!B33:J34]

| Flow Path | Development Option | From region | To region | Loss Equation | MLF Equation | From region loss proportion | To region loss proportion |
|:--|:--|:--|:--|:--|:--|--:|--:|
| SNSW-CNSW | SNSW-CNSW Option 1 ( Humelink) | SNSW | CNSW | '= -0.0371 \*SNSW-CNSWt + 2.5934e-05\*SNSW-CNSWt^2 | '= 0.9629 + 5.1868e-05\*SNSW-CNSWt | 0.2975 | 0.7025 |


### Development options

The table is in `Network losses!B39:J88`, its title is in `B36:J36`, and its notes are in `B2:J3` and `B37:J37`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
network_losses_development_option_loss_equations = parse_table_set(
    "Network losses",
    "Development options";
    title_range = "B36:J36",
    note_ranges = ["B2:J3", "B37:J37"],
    table_range = "B39:J88",
)
show_table(network_losses_development_option_loss_equations)
````

```@raw html
</details>
```

Development options: 49 rows × 8 columns [Network losses!B39:J88] (showing first 10 of 49 rows)

| Development Option | Included Option | From region | To region | Loss Equation | MLF Equation | From region loss proportion | To region loss proportion |
|:--|:--|:--|:--|:--|:--|--:|--:|
| CQ-NQ Option 1 | missing | CQ | NQ | '= 0.0282 \*CQ-NQt + 5.7400e-05\*CQ-NQt^2 | '= 1.0282 + 1.1480e-04\*CQ-NQt | 0.2573 | 0.7427 |
| CQ-NQ Option 2 | missing | CQ | NQ | '= 0.0154 \*CQ-NQt + 3.1300e-05\*CQ-NQt^2 | '= 1.0154 + 6.2600e-05\*CQ-NQt | 0.2125 | 0.7875 |
| CQ-NQ Option 3 | missing | CQ | NQ | '= 0.0288 \*CQ-NQt + 5.8705e-05\*CQ-NQt^2 | '= 1.0288 + 1.1741e-04\*CQ-NQt | 0.2115 | 0.7885 |
| CQ-NQ Option 4 | missing | CQ | NQ | '= 0.0263 \*CQ-NQt + 5.3688e-05\*CQ-NQt^2 | '= 1.0263 + 1.0738e-04\*CQ-NQt | 0.2308 | 0.7692 |
| NNSW-SQ Option 1 | missing | NNSW | SQ | '= 0.0299 \*NNSW-SQt + 3.6962e-05\*NNSW-SQt^2 | '= 1.0299 + 7.3923e-05\*NNSW-SQt | 0.6645 | 0.3355 |
| NNSW-SQ Option 2 | missing | NNSW | SQ | '= 0.0282 \*NNSW-SQt + 3.4795e-05\*NNSW-SQt^2 | '= 1.0282 + 6.9589e-05\*NNSW-SQt | 0.6292 | 0.3708 |
| SNSW-CNSW Option 3 | missing | SNSW | CNSW | '= -0.0356 \*SNSW-CNSWt + 2.4869e-05\*SNSW-CNSWt^2 | '= 0.9644 + 4.9737e-05\*SNSW-CNSWt | 0.2867 | 0.7133 |
| SNSW-CNSW Option 4 | missing | SNSW | CNSW | '= -0.0400 \*SNSW-CNSWt + 2.7939e-05\*SNSW-CNSWt^2 | '= 0.9600 + 5.5878e-05\*SNSW-CNSWt | 0.2857 | 0.7143 |
| SNSW-CNSW Option 5 | missing | SNSW | CNSW | '= -0.0401 \*SNSW-CNSWt + 2.8014e-05\*SNSW-CNSWt^2 | '= 0.9599 + 5.6029e-05\*SNSW-CNSWt | 0.2823 | 0.7177 |
| CQ-GG Option 1 | missing | CQ | GG | '= 0.0025 \*CQ-GGt + 3.6714e-05\*CQ-GGt^2 | '= 1.0025 + 7.3427e-05\*CQ-GGt | 0.2428 | 0.7572 |


## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
