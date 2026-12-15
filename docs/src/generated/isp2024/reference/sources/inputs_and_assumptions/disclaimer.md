```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/disclaimer.jl"
```

# 2024 ISP: Disclaimer

## What this is

`Disclaimer`. States the workbook purpose, limitations, and conditions of use.


## How it is read

### Disclaimer

Text source ranges: title `Disclaimer!B2:B2`; notes none.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
disclaimer_text_01_title = read_source_range("Disclaimer", "B2:B2");
````

```@raw html
</details>
```

### Source notes 2

Text source ranges: title `Disclaimer!B4:B4`; notes `Disclaimer!B5:B5`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
disclaimer_text_02_title = read_source_range("Disclaimer", "B4:B4");
disclaimer_text_02_notes =
    [read_source_range("Disclaimer", cell_range) for cell_range in ["B5:B5"]];
````

```@raw html
</details>
```

### Source notes 3

Text source ranges: title `Disclaimer!B7:B7`; notes `Disclaimer!B8:B9`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
disclaimer_text_03_title = read_source_range("Disclaimer", "B7:B7");
disclaimer_text_03_notes =
    [read_source_range("Disclaimer", cell_range) for cell_range in ["B8:B9"]];
````

```@raw html
</details>
```

### Source notes 4

Text source ranges: title `Disclaimer!B11:B11`; notes `Disclaimer!B12:B14`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
disclaimer_text_04_title = read_source_range("Disclaimer", "B11:B11");
disclaimer_text_04_notes =
    [read_source_range("Disclaimer", cell_range) for cell_range in ["B12:B14"]];
````

```@raw html
</details>
```

### Source notes 5

Text source ranges: title `Disclaimer!B16:B16`; notes `Disclaimer!B17:B17`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
disclaimer_text_05_title = read_source_range("Disclaimer", "B16:B16");
disclaimer_text_05_notes =
    [read_source_range("Disclaimer", cell_range) for cell_range in ["B17:B17"]];
````

```@raw html
</details>
```

### Source notes 6

Text source ranges: title `Disclaimer!B19:B19`; notes `Disclaimer!B20:B21`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
disclaimer_text_06_title = read_source_range("Disclaimer", "B19:B19");
disclaimer_text_06_notes =
    [read_source_range("Disclaimer", cell_range) for cell_range in ["B20:B21"]];
````

```@raw html
</details>
```

### Source notes 7

Text source ranges: title `Disclaimer!B23:B23`; notes `Disclaimer!B24:B24`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
disclaimer_text_07_title = read_source_range("Disclaimer", "B23:B23");
disclaimer_text_07_notes =
    [read_source_range("Disclaimer", cell_range) for cell_range in ["B24:B24"]];
````

```@raw html
</details>
```

### Source notes 8

Text source ranges: title `Disclaimer!B26:B26`; notes `Disclaimer!B27:B30`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
disclaimer_text_08_title = read_source_range("Disclaimer", "B26:B26");
disclaimer_text_08_notes =
    [read_source_range("Disclaimer", cell_range) for cell_range in ["B27:B30"]];
````

```@raw html
</details>
```

## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
