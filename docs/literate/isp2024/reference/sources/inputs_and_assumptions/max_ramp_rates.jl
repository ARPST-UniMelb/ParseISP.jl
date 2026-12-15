#src # NOTE: Purpose: Identify the source selection and meaning of the Max Ramp Rates worksheet.
# # 2024 ISP: Max Ramp Rates
#
# ## What this is
#
# `Max Ramp Rates`. Maximum Ramp Rates (Time-Sequential Model) — Existing generators (maximum ramp up/down rates, MW/min).

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd()) #hide
download_root = joinpath(working_directory, "data", "ISP24", "pisp-downloads") #hide
if !isdefined(Main, :WorkbookDocs) #hide
    Base.include(Main, joinpath(working_directory, "docs", "workbook_helpers.jl")) #hide
end #hide
using Main.WorkbookDocs #hide
workbook_path = #hide
    joinpath(download_root, "2024-isp-inputs-and-assumptions-workbook.xlsx") #hide
isfile(workbook_path) || error("2024 ISP inputs workbook not found: $workbook_path") #hide
ensure_workbook!(workbook_path) #hide

# ## How it is read

# ### Overview
#
# Text source ranges: title `Max Ramp Rates!B2:B2`; notes `Max Ramp Rates!B3:B5`.

max_ramp_rates_overview_title = read_source_range("Max Ramp Rates", "B2:B2");
max_ramp_rates_overview_notes =
    [read_source_range("Max Ramp Rates", cell_range) for cell_range in ["B3:B5"]];

# ### Existing maximum ramp rates
#
# Table set ranges: title `Max Ramp Rates!B7:F7`; notes none; table `Max Ramp Rates!B8:F72`.

max_ramp_rates_existing_maximum_ramp_rates = parse_table_set(
    "Max Ramp Rates",
    "existing maximum ramp rates";
    title_range = "B7:F7",
    note_ranges = String[],
    table_range = "B8:F72",
)
show_table(max_ramp_rates_existing_maximum_ramp_rates)

# ### New entrant maximum ramp rates
#
# Table set ranges: title `Max Ramp Rates!H7:J7`; notes `Max Ramp Rates!B4:B5`, `Max Ramp Rates!H15:J15`; table `Max Ramp Rates!H8:J14`.

max_ramp_rates_new_entrant_maximum_ramp_rates = parse_table_set(
    "Max Ramp Rates",
    "new entrant maximum ramp rates";
    title_range = "H7:J7",
    note_ranges = ["B4:B5", "H15:J15"],
    table_range = "H8:J14",
)
show_table(max_ramp_rates_new_entrant_maximum_ramp_rates)

# ## How ParseISP uses it
#
# `static`. Read by `generator_maximum_ramp_rates`.

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
