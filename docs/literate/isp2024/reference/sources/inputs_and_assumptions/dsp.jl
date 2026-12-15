#src # NOTE: Purpose: Identify the source selection and meaning of the DSP worksheet.
# # 2024 ISP: DSP
#
# ## What this is
#
# The `DSP` sheet is the demand-side participation forecast in the inputs and assumptions workbook.
# It repeats one block for each scenario, region, and season, with price bands as rows and financial years as columns.
# ParseISP reads the `$300 - $500`, `$500 - $1,000`, `$1,000 - $7,500`, `$7,500 +`, and `Reliability Response` rows of each block as the `DSP_BAND1` to `DSP_BAND4` and `DSP_BANDRR` bands.
# [Demand-side participation](../../../../shared/source-material/demand-side-participation.md) explains the subject and how ParseISP uses it.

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

# ### Sheet description
#
# Text source ranges: title `DSP!B2:B2`; notes `DSP!B3:O5`.

dsp_description_title = read_source_range("DSP", "B2:B2");
dsp_description_notes = [read_source_range("DSP", cell_range) for cell_range in ["B3:O5"]];

# ### Green Energy Exports
#
# Table set ranges: title `DSP!B7:B7`; notes `DSP!B8:B9`, `DSP!B17:B17`; table `DSP!B10:AG16`.

dsp_table_02 = parse_table_set(
    "DSP",
    "Green Energy Exports";
    title_range = "B7:B7",
    note_ranges = ["B8:B9", "B17:B17"],
    table_range = "B10:AG16",
)
show_table(dsp_table_02)

# ### Winter
#
# Table set ranges: title `DSP!B19:B19`; notes none; table `DSP!B20:AG26`.

dsp_table_03 = parse_table_set(
    "DSP",
    "Winter";
    title_range = "B19:B19",
    note_ranges = String[],
    table_range = "B20:AG26",
)
show_table(dsp_table_03)

# ### Queensland
#
# Table set ranges: title `DSP!B28:B28`; notes `DSP!B29:B29`; table `DSP!B30:AG36`.

dsp_table_04 = parse_table_set(
    "DSP",
    "Queensland";
    title_range = "B28:B28",
    note_ranges = ["B29:B29"],
    table_range = "B30:AG36",
)
show_table(dsp_table_04)

# ### Winter
#
# Table set ranges: title `DSP!B38:B38`; notes none; table `DSP!B39:AG45`.

dsp_table_05 = parse_table_set(
    "DSP",
    "Winter";
    title_range = "B38:B38",
    note_ranges = String[],
    table_range = "B39:AG45",
)
show_table(dsp_table_05)

# ### South Australia
#
# Table set ranges: title `DSP!B47:B47`; notes `DSP!B48:B48`; table `DSP!B49:AG55`.

dsp_table_06 = parse_table_set(
    "DSP",
    "South Australia";
    title_range = "B47:B47",
    note_ranges = ["B48:B48"],
    table_range = "B49:AG55",
)
show_table(dsp_table_06)

# ### Winter
#
# Table set ranges: title `DSP!B57:B57`; notes none; table `DSP!B58:AG64`.

dsp_table_07 = parse_table_set(
    "DSP",
    "Winter";
    title_range = "B57:B57",
    note_ranges = String[],
    table_range = "B58:AG64",
)
show_table(dsp_table_07)

# ### Tasmania
#
# Table set ranges: title `DSP!B66:B66`; notes `DSP!B67:B67`; table `DSP!B68:AG74`.

dsp_table_08 = parse_table_set(
    "DSP",
    "Tasmania";
    title_range = "B66:B66",
    note_ranges = ["B67:B67"],
    table_range = "B68:AG74",
)
show_table(dsp_table_08)

# ### Winter
#
# Table set ranges: title `DSP!B76:B76`; notes none; table `DSP!B77:AG83`.

dsp_table_09 = parse_table_set(
    "DSP",
    "Winter";
    title_range = "B76:B76",
    note_ranges = String[],
    table_range = "B77:AG83",
)
show_table(dsp_table_09)

# ### Victoria
#
# Table set ranges: title `DSP!B85:B85`; notes `DSP!B86:B86`; table `DSP!B87:AG93`.

dsp_table_10 = parse_table_set(
    "DSP",
    "Victoria";
    title_range = "B85:B85",
    note_ranges = ["B86:B86"],
    table_range = "B87:AG93",
)
show_table(dsp_table_10)

