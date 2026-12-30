using CSV
using DataFrames
using Dates
using ParseISP
using SHA

const ESS_SPATIAL_ROOT = normpath(joinpath(@__DIR__, "..", "..", ".."))

function write_fixed_ess(name, table, output)
    CSV.write(joinpath(output, name * ".csv"), table)
    println(name, ": ", nrow(table), " rows")
    return table
end

function export_fixed_ess_rows(edition, tables, stock, output, registry)
    bus_ids = ParseISP.bus_output_ids(tables.bus, registry)
    buses = copy(tables.bus)
    buses.id_bus = [bus_ids[String(name)] for name in buses.name]
    write_fixed_ess("production_bus_$(edition)", buses, output)
    columns = [
        :asset_key,
        :alias,
        :name,
        :id_bus,
        :tech,
        :type,
        :pmax,
        :lmax,
        :emax,
        :capacity,
        :investment,
        :n,
    ]
    write_fixed_ess(
        "production_ess_$(edition)",
        select(tables.storage.rows, columns),
        output,
    )
    write_fixed_ess("production_stock_$(edition)", stock, output)
end

function export_fixed_ess2024(root, output)
    println("2024: reading the adopted production inputs, without writing source caches")
    outlooks = (;
        (
            kind => vcat(
                [
                    filter(
                        :CDP => ==("CDP14"),
                        ParseISP._read_isp_core_outlook(ISP24(), root, kind, scenario),
                    ) for scenario = 1:3
                ]...,
            ) for kind in (:capacity, :storage_capacity, :storage_energy, :rez_capacity)
        )...
    )
    prepared = ParseISP._isp2024_prepared_build(
        ParseISP.isp2024_source_paths(root = root);
        id_registry = ParseISP.StaticIDRegistry(ISP24()),
        core_outlooks = outlooks,
        scenarios = [1, 2, 3],
    )
    source = prepared.supplemental.storage_odp.utility_storage_sources
    reconstruction = prepared.supplemental.storage_odp.reconstruction
    stock = ParseISP._new_entrant_storage_trajectories_from_reconstruction(reconstruction)
    write_fixed_ess("production_reconstruction_2024", reconstruction, output)
    export_fixed_ess_rows(
        2024,
        prepared.static_tables,
        stock,
        output,
        prepared.context.static_id_registry,
    )
    write_fixed_ess("production_named_core_2024", source.named_stock, output)
    write_fixed_ess("production_options_2024", source.options, output)
    write_fixed_ess("production_candidates_2024", source.candidates, output)
    write_fixed_ess("production_residuals_2024", source.residuals, output)
    write_fixed_ess("production_rez_core_2024", outlooks.rez_capacity, output)
    return prepared
end

