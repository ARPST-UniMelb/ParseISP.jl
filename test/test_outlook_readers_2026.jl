using XLSX
using Test
using DataFrames

_outlook_spec(id) = ParseISP.source_spec(id, 2026)
_outlook_names(id) = getfield.(_outlook_spec(id).columns, :name)

function _outlook_start_row(id)
    cell_range = _outlook_spec(id).cell_range
    m = match(r"^[A-Za-z]+(\d+):", cell_range)
    return parse(Int, m.captures[1])
end

function _outlook_column_letters_to_number(letters::AbstractString)
    number = 0
    for character in uppercase(letters)
        number = number * 26 + (Int(character) - Int('A') + 1)
    end
    return number
end

function _outlook_start_column(id)
    cell_range = _outlook_spec(id).cell_range
    m = match(r"^([A-Za-z]+)\d+:", cell_range)
    return _outlook_column_letters_to_number(m.captures[1])
end

function _outlook_label_count(id)
    columns = _outlook_names(id)
    first_financial_year = findfirst(name -> occursin(r"^\d{4}-\d{2}$", name), columns)
    return something(first_financial_year, length(columns) + 1) - 1
end

function _write_outlook_rows!(sheet, start_row, rows; start_column::Integer = 1)
    for (row_offset, row) in enumerate(rows), (column_offset, value) in enumerate(row)
        sheet[start_row+row_offset-1, start_column+column_offset-1] =
            value === nothing ? missing : value
    end
    return nothing
end

# Capacity/Storage Capacity/Storage Energy/REZ Generation Capacity shape: label columns
# then financial-year numeric columns, three real records plus one physically blank row.
function _outlook_table_rows(names, n_label; marker::Real)
    rows = Any[copy(names)]
    for record = 1:3
        label_values =
            Any[string(names[column], "_", marker, "_", record) for column = 1:n_label]
        fy_values = Any[
            Float64(marker + 10 * record + offset) for offset = 1:(length(names)-n_label)
        ]
        push!(rows, vcat(label_values, fy_values))
    end
    push!(rows, fill(missing, length(names)))
    return rows
end

# `CDPs` catalogue shape: `CDP`/`Description` required, every project column optional.
# `include_cdp14` mirrors the real core workbook, where a distinct `CDP14` coexists
# alongside `CDP4 (ODP)` and must remain distinguishable from it.
function _outlook_cdp_rows(names; include_cdp14::Bool = false, odp = "CDP4 (ODP)")
    rows = Any[copy(names)]
    labels = ["CDP1", "CDP2", "CDP3", odp, "CDP5"]
    include_cdp14 && push!(labels, "CDP14")
    for (index, label) in enumerate(labels)
        row = Any[label, "Description $(label)"]
        for _ = 3:length(names)
            push!(row, isodd(index) ? "Actionable" : missing)
        end
        push!(rows, row)
    end
    push!(rows, fill(missing, length(names)))
    return rows
end

# `Available CDPs` shape: single `CDP` identifier column.
function _outlook_available_cdp_rows(; include_cdp14::Bool = false, odp = "CDP4 (ODP)")
    rows = Any[["CDP"], ["Counterfactual"], ["CDP1"], ["CDP2"], [odp], ["CDP5"]]
    include_cdp14 && push!(rows, ["CDP14"])
    push!(rows, [missing])
    return rows
end

# Keep the expected core workbook sheet-to-source mapping pair-aligned.
#! format: off
const _OUTLOOK_CORE_SHEET_IDS = (
    "Capacity" => :core_capacity_outlook,
    "Dispatchable Built" => :core_dispatchable_built_outlook,
    "Dispatchable Retired" => :core_dispatchable_retired_outlook,
    "Storage Capacity" => :core_storage_capacity_outlook,
    "Storage Energy" => :core_storage_energy_outlook,
    "REZ Generation Capacity" => :core_rez_generation_capacity,
    "Electrolyzer Capacity" => :core_electrolyzer_capacity_outlook,
    "Electrolyzer Load" => :core_electrolyzer_load_outlook,
    "CDPs" => :core_cdps,
    "Available CDPs" => :core_available_cdps,
)
#! format: on

function _write_outlook_workbook(
    path,
    sheet_ids;
    marker::Real,
    include_cdp14::Bool = false,
    odp = "CDP4 (ODP)",
)
    XLSX.openxlsx(path, mode = "w") do workbook
        for (worksheet, id) in sheet_ids
            sheet = XLSX.addsheet!(workbook, worksheet)
            names_ = _outlook_names(id)
            start_row = _outlook_start_row(id)
            rows = if worksheet == "CDPs"
                _outlook_cdp_rows(names_; include_cdp14, odp)
            elseif worksheet == "Available CDPs"
                _outlook_available_cdp_rows(; include_cdp14, odp)
            else
                _outlook_table_rows(names_, _outlook_label_count(id); marker)
            end
            _write_outlook_rows!(sheet, start_row, rows)
        end
    end
    return path
