```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/energy_policy_targets.jl"
```

# 2024 ISP: Energy Policy Targets

## What this is

`Energy Policy Targets`. Target renewable settings for NEM-wide, Queensland, New South Wales, Victoria, South Australia and Tasmania energy policy targets.


## How it is read

### Energy policies

Text source ranges: title `Energy Policy Targets!B2:B2`; notes `Energy Policy Targets!B3:B4`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_text_01_title = read_source_range("Energy Policy Targets", "B2:B2");
energy_policy_targets_text_01_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["B3:B4"]];
````

```@raw html
</details>
```

### Emission targets

Text source ranges: title `Energy Policy Targets!B7:B7`; notes `Energy Policy Targets!B8:B10`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_text_02_title = read_source_range("Energy Policy Targets", "B7:B7");
energy_policy_targets_text_02_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["B8:B10"]];
````

```@raw html
</details>
```

### Australia

Text source ranges: title `Energy Policy Targets!B14:B14`; notes none.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_text_03_title = read_source_range("Energy Policy Targets", "B14:B14");
````

```@raw html
</details>
```

### Powering Australia Plan 2030 target

Table set ranges: title `Energy Policy Targets!B16:B16`; notes `Energy Policy Targets!B17:B18`; table `Energy Policy Targets!B22:C23`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_powering_australia_plan_2030_target = parse_table_set(
    "Energy Policy Targets",
    "Powering Australia Plan 2030 target";
    title_range = "B16:B16",
    note_ranges = ["B17:B18"],
    table_range = "B22:C23",
)
show_table(energy_policy_targets_powering_australia_plan_2030_target)
````

```@raw html
</details>
```

Powering Australia Plan 2030 target: 1 rows × 2 columns [Energy Policy Targets!B22:C23]

| Financial year | All scenarios |
|:--|--:|
| 2029-30 | 0.82 |


### Formulation

Text source ranges: title `Energy Policy Targets!B25:B25`; notes `Energy Policy Targets!B26:B26`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_text_04_title = read_source_range("Energy Policy Targets", "B25:B25");
energy_policy_targets_text_04_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["B26:B26"]];
````

```@raw html
</details>
```

### Source notes 5

Text source ranges: title `Energy Policy Targets!B31:B31`; notes `Energy Policy Targets!B32:B32`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_text_05_title = read_source_range("Energy Policy Targets", "B31:B31");
energy_policy_targets_text_05_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["B32:B32"]];
````

```@raw html
</details>
```

### Powering Australia Plan 2030 target — Trajectory of minimum VRE share of generation to 2029-30 (notes table: labels in B39:E39 align by column with the financial years in B35:E35)

Table set ranges: title `Energy Policy Targets!B34:B34`; notes `Energy Policy Targets!B4:B4`, `Energy Policy Targets!B19:B20`, `Energy Policy Targets!B31:B32`, `Energy Policy Targets!B35:E35`, `Energy Policy Targets!B39:E39`; table `Energy Policy Targets!B35:E38`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_powering_australia_plan_minimum_vre_share = parse_table_set(
    "Energy Policy Targets",
    "Powering Australia Plan 2030 target — Trajectory of minimum VRE share of generation to 2029-30 (notes table: labels in B39:E39 align by column with the financial years in B35:E35)";
    title_range = "B34:B34",
    note_ranges = ["B4:B4", "B19:B20", "B31:B32", "B35:E35", "B39:E39"],
    table_range = "B35:E38",
)
show_table(energy_policy_targets_powering_australia_plan_minimum_vre_share)
````

```@raw html
</details>
```

Powering Australia Plan 2030 target — Trajectory of minimum VRE share of generation to 2029-30 (notes table: labels in B39:E39 align by column with the financial years in B35:E35): 3 rows × 4 columns [Energy Policy Targets!B35:E38]

| Financial year | 2027-28 | 2028-29 | 2029-30 |
|:--|--:|--:|--:|
| Step Change | missing | 0.71 | 0.82 |
| Progressive Change | 0.63 | 0.66 | 0.82 |
| Green Energy Exports | missing | 0.7557 | 0.82 |


### Capacity Investment Scheme - Renewable capacity target

