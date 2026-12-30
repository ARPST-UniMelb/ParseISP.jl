#src # NOTE: Purpose: Select weather grid points inside the indicative REZ boundaries and compare the two grids.
# # 2026 ISP: REZ weather-grid points
#
# The maps show which ERA5 and NASA NEX-GDDP-CMIP6 grid points fall within AEMO's indicative 2026 REZ boundaries.
# The grids have the same spacing but use different coordinates, so they can give different numbers of points for the same zone.
#
# ## AEMO reference map
#
# AEMO's reference map labels the REZ candidates and distinguishes onshore and offshore zones.
#
# [![AEMO Figure 1: 2026 REZ candidates, with zone labels and map legends](../../../assets/isp2026-rez/a3-rez-candidates-page8.png)](../../../assets/isp2026-rez/a3-rez-candidates-page8.png)
#
# *Figure 1, 2026 REZ candidates, [2026 ISP Appendix A3, p. 8](../../../../../data/ISP26/pisp-reports/a3-renewable-energy-zones.pdf#page=8). © AEMO 2026. Boundaries and generation symbols are illustrative.*
# Generation symbols show neither actual project locations nor where projects should be developed. Where a REZ is declared, its electrical boundaries are defined by that declaration.
#
# ## KML boundaries
#
# AEMO's [indicative REZ boundaries KMZ](https://www.aemo.com.au/-/media/files/major-publications/isp/2026/supporting-materials/indicative-rez-boundaries-2026-gis-data.kmz) contains the REZ polygons in `doc.kml`.
# The input workbook's [Renewable energy zones table](../reference/sources/inputs_and_assumptions/renewable-energy-zones.md) assigns each REZ to an ISP node.

using Colors, DataFrames, LibGEOS, Markdown, NaturalEarth, ParseISP, Plots, XML, ZipArchives

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP26", "pisp-downloads")
nothing #hide

# The KML lists longitude, latitude, and altitude. The selection uses longitude and latitude for every polygon part and interior ring.
# N2 New England's polygon crosses itself, so `makeValid` repairs the geometry before selecting points.

rez_spec = ParseISP.source_spec(:renewable_energy_zones, 2026)
tables =
    ParseISP.read_xlsx_sources(ParseISP.source_path(download_root, rez_spec), [rez_spec])
mapping =
    ParseISP.read_isp2026_renewable_energy_zones(ParseISP.ISP2026InputsWorkbook(tables))
node_of = Dict(row.ID => row["ISP sub-region"] for row in eachrow(mapping));

archive =
    ZipReader(read(joinpath(download_root, "indicative-rez-boundaries-2026-gis-data.kmz")))
document = parse(XML.Node, zip_readentry(archive, "doc.kml", String))
read_ring(node) =
    [parse.(Float64, split(token, ',')[1:2]) for token in split(XML.simple_value(node))]
rezs = map(XML.xpath(document, "//Placemark")) do placemark
    name = strip(XML.simple_value(only(XML.xpath(placemark, "name"))))
    parts = map(XML.xpath(placemark, ".//Polygon")) do polygon
        read_ring.(
            vcat(
                XML.xpath(polygon, "outerBoundaryIs/LinearRing/coordinates"),
                XML.xpath(polygon, "innerBoundaryIs/LinearRing/coordinates"),
            ),
        )
    end
    geometry = LibGEOS.MultiPolygon(parts)
    name == "N2 New England" && (geometry = LibGEOS.makeValid(geometry))
    (
        name = name,
        node = node_of[first(split(name))],
        geometry = geometry,
        rings = reduce(vcat, parts),
    )
end;

# Colours identify the 15 ISP nodes and are grouped by NEM state.
# [NaturalEarth.jl](https://github.com/JuliaGeo/NaturalEarth.jl) supplies the Australian basemap. The first use downloads the basemap to Julia's cache.

coast = only(
    feature.geometry for
    feature in naturalearth("50m_admin_0_countries"; version = v"5.1.2") if
    feature.ADM0_A3 == "AUS"
);
states = ("QLD", "NSW", "VIC", "SA", "TAS");
buses = sort(collect(ParseISP.ISP26_BUS_CONVENTION); by = node -> node.output_order);
nodes = [node for state in states for node in buses if node.nem_region == state];
base_colours = Dict(
    "QLD" => colorant"darkorange",
    "NSW" => colorant"royalblue",
    "VIC" => colorant"purple",
    "SA" => colorant"firebrick",
    "TAS" => colorant"forestgreen",
);
colours = Dict{String,RGB{Float64}}()
for state in states
    names = [node.name for node in nodes if node.nem_region == state]
    base = RGB(base_colours[state])
    light = weighted_color_mean(0.65, base, RGB(1, 1, 1))
    dark = weighted_color_mean(0.6, base, RGB(0, 0, 0))
    gradient = cgrad([light, base, dark])
    positions =
        length(names) == 1 ? [0.5] : [0.0; range(0.5, 1; length = length(names) - 1)]
    for (name, position) in zip(names, positions)
        colours[name] = RGB(gradient[position])
    end
