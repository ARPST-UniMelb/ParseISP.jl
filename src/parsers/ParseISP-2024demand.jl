function _isp_demand_trace_filename(
    ::Val{2024},
    directory::AbstractString,
    filename::AbstractString,
)
    source = match(
        r"^([A-Z]+)_RefYear_(\d{4})_(PROGRESSIVE_CHANGE|STEP_CHANGE|HYDROGEN_EXPORT)_POE(10|50)_(OPSO_MODELLING_PVLITE|OPSO_MODELLING|PV_TOT)\.csv$",
        filename,
    )
    source === nothing && return nothing
    subregion, reference, scenario, poe, component = source.captures
    folder_scenario =
        first((name for (name, code) in ISP24_DEMAND_LABEL_BY_SCENARIO if code == scenario))
    basename(directory) == "demand_$(subregion)_$(folder_scenario)" &&
    haskey(NAME_BY_BUS, subregion) &&
    (2011 <= parse(Int, reference) <= 2023 || reference == "4006") || throw(
        ArgumentError("Inconsistent prepared demand source: $(directory)/$(filename)."),
    )
    return (
        component = String(component),
        area = missing,
        reference_year = Int16(parse(Int, reference)),
        poe = Int8(parse(Int, poe)),
    )
end

const _ISP24_DSP_REGION_ORDER = ["QLD", "NSW", "VIC", "TAS", "SA"]
const _ISP24_DSP_SEASON_ORDER = [("SUM", :summer), ("WIN", :winter)]

# Use the NEM market price cap (MPC) as this edition's Demand VOLL convention.
# AEMC lists the 2024–25 cap at $17,500/MWh:
# https://www.aemc.gov.au/news-centre/media-releases/2024-25-market-price-cap-now-available
const _ISP24_DEMAND_VOLL_PER_MWH = 17500.0

# The AER 2024 NEM residential value of customer reliability, $41.48/kWh (AER 2024 VCR final
# report, Table 1, PDF p. 8):
# https://aer.gov.au/system/files/2024-12/2024-12-18%20AER%20-%20Final%20report%20-%202024%20VCR%20review_0.pdf
const _AER_2024_VCR_PER_MWH = 41480.0

# NOTE: The 2024 IASR gives no price per band. The 2024 PLEXOS models bid two blocks per region
# (`DSP Bid Price`): the first three bands' total at 300 $/MWh, the floor of the lowest band, and
# the `$7,500 +` band with Reliability Response at 16,600 $/MWh. As the blocks simplify the IASR,
# ParseISP keeps the five IASR bands and costs each at its lower price.
# NOTE: Costing Reliability Response, and so EV demand reduction, at `_AER_2024_VCR_PER_MWH`
# is a maintainer decision.
# NOTE: The ISP 2026 counterpart costs each band at its upper price.
const ISP24_DSP_PRICE_BANDS = [
    "\$300 - \$500" => 300.0,
    "\$500 - \$1,000" => 500.0,
    "\$1,000 - \$7,500" => 1000.0,
    "\$7,500 +" => 7500.0,
    "Reliability Response" => _AER_2024_VCR_PER_MWH,
]

function _isp2024_dsp_source_table(
    inputs_workbook::ISP2024InputsWorkbook,
    scenario,
    region,
    season,
)
    source = ISP24_DSP_SOURCE_SPEC_BY_KEY[(scenario, region, season)]
    return ParseISP.read_xlsx_with_header(inputs_workbook, source)
end

function _isp2024_dsp_availability(inputs_workbook::ISP2024InputsWorkbook)::DataFrame
    bands = dsp_der_bands(ISP24_DSP_PRICE_BANDS)
    rows = NamedTuple[]
    for scenario in keys(ParseISP.ISP24_SCENARIO_ID_BY_NAME)
        for region in _ISP24_DSP_REGION_ORDER
            for (season_key, season) in _ISP24_DSP_SEASON_ORDER
                table = _isp2024_dsp_source_table(
                    inputs_workbook,
                    scenario,
                    region,
                    season_key == "SUM" ? "SUMMER" : "WINTER",
                )
                fy_names = names(table)[2:end]
                for (source_row, label) in enumerate(table[!, 1])
                    band = dsp_band(bands, String(label))
                    for financial_year in fy_names
                        raw_value = table[source_row, Symbol(financial_year)]
                        raw_value isa Real || throw(
                            ArgumentError(
                                "2024 ISP DSP source $(scenario)/$(region)/$(season_key) " *
                                "has a non-numeric $(label) value for $(financial_year)",
                            ),
                        )
                        push!(
                            rows,
                            (
                                source_row = source_row,
                                scenario = Int(
                                    ParseISP.ISP24_SCENARIO_ID_BY_NAME[scenario],
                                ),
                                region = region,
                                season = season,
                                band_order = Int(band.output_order),
                                band_key = String(band.band_key),
                                period = String(financial_year),
                                value = Float64(raw_value),
                            ),
                        )
                    end
                end
            end
        end
    end
    return DataFrame(rows)
end

function _isp2024_dsp_dates(inputs_workbook::ISP2024InputsWorkbook)::DataFrame
    labels(season) = names(
        _isp2024_dsp_source_table(
            inputs_workbook,
            first(keys(ParseISP.ISP24_SCENARIO_ID_BY_NAME)),
            "QLD",
            season,
        ),
    )[2:end]
    return dsp_dates(_ISP24_DSP_REGION_ORDER, labels("SUMMER"), labels("WINTER"))
end

"""Build incremental 2024 ISP DSP availability and state dates."""
_build_isp2024_dsp_inputs(inputs_workbook::ISP2024InputsWorkbook)::NamedTuple = (
    availability = incremental_dsp_availability(_isp2024_dsp_availability(inputs_workbook)),
    dates = _isp2024_dsp_dates(inputs_workbook),
)
