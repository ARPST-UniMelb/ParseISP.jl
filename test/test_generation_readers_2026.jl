using XLSX
using Test

_generation_source_names(id) = getfield.(ParseISP.source_spec(id, 2026).columns, :name)

function _write_generation_rows!(sheet, start_row, start_column, rows)
    for (row_offset, row) in enumerate(rows), (column_offset, value) in enumerate(row)
        sheet[start_row+row_offset-1, start_column+column_offset-1] =
            value === nothing ? missing : value
    end
end

@testset "2026 ISP seasonal Winter reader" begin
    mktempdir() do directory
        workbook = joinpath(directory, "seasonal.xlsm")
        XLSX.openxlsx(workbook, mode = "w") do file
            sheet = XLSX.addsheet!(file, "Seasonal ratings")
            first_header = Any[fill(missing, 34)...]
            first_header[5] = "Summer Peak"
            first_header[15] = "Summer Typical"
            first_header[25] = "Winter"
            second_header = Any[fill(missing, 34)...]
            second_header[1:4] = ["IASR ID", "Power Station", "Status", "Region"]
            for (offset, year) in enumerate(2025:2034)
                financial_year = "$(year)-$(lpad(mod(year + 1, 100), 2, '0'))"
                second_header[4+offset] = financial_year
                second_header[14+offset] = financial_year
                second_header[24+offset] = year
            end
            values = Any[fill(missing, 34)...]
            values[1:4] = ["WARATAH", "Waratah Super Battery", "Committed", "NSW"]
            values[26] = 0.0
            values[27] = 150.0
            values[34] = 850.2
            _write_generation_rows!(sheet, 43, 2, [first_header, second_header, values])
        end
        seasonal = ParseISP.read_isp2026_seasonal_ratings(_isp2026_test_sources(workbook))
        waratah = only(
            filter(
                row ->
                    !ismissing(row[Symbol("IASR ID")]) &&
                    row[Symbol("IASR ID")] == "WARATAH",
                eachrow(seasonal),
            ),
        )
        @test waratah[Symbol("Winter 2026")] == 0.0
        @test waratah[Symbol("Winter 2027")] == 150.0
        @test waratah[Symbol("Winter 2034")] == 850.2
    end
end