Text source ranges: title `Energy Policy Targets!B41:B41`; notes `Energy Policy Targets!B42:B45`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_text_06_title = read_source_range("Energy Policy Targets", "B41:B41");
energy_policy_targets_text_06_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["B42:B45"]];
````

```@raw html
</details>
```

### Formulation

Text source ranges: title `Energy Policy Targets!B47:B47`; notes `Energy Policy Targets!B48:B48`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_text_07_title = read_source_range("Energy Policy Targets", "B47:B47");
energy_policy_targets_text_07_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["B48:B48"]];
````

```@raw html
</details>
```

### Source notes 8

Text source ranges: title `Energy Policy Targets!B53:B53`; notes `Energy Policy Targets!B54:B54`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_text_08_title = read_source_range("Energy Policy Targets", "B53:B53");
energy_policy_targets_text_08_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["B54:B54"]];
````

```@raw html
</details>
```

### Capacity Investment Scheme - Renewable capacity target — Trajectory of minimum renewable capacity target

Table set ranges: title `Energy Policy Targets!B56:B56`; notes `Energy Policy Targets!B4:B4`, `Energy Policy Targets!B41:B41`, `Energy Policy Targets!B42:B44`, `Energy Policy Targets!B53:B54`; table `Energy Policy Targets!B57:H58`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_cis_renewable_minimum_capacity = parse_table_set(
    "Energy Policy Targets",
    "Capacity Investment Scheme - Renewable capacity target — Trajectory of minimum renewable capacity target";
    title_range = "B56:B56",
    note_ranges = ["B4:B4", "B41:B41", "B42:B44", "B53:B54"],
    table_range = "B57:H58",
)
show_table(energy_policy_targets_cis_renewable_minimum_capacity)
````

```@raw html
</details>
```

Capacity Investment Scheme - Renewable capacity target — Trajectory of minimum renewable capacity target: 1 rows × 7 columns [Energy Policy Targets!B57:H58]

| Financial year | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 |
|:--|--:|--:|--:|--:|--:|--:|
| Renewable capacity  target (MW) | 0 | 0 | 4000 | 8400 | 13240 | 18400 |


### Capacity Investment Scheme - Clean dispatchable capacity target

Text source ranges: title `Energy Policy Targets!B60:B60`; notes `Energy Policy Targets!B61:B64`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_text_09_title = read_source_range("Energy Policy Targets", "B60:B60");
energy_policy_targets_text_09_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["B61:B64"]];
````

```@raw html
</details>
```

### Formulation

Text source ranges: title `Energy Policy Targets!B66:B66`; notes `Energy Policy Targets!B67:B67`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_text_10_title = read_source_range("Energy Policy Targets", "B66:B66");
energy_policy_targets_text_10_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["B67:B67"]];
````

```@raw html
</details>
```

### Source notes 11

Text source ranges: title `Energy Policy Targets!B72:B72`; notes `Energy Policy Targets!B73:B73`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_text_11_title = read_source_range("Energy Policy Targets", "B72:B72");
energy_policy_targets_text_11_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["B73:B73"]];
````

```@raw html
</details>
```

### Capacity Investment Scheme - Clean dispatchable capacity target — Trajectory of minimum storage capacity target

Table set ranges: title `Energy Policy Targets!B75:B75`; notes `Energy Policy Targets!B4:B4`, `Energy Policy Targets!B60:B60`, `Energy Policy Targets!B61:B64`, `Energy Policy Targets!B72:B73`; table `Energy Policy Targets!B76:H77`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_cis_clean_dispatchable_minimum_storage_capacity = parse_table_set(
    "Energy Policy Targets",
    "Capacity Investment Scheme - Clean dispatchable capacity target — Trajectory of minimum storage capacity target";
    title_range = "B75:B75",
    note_ranges = ["B4:B4", "B60:B60", "B61:B64", "B72:B73"],
    table_range = "B76:H77",
)
show_table(energy_policy_targets_cis_clean_dispatchable_minimum_storage_capacity)
````

```@raw html
</details>
```

Capacity Investment Scheme - Clean dispatchable capacity target — Trajectory of minimum storage capacity target: 1 rows × 7 columns [Energy Policy Targets!B76:H77]

