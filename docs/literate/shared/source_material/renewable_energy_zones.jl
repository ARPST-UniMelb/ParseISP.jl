#src # NOTE: Purpose: Explain which REZ assumptions govern modelled generation and network development.
# # Renewable energy zones
#
# A [renewable energy zone (REZ)](../../isp2026/analyses/rez-weather-points.md) is an area with good wind or solar resource where AEMO plans new generation and the network to connect it.
# AEMO gives each REZ an identifier, a name, a NEM region, and an ISP subregion, and sets [build limits and connection costs](../../isp2024/analyses/rez-resource-versus-connection-cost.md) for it.
#
# ## Where it is published
#
# The [`Renewable energy zones`](../../isp2026/reference/sources/inputs_and_assumptions/renewable-energy-zones.md) worksheet of the inputs and assumptions workbook lists the zones.
# [`Build limits - REZs`](../../isp2026/reference/sources/inputs_and_assumptions/build-limits-rezs.md), [`REZ augmentations options`](../../isp2026/reference/sources/inputs_and_assumptions/rez-augmentations-options.md), and [`REZ cost forecasts`](../../isp2026/reference/sources/inputs_and_assumptions/rez-cost-forecasts.md) give their build limits and network costs.
# The generation and storage outlook gives the capacity built in each zone, as [Generation and storage outlook](generation-and-storage-outlook.md) describes.
# The [2024 ISP source data](../../isp2024/reference/source-data.md) page lists the 2024 ISP worksheets.
#
# ## How ParseISP uses it
#
# ParseISP maps each REZ to its ISP subregion and adds its solar and wind capacity to that subregion's `LSPV_<subregion>` and `WIND_<subregion>` rows.
# A REZ identifier can keep its code across editions while its name or boundary changes, so each edition reads its own zone table.
