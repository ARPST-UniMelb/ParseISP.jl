```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/dsp.jl"
```

# 2026 ISP: DSP

## What this is

The `DSP` worksheet gives AEMO's forecast of demand-side participation (DSP), the demand reduction that AEMO expects from consumers when prices are high or reserves are low.
Each value is a total, so a price band includes the bands below it, and `Reliability Response` includes all price bands (`DSP!B3` and `B4`).
AEMO's maximum demand forecast is before this reduction (`DSP!B3`).
The summer table labels the columns by financial year and the winter table by calendar year.
The forecast leaves out the NSW Peak Demand Reduction Scheme, because the scheme no longer reduces demand in response to high prices or low reserves.
AEMO includes the scheme's effect in the demand forecast instead (`DSP!B5`).
[Demand-side participation](../../../../shared/source-material/demand-side-participation.md) explains the subject and how ParseISP uses it.


## How it is read

### Summer demand-side participation

The table is in `DSP!B9:AI84`, and its title is in `B7:AI7`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
dsp_summer_demand_side_participation = parse_table_set(
    "DSP",
    "Summer demand-side participation";
    title_range = "B7:AI7",
    note_ranges = String[],
    table_range = "B9:AI84",
)
show_table(dsp_summer_demand_side_participation)
````

```@raw html
</details>
```

Summer demand-side participation: 75 rows × 34 columns [DSP!B9:AI84] (showing first 10 of 75 rows)

| Region | Price band | Scenario | Season | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 | 2054-55 |
|:--|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| NSW | \$300-\$500 | Slower Growth | Summer | 1 | 1 | 1 | 0.93 | 0.94 | 0.96 | 0.99 | 1.01 | 1.02 | 1.03 | 1.05 | 1.06 | 1.08 | 1.09 | 1.11 | 1.12 | 1.13 | 1.14 | 1.16 | 1.18 | 1.19 | 1.21 | 1.22 | 1.24 | 1.24 | 1.26 | 1.28 | 1.3 | 1.31 | 1.33 |
| NSW | \$500-\$7500 | Slower Growth | Summer | 20.97 | 21 | 21.03 | 19.52 | 19.78 | 20.23 | 20.8 | 21.15 | 21.37 | 21.62 | 21.98 | 22.33 | 22.7 | 22.95 | 23.21 | 23.43 | 23.6 | 23.91 | 24.3 | 24.67 | 25.03 | 25.31 | 25.61 | 25.9 | 26.09 | 26.46 | 26.89 | 27.2 | 27.44 | 27.79 |
| NSW | \$7500+ | Slower Growth | Summer | 107.74 | 107.9 | 108.06 | 100.31 | 101.64 | 103.94 | 106.87 | 108.67 | 109.81 | 111.1 | 112.95 | 114.74 | 116.64 | 117.93 | 119.26 | 120.39 | 121.26 | 122.85 | 124.83 | 126.75 | 128.58 | 130.04 | 131.58 | 133.07 | 134.05 | 135.96 | 138.14 | 139.73 | 140.99 | 142.78 |
| NSW | Reliability Response | Slower Growth | Summer | 349.74 | 350.26 | 350.78 | 325.61 | 329.93 | 337.41 | 346.91 | 352.74 | 356.46 | 360.66 | 366.64 | 372.46 | 378.64 | 382.8 | 387.13 | 390.8 | 393.61 | 398.78 | 405.21 | 411.45 | 417.38 | 422.12 | 427.12 | 431.96 | 435.14 | 441.35 | 448.42 | 453.6 | 457.66 | 463.47 |
| NSW | Reliability Response in % of Peak Demand\* | Slower Growth | Summer | 2.52 | 2.52 | 2.52 | 2.52 | 2.52 | 2.52 | 2.52 | 2.52 | 2.52 | 2.52 | 2.52 | 2.52 | 2.52 | 2.52 | 2.52 | 2.52 | 2.52 | 2.52 | 2.52 | 2.52 | 2.52 | 2.52 | 2.52 | 2.52 | 2.52 | 2.52 | 2.52 | 2.52 | 2.52 | 2.52 |
| QLD | \$300-\$500 | Slower Growth | Summer | 29.75 | 29.89 | 29.93 | 30.01 | 27.93 | 28.39 | 28.92 | 29.31 | 29.63 | 30.09 | 30.56 | 31.26 | 31.93 | 32.41 | 33 | 33.37 | 33.75 | 34.15 | 34.64 | 35.13 | 35.52 | 36.04 | 36.4 | 36.97 | 37.45 | 37.9 | 38.24 | 38.47 | 38.77 | 39.04 |
| QLD | \$500-\$7500 | Slower Growth | Summer | 70.26 | 70.59 | 70.7 | 70.88 | 65.97 | 67.04 | 68.3 | 69.23 | 69.98 | 71.06 | 72.16 | 73.82 | 75.42 | 76.55 | 77.94 | 78.8 | 79.7 | 80.66 | 81.81 | 82.97 | 83.9 | 85.12 | 85.96 | 87.32 | 88.45 | 89.5 | 90.31 | 90.85 | 91.57 | 92.19 |
| QLD | \$7500+ | Slower Growth | Summer | 143.58 | 144.26 | 144.47 | 144.84 | 134.81 | 136.99 | 139.58 | 141.47 | 143 | 145.21 | 147.47 | 150.85 | 154.12 | 156.44 | 159.27 | 161.03 | 162.87 | 164.84 | 167.17 | 169.56 | 171.45 | 173.95 | 175.66 | 178.45 | 180.75 | 182.9 | 184.56 | 185.67 | 187.12 | 188.39 |
| QLD | Reliability Response | Slower Growth | Summer | 186.58 | 187.46 | 187.74 | 188.23 | 175.18 | 178.02 | 181.38 | 183.84 | 185.83 | 188.7 | 191.64 | 196.04 | 200.27 | 203.29 | 206.98 | 209.26 | 211.66 | 214.21 | 217.24 | 220.35 | 222.8 | 226.05 | 228.28 | 231.89 | 234.88 | 237.68 | 239.84 | 241.27 | 243.17 | 244.82 |
| QLD | Reliability Response in % of Peak Demand\* | Slower Growth | Summer | 1.69 | 1.69 | 1.69 | 1.69 | 1.69 | 1.69 | 1.69 | 1.69 | 1.69 | 1.69 | 1.69 | 1.69 | 1.69 | 1.69 | 1.69 | 1.69 | 1.69 | 1.69 | 1.69 | 1.69 | 1.69 | 1.69 | 1.69 | 1.69 | 1.69 | 1.69 | 1.69 | 1.69 | 1.69 | 1.69 |


