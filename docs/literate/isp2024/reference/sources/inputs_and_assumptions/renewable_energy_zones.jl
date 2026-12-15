#src # NOTE: Purpose: Identify the source selection and meaning of the Renewable Energy Zones worksheet.
# # 2024 ISP: Renewable Energy Zones
#
# ## What this is
#
# `Renewable Energy Zones`. Candidate Renewable Energy Zones (identifiers, names, NEM/NTNDP zones, ISP subregions and regional cost-zone mappings).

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

# ### Candidate renewable energy zones
#
# Table set ranges: title `Renewable Energy Zones!B2:B2`; notes `Renewable Energy Zones!B3:B5`; table `Renewable Energy Zones!B7:G50`.

renewable_energy_zones_candidate_renewable_energy_zones = parse_table_set(
    "Renewable Energy Zones",
    "candidate renewable energy zones";
    title_range = "B2:B2",
    note_ranges = ["B3:B5"],
    table_range = "B7:G50",
)
show_table(renewable_energy_zones_candidate_renewable_energy_zones)

# ### Rez map
#
# Text source ranges: title `Renewable Energy Zones!I2:I2`; notes `Renewable Energy Zones!I41:O47`.

renewable_energy_zones_rez_map_title = read_source_range("Renewable Energy Zones", "I2:I2");
renewable_energy_zones_rez_map_notes =
    [read_source_range("Renewable Energy Zones", cell_range) for cell_range in ["I41:O47"]];

# ### Regional cost zone map
#
# Text source ranges: title `Renewable Energy Zones!Q2:Q2`; notes `Renewable Energy Zones!Q41:W45`.

renewable_energy_zones_regional_cost_zone_map_title =
    read_source_range("Renewable Energy Zones", "Q2:Q2");
renewable_energy_zones_regional_cost_zone_map_notes =
    [read_source_range("Renewable Energy Zones", cell_range) for cell_range in ["Q41:W45"]];

# ### Rez notes
#
# Text source ranges: title `Renewable Energy Zones!B52:B52`; notes `Renewable Energy Zones!B53:B59`.

renewable_energy_zones_rez_notes_title =
    read_source_range("Renewable Energy Zones", "B52:B52");
renewable_energy_zones_rez_notes_notes =
    [read_source_range("Renewable Energy Zones", cell_range) for cell_range in ["B53:B59"]];

# ## How ParseISP uses it
#
# `schedule`. Read by `renewable_energy_zones`.

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
