#src # NOTE: Purpose: Explain how AEMO’s named asset inventory becomes the static generation and storage tables.
# # Existing generation and storage
#
# AEMO lists the existing generators and storage of the NEM, and the committed, anticipated, and additional policy-supported projects that will join them, with their location, technology, capacity, and service dates.
# For storage, AEMO also gives properties such as the duration and the round-trip efficiency.
#
# ## Where it is published
#
# The inputs and assumptions workbook gives each unit on [`Existing Gen Data Summary`](../../isp2026/reference/sources/inputs_and_assumptions/existing-gen-data-summary.md), its identifiers and locations on [`Summary Mapping`](../../isp2026/reference/sources/inputs_and_assumptions/summary-mapping.md), and its capacity on [`Maximum capacity`](../../isp2026/reference/sources/inputs_and_assumptions/maximum-capacity.md).
# [`Storage properties`](../../isp2026/reference/sources/inputs_and_assumptions/storage-properties.md) gives the technical properties of each storage technology, and [`Seasonal ratings`](../../isp2026/reference/sources/inputs_and_assumptions/seasonal-ratings.md) gives the ratings by season.
# The [2024 ISP source data](../../isp2024/reference/source-data.md) page lists the 2024 ISP worksheets.
#
# ## How ParseISP uses it
#
# Existing and planned thermal, hydro, and storage assets become `Generator` and `ESS` rows, and identical thermal units at one station share one row whose `n` counts them.
# The solar farms of a subregion share the row `LSPV_<subregion>`, and its wind farms share `WIND_<subregion>`.
# Existing units are in service from the start of the study, and committed and anticipated thermal, hydro, and storage projects start on their commissioning date.
# The capacity of solar and wind farms changes at the start of a financial year.
# The [2026 ISP preprocessing workflow](../../../editions/isp2026-preprocessing.md#Existing-and-planned-projects) gives the rules for each kind of project.
