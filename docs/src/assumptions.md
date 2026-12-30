# Assumptions and scope

ParseISP converts AEMO's ISP files into input tables for power-system models, and does not run a model itself.
The points below limit what a study can conclude from the tables.
This page describes the 2026 ISP. The [2024 ISP overview](editions/isp2024.md#Output-conventions) gives the differences of the 2024 ISP.

## Network

Each ISP subregion is one bus, and the tables contain no network inside a subregion.
AEMO chose the subregions as parts of the network "that allow free-flowing energy through the transmission elements" ([2025 ISP Methodology, p. 13](../../data/ISP26/pisp-reports/2025-isp-methodology.pdf#page=13)).
Each `Line` row is a corridor between two subregions, or an option to expand one.
A study of local congestion, voltage, or AC power flow needs a more detailed network.

!!! warning "Transmission limits of renewable energy zones (REZs) are not yet supported"
    These limits "represent the maximum generation that can be dispatched at any point in time within a REZ" ([2025 ISP Methodology, p. 21](../../data/ISP26/pisp-reports/2025-isp-methodology.pdf#page=21)).
    No ParseISP table contains them yet, so a model that uses only the tables can generate more in a zone than its network can carry.
    AEMO gives the limits in the inputs workbook ([`Build limits - REZs`](generated/isp2026/reference/sources/inputs_and_assumptions/build-limits-rezs.md)).

### Joint transfer limits

AEMO limits the total flow on some pairs of lines, as well as the flow on each line.

!!! warning "Joint transfer limits are not yet supported"
    ParseISP currently gives only the limit of each line, and these limits can add up to more than AEMO's joint limit.
    A model that follows AEMO needs its own constraint on the total flow of each pair.

The table compares AEMO's joint limits with the ParseISP lines added together:

| Lines | Period | AEMO's joint limit, into / out of the region (MW) | ParseISP lines together, into / out of the region (MW) | Source of the joint limit |
| --- | --- | --- | --- | --- |
| South Australia: SNSW–CSA (Project EnergyConnect) and WNV–SESA (Heywood) | Before EnergyConnect Stage 2 | 750 / 700 | 800 / 800 | [`Network capability!K17`](generated/isp2026/reference/sources/inputs_and_assumptions/network-capability.md) |
| | From EnergyConnect Stage 2 | 1,300 / 1,450 | 1,450 / 1,450 | [`Network capability!B63`](generated/isp2026/reference/sources/inputs_and_assumptions/network-capability.md) |
| Tasmania: Basslink and Project Marinus, both TAS–SEV | From Marinus Stage 1 | 978 / 1,344 | 1,228 / 1,344 | [2026 ISP Appendix A5, p. 58](../../data/ISP26/pisp-reports/a5-network-investments.pdf#page=58) |
| | From Marinus Stage 2 | 1,728 / 2,094 | 1,978 / 2,094 | [2026 ISP Appendix A5, p. 59](../../data/ISP26/pisp-reports/a5-network-investments.pdf#page=59) |

The Tasmanian limits assume that "the largest single contingency in Tasmania is effectively limited to 500 MW" ([p. 58](../../data/ISP26/pisp-reports/a5-network-investments.pdf#page=58)).

- **EnergyConnect Stage 2:** ParseISP raises the limit of SNSW–CSA on 1 November 2027, the date in the inputs workbook. AEMO's PLEXOS models raise this limit and the joint limit on 30 November 2027.
- **Accelerated Transition:** AEMO's PLEXOS model raises both South Australian limits by 890 MW on 1 July 2042, when `WNV-SESA Option 1` is built.

## Outages

> "For ISP purposes, the unplanned outage rate assumptions, which incorporate long duration outages, are held constant past the first 10 years." ([2025 Inputs, Assumptions and Scenarios Report, p. 125](../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=125))

Within the first 10 years, AEMO's rates for coal and gas change from year to year.
Black coal generators in NSW have a partial outage 31% of the time in FY2025–26 and 18% of the time in FY2027–28.
AEMO also includes outages of more than five months, which add 0.9% of the time for coal.

!!! warning "Yearly outage rates and long outages are not yet supported"
    ParseISP currently gives each generator, storage, and line one set of outage rates and repair times for all years, without the outages of more than five months.
    For thermal and hydro generators except new entrants, these are AEMO's values for the first year, FY2025–26.
    The [`Generator Reliability Settings`](generated/isp2026/reference/sources/inputs_and_assumptions/generator-reliability-settings.md) sheet gives the rates of the later years and of the long outages.

Solar PV and wind have no outage rate, because their outages "have been considered in the renewable generation profile" (`Generator Reliability Settings!B88`).

## Fuel prices and emissions

AEMO's fuel prices depend on the scenario and the financial year.
In Step Change, the coal price of Eraring falls from \$7.02/GJ in FY2025–26 to \$5.69/GJ in FY2027–28 ([`Fuel Price Summary`](generated/isp2026/reference/sources/inputs_and_assumptions/fuel-price-summary.md)).
The emissions of gas generators also depend on both, because AEMO assumes a different share of biomethane in the gas for each scenario and year ([`GPG emissions reduction - BioM`](generated/isp2026/reference/sources/inputs_and_assumptions/gpg-emissions-reduction-biom.md)).

!!! warning "Fuel price and CO₂ schedules are not yet supported"
    ParseISP currently gives each generator one fuel price (`Generator.cfuel`) and one emissions intensity (`Generator.co2`) for all scenarios and years.
    `cfuel` is the Step Change price of FY2025–26, and the variable cost `Generator.cvar` uses it too.
    The [operating cost tutorial](generated/isp2026/tutorials/operating-cost.md#Other-generators,-years,-and-costs) shows how to get the price and the emissions of another scenario or year.

## Demand response, rooftop PV, and batteries

The `DER` table contains only demand-side participation and the EV charging that can be reduced.
Rooftop PV is in `Generator`, and batteries are in `ESS`.

## Capacity factors of solar and wind

The capacity factor of solar and wind is the output divided by the capacity in `Generator_capacity_sched`.
The static `pmax` and `capacity` columns give a wrong capacity factor, because they leave out solar and wind farms built later, and give rooftop PV for only one scenario and one year.

## Input files

AEMO can replace the files on its website, as it did for the [2024 ISP in June 2026](editions/isp2024.md).
Archive the downloaded files with their checksums, so that the study can be repeated.

## Where values come from

Almost every value comes from an AEMO workbook, model, or report.
A few, such as bus coordinates, come from ParseISP ([2026 ISP: Parameters and mappings](generated/isp2026/reference/parameters-and-mappings.md)).
Where AEMO's 2026 files have missing, doubtful, or conflicting values, [Known issues in AEMO inputs](generated/isp2026/reference/known-issues-in-aemo-inputs.md) says which value ParseISP uses.
