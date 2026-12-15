```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/demand_and_energy_forecasts.jl"
```

# 2024 ISP: Demand and Energy Forecasts

## What this is

`Demand and Energy Forecasts`. Points readers to AEMO demand and energy forecasts; it does not embed a forecast data table.


## How it is read

### Demand and Energy Forecasts

Text source ranges: title `Demand and Energy Forecasts!B2:B2`; notes none.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
demand_and_energy_forecasts_text_01_title =
    read_source_range("Demand and Energy Forecasts", "B2:B2");
````

```@raw html
</details>
```

### Source notes 2

Text source ranges: title `Demand and Energy Forecasts!B4:B4`; notes `Demand and Energy Forecasts!B5:E6`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
demand_and_energy_forecasts_text_02_title =
    read_source_range("Demand and Energy Forecasts", "B4:B4");
demand_and_energy_forecasts_text_02_notes = [
    read_source_range("Demand and Energy Forecasts", cell_range) for cell_range in ["B5:E6"]
];
````

```@raw html
</details>
```

### Source notes 3

Text source ranges: title `Demand and Energy Forecasts!B8:B8`; notes none.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
demand_and_energy_forecasts_text_03_title =
    read_source_range("Demand and Energy Forecasts", "B8:B8");
````

```@raw html
</details>
```

## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
