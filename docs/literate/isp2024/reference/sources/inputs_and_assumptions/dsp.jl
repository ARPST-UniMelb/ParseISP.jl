#src # NOTE: Purpose: Identify the source selection and meaning of the DSP worksheet.
# # 2024 ISP: DSP
#
# ## What this is
#
# The `DSP` worksheet gives AEMO's forecast of demand-side participation (DSP), the demand reduction that AEMO expects from consumers when prices are high or reserves are low.
# Each value is a total, so a price band includes the bands below it, and `Reliability Response` includes all price bands (`DSP!B3` and `B4`).
# AEMO's maximum demand forecast is before this reduction (`DSP!B3`).
# The summer tables label the columns by financial year and the winter tables by calendar year.
# The reliability response in percent of peak demand is a fraction although its label says `%`, so 0.0244 is 2.44%.
# The summer values of New South Wales include the state's Peak Demand Reduction Scheme (`DSP!B5`).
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

# ### Green Energy Exports — New South Wales, summer
#
# The table is in `DSP!B10:AG16`, its title is in `B7`, and its notes are in `B8:B9` and `B17`.

dsp_table_02 = parse_table_set(
    "DSP",
    "Green Energy Exports — New South Wales, summer";
    title_range = "B7:B7",
    note_ranges = ["B8:B9", "B17:B17"],
    table_range = "B10:AG16",
)
show_table(dsp_table_02)

# ### Green Energy Exports — New South Wales, winter
#
# The table is in `DSP!B20:AG26`, and its title is in `B19`.

dsp_table_03 = parse_table_set(
    "DSP",
    "Green Energy Exports — New South Wales, winter";
    title_range = "B19:B19",
    note_ranges = String[],
    table_range = "B20:AG26",
)
show_table(dsp_table_03)

# ### Green Energy Exports — Queensland, summer
#
# The table is in `DSP!B30:AG36`, its title is in `B28`, and its notes are in `B29`.

dsp_table_04 = parse_table_set(
    "DSP",
    "Green Energy Exports — Queensland, summer";
    title_range = "B28:B28",
    note_ranges = ["B29:B29"],
    table_range = "B30:AG36",
)
show_table(dsp_table_04)

# ### Green Energy Exports — Queensland, winter
#
# The table is in `DSP!B39:AG45`, and its title is in `B38`.

dsp_table_05 = parse_table_set(
    "DSP",
    "Green Energy Exports — Queensland, winter";
    title_range = "B38:B38",
    note_ranges = String[],
    table_range = "B39:AG45",
)
show_table(dsp_table_05)

# ### Green Energy Exports — South Australia, summer
#
# The table is in `DSP!B49:AG55`, its title is in `B47`, and its notes are in `B48`.

dsp_table_06 = parse_table_set(
    "DSP",
    "Green Energy Exports — South Australia, summer";
    title_range = "B47:B47",
    note_ranges = ["B48:B48"],
    table_range = "B49:AG55",
)
show_table(dsp_table_06)

# ### Green Energy Exports — South Australia, winter
#
# The table is in `DSP!B58:AG64`, and its title is in `B57`.

dsp_table_07 = parse_table_set(
    "DSP",
    "Green Energy Exports — South Australia, winter";
    title_range = "B57:B57",
    note_ranges = String[],
    table_range = "B58:AG64",
)
show_table(dsp_table_07)

# ### Green Energy Exports — Tasmania, summer
#
# The table is in `DSP!B68:AG74`, its title is in `B66`, and its notes are in `B67`.

dsp_table_08 = parse_table_set(
    "DSP",
    "Green Energy Exports — Tasmania, summer";
    title_range = "B66:B66",
    note_ranges = ["B67:B67"],
    table_range = "B68:AG74",
)
show_table(dsp_table_08)

# ### Green Energy Exports — Tasmania, winter
#
# The table is in `DSP!B77:AG83`, and its title is in `B76`.

dsp_table_09 = parse_table_set(
    "DSP",
    "Green Energy Exports — Tasmania, winter";
    title_range = "B76:B76",
    note_ranges = String[],
    table_range = "B77:AG83",
)
show_table(dsp_table_09)

# ### Green Energy Exports — Victoria, summer
#
# The table is in `DSP!B87:AG93`, its title is in `B85`, and its notes are in `B86`.

dsp_table_10 = parse_table_set(
    "DSP",
    "Green Energy Exports — Victoria, summer";
    title_range = "B85:B85",
    note_ranges = ["B86:B86"],
    table_range = "B87:AG93",
)
show_table(dsp_table_10)