end

function _write_rez_identity_workbook(path)
    spec = _outlook_spec(:renewable_energy_zones)
    XLSX.openxlsx(path, mode = "w") do workbook
        sheet = XLSX.addsheet!(workbook, spec.worksheet)
        names_ = getfield.(spec.columns, :name)
        rows = Any[
            copy(names_),
            Any["Q1", "Far North QLD", "QLD", "NQ"],
            Any["Q2", "Hughenden Hub", "QLD", "NQ"],
            Any["N1", "Barwon Downs", "NSW", "CNSW"],
        ]
        push!(rows, fill(missing, length(names_)))
        _write_outlook_rows!(
            sheet,
            _outlook_start_row(:renewable_energy_zones),
            rows;
            start_column = _outlook_start_column(:renewable_energy_zones),
        )
    end
    return path
end

@testset "2026 ISP core outlook, CDP, and sensitivity readers" begin
    # Check every source identity cheaply, then exercise the shared XLSX parser
    # once for each distinct table shape.
    mktempdir() do root
        core_dir = joinpath(root, "Core scenarios")
        mkpath(core_dir)
        scenario_labels =
            ((1, "Slower Growth"), (2, "Step Change"), (3, "Accelerated Transition"))
        spec = _outlook_spec(:core_capacity_outlook)
        for (_, label) in scenario_labels
            @test ParseISP.source_path(root, spec; scenario = label) ==
                  joinpath(core_dir, "2026 ISP - $(label) - Core.xlsx")
        end
        # All three scenario workbooks must exist: _ensure_core_outlook_table
        # below builds its cross-scenario cache from all of them, even though
        # only the Step Change (scenario 2) content is asserted in detail.
        marker = 200.0
        for (scenario_id, label) in scenario_labels
            _write_outlook_workbook(
                joinpath(core_dir, "2026 ISP - $(label) - Core.xlsx"),
                _OUTLOOK_CORE_SHEET_IDS;
                marker = scenario_id == 2 ? marker : 100.0 * scenario_id,
                include_cdp14 = true,
            )
        end

        core = _isp2026_test_core(root, 2)
        capacity = ParseISP.read_isp2026_core_capacity_outlook(core)
        @test all(==("Step Change"), capacity.scenario)
        for (id, reader) in (
            (:core_capacity_outlook, ParseISP.read_isp2026_core_capacity_outlook),
            (
                :core_dispatchable_built_outlook,
                ParseISP.read_isp2026_core_dispatchable_built_outlook,
            ),
            (
                :core_dispatchable_retired_outlook,
                ParseISP.read_isp2026_core_dispatchable_retired_outlook,
            ),
        )
            table = reader(core)
            fy_names = _outlook_names(id)
            fy_offset = length(fy_names) - _outlook_label_count(id)
            @test table.source_row == [4, 5, 6]
            @test table[!, Symbol(fy_names[end])] == [marker + 10r + fy_offset for r = 1:3]
        end

        storage_capacity = ParseISP.read_isp2026_core_storage_capacity_outlook(core)
        @test Symbol("storage category") in propertynames(storage_capacity)
        storage_energy = ParseISP.read_isp2026_core_storage_energy_outlook(core)
        @test :Technology in propertynames(storage_energy)
        rez_capacity = ParseISP.read_isp2026_core_rez_generation_capacity(core)
        @test Symbol("REZ Name") in propertynames(rez_capacity)

        for (kind, reader) in (
            (:rez_capacity, ParseISP.read_isp2026_core_rez_generation_capacity),
            (
                :electrolyzer_capacity,
                ParseISP.read_isp2026_core_electrolyzer_capacity_outlook,
            ),
            (:electrolyzer_load, ParseISP.read_isp2026_core_electrolyzer_load_outlook),
        )
            ParseISP._ensure_core_outlook_table(root, 2026, kind)
            expected = select(reader(core), Not(:source_row))
            @test isequal(
                ParseISP.read_core_outlook_aux(root, 2026, kind; scenario_ids = [2]),
                expected,
            )
        end

        cdps = ParseISP.read_isp2026_core_cdps(core)
        @test all(==(2), cdps.scenario_id)
        @test "CDP4 (ODP)" in cdps.CDP
        @test "CDP14" in cdps.CDP
        @test count(ismissing, cdps[!, Symbol(_outlook_names(:core_cdps)[3])]) >= 1

        available_cdps = ParseISP.read_isp2026_core_available_cdps(core)
        @test "CDP4 (ODP)" in available_cdps.CDP
        @test "CDP14" in available_cdps.CDP
    end

    # A workbook without the `CDP4 (ODP)` label must fail rather than select no path.
    mktempdir() do root
        mkpath(joinpath(root, "Core scenarios"))
        _write_outlook_workbook(
            joinpath(root, "Core scenarios", "2026 ISP - Step Change - Core.xlsx"),
            ("CDPs" => :core_cdps, "Available CDPs" => :core_available_cdps);
            marker = 200.0,
            odp = "CDP4",
        )
        core = _isp2026_test_core(root, 2)
        @test_throws ArgumentError ParseISP.read_isp2026_core_cdps(core)
        @test_throws ArgumentError ParseISP.read_isp2026_core_available_cdps(core)
    end

    # Sensitivity identities are distinct source contracts, but all six use the
    # same parser. Keep one representative workbook round-trip.
    mktempdir() do root
        sensitivities_dir = joinpath(root, "Sensitivities")
        mkpath(sensitivities_dir)
        label, marker = "Constrained Delivery", 10.0
        _write_outlook_workbook(
            joinpath(sensitivities_dir, "2026 ISP - Step Change - $(label).xlsx"),
            _OUTLOOK_CORE_SHEET_IDS;
            marker,
        )
        sensitivity = _isp2026_test_sensitivity(root, :constrained_delivery)
        capacity = ParseISP.read_isp2026_sensitivity_capacity(sensitivity)
        @test all(==("Step Change"), capacity.scenario)
        @test all(==(label), capacity.sensitivity)
        fy_names = _outlook_names(:core_capacity_outlook)
        fy_column = Symbol(fy_names[end])
        fy_offset = length(fy_names) - _outlook_label_count(:core_capacity_outlook)
        @test capacity[!, fy_column] == [marker + 10r + fy_offset for r = 1:3]

        storage_capacity = ParseISP.read_isp2026_sensitivity_storage_capacity(sensitivity)
        @test Symbol("storage category") in propertynames(storage_capacity)
        storage_energy = ParseISP.read_isp2026_sensitivity_storage_energy(sensitivity)
        @test :Technology in propertynames(storage_energy)
        rez_capacity =
            ParseISP.read_isp2026_sensitivity_rez_generation_capacity(sensitivity)
        @test Symbol("REZ Name") in propertynames(rez_capacity)
        cdps = ParseISP.read_isp2026_sensitivity_cdps(sensitivity)
        @test all(==("Constrained Delivery"), cdps.sensitivity)
        @test "CDP4 (ODP)" in cdps.CDP
        available_cdps = ParseISP.read_isp2026_sensitivity_available_cdps(sensitivity)
        @test "CDP4 (ODP)" in available_cdps.CDP
    end

    # Static REZ identity table, distinct from the outlook/CDP tables above.
    mktempdir() do directory
        workbook = _write_rez_identity_workbook(joinpath(directory, "inputs.xlsm"))
        table =
            ParseISP.read_isp2026_renewable_energy_zones(_isp2026_test_sources(workbook))
        @test table.ID == ["Q1", "Q2", "N1"]
        @test table.source_row == [7, 8, 9]
    end
