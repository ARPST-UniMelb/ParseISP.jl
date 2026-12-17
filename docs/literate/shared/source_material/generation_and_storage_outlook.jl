#src # NOTE: Purpose: Explain how the Core outlook governs the development path and future capacity schedules.
# # Generation and storage outlook
#
# The generation and storage outlook is the result of AEMO's capacity outlook model.
# It gives the generation and storage capacity, storage energy, REZ build, and retirements of each development path for each financial year of the planning horizon.
# AEMO publishes one Core workbook for each scenario and one workbook for each sensitivity.
#
# ## Where it is published
#
# The 2026 ISP outlook ZIP holds the Core workbooks in `Core scenarios` and the sensitivity workbooks in `Sensitivities`.
# [2026 ISP: Source data](../../isp2026/reference/source-data.md#Generation-and-storage-outlook) lists the worksheets ParseISP reads, with their keys and units.
# The [2024 ISP source data](../../isp2024/reference/source-data.md) page lists the 2024 ISP workbooks.
#
# ## How ParseISP uses it
#
# ParseISP reads the Core workbook rows of the optimal development path and writes the capacity, storage, and REZ tables it uses to condensed files under `Auxiliary/` in the downloads folder.
# The outlook sets the installed capacity of solar, wind, and rooftop PV in each financial year, the new-entrant capacity beyond the units IASR names, the build year of each network upgrade, and the capacity each station retires.
# The build does not read the sensitivity workbooks and leaves them in the ZIP.
