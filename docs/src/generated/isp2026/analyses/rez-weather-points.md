```@meta
EditURL = "../../../../literate/isp2026/analysis/rez_weather_points.jl"
```

# 2026 ISP: REZ weather-grid points

The maps show which ERA5 and NASA NEX-GDDP-CMIP6 grid points fall within AEMO's indicative 2026 REZ boundaries.
The grids have the same spacing but use different coordinates, so they can give different numbers of points for the same zone.

## AEMO reference map

AEMO's reference map labels the REZ candidates and distinguishes onshore and offshore zones.

[![AEMO Figure 1: 2026 REZ candidates, with zone labels and map legends](../../../assets/isp2026-rez/a3-rez-candidates-page8.png)](../../../assets/isp2026-rez/a3-rez-candidates-page8.png)

*Figure 1, 2026 REZ candidates, [2026 ISP Appendix A3, p. 8](../../../../../data/ISP26/pisp-reports/a3-renewable-energy-zones.pdf#page=8). © AEMO 2026. Boundaries and generation symbols are illustrative.*
Generation symbols show neither actual project locations nor where projects should be developed. Where a REZ is declared, its electrical boundaries are defined by that declaration.

## KML boundaries

AEMO's [indicative REZ boundaries KMZ](https://www.aemo.com.au/-/media/files/major-publications/isp/2026/supporting-materials/indicative-rez-boundaries-2026-gis-data.kmz) contains the REZ polygons in `doc.kml`.
The input workbook's [Renewable energy zones table](../reference/sources/inputs_and_assumptions/renewable-energy-zones.md) assigns each REZ to an ISP node.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
using Colors, DataFrames, LibGEOS, Markdown, NaturalEarth, ParseISP, Plots, XML, ZipArchives

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP26", "pisp-downloads")
````

```@raw html
</details>
```

The KML lists longitude, latitude, and altitude. The selection uses longitude and latitude for every polygon part and interior ring.
N2 New England's polygon crosses itself, so `makeValid` repairs the geometry before selecting points.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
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
````

```@raw html
</details>
```

Colours identify the 15 ISP nodes and are grouped by NEM state.
[NaturalEarth.jl](https://github.com/JuliaGeo/NaturalEarth.jl) supplies the Australian basemap. The first use downloads the basemap to Julia's cache.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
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
````

```@raw html
</details>
```

![](rez-weather-points-fig-1.png)

The workbook assigns no REZ to GG or MEL, so neither node has boundaries on this map.

## Select weather-grid points

The regular [ERA5](https://confluence.ecmwf.int/spaces/CKB/pages/65237704/ERA5%2BWhat%2Bis%2Bthe%2Bspatial%2Breference) grid used here has 0.25° spacing, with longitudes such as 145.000, 145.250, and 145.500° E.
[NASA NEX-GDDP-CMIP6](https://docs.openveda.cloud/user-guide/notebooks/veda-operations/generate-cmip6-virtual-zarr-historical.html) uses the same spacing, with longitudes such as 145.125, 145.375, and 145.625° E.
The NASA points are offset from ERA5 by 0.125° in latitude and longitude, so use the coordinate arrays in the weather files to extract data.

The selection includes points inside each REZ and on its boundary, with points inside any polygon hole excluded.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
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
````

```@raw html
</details>
```

### ERA5

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
era5 = point_mesh.(rezs, 0.0);
point_map(era5, "ERA5 points inside 2026 REZ boundaries")
````

```@raw html
</details>
```

![](rez-weather-points-fig-2.png)

### NASA NEX-GDDP-CMIP6

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
nasa = point_mesh.(rezs, 0.125);
point_map(nasa, "NASA NEX-GDDP-CMIP6 points inside 2026 REZ boundaries")
````

```@raw html
</details>
```

![](rez-weather-points-fig-3.png)

### Point counts by REZ

The table gives the number of points in each REZ for both grids.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
point_counts = DataFrame([
    (REZ = rez.name, ERA5 = length(era5_points), NASA = length(nasa_points)) for
    (rez, era5_points, nasa_points) in zip(rezs, era5, nasa)
]);
point_counts
````

```@raw html
</details>
```

| REZ | ERA5 | NASA |
|:--|--:|--:|
| Q1 Far North QLD | 34 | 32 |
| Q2 North Qld Clean Energy Hub | 180 | 182 |
| Q3 Northern Qld | 16 | 13 |
| Q4 Isaac | 27 | 27 |
| Q5 Barcaldine | 36 | 33 |
| Q6 Fitzroy | 35 | 34 |
| Q7 Wide Bay | 22 | 20 |
| Q8 Darling Downs | 84 | 87 |
| Q9 Banana | 78 | 77 |
| Q10 Collinsville | 47 | 48 |
| N1 North West NSW | 36 | 33 |
| N2 New England | 22 | 25 |
| N3 Central-West Orana | 31 | 31 |
| N4 Broken Hill | 43 | 46 |
| N5 South West NSW | 44 | 43 |
| N6 Wagga Wagga | 16 | 16 |
| N7 Tumut | 22 | 21 |
| N8 Cooma-Monaro | 6 | 8 |
| N9 Hunter-Central Coast | 10 | 11 |
| N10 Hunter Coast | 3 | 2 |
| N11 Illawarra Coast | 1 | 1 |
| N12 Illawarra | 1 | 0 |
| N13 South Cobar | 19 | 19 |
| V1 North West VIC | 5 | 5 |
| V2 Central Highlands VIC | 6 | 4 |
| V3 Western | 8 | 10 |
| V4 Western | 5 | 8 |
| V5 South West | 3 | 5 |
| V6 Gippsland Onshore | 2 | 2 |
| V7 Central North VIC | 2 | 4 |
| V8 Gippsland Offshore | 24 | 25 |
| V9 Southern Ocean | 1 | 2 |
| S1 South East SA | 41 | 44 |
| S2 Riverland | 6 | 6 |
| S3 Mid-North SA | 41 | 43 |
| S4 Yorke Peninsula | 14 | 12 |
| S5 Northern SA | 19 | 18 |
| S6 Roxby Downs | 35 | 35 |
| S7 Eastern Eyre Peninsula | 22 | 26 |
| S8 Western Eyre Peninsula | 15 | 19 |
| T1 North-East Tasmania | 9 | 8 |
| T2 North-West Tasmania | 27 | 25 |
| T3 Central Highlands | 19 | 20 |
| T4 North Tasmania Coast | 11 | 13 |


```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
empty_rezs = [row.REZ for row in eachrow(point_counts) if iszero(row.NASA)];
if !isempty(empty_rezs)
    Markdown.parse(
        "!!! note\n    No NASA grid points fall within $(join(empty_rezs, ", ", " or ")) at this spacing.",
    )
end
````

```@raw html
</details>
```

!!! note
    No NASA grid points fall within N12 Illawarra at this spacing.
