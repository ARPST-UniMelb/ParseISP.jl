#src # NOTE: Purpose: Identify the source selection and meaning of the Network capability worksheet.
# # 2026 ISP: Network capability
#
# ## What this is
#
# The `Network capability` worksheet gives how much power each [flow path](network-representation.md#Sub-regional-flow-path-representation) between two subregions can transfer in each direction.
# It also gives the committed and anticipated projects that change these limits.
# The limits are for AEMO's capacity outlook model, at reference temperatures in the region that receives the power (`Network capability!B27:B28`).
# [Seasonal ratings and timeslices](../../../../../editions/seasonal-ratings-and-timeslices.md) explains which limit applies on each date.
# AEMO's time-sequential model uses constraint equations, in which the limits vary with generation, load, and weather (`Flow path augmentation options!B6`).
# [Network and transmission assumptions](../../../../shared/source-material/network-and-transmission.md) explains the subject and how ParseISP uses it.

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd()) #hide
download_root = joinpath(working_directory, "data", "ISP26", "pisp-downloads") #hide
if !isdefined(Main, :WorkbookDocs) #hide
    Base.include(Main, joinpath(working_directory, "docs", "workbook_helpers.jl")) #hide
end #hide
using Main.WorkbookDocs #hide
workbook_path = #hide
    joinpath(download_root, "2026-isp-inputs-and-assumptions-workbook.xlsm") #hide
isfile(workbook_path) || error("2026 ISP inputs workbook not found: $workbook_path") #hide
ensure_workbook!(workbook_path) #hide

# ## How it is read

# ### Flow-path transfer capability
#
# The table is in `Network capability!B6:K25`, its title is in `B2:K2`, and its notes are in `B3:K4`.


network_capability_flow_path_transfer_capability = parse_table_set(
    "Network capability",
    "Flow-path transfer capability";
    title_range = "B2:K2",
    note_ranges = ["B3:K4"],
    table_range = "B6:K25",
    header_rows = 2,
    expected_rows = 18,
    expected_cols = 10,
)
show_table(network_capability_flow_path_transfer_capability)

# The condition on Snowy 2.0 beside the forward limits of `SNSW-CNSW` and the reverse limits of `WNV-SNSW` applies only until HumeLink is in service (`Network capability!K16`).
# AEMO says that the two limits from CNSW to SNW should not be used outside its capacity outlook model (`Network capability!K14:K15`).
# The 650 MW of `WNV-SESA` (Heywood) is its design limit, and it operated at 600 MW towards South Australia and 550 MW towards Victoria when AEMO published the workbook (`Network capability!K22`).

# ### Interconnector transfer capability
#
# The table is in `Network capability!B34:K42`, its title is in `B31:K31`, and its notes are in `B32:K32` and `B43:B46`.
#
# AEMO includes this table for convenience and does not use it in the ISP (`Network capability!B32`).


network_capability_interconnector_transfer_capability = parse_table_set(
    "Network capability",
    "Interconnector transfer capability";
    title_range = "B31:K31",
    note_ranges = ["B32:K32", "B43:B46"],
    table_range = "B34:K42",
    header_rows = 2,
)
show_table(network_capability_interconnector_transfer_capability)

# ### Committed-project transfer capability uplift
#
# The table is in `Network capability!B51:N60`, its title is in `B48:N48`, and its notes are in `B49:N49` and `B61:N70`.
#
# Each value adds to the limit of its flow path once the project is in service, and a negative value lowers the limit.
# The 250 MW from CNSW to SNW on the Southern limit is in both columns of the Waratah Super Battery and is one increase, so adding both counts it twice.
# AEMO also limits the total flow of SNSW-CSA and WNV-SESA ([Joint transfer limits](../../../../../assumptions.md#Joint-transfer-limits)).


network_capability_committed_project_transfer_capability_uplift = parse_table_set(
    "Network capability",
    "Committed-project transfer capability uplift";
    title_range = "B48:N48",
    note_ranges = ["B49:N49", "B61:N70"],
    table_range = "B51:N60",
    header_rows = 2,
)
show_table(network_capability_committed_project_transfer_capability_uplift)

# ### Sydney Ring generator coefficients
#
# The table is in `Network capability!B75:V84`, its title is in `B72:V72`, and its notes are in `B73:V73`.
#
# The coefficients divide the output of generators between the Northern and Southern limits from CNSW to SNW.
# In the existing network, for example, 80% of the output of Bayswater counts towards the Northern limit and 20% towards the Southern limit.