@testset "2026 Summary Mapping catalogue preserves candidate identity" begin
    keys = [
        "Named existing",
        "Named committed",
        "Named anticipated",
        "Named additional",
        "NQ OCGT Small",
        "CQ OCGT Small",
        "GG OCGT Small",
        "SQ OCGT Small",
        "NQ OCGT Large",
    ]
    mapping = DataFrames.DataFrame(
        :source_row => [7, 8, 9, 10, 823, 824, 825, 826, 839],
        :source_section => [fill(:named_asset, 4); fill(:new_entrant_asset, 5)],
        Symbol("IASR ID / DLT names") => keys,
        Symbol("Power Station") => keys,
        Symbol("Technology Type") => [fill("OCGT (small GT)", 8); "OCGT (large GT)"],
        Symbol("Fuel type") => fill("Gas", 9),
        :Region => fill("QLD", 9),
        Symbol("Sub-region") => [fill("NQ", 4); "NQ"; "CQ"; "GG"; "SQ"; "NQ"],
        Symbol("REZ ID") => fill("Not Applicable", 9),
        Symbol("REZ Location") => fill("Not Applicable", 9),
        :Status => vcat(
            ["Existing", "Committed", "Anticipated", "Additional policy-supported project"],
            fill("New Entrant", 5),
        ),
        Symbol("Regional build cost zone") => fill("QLD", 9),
        Symbol("Forced outage rate") => fill("OCGT", 9),
    )
    rez = DataFrames.DataFrame(ID = ["Q1"])
    named, candidates = mapping[1:4, :], mapping[5:9, :]
    catalogue = ParseISP.normalize_isp2026_asset_catalogue(named, candidates, rez)
    @test catalogue.asset_key == keys
    @test catalogue.investment == [fill(false, 4); fill(true, 5)]
    @test catalogue.subregion[5:8] == ["NQ", "CQ", "GG", "SQ"]
    @test catalogue.technology[9] == "OCGT (large GT)"
    new_capacity = DataFrames.DataFrame(
        Symbol("Technology Type") => ["OCGT (small GT)", "OCGT (large GT)"],
        Symbol("Unit size (MW)") => [33.7, 265.0],
        Symbol("Number of units") => [6, 1],
        Symbol("Total plant size (MW)") => [202.2, 265.0],
        :source_row => [11, 12],
    )
    emissions = DataFrames.DataFrame(
        :Technology => new_capacity[!, "Technology Type"],
        Symbol("Scope 1 emissions intensity (kg/MWh as-gen)") => [500.0, 600.0],
        :source_row => [9, 10],
    )
    reliability = DataFrames.DataFrame(
        Symbol("Fuel type") => new_capacity[!, "Technology Type"],
        Symbol("Full outage (% of time)") => [0.02, 0.02],
        Symbol("Partial outage (% of time)") => [missing, missing],
        Symbol("Partial Outage Derating Factor (%)") => [missing, missing],
        Symbol("Full outage MTTR (hrs)") => [75, 22],
        Symbol("Partial outage MTTR (hrs)") => [missing, missing],
        :source_row => [64, 65],
    )
    for field in (
        "Forced outage rate",
        "Partial outage (% of time)",
        "Mean time to repair",
        "Partial outage",
    )
        catalogue[!, field] = catalogue.technology
    end
    properties = ParseISP.enrich_isp2026_candidate_properties(
        catalogue,
        new_capacity,
        emissions,
        reliability,
        DataFrames.DataFrame(),
    )
    @test properties.unit_size_mw[5:8] == fill(33.7, 4)
    @test properties.plant_size_mw[5:8] == fill(202.2, 4)
    @test properties.emissions_kg_per_mwh[5:9] == [500, 500, 500, 500, 600]

    new_data_summary = DataFrames.DataFrame(
        Symbol("IASR ID") => keys[5:9],
        Symbol("Maximum capacity (MW)") => [33.7, 33.7, 33.7, 33.7, 265.0],
        Symbol("FOM (\$/kW/annum)") => [18.0, 18.1, 18.2, 18.3, 14.3],
        Symbol("VOM \n(\$/MWh sent-out)") => [16.0, 16.1, 16.2, 16.3, 8.2],
        Symbol("Heat rate\n(GJ/MWh HHV s.o.)") => fill(10.9, 5),
        Symbol("Auxiliary load (% of nameplate capacity)") => fill(1.5, 5),
        Symbol("Fuel cost (\$/GJ)1") => fill(12.1, 5),
        Symbol("Scope 1 Emissions (kg/MWh)") => fill(545.4, 5),
        Symbol("SRMC (\$/MWh)") => fill(40.0, 5),
        :source_row => collect(42:46),
    )
    properties_with_source = ParseISP.enrich_isp2026_candidate_properties(
        catalogue,
        new_capacity,
        emissions,
        reliability,
        DataFrames.DataFrame();
        new_entrant_data_summary = new_data_summary,
    )
    @test properties_with_source.new_entrant_maximum_capacity_mw[5:9] ==
          [33.7, 33.7, 33.7, 33.7, 265.0]
    @test properties_with_source.new_entrant_fom[5:9] == [18.0, 18.1, 18.2, 18.3, 14.3]

    capacity = DataFrames.DataFrame(
        Symbol("IASR ID") => keys[1:4],
        Symbol("Installed capacity (MW)") => [10, 20, 30, 40],
        Symbol("Storage Capacity (MWh)") => fill(missing, 4),
        Symbol("Commissioning date") => fill(missing, 4),
        :Policy => fill(missing, 4),
        :source_row => collect(11:14),
    )
    no_seasonal_ratings = DataFrames.DataFrame(
        Symbol("IASR ID") => String[],
        :rating_year => Int[],
        :state => Symbol[],
        :rating_mw => Union{Missing,Float64}[],
        :source_row => Int[],
    )
    normalized_capacity = ParseISP.normalize_isp2026_generator_maximum_capacity_source(
        capacity,
        no_seasonal_ratings,
        ParseISP._isp2026_static_reconcile_capacity(catalogue, capacity),
    )
    enriched = ParseISP.enrich_isp2026_named_capacity(catalogue, normalized_capacity)
    @test enriched.installed_capacity_mw[1:4] == [10, 20, 30, 40]
    @test all(ismissing, enriched.installed_capacity_mw[5:9])

    # A candidate with an unknown subregion or REZ must fail rather than build in no bus.
    for (column, value) in (("Sub-region", "UNKNOWN"), ("REZ ID", "UNKNOWN"))
        unknown = copy(candidates)
        unknown[1, column] = value
        @test_throws ArgumentError ParseISP.normalize_isp2026_asset_catalogue(
            named,
            unknown,
            rez,
        )
    end