### Winter demand-side participation

The table is in `DSP!B89:AI164`, and its title is in `B87:AI87`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
dsp_winter_demand_side_participation = parse_table_set(
    "DSP",
    "Winter demand-side participation";
    title_range = "B87:AI87",
    note_ranges = String[],
    table_range = "B89:AI164",
)
show_table(dsp_winter_demand_side_participation)
````

```@raw html
</details>
```

Winter demand-side participation: 75 rows × 34 columns [DSP!B89:AI164] (showing first 10 of 75 rows)

| Region | Price band | Scenario | Season | 2026 | 2027 | 2028 | 2029 | 2030 | 2031 | 2032 | 2033 | 2034 | 2035 | 2036 | 2037 | 2038 | 2039 | 2040 | 2041 | 2042 | 2043 | 2044 | 2045 | 2046 | 2047 | 2048 | 2049 | 2050 | 2051 | 2052 | 2053 | 2054 | 2055 |
|:--|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| NSW | \$300-\$500 | Slower Growth | Winter | 1 | 1 | 0.95 | 0.93 | 0.94 | 0.96 | 0.98 | 0.99 | 1 | 1.01 | 1.03 | 1.05 | 1.06 | 1.07 | 1.07 | 1.08 | 1.09 | 1.1 | 1.12 | 1.13 | 1.14 | 1.15 | 1.16 | 1.17 | 1.18 | 1.19 | 1.2 | 1.2 | 1.21 | 1.23 |
| NSW | \$500-\$7500 | Slower Growth | Winter | 20.97 | 21.01 | 19.87 | 19.49 | 19.78 | 20.2 | 20.64 | 20.85 | 21.03 | 21.27 | 21.63 | 21.96 | 22.25 | 22.39 | 22.47 | 22.62 | 22.83 | 23.08 | 23.4 | 23.67 | 23.89 | 24.05 | 24.25 | 24.53 | 24.68 | 24.98 | 25.11 | 25.24 | 25.42 | 25.71 |
| NSW | \$7500+ | Slower Growth | Winter | 107.74 | 107.96 | 102.11 | 100.13 | 101.63 | 103.76 | 106.05 | 107.13 | 108.05 | 109.3 | 111.11 | 112.81 | 114.3 | 115.02 | 115.44 | 116.2 | 117.29 | 118.57 | 120.25 | 121.64 | 122.76 | 123.58 | 124.61 | 126.06 | 126.79 | 128.34 | 129 | 129.66 | 130.6 | 132.08 |
| NSW | Reliability Response | Slower Growth | Winter | 349.74 | 350.45 | 331.47 | 325.05 | 329.91 | 336.82 | 344.25 | 347.76 | 350.76 | 354.81 | 360.68 | 366.19 | 371.04 | 373.38 | 374.72 | 377.21 | 380.75 | 384.91 | 390.35 | 394.85 | 398.5 | 401.15 | 404.51 | 409.2 | 411.57 | 416.62 | 418.74 | 420.9 | 423.95 | 428.77 |
| NSW | Reliability Response in % of Peak Demand\* | Slower Growth | Winter | 2.75 | 2.75 | 2.75 | 2.75 | 2.75 | 2.75 | 2.75 | 2.75 | 2.75 | 2.75 | 2.75 | 2.75 | 2.75 | 2.75 | 2.75 | 2.75 | 2.75 | 2.75 | 2.75 | 2.75 | 2.75 | 2.75 | 2.75 | 2.75 | 2.75 | 2.75 | 2.75 | 2.75 | 2.75 | 2.75 |
| QLD | \$300-\$500 | Slower Growth | Winter | 29.75 | 29.77 | 29.68 | 27.82 | 27.25 | 27.67 | 28.08 | 28.42 | 28.86 | 29.36 | 30.04 | 30.7 | 31.36 | 31.83 | 32.38 | 32.84 | 33.33 | 33.81 | 34.16 | 34.62 | 35.14 | 35.55 | 36.05 | 36.64 | 37.01 | 37.37 | 37.99 | 38.29 | 38.59 | 38.92 |
| QLD | \$500-\$7500 | Slower Growth | Winter | 70.26 | 70.3 | 70.1 | 65.71 | 64.36 | 65.34 | 66.32 | 67.11 | 68.17 | 69.34 | 70.95 | 72.51 | 74.07 | 75.18 | 76.47 | 77.56 | 78.7 | 79.84 | 80.68 | 81.76 | 82.98 | 83.96 | 85.14 | 86.53 | 87.41 | 88.26 | 89.72 | 90.42 | 91.13 | 91.91 |
| QLD | \$7500+ | Slower Growth | Winter | 143.58 | 143.67 | 143.25 | 134.28 | 131.52 | 133.52 | 135.53 | 137.15 | 139.31 | 141.7 | 144.98 | 148.18 | 151.36 | 153.63 | 156.27 | 158.49 | 160.83 | 163.17 | 164.87 | 167.08 | 169.58 | 171.58 | 173.98 | 176.83 | 178.63 | 180.37 | 183.36 | 184.78 | 186.22 | 187.82 |
| QLD | Reliability Response | Slower Growth | Winter | 143.58 | 143.66 | 143.25 | 134.28 | 131.52 | 133.51 | 135.53 | 137.15 | 139.3 | 141.7 | 144.98 | 148.17 | 151.36 | 153.63 | 156.26 | 158.49 | 160.83 | 163.16 | 164.87 | 167.08 | 169.57 | 171.57 | 173.98 | 176.83 | 178.62 | 180.36 | 183.35 | 184.77 | 186.22 | 187.82 |
| QLD | Reliability Response in % of Peak Demand\* | Slower Growth | Winter | 1.67 | 1.67 | 1.67 | 1.67 | 1.67 | 1.67 | 1.67 | 1.67 | 1.67 | 1.67 | 1.67 | 1.67 | 1.67 | 1.67 | 1.67 | 1.67 | 1.67 | 1.67 | 1.67 | 1.67 | 1.67 | 1.67 | 1.67 | 1.67 | 1.67 | 1.67 | 1.67 | 1.67 | 1.67 | 1.67 |


## How ParseISP uses it

The price bands `$300-$500`, `$500-$7500`, and `$7500+` are the `DSP_BAND1` to `DSP_BAND3` rows of `DER`, and `Reliability Response` is the `DSP_BANDRR` row.
ParseISP subtracts the total of the band below, so `DER_pred_sched` gives only the MW that each band adds.
[Demand-side participation price bands](../../../../../editions/isp2026-der.md#Demand-side-participation-price-bands) shows this calculation and gives the price of each band in `DER.cost_red`.

## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
