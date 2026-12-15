#src # NOTE: Purpose: Explain the source assumptions and output representation of demand-side participation.
# # Demand-side participation
#
# Demand-side participation (DSP) is the demand reduction that consumers make in response to irregular, event-based triggers such as high market prices or Lack of Reserve conditions ([2025 IASR, p. 117](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=117)).
# AEMO's demand forecasts exclude it, so a model represents DSP as load it can reduce when prices are high.
# AEMO publishes DSP as cumulative MW available up to each wholesale price band and as reliability response, by scenario, region, and season, for each year of the planning horizon.
#
# ## Where it is published
#
# The [`DSP`](../../isp2026/reference/sources/inputs_and_assumptions/dsp.md) worksheet of the inputs and assumptions workbook holds the forecast.
# The [2024 ISP source data](../../isp2024/reference/source-data.md) page lists the 2024 ISP worksheets.
#
# ## How ParseISP uses it
#
# ParseISP subtracts each band's cumulative MW from the next band's, so each band carries only the MW it adds.
# A reliability-response value that rounds below the band before it gives 0 MW.
# Each band becomes one `DER` row with technology `DSP`, attached to the demand on the region's reference-node bus (`Bus.ref`).
# `DER_pred_sched` gives each band's MW for each scenario and season.
# A summer value takes effect on 1 November and a winter value on 1 April, following the `Summer` and `Not Summer` timeslices that tag `DSP Bid Quantity` in AEMO's PLEXOS models.
# Each edition's `DSP` worksheet page lists its price bands.
# Neither worksheet specifies a single bid price for each band.
# ISP 2024 uses each band's lower price. ISP 2026 follows the PLEXOS `DSP Bid Price` for each band, using the upper price for bounded bands and 7,501 \$/MWh for the open-ended band.
# [2026 ISP: Demand reductions in `DER`](../../../editions/isp2026-der.md) compares the DSP rows with AEMO's PLEXOS model and explains how a model uses them.