| Financial year | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 |
|:--|--:|--:|--:|--:|--:|--:|
| Storage target (MW) | 0 | 0 | 1531 | 3062.5 | 4593.75 | 6125 |


### New South Wales

Text source ranges: title `Energy Policy Targets!B80:B80`; notes `Energy Policy Targets!B81:B84`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_text_12_title = read_source_range("Energy Policy Targets", "B80:B80");
energy_policy_targets_text_12_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["B81:B84"]];
````

```@raw html
</details>
```

### Formulation of renewable constraint

Text source ranges: title `Energy Policy Targets!B87:B87`; notes `Energy Policy Targets!B88:B88`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_text_13_title = read_source_range("Energy Policy Targets", "B87:B87");
energy_policy_targets_text_13_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["B88:B88"]];
````

```@raw html
</details>
```

### Source notes 14

Text source ranges: title `Energy Policy Targets!B93:B93`; notes `Energy Policy Targets!B94:B95`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_text_14_title = read_source_range("Energy Policy Targets", "B93:B93");
energy_policy_targets_text_14_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["B94:B95"]];
````

```@raw html
</details>
```

### New South Wales Electricity Infrastructure Roadmap — Trajectory of minimum VRE generation

Table set ranges: title `Energy Policy Targets!B97:B97`; notes `Energy Policy Targets!B4:B4`, `Energy Policy Targets!B81:B81`, `Energy Policy Targets!B82:B84`, `Energy Policy Targets!B93:B95`, `Energy Policy Targets!B100:B100`; table `Energy Policy Targets!B98:I99`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_nsw_eir_minimum_vre_generation = parse_table_set(
    "Energy Policy Targets",
    "New South Wales Electricity Infrastructure Roadmap — Trajectory of minimum VRE generation";
    title_range = "B97:B97",
    note_ranges = ["B4:B4", "B81:B81", "B82:B84", "B93:B95", "B100:B100"],
    table_range = "B98:I99",
)
show_table(energy_policy_targets_nsw_eir_minimum_vre_generation)
````

```@raw html
</details>
```

New South Wales Electricity Infrastructure Roadmap — Trajectory of minimum VRE generation: 1 rows × 8 columns [Energy Policy Targets!B98:I99]

| Financial year | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 |
|:--|--:|--:|--:|--:|--:|--:|--:|
| NSW EIR Generation (GWh) | 5547 | 12898 | 16623 | 22018 | 27344 | 33237 | 33600 |


### Formulation of storage constraint

Text source ranges: title `Energy Policy Targets!B102:B102`; notes none.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_text_15_title =
    read_source_range("Energy Policy Targets", "B102:B102");
````

```@raw html
</details>
```

### Source notes 16

Text source ranges: title `Energy Policy Targets!B105:B105`; notes `Energy Policy Targets!B106:B106`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_text_16_title =
    read_source_range("Energy Policy Targets", "B105:B105");
energy_policy_targets_text_16_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["B106:B106"]];
````

```@raw html
</details>
```

### New South Wales Electricity Infrastructure Roadmap — Trajectory of minimum storage capacity target

Table set ranges: title `Energy Policy Targets!B108:B108`; notes `Energy Policy Targets!B4:B4`, `Energy Policy Targets!B81:B81`, `Energy Policy Targets!B83:B83`, `Energy Policy Targets!B105:B106`; table `Energy Policy Targets!B109:I110`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_nsw_eir_minimum_storage_capacity = parse_table_set(
    "Energy Policy Targets",
    "New South Wales Electricity Infrastructure Roadmap — Trajectory of minimum storage capacity target";
    title_range = "B108:B108",
    note_ranges = ["B4:B4", "B81:B81", "B83:B83", "B105:B106"],
    table_range = "B109:I110",
)
show_table(energy_policy_targets_nsw_eir_minimum_storage_capacity)
````

```@raw html
</details>
```

New South Wales Electricity Infrastructure Roadmap — Trajectory of minimum storage capacity target: 1 rows × 8 columns [Energy Policy Targets!B109:I110]

| Financial year | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 |
|:--|--:|--:|--:|--:|--:|--:|--:|
| Storage target (MW) | 0 | 0 | 0 | 0 | 325 | 325 | 2000 |