end

@testset "2026 named New Entrant PHES storage properties prefer IASR ID" begin
    catalogue = DataFrames.DataFrame(
        :source_section => fill(:new_entrant_asset, 2),
        :asset_key => ["BOTN - Cethana - 20h", "Generic PHES candidate"],
        :technology => fill("Pumped Hydro (24hrs storage)", 2),
        :source_row => [1301, 1302],
        Symbol("Forced outage rate") => fill("Hydro", 2),
        Symbol("Partial outage (% of time)") => fill("Hydro", 2),
        Symbol("Mean time to repair") => fill("Hydro", 2),
        Symbol("Partial outage") => fill("Hydro", 2),
    )
    capacity = DataFrames.DataFrame(
        Symbol("Technology Type") => ["Pumped Hydro (24hrs storage)"],
        Symbol("Unit size (MW)") => [1.0],
        Symbol("Number of units") => [750],
        Symbol("Total plant size (MW)") => [750.0],
        :source_row => [12],
    )
    emissions = DataFrames.DataFrame(
        :Technology => ["Pumped Hydro (24hrs storage)"],
        Symbol("Scope 1 emissions intensity (kg/MWh as-gen)") => [0.0],
        :source_row => [9],
    )
    reliability = DataFrames.DataFrame(
        Symbol("Fuel type") => ["Hydro"],
        Symbol("Full outage (% of time)") => [0.015],
        Symbol("Partial outage (% of time)") => [missing],
        Symbol("Partial Outage Derating Factor (%)") => [missing],
        Symbol("Full outage MTTR (hrs)") => [27.0],
        Symbol("Partial outage MTTR (hrs)") => [missing],
        :source_row => [64],
    )
    storage = DataFrames.DataFrame(
        :join_key => ["Pumped Hydro (24hrs storage)", "BOTN - Cethana - 20h"],
        :source_family => fill(:new_entrant_pumped_hydro_storage_properties, 2),
        :duration_hours => [24.0, 20.0],
        :charge_efficiency => [0.76, 0.80],
        :discharge_efficiency => [1.0, 0.9],
        :maximum_state_of_charge => [1.0, 1.0],
        :minimum_state_of_charge => Union{Missing,Float64}[missing, missing],
        :round_trip_efficiency => [0.76, 0.72],
        :annual_degradation => [0.0, 0.0],
        :source_row => [26, 24],
    )

    properties = ParseISP.enrich_isp2026_candidate_properties(
        catalogue,
        capacity,
        emissions,
        reliability,
        storage,
    )
    @test properties.duration_hours == [20.0, 24.0]
    @test properties.storage_source_row == [24, 26]
    @test properties.storage_source_family ==
          fill(:new_entrant_pumped_hydro_storage_properties, 2)
end