end

function _write_core_timings_workbook(path; rows)
    XLSX.openxlsx(path, mode = "w") do workbook
        sheet = XLSX.addsheet!(workbook, "Timings")
        for (column, name) in enumerate([
            "Scenario",
            "CDP",
            "SensitivityName",
            "Line",
            "StartFYE",
            "LineName",
        ])
            sheet[1, column] = name
        end
        for (row_offset, row) in enumerate(rows), (column, value) in enumerate(row)
            sheet[1+row_offset, column] = value
        end
    end
    return path
end

@testset "2026 ISP core Timings reader" begin
    mktempdir() do root
        core_dir = joinpath(root, "Core scenarios")
        mkpath(core_dir)
        _write_core_timings_workbook(
            joinpath(core_dir, "2026 ISP - Slower Growth - Core.xlsx");
            rows = [
                (
                    "Slower Growth - Core",
                    "CDP1",
                    "FP1",
                    "CQ-NQ Option 3",
                    2030,
                    "Central to North Queensland Reinforcement (Stage 1)",
                ),
                (
                    "Slower Growth - Core",
                    "CDP4 (ODP)",
                    "FP1",
                    "CQ-GG Option 2",
                    2029,
                    "Gladstone Project",
                ),
            ],
        )
        table = ParseISP.read_isp2026_core_timings(_isp2026_test_core(root, 1))
        @test all(==("Slower Growth"), table.scenario)
        @test table.CDP == ["CDP1", "CDP4 (ODP)"]
        @test table.Line == ["CQ-NQ Option 3", "CQ-GG Option 2"]
        @test table.StartFYE == [2030, 2029]
    end
end
