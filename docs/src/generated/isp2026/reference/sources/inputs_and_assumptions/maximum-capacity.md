```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/maximum_capacity.jl"
```

# 2026 ISP: Maximum capacity

## What this is

The `Maximum capacity` worksheet gives the nameplate capacity of each generator and storage unit, and the unit size of new technologies.
The nameplate capacity is for calculating operating costs, and [`Seasonal ratings`](seasonal-ratings.md) gives the power that is available for dispatch (`Maximum capacity!B3:B4`).
The energy of batteries is before degradation (`Maximum capacity!B743`).
A commissioning date of 1 July 2027 can be AEMO's assumption for a project without a published date (`Maximum capacity!B739`).
Where Marinus Link is built, AEMO adds hydro capacity in Tasmania that the table does not include: 100 MW across the west coast, 150 MW for Tarraleah, and 90 MW for Gordon (`Maximum capacity!B740`).


## How it is read

### Existing, committed, anticipated, and additional generator capacity

The table is in `Maximum capacity!B10:J736`, its title is in `B9:J9`, and its notes are in `B737:J750`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
maximum_capacity_existing_committed_anticipated_and_additional_generator_capacity =
    parse_table_set(
        "Maximum capacity",
        "Existing, committed, anticipated, and additional generator capacity";
        title_range = "B9:J9",
        note_ranges = ["B737:J750"],
        table_range = "B10:J736",
    )
show_table(
    maximum_capacity_existing_committed_anticipated_and_additional_generator_capacity,
)
````

```@raw html
</details>
```

Existing, committed, anticipated, and additional generator capacity: 726 rows × 9 columns [Maximum capacity!B10:J736] (showing first 10 of 726 rows)

| IASR ID | Power Station | Status5 | Technology | Region | Installed capacity (MW) | Storage Capacity (MWh) | Commissioning date | Policy |
|:--|:--|:--|:--|:--|--:|:--|:--|:--|
| BW01 | Bayswater | Existing | Steam Sub Critical | NSW | 660 | missing | missing | missing |
| BW02 | Bayswater | Existing | Steam Sub Critical | NSW | 685 | missing | missing | missing |
| BW03 | Bayswater | Existing | Steam Sub Critical | NSW | 685 | missing | missing | missing |
| BW04 | Bayswater | Existing | Steam Sub Critical | NSW | 685 | missing | missing | missing |
| CALL_B_1 | Callide B | Existing | Steam Sub Critical | QLD | 350 | missing | missing | missing |
| CALL_B_2 | Callide B | Existing | Steam Sub Critical | QLD | 350 | missing | missing | missing |
| CPP_3 | Callide C | Existing | Steam Super Critical | QLD | 424 | missing | missing | missing |
| CPP_4 | Callide C | Existing | Steam Super Critical | QLD | 420 | missing | missing | missing |
| ER01 | Eraring | Existing | Steam Sub Critical | NSW | 720 | missing | missing | missing |
| ER02 | Eraring | Existing | Steam Sub Critical | NSW | 720 | missing | missing | missing |


### New generation technology capacity

AEMO assumes that solar, wind, and storage can be built in steps of 1 MW (`Maximum capacity!L32`), so these technologies have a unit size of 1 MW in this table, except for the 750 MW of `BOTN - Cethana`.

The table is in `Maximum capacity!L10:O31`, and its title is in `L9:O9`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
maximum_capacity_new_generation_technology_capacity = parse_table_set(
    "Maximum capacity",
    "New generation technology capacity";
    title_range = "L9:O9",
    note_ranges = String[],
    table_range = "L10:O31",
)
show_table(maximum_capacity_new_generation_technology_capacity)
````

```@raw html
</details>
```

New generation technology capacity: 21 rows × 4 columns [Maximum capacity!L10:O31] (showing first 10 of 21 rows)

| Technology Type | Unit size (MW) | Number of units | Total plant size (MW) |
|:--|--:|--:|--:|
| OCGT (small GT) | 33.7 | 6 | 202.2 |
| OCGT (large GT) | 265 | 1 | 265 |
| CCGT | 409 | 1 | 409 |
| CCGT with CCS | 409 | 1 | 409 |
| Biomass | 30 | 1 | 30 |
| Large scale Solar PV | 1 | 1 | 1 |
| Solar Thermal (16hrs storage) | 1 | 1 | 1 |
| Battery storage (1hr storage) | 1 | 1 | 1 |
| Battery storage (2hrs storage) | 1 | 1 | 1 |
| Battery storage (4hrs storage) | 1 | 1 | 1 |


## How ParseISP uses it

The installed capacity sets `Generator.capacity` for named thermal and hydro units, and `ESS.capacity` for named batteries and pumped hydro.
The storage capacity sets `ESS.emax`, except for Shoalhaven and Kidston, which have the energy in AEMO's Core outlook.
ParseISP builds Tumut 3 as one pumped-hydro row from other sources ([Tumut 3 and pumped-hydro storage](../../hydro-parameters-and-constants.md#Tumut-3-and-pumped-hydro-storage)).
`Generator_n_sched` and `ESS_n_sched` count a planned unit from its commissioning date.
The capacity of `Dubbo GT` and of named solar and wind farms comes from AEMO's PLEXOS models instead ([Known issues in AEMO inputs](../../known-issues-in-aemo-inputs.md#Generation)).
New thermal units have the unit size of their technology.

## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
