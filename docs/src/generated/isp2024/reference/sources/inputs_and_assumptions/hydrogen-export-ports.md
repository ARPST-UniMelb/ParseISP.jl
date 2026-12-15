```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/hydrogen_export_ports.jl"
```

# 2024 ISP: Hydrogen export ports

## What this is

`Hydrogen export ports`.


## How it is read

### Source notes 1

Text source ranges: title `Hydrogen export ports!B2:B2`; notes none.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
hydrogen_export_ports_text_01_title = read_source_range("Hydrogen export ports", "B2:B2");
````

```@raw html
</details>
```

### Export Ports

Table set ranges: title `Hydrogen export ports!B4:B4`; notes `Hydrogen export ports!B2:B2`, `Hydrogen export ports!B5:B7`, `Hydrogen export ports!B15:B15`; table `Hydrogen export ports!B9:C14`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
hydrogen_export_ports = parse_table_set(
    "Hydrogen export ports",
    "Export Ports";
    title_range = "B4:B4",
    note_ranges = ["B2:B2", "B5:B7", "B15:B15"],
    table_range = "B9:C14",
)
show_table(hydrogen_export_ports)
````

```@raw html
</details>
```

Export Ports: 5 rows × 2 columns [Hydrogen export ports!B9:C14]

| NEM Region | Potential port location |
|:--|:--|
| New South Wales | Newcastle, Port Kembla |
| Queensland | Gladstone, Townsville, Mackay |
| South Australia | Port Bonython, Cape Hardy/Port Spencer |
| Tasmania | Bell Bay |
| Victoria | Geelong, Portland |


### Candidate hydrogen export ports and REZs

Text source ranges: title `Hydrogen export ports!F4:F4`; notes none.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
hydrogen_export_ports_text_03_title = read_source_range("Hydrogen export ports", "F4:F4");
````

```@raw html
</details>
```

### Source notes 2

Text source ranges: title `Hydrogen export ports!F50:F50`; notes none.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
hydrogen_export_ports_text_02_title = read_source_range("Hydrogen export ports", "F50:F50");
````

```@raw html
</details>
```

## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
