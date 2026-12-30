using Test
using DataFrames
using Dates
using Tables
using XLSX

# Keep the expected build-out labels grouped by storage and generation family.
#! format: off
const BUILDOUT_LABELS = [
    "bess_1h", "bess_2h", "bess_4h", "bess_8h", "phsp_24h", "phsp_48h",
    "ccgt", "ocgt_l", "ocgt_s",
]
#! format: on
const BUILDOUT_ESS_LABELS = BUILDOUT_LABELS[1:6]
const BUILDOUT_GEN_LABELS = BUILDOUT_LABELS[7:9]
const BUILDOUT_SCENARIOS = [1, 2, 3]
const BUILDOUT_DURATION_H = Dict(
    "bess_1h" => 1.0,
    "bess_2h" => 2.0,
    "bess_4h" => 4.0,
    "bess_8h" => 8.0,
    "phsp_24h" => 24.0,
    "phsp_48h" => 48.0,
)

buildout_name(label) = uppercase(label * "_NQ") * "_NEW"

function buildout_fixture(; year = 2030, n_value = nothing)
    row_count = length(BUILDOUT_LABELS)
    return DataFrame(
        tech = copy(BUILDOUT_LABELS),
        subregion = fill("NQ", row_count),
        year = fill(year, row_count),
        capacity = [100.0 + index for index = 1:row_count],
        n = isnothing(n_value) ? collect(1:row_count) : fill(n_value, row_count),
    )
end

function initialise_buildout_structures()
    ts = ParseISP.ParseISPtimeStatic()
    tv = ParseISP.ParseISPtimeVarying()
    push!(ts.bus, [17, "NQ", "NQ", 1, 0.0, 0.0, 1, false])
    return ts, tv
end

write_sheets(path, sheets::Pair...) = XLSX.writetable(
    path,
    [name => Tables.columntable(frame) for (name, frame) in sheets];
    overwrite = true,
)

# Apply a manual buildout workbook to fresh NQ structures.
function apply_buildouts(path; id_registry = ParseISP.StaticIDRegistry(ISP24()), kwargs...)
    ts, tv = initialise_buildout_structures()
    ParseISP.add_buildouts!(ts, tv, path; id_registry, kwargs...)
    return ts, tv
end

function input_row(frame, label)
    return only(eachrow(frame[frame.tech .== label, :]))
end

function assert_uniform_schedule(schedule, asset_column, asset_id, source_row)
    rows = schedule[schedule[!, asset_column] .== asset_id, :]
    @test sort(rows.scenario) == BUILDOUT_SCENARIOS
    @test all(==(DateTime(source_row.year, 1, 1)), rows.date)
    @test all(==(source_row.n), rows.value)
end

@testset "2024 ISP uniform build-out applied rows" begin
    mktempdir() do directory
        workbook_path = joinpath(directory, "buildout-uniform.xlsx")
        fixture = buildout_fixture()
        write_sheets(workbook_path, "buildout_1" => fixture)

        static_data, tvarying_data =
            ParseISP.read_buildout_table(workbook_path; sheetname = "buildout_1")
        @test static_data.name == tvarying_data.name == buildout_name.(BUILDOUT_LABELS)

        ts, tv = apply_buildouts(workbook_path; sheetname = "buildout_1")
        @test ts.ess.name == buildout_name.(BUILDOUT_ESS_LABELS)
        @test ts.gen.name == buildout_name.(BUILDOUT_GEN_LABELS)

        for (labels, table, schedule, id_column) in (
            (BUILDOUT_ESS_LABELS, ts.ess, tv.ess_n, :id_ess),
            (BUILDOUT_GEN_LABELS, ts.gen, tv.gen_n, :id_gen),
        )
            for (expected_id, label) in enumerate(labels)
                name = buildout_name(label)
                source_row = input_row(fixture, label)
                row = only(eachrow(table[table.name .== name, :]))
                @test row[id_column] == expected_id
                @test row.alias == name
                @test row.id_bus == 17
                @test row.capacity == source_row.capacity
                @test row.pmax == source_row.capacity
                if id_column == :id_ess
                    @test row.emax == BUILDOUT_DURATION_H[label] * source_row.capacity
                end
                assert_uniform_schedule(schedule, id_column, row[id_column], source_row)
            end
        end
    end
end

@testset "2024 ISP scenario-specific build-out applied rows" begin
    mktempdir() do directory
        workbook_path = joinpath(directory, "buildout-scenarios.xlsx")
        scenario_ids = BUILDOUT_SCENARIOS
        scenario_labels = ["bess_4h", "ccgt"]
        scenario_frames = Dict(
            scid => begin
                frame = buildout_fixture(year = 2030 + scid, n_value = scid)
                frame[in.(frame.tech, Ref(scenario_labels)), :]
            end for scid in scenario_ids
        )
        write_sheets(
            workbook_path,
            ("scenario_$scid" => scenario_frames[scid] for scid in scenario_ids)...,
        )
        ts, tv = apply_buildouts(
            workbook_path;
            sc_buildouts = Dict(scid => "scenario_$scid" for scid in scenario_ids),
        )

        @test nrow(ts.ess) == 1
        @test nrow(ts.gen) == 1

        for (label, table, schedule, id_column) in
            (("bess_4h", ts.ess, tv.ess_n, :id_ess), ("ccgt", ts.gen, tv.gen_n, :id_gen))
            name = buildout_name(label)
            static_row = only(eachrow(table[table.name .== name, :]))
            for scid in scenario_ids
                source_row = input_row(scenario_frames[scid], label)
                schedule_row = only(
                    eachrow(
                        schedule[
                            (schedule[
                                !,
                                id_column,
                            ] .== static_row[id_column]) .& (schedule.scenario .== scid),
                            :,
                        ],
                    ),
                )
                @test schedule_row.date == DateTime(source_row.year, 1, 1)
                @test schedule_row.value == source_row.n
            end
        end
    end
