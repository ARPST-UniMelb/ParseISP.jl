```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/data_centre_forecasts.jl"
```

# 2026 ISP: Data Centre Forecasts

## What this is

The `Data Centre Forecasts` worksheet gives the annual electricity consumption of existing and new data centres.
AEMO forecasts data centres as part of business demand ([Electricity Demand Forecasting Methodology, p. 9](../../../../../../../data/ISP26/pisp-reports/2025-electricity-demand-forecasting-methodology.pdf#page=9)), so the demand schedules already contain this energy.


## How it is read

### Consultant forecast mapping

The table is in `Data Centre Forecasts!B7:E8`, its title is in `B6:E6`, and its notes are in `B3:B4`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
data_centre_forecasts_consultant_forecast_mapping = parse_table_set(
    "Data Centre Forecasts",
    "Consultant forecast mapping";
    title_range = "B6:E6",
    note_ranges = ["B3:B4"],
    table_range = "B7:E8",
)
show_table(data_centre_forecasts_consultant_forecast_mapping)
````

```@raw html
</details>
```

Consultant forecast mapping: 1 rows × 4 columns [Data Centre Forecasts!B7:E8]

| Value 1 | Slower Growth | Step Change | Accelerated Transition |
|:--|:--|:--|:--|
| Consultant's scenario name | Progressive Change | Step Change | Green Energy Industries |


### Data-centre demand (TWh) — Slower Growth

The table is in `Data Centre Forecasts!B11:AF16`, its title is in `B10:AF10`, and its notes are in `B3:B4`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
data_centre_forecasts_data_centre_demand_slower_growth = parse_table_set(
    "Data Centre Forecasts",
    "Data-centre demand (TWh) — Slower Growth";
    title_range = "B10:AF10",
    note_ranges = ["B3:B4"],
    table_range = "B11:AF16",
)
show_table(data_centre_forecasts_data_centre_demand_slower_growth)
````

```@raw html
</details>
```

Data-centre demand (TWh) — Slower Growth: 5 rows × 31 columns [Data Centre Forecasts!B11:AF16]

| Value 1 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 | 2054-55 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| NSW | 3.2933 | 3.7881 | 4.304 | 4.8472 | 5.4097 | 5.9327 | 6.4397 | 6.8414 | 7.2312 | 7.613 | 8.0726 | 8.4625 | 8.8431 | 9.2144 | 9.5909 | 9.9199 | 10.244 | 10.5733 | 10.9079 | 11.209 | 11.5243 | 11.8254 | 12.1094 | 12.3187 | 12.5276 | 12.7374 | 12.9619 | 13.1614 | 13.3758 | 13.5923 |
| QLD | 0.0856 | 0.0856 | 0.0858 | 0.0856 | 0.0856 | 0.0856 | 0.0858 | 0.0856 | 0.0856 | 0.0856 | 0.0858 | 0.0856 | 0.0856 | 0.0856 | 0.0858 | 0.0856 | 0.0856 | 0.0856 | 0.0858 | 0.0856 | 0.0856 | 0.0856 | 0.0858 | 0.0856 | 0.0856 | 0.0856 | 0.0858 | 0.0856 | 0.0856 | 0.0856 |
| SA | 0.1175 | 0.1175 | 0.1176 | 0.1175 | 0.1176 | 0.1176 | 0.1177 | 0.1176 | 0.1177 | 0.1177 | 0.1178 | 0.1177 | 0.1178 | 0.1178 | 0.1179 | 0.1178 | 0.1179 | 0.1179 | 0.118 | 0.1179 | 0.118 | 0.118 | 0.1181 | 0.118 | 0.1181 | 0.1181 | 0.1182 | 0.1181 | 0.1182 | 0.1182 |
| TAS | 0.0171 | 0.0281 | 0.0391 | 0.05 | 0.0609 | 0.0719 | 0.083 | 0.0938 | 0.1048 | 0.1157 | 0.1268 | 0.1376 | 0.1486 | 0.1595 | 0.1707 | 0.1783 | 0.1836 | 0.1888 | 0.1942 | 0.1992 | 0.2044 | 0.2096 | 0.2151 | 0.22 | 0.2252 | 0.2305 | 0.2359 | 0.2409 | 0.2461 | 0.2513 |
| VIC | 1.0453 | 1.3966 | 1.785 | 2.1635 | 2.5396 | 2.911 | 3.2468 | 3.5182 | 3.6986 | 3.858 | 4.0067 | 4.1662 | 4.33 | 4.4936 | 4.6653 | 4.773 | 4.851 | 4.9141 | 4.9856 | 5.0416 | 5.1052 | 5.1702 | 5.2471 | 5.3069 | 5.3766 | 5.4465 | 5.5246 | 5.587 | 5.6578 | 5.7289 |


### Data-centre demand (TWh) — Step Change

The table is in `Data Centre Forecasts!B19:AF24`, its title is in `B18:AF18`, and its notes are in `B3:B4`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
data_centre_forecasts_data_centre_demand_step_change = parse_table_set(
    "Data Centre Forecasts",
    "Data-centre demand (TWh) — Step Change";
    title_range = "B18:AF18",
    note_ranges = ["B3:B4"],
    table_range = "B19:AF24",
)
show_table(data_centre_forecasts_data_centre_demand_step_change)
````

```@raw html
</details>
```

Data-centre demand (TWh) — Step Change: 5 rows × 31 columns [Data Centre Forecasts!B19:AF24]

| Value 1 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 | 2054-55 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| NSW | 3.3111 | 4.1014 | 5.2829 | 6.5226 | 7.7902 | 9.0184 | 10.0112 | 10.5926 | 11.1722 | 11.7438 | 12.4053 | 12.9729 | 13.5429 | 14.1036 | 14.6834 | 15.181 | 15.65 | 16.0435 | 16.3993 | 16.686 | 17.0018 | 17.3035 | 17.6031 | 17.798 | 18.0074 | 18.2178 | 18.4579 | 18.643 | 18.858 | 19.075 |
| QLD | 0.0857 | 0.0857 | 0.086 | 0.0859 | 0.0859 | 0.086 | 0.0863 | 0.0862 | 0.0863 | 0.0864 | 0.0867 | 0.0866 | 0.0867 | 0.0868 | 0.0871 | 0.0869 | 0.087 | 0.0871 | 0.0875 | 0.0873 | 0.0874 | 0.0875 | 0.0879 | 0.0877 | 0.0878 | 0.0879 | 0.0883 | 0.0881 | 0.0882 | 0.0883 |
| SA | 0.1175 | 0.143 | 0.175 | 0.2068 | 0.2725 | 0.3785 | 0.4852 | 0.5905 | 0.6965 | 0.7687 | 0.8018 | 0.8326 | 0.8644 | 0.8963 | 0.9294 | 0.9602 | 0.9921 | 1.024 | 1.0571 | 1.0878 | 1.1197 | 1.1516 | 1.1847 | 1.2155 | 1.2474 | 1.2793 | 1.3124 | 1.3431 | 1.375 | 1.4069 |
| TAS | 0.0172 | 0.0323 | 0.0486 | 0.0647 | 0.0866 | 0.1151 | 0.1438 | 0.1721 | 0.2006 | 0.2235 | 0.2401 | 0.256 | 0.2722 | 0.2885 | 0.3051 | 0.3178 | 0.3283 | 0.3388 | 0.3497 | 0.3598 | 0.3703 | 0.3807 | 0.3917 | 0.4017 | 0.4122 | 0.4227 | 0.4336 | 0.4437 | 0.4541 | 0.4646 |
| VIC | 1.1611 | 1.5825 | 2.0958 | 2.7235 | 3.5548 | 4.6777 | 5.7766 | 6.7995 | 7.7373 | 8.5976 | 9.3944 | 10.0676 | 10.63 | 11.1923 | 11.7407 | 12.2058 | 12.6567 | 13.0386 | 13.3245 | 13.5123 | 13.6268 | 13.7367 | 13.8791 | 13.9631 | 14.0777 | 14.1924 | 14.336 | 14.4227 | 14.5383 | 14.6542 |


### Data-centre demand (TWh) — Accelerated Transition

The table is in `Data Centre Forecasts!B27:AF32`, its title is in `B26:AF26`, and its notes are in `B3:B4`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
data_centre_forecasts_data_centre_demand_accelerated_transition = parse_table_set(
    "Data Centre Forecasts",
    "Data-centre demand (TWh) — Accelerated Transition";
    title_range = "B26:AF26",
    note_ranges = ["B3:B4"],
    table_range = "B27:AF32",
)
show_table(data_centre_forecasts_data_centre_demand_accelerated_transition)
````

```@raw html
</details>
```

Data-centre demand (TWh) — Accelerated Transition: 5 rows × 31 columns [Data Centre Forecasts!B27:AF32]

| Value 1 | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 | 2054-55 |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| NSW | 3.4266 | 4.2615 | 5.4757 | 6.776 | 8.1856 | 9.6478 | 10.873 | 11.6849 | 12.4948 | 13.2957 | 14.1162 | 14.8629 | 15.6225 | 16.4114 | 17.2359 | 17.9711 | 18.6397 | 19.2294 | 19.7922 | 20.2063 | 20.5841 | 20.9537 | 21.3376 | 21.6292 | 21.9498 | 22.2752 | 22.641 | 22.9417 | 23.2832 | 23.6306 |
| QLD | 0.0858 | 0.0859 | 0.0862 | 0.0861 | 0.0863 | 0.0865 | 0.0869 | 0.0868 | 0.087 | 0.0872 | 0.0876 | 0.0876 | 0.0878 | 0.088 | 0.0884 | 0.0884 | 0.0885 | 0.0887 | 0.0892 | 0.0891 | 0.0893 | 0.0895 | 0.09 | 0.0899 | 0.0901 | 0.0903 | 0.0907 | 0.0907 | 0.0909 | 0.0911 |
| SA | 0.1176 | 0.1431 | 0.1752 | 0.207 | 0.2727 | 0.3788 | 0.4856 | 0.591 | 0.697 | 0.7693 | 0.8025 | 0.8333 | 0.8652 | 0.8972 | 0.9304 | 0.9612 | 0.9931 | 1.0251 | 1.0583 | 1.0891 | 1.121 | 1.153 | 1.1862 | 1.217 | 1.249 | 1.2809 | 1.3141 | 1.3449 | 1.3769 | 1.4088 |
| TAS | 0.0172 | 0.0323 | 0.0486 | 0.0647 | 0.0866 | 0.1151 | 0.1438 | 0.1721 | 0.2006 | 0.2235 | 0.2401 | 0.256 | 0.2722 | 0.2885 | 0.3051 | 0.3178 | 0.3283 | 0.3388 | 0.3497 | 0.3598 | 0.3703 | 0.3807 | 0.3917 | 0.4017 | 0.4122 | 0.4227 | 0.4336 | 0.4437 | 0.4542 | 0.4646 |
| VIC | 1.3072 | 1.8789 | 2.5394 | 3.4043 | 4.2525 | 5.392 | 6.507 | 7.5461 | 8.5001 | 9.3766 | 10.2039 | 10.9376 | 11.5583 | 12.179 | 12.8238 | 13.3917 | 13.9532 | 14.45 | 14.851 | 15.1524 | 15.3813 | 15.6042 | 15.8563 | 16.05 | 16.2729 | 16.4958 | 16.7479 | 16.9416 | 17.1645 | 17.3874 |


## How ParseISP uses it

ParseISP writes the values to `DataCentre_energy_sched`, in TWh per financial year for each region.
The schedule shows how much of the demand comes from data centres ([Annual data-centre energy](../../../../../editions/output-data-model.md#Annual-data-centre-energy)).

## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
