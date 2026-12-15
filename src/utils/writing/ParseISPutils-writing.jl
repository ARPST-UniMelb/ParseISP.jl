#! format: off
alt_names = Dict(
        :gen        => "Generator",
        :dem        => "Demand",
        :ess        => "ESS",
        :line       => "Line",
        :bus        => "Bus",
        :der        => "DER",
        :evvpp      => "EVVPP",
        :gas_pipeline => "GasPipeline",
        :gas_processing => "GasProcessing",
        :gas_storage => "GasStorage",
        :gas_basin => "GasBasin",
        :gas_offtake => "GasOfftake",
        :gas_offtake_limit => "GasOfftake_limit_sched",
        :der_pred   => "DER_pred_sched",
        :dem_load   => "Demand_load_sched",
        :dem_load_modelling => "Demand_load_modelling_sched",
        :dem_icl    => "Demand_icl_sched",
        :ess_emax   => "ESS_emax_sched",
        :ess_capacity => "ESS_capacity_sched",
        :ess_lmax   => "ESS_lmax_sched",
        :ess_n      => "ESS_n_sched",
        :ess_pmax   => "ESS_pmax_sched",
        :ess_inflow => "ESS_inflow_sched",
        :gen_n      => "Generator_n_sched",
        :gen_capacity => "Generator_capacity_sched",
        :gen_pmax   => "Generator_pmax_sched",
        :gen_inflow => "Generator_inflow_sched",
        :line_fwcap => "Line_fwcap_sched",
        :line_rvcap => "Line_rvcap_sched",
        :line_n_tl  => "Line_n_tl_sched",
        :line_n_cir => "Line_n_cir_sched",
        :evvpp_load => "EVVPP_load_sched",
        :evvpp_energy => "EVVPP_energy_sched",
        :evvpp_lmax => "EVVPP_lmax_sched",
        :data_centre_energy => "DataCentre_energy_sched",
        :dem_furnace => "Demand_furnace_sched",
        :electrolyser => "Electrolyser",
        :electrolyser_lmax => "Electrolyser_lmax_sched",
        :electrolyser_load => "Electrolyser_load_sched",
        :electrolyser_energy => "Electrolyser_energy_sched",
    )
#! format: on

# Varying fields written once per POE, as `<stem>_poe<poe>_sched`.
const _POE_OUTPUT_FIELDS = (:dem_load, :dem_load_modelling, :dem_icl, :evvpp_load)

"""Return the static/varying field's output stem; supplied `poe` names a per-POE field
`<stem>_poe<poe>_sched`, preventing same-directory POE collisions."""
function _output_filename(name::Symbol, poe::Union{Nothing,Integer})
    name in _POE_OUTPUT_FIELDS && poe !== nothing || return alt_names[name]
    return "$(chopsuffix(alt_names[name], "_sched"))_poe$(poe)_sched"
end

function _selected_output_fields(input, fields)
    available = fieldnames(typeof(input))
    fields === nothing && return available

    requested =
        fields isa Symbol ? (fields,) :
        try
            Tuple(fields)
        catch
            throw(ArgumentError("Output fields must be an iterable of Symbols."))
        end
    all(name -> name isa Symbol, requested) ||
        throw(ArgumentError("Output fields must be Symbols."))
    unknown = filter(name -> !(name in available), requested)
    isempty(unknown) || throw(ArgumentError("Unknown output fields: $(unknown)."))

    return filter(name -> name in requested, available)
end

function _ParseISPwritedata(
    input::Union{ParseISPtimeStatic,ParseISPtimeVarying},
    path::AbstractString,
    extension::AbstractString,
    write_table;
    fields = nothing,
    skip_empty::Bool = false,
    overwrite::Bool = false,
    poe::Union{Nothing,Integer} = nothing,
)::Nothing
    selected_fields = _selected_output_fields(input, fields)
    isempty(selected_fields) && return nothing

    skip_empty &&
        all(isempty(getfield(input, name)) for name in selected_fields) &&
        return nothing
    isdir(path) || mkpath(path)

    for name in selected_fields
        df = getfield(input, name)
        skip_empty && isempty(df) && continue
        destination = joinpath(path, "$(_output_filename(name, poe)).$(extension)")
        if !isfile(destination) || overwrite
            mkpath(dirname(destination))
            write_table(destination, df)
        end
    end
    return nothing