@testset "2026 named static capacity and status-aware Core accounting" begin
    raw = DataFrames.DataFrame(
        Symbol("IASR ID") =>
            ["Dubbo GT", "Committed GT", "Existing GT", "Additional GT"],
        Symbol("Installed capacity (MW)") => [57.0, 20.0, 420.0, 30.0],
        Symbol("Storage Capacity (MWh)") => fill(missing, 4),
        Symbol("Commissioning date") => fill(missing, 4),
        :Policy => fill(missing, 4),
        :source_row => [651, 652, 653, 654],
    )
    seasonal = DataFrames.DataFrame(
        Symbol("IASR ID") => repeat(
            ["Dubbo GT", "Committed GT", "Existing GT", "Additional GT"],
            inner = 3,
        ),
        :rating_year => fill(2025, 12),
        :state => repeat([:peak, :summer, :winter], 4),
        :rating_mw => [
            180.0,
            170.0,
            160.0,
            30.0,
            25.0,
            20.0,
            480.0,
            450.0,
            430.0,
            50.0,
            45.0,
            40.0,
        ],
        :source_row => repeat([45, 46, 47, 48], inner = 3),
    )
    asset_keys = ["Dubbo GT", "Committed GT", "Existing GT", "Additional GT"]
    named = DataFrames.DataFrame(
        Symbol("IASR ID / DLT names") => asset_keys,
        :source_row => [647, 648, 649, 650],
    )
    normalised = ParseISP.normalize_isp2026_generator_maximum_capacity_source(
        raw,
        seasonal,
        ParseISP._isp2026_static_reconcile_capacity(named, raw),
    )
    @test normalised.source_installed_capacity_mw == [57.0, 20.0, 420.0, 30.0]
    @test normalised.static_capacity_mw == [57.0, 20.0, 420.0, 30.0]
    @test normalised.seasonal_envelope_mw == [180.0, 30.0, 480.0, 50.0]

    # A PLEXOS installed MW replaces the static value and keeps the IASR source value.
    updated = ParseISP.normalize_isp2026_generator_maximum_capacity_source(
        raw,
        seasonal,
        ParseISP._isp2026_static_reconcile_capacity(named, raw);
        unit_capacity = Dict("Dubbo GT" => 180.0),
    )
    @test updated.source_installed_capacity_mw == [57.0, 20.0, 420.0, 30.0]
    @test updated.static_capacity_mw == [180.0, 20.0, 420.0, 30.0]

    named = DataFrames.DataFrame(
        :source_row => [647, 648, 649, 650],
        :source_section => fill(:named_asset, 4),
        Symbol("IASR ID / DLT names") => asset_keys,
        Symbol("Power Station") => asset_keys,
        Symbol("Technology Type") => fill("OCGT (small GT)", 4),
        Symbol("Fuel type") => fill("Gas", 4),
        :Region => fill("NSW", 4),
        Symbol("Sub-region") => fill("CNSW", 4),
        Symbol("REZ ID") => fill("Not Applicable", 4),
        Symbol("REZ Location") => fill("Not Applicable", 4),
        :Status => [
            "Anticipated",
            "Committed",
            "Existing",
            "Additional policy-supported project",
        ],
        Symbol("Regional build cost zone") => fill("NSW", 4),
    )
    candidate = copy(named[1:1, :])
    candidate.source_row = [793]
    candidate.source_section = [:new_entrant_asset]
    candidate[1, Symbol("IASR ID / DLT names")] = "CNSW OCGT candidate"
    candidate[1, Symbol("Power Station")] = "CNSW OCGT candidate"
    candidate[1, :Status] = "New Entrant"
    catalogue = ParseISP.normalize_isp2026_asset_catalogue(
        named,
        candidate,
        DataFrames.DataFrame(ID = String[]),
    )
    enriched = ParseISP.enrich_isp2026_named_capacity(catalogue, normalised)
    @test enriched.investment == [fill(false, 4); true]
    @test enriched.core_accounting_capacity_mw[1:4] == [180.0, 30.0, 420.0, 30.0]
    @test all(ismissing, enriched.core_accounting_capacity_mw[5:5])

    generator_inventory = DataFrames.DataFrame([
        Symbol(name) => Any[missing] for
        name in _generation_source_names(:existing_generator_summary)
    ])
    generator_inventory[1, Symbol("IASR ID")] = "Dubbo GT"
    generator_inventory[1, Symbol("Power Station")] = "Dubbo Firming Power Station"
    generator_inventory[1, Symbol("Technology Type")] = "OCGT (small GT)"
    generator_inventory[1, Symbol("Fuel Type")] = "Gas"
    generator_inventory.source_row = [13]
    generator_rows = ParseISP.generator_output_dataframe(
        ParseISP._build_isp2026_generator_static_rows(
            generator_inventory;
            identity_catalogue = enriched[1:1, :],
        ),
    )
    @test only(generator_rows.capacity) == 57.0
