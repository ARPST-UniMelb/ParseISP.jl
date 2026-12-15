#src # NOTE: Purpose: Explain how AEMO’s named asset inventory becomes the static generation and storage tables.
# # Existing generation and storage
#
# AEMO lists the existing generators and storage of the NEM, and the committed and anticipated projects that will join them, with their location, technology, capacity, and service dates.
# Storage technologies also have technical properties such as round-trip efficiency and the energy held per MW.
#
# ## Where it is published
#
# The inputs and assumptions workbook gives each unit on [`Existing Gen Data Summary`](../../isp2026/reference/sources/inputs_and_assumptions/existing-gen-data-summary.md), its identifiers and locations on [`Summary Mapping`](../../isp2026/reference/sources/inputs_and_assumptions/summary-mapping.md), and its capacity on [`Maximum capacity`](../../isp2026/reference/sources/inputs_and_assumptions/maximum-capacity.md).
# [`Storage properties`](../../isp2026/reference/sources/inputs_and_assumptions/storage-properties.md) gives the technical properties of each storage technology, and [`Seasonal ratings`](../../isp2026/reference/sources/inputs_and_assumptions/seasonal-ratings.md) gives the ratings by season.
# The [2024 ISP source data](../../isp2024/reference/source-data.md) page lists the 2024 ISP worksheets.
#
# ## How ParseISP uses it
#
# Each existing, committed, or anticipated unit becomes a `Generator` or `ESS` row, with identical thermal units at one station merged into one row whose `n` counts them.
# Existing units are in service from the start of the study, and committed and anticipated projects start on their commissioning date.
# Each edition's preprocessing workflow, such as the [2026 ISP preprocessing workflow](../../../editions/isp2026-preprocessing.md#Existing-and-planned-projects), gives the rules for that edition.
# Package mappings fill in values that no AEMO table gives in ready form, and [AEMO ISP source coverage and ownership](coverage-and-ownership.md) lists each one.
# Each edition's preprocessing workflow names the ones its build uses.
