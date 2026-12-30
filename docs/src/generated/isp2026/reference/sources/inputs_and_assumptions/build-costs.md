```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/build_costs.jl"
```

# 2026 ISP: Build costs

## What this is

The `Build costs` worksheet gives the capital cost of each new-entrant technology in each financial year, in \$/kW and real 2025 dollars.
The costs are overnight costs in low-cost zones (`Locational Cost Factors!B6`), and the cost in another place also needs its factor from [Locational Cost Factors](locational-cost-factors.md) (`Build costs!B5`).
They leave out the cost of the grid connection where [Connection cost](connection-cost.md) gives it (`Build costs!B3`).
They also leave out the network upgrades of a REZ and the extra cost of building more than its resource limit, which [Build limits - REZs](build-limits-rezs.md) gives (`Build costs!B6`).
AEMO adds a [first-of-a-kind premium](first-of-a-kind-premium.md) to four emerging technologies, and the cost of a [hydrogen pipeline](build-cost-hydrogen-pipeline.md) to electrolysers (`Build costs!B76`).
Each row names a GenCost scenario and the ISP scenario that uses its costs, except BOTN - Cethana, whose cost comes from Hydro Tasmania.


## How it is read

### New entrant capital-cost projections (\$/kW, real 2025 dollars)

The table is in `Build costs!B9:AJ73`, its title is in `B2:AJ2`, and its notes are in `B3:AJ7`, `F9:AI10`, `B10`, `B73`, and `B74:AJ77`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
build_costs_new_entrant_capital_cost_projections = parse_table_set(
    "Build costs",
    "New entrant capital-cost projections (\$/kW, real 2025 dollars)";
    title_range = "B2:AJ2",
    note_ranges = ["B3:AJ7", "F9:AI10", "B10:B10", "B73:B73", "B74:AJ77"],
    table_range = "B9:AJ73",
    header_rows = 2,
)
show_table(build_costs_new_entrant_capital_cost_projections)
````

```@raw html
</details>
```

New entrant capital-cost projections (\$/kW, real 2025 dollars): 63 rows × 35 columns [Build costs!B9:AJ73] (showing first 10 of 63 rows)