end

@testset "Buildout identities survive omission and conflicting sheets fail" begin
    mktempdir() do root
        path = joinpath(root, "buildouts.xlsx")
        registry = ParseISP.StaticIDRegistry(ISP24())
        for table in ParseISP._static_id_tables(ISP24())
            ParseISP.static_ids!(registry, table, ["reserved source"])
        end
        fixture = buildout_fixture()
        a = fixture[in.(fixture.tech, Ref(["ccgt", "bess_4h"])), :]
        b = fixture[in.(fixture.tech, Ref(["ocgt_s", "bess_8h"])), :]
        first_ids = nothing
        for rows in (a, b, vcat(b, a), a)
            write_sheets(path, "shared" => rows)
            ts, tv = apply_buildouts(path; sheetname = "shared", id_registry = registry)
            current =
                (Dict(ts.gen.name .=> ts.gen.id_gen), Dict(ts.ess.name .=> ts.ess.id_ess))
            if first_ids === nothing
                first_ids = current
                @test only(ts.gen.id_gen) == only(ts.ess.id_ess) == 2
            elseif "CCGT_NQ_NEW" in ts.gen.name
                @test current[1]["CCGT_NQ_NEW"] == first_ids[1]["CCGT_NQ_NEW"]
                @test current[2]["BESS_4H_NQ_NEW"] == first_ids[2]["BESS_4H_NQ_NEW"]
            else
                @test only(ts.gen.id_gen) == only(ts.ess.id_ess) == 3
            end
            @test Set(tv.gen_n.id_gen) == Set(ts.gen.id_gen)
            @test Set(tv.ess_n.id_ess) == Set(ts.ess.id_ess)
        end
        incompatible = vcat(a, a)
        incompatible.capacity[end] += 1
        write_sheets(path, "bad" => incompatible)
        before = deepcopy(registry.ids)
        ts, tv = initialise_buildout_structures()
        @test_throws ArgumentError ParseISP.add_buildouts!(
            ts,
            tv,
            path;
            sheetname = "bad",
            id_registry = registry,
        )
        @test registry.ids == before
        changed = copy(a)
        changed.capacity[end] += 1
        write_sheets(path, "same" => a, "different" => changed)
        @test_throws ArgumentError ParseISP.add_buildouts!(
            ts,
            tv,
            path;
            sc_buildouts = Dict(1 => "same", 2 => "different", 3 => "same"),
            id_registry = registry,
        )
        @test registry.ids == before
        # The same structures still accept a valid workbook after both failures.
        ParseISP.add_buildouts!(
            ts,
            tv,
            path;
            sc_buildouts = Dict(3 => "same", 1 => "same", 2 => "same"),
            id_registry = registry,
        )
        @test only(ts.gen.id_gen) == first_ids[1]["CCGT_NQ_NEW"]
        @test only(ts.ess.id_ess) == first_ids[2]["BESS_4H_NQ_NEW"]
    end
end

@testset "Manual buildout sheets drop zero rows and ignore unselected scenarios" begin
    mktempdir() do directory
        path = joinpath(directory, "buildouts.xlsx")
        fixture = buildout_fixture()
        zero_only = vcat(
            fixture[fixture.tech .== "ccgt", :],
            DataFrame(
                tech = ["ocgt_l"],
                subregion = ["NQ"],
                year = [2030],
                capacity = [500.0],
                n = [0],
            ),
        )
        write_sheets(path, "shared" => fixture, "zero_only" => zero_only)
        ts, tv = apply_buildouts(path; sheetname = "zero_only")
        @test ts.gen.name == ["CCGT_NQ_NEW"]

        sources(; kw...) =
            ParseISP._manual_buildout_sources(path; scenarios = [1, 2], kw...)
        @test sources(
            sc_buildouts = Dict(1 => "shared", 2 => "zero_only", 3 => "absent"),
        ).sheets == Dict(1 => "shared", 2 => "zero_only")
        @test sources(sheetname = "shared").sheets == Dict(1 => "shared", 2 => "shared")
        # A sheet map that leaves a selected scenario out must fail rather than build that
        # scenario with no manual buildout.
        @test_throws ArgumentError sources(sc_buildouts = Dict(1 => "shared"))
    end
end

@testset "Manual buildout histories keep January dates across windows" begin
    mktempdir() do directory
        path = joinpath(directory, "buildouts.xlsx")
        built = DataFrame(
            tech = ["ccgt", "ccgt"],
            subregion = ["NQ", "NQ"],
            year = [2028, 2032],
            capacity = [300.0, 300.0],
            n = [2, 1],
        )
        idle = DataFrame(
            tech = ["ccgt"],
            subregion = ["NQ"],
            year = [2028],
            capacity = [300.0],
            n = [0],
        )
        write_sheets(path, "built" => built, "idle" => idle)
        ts, tv = apply_buildouts(
            path;
            sc_buildouts = Dict(1 => "built", 2 => "idle"),
            scenarios = [1, 2],
        )
        @test ts.gen.name == ["CCGT_NQ_NEW"]
        @test ts.gen.n == [2]
        window = ParseISP.ParseISPtimeVarying()
        ParseISP._append_buildout_window!(
            window,
            tv,
            ts,
            [1, 2],
            DateTime(2030, 1, 1),
            DateTime(2033, 12, 31, 23, 30),
        )
        @test [(row.scenario, row.date, row.value) for row in eachrow(window.gen_n)] == [
            (1, DateTime(2030, 1, 1), 2),
            (1, DateTime(2032, 1, 1), 1),
            (2, DateTime(2030, 1, 1), 0),
        ]
    end
end