### Formulation of firming constraint

Text source ranges: title `Energy Policy Targets!B113:B113`; notes none.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_text_17_title =
    read_source_range("Energy Policy Targets", "B113:B113");
````

```@raw html
</details>
```

### Source notes 18

Text source ranges: title `Energy Policy Targets!B116:B116`; notes `Energy Policy Targets!B117:C120`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_text_18_title =
    read_source_range("Energy Policy Targets", "B116:B116");
energy_policy_targets_text_18_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["B117:C120"]];
````

```@raw html
</details>
```

### Long-term energy services agreements (LTESAs)

Text source ranges: title `Energy Policy Targets!B122:B122`; notes `Energy Policy Targets!B123:C125`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_text_19_title =
    read_source_range("Energy Policy Targets", "B122:B122");
energy_policy_targets_text_19_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["B123:C125"]];
````

```@raw html
</details>
```

### New South Wales Renewable Fuels Scheme

Text source ranges: title `Energy Policy Targets!B127:B127`; notes `Energy Policy Targets!B128:C129`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_text_20_title =
    read_source_range("Energy Policy Targets", "B127:B127");
energy_policy_targets_text_20_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["B128:C129"]];
````

```@raw html
</details>
```

### Queensland — Updated Queensland Renewable Energy Target (QRET)

Table set ranges: title `Energy Policy Targets!B134:B134`; notes `Energy Policy Targets!B133:B133`, `Energy Policy Targets!B135:C139`; table `Energy Policy Targets!B141:C144`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_qret = parse_table_set(
    "Energy Policy Targets",
    "Queensland — Updated Queensland Renewable Energy Target (QRET)";
    title_range = "B134:B134",
    note_ranges = ["B133:B133", "B135:C139"],
    table_range = "B141:C144",
)
show_table(energy_policy_targets_qret)
````

```@raw html
</details>
```

Queensland — Updated Queensland Renewable Energy Target (QRET): 3 rows × 2 columns [Energy Policy Targets!B141:C144]

| Financial year | All scenarios |
|:--|--:|
| 2029-30 | 0.5 |
| 2031-32 | 0.7 |
| 2034-35 | 0.8 |


### Formulation

Text source ranges: title `Energy Policy Targets!B146:B146`; notes `Energy Policy Targets!B147:B147`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_text_21_title =
    read_source_range("Energy Policy Targets", "B146:B146");
energy_policy_targets_text_21_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["B147:B147"]];
````

```@raw html
</details>
```

### Source notes 22

Text source ranges: title `Energy Policy Targets!B150:B150`; notes `Energy Policy Targets!B151:B151`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_text_22_title =
    read_source_range("Energy Policy Targets", "B150:B150");
energy_policy_targets_text_22_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["B151:B151"]];
````

```@raw html
</details>
```

### Updated Queensland Renewable Energy Target (QRET) — Trajectory of minimum VRE share of generation (notes table: labels in B156:O156 align by column with the financial years in B154:O154)

Table set ranges: title `Energy Policy Targets!B153:B153`; notes `Energy Policy Targets!B4:B4`, `Energy Policy Targets!B134:B134`, `Energy Policy Targets!B150:B151`, `Energy Policy Targets!B154:O154`, `Energy Policy Targets!B156:O156`; table `Energy Policy Targets!B154:O155`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_qret_minimum_vre_share = parse_table_set(
    "Energy Policy Targets",
    "Updated Queensland Renewable Energy Target (QRET) — Trajectory of minimum VRE share of generation (notes table: labels in B156:O156 align by column with the financial years in B154:O154)";
    title_range = "B153:B153",
    note_ranges = ["B4:B4", "B134:B134", "B150:B151", "B154:O154", "B156:O156"],
    table_range = "B154:O155",
)
show_table(energy_policy_targets_qret_minimum_vre_share)
````

```@raw html
</details>
```

Updated Queensland Renewable Energy Target (QRET) — Trajectory of minimum VRE share of generation (notes table: labels in B156:O156 align by column with the financial years in B154:O154): 1 rows × 14 columns [Energy Policy Targets!B154:O155]

