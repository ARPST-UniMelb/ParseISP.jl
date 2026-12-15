```@meta
EditURL = "../../../../../../literate/isp2024/reference/sources/inputs_and_assumptions/coal_and_biomass_price.jl"
```

# 2024 ISP: Coal and Biomass price

## What this is

`Coal and Biomass price`. Coal fuel price for each coal generator.


## How it is read

### Price-source description

Text source ranges: title `Coal and Biomass price!B2:B2`; notes `Coal and Biomass price!B3:C4`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
coal_and_biomass_price_description_title =
    read_source_range("Coal and Biomass price", "B2:B2");
coal_and_biomass_price_description_notes =
    [read_source_range("Coal and Biomass price", cell_range) for cell_range in ["B3:C4"]];
````

```@raw html
</details>
```

### Consultant scenario mapping from modelling scenario to fuel cost scenario

Table set ranges: title `Coal and Biomass price!H4:K4`; notes none; table `Coal and Biomass price!H5:K6`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
coal_and_biomass_price_mapping = parse_table_set(
    "Coal and Biomass price",
    "consultant scenario mapping from modelling scenario to fuel cost scenario";
    title_range = "H4:K4",
    note_ranges = String[],
    table_range = "H5:K6",
)
show_table(coal_and_biomass_price_mapping)
````

```@raw html
</details>
```

consultant scenario mapping from modelling scenario to fuel cost scenario: 1 rows × 4 columns [Coal and Biomass price!H5:K6]

| Value 1 | Progressive Change | Step Change | Green Energy Exports |
|:--|:--|:--|:--|
| Fuel Cost Scenario | High price | Central | Low price |


### Modelling-scenario label

Source block: role `helper`; range `Coal and Biomass price!B6:B6`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
coal_and_biomass_price_scenario_label = read_source_range("Coal and Biomass price", "B6:B6");
````

```@raw html
</details>
```

### Coal price (\$/GJ, real 2023 dollars) — Progressive Change

Table set ranges: title `Coal and Biomass price!B8:B8`; notes `Coal and Biomass price!B2:B4`; table `Coal and Biomass price!A9:AI24`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
coal_and_biomass_price_progressive_change = parse_table_set(
    "Coal and Biomass price",
    "Coal price (\\\$/GJ, real 2023 dollars) — Progressive Change";
    title_range = "B8:B8",
    note_ranges = ["B2:B4"],
    table_range = "A9:AI24",
)
show_table(coal_and_biomass_price_progressive_change)
````

```@raw html
</details>
```

Coal price (\$/GJ, real 2023 dollars) — Progressive Change: 15 rows × 35 columns [Coal and Biomass price!A9:AI24] (showing first 10 of 15 rows)

