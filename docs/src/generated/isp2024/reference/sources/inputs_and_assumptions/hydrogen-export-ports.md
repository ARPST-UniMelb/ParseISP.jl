```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/hydrogen_export_ports.jl"
```

# 2024 ISP: Hydrogen export ports

## What this is

The `Hydrogen export ports` worksheet gives the candidate ports for hydrogen exports.
They apply to every scenario except Progressive Change (`Hydrogen export ports!B2`).


## How it is read

### Export Ports

The table is in `Hydrogen export ports!B9:C14`, its title is in `B4`, and its notes are in `B2`, `B5:B7`, and `B15`.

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


## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