# ### Green Energy Exports — Victoria, winter
#
# The table is in `DSP!B96:AG102`, and its title is in `B95`.

dsp_table_11 = parse_table_set(
    "DSP",
    "Green Energy Exports — Victoria, winter";
    title_range = "B95:B95",
    note_ranges = String[],
    table_range = "B96:AG102",
)
show_table(dsp_table_11)

# ### Progressive Change — New South Wales, summer
#
# The table is in `DSP!B108:AG114`, its title is in `B105`, and its notes are in `B106:B107` and `B115`.

dsp_table_12 = parse_table_set(
    "DSP",
    "Progressive Change — New South Wales, summer";
    title_range = "B105:B105",
    note_ranges = ["B106:B107", "B115:B115"],
    table_range = "B108:AG114",
)
show_table(dsp_table_12)

# ### Progressive Change — New South Wales, winter
#
# The table is in `DSP!B118:AG124`, and its title is in `B117`.

dsp_table_13 = parse_table_set(
    "DSP",
    "Progressive Change — New South Wales, winter";
    title_range = "B117:B117",
    note_ranges = String[],
    table_range = "B118:AG124",
)
show_table(dsp_table_13)

# ### Progressive Change — Queensland, summer
#
# The table is in `DSP!B128:AG134`, its title is in `B126`, and its notes are in `B127`.

dsp_table_14 = parse_table_set(
    "DSP",
    "Progressive Change — Queensland, summer";
    title_range = "B126:B126",
    note_ranges = ["B127:B127"],
    table_range = "B128:AG134",
)
show_table(dsp_table_14)

# ### Progressive Change — Queensland, winter
#
# The table is in `DSP!B137:AG143`, and its title is in `B136`.

dsp_table_15 = parse_table_set(
    "DSP",
    "Progressive Change — Queensland, winter";
    title_range = "B136:B136",
    note_ranges = String[],
    table_range = "B137:AG143",
)
show_table(dsp_table_15)

# ### Progressive Change — South Australia, summer
#
# The table is in `DSP!B147:AG153`, its title is in `B145`, and its notes are in `B146`.

dsp_table_16 = parse_table_set(
    "DSP",
    "Progressive Change — South Australia, summer";
    title_range = "B145:B145",
    note_ranges = ["B146:B146"],
    table_range = "B147:AG153",
)
show_table(dsp_table_16)

# ### Progressive Change — South Australia, winter
#
# The table is in `DSP!B156:AG162`, and its title is in `B155`.

dsp_table_17 = parse_table_set(
    "DSP",
    "Progressive Change — South Australia, winter";
    title_range = "B155:B155",
    note_ranges = String[],
    table_range = "B156:AG162",
)
show_table(dsp_table_17)

# ### Progressive Change — Tasmania, summer
#
# The table is in `DSP!B166:AG172`, its title is in `B164`, and its notes are in `B165`.

dsp_table_18 = parse_table_set(
    "DSP",
    "Progressive Change — Tasmania, summer";
    title_range = "B164:B164",
    note_ranges = ["B165:B165"],
    table_range = "B166:AG172",
)
show_table(dsp_table_18)

# ### Progressive Change — Tasmania, winter
#
# The table is in `DSP!B175:AG181`, and its title is in `B174`.

dsp_table_19 = parse_table_set(
    "DSP",
    "Progressive Change — Tasmania, winter";
    title_range = "B174:B174",
    note_ranges = String[],
    table_range = "B175:AG181",
)
show_table(dsp_table_19)

# ### Progressive Change — Victoria, summer
#
# The table is in `DSP!B185:AG191`, its title is in `B183`, and its notes are in `B184`.

dsp_table_20 = parse_table_set(
    "DSP",
    "Progressive Change — Victoria, summer";
    title_range = "B183:B183",
    note_ranges = ["B184:B184"],
    table_range = "B185:AG191",
)
show_table(dsp_table_20)

# ### Progressive Change — Victoria, winter
#
# The table is in `DSP!B194:AG200`, and its title is in `B193`.

dsp_table_21 = parse_table_set(
    "DSP",
    "Progressive Change — Victoria, winter";
    title_range = "B193:B193",
    note_ranges = String[],
    table_range = "B194:AG200",
)
show_table(dsp_table_21)

# ### Step Change — New South Wales, summer
#
# The table is in `DSP!B206:AG212`, its title is in `B203`, and its notes are in `B204:B205` and `B213`.