| Value 1 | Generator | Coal Price Scenario | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Progressive Change | Bayswater | High Price | 2.0055 | 2.0391 | 1.9893 | 1.9476 | 3.846 | 3.8256 | 3.8098 | 3.8047 | 3.7803 | 3.7544 | 3.7272 | 3.6993 | 3.6711 | 3.6419 | 3.612 | 3.5809 | 3.5489 | 3.5672 | 3.558 | 3.521 | 3.4833 | 3.4451 | 3.4358 | 3.4358 | 3.4358 | 3.4358 | 3.4358 | 3.4358 | 3.4358 | 3.4358 | 3.4358 | 3.4358 |
| Progressive Change | Eraring | High Price | 11.2679 | 4.3839 | 5.2906 | 4.2375 | 4.1575 | 4.1355 | 4.1184 | 4.0951 | 4.0693 | 4.0418 | 4.0129 | 3.9827 | 3.9511 | 3.9182 | 3.8841 | 3.8489 | 3.8127 | 3.7755 | 3.7374 | 3.6986 | 3.659 | 3.6189 | 3.6091 | 3.6091 | 3.6091 | 3.6091 | 3.6091 | 3.6091 | 3.6091 | 3.6091 | 3.6091 | 3.6091 |
| Progressive Change | Mt Piper | High Price | 4.0486 | 4.1342 | 5.2906 | 4.2375 | 4.1575 | 4.1355 | 4.1184 | 4.0951 | 4.0693 | 4.0418 | 4.0129 | 3.9827 | 3.9511 | 3.9182 | 3.8841 | 3.8489 | 3.8127 | 3.7755 | 3.7374 | 3.6986 | 3.659 | 3.6189 | 3.6091 | 3.6091 | 3.6091 | 3.6091 | 3.6091 | 3.6091 | 3.6091 | 3.6091 | 3.6091 | 3.6091 |
| Progressive Change | Vales Point B | High Price | 10.0588 | 3.8886 | 4.7617 | 3.8518 | 3.7666 | 3.7315 | 3.7157 | 3.6928 | 3.6728 | 3.6525 | 3.6299 | 3.6061 | 3.5878 | 3.5699 | 3.5552 | 3.5375 | 3.5188 | 3.5084 | 3.485 | 3.4488 | 3.4119 | 3.3744 | 3.3653 | 3.3653 | 3.3653 | 3.3653 | 3.3653 | 3.3653 | 3.3653 | 3.3653 | 3.3653 | 3.3653 |
| Progressive Change | Callide B | High Price | 2.3084 | 2.3197 | 2.3264 | 2.3272 | 2.3279 | 2.3287 | 2.3294 | 2.3302 | 2.3309 | 2.3317 | 2.3324 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 |
| Progressive Change | Callide C | High Price | 2.3084 | 2.3197 | 2.3264 | 2.3272 | 2.3279 | 2.3287 | 2.3294 | 2.3302 | 2.3309 | 2.3317 | 2.3324 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 |
| Progressive Change | Gladstone | High Price | 9.0353 | 3.814 | 4.5017 | 3.703 | 3.6423 | 3.6256 | 3.6126 | 3.595 | 3.5754 | 3.5546 | 3.5327 | 3.5097 | 3.4857 | 3.4608 | 3.4349 | 3.4082 | 3.3807 | 3.3525 | 3.3237 | 3.2942 | 3.2642 | 3.2338 | 3.2029 | 3.1723 | 3.1421 | 3.1123 | 3.1073 | 3.1073 | 3.1073 | 3.1073 | 3.1073 | 3.1073 |
| Progressive Change | Kogan Creek | High Price | 1.566 | 1.5702 | 1.5775 | 1.5863 | 1.5951 | 1.6092 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 |
| Progressive Change | Millmerran | High Price | 1.4327 | 1.4316 | 1.4408 | 1.4524 | 1.4643 | 1.4801 | 1.4794 | 1.4704 | 1.4717 | 1.4723 | 1.4727 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 |
| Progressive Change | Stanwell | High Price | 7.4587 | 3.4906 | 4.0132 | 3.4062 | 3.3601 | 3.3474 | 3.3376 | 3.3242 | 3.3092 | 3.2934 | 3.2768 | 3.2593 | 3.2411 | 3.2221 | 3.2025 | 3.1822 | 3.1613 | 3.1399 | 3.118 | 3.0956 | 3.0728 | 3.0496 | 3.0454 | 3.0454 | 3.0454 | 3.0454 | 3.0454 | 3.0454 | 3.0454 | 3.0454 | 3.0454 | 3.0454 |


### Coal price (\$/GJ, real 2023 dollars) — Step Change

Table set ranges: title `Coal and Biomass price!B26:B26`; notes `Coal and Biomass price!B2:B4`; table `Coal and Biomass price!A27:AI42`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
coal_and_biomass_price_step_change = parse_table_set(
    "Coal and Biomass price",
    "Coal price (\\\$/GJ, real 2023 dollars) — Step Change";
    title_range = "B26:B26",
    note_ranges = ["B2:B4"],
    table_range = "A27:AI42",
)
show_table(coal_and_biomass_price_step_change)
````

```@raw html
</details>
```

Coal price (\$/GJ, real 2023 dollars) — Step Change: 15 rows × 35 columns [Coal and Biomass price!A27:AI42] (showing first 10 of 15 rows)

