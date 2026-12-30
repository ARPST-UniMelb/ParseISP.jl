function manifest_trace_family(path)
    normalized = replace(path, '\\' => '/')
    (
        occursin(r"(^|/)solar_\d{4}/", normalized) ||
        occursin("Solar traces/solar/", normalized)
    ) && return "Solar availability"
    (
        occursin(r"(^|/)wind_\d{4}/", normalized) ||
        occursin("Wind traces/wind/", normalized)
    ) && return "Wind availability"
    occursin(r"^(NSW|QLD|VIC|SA|TAS)_RefYear_\d{4}_", normalized) &&
        return "Regional demand components"
    (startswith(normalized, "demand_") || occursin("/Traces/demand/", normalized)) &&
        return "Demand"
    occursin("/Traces/dnsp/", normalized) && return "DNSP"
    occursin("/Traces/gas/", normalized) && return "Gas"
    (startswith(normalized, "hydro/") || occursin("/Traces/hydro/", normalized)) &&
        return "Hydro"
    occursin("/Traces/load_subtractor/", normalized) && return "Load subtractor"
    occursin("/Traces/rooftop PV/", normalized) && return "Rooftop PV"
    occursin("/timeslice/", normalized) && return "Timeslice"
    return nothing
end

function manifest_reference_year(path)
    matched = match(r"RefYear_?(\d{4})", path)
    matched !== nothing && return parse(Int, matched.captures[1])
    matched = match(r"_(\d{4})_POE\d+\.csv$", path)
    return matched === nothing ? nothing : parse(Int, matched.captures[1])
end

function compact_years(years)
    values = sort!(collect(years))
    ranges = String[]
    first_year = last_year = first(values)
    for year in values[2:end]
        if year == last_year + 1
            last_year = year
        else
            push!(
                ranges,
                first_year == last_year ? "$first_year" : "$first_year-$last_year",
            )
            first_year = last_year = year
        end
    end
    push!(ranges, first_year == last_year ? "$first_year" : "$first_year-$last_year")
    return join(ranges, ", ")
end

"""Reference years, archives, and files of each trace family in a source manifest."""
function reference_year_inventory(manifest)
    years = Dict{String,Set{Int}}()
    archives = Dict{String,Set{String}}()
    files = Dict{String,Int}()
    for entry in manifest
        entry isa ParseISP.ArchiveSourceManifestEntry || continue
        for file in entry.files
            family = manifest_trace_family(file)
            year = manifest_reference_year(file)
            (family === nothing || year === nothing) && continue
            push!(get!(years, family, Set{Int}()), year)
            push!(get!(archives, family, Set{String}()), entry.archive)
            files[family] = get(files, family, 0) + 1
        end
    end
    return DataFrame([
        (
            trace_family = family,
            reference_years = compact_years(years[family]),
            archives = length(archives[family]),
            files = files[family],
        ) for family in sort!(collect(keys(years)))
    ])
end
