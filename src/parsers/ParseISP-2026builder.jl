function build_datasets(
    ::ISP26;
    downloadpath::AbstractString = normpath(
        @__DIR__,
        "../../",
        "data",
        "ISP26",
        "pisp-downloads",
    ),
    poe::AbstractVector{<:Integer} = [10],
    reftrace::AbstractVector{<:Integer} = [5000],
    timeslice::Union{Nothing,AbstractString} = nothing,
    scenarios::AbstractVector{<:Integer} = collect(1:3),
    years::Union{Nothing,AbstractVector{<:Integer}} = nothing,
    drange::Union{Nothing,AbstractVector} = nothing,
    tstep::Int = 30,
    development_path::AbstractString = _ISP26_ODP,
    generator_grouping::Symbol = :identical,
    net_negative_hydro_inflow::Bool = true,
    cascade_hydro_inflow::Bool = true,
    climate_factor_hydro_inflow::Bool = false,
    reallocate_negative_demand::Bool = true,
    spatial_resolution::Symbol = :subregion,
    output_root::Union{Nothing,AbstractString} = joinpath(
        dirname(downloadpath),
        spatial_resolution == :rez ? "pisp-datasets-rez" : "pisp-datasets",
    ),
    assets::AbstractVector{Symbol} = collect(_isp_build_assets(ISP26())),
    write_csv::Bool = true,
    write_arrow::Bool = false,
    download_from_AEMO::Bool = true,
    remove_trace_formats::AbstractVector{Symbol} = Symbol[],
    overwrite::Bool = false,
    save_auxiliary_csv::Bool = false,
)
    spatial_resolution = _spatial_resolution_mode(spatial_resolution)
    spatial_resolution == :rez &&
        !(:Generator in assets) &&
        throw(
            ArgumentError(
                "spatial_resolution=:rez splits utility VRE by its traces, so it needs " *
                "the Generator asset.",
            ),
        )
    request, windows = _isp_build_request(
        ISP26(),
        (;
            generator_grouping = _generator_grouping_mode(generator_grouping),
            spatial_resolution,
            net_negative_hydro_inflow,
            cascade_hydro_inflow,
            climate_factor_hydro_inflow,
            reallocate_negative_demand,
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
            static_id_registry = StaticIDRegistry(ISP26()),
        ),
    )
    return build_isp_datasets(ISP26(), request, windows)
end

function build_static_datasets(
    ::ISP26;
    downloadpath::AbstractString,
    development_path::AbstractString = _ISP26_ODP,
    generator_grouping::Symbol = :identical,
    cascade_hydro_inflow::Bool = true,
    spatial_resolution::Symbol = :subregion,
    output_root::Union{Nothing,AbstractString} = joinpath(
        dirname(downloadpath),
        spatial_resolution == :rez ? "pisp-datasets-rez" : "pisp-datasets",
    ),
    write_csv::Bool = true,
    write_arrow::Bool = false,
    overwrite::Bool = false,
    save_auxiliary_csv::Bool = false,
)
    request = (;
        generator_grouping = _generator_grouping_mode(generator_grouping),
        spatial_resolution = _spatial_resolution_mode(spatial_resolution),
        cascade_hydro_inflow,
        downloadpath,
        scenarios = [scenario.id for scenario in ISP26_SCENARIOS],
        development_path,
        output_root,
        write_csv,
        write_arrow,
        overwrite,
        save_auxiliary_csv,
        static_id_registry = StaticIDRegistry(ISP26()),
    )
    return build_isp_static_datasets(ISP26(), request)
end
