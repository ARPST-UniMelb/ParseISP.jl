#src # NOTE: Purpose: Explain the source assumptions and output representation of demand-side participation.
# # Demand-side participation
#
# Demand-side participation (DSP) is the demand reduction that consumers make in response to irregular, event-based triggers such as high market prices or Lack of Reserve conditions ([2025 IASR, p. 117](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=117)).
# AEMO's published demand forecasts "reflect what peak demand would be expected in the absence of DSP" ([p. 117](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=117)), so a model can reduce this demand when prices are high.
# AEMO gives DSP in MW for each price band and for a reliability response, by scenario, region, season, and year.
# The value of a price band is the total reduction up to the upper price of the band, so it includes the bands below it.
# The value of the reliability response is the total reduction during a Lack of Reserve, and includes the response to high prices.
#
# ## Where it is published
#
# The [`DSP`](../../isp2026/reference/sources/inputs_and_assumptions/dsp.md) worksheet of the inputs and assumptions workbook gives the forecast.
# The [2024 ISP source data](../../isp2024/reference/source-data.md) page lists the 2024 ISP worksheets.
#
# ## How ParseISP uses it
#
# ParseISP subtracts the total of the band below, so each row of `DER` gives only the MW that its band adds.
# Each region has one row for each price band and one row for the reliability response, with technology `DSP`.
# The rows belong to the demand on the bus with the region's reference node (`Bus.ref`).
# `DER_pred_sched` gives the MW for each scenario and season.
# A summer value applies from 1 November and a winter value from 1 April, because AEMO's PLEXOS models use the fixed timeslices `Summer` and `Not Summer` for DSP.
#
# The worksheet gives a price range for each band, and not one price.
# For the price bands of the 2026 ISP, `DER.cost_red` is the upper price of the range, as in AEMO's PLEXOS model (`DSP Bid Price`), and 7,501 \$/MWh for the band with no upper price.
# The [2024 ISP overview](../../../editions/isp2024.md#Output-conventions) gives the prices of the 2024 ISP.
#
# [2026 ISP: Demand reductions in `DER`](../../../editions/isp2026-der.md) shows the calculation for one region, compares the rows with AEMO's PLEXOS model, and explains how a model uses them.