| Value 1 | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| QRET share | 0.25 | 0.2857 | 0.3214 | 0.3571 | 0.3929 | 0.4286 | 0.4643 | 0.5 | 0.6 | 0.7 | 0.7333 | 0.7667 | 0.8 |


### South Australia

Text source ranges: title `Energy Policy Targets!B160:B160`; notes `Energy Policy Targets!B161:C163`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_text_23_title =
    read_source_range("Energy Policy Targets", "B160:B160");
energy_policy_targets_text_23_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["B161:C163"]];
````

```@raw html
</details>
```

### Tasmania

Text source ranges: title `Energy Policy Targets!B167:B167`; notes `Energy Policy Targets!B168:C171`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_text_24_title =
    read_source_range("Energy Policy Targets", "B167:B167");
energy_policy_targets_text_24_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["B168:C171"]];
````

```@raw html
</details>
```

### Tasmania Renewable Energy Target (TRET) — GWh of renewable generation

Table set ranges: title `Energy Policy Targets!C173:C173`; notes `Energy Policy Targets!B3:B3`, `Energy Policy Targets!B168:B171`, `Energy Policy Targets!C171:C171`; table `Energy Policy Targets!B174:C176`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_tret_renewable_generation = parse_table_set(
    "Energy Policy Targets",
    "Tasmania Renewable Energy Target (TRET) — GWh of renewable generation";
    title_range = "C173:C173",
    note_ranges = ["B3:B3", "B168:B171", "C171:C171"],
    table_range = "B174:C176",
)
show_table(energy_policy_targets_tret_renewable_generation)
````

```@raw html
</details>
```

Tasmania Renewable Energy Target (TRET) — GWh of renewable generation: 2 rows × 2 columns [Energy Policy Targets!B174:C176]

| Calendar year | All scenarios |
|--:|--:|
| 2030 | 15750 |
| 2040 | 21000 |


### Formulation of renewable constraint

Text source ranges: title `Energy Policy Targets!B178:B178`; notes none.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_text_25_title =
    read_source_range("Energy Policy Targets", "B178:B178");
````

```@raw html
</details>
```

### Tasmania Renewable Energy Target (TRET) — Generation target (GWh) trajectory for the renewable constraint (notes table: labels in B186:T186 align by column with the financial years in B184:T184)

Table set ranges: title `Energy Policy Targets!B178:B178`; notes `Energy Policy Targets!B4:B4`, `Energy Policy Targets!B168:B171`, `Energy Policy Targets!C171:C171`, `Energy Policy Targets!B181:B182`, `Energy Policy Targets!B184:T184`, `Energy Policy Targets!B186:T186`; table `Energy Policy Targets!B184:T185`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_tret_renewable_constraint = parse_table_set(
    "Energy Policy Targets",
    "Tasmania Renewable Energy Target (TRET) — Generation target (GWh) trajectory for the renewable constraint (notes table: labels in B186:T186 align by column with the financial years in B184:T184)";
    title_range = "B178:B178",
    note_ranges = [
        "B4:B4",
        "B168:B171",
        "C171:C171",
        "B181:B182",
        "B184:T184",
        "B186:T186",
    ],
    table_range = "B184:T185",
)
show_table(energy_policy_targets_tret_renewable_constraint)
````

```@raw html
</details>
```

Tasmania Renewable Energy Target (TRET) — Generation target (GWh) trajectory for the renewable constraint (notes table: labels in B186:T186 align by column with the financial years in B184:T184): 1 rows × 19 columns [Energy Policy Targets!B184:T185]

| Financial year | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Generation target (GWh) | 10775 | 11485.7143 | 12196.4286 | 12907.1429 | 13617.8571 | 14328.5714 | 15039.2857 | 15750 | 16275 | 16800 | 17325 | 17850 | 18375 | 18900 | 19425 | 19950 | 20475 | 21000 |


### Victoria

Text source ranges: title `Energy Policy Targets!B190:B190`; notes none.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_text_26_title =
    read_source_range("Energy Policy Targets", "B190:B190");
````

```@raw html
</details>
```

### Updated Victorian Renewable Energy Target (VRET)

