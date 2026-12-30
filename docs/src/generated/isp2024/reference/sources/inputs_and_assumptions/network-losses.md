```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/network_losses.jl"
```

# 2024 ISP: Network losses

## What this is

The `Network losses` worksheet gives the equations for the power that is lost on each interconnector and on two flow paths in Queensland, and how the losses are divided between the two ends.
In the equations, `Qd`, `Nd`, `Vd`, and `Sd` are the demand of Queensland, New South Wales, Victoria, and South Australia (`Network losses!B23`).
A symbol that ends in `t` is a flow in MW: `NQt` is the flow from New South Wales to Queensland, and `CQ-NQt` is one symbol, the flow from CQ to NQ.
The equation of an option with the same symbol, such as `CQ-NQ Option 1`, is for the total flow of the flow path after the option is built, although the option has its own row in `Line`.
The `10-4` and `10-3` in the equations of Terranora, Murraylink, and Basslink are powers of ten, and `(VNt)2` and `P(receive)2` are squares.


## How it is read

### Existing flow paths

The table is in `Network losses!B7:I20`, its title is in `B5`, and its notes are in `B2:B3`, `B6:I6`, and `B21:I23`.

The note in the row of `CQ-GG` also applies to the four flow paths below it, which have no loss equation.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
network_losses_existing_flow_paths = parse_table_set(
    "Network losses",
    "existing flow paths";
    title_range = "B5:B5",
    note_ranges = ["B2:B3", "B6:I6", "B21:I23"],
    table_range = "B7:I20",
)
show_table(network_losses_existing_flow_paths)
````

```@raw html
</details>
```

existing flow paths: 13 rows × 8 columns [Network losses!B7:I20] (showing first 10 of 13 rows)

| Flow Path | Interconnector/Flow path Name | Interconnector | From region/sub-region | Loss Equation | MLF Equation | From region loss proportion | To region loss proportion |
|:--|:--|:--|:--|:--|:--|--:|--:|
| NNSW – SQ (“QNI”) | Queensland - New South Wales (QNI) | NSW1-QLD1 | NSW1 | = (-0.1464 + 1.4428e-05\*Qd + 9.7051e-06\*Nd)\*NQt + 9.4250e-05\*NQt^2 | = 0.8536 + 1.8850e-04\*NQt + 1.4428e-05\*Qd + 9.7051e-06\*Nd | 0.62 | 0.38 |
| NNSW – SQ (“Terranora”) | Queensland - New South Wales (Terranora) | N-Q-MNSP1 | NSW1 | Losses between Mullumbimby 132 kV and Terranora 132 kV: = (-0.0013 \* Flow + 2.7372 \* 10-4 \* Flow²) | = 1.0538 + 3.0511E-03\*Flow | 0.5959 | 0.4041 |
| VIC – NSW | Victoria - New South Wales (VNI) | VIC1-NSW1 | VIC1 | = ( 0.0793 + -8.7111E-06\*Vd + 8.6242E-06\*Nd + -4.9347E-05\*Sd)\*VNt + 8.3797E-05\*(VNt)2 | = 1.0793 + 1.6759e-04\*VNt + -8.7111e-06\*Vd + 8.6242e-06\*Nd + -4.9347e-05\*Sd | 0.54 | 0.46 |
| VIC – SESA ("Heywood") | Victoria - South Australia (Heywood) | V-SA | VIC1 | = (0.0166 + -1.2753e-06\*Vd + -1.5712e-06\*Sd)\*VSAt + 1.7132e-04\*VSAt^2 | = 1.0166 + 3.4264e-04\*VSAt + -1.2753e-06\*Vd + -1.5712e-06\*Sd | 0.68 | 0.32 |
| VIC – CSA ("Murraylink") | Victoria - South Australia (Murraylink) | V-S-MNSP1 | VIC1 | Losses between Red Cliffs 220 kV and Monash 132 kV =  (0.0039 \* Flow + 2.8177 \* 10-4 \* Flow²) | = 0.9449 + 2.0094E-03\*Flow | 0.6593 | 0.3407 |
| TAS – VIC | Tasmania - Victoria (Basslink) | T-V-MNSP1 | TAS1 | P(send) = P(receive) + [ (-3.92x10-3) \* P(receive) + (1.0393x10-4) \* P(receive)2 + 4] | George Town 220 kV MLF referred to Tasmania RRN = 1.0000 Basslink (Loy Yang Power Station [PS] Switchyard) 500 kV MLF referred to Victorian RRN is 0.9826 when exporting power to Tasmania and 0.9755 when importing power from Tasmania | 0.5 | 0.5 |
| CQ-NQ | Central - North Queensland | - | CQ | =0.0088\*(CQ-NQt) + 1.0052e-04\*(CQ-NQt)^2 | =1.0088 + 2.0104e-04\*(CQ-NQt) | 0.43 | 0.57 |
| SQ – CQ | South - Central Queensland | - | SQ | = -0.0418\*(SQ-CQt) + 5.0411e-05\*(SQ-CQt)^2 | = 0.9582 + 1.0082e-04\*(SQ-CQt) | 0.43 | 0.57 |
| CQ-GG | missing | missing | These flow paths do not cross regional boundaries and have been assigned no loss equation and no loss factors. | missing | missing | missing | missing |
| CNSW – NNSW | - | - | missing | missing | missing | missing | missing |