# ### Winter
#
# Table set ranges: title `DSP!B95:B95`; notes none; table `DSP!B96:AG102`.

dsp_table_11 = parse_table_set(
    "DSP",
    "Winter";
    title_range = "B95:B95",
    note_ranges = String[],
    table_range = "B96:AG102",
)
show_table(dsp_table_11)

# ### Progressive Change
#
# Table set ranges: title `DSP!B105:B105`; notes `DSP!B106:B107`, `DSP!B115:B115`; table `DSP!B108:AG114`.

dsp_table_12 = parse_table_set(
    "DSP",
    "Progressive Change";
    title_range = "B105:B105",
    note_ranges = ["B106:B107", "B115:B115"],
    table_range = "B108:AG114",
)
show_table(dsp_table_12)

# ### Winter
#
# Table set ranges: title `DSP!B117:B117`; notes none; table `DSP!B118:AG124`.

dsp_table_13 = parse_table_set(
    "DSP",
    "Winter";
    title_range = "B117:B117",
    note_ranges = String[],
    table_range = "B118:AG124",
)
show_table(dsp_table_13)

# ### Queensland
#
# Table set ranges: title `DSP!B126:B126`; notes `DSP!B127:B127`; table `DSP!B128:AG134`.

dsp_table_14 = parse_table_set(
    "DSP",
    "Queensland";
    title_range = "B126:B126",
    note_ranges = ["B127:B127"],
    table_range = "B128:AG134",
)
show_table(dsp_table_14)

# ### Winter
#
# Table set ranges: title `DSP!B136:B136`; notes none; table `DSP!B137:AG143`.

dsp_table_15 = parse_table_set(
    "DSP",
    "Winter";
    title_range = "B136:B136",
    note_ranges = String[],
    table_range = "B137:AG143",
)
show_table(dsp_table_15)

# ### South Australia
#
# Table set ranges: title `DSP!B145:B145`; notes `DSP!B146:B146`; table `DSP!B147:AG153`.

dsp_table_16 = parse_table_set(
    "DSP",
    "South Australia";
    title_range = "B145:B145",
    note_ranges = ["B146:B146"],
    table_range = "B147:AG153",
)
show_table(dsp_table_16)

# ### Winter
#
# Table set ranges: title `DSP!B155:B155`; notes none; table `DSP!B156:AG162`.

dsp_table_17 = parse_table_set(
    "DSP",
    "Winter";
    title_range = "B155:B155",
    note_ranges = String[],
    table_range = "B156:AG162",
)
show_table(dsp_table_17)

# ### Tasmania
#
# Table set ranges: title `DSP!B164:B164`; notes `DSP!B165:B165`; table `DSP!B166:AG172`.

dsp_table_18 = parse_table_set(
    "DSP",
    "Tasmania";
    title_range = "B164:B164",
    note_ranges = ["B165:B165"],
    table_range = "B166:AG172",
)
show_table(dsp_table_18)

# ### Winter
#
# Table set ranges: title `DSP!B174:B174`; notes none; table `DSP!B175:AG181`.

dsp_table_19 = parse_table_set(
    "DSP",
    "Winter";
    title_range = "B174:B174",
    note_ranges = String[],
    table_range = "B175:AG181",
)
show_table(dsp_table_19)

# ### Victoria
#
# Table set ranges: title `DSP!B183:B183`; notes `DSP!B184:B184`; table `DSP!B185:AG191`.

dsp_table_20 = parse_table_set(
    "DSP",
    "Victoria";
    title_range = "B183:B183",
    note_ranges = ["B184:B184"],
    table_range = "B185:AG191",
)
show_table(dsp_table_20)

# ### Winter
#
# Table set ranges: title `DSP!B193:B193`; notes none; table `DSP!B194:AG200`.

dsp_table_21 = parse_table_set(
    "DSP",
    "Winter";
    title_range = "B193:B193",
    note_ranges = String[],
    table_range = "B194:AG200",
)
show_table(dsp_table_21)

# ### Step Change
#
# Table set ranges: title `DSP!B203:B203`; notes `DSP!B204:B205`, `DSP!B213:B213`; table `DSP!B206:AG212`.

dsp_table_22 = parse_table_set(
    "DSP",
    "Step Change";
    title_range = "B203:B203",
    note_ranges = ["B204:B205", "B213:B213"],
    table_range = "B206:AG212",
)
show_table(dsp_table_22)

# ### Winter
#
# Table set ranges: title `DSP!B215:B215`; notes none; table `DSP!B216:AG222`.