| Build costs — Technology1 | GenCost Scenario | IASR Scenario | Source | 2 — 2024-25 | 3 — 2025-26 | 4 — 2026-27 | 5 — 2027-28 | 6 — 2028-29 | 7 — 2029-30 | 8 — 2030-31 | 9 — 2031-32 | 10 — 2032-33 | 11 — 2033-34 | 12 — 2034-35 | 13 — 2035-36 | 14 — 2036-37 | 15 — 2037-38 | 16 — 2038-39 | 17 — 2039-40 | 18 — 2040-41 | 19 — 2041-42 | 20 — 2042-43 | 21 — 2043-44 | 22 — 2044-45 | 23 — 2045-46 | 24 — 2046-47 | 25 — 2047-48 | 26 — 2048-49 | 27 — 2049-50 | 28 — 2050-51 | 29 — 2051-52 | 30 — 2052-53 | 31 — 2053-54 | 32 |
|:--|:--|:--|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| OCGT (small GT) | GenCost Current Policies | Slower Growth | CSIRO GenCost 2025-26 Consultation Draft | Not Applicable | 2940 | 2824 | 2716 | 2566 | 2427 | 2296 | 2173 | 2056 | 1946 | 1842 | 1776 | 1747 | 1752 | 1757 | 1762 | 1767 | 1770 | 1773 | 1776 | 1780 | 1783 | 1786 | 1789 | 1792 | 1795 | 1798 | 1801 | 1803 | 1806 | missing |
| OCGT (large GT) | GenCost Current Policies | Slower Growth | CSIRO GenCost 2025-26 Consultation Draft | Not Applicable | 1764 | 1694 | 1629 | 1540 | 1456 | 1377 | 1304 | 1233 | 1167 | 1105 | 1066 | 1048 | 1051 | 1054 | 1057 | 1060 | 1062 | 1064 | 1066 | 1068 | 1070 | 1071 | 1073 | 1075 | 1077 | 1079 | 1081 | 1082 | 1083 | missing |
| CCGT | GenCost Current Policies | Slower Growth | CSIRO GenCost 2025-26 Consultation Draft | Not Applicable | 2497 | 2427 | 2360 | 2298 | 2238 | 2180 | 2124 | 2069 | 2015 | 1962 | 1929 | 1916 | 1922 | 1928 | 1934 | 1939 | 1944 | 1948 | 1952 | 1955 | 1959 | 1963 | 1967 | 1971 | 1974 | 1978 | 1981 | 1984 | 1987 | missing |
| CCGT with CCS | GenCost Current Policies | Slower Growth | CSIRO GenCost 2025-26 Consultation Draft | Not Applicable | 6962 | 6707 | 6463 | 6234 | 6016 | 5807 | 5606 | 5410 | 5220 | 5037 | 4913 | 4842 | 4830 | 4828 | 4835 | 4834 | 4819 | 4794 | 4768 | 4734 | 4693 | 4648 | 4613 | 4585 | 4563 | 4553 | 4545 | 4544 | 4536 | missing |
| Biomass | GenCost Current Policies | Slower Growth | CSIRO GenCost 2025-26 Consultation Draft | Not Applicable | 9016 | 8631 | 8387 | 8287 | 8316 | 8349 | 8381 | 8411 | 8439 | 8467 | 8495 | 8524 | 8553 | 8582 | 8612 | 8638 | 8661 | 8680 | 8700 | 8719 | 8739 | 8758 | 8778 | 8798 | 8818 | 8836 | 8853 | 8869 | 8884 | missing |
| Large scale Solar PV | GenCost Current Policies | Slower Growth | CSIRO GenCost 2025-26 Consultation Draft | Not Applicable | 1621 | 1536 | 1455 | 1379 | 1307 | 1238 | 1173 | 1112 | 1053 | 998 | 946 | 941 | 936 | 930 | 923 | 916 | 910 | 906 | 902 | 898 | 894 | 890 | 887 | 873 | 861 | 849 | 836 | 825 | 798 | missing |
| Solar Thermal (16hrs Storage) | GenCost Current Policies | Slower Growth | CSIRO GenCost 2025-26 Consultation Draft | Not Applicable | 7562 | 7416 | 7306 | 7244 | 7209 | 7197 | 7196 | 7191 | 7121 | 6999 | 6833 | 6699 | 6593 | 6522 | 6477 | 6456 | 6438 | 6428 | 6406 | 6402 | 6381 | 6366 | 6308 | 6232 | 6139 | 6089 | 6050 | 6038 | 6006 | missing |
| Battery storage (1hr storage) | GenCost Current Policies | Slower Growth | CSIRO GenCost 2025-26 Consultation Draft | Not Applicable | 778 | 760 | 747 | 740 | 734 | 717 | 698 | 689 | 676 | 647 | 627 | 611 | 597 | 585 | 573 | 568 | 562 | 558 | 555 | 552 | 550 | 548 | 547 | 545 | 541 | 537 | 538 | 534 | 535 | 536 |
| Battery storage (2hrs storage) | GenCost Current Policies | Slower Growth | CSIRO GenCost 2025-26 Consultation Draft | Not Applicable | 1050 | 1028 | 1010 | 1000 | 994 | 968 | 942 | 926 | 906 | 870 | 844 | 822 | 800 | 782 | 764 | 756 | 748 | 744 | 738 | 734 | 732 | 728 | 726 | 724 | 720 | 716 | 716 | 712 | 712 | missing |
| Battery storage (4hrs storage) | GenCost Current Policies | Slower Growth | CSIRO GenCost 2025-26 Consultation Draft | Not Applicable | 1540 | 1508 | 1484 | 1468 | 1456 | 1420 | 1380 | 1352 | 1320 | 1272 | 1232 | 1196 | 1164 | 1136 | 1108 | 1096 | 1084 | 1076 | 1068 | 1060 | 1056 | 1052 | 1048 | 1048 | 1040 | 1036 | 1036 | 1032 | 1032 | missing |


## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