### Committed anticipated projects

The table is in `Network losses!B27:I31`, its title is in `B25`, and its notes are in `B2:B3`, `B23`, `B26:I26`, and `B32:I34`.

AEMO models Project EnergyConnect as an interconnector from South Australia to New South Wales, with the equation of the row with Note 2 (`Network losses!B34`).
The two rows with Note 1 are for a model that adds the project to the interconnector between Victoria and South Australia (`Network losses!B33`).

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
network_losses_committed_anticipated_projects = parse_table_set(
    "Network losses",
    "committed anticipated projects";
    title_range = "B25:B25",
    note_ranges = ["B2:B3", "B23:B23", "B26:I26", "B32:I34"],
    table_range = "B27:I31",
)
show_table(network_losses_committed_anticipated_projects)
````

```@raw html
</details>
```

committed anticipated projects: 4 rows × 8 columns [Network losses!B27:I31]

| Flow Path | Interconnector Name | Interconnector | From region | Loss Equation | MLF Equation | From region loss proportion | To region loss proportion |
|:--|:--|:--|:--|:--|:--|--:|--:|
| Western Victoria Transmission Network Project | Victoria - New South Wales (VNI) | VIC1-NSW1 | VIC1 | = (0.0592 + -8.2284e-06\*Vd + 4.6665e-06\*Nd + -4.6779e-05\*Sd)\*VNt + 8.5659e-05\*VNt^2 | = 1.0592 + 1.7132e-04\*VNt + -8.2284e-06\*Vd + 4.6665e-06\*Nd + -4.6779e-05\*Sd | 0.3413 | 0.6587 |
| Project EnergyConnect (Note 1) | Victoria - New South Wales (VNI) | VIC1-NSW1 | VIC1 | = (0.0899 + -9.8738e-06\*Vd + 9.7753e-06\*Nd + -5.5933e-05\*Sd)\*VNt + 9.4981e-05\*VNt^2 | = 1.0899 + 1.8996e-04\*VNt + -9.8738e-06\*Vd + 9.7753e-06\*Nd + -5.5933e-05\*Sd | 0.61 | 0.39 |
| Project EnergyConnect (Note 1) | Victoria - South Australia (Heywood) | V-SA | VIC1 | =(0.0092 + -7.0871e-07\*Vd + -8.7315e-07\*Sd)\*VSAt + 9.5206e-05\*VSAt^2 | = 1.0092 + 1.9041e-04\*VSAt + -7.0871e-07\*Vd + -8.7315e-07\*Sd | 0.9 | 0.1 |
| Project EnergyConnect (Note 2) | Project EnergyConnect | SA-NSW | SA1 | =(-0.1078 - 8.825e-07\*Nd + 2.192e-06\*Vd + 3.254e-05\*Sd) \* SNt + 1.277e-04\*SNt^2 | =0.8922 + 2.5540e-04\*SNt + -8.8250e-07\*Nd + 2.1920e-06\*Vd + 3.2540e-05\*Sd | 0.46 | 0.54 |


