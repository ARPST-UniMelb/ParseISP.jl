```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/marginal_loss_factors.jl"
```

# 2024 ISP: Marginal Loss Factors

## What this is

The `Marginal Loss Factors` worksheet gives the marginal loss factor (MLF) of each generator and battery.
The price at a connection point is the regional price multiplied by its MLF ([2023 IASR, p. 152](../../../../../../../data/ISP24/pisp-reports/2023-inputs-assumptions-and-scenarios-report.pdf#page=152)).
The factors are an input of AEMO's capacity outlook model ([2023 ISP Methodology, p. 31](../../../../../../../data/ISP24/pisp-reports/2023-isp-methodology.pdf#page=31)), although a note says that they affect only the short-term dispatch modelling (`Marginal Loss Factors!B3`).
Existing generators have the factors of FY2023–24 (`Marginal Loss Factors!B4`).
Planned and new generators have the factor of a nearby connection point, or 1 where AEMO found none (`Marginal Loss Factors!E36`).
A battery has one factor for charging and discharging (`Marginal Loss Factors!Q63`).


## How it is read

### Existing generators

The table is in `Marginal Loss Factors!B8:C260`, its title is in `B7:C7`, and its notes are in `B3` and `B4`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
marginal_loss_factors_existing_generators = parse_table_set(
    "Marginal Loss Factors",
    "existing generators";
    title_range = "B7:C7",
    note_ranges = ["B3:B3", "B4:B4"],
    table_range = "B8:C260",
)
show_table(marginal_loss_factors_existing_generators)
````

```@raw html
</details>
```

existing generators: 252 rows × 2 columns [Marginal Loss Factors!B8:C260] (showing first 10 of 252 rows)

| Generator | MLF |
|:--|--:|
| Adelaide Desalination Plant Solar Farm | 1.0039 |
| Angaston | 1.0048 |
| Ararat Wind Farm | 0.8899 |
| Avonlie Solar Farm | 1 |
| Bairnsdale | 0.9804 |
| Bald Hills Wind Farm | 0.9825 |
| Bango 973 Wind Farm | 0.9159 |
| Bango 999 Wind Farm | 0.9288 |
| Bannerton Solar Park | 0.8947 |
| Barcaldine Power Station | 0.938 |


### Committed projects

The table is in `Marginal Loss Factors!E8:G35`, its title is in `E7:G7`, and its notes are in `B3` and `E36:G37`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
marginal_loss_factors_committed_projects = parse_table_set(
    "Marginal Loss Factors",
    "committed projects";
    title_range = "E7:G7",
    note_ranges = ["B3:B3", "E36:G37"],
    table_range = "E8:G35",
)
show_table(marginal_loss_factors_committed_projects)
````

```@raw html
</details>
```

committed projects: 27 rows × 3 columns [Marginal Loss Factors!E8:G35] (showing first 10 of 27 rows)

| Generator | MLF | Shadow connection point |
|:--|--:|:--|
| Kurri Kurri OCGT | 0.9831 | Colongra PS Unit 1 |
| Tallawarra B\* | 0.9856 | Tallawarra PS |
| Snowy 2.0 | 0.9092 | Lower Tumut Generation – dual MLF |
| Kidston | 0.9222 | Hughenden Solar Farm |
| Girgarre Solar Farm | 0.9738 | Numurkah Solar Farm |
| Glenrowan Solar Farm | 0.9671 | Winton SF |
| Mannum Solar Farm 2\* | 0.9943 | Mannum Adelaide Pumping Station No 2 - MAPL2 (Palmer) |
| Metz Solar Farm | 0.8831 | Metz Solar Farm |
| Riverina Solar Farm | 0.8894 | Coleambally Solar Farm |
| Sebastopol Solar Farm | 0.9108 | Junee Solar Farm |


### Generic new entrants

The table is in `Marginal Loss Factors!I8:K103`, its title is in `I7:K7`, and its notes are in `B3` and `I104:K104`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
marginal_loss_factors_generic_new_entrants = parse_table_set(
    "Marginal Loss Factors",
    "generic new entrants";
    title_range = "I7:K7",
    note_ranges = ["B3:B3", "I104:K104"],
    table_range = "I8:K103",
)
show_table(marginal_loss_factors_generic_new_entrants)
````

```@raw html
</details>
```

generic new entrants: 95 rows × 3 columns [Marginal Loss Factors!I8:K103] (showing first 10 of 95 rows)

| Generator | MLF | Shadow connection point |
|:--|--:|:--|
| NE_CAN | 0.8383 | Uranquinty PS Unit 11 |
| NE_SNW | 0.9831 | Colongra PS Unit 1 |
| NE_NNSW | 0.9646 | Bayswater PS Unit 1 |
| NE_CNSW | 0.9646 | Bayswater PS Unit 1 |
| NE_SNSW | 0.8383 | Uranquinty PS Unit 11 |
| NE_NQ | 0.9164 | Mt Stuart PS Unit 1 |
| NE_CQ | 0.9096 | Callide C PS Unit 3 |
| NE_GG | 0.9329 | Gladstone PS (275 kV) Unit 1 |
| NE_SQ | 0.9987 | Swanbank E GT |
| NE_CSA | 0.9997 | Torrens Island B |


### Anticipated projects

The table is in `Marginal Loss Factors!M8:O24`, its title is in `M7:O7`, and its notes are in `B3`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
marginal_loss_factors_anticipated_projects = parse_table_set(
    "Marginal Loss Factors",
    "anticipated projects";
    title_range = "M7:O7",
    note_ranges = ["B3:B3"],
    table_range = "M8:O24",
)
show_table(marginal_loss_factors_anticipated_projects)
````

```@raw html
</details>
```

anticipated projects: 16 rows × 3 columns [Marginal Loss Factors!M8:O24] (showing first 10 of 16 rows)

| Generator | MLF | Shadow connection point |
|:--|--:|:--|
| SA Hydrogen Turbine | 0.9601 | Lincoln Gap Wind Farm |
| Borumba | 0.9736 | Woolooga Solar Farm |
| Aramara Solar Farm | 0.9704 | Childers Solar Farm |
| Banksia Solar Farm | 0.9704 | Childers Solar Farm |
| Culcairn Solar Farm | 0.907 | Wagga North Solar Farm |
| Cultana Solar Farm | 0.9601 | Bungala One Solar Farm |
| Derby Solar Farm | 0.9413 | Cohuna Solar Farm |
| Frasers Solar Farm | 0.9764 | Jeeralang A |
| Horsham Solar Farm | 0.8775 | Kiamal Solar Farm stage 1 |
| Lockhart Hybrid Facility - Solar | 0.907 | Wagga North Solar Farm |


### Batteries

The table is in `Marginal Loss Factors!Q8:S62`, its title is in `Q7:S7`, and its notes are in `B3` and `Q63:S63`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
marginal_loss_factors_batteries = parse_table_set(
    "Marginal Loss Factors",
    "batteries";
    title_range = "Q7:S7",
    note_ranges = ["B3:B3", "Q63:S63"],
    table_range = "Q8:S62",
)
show_table(marginal_loss_factors_batteries)
````

```@raw html
</details>
```

batteries: 54 rows × 3 columns [Marginal Loss Factors!Q8:S62] (showing first 10 of 54 rows)

| Battery | MLF - Generation | Shadow connection point |
|:--|--:|:--|
| Adelaide Desalination Plant BESS | 1.0036 | Adelaide Desalination Plant Battery (Generation) |
| Ballarat Energy Storage System | 0.9756 | Ballarat BESS (Generation) |
| Blyth BESS | 0.8968 | Snowtown Wind Farm |
| Bolivar Waste Water Treatment BESS | 1.0002 | Bolivar Waste Water Treatment Plant Reserve BESS (Generation) |
| Bouldercombe Battery project | 0.9181 | Stanwell PS |
| Broken Hill BESS | 0.8324 | Broken Hill Solar Farm |
| Bulgana Green Power Hub BESS | 0.8821 | Bulgana BESS (Generation) |
| Capital Battery | 0.9575 | Capital Wind Farm |
| Chinchilla BESS | 0.9712 | Western Downs Green Power Hub |
| Christies Beach Wastewater Treatment Plant BESS | 1.0036 | Christies Beach BESS Gen |


### Additional projects

The table is in `Marginal Loss Factors!U8:X21`, its title is in `U7:X7`, and its notes are in `B3` and `U22:X22`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
marginal_loss_factors_additional_projects = parse_table_set(
    "Marginal Loss Factors",
    "additional projects";
    title_range = "U7:X7",
    note_ranges = ["B3:B3", "U22:X22"],
    table_range = "U8:X21",
)
show_table(marginal_loss_factors_additional_projects)
````

```@raw html
</details>
```

additional projects: 13 rows × 4 columns [Marginal Loss Factors!U8:X21] (showing first 10 of 13 rows)

| Policy | Project | MLF - Generation | Shadow connection point |
|:--|:--|--:|:--|
| VRET2 | Derby Solar Project BESS | 0.9756 | Ballarat BESS (Generation) |
| VRET2 | Fulham Solar Farm BESS | 0.9804 | Bairnsdale |
| VRET2 | Fulham Solar Farm | 0.9804 | Bairnsdale |
| VRET2 | Kiamal Solar Farm – Stage 2 | 0.8775 | Kiamal Solar Farm stage 1 |
| VRET2 | Kiamal Solar Farm – Stage 2 BESS | 0.8775 | Kiamal Solar Farm stage 1 |
| VRET2 | Horsham Solar Farm BESS | 0.8821 | Bulgana BESS (Generation) |
| LTESA Round 1 | Coppabella Wind Farm | 0.9437 | Cullerin Range Wind Farm |
| LTESA Round 1 | New England Solar Farm - stage 2 | 0.8718 | New England Solar Farm |
| LTESA Round 1 | Limondale BESS | 0.8255 | Limondale Solar Farm 1 |
| LTESA Round 1 | Goulburn River BESS | 0.9831 | Colongra PS Unit 1 |


## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
