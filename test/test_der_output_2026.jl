function _test_dsp_ids(demand)
    names = [
        "$(row.name)_$(band.band_key)" for row in eachrow(demand) for
        band in eachrow(ParseISP.dsp_der_bands(ParseISP.ISP26_DSP_PRICE_BANDS))
    ]
    return ParseISP.static_ids!(ParseISP.StaticIDRegistry(ISP26()), :der, names)
end

using DataFrames
using Test
using Dates

function _isp2026_dsp_contract_source(; season = "Summer")
    price_bands = ["\$300-\$500", "\$500-\$7500", "\$7500+", "Reliability Response"]
    n = length(price_bands)
    return DataFrame(
        "source_row" => collect(10:(9+n)),
        "scenario_id" => fill(2, n),
        "Region" => fill("VIC", n),
        "Price band" => price_bands,
        "Scenario" => fill("Step Change", n),
        "Season" => fill(season, n),
        "2025-26" => Float64.(1:n),
    )
end

@testset "2026 ISP DSP schedule adapters" begin
    bus = DataFrame(
        name = ["SNW", "SQ", "CSA", "TAS", "MEL", "NQ"],
        id_area = [2, 1, 5, 4, 3, 1],
        ref = [true, true, true, true, true, false],
    )
    allocations = ParseISP.reference_bus_allocations(bus)
    @test Dict(zip(allocations.region, allocations.subregion)) ==
          Dict("NSW" => "SNW", "QLD" => "SQ", "SA" => "CSA", "TAS" => "TAS", "VIC" => "MEL")

    clamp_source = _isp2026_dsp_contract_source()
    clamp_source[4, Symbol("2025-26")] = 2.97
    clamped = ParseISP.normalize_isp2026_dsp_availability(clamp_source)
    @test clamped.available_mw == [1.0, 1.0, 1.0, 0.0]
end

@testset "2026 ISP DER output contract" begin
    @testset "four incremental DSP bands" begin
        source = _isp2026_dsp_contract_source()
        normalized = ParseISP.normalize_isp2026_dsp_availability(source)
        @test normalized.band_key == ["DSP_BAND1", "DSP_BAND2", "DSP_BAND3", "DSP_BANDRR"]
        @test normalized.season == fill(:summer, 4)
        @test normalized.period == fill("2025-26", 4)
        winter = ParseISP.normalize_isp2026_dsp_availability(
            _isp2026_dsp_contract_source(season = "Winter"),
        )
        @test winter.season == fill(:winter, 4)
        @test winter.period == fill("2026", 4)
        @test normalized.available_mw == [1.0, 1.0, 1.0, 1.0]

        shuffled = source[[3, 1, 4, 2], :]
        reshuffled = ParseISP.normalize_isp2026_dsp_availability(shuffled)
        @test reshuffled.band_key == normalized.band_key
        @test reshuffled.available_mw == normalized.available_mw
    end

    @testset "shared MOD_DER projection and Demand foreign keys" begin
        demand = DataFrame(
            id_dem = [4, 9],
            id_bus = [1, 2],
            name = ["DEM_VIC", "DEM_TAS"],
            controllable = [true, true],
        )
        target = ParseISP.schema_to_dataframe(ParseISP.MOD_DER)
        ids = ParseISP.populate_dsp_der_identities!(
            target,
            demand,
            ParseISP.dsp_der_bands(ParseISP.ISP26_DSP_PRICE_BANDS),
            _test_dsp_ids(demand),
        )

        @test target.id_der == collect(1:8)
        @test target.id_dem == vcat(fill(4, 4), fill(9, 4))
        @test target.name == [
            "DEM_$(region)_DSP_BAND$(band)" for region in ("VIC", "TAS") for
            band in ("1", "2", "3", "RR")
        ]
        @test target.cost_red == repeat([500.0, 7500.0, 7501.0, 43060.0], 2)
        @test ids[(4, "DSP_BAND1")] == 1
        @test ids[(9, "DSP_BANDRR")] == 8
        # Two Demands sharing one id must fail rather than give two DSP bands one key.
        ambiguous_demand = DataFrame(
            id_dem = [4, 4],
            id_bus = [1, 2],
            name = ["DEM_VIC", "DEM_VIC_DUP"],
            controllable = [true, true],
        )
        @test_throws ArgumentError ParseISP.populate_dsp_der_identities!(
            ParseISP.schema_to_dataframe(ParseISP.MOD_DER),
            ambiguous_demand,
            ParseISP.dsp_der_bands(ParseISP.ISP26_DSP_PRICE_BANDS),
            _test_dsp_ids(ambiguous_demand),
        )

        ev_demand = DataFrame(
            output_order = [1, 2],
            id_dem = [4, 9],
            id_bus = [1, 2],
            name = ["DEM_CNSW", "DEM_MEL"],
            bus_name = ["CNSW", "MEL"],
        )
        ev_rows =
            ParseISP.build_ev_der_identity_rows(ev_demand, ParseISP.ISP26_DSP_PRICE_BANDS)
        ev_target = ParseISP.schema_to_dataframe(ParseISP.MOD_DER)
        ev_ids = ParseISP.populate_ev_der_identities!(
            ev_target,
            ev_demand,
            Dict("CNSW" => 1, "MEL" => 2),
            ev_rows,
            Dict("DEM_CNSW_EV" => 1, "DEM_MEL_EV" => 2),
        )
        @test ev_target.id_der == [1, 2]
        @test ev_target.name == ["DEM_CNSW_EV", "DEM_MEL_EV"]
        @test ev_target.id_dem == [4, 9]
        @test ev_target.cost_red == [43060.0, 43060.0]
        @test ev_ids == Dict("CNSW" => 1, "MEL" => 2)
    end
end