### Development options

The table is in `Network losses!B38:I105`, its title is in `B36`, and its notes are in `B2:B3`, `B23`, `B37:I37`, and `B107:I117`.

The equations assume that other projects are already built, such as HumeLink for the options of VIC1-NSW1 unless the row says otherwise (`Network losses!B108:B117`).

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
network_losses_development_options = parse_table_set(
    "Network losses",
    "development options";
    title_range = "B36:B36",
    note_ranges = ["B2:B3", "B23:B23", "B37:I37", "B107:I117"],
    table_range = "B38:I105",
)
show_table(network_losses_development_options)
````

```@raw html
</details>
```

development options: 67 rows × 8 columns [Network losses!B38:I105] (showing first 10 of 67 rows)

| Development Option | Included Option | Interconnector | From region | Loss Equation | MLF Equation | From region loss proportion | To region loss proportion |
|:--|:--|:--|:--|:--|:--|--:|--:|
| CQ-NQ Option 1 | - | CQ-NQ | CQ | = 0.0075\*(CQ-NQt) + 8.5283e-05\*(CQ-NQt)^2 | = 1.0075 + 1.7057e-04\*(CQ-NQt) | 0.42 | 0.58 |
| CQ-NQ Option 2 | - | CQ-NQ | CQ | =0.0065\*(CQ-NQt) + 7.4281e-05\*(CQ-NQt)^2 | =   1.0065 + 1.4856e-04\*(CQ-NQt) | 0.41 | 0.59 |
| SQ-CQ Option 1 | - | SQ-CQ | SQ | =  -0.0350\*(SQ-CQt) + 4.2253e-05\*(SQ-CQt)^2 | = 0.9650 + 8.4506e-05\*(SQ-CQt) | 0.49 | 0.51 |
| SQ-CQ Option 2 | - | SQ-CQ | SQ | =-0.0397\*(SQ-CQt) + 4.7858e-05\*(SQ-CQt)^2 | = 0.9603 + 9.5717e-05\*(SQ-CQt) | 0.49 | 0.51 |
| missing | SQ-CQ Option 1 | SQ-CQ | SQ | = -0.0346\*(SQ-CQt) + 4.1697e-05\*(SQ-CQt)^2 | = 0.9654 + 8.3395e-05\*(SQ-CQt) | 0.54 | 0.46 |
| missing | SQ-CQ Option 4 | SQ-CQ | SQ | = -0.0332\*(SQ-CQt) + 3.9985e-05\*(SQ-CQt)^2 | =0.9668 + 7.9970e-05\*(SQ-CQt) | 0.57 | 0.43 |
| missing | SQ-CQ Option 5 | SQ-CQ | SQ | = -0.0264\*(SQ-CQt) + 3.1792e-05\*(SQ-CQt)^2 | = 0.9736 + 6.3583e-05\*(SQ-CQt) | 0.61 | 0.39 |
| SQ-CQ Option 4(HVDC) | - | SQ-CQ | SQ | =-0.0335\*(SQ-CQt) + 4.0422e-05\*(SQ-CQt)^2 | =0.9665 + 8.0844e-05\*(SQ-CQt) | 0.53 | 0.47 |
| SQ-CQ Option 5 | - | SQ-CQ | SQ | =-0.0266\*(SQ-CQt) + 3.2021e-05\*(SQ-CQt)^2 | = 0.9734 + 6.4042e-05\*(SQ-CQt) | 0.6 | 0.4 |
| missing | CQ-GG Option 1 | missing | missing | missing | missing | missing | missing |


## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
