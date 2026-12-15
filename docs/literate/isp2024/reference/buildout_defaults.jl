#src # NOTE: Purpose: Explain how a user build-out workbook combines with generation and storage templates.
# # 2024 ISP: Build-out defaults
#
# Optional build-out rows combine a user-supplied workbook with the generator and storage defaults used by ParseISP.
# The workbook supplies the technology, subregion, capacity, build year, and unit count.
# ParseISP uses the selected template to complete the static asset row and create the corresponding unit-count schedule.

using ParseISP
using DataFrames

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())

include(joinpath(working_directory, "docs", "utils", "ParseISPDocUtils.jl"))
import .ParseISPDocUtils

nothing #hide

# ## Parameter sources
#
# The build-out workbook is user-supplied and is separate from AEMO's ISP workbooks.
# Stored template values are classified as `ISP workbook`, `Published report`, or `ParseISP default`.
# `ParseISP default` denotes a package assumption without an identified AEMO workbook or report source.
#
# The templates retain the 2024 build-out convention. The inputs workbook's `Storage properties` sheet supplies the battery and pumped-hydro efficiency assumptions in `B4:H13` and `B22:K26`. [Max Ramp Rates](sources/inputs_and_assumptions/max-ramp-rates.md) gives the new-entrant gas ramp rates in `H8:J14`. The [output tables](output-tables.md) define the fields and units.
#
# The gas templates use the Northern Queensland costs, heat rates, emissions, and auxiliary loads from [New Entrant Data Summary](sources/inputs_and_assumptions/new-entrant-data-summary.md), rows 12, 24, and 36. The fixed operating cost is converted from dollars per kW per year to dollars per MW per year.


# ## Supported build-out technology labels
#
# A workbook label selects one ParseISP template. Storage labels also select the duration used to calculate `ESS.emax`.

reference_tables = ParseISPDocUtils.buildout_reference_tables()
@assert ParseISPDocUtils.validate_buildout_defaults_contract() #hide
reference_tables.technology

# ## How a build-out row is assembled
#
# Each output field comes from the build-out workbook, a generated or looked-up value, an explicit calculation, or the selected stored defaults.

reference_tables.origins

# ## Template placeholders and applied rules
#
# `nothing` values in the raw template dictionaries are placeholders. The parser replaces them using workbook values, generated identifiers, bus lookup, capacity calculations, or explicit coordinates.

reference_tables.placeholders

# ## Storage defaults
#
# These fields are written from the selected entry in `ParseISP.params_buildout_bess` to every new `ESS` static row.
# The static `n = 0` value is distinct from the time-varying unit count supplied by the workbook.

# ### Defaults shared by every storage template

reference_tables.ess_common

# ### Defaults that vary by storage technology
#
# Source of each varying field:

reference_tables.ess_varying_fields

# Value of each varying field by storage technology:

reference_tables.ess_varying_values

# ## Generator defaults
#
# These fields are written from the selected entry in `ParseISP.params_buildout_gen` to every new `Generator` static row.
# The static `n = 0` value is distinct from the time-varying unit count supplied by the workbook.

# ### Defaults shared by every generator template

reference_tables.gen_common

# ### Defaults that vary by generator technology

reference_tables.gen_varying

# ## Override and derivation rules
#
# The workbook cannot override stored defaults directly. Changing one requires changing ParseISP's build-out parameter dictionaries.
# Capacity affects `capacity`, `pmax`, and, for storage, `lmax` and `emax`; subregion affects `id_bus`; year and `n` affect only the unit-count schedule.
# Uniform mode applies one workbook sheet to every ISP scenario. Scenario-specific mode reads one sheet per scenario, unions static assets by generated name, and keeps each scenario's unit-count schedule separate.
#
# See the [preprocessing workflow](../../../editions/isp2024-preprocessing.md) for the stage at which build-outs are inserted, [assumptions and scope](../../../assumptions.md) for the modelling boundary, and [output tables](output-tables.md) for the complete static and schedule schemas.