end

@testset "2026 seasonal ratings join by canonical IASR identity" begin
    capacity = DataFrames.DataFrame(
        Symbol("IASR ID") => ["KIATAWF1", "QEJP - Borumba"],
        Symbol("Installed capacity (MW)") => [31.1, 1998.0],
        :source_row => [409, 599],
    )
    seasonal = DataFrames.DataFrame(
        Symbol("IASR ID") => repeat(["KiataWF1", "Borumba Pumped Hydro"], inner = 3),
        :rating_year => fill(2025, 6),
        :state => repeat([:peak, :summer, :winter], 2),
        :rating_mw => [32.0, 31.0, 30.0, 0.0, 0.0, 0.0],
        :source_row => repeat([443, 633], inner = 3),
    )
    named = DataFrames.DataFrame(
        Symbol("IASR ID") => ["KIATAWF1", "Borumba Pumped Hydro"],
        :source_row => [405, 595],
    )

    normalised = ParseISP.normalize_isp2026_generator_maximum_capacity_source(
        capacity,
        seasonal,
        ParseISP._isp2026_static_reconcile_capacity(named, capacity),
    )
    @test normalised[!, Symbol("IASR ID")] == ["KIATAWF1", "QEJP - Borumba"]
    @test normalised.source_installed_capacity_mw == [31.1, 1998.0]
    @test normalised.seasonal_max_capacity_mw == [32.0, 0.0]
    @test normalised.static_capacity_mw == [31.1, 1998.0]
    @test normalised.seasonal_envelope_mw == [32.0, 1998.0]
end

function _generation_rows(header_rows, nrows, ncols; first_values = Any[])
    rows = [Any[header_rows[row]...] for row in eachindex(header_rows)]
    for row = 1:nrows
        values = Any[missing for _ = 1:ncols]
        for (column, value) in enumerate(first_values)
            values[column] = value
        end
        values[1] === missing && (values[1] = row)
        push!(rows, values)
    end
    return rows
end

function _set_generation_qualifier!(headers, names, row, name, value)
    column = findfirst(==(name), names)
    column === nothing && error("Unknown generation fixture column: $(name)")
    headers[row][column] = value
end

