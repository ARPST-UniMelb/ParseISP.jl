using Test
using DataFrames
using CSV

function outlook_fixture(scenario, kind; value = 1.234567890123)
    table = DataFrame(
        scenario_id = fill(scenario, 2),
        scenario = fill("scenario $scenario", 2),
        CDP = ["CDP1", "Counterfactual"],
    )
    if kind === :rez_capacity
        table.Region = ["VIC", "VIC"]
        table.REZ = ["V1", "V1"]
        table[!, "REZ Name"] = ["Test REZ", "Test REZ"]
        table.Technology = ["Wind", "Wind"]
    elseif kind in (:electrolyzer_capacity, :electrolyzer_load)
        table.Region = ["VIC", "VIC"]
        table.subregions = ["MEL", "MEL"]
        table.Type = ["Grid", "Grid"]
        table.Technology = ["Electrolyzer", "Electrolyzer"]
    else
        table.Region = ["VIC", "VIC"]
        table.Subregion = ["MEL", "MEL"]
        table[!, ParseISP._outlook_dimension(kind)] = ["source label", "source label"]
    end
    table[!, "2030-31"] = Union{Missing,Float64}[value, missing]
    return table
end

@testset "Core outlook cache and selected row groups" begin
    mktempdir() do root
        reader = (root, edition, kind, scenario) -> outlook_fixture(scenario, kind)
        # The cache code has four materially different table shapes. Exercise
        # each once instead of repeating the same Parquet round-trip for every
        # outlook label that shares that shape.
        roundtrip_cases = (
            (ISP24(), :capacity),
            (ISP26(), :storage_capacity),
            (ISP26(), :rez_capacity),
            (ISP26(), :electrolyzer_load),
        )
        for (edition, kind) in roundtrip_cases
            ParseISP._ensure_core_outlook_table(root, edition, kind; reader)
            expected = vcat((outlook_fixture(sc, kind) for sc = 1:3)...)
            @test isequal(ParseISP.read_core_outlook_aux(root, edition, kind), expected)
        end
        # Replacement warnings, selection, and CSV export are shape-independent. Test those
        # behaviours once on the canonical 2026 capacity table.
        edition, kind = ISP26(), :capacity
        ParseISP._ensure_core_outlook_table(root, edition, kind; reader)
        expected = vcat((outlook_fixture(sc, kind) for sc = 1:3)...)
        stats = Dict{Symbol,Int}()
        selected = ParseISP.read_core_outlook_aux(
            root,
            edition,
            kind;
            scenario_ids = [2],
            cdps = ["CDP1"],
            stats,
        )
        @test selected[1, "2030-31"] === 1.234567890123
        @test stats[:row_groups_loaded] == 1

        @test_logs ParseISP._ensure_core_outlook_table(
            root,
            edition,
            kind;
            reader,
            save_csv = true,
        )
        csv_path = ParseISP._outlook_csv_path(root, edition, kind)
        @test isequal(CSV.read(csv_path, DataFrame), expected)
        refreshed =
            (root, edition, kind, scenario) -> outlook_fixture(scenario, kind; value = 2.5)
        # A changed table replaces the cache and its existing CSV, and warns that outputs built
        # from the old cache may be stale.
        @test_logs (:warn, r"may be stale") ParseISP._ensure_core_outlook_table(
            root,
            edition,
            kind;
            reader = refreshed,
        )
        @test CSV.read(csv_path, DataFrame)[1, "2030-31"] == 2.5
        stats = Dict{Symbol,Int}()
        ParseISP.read_core_outlook_aux(
            root,
            edition,
            kind;
            scenario_ids = [1, 3],
            cdps = ["CDP1", "Counterfactual"],
            stats,
        )
        @test stats[:row_groups_loaded] == 4

        # A non-year value column must fail rather than be cached as an unnamed year, and a
        # repeated scenario and CDP row group must fail rather than double the outlook.
        bad = outlook_fixture(1, :capacity)
        bad[!, :missing] = [missing, missing]
        @test_throws ArgumentError ParseISP._write_outlook_parquet(
            joinpath(root, "bad.parquet"),
            bad,
            ISP24(),
            :capacity,
        )
        part = outlook_fixture(1, :capacity)[1:1, :]
        ParseISP.Parquet2.writefile(
            ParseISP._outlook_parquet_path(root, ISP24(), :capacity),
            ParseISP.Tables.partitioner([part, part]);
            compute_statistics = true,
            metadata = ParseISP._outlook_aux_metadata(ISP24(), :capacity),
        )
        @test_throws ArgumentError ParseISP.read_core_outlook_aux(root, ISP24(), :capacity)
    end
end
