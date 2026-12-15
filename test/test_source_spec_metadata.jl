using Test

# Static metadata contracts for registered workbook source specs. The catalogue specs
# (source_family :inputs_and_assumptions) are read with `tables = :all` and addressed as
# `wb[id]`, so their ids and descriptions must identify one table each.

# Inclusive (first column, first row, last column, last row) of an A1 range such as "B10:AF15".
function _a1_box(range::AbstractString)
    column(letters) = foldl((n, c) -> 26n + (c - 'A' + 1), uppercase(letters); init = 0)
    corners =
        [match(r"^\$?([A-Za-z]+)\$?(\d+)$", strip(part)) for part in split(range, ':')]
    any(isnothing, corners) &&
        throw(ArgumentError("Expected an A1 cell range, got `$range`."))
    first, last = corners[1], corners[end]
    return (column(first[1]), parse(Int, first[2]), column(last[1]), parse(Int, last[2]))
end

_boxes_overlap(a, b) = !(a[3] < b[1] || b[3] < a[1] || a[4] < b[2] || b[4] < a[2])

@testset "Workbook source-spec metadata" begin
    specs = [
        spec for edition in (2019, 2024, 2026) for
        spec in ParseISP.source_specs(edition) if spec isa ParseISP.XlsxSourceSpec
    ]
    catalogue = filter(spec -> spec.source_family == :inputs_and_assumptions, specs)
    @test !isempty(catalogue)

    @testset "descriptions name one table per workbook" begin
        groups = Dict{Tuple{Int,String,String},Vector{Symbol}}()
        for spec in specs
            push!(
                get!(groups, (spec.edition, spec.workbook, spec.description), Symbol[]),
                spec.id,
            )
        end
        @test isempty([key => ids for (key, ids) in groups if length(ids) > 1])
        @test isempty([
            spec.id for spec in specs if occursin(r"\btable \d+\b"i, spec.description)
        ])
        # Descriptions are plain text; a backslash means a Julia `\$` escape was doubled.
        @test isempty([spec.id for spec in specs if occursin('\\', spec.description)])
    end

    @testset "catalogue ids are not positional" begin
        @test isempty([
            spec.id for spec in catalogue if occursin(r"_table_\d+$", string(spec.id))
        ])
    end

    # Notes shared by sibling tables and a parent title shared by several tables are allowed;
    # table data must not double as another table's data or title, or as its own title.
    # A note may reuse the table's own cells, e.g. a header row that a Notes row is read against.
    @testset "catalogue data ranges do not overlap titles or other data" begin
        clashes = Tuple{Symbol,String,Symbol,String}[]
        for spec in catalogue
            data = _a1_box(spec.cell_range)
            spec.title_range === nothing ||
                _boxes_overlap(data, _a1_box(spec.title_range)) &&
                push!(clashes, (spec.id, "title_range", spec.id, spec.title_range))
            for other in catalogue
                (
                    other === spec ||
                    other.edition != spec.edition ||
                    other.workbook != spec.workbook ||
                    other.worksheet != spec.worksheet
                ) && continue
                for (field, range) in
                    (("cell_range", other.cell_range), ("title_range", other.title_range))
                    range === nothing ||
                        _boxes_overlap(data, _a1_box(range)) &&
                        push!(clashes, (spec.id, field, other.id, range))
                end
            end
        end
        @test isempty(clashes)
    end

    # A 2024 scenario block opens with the scenario heading directly above the first table's
    # own heading, e.g. Flow Path costs forecast B7 "Step Change and Green Energy Exports" over
    # B8 "Central Queensland (CQ) to North Queensland (NQ)". The own heading is the title and
    # the scenario heading is a note (cells read from the 2024 inputs workbook).
    @testset "2024 scenario-block tables are titled by their own heading" begin
        by_range = Dict(
            (spec.worksheet, spec.cell_range) => spec for
            spec in catalogue if spec.edition == 2024
        )
        for (sheet, cells, title, scenario) in (
            ("Connection Costs forecast", "B10:AM54", "B9:B9", "B8:B8"),
            ("Connection Costs forecast", "B82:AM126", "B81:B81", "B80:B80"),
            ("Flow Path costs forecast", "B9:AJ11", "B8:B8", "B7:B7"),
            ("Flow Path costs forecast", "B99:AJ101", "B98:B98", "B97:B97"),
            ("REZ Costs forecast", "B9:AK30", "B8:B8", "B7:B7"),
            ("REZ Costs forecast", "B143:AK164", "B142:B142", "B141:B141"),
        )
            spec = by_range[(sheet, cells)]
            @test spec.title_range == title
            @test scenario in spec.note_ranges
        end
    end
end