Table set ranges: title `Energy Policy Targets!B192:B192`; notes `Energy Policy Targets!B3:B3`, `Energy Policy Targets!B193:C196`; table `Energy Policy Targets!B198:C201`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_vret = parse_table_set(
    "Energy Policy Targets",
    "Updated Victorian Renewable Energy Target (VRET)";
    title_range = "B192:B192",
    note_ranges = ["B3:B3", "B193:C196"],
    table_range = "B198:C201",
)
show_table(energy_policy_targets_vret)
````

```@raw html
</details>
```

Updated Victorian Renewable Energy Target (VRET): 3 rows × 2 columns [Energy Policy Targets!B198:C201]

| Calendar year | All scenarios |
|--:|--:|
| 2025 | 0.4 |
| 2030 | 0.65 |
| 2035 | 0.95 |


### Formulation of renewable constraint

Text source ranges: title `Energy Policy Targets!B203:B203`; notes none.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_text_27_title =
    read_source_range("Energy Policy Targets", "B203:B203");
````

```@raw html
</details>
```

### Source notes 28

Text source ranges: title `Energy Policy Targets!B208:B208`; notes `Energy Policy Targets!B209:B209`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_text_28_title =
    read_source_range("Energy Policy Targets", "B208:B208");
energy_policy_targets_text_28_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["B209:B209"]];
````

```@raw html
</details>
```

### Updated Victorian Renewable Energy Target (VRET) — Trajectory of minimum VRE share of generation (notes table: labels in B214:M214 align by column with the financial years in B212:M212)

Table set ranges: title `Energy Policy Targets!B211:B211`; notes `Energy Policy Targets!B4:B4`, `Energy Policy Targets!B208:B209`, `Energy Policy Targets!B212:M212`, `Energy Policy Targets!B214:M214`; table `Energy Policy Targets!B212:M213`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_vret_minimum_vre_share = parse_table_set(
    "Energy Policy Targets",
    "Updated Victorian Renewable Energy Target (VRET) — Trajectory of minimum VRE share of generation (notes table: labels in B214:M214 align by column with the financial years in B212:M212)";
    title_range = "B211:B211",
    note_ranges = ["B4:B4", "B208:B209", "B212:M212", "B214:M214"],
    table_range = "B212:M213",
)
show_table(energy_policy_targets_vret_minimum_vre_share)
````

```@raw html
</details>
```

Updated Victorian Renewable Energy Target (VRET) — Trajectory of minimum VRE share of generation (notes table: labels in B214:M214 align by column with the financial years in B212:M212): 1 rows × 12 columns [Energy Policy Targets!B212:M213]

| Financial year | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| VRET share | 0.4 | 0.45 | 0.5 | 0.55 | 0.6 | 0.65 | 0.71 | 0.77 | 0.83 | 0.89 | 0.95 |


### VRET Auctions

Text source ranges: title `Energy Policy Targets!B216:B216`; notes `Energy Policy Targets!B217:C220`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_text_29_title =
    read_source_range("Energy Policy Targets", "B216:B216");
energy_policy_targets_text_29_notes =
    [read_source_range("Energy Policy Targets", cell_range) for cell_range in ["B217:C220"]];
````

```@raw html
</details>
```

### Victorian Energy Storage Target

Table set ranges: title `Energy Policy Targets!B222:B222`; notes `Energy Policy Targets!B3:B3`, `Energy Policy Targets!B223:C225`; table `Energy Policy Targets!B227:C229`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_victorian_energy_storage_target = parse_table_set(
    "Energy Policy Targets",
    "Victorian Energy Storage Target";
    title_range = "B222:B222",
    note_ranges = ["B3:B3", "B223:C225"],
    table_range = "B227:C229",
)
show_table(energy_policy_targets_victorian_energy_storage_target)
````

```@raw html
</details>
```

Victorian Energy Storage Target: 2 rows × 2 columns [Energy Policy Targets!B227:C229]

| Calendar year | All scenarios |
|--:|:--|
| 2030 | 2.6 GW |
| 2035 | 6.3 GW |


### Formulation of storage constraint

Text source ranges: title `Energy Policy Targets!B231:B231`; notes none.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_text_30_title =
    read_source_range("Energy Policy Targets", "B231:B231");
````