| Value 1 | Generator | Coal Price Scenario | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Step Change | Bayswater | Central | 1.9824 | 2.0062 | 1.9561 | 1.9145 | 3.6295 | 3.6097 | 3.5906 | 3.5858 | 3.5121 | 3.3269 | 3.1309 | 2.9601 | 2.8703 | 2.8159 | 2.7335 | 2.6516 | 2.5702 | 2.5482 | 2.537 | 2.537 | 2.537 | 2.537 | 2.537 | 2.537 | 2.537 | 2.537 | 2.537 | 2.537 | 2.537 | 2.537 | 2.537 | 2.537 |
| Step Change | Eraring | Central | 9.6928 | 4.3821 | 4.16 | 4.0067 | 3.9649 | 3.9433 | 3.9224 | 3.8984 | 3.8197 | 3.6197 | 3.4078 | 3.2218 | 3.1227 | 3.0608 | 2.967 | 2.8738 | 2.7811 | 2.6891 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 |
| Step Change | Mt Piper | Central | 3.7259 | 3.6285 | 4.16 | 4.0067 | 3.9649 | 3.9433 | 3.9224 | 3.8984 | 3.8197 | 3.6197 | 3.4078 | 3.2218 | 3.1227 | 3.0608 | 2.967 | 2.8738 | 2.7811 | 2.6891 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 |
| Step Change | Vales Point B | Central | 8.9865 | 4.1193 | 3.9721 | 3.8718 | 3.8685 | 3.875 | 3.8709 | 3.8609 | 3.7963 | 3.6099 | 3.4104 | 3.2357 | 3.1473 | 3.1082 | 3.0487 | 2.9893 | 2.9298 | 2.8703 | 2.8406 | 2.8406 | 2.8406 | 2.8406 | 2.8406 | 2.8406 | 2.8406 | 2.8406 | 2.8406 | 2.8406 | 2.8406 | 2.8406 | 2.8406 | 2.8406 |
| Step Change | Callide B | Central | 2.3084 | 2.3197 | 2.3264 | 2.3272 | 2.3279 | 2.3287 | 2.3294 | 2.3302 | 2.3309 | 2.3317 | 2.3324 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 |
| Step Change | Callide C | Central | 2.3084 | 2.3197 | 2.3264 | 2.3272 | 2.3279 | 2.3287 | 2.3294 | 2.3302 | 2.3309 | 2.3317 | 2.3324 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 |
| Step Change | Gladstone | Central | 7.8406 | 3.8127 | 3.6442 | 3.5279 | 3.4962 | 3.4798 | 3.464 | 3.4457 | 3.3861 | 3.2344 | 3.1698 | 3.1488 | 3.1278 | 3.0839 | 3.0172 | 2.9505 | 2.8837 | 2.817 | 2.7836 | 2.7836 | 2.7836 | 2.7836 | 2.7836 | 2.7836 | 2.7836 | 2.7836 | 2.7836 | 2.7836 | 2.7836 | 2.7836 | 2.7836 | 2.7836 |
| Step Change | Kogan Creek | Central | 1.566 | 1.5702 | 1.5775 | 1.5863 | 1.5951 | 1.6092 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 |
| Step Change | Millmerran | Central | 1.4327 | 1.4316 | 1.4408 | 1.4524 | 1.4643 | 1.4801 | 1.4794 | 1.4704 | 1.4717 | 1.4723 | 1.4727 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 |
| Step Change | Stanwell | Central | 6.5508 | 3.4896 | 3.3615 | 3.2732 | 3.2491 | 3.2366 | 3.2246 | 3.2107 | 3.1654 | 3.0501 | 2.9295 | 2.8287 | 2.7444 | 2.6757 | 2.6203 | 2.5755 | 2.5395 | 2.5108 | 2.4875 | 2.4661 | 2.4456 | 2.4262 | 2.4077 | 2.4057 | 2.4057 | 2.4057 | 2.4057 | 2.4057 | 2.4057 | 2.4057 | 2.4057 | 2.4057 |


### Coal price (\$/GJ, real 2023 dollars) — Green Energy Exports

Table set ranges: title `Coal and Biomass price!B44:B44`; notes `Coal and Biomass price!B2:B4`; table `Coal and Biomass price!A45:AI60`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
coal_and_biomass_price_green_energy_exports = parse_table_set(
    "Coal and Biomass price",
    "Coal price (\\\$/GJ, real 2023 dollars) — Green Energy Exports";
    title_range = "B44:B44",
    note_ranges = ["B2:B4"],
    table_range = "A45:AI60",
)
show_table(coal_and_biomass_price_green_energy_exports)
````

```@raw html
</details>
```

Coal price (\$/GJ, real 2023 dollars) — Green Energy Exports: 15 rows × 35 columns [Coal and Biomass price!A45:AI60] (showing first 10 of 15 rows)

