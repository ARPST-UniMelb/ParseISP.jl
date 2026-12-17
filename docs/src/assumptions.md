# Assumptions and scope

ParseISP produces structured ISP datasets from configured inputs.
It does not solve a power-system optimisation problem, validate the economic plausibility of the resulting case, or certify that every input matches AEMO's latest published revision.

ParseISP provides a reproducible transformation from its configured ISP sources and mappings to a documented dataset.
The user decides whether the resulting representation and assumptions are valid for a particular study.

## Package boundary

`build_ISP26_datasets` and `build_ISP24_datasets` download or read the ISP inputs, apply ParseISP's parsing and mapping rules, and write static and time-varying tables.
The package does not run economic dispatch, security-constrained unit commitment, capacity expansion, production-cost modelling, or power flow.

The `problem_type = "UC"` value in the problem table names the intended downstream study type.
It does not mean that ParseISP has solved a unit-commitment problem.

## Network representation

ParseISP represents the NEM with one bus for each ISP subregion.
Each bus has one representative coordinate and belongs to a NEM market area, and each edition's Source data page lists the subregions it reads.
This suits aggregated planning studies, but it is not a nodal transmission model and has no intra-subregion topology.

Line rows represent aggregated corridors and augmentation options.
A study that needs detailed AC network constraints, voltage behaviour, or intra-regional congestion must add or substitute a more detailed network model.

## Static reliability treatment

Forced-outage and repair quantities are static fields on the output rows, and ParseISP writes no seasonal or year-by-year outage-rate schedules.
A model that needs time-varying reliability should treat these fields as baseline inputs and add its own temporal outage model.

Generator, ESS, and line outage fields are not uniform across asset classes, so a field in `Generator` is not necessarily in `ESS` or `Line`.

## DER interpretation

The `DER` table is narrower than the general meaning of distributed energy resources.
It holds the demand-side participation and EV rows linked to demand nodes.
Rooftop PV is in `Generator`, and storage is in `ESS`.

## Generator `pmax` is not a capacity-factor denominator for solar and wind

Do not use the static `pmax` or `capacity` of a `Generator` row to compute the capacity factor of solar or wind.
Rooftop PV rows carry the Core capacity of one scenario and financial year, and `Generator_capacity_sched` gives the rooftop PV capacity of the studied scenario and period.
Utility-scale solar and wind rows record only the capacity of existing farms, which the schedules exceed once the outlook's new build is included.
Use each generator's scheduled capacity over the studied period instead.

## Data vintage and external validation

The parser and downloader combine several source vintages, and each edition's Source data page lists the files, selections, keys, fields, and units.
A reproducible study should still archive the exact downloaded files and record their checksums.

Package constants such as bus coordinates, trace-year mappings, generator trace filename exceptions, hydro mappings, and build-out templates are modelling assumptions to review.
Some come directly from cited source material, and others are package mappings that align the published files with ParseISP's schema.
[AEMO ISP source coverage and ownership](generated/shared/source-material/coverage-and-ownership.md) lists every package mapping.

## Where values come from

ParseISP takes each output value from one of three places:

- A **report-defined mapping** encodes a relationship stated in an AEMO report, such as the reference trace sequence.
- A **workbook-derived value** is read from a named worksheet, range, or outlook column.
- A **package default** comes from a ParseISP parameter dictionary and fills a field that the sources leave empty.

[2026 ISP: Known issues in AEMO inputs](generated/isp2026/reference/known-issues-in-aemo-inputs.md) lists the issues found in the AEMO sources and how ParseISP handles each one. These include published values that look wrong, AEMO sources that disagree, and values missing from the sources. ParseISP keeps a value that an official project source shows to be wrong as published.

[AEMO ISP source coverage and ownership](generated/shared/source-material/coverage-and-ownership.md) lists each source selection, parameter file, and mapping family and the page that documents it.
Each edition's Reference and inputs section has the detailed parameter, build-out, and hydro references.

## Practical review checklist

Before using ParseISP output in a downstream study, check these questions:

| Question | Why it matters |
|---|---|
| Which `reftrace`, `poe`, scenario IDs, and schedule tags were used? | They define the time-varying demand and VRE inputs. |
| Were the input files freshly downloaded or reused from an existing `downloadpath`? | Reused inputs may not match the intended source vintage. |
| Are `assets`, CSV, and Arrow settings consistent with the files being consumed? | Some schedule families may be omitted intentionally. |
| Does the study require more network detail than the aggregated ParseISP representation? | ParseISP does not encode detailed nodal topology. |
| Are forced-outage, cost, efficiency, hydro, and build-out constants acceptable for the study? | These values can materially affect downstream optimisation or reliability results. |
| Are schedule values joined to the correct static table and scenario? | Schedule tables are overlays, not standalone assets. |

## See also

- [Domain concepts](concepts.md) explains the aggregated network and the static and schedule data model.
- [2026 ISP: Source data](generated/isp2026/reference/source-data.md) and [2024 ISP: Source data](generated/isp2024/reference/source-data.md) identify each edition's source vintages and selections.