dsp_table_23 = parse_table_set(
    "DSP",
    "Winter";
    title_range = "B215:B215",
    note_ranges = String[],
    table_range = "B216:AG222",
)
show_table(dsp_table_23)

# ### Queensland
#
# Table set ranges: title `DSP!B224:B224`; notes `DSP!B225:B225`; table `DSP!B226:AG232`.

dsp_table_24 = parse_table_set(
    "DSP",
    "Queensland";
    title_range = "B224:B224",
    note_ranges = ["B225:B225"],
    table_range = "B226:AG232",
)
show_table(dsp_table_24)

# ### Winter
#
# Table set ranges: title `DSP!B234:B234`; notes none; table `DSP!B235:AG241`.

dsp_table_25 = parse_table_set(
    "DSP",
    "Winter";
    title_range = "B234:B234",
    note_ranges = String[],
    table_range = "B235:AG241",
)
show_table(dsp_table_25)

# ### South Australia
#
# Table set ranges: title `DSP!B243:B243`; notes `DSP!B244:B244`; table `DSP!B245:AG251`.

dsp_table_26 = parse_table_set(
    "DSP",
    "South Australia";
    title_range = "B243:B243",
    note_ranges = ["B244:B244"],
    table_range = "B245:AG251",
)
show_table(dsp_table_26)

# ### Winter
#
# Table set ranges: title `DSP!B253:B253`; notes none; table `DSP!B254:AG260`.

dsp_table_27 = parse_table_set(
    "DSP",
    "Winter";
    title_range = "B253:B253",
    note_ranges = String[],
    table_range = "B254:AG260",
)
show_table(dsp_table_27)

# ### Tasmania
#
# Table set ranges: title `DSP!B262:B262`; notes `DSP!B263:B263`; table `DSP!B264:AG270`.

dsp_table_28 = parse_table_set(
    "DSP",
    "Tasmania";
    title_range = "B262:B262",
    note_ranges = ["B263:B263"],
    table_range = "B264:AG270",
)
show_table(dsp_table_28)

# ### Winter
#
# Table set ranges: title `DSP!B272:B272`; notes none; table `DSP!B273:AG279`.

dsp_table_29 = parse_table_set(
    "DSP",
    "Winter";
    title_range = "B272:B272",
    note_ranges = String[],
    table_range = "B273:AG279",
)
show_table(dsp_table_29)

# ### Victoria
#
# Table set ranges: title `DSP!B281:B281`; notes `DSP!B282:B282`; table `DSP!B283:AG289`.

dsp_table_30 = parse_table_set(
    "DSP",
    "Victoria";
    title_range = "B281:B281",
    note_ranges = ["B282:B282"],
    table_range = "B283:AG289",
)
show_table(dsp_table_30)

# ### Winter
#
# Table set ranges: title `DSP!B291:B291`; notes none; table `DSP!B292:AG298`.

dsp_table_31 = parse_table_set(
    "DSP",
    "Winter";
    title_range = "B291:B291",
    note_ranges = String[],
    table_range = "B292:AG298",
)
show_table(dsp_table_31)

# ## How ParseISP uses it
#
# `schedule`. Read by `dsp_green_energy_exports_nsw_summer`, `dsp_green_energy_exports_nsw_winter`, `dsp_green_energy_exports_qld_summer`, `dsp_green_energy_exports_qld_winter`, `dsp_green_energy_exports_sa_summer`, `dsp_green_energy_exports_sa_winter`, `dsp_green_energy_exports_tas_summer`, `dsp_green_energy_exports_tas_winter`, `dsp_green_energy_exports_vic_summer`, `dsp_green_energy_exports_vic_winter`, `dsp_progressive_change_nsw_summer`, `dsp_progressive_change_nsw_winter`, `dsp_progressive_change_qld_summer`, `dsp_progressive_change_qld_winter`, `dsp_progressive_change_sa_summer`, `dsp_progressive_change_sa_winter`, `dsp_progressive_change_tas_summer`, `dsp_progressive_change_tas_winter`, `dsp_progressive_change_vic_summer`, `dsp_progressive_change_vic_winter`, `dsp_step_change_nsw_summer`, `dsp_step_change_nsw_winter`, `dsp_step_change_qld_summer`, `dsp_step_change_qld_winter`, `dsp_step_change_sa_summer`, `dsp_step_change_sa_winter`, `dsp_step_change_tas_summer`, `dsp_step_change_tas_winter`, `dsp_step_change_vic_summer`, `dsp_step_change_vic_winter`.

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