function _write_generation_workbook(
    path;
    wrong_existing_header = false,
    invalid_new_units = false,
)
    existing = _generation_source_names(:existing_generator_summary)
    emissions = _generation_source_names(:generator_emissions_intensity)
    new_emissions = _generation_source_names(:new_entrant_emissions_intensity)
    maximum = _generation_source_names(:generator_maximum_capacity)
    new_maximum = _generation_source_names(:new_entrant_maximum_capacity)
    new_data_summary = _generation_source_names(:new_entrant_data_summary)
    mapping = _generation_source_names(:summary_mapping_named_assets)

    XLSX.openxlsx(path, mode = "w") do workbook
        sheet = XLSX.addsheet!(workbook, "Existing Gen Data Summary")
        headers = [
            Any[existing...],
            Any[fill(missing, length(existing))...],
            Any[fill(missing, length(existing))...],
        ]
        _set_generation_qualifier!(
            headers,
            existing,
            3,
            "Summer peak rating (MW)",
            "2025-26",
        )
        _set_generation_qualifier!(
            headers,
            existing,
            3,
            "Summer typical rating (MW)",
            "2032-33",
        )
        _set_generation_qualifier!(headers, existing, 3, "Winter rating (MW)", 2033)
        for name in [
            "Full outage (% of time)",
            "Partial outage (% of time)",
            "Full outage MTTR (hrs)",
            "Partial outage MTTR (hrs)",
            "Partial Outage Derating Factor (%)",
        ]
            _set_generation_qualifier!(headers, existing, 2, name, name)
            _set_generation_qualifier!(headers, existing, 3, name, "2025-26")
        end
        _set_generation_qualifier!(headers, existing, 2, "Fuel cost (\$/GJ)", "Step Change")
        _set_generation_qualifier!(headers, existing, 3, "Fuel cost (\$/GJ)", "2025-26")
        _set_generation_qualifier!(
            headers,
            existing,
            2,
            "Scope 1 Emissions (kg/MWh)",
            "Accelerated Transition",
        )
        _set_generation_qualifier!(
            headers,
            existing,
            3,
            "Scope 1 Emissions (kg/MWh)",
            "2025-26",
        )
        wrong_existing_header && _set_generation_qualifier!(
            headers,
            existing,
            3,
            "Summer peak rating (MW)",
            "2031-32",
        )
        _write_generation_rows!(
            sheet,
            10,
            2,
            _generation_rows(
                headers,
                726,
                length(existing);
                first_values = ["GEN-1", "Example station", "Solar"],
            ),
        )

        sheet = XLSX.addsheet!(workbook, "Emissions intensity")
        _write_generation_rows!(
            sheet,
            8,
            2,
            _generation_rows(
                [Any[emissions...]],
                726,
                length(emissions);
                first_values = ["GEN-1", "Example station", "Solar", 1.5],
            ),
        )
        _write_generation_rows!(
            sheet,
            8,
            7,
            _generation_rows(
                [Any[new_emissions...]],
                21,
                length(new_emissions);
                first_values = ["Solar", 1.5],
            ),
        )

        sheet = XLSX.addsheet!(workbook, "Maximum capacity")
        _write_generation_rows!(
            sheet,
            10,
            2,
            _generation_rows(
                [Any[maximum...]],
                726,
                length(maximum);
                first_values = ["GEN-1", "Example station", "Existing", "Solar", "NSW", 10],
            ),
        )
        _write_generation_rows!(
            sheet,
            10,
            12,
            _generation_rows(
                [Any[new_maximum...]],
                21,
                length(new_maximum);
                first_values = ["Solar", 10, invalid_new_units ? 1.5 : 1, 10],
            ),
        )

        sheet = XLSX.addsheet!(workbook, "Seasonal ratings")
        sheet[43, 6] = "Summer Peak"
        sheet[43, 16] = "Summer Typical"
        sheet[43, 26] = "Winter"
        sheet[44, 2] = "IASR ID"
        sheet[44, 3] = "Power Station"
        sheet[44, 4] = "Status"
        sheet[44, 5] = "Region"
        for offset = 0:9
            year = 2025 + offset
            year_end = lpad(string(mod(year + 1, 100)), 2, '0')
            sheet[44, 6+offset] = "$(year)-$(year_end)"
            sheet[44, 16+offset] = "$(year)-$(year_end)"
            sheet[44, 26+offset] = year
        end
        sheet[45, 2] = "GEN-1"
        sheet[45, 6] = 12.0
        sheet[45, 16] = 10.0
        sheet[45, 26] = 11.0

        sheet = XLSX.addsheet!(workbook, "New Entrant Data Summary")
        _write_generation_rows!(
            sheet,
            9,
            2,
            _generation_rows(
                [
                    Any[new_data_summary...],
                    Any[fill(missing, length(new_data_summary))...],
                    Any[fill(missing, length(new_data_summary))...],
                ],
                524,
                length(new_data_summary);
                first_values = [
                    "NQ OCGT Large",
                    "NQ OCGT Large",
                    "OCGT (large GT)",
                    "Gas",
                    "QLD",
                    "NQ",
                    "Not Applicable",
                    "Not Applicable",
                    "New Entrant",
                    "NQ",
                    265.0,
                ],
            ),
        )

        sheet = XLSX.addsheet!(workbook, "Summary Mapping")
        mapping_headers = [
            Any[mapping...],
            Any[fill(missing, length(mapping))...],
            Any[fill(missing, length(mapping))...],
        ]
        mapping_rows = _generation_rows(
            mapping_headers,
            1375,
            length(mapping);
            first_values = [7, "GEN-1", "Example station", "Solar"],
        )
        for source_row in [733:736; 787:792; 1317:1321]
            mapping_rows[4+source_row-7][1] = missing
        end
        _write_generation_rows!(sheet, 4, 2, mapping_rows)
        sheet["C2"] = "Summary Mapping - Existing, Committed, Anticipated"
        sheet["C734"] = "Summary Mapping - Consumer Energy Resources"
        sheet["C790"] = "Summary Mapping - New Entrant"
        sheet["C1319"] = "Summary Mapping - New Entrant Electrolysers"
    end
    return path
