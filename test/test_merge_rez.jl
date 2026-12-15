@testset "merge_rez_to_subregion" begin
    mktempdir() do tmp
        rez_root = joinpath(tmp, "pisp-datasets-rez")
        sched_2030 = joinpath(rez_root, "ODP", "ref2017", "schedule-2030")
        sched_2035 = joinpath(rez_root, "ODP", "ref2017", "schedule-2035")
        mkpath(sched_2030)
        mkpath(sched_2035)

        bus = DataFrames.DataFrame(id_bus = [1, 7], name = ["NQ", "SNW"])
        demand = DataFrames.DataFrame(id_dem = [1], name = ["NQ"], id_bus = [1])
        gen = DataFrames.DataFrame(
            id_gen = [1, 10, 454, 900],
            name = ["Townsville GT", "Clare Solar Farm", "LSPV_NQ", "LSPV_Q3"],
            alias = ["YABULU", "CLARESF1", "LSPV_NQ", "LSPV_Q3"],
            tech = [
                "OCGT",
                "Utility-scale solar",
                "Utility-scale solar",
                "Utility-scale solar",
            ],
            id_bus = [1, 1, 1, 1],
            capacity = [200.0, 110.0, 0.0, 0.0],
            pmax = [200.0, 110.0, 0.0, 0.0],
            id_rez = ["", "Q3", "", "Q3"],
        )
        ess = DataFrames.DataFrame(
            id_ess = [1, 50, 178, 224, 225],
            name = [
                "Wallgrove",
                "T3 Battery - 8h",
                "STORAGE_BESS_8H_SNW",
                "STORAGE_BESS_8H_N9b",
                "STORAGE_BESS_4H_Q3",
            ],
            alias = [
                "WALGRV1",
                "T3 Battery - 8h",
                "STORAGE_BESS_8H_SNW",
                "STORAGE_BESS_8H_N9b",
                "STORAGE_BESS_4H_Q3",
            ],
            id_bus = [7, 1, 7, 7, 1],
            capacity = [60.0, 0.0, 0.0, 0.0, 0.0],
            pmax = [60.0, 0.0, 0.0, 0.0, 0.0],
            lmax = [60.0, 0.0, 0.0, 0.0, 0.0],
            emax = [120.0, 0.0, 0.0, 0.0, 0.0],
            emax_nom = Union{Missing,Float64}[missing, 0.0, 0.0, 0.0, 0.0],
            id_rez = ["", "T3", "", "N9b", "Q3"],
        )

        for (stem, df) in
            (("Bus", bus), ("Demand", demand), ("Generator", gen), ("ESS", ess))
            ParseISP.CSV.write(joinpath(rez_root, stem * ".csv"), df)
            ParseISP.Arrow.write(joinpath(rez_root, stem * ".arrow"), df)
        end
        # Non-ParseISP static files are ignored.
        write(joinpath(rez_root, "notes.csv"), "k,v\na,1\n")

        t0 = DateTime(2030, 1, 1, 0, 0)
        t1 = DateTime(2030, 1, 1, 0, 30)
        t2 = DateTime(2030, 1, 1, 1, 0)
        t_apr = DateTime(2030, 4, 1)
        t_jul = DateTime(2030, 7, 1)
        t_oct = DateTime(2030, 10, 1)

        gen_pmax = DataFrames.DataFrame(
            id = 1:10,
            id_gen = [1, 10, 10, 10, 454, 454, 454, 900, 900, 900],
            scenario = fill(2, 10),
            date = [t0, t0, t1, t2, t0, t1, t2, t0, t1, t2],
            # Two consecutive zeros at t0, t1 stay dense; t2 reflects custom derated traces.
            value = [200.0, 0.0, 0.0, 55.0, 0.0, 0.0, 10.0, 0.0, 0.0, 35.0],
        )
        gen_cap = DataFrames.DataFrame(
            id = 1:7,
            id_gen = [1, 10, 10, 454, 900, 900, 900],
            scenario = fill(2, 7),
            date = [t0, t0, t_jul, t0, t0, t_jul, t_oct],
            # At t_jul, 90 + 5 + 60 == 155 matches t0 (110 + 5 + 40) and must coalesce.
            value = [200.0, 110.0, 90.0, 5.0, 40.0, 60.0, 100.0],
        )
        ess_pmax = DataFrames.DataFrame(
            id = 1:8,
            id_ess = [1, 50, 178, 178, 224, 224, 224, 225],
            scenario = fill(2, 8),
            date = [t0, t0, t0, t_apr, t0, t_apr, t_jul, t0],
            # At t_apr, 8 + 42 == 50 matches t0 (10 + 40) and must coalesce.
            value = [60.0, 15.0, 10.0, 8.0, 40.0, 42.0, 100.0, 25.0],
        )
        dem_load = DataFrames.DataFrame(
            id = [1],
            id_dem = [1],
            scenario = [2],
            date = [t0],
            value = [1234.5],
        )

        for sched_dir in (sched_2030, sched_2035)
            for (stem, df) in (
                ("Generator_pmax_sched", gen_pmax),
                ("Generator_capacity_sched", gen_cap),
                ("ESS_pmax_sched", ess_pmax),
                ("ESS_lmax_sched", ess_pmax),
                ("ESS_emax_sched", ess_pmax),
                ("ESS_capacity_sched", ess_pmax),
                ("Demand_load_poe10_sched", dem_load),
            )
                ParseISP.CSV.write(joinpath(sched_dir, stem * ".csv"), df)
                ParseISP.Arrow.write(joinpath(sched_dir, stem * ".arrow"), df)
            end
        end

        # Default output_root appends "-merged"; schedules=[2030] filters to schedule-2030 only.
        merged_root =
            merge_rez_to_subregion(rez_root; reftrace = [2017], schedules = [2030])
        @test merged_root == rez_root * "-merged"
        @test !isfile(joinpath(merged_root, "notes.csv"))
        @test isdir(joinpath(merged_root, "ODP", "ref2017", "schedule-2030"))
        @test !isdir(joinpath(merged_root, "ODP", "ref2017", "schedule-2035"))

        # Unchanged tables stay byte-identical.
        @test read(joinpath(merged_root, "Demand.csv")) ==
              read(joinpath(rez_root, "Demand.csv"))
        @test read(
            joinpath(
                merged_root,
                "ODP",
                "ref2017",
                "schedule-2030",
                "Demand_load_poe10_sched.csv",
            ),
        ) == read(joinpath(sched_2030, "Demand_load_poe10_sched.csv"))

        # Check both CSV and Arrow merged static and schedule outputs.
        for (ext, reader) in (
            (".csv", p -> ParseISP.CSV.read(p, DataFrames.DataFrame; stringtype = String)),
            (".arrow", p -> DataFrames.DataFrame(ParseISP._read_arrow(p))),
        )
            m_gen = reader(joinpath(merged_root, "Generator" * ext))
            @test !(:id_rez in propertynames(m_gen))
            @test m_gen.id_gen == [1, 454]
            @test m_gen.capacity == [200.0, 110.0]
            @test m_gen.pmax == [200.0, 110.0]

            m_ess = reader(joinpath(merged_root, "ESS" * ext))
            @test !(:id_rez in propertynames(m_ess))
            @test m_ess.id_ess == [1, 50, 178, 225]
            @test m_ess.name == [
                "Wallgrove",
                "T3 Battery - 8h",
                "STORAGE_BESS_8H_SNW",
                "STORAGE_BESS_4H_NQ",
            ]
            @test m_ess.alias == [
                "WALGRV1",
                "T3 Battery - 8h",
                "STORAGE_BESS_8H_SNW",
                "STORAGE_BESS_4H_NQ",
            ]

            m_dir = joinpath(merged_root, "ODP", "ref2017", "schedule-2030")
            m_gpmax = reader(joinpath(m_dir, "Generator_pmax_sched" * ext))
            @test m_gpmax.id_gen == [1, 454, 454, 454]
            @test m_gpmax.date == [t0, t0, t1, t2]
            @test m_gpmax.value == [200.0, 0.0, 0.0, 100.0]

            m_gcap = reader(joinpath(m_dir, "Generator_capacity_sched" * ext))
            @test m_gcap.id_gen == [1, 454, 454]
            @test m_gcap.date == [t0, t0, t_oct]
            @test m_gcap.value == [200.0, 155.0, 195.0]

            m_epmax = reader(joinpath(m_dir, "ESS_pmax_sched" * ext))
            @test m_epmax.id_ess == [1, 50, 178, 178, 225]
            @test m_epmax.date == [t0, t0, t0, t_jul, t0]
            @test m_epmax.value == [60.0, 15.0, 50.0, 108.0, 25.0]
        end

        # Applying a derating model to the REZ trace and re-merging with overwrite=true updates output.
        derated = copy(gen_pmax)
        derated.value[4] = 44.0 # 20% derating on Clare Solar Farm at t2 (55 -> 44)
        ParseISP.CSV.write(joinpath(sched_2030, "Generator_pmax_sched.csv"), derated)

        merge_rez_to_subregion(rez_root, merged_root; schedules = [2030], overwrite = false)
        kept = ParseISP.CSV.read(
            joinpath(
                merged_root,
                "ODP",
                "ref2017",
                "schedule-2030",
                "Generator_pmax_sched.csv",
            ),
            DataFrames.DataFrame,
        )
        @test kept.value[end] == 100.0

        merge_rez_to_subregion(rez_root, merged_root; schedules = [2030], overwrite = true)
        updated = ParseISP.CSV.read(
            joinpath(
                merged_root,
                "ODP",
                "ref2017",
                "schedule-2030",
                "Generator_pmax_sched.csv",
            ),
            DataFrames.DataFrame,
        )
        @test updated.value[end] == 89.0

        # Partial run directory (e.g. a derating run with only modified schedules and
        # non-ParseISP files): read static REZ mapping from static_root and process only
        # supported ParseISP tables present in input_root.
        pxf_root = joinpath(tmp, "pxf")
        pxf_2030 = joinpath(pxf_root, "ODP", "ref2017", "schedule-2030")
        mkpath(pxf_2030)
        pxf_pmax = copy(gen_pmax)
        pxf_pmax.value[1] = 180.0 # thermal derating stays intact
        pxf_pmax.value[4] = 30.0  # solar station derating (30 + 10 + 35 = 75)
        ParseISP.CSV.write(joinpath(pxf_2030, "Generator_pmax_sched.csv"), pxf_pmax)
        ParseISP.CSV.write(
            joinpath(pxf_2030, "Line_fwcap_sched.csv"),
            DataFrames.DataFrame(
                id = [1],
                id_lin = [1],
                scenario = [2],
                date = [t0],
                value = [420.0],
            ),
        )
        # Non-ParseISP files are ignored.
        ParseISP.CSV.write(
            joinpath(pxf_2030, "Generator_factor_sched.csv"),
            DataFrames.DataFrame(id = [1], value = [0.9]),
        )
        write(joinpath(pxf_2030, "factors.json"), "{}\n")

        pxf_merged = joinpath(tmp, "pxf-merged")
        merge_rez_to_subregion(pxf_root, pxf_merged; static_root = rez_root)
        @test !isfile(joinpath(pxf_merged, "Generator.csv"))
        @test !isdir(joinpath(pxf_merged, "ODP", "ref2017", "schedule-2035"))
        @test sort(readdir(joinpath(pxf_merged, "ODP", "ref2017", "schedule-2030"))) ==
              ["Generator_pmax_sched.csv", "Line_fwcap_sched.csv"]
        @test ParseISP.CSV.read(
            joinpath(
                pxf_merged,
                "ODP",
                "ref2017",
                "schedule-2030",
                "Generator_pmax_sched.csv",
            ),
            DataFrames.DataFrame,
        ).value == [180.0, 0.0, 0.0, 75.0]
        @test ParseISP.CSV.read(
            joinpath(pxf_merged, "ODP", "ref2017", "schedule-2030", "Line_fwcap_sched.csv"),
            DataFrames.DataFrame,
        ).value == [420.0]

        # Data-safety and silent-loss guards.
        @test_throws ArgumentError merge_rez_to_subregion(rez_root, rez_root)
        @test_throws ArgumentError merge_rez_to_subregion(
            pxf_root,
            rez_root;
            static_root = rez_root,
        )
        @test_throws ArgumentError merge_rez_to_subregion(
            merged_root,
            joinpath(tmp, "twice"),
        )
        @test_throws ArgumentError merge_rez_to_subregion(
            rez_root,
            joinpath(tmp, "missing-window");
            schedules = [2099],
        )
    end
end
