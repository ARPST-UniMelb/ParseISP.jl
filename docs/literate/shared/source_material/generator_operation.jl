#src # NOTE: Purpose: Identify the source assumptions governing generator ratings and operating limits.
# # Generator operating assumptions
#
# AEMO gives operating limits for thermal units, such as minimum stable levels and ramp rates.
# AEMO's time-sequential models may also use minimum up and down times and complex heat rate curves ([2025 IASR, pp. 121–122](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=121)).
#
# ## Where it is published
#
# The inputs and assumptions workbook gives minimum stable levels on [`Coal Min Stable Level`](../../isp2026/reference/sources/inputs_and_assumptions/coal-min-stable-level.md) and [`GPG Min Stable Level`](../../isp2026/reference/sources/inputs_and_assumptions/gpg-min-stable-level.md), and ramp rates on [`Max Ramp Rates`](../../isp2026/reference/sources/inputs_and_assumptions/max-ramp-rates.md).
# Heat rates are on [`Heat rates`](../../isp2026/reference/sources/inputs_and_assumptions/heat-rates.md) and [`Affine Heat rates`](../../isp2026/reference/sources/inputs_and_assumptions/affine-heat-rates.md).
# The [2024 ISP source data](../../isp2024/reference/source-data.md) page lists the 2024 ISP worksheets.
#
# ## How ParseISP uses it
#
# ParseISP writes the minimum stable level to `Generator.pmin`, the ramp rates to `rup` and `rdw`, the heat rate to `hrate`, and the minimum up and down times to `up_time` and `down_time`.
# In the 2026 ISP, the minimum up and down times come from the 2024 and 2019 workbooks ([Existing and planned projects](../../../editions/isp2026-preprocessing.md#Existing-and-planned-projects)).
#
# AEMO gives three minimum stable levels for each coal unit, and ParseISP uses the `Minimum Continuous Operating Level`, the lowest of the three series.
# A unit could offer this level as negative prices become a larger risk.
# AEMO describes the `Typical Lowest Band` as the usual offer:
#
# > "The power level typically offered at the lowest band of a generator's bidstack. This represents a 'preferred' minimum level when negative price exposure risk isn't material." ([`Coal Min Stable Level!B5`](../../isp2026/reference/sources/inputs_and_assumptions/coal-min-stable-level.md))
#
# For each unit of Mt Piper, for example, `pmin` is 150 MW, and the `Typical Lowest Band` is 220 MW.