network_capability_sydney_ring_generator_coefficients = parse_table_set(
    "Network capability",
    "Sydney Ring generator coefficients";
    title_range = "B72:V72",
    note_ranges = ["B73:V73"],
    table_range = "B75:V84",
    header_rows = 3,
)
show_table(network_capability_sydney_ring_generator_coefficients)

# ### Reference temperatures
#
# The table is in `Network capability!B89:E94`, its title is in `B86:E86`, and its notes are in `B87:E87` and `B95:E95`.
#
# Tasmania's demand peaks in cold weather, so its peak-demand temperature is 7.7 °C, and it has no typical summer temperature (`Network capability!B95`).


network_capability_reference_temperatures = parse_table_set(
    "Network capability",
    "Reference temperatures";
    title_range = "B86:E86",
    note_ranges = ["B87:E87", "B95:E95"],
    table_range = "B89:E94",
)
show_table(network_capability_reference_temperatures)

# ### Murraylink dynamic temperature-dependent transfer capability
#
# The table is in `Network capability!B100:D115`, its title is in `B97`, and its notes are in `B98`, `C99:D99`, and `B116:B117`.
#
# AEMO's time-sequential model limits Murraylink by the higher of the temperatures at Red Cliffs and Berri.
# The limit is 220 MW in each direction up to 38 °C, falls by 27.5 MW for each degree above 38 °C, and is zero from 46 °C.
# ParseISP uses the seasonal limits of the flow-path table instead: 220 MW towards South Australia, or 165 MW at peak demand, and 200 MW towards Victoria, or 100 MW at peak demand.
# A study of hourly heat limits therefore needs the temperatures at both places and this table.


network_capability_murraylink_dynamic_temperature_dependent_transfer_capability =
    parse_table_set(
        "Network capability",
        "Murraylink dynamic temperature-dependent transfer capability";
        title_range = "B97:B97",
        note_ranges = ["B98:B98", "C99:D99", "B116:B117"],
        table_range = "B100:D115",
    )
show_table(network_capability_murraylink_dynamic_temperature_dependent_transfer_capability)

# ### Basslink static daily energy throughput limit
#
# The table is in `Network capability!B122:C134`, its title is in `B119:C119`, and its notes are in `B120:C120`.
#
# The limit covers flow in both directions, and AEMO applies it in its time-sequential model (`Network capability!B120`).
# A full day at Basslink's maximum of 594 MW would be 14,256 MWh, so Basslink cannot run at its maximum all day.


network_capability_basslink_static_daily_energy_throughput_limit = parse_table_set(
    "Network capability",
    "Basslink static daily energy throughput limit";
    title_range = "B119:C119",
    note_ranges = ["B120:C120"],
    table_range = "B122:C134",
)
show_table(network_capability_basslink_static_daily_energy_throughput_limit)

# ### Committed and anticipated project timing
#
# The table is in `Network capability!B139:C148`, its title is in `B136:C136`, and its notes are in `B137:C137`.
#
# Each date is when the capacity is released, or when the project enters service if AEMO gives no release date (`Network capability!B151`).


network_capability_committed_and_anticipated_project_timing = parse_table_set(
    "Network capability",
    "Committed and anticipated project timing";
    title_range = "B136:C136",
    note_ranges = ["B137:C137"],
    table_range = "B139:C148",
)
show_table(network_capability_committed_and_anticipated_project_timing)

# ## How ParseISP uses it
#
# ParseISP writes the winter limits to `Line.fwcap` and `Line.rvcap`, and the limit on each date to `Line_fwcap_sched` and `Line_rvcap_sched`.
# A project in the uplift table changes the limits of an existing line and does not add a line.
# Project Marinus Stage 1 and the New England REZ Network Infrastructure Project are not in the uplift table, and have their own lines ([Flow path augmentation options](flow-path-augmentation-options.md)).
# The Latrobe Valley reconfiguration and the Waratah Super Battery are not in the timing table, so their dates come from AEMO's PLEXOS models.
# The Latrobe Valley reconfiguration lowers the limit from SEV to MEL by 1,775 MW in every season, as in the uplift table and those models.
# Note 7 gives other reductions: 1,175 MW at peak demand, 1,560 MW on a typical summer day, and 2,000 MW in winter (`Network capability!B70`).
# The increases from the control scheme (SIPS) of the Waratah Super Battery end on 1 July 2030, also the date in those models.
# The peak-demand limit from SNSW to WNV falls by 150 MW on 31 March 2032, when the VNI SIPS agreement ends (`Network capability!K18`).

# ## Where to go next
#
# - [Inputs and assumptions workbook overview](overview.md)
# - [2026 ISP source data index](../../source-data.md)