end

@testset "2026 ISP generation inventory readers" begin
    mktempdir() do directory
        workbook = _write_generation_workbook(joinpath(directory, "inputs.xlsm"))

        sources = _isp2026_test_sources(workbook)
        existing = ParseISP.read_isp2026_existing_generator_summary(sources)
        @test size(existing) == (726, 46)
        @test existing.source_row == collect(13:738)

        emissions = ParseISP.read_isp2026_generator_emissions_intensity(sources)
        @test size(emissions) == (726, 5)
        @test emissions[1, Symbol("Scope 1 emissions intensity (kg/MWh as-gen)")] == 1.5

        new_emissions = ParseISP.read_isp2026_new_entrant_emissions_intensity(sources)
        @test size(new_emissions) == (21, 3)

        maximum = ParseISP.read_isp2026_generator_maximum_capacity(sources)
        @test size(maximum) == (726, 10)
        @test maximum[1, Symbol("Installed capacity (MW)")] == 10
        seasonal = ParseISP.read_isp2026_generator_seasonal_ratings(sources)
        @test seasonal.rating_year == repeat(2025:2034, 3)
        @test seasonal.state == repeat([:peak, :summer, :winter], inner = 10)
        @test seasonal.rating_mw[1] == 12.0
        @test ismissing(seasonal.rating_mw[2])
        normalized_capacity = ParseISP.normalize_isp2026_generator_maximum_capacity_source(
            maximum[1:1, :],
            seasonal,
            maximum[1:1, :],
        )
        @test normalized_capacity.static_capacity_mw[1] == 10.0

        new_maximum = ParseISP.read_isp2026_new_entrant_maximum_capacity(sources)
        @test size(new_maximum) == (21, 5)
        @test new_maximum[1, Symbol("Total plant size (MW)")] == 10

        new_data_summary = ParseISP.read_isp2026_new_entrant_data_summary(sources)
        @test new_data_summary.source_row == collect(12:535)
        @test new_data_summary[1, Symbol("Maximum capacity (MW)")] == 265.0

        mapping = ParseISP.read_isp2026_generator_summary_mapping(sources)
        @test mapping.source_row ==
              [collect(7:732); collect(737:786); collect(793:1316); collect(1322:1381)]
        candidates = ParseISP.read_isp2026_summary_mapping_section(
            sources,
            :summary_mapping_new_entrant_assets,
        )
        @test candidates.source_row == collect(793:1316)
        @test all(==(:new_entrant_asset), candidates.source_section)
        @test all(==(:named_asset), mapping.source_section[1:726])

        # A shifted section title, a fractional unit count or a header for the wrong year
        # must fail rather than read the wrong rows, round the count or mislabel a year.
        XLSX.openxlsx(workbook, mode = "rw") do book
            book["Summary Mapping"]["C790"] = "Unexpected section"
        end
        @test_throws ArgumentError ParseISP.read_isp2026_summary_mapping_section(
            _isp2026_test_sources(workbook),
            :summary_mapping_new_entrant_assets,
        )
        @test_throws ArgumentError ParseISP.read_isp2026_new_entrant_maximum_capacity(
            _isp2026_test_sources(
                _write_generation_workbook(
                    joinpath(directory, "invalid-type-inputs.xlsm");
                    invalid_new_units = true,
                ),
            ),
        )
        @test_throws ArgumentError ParseISP.read_isp2026_existing_generator_summary(
            _isp2026_test_sources(
                _write_generation_workbook(
                    joinpath(directory, "wrong-header-inputs.xlsm");
                    wrong_existing_header = true,
                ),
            ),
        )
    end
