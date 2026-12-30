```@meta
EditURL = "../../../../../../literate/isp2026/reference/sources/inputs_and_assumptions/hydrogen_monthly_profiles.jl"
```

# 2026 ISP: Hydrogen monthly profiles

## What this is

The `Hydrogen monthly profiles` worksheet gives the share of annual hydrogen consumption in each month, for exports and green commodities.
The profiles do not apply to domestic hydrogen, which AEMO assumes is not seasonal (`Hydrogen monthly profiles!B4`).


## How it is read

### NEM monthly hydrogen consumption profiles (%)

The table is in `Hydrogen monthly profiles!B8:AG44`, its title is in `B2:AG2`, and its notes are in `B3:AG6`.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
hydrogen_monthly_profiles_hydrogen_monthly_consumption_profiles = parse_table_set(
    "Hydrogen monthly profiles",
    "NEM monthly hydrogen consumption profiles (%)";
    title_range = "B2:AG2",
    note_ranges = ["B3:AG6"],
    table_range = "B8:AG44",
)
show_table(hydrogen_monthly_profiles_hydrogen_monthly_consumption_profiles)
````

```@raw html
</details>
```

NEM monthly hydrogen consumption profiles (%): 36 rows × 32 columns [Hydrogen monthly profiles!B8:AG44] (showing first 10 of 36 rows)

