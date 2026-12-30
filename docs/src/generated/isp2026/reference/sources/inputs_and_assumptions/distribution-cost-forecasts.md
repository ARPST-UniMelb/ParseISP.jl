```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/distribution_cost_forecasts.jl"
```

# 2026 ISP: Distribution cost forecasts

## What this is

The `Distribution cost forecasts` worksheet gives the projected cost of network upgrades that let rooftop PV and customer batteries export more, in real 2025 dollars for each MW.
The costs already include AEMO's projected cost changes from year to year (`Distribution cost forecasts!B3`), so applying an escalation rate again counts them twice.
[`Distribution network`](distribution-network.md) gives how much the existing network can take at no cost, and the MW range in which each cost applies.
[Demand and distributed resources](../../../../shared/source-material/demand-and-distributed-resources.md) explains how ParseISP represents rooftop PV and customer batteries.


## How it is read

### Distribution CER augmentation cost forecast per DNSP (real 2025 dollars)

The table is in `Distribution cost forecasts!B6:AJ84`, its title is in `B5:AJ5`, and its notes are in `B2:B3`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
distribution_cost_forecasts_distribution_cer_augmentation_cost_forecast = parse_table_set(
    "Distribution cost forecasts",
    "Distribution CER augmentation cost forecast per DNSP (real 2025 dollars)";
    title_range = "B5:AJ5",
    note_ranges = ["B2:B3"],
    table_range = "B6:AJ84",
)
show_table(distribution_cost_forecasts_distribution_cer_augmentation_cost_forecast)
````

```@raw html
</details>
```

Distribution CER augmentation cost forecast per DNSP (real 2025 dollars): 78 rows × 34 columns [Distribution cost forecasts!B6:AJ84] (showing first 10 of 78 rows)

