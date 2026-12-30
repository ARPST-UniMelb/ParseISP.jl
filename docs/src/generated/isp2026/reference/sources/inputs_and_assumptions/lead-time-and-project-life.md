```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/lead_time_and_project_life.jl"
```

# 2026 ISP: Lead time and project life

## What this is

The `Lead time and project life` worksheet gives the shortest time before a new project of each technology can operate (`Lead time and project life!B3`), and the length of its life.
The total lead time is the sum of the development, lead, and construction times, rounded to whole years (`Lead time and project life!B32`).
AEMO counts it from the date of its Generation Information, the list of projects that the ISP uses (`Lead time and project life!B35`).
Onshore wind, batteries, and large-scale solar PV have a development time of 0 because of the existing development activity in these technologies (`Lead time and project life!B30`).
The economic life is the time in which a project pays off its build cost, and the technical life is the time before it needs a refurbishment or retires (`Lead time and project life!B33:B34`).


## How it is read

### Lead times and project lives

The table is in `Lead time and project life!B6:H27`, its title is in `B2:H2`, and its notes are in `B3:H4` and `B28:H35`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
lead_time_and_project_life_lead_times_and_project_lives = parse_table_set(
    "Lead time and project life",
    "Lead times and project lives";
    title_range = "B2:H2",
    note_ranges = ["B3:H4", "B28:H35"],
    table_range = "B6:H27",
)
show_table(lead_time_and_project_life_lead_times_and_project_lives)
````

```@raw html
</details>
```

Lead times and project lives: 21 rows × 7 columns [Lead time and project life!B6:H27] (showing first 10 of 21 rows)

| Technology | Lead time for development (years)1, 2 | Lead time (years)3 | Construction time (years) | Total lead time (years)4,7 | Economic life (years)5 | Technical life (years)6 |
|:--|--:|--:|--:|--:|--:|--:|
| OCGT (small GT) | 2 | 2 | 1.5 | 6 | 25 | 40 |
| OCGT (large GT) | 2 | 2 | 1.1154 | 5 | 25 | 40 |
| CCGT | 2.5 | 1.75 | 1.5 | 6 | 25 | 40 |
| CCGT with CCS | 3 | 1.75 | 2 | 7 | 25 | 40 |
| Biomass | 3 | 1.75 | 1.25 | 6 | 30 | 50 |
| Large scale Solar PV | 0 | 1 | 0.5 | 2 | 30 | 30 |
| Solar Thermal (16hrs storage) | 2.5 | 1.75 | 1.75 | 6 | 30 | 40 |
| Battery storage (1hr storage) | 0 | 1 | 0.8462 | 2 | 20 | 20 |
| Battery storage (2hrs storage) | 0 | 1.2 | 1 | 2 | 20 | 20 |
| Battery storage (4hrs storage) | 0 | 1.4 | 1.1538 | 3 | 20 | 20 |


## How ParseISP uses it

ParseISP uses the technical life of batteries, 20 years, and their annual degradation to calculate the average energy of New Entrant batteries in `ESS_emax_sched` ([Generic BESS energy derating](../../output-tables.md#Generic-BESS-energy-derating)).

## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
