#src # NOTE: Purpose: Identify the source assumptions governing generator ratings and operating limits.
# # Generator operating assumptions
#
# AEMO gives the operating limits of thermal units for time-sequential modelling, such as minimum stable levels, minimum up and down times, and ramp rates.
# They set how low a committed unit can run and how fast it can change output ([2025 IASR, pp. 121–122](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=121)).
#
# ## Where it is published
#
# The inputs and assumptions workbook gives minimum stable levels on [`Coal Min Stable Level`](../../isp2026/reference/sources/inputs_and_assumptions/coal-min-stable-level.md) and [`GPG Min Stable Level`](../../isp2026/reference/sources/inputs_and_assumptions/gpg-min-stable-level.md), and ramp rates on [`Max Ramp Rates`](../../isp2026/reference/sources/inputs_and_assumptions/max-ramp-rates.md).
# Heat rates are on [`Heat rates`](../../isp2026/reference/sources/inputs_and_assumptions/heat-rates.md) and [`Affine Heat rates`](../../isp2026/reference/sources/inputs_and_assumptions/affine-heat-rates.md).
# The [2024 ISP source data](../../isp2024/reference/source-data.md) page lists the 2024 ISP worksheets, which hold minimum up and down times on `Min Up&Down Times`.
#
# ## How ParseISP uses it
#
# ParseISP writes the minimum stable level to `Generator.pmin`, the ramp rates to `rup` and `rdw`, and the minimum up and down times to `up_time` and `down_time`.
# Where an edition's workbook has no minimum up and down times, the build takes them from earlier IASR workbooks, as each edition's preprocessing workflow describes.
# Package mappings fill in values that no AEMO table gives in ready form, and [AEMO ISP source coverage and ownership](coverage-and-ownership.md) lists each one.
# Each edition's preprocessing workflow names the ones its build uses.
