```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/generator_reliability_settings.jl"
```

# 2026 ISP: Generator Reliability Settings

## What this is

`Generator Reliability Settings`. Defines a generators' unplanned outage rate, mean time to repair after an outage, and the derating experienced during a partial outage.
[Generator reliability and retirement](../../../../shared/source-material/generator-reliability-and-retirement.md) explains the subject and how ParseISP uses it.


## How it is read

### Existing generator long-duration outages

Table set ranges: title `Generator Reliability Settings!B9:M9`; notes none; table `Generator Reliability Settings!B10:M16`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
generator_reliability_settings_existing_generator_long_duration_outages = parse_table_set(
    "Generator Reliability Settings",
    "Existing generator long-duration outages";
    title_range = "B9:M9",
    note_ranges = String[],
    table_range = "B10:M16",
)
show_table(generator_reliability_settings_existing_generator_long_duration_outages)
````

```@raw html
</details>
```

Existing generator long-duration outages: 6 rows × 12 columns [Generator Reliability Settings!B10:M16]

| Fuel type | Property | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 |
|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| All Coal Average | Long duration outage factor (%) | 0.0091 | 0.0091 | 0.0091 | 0.0091 | 0.0091 | 0.0091 | 0.0091 | 0.0091 | 0.0091 | 0.0091 |
| All Gas and Liquid Average | Long duration outage factor (%) | 0.0053 | 0.0053 | 0.0053 | 0.0053 | 0.0053 | 0.0053 | 0.0053 | 0.0053 | 0.0053 | 0.0053 |
| Hydro | Long duration outage factor (%) | 0.0021 | 0.0021 | 0.0021 | 0.0021 | 0.0021 | 0.0021 | 0.0021 | 0.0021 | 0.0021 | 0.0021 |
| All Coal Average | Long duration MTTR (Hrs) | 6062.1 | 6062.1 | 6062.1 | 6062.1 | 6062.1 | 6062.1 | 6062.1 | 6062.1 | 6062.1 | 6062.1 |
| All Gas and Liquid Average | Long duration MTTR (Hrs) | 6223.4 | 6223.4 | 6223.4 | 6223.4 | 6223.4 | 6223.4 | 6223.4 | 6223.4 | 6223.4 | 6223.4 |
| Hydro | Long duration MTTR (Hrs) | 4291.6 | 4291.6 | 4291.6 | 4291.6 | 4291.6 | 4291.6 | 4291.6 | 4291.6 | 4291.6 | 4291.6 |


### Existing generator outage rates and MTTR

Table set ranges: title `Generator Reliability Settings!B21:M21`; notes `Generator Reliability Settings!B58:M60`; table `Generator Reliability Settings!B22:M57`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
generator_reliability_settings_existing_generator_outage_rates_and_mttr = parse_table_set(
    "Generator Reliability Settings",
    "Existing generator outage rates and MTTR";
    title_range = "B21:M21",
    note_ranges = ["B58:M60"],
    table_range = "B22:M57",
)
show_table(generator_reliability_settings_existing_generator_outage_rates_and_mttr)
````

```@raw html
</details>
```

Existing generator outage rates and MTTR: 35 rows × 12 columns [Generator Reliability Settings!B22:M57] (showing first 10 of 35 rows)

| Fuel type | Property | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 |
|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Brown Coal | Full outage (% of time) | 0.0792 | 0.091 | 0.0824 | 0.0652 | 0.071 | 0.0686 | 0.0778 | 0.0784 | 0.063 | 0.0623 |
| Black Coal NSW | Full outage (% of time) | 0.0533 | 0.0489 | 0.0472 | 0.0652 | 0.071 | 0.0686 | 0.0778 | 0.0784 | 0.063 | 0.0623 |
| Black Coal QLD | Full outage (% of time) | 0.0927 | 0.0718 | 0.0719 | 0.0652 | 0.071 | 0.0686 | 0.0778 | 0.0784 | 0.063 | 0.0623 |
| All Gas and Liquid Average | Full outage (% of time) | 0.0845 | 0.0866 | 0.0876 | 0.0876 | 0.0864 | 0.0871 | 0.0873 | 0.0874 | 0.088 | 0.0867 |
| Hydro | Full outage (% of time) | 0.0596 | 0.0596 | 0.0596 | 0.0596 | 0.0596 | 0.0596 | 0.0596 | 0.0596 | 0.0596 | 0.0596 |
| Biomass | Full outage (% of time) | 0.04 | 0.04 | 0.04 | 0.04 | 0.04 | 0.04 | 0.04 | 0.04 | 0.04 | 0.04 |
| Batteries | Full outage (% of time) | 0.0284 | 0.0284 | 0.0284 | 0.0284 | 0.0284 | 0.0284 | 0.0284 | 0.0284 | 0.0284 | 0.0284 |
| Brown Coal | Partial outage (% of time) | 0.1551 | 0.1603 | 0.1621 | 0.16 | 0.1621 | 0.1631 | 0.1614 | 0.1636 | 0.1439 | 0.1439 |
| Black Coal NSW | Partial outage (% of time) | 0.3052 | 0.318 | 0.1792 | 0.16 | 0.1621 | 0.1631 | 0.1614 | 0.1636 | 0.1439 | 0.1439 |
| Black Coal QLD | Partial outage (% of time) | 0.2044 | 0.1887 | 0.1887 | 0.16 | 0.1621 | 0.1631 | 0.1614 | 0.1636 | 0.1439 | 0.1439 |


### New entrant reliability settings

Table set ranges: title `Generator Reliability Settings!B62:H62`; notes `Generator Reliability Settings!B85:H90`; table `Generator Reliability Settings!B63:H84`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
generator_reliability_settings_new_entrant_reliability_settings = parse_table_set(
    "Generator Reliability Settings",
    "New entrant reliability settings";
    title_range = "B62:H62",
    note_ranges = ["B85:H90"],
    table_range = "B63:H84",
)
show_table(generator_reliability_settings_new_entrant_reliability_settings)
````

```@raw html
</details>
```

New entrant reliability settings: 21 rows × 4 columns [Generator Reliability Settings!B63:H84] (showing first 10 of 21 rows)

| Fuel type | Full outage (% of time) | Full outage MTTR (hrs) | notes |
|:--|--:|--:|:--|
| OCGT (small GT) | 0.02 | 75 | missing |
| OCGT (large GT) | 0.02 | 22 | missing |
| CCGT | 0.035 | 54 | missing |
| CCGT with CCS | 0.035 | 54 | missing |
| Biomass | 0.04 | 22 | missing |
| Battery storage (1hr storage) | 0.015 | 48 | missing |
| Battery storage (2hrs storage) | 0.015 | 48 | missing |
| Battery storage (4hrs storage) | 0.015 | 48 | missing |
| Battery storage (8hrs storage) | 0.015 | 48 | missing |
| Large scale Solar PV | missing | missing | See footnote |


## How ParseISP uses it

`static`. Read by `read_isp2026_generator_reliability_outage_rates`, `read_isp2026_generator_reliability_new_entrants`.

## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