dsp_table_22 = parse_table_set(
    "DSP",
    "Step Change — New South Wales, summer";
    title_range = "B203:B203",
    note_ranges = ["B204:B205", "B213:B213"],
    table_range = "B206:AG212",
)
show_table(dsp_table_22)

# ### Step Change — New South Wales, winter
#
# The table is in `DSP!B216:AG222`, and its title is in `B215`.

dsp_table_23 = parse_table_set(
    "DSP",
    "Step Change — New South Wales, winter";
    title_range = "B215:B215",
    note_ranges = String[],
    table_range = "B216:AG222",
)
show_table(dsp_table_23)

# ### Step Change — Queensland, summer
#
# The table is in `DSP!B226:AG232`, its title is in `B224`, and its notes are in `B225`.

dsp_table_24 = parse_table_set(
    "DSP",
    "Step Change — Queensland, summer";
    title_range = "B224:B224",
    note_ranges = ["B225:B225"],
    table_range = "B226:AG232",
)
show_table(dsp_table_24)

# ### Step Change — Queensland, winter
#
# The table is in `DSP!B235:AG241`, and its title is in `B234`.

dsp_table_25 = parse_table_set(
    "DSP",
    "Step Change — Queensland, winter";
    title_range = "B234:B234",
    note_ranges = String[],
    table_range = "B235:AG241",
)
show_table(dsp_table_25)

# ### Step Change — South Australia, summer
#
# The table is in `DSP!B245:AG251`, its title is in `B243`, and its notes are in `B244`.

dsp_table_26 = parse_table_set(
    "DSP",
    "Step Change — South Australia, summer";
    title_range = "B243:B243",
    note_ranges = ["B244:B244"],
    table_range = "B245:AG251",
)
show_table(dsp_table_26)

# ### Step Change — South Australia, winter
#
# The table is in `DSP!B254:AG260`, and its title is in `B253`.

dsp_table_27 = parse_table_set(
    "DSP",
    "Step Change — South Australia, winter";
    title_range = "B253:B253",
    note_ranges = String[],
    table_range = "B254:AG260",
)
show_table(dsp_table_27)

# ### Step Change — Tasmania, summer
#
# The table is in `DSP!B264:AG270`, its title is in `B262`, and its notes are in `B263`.

dsp_table_28 = parse_table_set(
    "DSP",
    "Step Change — Tasmania, summer";
    title_range = "B262:B262",
    note_ranges = ["B263:B263"],
    table_range = "B264:AG270",
)
show_table(dsp_table_28)

# ### Step Change — Tasmania, winter
#
# The table is in `DSP!B273:AG279`, and its title is in `B272`.

dsp_table_29 = parse_table_set(
    "DSP",
    "Step Change — Tasmania, winter";
    title_range = "B272:B272",
    note_ranges = String[],
    table_range = "B273:AG279",
)
show_table(dsp_table_29)

# ### Step Change — Victoria, summer
#
# The table is in `DSP!B283:AG289`, its title is in `B281`, and its notes are in `B282`.

dsp_table_30 = parse_table_set(
    "DSP",
    "Step Change — Victoria, summer";
    title_range = "B281:B281",
    note_ranges = ["B282:B282"],
    table_range = "B283:AG289",
)
show_table(dsp_table_30)

# ### Step Change — Victoria, winter
#
# The table is in `DSP!B292:AG298`, and its title is in `B291`.

dsp_table_31 = parse_table_set(
    "DSP",
    "Step Change — Victoria, winter";
    title_range = "B291:B291",
    note_ranges = String[],
    table_range = "B292:AG298",
)
show_table(dsp_table_31)

# ## How ParseISP uses it
#
# The price bands `$300 - $500`, `$500 - $1,000`, `$1,000 - $7,500`, and `$7,500 +` are the `DSP_BAND1` to `DSP_BAND4` rows of `DER`, and `Reliability Response` is the `DSP_BANDRR` row.
# ParseISP subtracts the total of the band below, so `DER_pred_sched` gives only the MW that each band adds.
# [Demand-side participation, EVs, and rooftop PV](../../../../../editions/isp2024.md#Demand-side-participation,-EVs,-and-rooftop-PV) gives the price of each band in `DER.cost_red`.

# ## Where to go next
#
# - [2024 ISP source data index](../../source-data.md)
# - [Preprocessing workflow](../../../../../editions/isp2024-preprocessing.md)