| Distributon Network Service Provider | Distribution network upgrade tranche | Scenario | 2024-25 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 | 2054-55 |
|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| Ausgrid | Voltage management optimisation | Slower Growth | 255593.3 | 259968.0524 | 266681.6175 | 269816.2432 | 273462.3379 | 277327.6071 | 281060.0199 | 283540.093 | 285904.9278 | 288793.9204 | 291678.9578 | 293667.4328 | 294393.0319 | 295001.5644 | 295604.2665 | 296191.5151 | 296780.9497 | 297381.1031 | 297989.3669 | 298603.9018 | 299225.1754 | 299853.2468 | 300488.2711 | 301130.3699 | 301779.6934 | 302436.1071 | 303100.0389 | 303771.2827 | 304450.1659 | 305136.6631 | 305830.9763 |
| AusNet | Voltage management optimisation | Slower Growth | 280032.5 | 284825.5554 | 292181.055 | 295615.4059 | 299610.1312 | 303844.9879 | 307934.2848 | 310651.4963 | 313242.4507 | 316407.6818 | 319568.5792 | 321747.1873 | 322542.1664 | 323208.8852 | 323869.2163 | 324512.6162 | 325158.411 | 325815.9496 | 326482.3741 | 327155.6693 | 327836.3475 | 328524.4736 | 329220.2173 | 329923.712 | 330635.1223 | 331354.3006 | 332081.716 | 332817.1423 | 333560.9387 | 334313.0771 | 335073.7788 |
| CitiPower | Voltage management optimisation | Slower Growth | 407320 | 414291.7169 | 424990.6255 | 429986.045 | 435796.5545 | 441956.3461 | 447904.4142 | 451856.7219 | 455625.3829 | 460229.3553 | 464827.0243 | 467995.9088 | 469152.2421 | 470122.0149 | 471082.4965 | 472018.3508 | 472957.6888 | 473914.1085 | 474883.4533 | 475862.7918 | 476852.8691 | 477853.7798 | 478865.7706 | 479889.0357 | 480923.8142 | 481969.8918 | 483027.9505 | 484097.6616 | 485179.5472 | 486273.5667 | 487380.0418 |
| Endeavour Energy | Voltage management optimisation | Slower Growth | 407320 | 414291.7169 | 424990.6255 | 429986.045 | 435796.5545 | 441956.3461 | 447904.4142 | 451856.7219 | 455625.3829 | 460229.3553 | 464827.0243 | 467995.9088 | 469152.2421 | 470122.0149 | 471082.4965 | 472018.3508 | 472957.6888 | 473914.1085 | 474883.4533 | 475862.7918 | 476852.8691 | 477853.7798 | 478865.7706 | 479889.0357 | 480923.8142 | 481969.8918 | 483027.9505 | 484097.6616 | 485179.5472 | 486273.5667 | 487380.0418 |
| Energex | Voltage management optimisation | Slower Growth | 407320 | 414291.7169 | 424990.6255 | 429986.045 | 435796.5545 | 441956.3461 | 447904.4142 | 451856.7219 | 455625.3829 | 460229.3553 | 464827.0243 | 467995.9088 | 469152.2421 | 470122.0149 | 471082.4965 | 472018.3508 | 472957.6888 | 473914.1085 | 474883.4533 | 475862.7918 | 476852.8691 | 477853.7798 | 478865.7706 | 479889.0357 | 480923.8142 | 481969.8918 | 483027.9505 | 484097.6616 | 485179.5472 | 486273.5667 | 487380.0418 |
| Ergon Energy | Voltage management optimisation | Slower Growth | 407320 | 414291.7169 | 424990.6255 | 429986.045 | 435796.5545 | 441956.3461 | 447904.4142 | 451856.7219 | 455625.3829 | 460229.3553 | 464827.0243 | 467995.9088 | 469152.2421 | 470122.0149 | 471082.4965 | 472018.3508 | 472957.6888 | 473914.1085 | 474883.4533 | 475862.7918 | 476852.8691 | 477853.7798 | 478865.7706 | 479889.0357 | 480923.8142 | 481969.8918 | 483027.9505 | 484097.6616 | 485179.5472 | 486273.5667 | 487380.0418 |
| Essential Energy | Voltage management optimisation | Slower Growth | 407320 | 414291.7169 | 424990.6255 | 429986.045 | 435796.5545 | 441956.3461 | 447904.4142 | 451856.7219 | 455625.3829 | 460229.3553 | 464827.0243 | 467995.9088 | 469152.2421 | 470122.0149 | 471082.4965 | 472018.3508 | 472957.6888 | 473914.1085 | 474883.4533 | 475862.7918 | 476852.8691 | 477853.7798 | 478865.7706 | 479889.0357 | 480923.8142 | 481969.8918 | 483027.9505 | 484097.6616 | 485179.5472 | 486273.5667 | 487380.0418 |
| Evoenergy | Voltage management optimisation | Slower Growth | 407320 | 414291.7169 | 424990.6255 | 429986.045 | 435796.5545 | 441956.3461 | 447904.4142 | 451856.7219 | 455625.3829 | 460229.3553 | 464827.0243 | 467995.9088 | 469152.2421 | 470122.0149 | 471082.4965 | 472018.3508 | 472957.6888 | 473914.1085 | 474883.4533 | 475862.7918 | 476852.8691 | 477853.7798 | 478865.7706 | 479889.0357 | 480923.8142 | 481969.8918 | 483027.9505 | 484097.6616 | 485179.5472 | 486273.5667 | 487380.0418 |
| Jemena | Voltage management optimisation | Slower Growth | 407320 | 414291.7169 | 424990.6255 | 429986.045 | 435796.5545 | 441956.3461 | 447904.4142 | 451856.7219 | 455625.3829 | 460229.3553 | 464827.0243 | 467995.9088 | 469152.2421 | 470122.0149 | 471082.4965 | 472018.3508 | 472957.6888 | 473914.1085 | 474883.4533 | 475862.7918 | 476852.8691 | 477853.7798 | 478865.7706 | 479889.0357 | 480923.8142 | 481969.8918 | 483027.9505 | 484097.6616 | 485179.5472 | 486273.5667 | 487380.0418 |
| Powercor | Voltage management optimisation | Slower Growth | 407320 | 414291.7169 | 424990.6255 | 429986.045 | 435796.5545 | 441956.3461 | 447904.4142 | 451856.7219 | 455625.3829 | 460229.3553 | 464827.0243 | 467995.9088 | 469152.2421 | 470122.0149 | 471082.4965 | 472018.3508 | 472957.6888 | 473914.1085 | 474883.4533 | 475862.7918 | 476852.8691 | 477853.7798 | 478865.7706 | 479889.0357 | 480923.8142 | 481969.8918 | 483027.9505 | 484097.6616 | 485179.5472 | 486273.5667 | 487380.0418 |


## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
