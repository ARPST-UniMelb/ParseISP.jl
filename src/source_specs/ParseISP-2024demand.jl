#! format: off
const ISP24_DSP_SOURCE_LAYOUTS = [
    (scenario = "Progressive Change", region = "QLD", season = "SUMMER", cell_range = "B128:AG133"),
    (scenario = "Progressive Change", region = "QLD", season = "WINTER", cell_range = "B137:AG142"),
    (scenario = "Progressive Change", region = "NSW", season = "SUMMER", cell_range = "B108:AG113"),
    (scenario = "Progressive Change", region = "NSW", season = "WINTER", cell_range = "B118:AG123"),
    (scenario = "Progressive Change", region = "SA", season = "SUMMER", cell_range = "B147:AG152"),
    (scenario = "Progressive Change", region = "SA", season = "WINTER", cell_range = "B156:AG161"),
    (scenario = "Progressive Change", region = "TAS", season = "SUMMER", cell_range = "B166:AG171"),
    (scenario = "Progressive Change", region = "TAS", season = "WINTER", cell_range = "B175:AG180"),
    (scenario = "Progressive Change", region = "VIC", season = "SUMMER", cell_range = "B185:AG190"),
    (scenario = "Progressive Change", region = "VIC", season = "WINTER", cell_range = "B194:AG199"),
    (scenario = "Step Change", region = "QLD", season = "SUMMER", cell_range = "B226:AG231"),
    (scenario = "Step Change", region = "QLD", season = "WINTER", cell_range = "B235:AG240"),
    (scenario = "Step Change", region = "NSW", season = "SUMMER", cell_range = "B206:AG211"),
    (scenario = "Step Change", region = "NSW", season = "WINTER", cell_range = "B216:AG221"),
    (scenario = "Step Change", region = "SA", season = "SUMMER", cell_range = "B245:AG250"),
    (scenario = "Step Change", region = "SA", season = "WINTER", cell_range = "B254:AG259"),
    (scenario = "Step Change", region = "TAS", season = "SUMMER", cell_range = "B264:AG269"),
    (scenario = "Step Change", region = "TAS", season = "WINTER", cell_range = "B273:AG278"),
    (scenario = "Step Change", region = "VIC", season = "SUMMER", cell_range = "B283:AG288"),
    (scenario = "Step Change", region = "VIC", season = "WINTER", cell_range = "B292:AG297"),
    (scenario = "Green Energy Exports", region = "QLD", season = "SUMMER", cell_range = "B30:AG35"),
    (scenario = "Green Energy Exports", region = "QLD", season = "WINTER", cell_range = "B39:AG44"),
    (scenario = "Green Energy Exports", region = "NSW", season = "SUMMER", cell_range = "B10:AG15"),
    (scenario = "Green Energy Exports", region = "NSW", season = "WINTER", cell_range = "B20:AG25"),
    (scenario = "Green Energy Exports", region = "SA", season = "SUMMER", cell_range = "B49:AG54"),
    (scenario = "Green Energy Exports", region = "SA", season = "WINTER", cell_range = "B58:AG63"),
    (scenario = "Green Energy Exports", region = "TAS", season = "SUMMER", cell_range = "B68:AG73"),
    (scenario = "Green Energy Exports", region = "TAS", season = "WINTER", cell_range = "B77:AG82"),
    (scenario = "Green Energy Exports", region = "VIC", season = "SUMMER", cell_range = "B87:AG92"),
    (scenario = "Green Energy Exports", region = "VIC", season = "WINTER", cell_range = "B96:AG101"),
]
#! format: on

# Each DSP block's `cell_range` starts at its "Price band" header row; the season caption
# ("Summer" or "Winter") is the cell above it. The region caption sits two rows above the
# region's Summer block, and each scenario caption appears once above its first region.
const ISP24_DSP_REGION_CAPTIONS = Dict(
    "NSW" => "New South Wales",
    "QLD" => "Queensland",
    "SA" => "South Australia",
    "TAS" => "Tasmania",
    "VIC" => "Victoria",
)
const ISP24_DSP_SCENARIO_CAPTION_ROWS =
    Dict("Green Energy Exports" => 7, "Progressive Change" => 105, "Step Change" => 203)

_isp2024_dsp_first_row(cell_range) =
    parse(Int, match(r"^[A-Z]+(\d+):", cell_range).captures[1])

function _isp2024_dsp_caption_ranges(layout)
    row = _isp2024_dsp_first_row(layout.cell_range)
    summer = only(
        other for
        other in ISP24_DSP_SOURCE_LAYOUTS if other.scenario == layout.scenario &&
            other.region == layout.region &&
            other.season == "SUMMER"
    )
    region_row = _isp2024_dsp_first_row(summer.cell_range) - 2
    scenario_row = ISP24_DSP_SCENARIO_CAPTION_ROWS[layout.scenario]
    notes = if layout.region == "NSW" && layout.season == "SUMMER"
        layout.scenario == "Green Energy Exports" ?
        ["B2:B3", "O3:O4", "B4:B4", "B5:B5"] : ["B2:B3", "O3:O4", "B5:B5"]
    else
        ["B2:B3", "O3:O4"]
    end
    append!(notes, ["B$(scenario_row):B$(scenario_row)", "B$(region_row):B$(region_row)"])
    return (title_range = "B$(row - 1):B$(row - 1)", note_ranges = notes)
end

const ISP24_DSP_SOURCE_SPECS = XlsxSourceSpec[
    _isp2024_xlsx_source(
        id = Symbol(
            "dsp_",
            replace(lowercase(strip(string(layout.scenario))), r"[^a-z0-9]+" => "_"),
            "_",
            lowercase(layout.region),
            "_",
            lowercase(layout.season),
        ),
        worksheet = "DSP",
        cell_range = layout.cell_range,
        description = "DSP, Demand Side Participation (MW) — $(layout.scenario), $(ISP24_DSP_REGION_CAPTIONS[layout.region]), $(titlecase(lowercase(layout.season))) (columns are $(layout.season == "SUMMER" ? "financial" : "calendar") years)",
        title_range = _isp2024_dsp_caption_ranges(layout).title_range,
        note_ranges = _isp2024_dsp_caption_ranges(layout).note_ranges,
        source_family = :demand_side_participation,
        consumer = :dsp_schedules,
    ) for layout in ISP24_DSP_SOURCE_LAYOUTS
]

const ISP24_DSP_SOURCE_SPEC_BY_KEY = Dict(
    (layout.scenario, layout.region, layout.season) => spec for
    (layout, spec) in zip(ISP24_DSP_SOURCE_LAYOUTS, ISP24_DSP_SOURCE_SPECS)
)

register_source_specs!(ISP24_DSP_SOURCE_SPECS...)
