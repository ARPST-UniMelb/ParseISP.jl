#src # NOTE: Purpose: Explain how the Core outlook determines new asset rows and build-out schedules.
# # 2026 ISP: Build-out defaults
#
# ParseISP reconstructs new thermal generators, utility storage, and network augmentations from each scenario's optimal development path in the Core outlook.
# The [preprocessing workflow](../../../editions/isp2026-preprocessing.md#New-entrants) places these steps in the whole build.

using ParseISP
using DataFrames

function source_rows(ids)
    return DataFrame([
        (
            source = String(id),
            workbook = spec.workbook,
            worksheet = spec.worksheet,
            range = something(spec.cell_range, ""),
        ) for id in ids for spec in (ParseISP.source_spec(id, 2026),)
    ])
end
nothing #hide

# ## Development path

# The Core workbooks label the optimal development path `CDP4 (ODP)`.

# ## Thermal generators
#
# For each scenario, subregion, Core technology, and financial year, `ParseISP.build_isp2026_thermal_odp_residual_table` subtracts the capacity of the named and fixed units in the inputs workbook's [Summary Mapping](sources/inputs_and_assumptions/summary-mapping.md) from the Core `Capacity` outlook.
# The remaining capacity is built as new-entrant units of the candidate technology below, using the candidate's unit size from the [Maximum capacity](sources/inputs_and_assumptions/maximum-capacity.md) worksheet.

@assert ParseISP._ISP26_ODP == "CDP4 (ODP)" #hide
source_rows((:core_capacity_outlook, :new_entrant_maximum_capacity))
#-

thermal_candidates = DataFrame([
    (
        core_technology = technology,
        candidate = candidate === missing ? "`OCGT (large GT)` and `OCGT (small GT)`" :
                    "`$(candidate.technology)`",
        fuel = candidate === missing ? "Gas" : candidate.fuel,
    ) for technology in sort(collect(ParseISP._ISP26_CORE_THERMAL_TECHNOLOGIES)) for
    candidate in (ParseISP._isp2026_core_thermal_candidate(technology),)
])
thermal_candidates

# `ParseISP.build_isp2026_thermal_odp_integerisation_table` converts the cumulative remaining capacity of each financial year into whole units.
# A technology with one unit size rounds half up.
# `Flexible gas` has two sizes, so integer division takes as many large OCGT units as fit, and the small-unit remainder rounds half up.
# `ParseISP.build_isp2026_thermal_odp_generator_n_events` writes the resulting unit counts by financial year to `Generator_n_sched`.

# ## Utility storage
#
# For each scenario, subregion, and storage depth, `ParseISP.build_isp2026_utility_storage_residuals` subtracts the named utility storage from the Core `Storage Capacity` and `Storage Energy` outlooks.
# `ParseISP.build_isp2026_new_entrant_storage_reconstruction` then reconstructs each financial year's remaining power and energy from the new-entrant storage options allowed in that scenario and subregion.
# Battery options take their properties from the `Battery storage (Nhrs storage)` rows of the [Storage properties](sources/inputs_and_assumptions/storage-properties.md) worksheet, and pumped-hydro options take theirs from the same worksheet's new-entrant pumped hydro table.

source_rows((
    :core_storage_capacity_outlook,
    :core_storage_energy_outlook,
    :battery_storage_properties,
    :new_entrant_pumped_hydro_storage_properties,
))
#-

# `ParseISP.ISP26_NEW_ENTRANT_STORAGE_OPTIONS` lists the allowed options.
# Each entry copies one storage option that the released 2026 ISP PLEXOS model of a scenario enables, with the date from which its `Max Units Built` turns positive.
# An option with no start date has no `Max Units Built` in any released model and is available throughout.
# The Core outlook sets how much new storage exists, and these options only choose which archetypes can hold it.
# `depth` is the class that `ParseISP.storage_depth` gives the option's duration.

scenario_labels = Dict(s.id => s.label for s in ParseISP.ISP26_SCENARIOS)
storage_options = DataFrame([
    (
        option = option.asset_key,
        subregion = option.subregion,
        family = option.family,
        duration_hours = option.duration_hours,
        depth = string(ParseISP.storage_depth(option.duration_hours)),
        available_from = option.available_from === nothing ? "" :
                         string(option.available_from),
        scenarios = join([scenario_labels[id] for id in option.scenarios], ", "),
    ) for option in ParseISP.ISP26_NEW_ENTRANT_STORAGE_OPTIONS
])
storage_options

# New battery storage counts at its average capacity over its technical life, as [Domain concepts](../../../concepts.md#Named-BESS-and-generic-new-entrant-storage) explains.

# ## Network augmentations
#
# `ParseISP.build_isp2026_line_buildout_events` reads each scenario's Core `Timings` table and keeps the development-path rows whose option name matches a modelled augmentation in the inputs workbook's [Flow path augmentation options](sources/inputs_and_assumptions/flow-path-augmentation-options.md) worksheet.
# Names are compared in upper case, with each run of punctuation and spaces replaced by an underscore.
# Each matched augmentation line gets one build event per scenario in the financial year that AEMO's `StartFYE` names.
# Core gives the financial year only, so the day comes from the scenario's PLEXOS model: the one step in that line's corridor `Max Flow` or `Min Flow` inside the financial year, or 1 July when the corridor has no other step that year.
# Committed and anticipated options in the inputs workbook's project timing table, such as Project Marinus Stage 1, are built on their service date in every scenario instead, and are not investment candidates.

source_rows((:core_timings_1, :flow_path_augmentation_options))
#-

# Each scenario has its own `Timings` table in its own Core workbook; the table shows the Slower Growth one.

# ## Other new capacity
#
# New solar and wind capacity, rooftop PV, and coordinated consumer storage also follow the Core outlook, as the [preprocessing workflow](../../../editions/isp2026-preprocessing.md#New-entrants) explains.
# [Rooftop PV in the Generator tables](../tutorials/rooftop-pv-generators.md) traces the rooftop PV rows to the Core outlook.
# Field meanings and units are defined in the [output tables](output-tables.md).