| Value 1 | Generator | Coal Price Scenario | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Green Energy Exports | Bayswater | Low price | 1.9824 | 2.0062 | 1.9561 | 1.9145 | 3.0484 | 3.0074 | 2.9855 | 2.9817 | 2.9628 | 2.9444 | 2.9237 | 2.8964 | 2.8703 | 2.8159 | 2.7335 | 2.6516 | 2.5702 | 2.5482 | 2.537 | 2.537 | 2.537 | 2.537 | 2.537 | 2.537 | 2.537 | 2.537 | 2.537 | 2.537 | 2.537 | 2.537 | 2.537 | 2.537 |
| Green Energy Exports | Eraring | Low price | 9.5273 | 4.4702 | 4.096 | 3.4804 | 3.3301 | 3.2853 | 3.2614 | 3.2415 | 3.2222 | 3.2035 | 3.1823 | 3.1525 | 3.1227 | 3.0608 | 2.967 | 2.8738 | 2.7811 | 2.6891 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 |
| Green Energy Exports | Mt Piper | Low price | 3.7259 | 3.6285 | 4.096 | 3.4804 | 3.3301 | 3.2853 | 3.2614 | 3.2415 | 3.2222 | 3.2035 | 3.1823 | 3.1525 | 3.1227 | 3.0608 | 2.967 | 2.8738 | 2.7811 | 2.6891 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 | 2.6433 |
| Green Energy Exports | Vales Point B | Low price | 8.8331 | 4.2021 | 3.911 | 3.3632 | 3.2491 | 3.2284 | 3.2186 | 3.2104 | 3.2025 | 3.1949 | 3.1848 | 3.166 | 3.1473 | 3.1082 | 3.0487 | 2.9893 | 2.9298 | 2.8703 | 2.8406 | 2.8406 | 2.8406 | 2.8406 | 2.8406 | 2.8406 | 2.8406 | 2.8406 | 2.8406 | 2.8406 | 2.8406 | 2.8406 | 2.8406 | 2.8406 |
| Green Energy Exports | Callide B | Low price | 2.3084 | 2.3197 | 2.3264 | 2.3272 | 2.3279 | 2.3287 | 2.3294 | 2.3302 | 2.3309 | 2.3317 | 2.3324 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 |
| Green Energy Exports | Callide C | Low price | 2.3084 | 2.3197 | 2.3264 | 2.3272 | 2.3279 | 2.3287 | 2.3294 | 2.3302 | 2.3309 | 2.3317 | 2.3324 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 | 2.3328 |
| Green Energy Exports | Gladstone | Low price | 7.6869 | 3.8512 | 3.5675 | 3.1005 | 3.0973 | 3.1306 | 3.1668 | 3.2037 | 3.2119 | 3.1908 | 3.1698 | 3.1488 | 3.1278 | 3.0839 | 3.0172 | 2.9505 | 2.8837 | 2.817 | 2.7836 | 2.7836 | 2.7836 | 2.7836 | 2.7836 | 2.7836 | 2.7836 | 2.7836 | 2.7836 | 2.7836 | 2.7836 | 2.7836 | 2.7836 | 2.7836 |
| Green Energy Exports | Kogan Creek | Low price | 1.566 | 1.5702 | 1.5775 | 1.5863 | 1.5951 | 1.6092 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 | 1.6188 |
| Green Energy Exports | Millmerran | Low price | 1.4327 | 1.4316 | 1.4408 | 1.4524 | 1.4643 | 1.4801 | 1.4794 | 1.4704 | 1.4717 | 1.4723 | 1.4727 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 | 1.4726 |
| Green Energy Exports | Stanwell | Low price | 6.4249 | 3.5099 | 3.2942 | 2.9394 | 2.753 | 2.6569 | 2.6093 | 2.5772 | 2.5541 | 2.5387 | 2.527 | 2.5155 | 2.5042 | 2.493 | 2.4819 | 2.471 | 2.4602 | 2.4495 | 2.4393 | 2.4296 | 2.4205 | 2.412 | 2.4057 | 2.4057 | 2.4057 | 2.4057 | 2.4057 | 2.4057 | 2.4057 | 2.4057 | 2.4057 | 2.4057 |


### Biomass price — All scenarios (No updates)

Table set ranges: title `Coal and Biomass price!B63:B63`; notes `Coal and Biomass price!B4:B4`; table `Coal and Biomass price!B64:AI67`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
coal_and_biomass_price_all_scenarios = parse_table_set(
    "Coal and Biomass price",
    "Biomass price — All scenarios (No updates)";
    title_range = "B63:B63",
    note_ranges = ["B4:B4"],
    table_range = "B64:AI67",
)
show_table(coal_and_biomass_price_all_scenarios)
````

```@raw html
</details>
```

Biomass price — All scenarios (No updates): 3 rows × 34 columns [Coal and Biomass price!B64:AI67]

| Biomass price | Price Scenario | 2022-23 | 2023-24 | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 |
|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Biomass | Central | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 |
| Biomass | Low Price | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 |
| Biomass | High Price | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 | 0.6243 |


## Where to go next

- [2024 ISP source data index](../../source-data.md)
- [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