end

function _format_csv_datetimes(column::AbstractVector)
    cache = Dict{DateTime,String}()
    T = eltype(column) >: Missing ? Union{Missing,String} : String
    formatted = Vector{T}(undef, length(column))
    @inbounds for index in eachindex(column)
        value = column[index]
        formatted[index] =
            value === missing ? missing : get!(cache, value) do
                Dates.format(value, Dates.ISODateTimeFormat)
            end
    end
    return formatted
end

# Join list cells with `;`, cache DateTime formatting per unique value, and pass narrow tables as a NamedTuple so CSV.write avoids per-row DataFrame boxing.
function _write_csv_table(destination::AbstractString, df::DataFrame)
    columns = Any[
        eltype(column) <: AbstractVector ? [join(value, ";") for value in column] :
        nonmissingtype(eltype(column)) === DateTime ? _format_csv_datetimes(column) :
        column for column in eachcol(df)
    ]
    col_names = propertynames(df)
    table =
        1 <= length(columns) <= 16 ? NamedTuple{Tuple(col_names)}(Tuple(columns)) :
        DataFrame(columns, col_names; copycols = false)
    CSV.write(destination, table)
    return nothing
end

_write_arrow_table(destination::AbstractString, df::DataFrame) =
    Arrow.write(destination, df; compress = :zstd)

ParseISPwritedataCSV(
    input::Union{ParseISPtimeStatic,ParseISPtimeVarying},
    path::AbstractString;
    kwargs...,
) = _ParseISPwritedata(input, path, "csv", _write_csv_table; kwargs...)

ParseISPwritedataArrow(
    input::Union{ParseISPtimeStatic,ParseISPtimeVarying},
    path::AbstractString;
    kwargs...,
) = _ParseISPwritedata(input, path, "arrow", _write_arrow_table; kwargs...)

"""Write selected tables to CSV/Arrow in declared field order.
Static tables share `output_root` (current directory for `nothing`); both varying formats share `varying_path`, distinguished by extension.
`poe` affects only the per-POE varying names, such as `Demand_load_poe<poe>_sched`.
Without explicit `varying_fields`, `write_varying=false` writes only the unit-count schedules; an explicit selection replaces that default."""
function write_time_data(
    ts::ParseISPtimeStatic,
    tv::ParseISPtimeVarying;
    varying_path::AbstractString,
    write_static::Bool = true,
    write_varying::Bool = true,
    static_fields = nothing,
    varying_fields = nothing,
    output_root::Union{Nothing,AbstractString} = nothing,
    write_csv::Bool = true,
    write_arrow::Bool = true,
    skip_empty::Bool = false,
    overwrite::Bool = false,
    poe::Union{Nothing,Integer} = nothing,
)::Nothing
    selected_static_fields = _selected_output_fields(ts, static_fields)
    selected_varying_fields = _selected_output_fields(tv, varying_fields)
    if !write_varying && varying_fields === nothing
        selected_varying_fields = _selected_output_fields(tv, (:gen_n, :ess_n))
    end

    to_path(p) = isnothing(output_root) ? p : normpath(output_root, p)

    for (enabled, input, fields, relative_path, demand_poe) in (
        (write_static, ts, selected_static_fields, "", nothing),
        (true, tv, selected_varying_fields, varying_path, poe),
    )
        enabled || continue
        isempty(fields) && continue
        for (write_format, writer) in
            ((write_csv, ParseISPwritedataCSV), (write_arrow, ParseISPwritedataArrow))
            write_format || continue
            writer(
                input,
                to_path(relative_path);
                fields,
                skip_empty,
                overwrite,
                poe = demand_poe,
            )
        end
    end
    return nothing
end
