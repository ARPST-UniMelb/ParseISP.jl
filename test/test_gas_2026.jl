using Test
using DataFrames
using CSV
using Logging

isdefined(@__MODULE__, :normalised_pipeline_fixture) ||
    include(joinpath(@__DIR__, "support", "normalised_pipeline_fixture.jl"))

function gas_workbook_fixture(path)
    # Small source examples preserve the released headers and the qualifiers under test.
    blocks = (
        "B11" => Any[
            "Name" "Status" "Location" "Capacity (TJ per day) " "Source";
            "Berwyndale Wallumbilla Pipeline (“BWP”)" "Online" "QLD" "164 West\n276 East" "GSOO";
            "Carpentaria Gas Pipeline (“CGP”)" "Online" "QLD" "119 North    65 South" "GSOO";
            "Victorian Northern Interconnect (“VNI”)" "Online" "VIC/NSW" "195 South\n223 North" "GSOO";
            "South West Pipeline (“SWP”)" "Online" "VIC" "500 East\n340 West" "GSOO";
            "Longford to Melbourne Gas Pipeline (“LMP”)" "Online" "VIC" "1114 forward\n304 reverse" "GSOO";
            "Eastern Gas Pipeline (“EGP”)" "Online" "VIC/NSW" "350 (Summer)\n362 (Winter)" "GSOO";
            "Darling Downs Pipeline (“DDP”)" "Online" "QLD" "DDP90 Southern 155 TJ/d\nDDP133 Western 502 TJ/d" "GSOO";
            "Amadeus Gas Pipeline" "Online" "NT" "166 North\n50 South" "GSOO";
            "Northern Gas Pipeline (“NGP”)" "Online" "NT / QLD" 106 "GSOO";
            "Moomba to Sydney Pipeline System (“MSP”)" "Online" "SA / QLD / NSW" "565 South\n195 North" "GSOO";
            "South West Queensland Pipeline (“SWQP”)" "Online" "QLD/SA" "365 East\n512 West" "GSOO";
            "SEA Gas Port Campbell – Adelaide (“PCA”) Pipeline" "Online" "SA / VIC" 250 "GSOO";
        ],
        "B55" => Any[
            "Name" "Status" "Location" "Basin" "Capacity (TJ per day) " "Source";
            "Wallumbilla Gas Plant" "Online" "QLD" "Surat" 36 "GSOO";
            "Orbost Gas Plant" "Online" "VIC" "Gippsland Basin" 68 "GSOO";
            "Narrabri Gas Plant" "Existing" "NSW" "Gunnedah" "Commercial in confidence" "GSOO";
            "Moranbah Gas Processing Facility" "Online" "QLD" "Bowen Basin" 68 "GSOO";
            "Kenya Gas Plant" "Online" "QLD" "Surat Basin" 184 "GSOO";
            "Scotia Gas Plant" "Online" "QLD" "Bowen" 110 "GSOO";
            "Atlas Compression Facility" "Pre Commissioning" "QLD " "Surat Basin / Atlas" 57 "GSOO";
            "Mimas - Roma North Facility" "Under Construction" "QLD " "Surat Basin / Roma North" 28.5 "GSOO";
            "LNG Regasification Terminal - Outer Harbor LNG Project" "Proposed" "Outer Harbour, Adelaide" "N/A" 405 "GSOO";
        ],
        "B112" => Any[
            "Storage Facility Name" "Status" "Location" "Injection Rate into Storage (TJ/day)" "Withdrawl Rate from Storage (TJ/day)" "Storage Capacity (PJ)" "Source";
            "HUGS" "Online" "Port Campbell, Victoria" 0 45 "Up to 3" "GSOO";
            "Moomba" "Online" "SA" 100 "10-120" 70 "GSOO";
            "Dandenong" "Online" "VIC" 8.2 "87*" 0.68 "GSOO";
        ],
        "B128" => Any[
            "Basin" "2P" missing "2C" "Source";
            missing "Developed" "Undeveloped" missing missing;
            "Total" 16773 14654 40378 "GBB";
        ],
        "B133" => Any[
            "Basin (1,2)" "2P" "2C (3)" "Source";
            "Beetaloo" "  -  " 5109.1 "GBB";
            "Gippsland" 1108.089 1992.63 "GBB";
            "Gunnedah" 5.294 2156.194 "GBB";
            "Bowen/Surat" 28910.917 23270.042 "GBB";
        ],
        "B149" => Any[
            "Pipeline" "Direction" "Tariff" "Source";
            "BWP" "Both directions" 0.3015 "GSOO";
            "CGP" "Northern flow" 1.524 "GSOO";
            "CGP" "Southern flow" 1.3992 "GSOO";
            "DTS*" "Both directions" 0.6965 "GSOO";
            "EGP" "Northern flow" 1.5841 "GSOO";
            "SWQP" "Western flow" 1.5265 "GSOO";
            "SWQP" "Eastern flow" 1.5265 "GSOO";
            "PCA" "Western flow" 1.103 "GSOO";
            "NGP" "South-eastern flow" 1.8308 "GSOO";
        ],
        "B174" => Any[
            "Basin" "2P" "2C" "Source";
            "Beetaloo2" "-" 9.15 "Rystad";
            "Gippsland" 5.16 15.76 "Rystad";
            "Gunnedah" "-" 9.560833509962906 "EnergyQuest (adjusted for inflation)3";
            "Bowen/Surat" 3.65 6.65 "Rystad";
        ],
    )
    ParseISP.XLSX.openxlsx(path; mode = "w") do workbook
        sheet = ParseISP.XLSX.addsheet!(workbook, "Gas System Properties")
        for (start, cells) in blocks
            sheet[start] = cells
        end
        sheet["B144"] = Any["Total" 31426.928 40377.634 "GBB"]
        sheet["B3"] = "Data shown from 2026 GSOO"
        sheet["B122"] = "Dandenong: 237 TJ/day is non-firm and cannot be sustained for 24 hours."
        sheet["B169"] = "DTS pipelines use a system average tariff."
        sheet["B185"] = "Costs per GJ of sales gas exclude transport; Beetaloo2 carries footnote (2)."
    end
