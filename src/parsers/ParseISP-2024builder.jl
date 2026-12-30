function build_datasets(
    ::ISP24;
    downloadpath::AbstractString = normpath(
        @__DIR__,
        "../../",
        "data",
        "ISP24",
        "pisp-downloads",
    ),
    poe::AbstractVector{<:Integer} = [10],
    reftrace::AbstractVector{<:Integer} = [4006],
    timeslice::Union{Nothing,AbstractString} = nothing,
    scenarios::AbstractVector{<:Integer} = collect(
        keys(ParseISP.ISP24_SCENARIO_NAME_BY_ID),
    ),
    years::Union{Nothing,AbstractVector{<:Integer}} = nothing,
    drange::Union{Nothing,AbstractVector} = nothing,
    tstep::Int = 30,
    development_path::AbstractString = _ISP24_ODP,
    buildout_filepath::Union{Nothing,AbstractString} = nothing,
    sc_buildouts::Dict{Int,String} = Dict{Int,String}(),
    generator_grouping::Symbol = :identical,
    climate_factor_hydro_inflow::Bool = true,
    output_root::Union{Nothing,AbstractString} = joinpath(
        dirname(downloadpath),
        "pisp-datasets",
    ),
    assets::AbstractVector{Symbol} = collect(_ISP_BUILD_ASSETS),
    write_csv::Bool = true,
    write_arrow::Bool = false,
    download_from_AEMO::Bool = true,
    remove_trace_formats::AbstractVector{Symbol} = Symbol[],
    overwrite::Bool = false,
    save_auxiliary_csv::Bool = false,
)
    request, windows = _isp_build_request(
        ISP24(),
        (;
            generator_grouping = _generator_grouping_mode(generator_grouping),
            climate_factor_hydro_inflow,
            downloadpath,
            poe,
            reftrace,
            timeslice,
            years,
            drange,
            output_root,
            write_csv,
            write_arrow,
            download_from_AEMO,
            remove_trace_formats,
            overwrite,
            save_auxiliary_csv,
            scenarios,
            development_path,
            assets,
            tstep,
            static_id_registry = StaticIDRegistry(ISP24()),
            buildout_filepath,
            sc_buildouts,
        ),
    )
    return build_isp_datasets(ISP24(), request, windows)
end

function build_static_datasets(
    ::ISP24;
    downloadpath::AbstractString,
    scenarios::AbstractVector{<:Integer} = collect(keys(ISP24_SCENARIO_NAME_BY_ID)),
    development_path::AbstractString = _ISP24_ODP,
    buildout_filepath::Union{Nothing,AbstractString} = nothing,
    sc_buildouts::Dict{Int,String} = Dict{Int,String}(),
    generator_grouping::Symbol = :identical,
    output_root::Union{Nothing,AbstractString} = joinpath(
        dirname(downloadpath),
        "pisp-datasets",
    ),
    write_csv::Bool = true,
    write_arrow::Bool = false,
    overwrite::Bool = false,
    save_auxiliary_csv::Bool = false,
)
    request = (;
        generator_grouping = _generator_grouping_mode(generator_grouping),
        downloadpath,
        scenarios = Int.(scenarios),
        development_path,
        output_root,
        write_csv,
        write_arrow,
        overwrite,
        save_auxiliary_csv,
        static_id_registry = StaticIDRegistry(ISP24()),
        buildout_filepath,
        sc_buildouts,
    )
    return build_isp_static_datasets(ISP24(), request)
end
