#src # NOTE: Purpose: Connect AEMO’s flow paths, seasonal limits, and augmentations to modelled line schedules.
# # Network and transmission assumptions
#
# AEMO represents the NEM as subregions joined by flow paths.
# Each flow path has a forward and a reverse transfer limit for peak demand, typical summer, and winter conditions, and outage rates for transmission elements.
# Candidate augmentation options give the transfer capacity that each network upgrade adds, with its cost and lead time.
#
# ## Where it is published
#
# The inputs and assumptions workbook gives the subregions and reference nodes on [`Network representation`](../../isp2026/reference/sources/inputs_and_assumptions/network-representation.md), the transfer limits on [`Network capability`](../../isp2026/reference/sources/inputs_and_assumptions/network-capability.md), and the outage rates on [`Transmission Reliability`](../../isp2026/reference/sources/inputs_and_assumptions/transmission-reliability.md).
# [`Flow path augmentation options`](../../isp2026/reference/sources/inputs_and_assumptions/flow-path-augmentation-options.md) and [`Flow path cost forecasts`](../../isp2026/reference/sources/inputs_and_assumptions/flow-path-cost-forecasts.md) give the upgrade options and their costs.
# The [2024 ISP source data](../../isp2024/reference/source-data.md) page lists the 2024 ISP worksheets.
#
# ## How ParseISP uses it
#
# Each subregion becomes a `Bus` row, and `Bus.ref` marks each region's reference node.
# Each flow path becomes a `Line` row with static `fwcap` and `rvcap`, and `Line_fwcap_sched` and `Line_rvcap_sched` give the limit on each date as the seasonal state changes, as [Seasonal ratings and timeslices](../../../editions/seasonal-ratings-and-timeslices.md) describes.
# Each upgrade option is its own `Line` row with 0 MW until the generation and storage outlook builds it.
# Package mappings fill in values that no AEMO table gives in ready form, and [AEMO ISP source coverage and ownership](coverage-and-ownership.md) lists each one.
# Each edition's preprocessing workflow names the ones its build uses.
# The [2026 subregional network map](../../isp2026/analyses/network-map.md) combines AEMO's indicative GIS boundaries with the existing reference-substation coordinates and model connectivity, and reproduces the [original AEMO figure](../../isp2026/analyses/network-map.md#Original-AEMO-figure).