```@raw html
</details>
```

### Victorian Energy Storage Target — Storage target (MW) trajectory for the storage constraint (notes table: labels in B239:M239 align by column with the financial years in B237:M237)

Table set ranges: title `Energy Policy Targets!B231:B231`; notes `Energy Policy Targets!B4:B4`, `Energy Policy Targets!B234:B235`, `Energy Policy Targets!B237:M237`, `Energy Policy Targets!B239:M239`; table `Energy Policy Targets!B237:M238`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_victorian_energy_storage_target_storage_constraint = parse_table_set(
    "Energy Policy Targets",
    "Victorian Energy Storage Target — Storage target (MW) trajectory for the storage constraint (notes table: labels in B239:M239 align by column with the financial years in B237:M237)";
    title_range = "B231:B231",
    note_ranges = ["B4:B4", "B234:B235", "B237:M237", "B239:M239"],
    table_range = "B237:M238",
)
show_table(energy_policy_targets_victorian_energy_storage_target_storage_constraint)
````

```@raw html
</details>
```

Victorian Energy Storage Target — Storage target (MW) trajectory for the storage constraint (notes table: labels in B239:M239 align by column with the financial years in B237:M237): 1 rows × 12 columns [Energy Policy Targets!B237:M238]

| Financial year | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Storage target (MW) | 0 | 0 | 650 | 1300 | 1950 | 2600 | 3120 | 3640 | 4160 | 4680 | 6300 |


### Victorian Offshore Wind Target

Table set ranges: title `Energy Policy Targets!B241:B241`; notes `Energy Policy Targets!B3:B3`, `Energy Policy Targets!B242:C244`; table `Energy Policy Targets!B246:C249`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_victorian_offshore_wind_target = parse_table_set(
    "Energy Policy Targets",
    "Victorian Offshore Wind Target";
    title_range = "B241:B241",
    note_ranges = ["B3:B3", "B242:C244"],
    table_range = "B246:C249",
)
show_table(energy_policy_targets_victorian_offshore_wind_target)
````

```@raw html
</details>
```

Victorian Offshore Wind Target: 3 rows × 2 columns [Energy Policy Targets!B246:C249]

| Calendar year | All scenarios |
|--:|:--|
| 2032 | 2.0 GW |
| 2035 | 4.0 GW |
| 2040 | 9.0 GW |


### Formulation of offshore wind constraint

Text source ranges: title `Energy Policy Targets!B251:B251`; notes none.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_text_31_title =
    read_source_range("Energy Policy Targets", "B251:B251");
````

```@raw html
</details>
```

### Victorian Offshore Wind Target — Offshore Wind capacity target (MW) trajectory for the offshore wind constraint (notes table: labels in B259:R259 align by column with the financial years in B257:R257)

Table set ranges: title `Energy Policy Targets!B251:B251`; notes `Energy Policy Targets!B4:B4`, `Energy Policy Targets!B254:B255`, `Energy Policy Targets!B257:R257`, `Energy Policy Targets!B259:R259`; table `Energy Policy Targets!B257:R258`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
energy_policy_targets_victorian_offshore_wind_target_offshore_wind_constraint =
    parse_table_set(
        "Energy Policy Targets",
        "Victorian Offshore Wind Target — Offshore Wind capacity target (MW) trajectory for the offshore wind constraint (notes table: labels in B259:R259 align by column with the financial years in B257:R257)";
        title_range = "B251:B251",
        note_ranges = ["B4:B4", "B254:B255", "B257:R257", "B259:R259"],
        table_range = "B257:R258",
    )
show_table(energy_policy_targets_victorian_offshore_wind_target_offshore_wind_constraint)
````

```@raw html
</details>
```

Victorian Offshore Wind Target — Offshore Wind capacity target (MW) trajectory for the offshore wind constraint (notes table: labels in B259:R259 align by column with the financial years in B257:R257): 1 rows × 17 columns [Energy Policy Targets!B257:R258]

| Financial year | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Offshore Wind capacity target (MW) | 0 | 0 | 0 | 0 | 0 | 0 | 1000 | 2000 | 2667 | 3333 | 4000 | 5000 | 6000 | 7000 | 8000 | 9000 |


## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