function export_fixed_ess2026(root, output)
    println("2026: reading the adopted production inputs, without writing source caches")
    outlooks = ParseISP._read_core_outlooks(root, ISP26())
    sources = ParseISP._isp2026_prepare_static_sources(root; core_outlooks = outlooks)
    tables = ParseISP._isp2026_prepare_static_tables(
        root,
        sources;
        scenarios = [1, 2, 3],
        static_id_registry = ParseISP.StaticIDRegistry(ISP26()),
        cascade_hydro_inflow = true,
    )
    export_fixed_ess_rows(
        2026,
        tables,
        tables.storage.new_entrant_storage_trajectories,
        output,
        tables.static_id_registry,
    )
    write_fixed_ess(
        "production_reconstruction_2026",
        tables.storage.new_entrant_storage_reconstruction,
        output,
    )
    write_fixed_ess(
        "production_residuals_2026",
        tables.storage.utility_storage_residuals,
        output,
    )
    write_fixed_ess(
        "production_options_2026",
        ParseISP.isp2026_new_entrant_storage_options([1, 2, 3]),
        output,
    )
    write_fixed_ess("production_rez_core_2026", outlooks.rez_capacity, output)
    inventory = ParseISP._isp2026_static_canonical_inventory(sources.inventory)
    inventory_keys = Set(String.(inventory[!, Symbol("IASR ID")]))
    named_rows = filter(
        row ->
            String(row.alias) in inventory_keys ||
            (String(row.tech) == "PS" && !row.investment),
        tables.storage.nominal_rows,
    )
    bus_ids = ParseISP.bus_output_ids(tables.bus, tables.static_id_registry)
    named = ParseISP.isp2026_named_utility_storage(
        inventory,
        named_rows,
        sources.storage.evidence,
        bus_ids,
    )
    named_parts = DataFrame[]
    seasonal = ParseISP.read_isp2026_seasonal_ratings(sources.workbooks.inputs)
    for (index, asset) in enumerate(eachrow(named))
        contribution = ParseISP.build_isp2026_utility_storage_residuals(
            sources.core_storage_capacity,
            sources.core_storage_energy,
            tables.bus,
            named[index:index, :],
            tables.storage.events;
            seasonal_ratings = seasonal,
            member_retirement_records = tables.storage.retirement_records,
        )
        contribution = filter(
            row ->
                row.subregion == asset.subregion &&
                row.depth == asset.core_accounting_depth,
            contribution,
        )
        select!(
            contribution,
            :scenario,
            :financial_year,
            :subregion,
            :depth,
            :named_power => :power_mw,
            :named_energy => :energy_mwh,
        )
        contribution[!, :asset_key] = fill(String(asset.asset_key), nrow(contribution))
        push!(named_parts, contribution)
        index % 25 == 0 &&
            println("2026: exported named Core contributions ", index, "/", nrow(named))
    end
    named_stock = vcat(named_parts...)
    write_fixed_ess("production_named_core_2026", named_stock, output)
    summed = combine(
        groupby(named_stock, [:scenario, :financial_year, :subregion, :depth]),
        :power_mw => sum => :power_mw,
        :energy_mwh => sum => :energy_mwh,
    )
    check = leftjoin(
        tables.storage.utility_storage_residuals,
        summed;
        on = [:scenario, :financial_year, :subregion, :depth],
    )
    check.power_mw = coalesce.(check.power_mw, 0.0)
    check.energy_mwh = coalesce.(check.energy_mwh, 0.0)
    check.power_error = check.power_mw - check.named_power
    check.energy_error = check.energy_mwh - check.named_energy
    write_fixed_ess("production_named_core_check_2026", check, output)
    return (; sources, tables)
end

function export_ess_fixed_odp()
    output = joinpath(@__DIR__, "outputs", "production")
    mkpath(output)
    export_fixed_ess2024(
        joinpath(ESS_SPATIAL_ROOT, "data", "ISP24", "pisp-downloads"),
        output,
    )
    export_fixed_ess2026(
        joinpath(ESS_SPATIAL_ROOT, "data", "ISP26", "pisp-downloads"),
        output,
    )
    source_files = [
        "src/parsers/ParseISP-2024core.jl",
        "src/parsers/ParseISP-2026core.jl",
        "src/parsers/ParseISP-2026core-static.jl",
        "src/parsers/ParseISP-new-entrant-storage.jl",
        "src/parsers/ParseISP-2024odp-storage.jl",
        "src/parsers/ParseISP-2026storage.jl",
        "src/parsers/ParseISP-2026odp-storage.jl",
        "src/parameters/ess2026ISP.jl",
    ]
    manifest = DataFrame(
        source = source_files,
        sha256 = [
            bytes2hex(sha256(read(joinpath(ESS_SPATIAL_ROOT, path)))) for
            path in source_files
        ],
    )
    write_fixed_ess("production_source_manifest", manifest, output)
    println("Fixed ODP export complete; source inputs and datasets were not written")
end

abspath(PROGRAM_FILE) == (@__FILE__) && export_ess_fixed_odp()