| Month | Scenario | 2025-26 | 2026-27 | 2027-28 | 2028-29 | 2029-30 | 2030-31 | 2031-32 | 2032-33 | 2033-34 | 2034-35 | 2035-36 | 2036-37 | 2037-38 | 2038-39 | 2039-40 | 2040-41 | 2041-42 | 2042-43 | 2043-44 | 2044-45 | 2045-46 | 2046-47 | 2047-48 | 2048-49 | 2049-50 | 2050-51 | 2051-52 | 2052-53 | 2053-54 | 2054-55 |
|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| January | Slower Growth | 0.0833 | 0.0833 | 0.0833 | 0.0834 | 0.0834 | 0.0835 | 0.0836 | 0.0838 | 0.0839 | 0.0838 | 0.0838 | 0.084 | 0.0844 | 0.0849 | 0.0856 | 0.0861 | 0.0861 | 0.086 | 0.0858 | 0.0855 | 0.0855 | 0.0855 | 0.0855 | 0.0855 | 0.0855 | 0.0855 | 0.0855 | 0.0855 | 0.0855 | 0.0855 |
| February | Slower Growth | 0.0833 | 0.0833 | 0.0833 | 0.0834 | 0.0834 | 0.0834 | 0.0835 | 0.0836 | 0.0836 | 0.0835 | 0.0835 | 0.0836 | 0.0837 | 0.084 | 0.0844 | 0.0847 | 0.0846 | 0.0846 | 0.0845 | 0.0843 | 0.0843 | 0.0843 | 0.0843 | 0.0843 | 0.0843 | 0.0843 | 0.0843 | 0.0843 | 0.0843 | 0.0843 |
| March | Slower Growth | 0.0833 | 0.0833 | 0.0833 | 0.0833 | 0.0833 | 0.0833 | 0.0832 | 0.0831 | 0.083 | 0.083 | 0.083 | 0.0829 | 0.0827 | 0.0826 | 0.0824 | 0.0822 | 0.0821 | 0.0822 | 0.0824 | 0.0823 | 0.0823 | 0.0823 | 0.0823 | 0.0823 | 0.0823 | 0.0823 | 0.0823 | 0.0823 | 0.0823 | 0.0823 |
| April | Slower Growth | 0.0833 | 0.0833 | 0.0833 | 0.0833 | 0.0832 | 0.0831 | 0.083 | 0.0829 | 0.0827 | 0.0827 | 0.0827 | 0.0824 | 0.0821 | 0.0817 | 0.0813 | 0.0808 | 0.0807 | 0.0809 | 0.0812 | 0.0811 | 0.0811 | 0.0811 | 0.0811 | 0.0811 | 0.0811 | 0.0811 | 0.0811 | 0.0811 | 0.0811 | 0.0811 |
| May | Slower Growth | 0.0833 | 0.0833 | 0.0833 | 0.0833 | 0.0832 | 0.0831 | 0.083 | 0.0829 | 0.0828 | 0.0828 | 0.0829 | 0.0826 | 0.0821 | 0.0817 | 0.0813 | 0.0809 | 0.0808 | 0.0811 | 0.0813 | 0.0811 | 0.0811 | 0.0811 | 0.0811 | 0.0811 | 0.0811 | 0.0811 | 0.0811 | 0.0811 | 0.0811 | 0.0811 |
| June | Slower Growth | 0.0833 | 0.0833 | 0.0833 | 0.0833 | 0.0832 | 0.0831 | 0.083 | 0.083 | 0.0831 | 0.0831 | 0.0832 | 0.0828 | 0.0822 | 0.0817 | 0.0816 | 0.0813 | 0.0812 | 0.0815 | 0.0815 | 0.0812 | 0.0812 | 0.0812 | 0.0812 | 0.0812 | 0.0812 | 0.0812 | 0.0812 | 0.0812 | 0.0812 | 0.0812 |
| July | Slower Growth | 0.0833 | 0.0833 | 0.0833 | 0.0833 | 0.0832 | 0.0831 | 0.083 | 0.083 | 0.0832 | 0.0833 | 0.0833 | 0.0829 | 0.0822 | 0.0818 | 0.0817 | 0.0814 | 0.0813 | 0.0817 | 0.0816 | 0.0812 | 0.0812 | 0.0812 | 0.0812 | 0.0812 | 0.0812 | 0.0812 | 0.0812 | 0.0812 | 0.0812 | 0.0812 |
| August | Slower Growth | 0.0833 | 0.0833 | 0.0833 | 0.0833 | 0.0833 | 0.0832 | 0.0832 | 0.0832 | 0.0833 | 0.0834 | 0.0834 | 0.0832 | 0.0829 | 0.0826 | 0.0826 | 0.0824 | 0.0824 | 0.0825 | 0.0825 | 0.0823 | 0.0823 | 0.0823 | 0.0823 | 0.0823 | 0.0823 | 0.0823 | 0.0823 | 0.0823 | 0.0823 | 0.0823 |
| September | Slower Growth | 0.0833 | 0.0833 | 0.0833 | 0.0833 | 0.0834 | 0.0834 | 0.0835 | 0.0834 | 0.0834 | 0.0835 | 0.0835 | 0.0837 | 0.084 | 0.0841 | 0.0839 | 0.084 | 0.0841 | 0.0839 | 0.0839 | 0.0843 | 0.0843 | 0.0843 | 0.0843 | 0.0843 | 0.0843 | 0.0843 | 0.0843 | 0.0843 | 0.0843 | 0.0843 |
| October | Slower Growth | 0.0833 | 0.0833 | 0.0833 | 0.0834 | 0.0834 | 0.0835 | 0.0836 | 0.0836 | 0.0836 | 0.0835 | 0.0835 | 0.0839 | 0.0847 | 0.085 | 0.0848 | 0.085 | 0.0853 | 0.0848 | 0.0848 | 0.0855 | 0.0855 | 0.0855 | 0.0855 | 0.0855 | 0.0855 | 0.0855 | 0.0855 | 0.0855 | 0.0855 | 0.0855 |


## How ParseISP uses it

ParseISP uses these monthly shares to divide annual green-commodities hydrogen demand across calendar months in `Electrolyser_energy_sched` ([Monthly hydrogen energy](../../../../../editions/output-data-model.md#Monthly-hydrogen-energy)).

## Where to go next

- [Inputs and assumptions workbook overview](overview.md)
- [2026 ISP source data index](../../source-data.md)