end
nothing #hide
coordinates = [point for rez in rezs for ring in rez.rings for point in ring];
west, east = extrema(first.(coordinates));
south, north = extrema(last.(coordinates));

function base_map(title)
    return plot(
        coast;
        fillcolor = :whitesmoke,
        linecolor = :grey30,
        linewidth = 0.7,
        label = "",
        aspect_ratio = :equal,
        xlims = (west - 0.5, east + 0.5),
        ylims = (south - 0.5, north + 0.5),
        widen = false,
        grid = false,
        xlabel = "Longitude (° E)",
        ylabel = "Latitude (° N)",
        title = title,
        size = (800, 1100),
        dpi = 300,
        margin = 2Plots.mm,
        left_margin = 8Plots.mm,
        legend = :topleft,
        legendfontsize = 9,
    )
end

boundary_figure = base_map("2026 REZ KML boundaries")
for node in nodes
    rings = [ring for rez in rezs if rez.node == node.name for ring in rez.rings]
    longitudes, latitudes = Float64[], Float64[]
    for ring in rings
        append!(longitudes, first.(ring))
        push!(longitudes, NaN)
        append!(latitudes, last.(ring))
        push!(latitudes, NaN)
    end
    plot!(
        boundary_figure,
        longitudes,
        latitudes;
        color = colours[node.name],
        linewidth = 1,
        label = node.name,
    )
end
boundary_figure

# The workbook assigns no REZ to GG or MEL, so neither node has boundaries on this map.
#
# ## Select weather-grid points
#
# The regular [ERA5](https://confluence.ecmwf.int/spaces/CKB/pages/65237704/ERA5%2BWhat%2Bis%2Bthe%2Bspatial%2Breference) grid used here has 0.25° spacing, with longitudes such as 145.000, 145.250, and 145.500° E.
# [NASA NEX-GDDP-CMIP6](https://docs.openveda.cloud/user-guide/notebooks/veda-operations/generate-cmip6-virtual-zarr-historical.html) uses the same spacing, with longitudes such as 145.125, 145.375, and 145.625° E.
# The NASA points are offset from ERA5 by 0.125° in latitude and longitude, so use the coordinate arrays in the weather files to extract data.
#
# The selection includes points inside each REZ and on its boundary, with points inside any polygon hole excluded.

function point_mesh(rez, offset)
    coordinates = reduce(vcat, rez.rings)
    west, east = extrema(first.(coordinates))
    south, north = extrema(last.(coordinates))
    longitudes = (offset+0.25*ceil((west-offset)/0.25)):0.25:east
    latitudes = (offset+0.25*ceil((south-offset)/0.25)):0.25:north
    return [
        (lon, lat) for lat in latitudes for
        lon in longitudes if LibGEOS.covers(rez.geometry, LibGEOS.Point(lon, lat))
    ]
end

function point_map(meshes, title)
    figure = base_map(title)
    for node in nodes
        points = [
            point for (rez, mesh) in zip(rezs, meshes) if rez.node == node.name for
            point in mesh
        ]
        scatter!(
            figure,
            first.(points),
            last.(points);
            color = colours[node.name],
            markersize = 2,
            markerstrokewidth = 0,
            label = node.name,
        )
    end
    return figure
end
nothing #hide

# ### ERA5

era5 = point_mesh.(rezs, 0.0);
point_map(era5, "ERA5 points inside 2026 REZ boundaries")

# ### NASA NEX-GDDP-CMIP6

nasa = point_mesh.(rezs, 0.125);
point_map(nasa, "NASA NEX-GDDP-CMIP6 points inside 2026 REZ boundaries")

# ### Point counts by REZ
#
# The table gives the number of points in each REZ for both grids.

point_counts = DataFrame([
    (REZ = rez.name, ERA5 = length(era5_points), NASA = length(nasa_points)) for
    (rez, era5_points, nasa_points) in zip(rezs, era5, nasa)
]);
point_counts

#-

empty_rezs = [row.REZ for row in eachrow(point_counts) if iszero(row.NASA)];
if !isempty(empty_rezs)
    Markdown.parse(
        "!!! note\n    No NASA grid points fall within $(join(empty_rezs, ", ", " or ")) at this spacing.",
    )
end