end

@testset "Gas source preservation, attribution and static output" begin
    mktempdir() do root
        path = joinpath(root, "gas.xlsx")
        gas_workbook_fixture(path)
        specs = filter(
            spec -> startswith(string(spec.id), "gas_system_properties_"),
            ParseISP.source_specs(2026),
        )
        workbook = ParseISP.ISP2026InputsWorkbook(ParseISP.read_xlsx_sources(path, specs))
        sources = ParseISP.read_isp2026_gas_sources(workbook)
        gas = @test_logs min_level = Logging.Warn ParseISP.normalize_isp2026_gas_sources(
            sources,
        )
        static_tables = merge(
            normalised_static_tables(normalised_pipeline_fixture().generator_rows, 2026),
            (gas = gas,),
        )
        registry = ParseISP.StaticIDRegistry(ISP26())
        ParseISP.static_ids!(
            registry,
            :gas_basin,
            ["Beetaloo", "Gippsland", "Gunnedah", "Total"],
        )
        prepared = (
            static_tables = static_tables,
            histories = (;),
            edition_inputs = (;),
            supplemental = (;),
            context = (edition = ISP26(), static_id_registry = registry),
        )
        ts = ParseISP._materialize_isp_static(prepared, (;)).ts
        ParseISP.validate_static_outputs(ts)
        incomplete = deepcopy(ts)
        allowmissing!(incomplete.gas_pipeline, :name)
        incomplete.gas_pipeline.name[1] = missing
        @test_throws ArgumentError ParseISP.validate_static_outputs(incomplete)
        bwp = only(eachrow(filter(:alias => ==("BWP"), ts.gas_pipeline)))
        @test (bwp.fwdir, bwp.rvdir, bwp.fwcap, bwp.rvcap) ==
              ("West", "East", 164_000, 276_000)
        @test bwp.fwcvar == bwp.rvcvar == 0.3015
        @test bwp.cap_raw == "164 West\n276 East"
        @test bwp.id_area == [1] && bwp.area_name == ["Queensland"]
        agp = only(eachrow(filter(:alias => ==("AGP"), ts.gas_pipeline)))
        @test agp.id_area == [6] && agp.area_name == ["Northern Territory"]
        ngp = only(eachrow(filter(:alias => ==("NGP"), ts.gas_pipeline)))
        @test ngp.id_area == [6, 1] && ngp.area_name == ["Northern Territory", "Queensland"]
        vni = only(eachrow(filter(:alias => ==("VNI"), ts.gas_pipeline)))
        @test vni.id_area == [3, 2] && vni.area_name == ["Victoria", "New South Wales"]
        @test (vni.id_area_from, vni.id_area_to, vni.fwdir, vni.fwcap) ==
              (2, 3, "South", 195_000)
        @test (bwp.id_area_from, bwp.id_area_to) == (1, 1)
        @test (agp.id_area_from, agp.id_area_to) == (6, 6)
        @test (ngp.id_area_from, ngp.id_area_to) == (6, 1)
        msp = only(eachrow(filter(:alias => ==("MSP"), ts.gas_pipeline)))
        @test msp.id_area == [5, 1, 2] && (msp.id_area_from, msp.id_area_to) == (5, 2)
        swqp = only(eachrow(filter(:alias => ==("SWQP"), ts.gas_pipeline)))
        @test (
            swqp.id_area_from,
            swqp.id_area_to,
            swqp.fwdir,
            swqp.fwcap,
            swqp.rvdir,
            swqp.rvcap,
            swqp.fwcvar,
            swqp.rvcvar,
        ) == (5, 1, "East", 365_000, "West", 512_000, 1.5265, 1.5265)
        pca = only(eachrow(filter(:alias => ==("PCA"), ts.gas_pipeline)))
        @test (pca.id_area_from, pca.id_area_to, pca.fwdir, pca.fwcvar) ==
              (3, 5, "West", 1.103)
        @test (pca.fwcap, pca.rvcap, pca.cap_raw) == (250_000, 250_000, "250") &&
              ismissing(pca.rvdir) &&
              ismissing(pca.rvcvar)
        wrong_endpoint = deepcopy(ts)
        wrong_endpoint.gas_pipeline.id_area_to[1] = 6
        @test_throws ArgumentError ParseISP.validate_static_outputs(wrong_endpoint)
        @test ts.gas_processing.id_area[end] == [5]
        @test ts.gas_processing.area_name[end] == ["South Australia"]
        @test ts.gas_storage.id_area[1] == [3] &&
              ts.gas_storage.location[1] == "Port Campbell, Victoria"
        misaligned = deepcopy(ts)
        misaligned.gas_pipeline.area_name[1] = ["Northern Territory"]
        @test_throws ArgumentError ParseISP.validate_static_outputs(misaligned)

        cgp = only(eachrow(filter(:alias => ==("CGP"), ts.gas_pipeline)))
        @test (cgp.fwcvar, cgp.rvcvar) == (1.524, 1.3992)
        dts = filter(row -> row.alias in ("VNI", "SWP", "LMP"), ts.gas_pipeline)
        @test all(==(0.6965), vcat(dts.fwcvar, dts.rvcvar))
        egp = only(eachrow(filter(:alias => ==("EGP"), ts.gas_pipeline)))
        @test (egp.fwcap, egp.rvcap, egp.fwdir) == (362_000, 362_000, "North")
        @test egp.cap_raw == "350 (Summer)\n362 (Winter)"
        ddp90 = only(eachrow(filter(:alias => ==("DDP90"), ts.gas_pipeline)))
        @test ddp90.name == "Darling Downs Pipeline (“DDP”) DDP90"
        @test (ddp90.fwcap, ddp90.rvcap, ddp90.fwdir, ddp90.cap_raw) ==
              (155_000, 0, "South", "DDP90 Southern 155 TJ/d") && ismissing(ddp90.rvdir)
        ddp133 = only(eachrow(filter(:alias => ==("DDP133"), ts.gas_pipeline)))
        @test (ddp133.fwcap, ddp133.rvcap, ddp133.fwdir) == (502_000, 0, "West")
        @test ts.gas_storage.lmax[1] == 0
        @test isequal(ts.gas_storage.emax, [missing, 70e6, 680_000]) &&
              ts.gas_storage.emax_raw[1] == "Up to 3"
        @test isequal(ts.gas_storage.pmax, [45_000, missing, missing])
        @test isequal(ts.gas_storage.pmax_raw, [missing, "10-120", "87*"])
        @test any(
            occursin("237", note) for
            note in workbook[:gas_system_properties_gas_storage_facilities].notes
        )
        @test sources.reserves[!, "Basin (1,2)"] ==
              ["Beetaloo", "Gippsland", "Gunnedah", "Bowen/Surat"]
        notes = join(
            workbook[:gas_system_properties_gas_reserves_and_resources_by_basin].notes,
            "\n",
        )
        @test all(
            token -> occursin(token, notes),
            (
                "Total",
                "31426.928",
                "40377.634",
                "Developed",
                "Undeveloped",
                "16773",
                "14654",
                "40378",
            ),
        )
        @test ts.gas_basin.id_gbas == [1, 2, 3, 5]
        @test isequal(ts.gas_basin.reserves_2p, [missing, 1108.089e6, 5.294e6, 28910.917e6])
        @test isequal(ts.gas_basin.cprod_2p, [missing, 5.16, missing, 3.65])
        @test ts.gas_basin.cprod_2c[1] == 9.15
        @test sources.costs.Source[3] == "EnergyQuest (adjusted for inflation)3"
        @test isequal(ts.gas_processing.id_gbas, [5, 2, 3, 5, 5, 5, 5, 5, missing])
        @test ts.gas_processing.basin[1] == "Surat"
        @test ts.gas_processing.id_gbas[2] == ts.gas_basin.id_gbas[2]
        @test ts.gas_processing.capacity[end] == 405_000
        @test ismissing(ts.gas_processing.capacity[3]) &&
              ts.gas_processing.capacity_raw[3] == "Commercial in confidence"
        ts.gas_processing.id_gbas[1] = 4
        @test_throws ArgumentError ParseISP.validate_static_outputs(ts)
        ts.gas_processing.id_gbas[1] = 5

        ParseISP._write_isp_data(
            ts,
            (
                edition = ISP26(),
                output_root = root,
                write_csv = true,
                write_arrow = false,
                overwrite = false,
            ),
        )
        # CSV writes each list cell as its entries joined by `;`.
        csv = CSV.read(
            joinpath(root, "GasPipeline.csv"),
            DataFrame;
            types = Dict(:id_area => String, :area_name => String),
        )
        @test [parse.(Int, split(value, ";")) for value in csv.id_area] == ts.gas_pipeline.id_area
        @test split.(csv.area_name, ";") == ts.gas_pipeline.area_name

        qualified_costs = deepcopy(sources)
        qualified_costs.costs[1, "2P"] = "Up to 5"
        @test_throws ArgumentError ParseISP.normalize_isp2026_gas_sources(qualified_costs)

        sources.tariffs.Pipeline[1] = "Unresolved"
        @test_throws ArgumentError ParseISP.normalize_isp2026_gas_sources(sources)
    end
end