end

@testset "2026 ISP generator economics readers" begin
    mktempdir() do directory
        path = joinpath(directory, "economics.xlsm")
        fixed_opex = _generation_source_names(:generator_fixed_opex)
        variable_opex = _generation_source_names(:generator_variable_opex)
        heat_rates = _generation_source_names(:generator_heat_rates)
        fuel_price = _generation_source_names(:generator_fuel_price)
        blank(names) = Any[fill(missing, length(names))...]

        XLSX.openxlsx(path, mode = "w") do workbook
            sheet = XLSX.addsheet!(workbook, "Fixed OPEX")
            _write_generation_rows!(
                sheet,
                6,
                2,
                _generation_rows(
                    [Any[fixed_opex...], blank(fixed_opex)],
                    726,
                    length(fixed_opex);
                    first_values = ["GEN-1", "Example station", "Solar", 28.0],
                ),
            )

            sheet = XLSX.addsheet!(workbook, "Variable OPEX")
            _write_generation_rows!(
                sheet,
                6,
                2,
                _generation_rows(
                    [Any[variable_opex...], blank(variable_opex)],
                    726,
                    length(variable_opex);
                    first_values = ["GEN-1", "Example station", "Solar", 8.0],
                ),
            )

            sheet = XLSX.addsheet!(workbook, "Heat rates")
            _write_generation_rows!(
                sheet,
                8,
                2,
                _generation_rows(
                    [Any[heat_rates...]],
                    726,
                    length(heat_rates);
                    first_values = ["GEN-1", "Example station", "Solar", 10.05],
                ),
            )

            sheet = XLSX.addsheet!(workbook, "Fuel Price Summary")
            _write_generation_rows!(
                sheet,
                12,
                2,
                _generation_rows(
                    [Any[fuel_price...]],
                    726,
                    length(fuel_price);
                    first_values = [
                        "GEN-1",
                        "Existing",
                        "NSW",
                        "Black Coal",
                        "CNSW",
                        "Bayswater",
                        4.12,
                    ],
                ),
            )
        end

        sources = _isp2026_test_sources(path)
        @test size(ParseISP.read_isp2026_generator_fixed_opex(sources)) == (726, 5)
        @test ParseISP.read_isp2026_generator_fixed_opex(sources)[
            1,
            Symbol("Fixed OPEX\n(\$/kW/year)4"),
        ] == 28.0
        @test size(ParseISP.read_isp2026_generator_variable_opex(sources)) == (726, 5)
        @test size(ParseISP.read_isp2026_generator_heat_rates(sources)) == (726, 5)
        fuel = ParseISP.read_isp2026_generator_fuel_price(sources)
        @test size(fuel) == (726, 37)
        @test fuel[1, Symbol("2025-26")] == 4.12
    end
end
