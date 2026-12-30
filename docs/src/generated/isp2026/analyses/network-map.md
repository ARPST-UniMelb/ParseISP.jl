```@meta
EditURL = "../../../../literate/isp2026/analysis/network_map.jl"
```

# 2026 ISP: Subregions and reference-node network

AEMO represents the NEM as 15 subregions, each a node in the ISP model.
The 2026 ISP Inputs and Assumptions Workbook names each node's reference substation and voltage in the [Sub-regional reference nodes table](../reference/sources/inputs_and_assumptions/network-representation.md#Sub-regional-reference-nodes) (`Network representation!B26:D41`).

## Original AEMO figure

[![Original Figure 76, ISP sub-regional model, extracted from the 2025 IASR PDF](../../../assets/isp2026-network/iasr-figure76.jpg)](../../../assets/isp2026-network/iasr-figure76.jpg)

*Figure 76, ISP sub-regional model. Source: [2025 Inputs, Assumptions and Scenarios Report, p. 179](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=179). © AEMO 2025.*

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
using Colors, DataFrames, LibGEOS, NaturalEarth, ParseISP, Plots, XML, ZipArchives

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP26", "pisp-downloads")
````

```@raw html
</details>
```

## Subregional boundaries and flow paths

`download_assets(ISP26(); outdir = download_root)` downloads the subregional boundaries in KMZ format with the other 2026 reference assets.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
archive = ZipReader(
    read(joinpath(download_root, "indicative-subregional-boundaries-2026-gis-data.kmz")),
)
document = parse(XML.Node, zip_readentry(archive, "doc.kml", String))
read_ring(node) =
    [parse.(Float64, split(token, ',')[1:2]) for token in split(XML.simple_value(node))]
subregions = map(XML.xpath(document, "//Placemark")) do placemark
    name = strip(XML.simple_value(only(XML.xpath(placemark, "name"))))
    parts = map(XML.xpath(placemark, ".//Polygon")) do polygon
        read_ring.(
            vcat(
                XML.xpath(polygon, "outerBoundaryIs/LinearRing/coordinates"),
                XML.xpath(polygon, "innerBoundaryIs/LinearRing/coordinates"),
            ),
        )
    end
    (name = name, parts = parts)
end;
states = ("QLD", "NSW", "VIC", "SA", "TAS");
nodes = [
    node for state in states for
    node in ParseISP.ISP26_BUS_CONVENTION if node.nem_region == state
];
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
    gradient = cgrad([
        weighted_color_mean(0.65, base, RGB(1, 1, 1)),
        base,
        weighted_color_mean(0.6, base, RGB(0, 0, 0)),
    ])
    positions =
        length(names) == 1 ? [0.5] : [0.0; range(0.5, 1; length = length(names) - 1)]
    for (name, position) in zip(names, positions)
        colours[name] = RGB(gradient[position])
    end
end
bus_by_name = Dict(node.name => node for node in nodes);
line_pairs =
    unique([(line.bus_from, line.bus_to) for line in ParseISP.ISP26_LINE_CONVENTION]);
coast = only(
    feature.geometry for
    feature in naturalearth("50m_admin_0_countries"; version = v"5.1.2") if
    feature.ADM0_A3 == "AUS"
);
coordinates = [
    point for region in subregions for part in region.parts for ring in part for
    point in ring
];
west, east = extrema(first.(coordinates));
south, north = extrema(last.(coordinates));

function network_map(;
    xlims = (west - 0.5, east + 0.5),
    ylims = (south - 0.5, north + 0.5),
    size = (800, 1100),
    labels = true,
)
    figure = plot(
        coast;
        fillcolor = :whitesmoke,
        linecolor = :grey50,
        linewidth = 0.5,
        label = "",
        aspect_ratio = :equal,
        xlims,
        ylims,
        size,
        dpi = 300,
        widen = false,
        grid = false,
        legend = false,
        xlabel = "Longitude (° E)",
        ylabel = "Latitude (° N)",
        margin = 4Plots.mm,
    )
    for region in subregions
        geometry = LibGEOS.MultiPolygon(region.parts)
        plot!(
            figure,
            geometry;
            fillcolor = colours[region.name],
            fillalpha = 0.35,
            linecolor = colours[region.name],
            linewidth = 0.8,
            label = "",
        )
        if labels
            x, y = LibGEOS.GeoInterface.coordinates(LibGEOS.pointOnSurface(geometry))
            label_x, label_y, alignment = x, y, :center
            if region.name == "GG"
                label_x = LibGEOS.getXMax(geometry) + 0.6
                alignment = :left
            elseif region.name == "SESA"
                label_x = LibGEOS.getXMin(geometry) - 0.6
                label_y = LibGEOS.getYMin(geometry) + 0.35
                alignment = :right
            elseif region.name in ("MEL", "SEV")
                label_y = LibGEOS.getYMin(geometry) - 0.5
            elseif region.name == "SNW"
                label_y -= 0.55
            end
            if region.name in ("GG", "MEL", "SEV", "SESA")
                arrow_x =
                    label_x +
                    (region.name == "GG" ? -0.2 : region.name == "SESA" ? 0.2 : 0.0)
                arrow_y = label_y + (region.name in ("GG", "SESA") ? 0.0 : 0.25)
                edge_x, edge_y = LibGEOS.GeoInterface.coordinates(
                    first(LibGEOS.nearestPoints(geometry, LibGEOS.Point(arrow_x, arrow_y))),
                )
                distance = hypot(edge_x - arrow_x, edge_y - arrow_y)
                ux, uy = (edge_x - arrow_x) / distance, (edge_y - arrow_y) / distance
                head_length = min(0.16, distance / 2)
                head_width = head_length / 2
                base_x, base_y = edge_x - head_length * ux, edge_y - head_length * uy
                plot!(
                    figure,
                    [arrow_x, base_x],
                    [arrow_y, base_y];
                    color = colours[region.name],
                    linewidth = 0.9,
                    label = "",
                )
                plot!(
                    figure,
                    Plots.Shape(
                        [edge_x, base_x + head_width * uy, base_x - head_width * uy],
                        [edge_y, base_y - head_width * ux, base_y + head_width * ux],
                    );
                    fillcolor = colours[region.name],
                    linecolor = colours[region.name],
                    fillalpha = 1,
                    linewidth = 0.5,
                    label = "",
                )
            end
            annotate!(figure, label_x, label_y, text(region.name, 9, :black, alignment))
        end
    end
    for (from_name, to_name) in line_pairs
        from_bus, to_bus = bus_by_name[from_name], bus_by_name[to_name]
        plot!(
            figure,
            [from_bus.longitude, to_bus.longitude],
            [from_bus.latitude, to_bus.latitude];
            color = :black,
            linewidth = 1.1,
            label = "",
        )
    end
    scatter!(
        figure,
        [node.longitude for node in nodes],
        [node.latitude for node in nodes];
        color = :black,
        markersize = 2.5,
        label = "",
    )
    return figure
end

network_map()
````

```@raw html
</details>
```

![](network-map-fig-1.png)

The subregion boundaries come from AEMO's [indicative subregional boundaries KMZ](https://www.aemo.com.au/-/media/files/major-publications/isp/2026/supporting-materials/indicative-subregional-boundaries-2026-gis-data.kmz).
AEMO's other GIS dataset, the indicative REZ boundaries, is mapped in [REZ weather-grid points](rez-weather-points.md).
[NaturalEarth.jl](https://github.com/JuliaGeo/NaturalEarth.jl) supplies the country basemap.
Black dots mark the model reference substations at the coordinates stored in ParseISP, which locate each named site in Geoscience Australia's National Electricity Infrastructure substation layer ([DOI 10.26186/150022](https://doi.org/10.26186/150022)).
Each black line connects two reference substations to show the [transmission corridor](../../shared/source-material/network-and-transmission.md) between their subregions.
The workbook's [Sub-regional flow-path representation table](../reference/sources/inputs_and_assumptions/network-representation.md#Sub-regional-flow-path-representation) gives the AEMO flow paths and their circuits. ParseISP represents those flow paths as [baseline lines in `Line.csv`](../reference/output-tables.md#Line).

## Reference substations and coordinates

Latitude and longitude are in degrees (GDA2020).

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
reference_nodes = DataFrame([
    (
        node = row.name,
        reference_substation = row.reference_node,
        latitude = row.latitude,
        longitude = row.longitude,
    ) for
    row in sort(collect(ParseISP.ISP26_BUS_CONVENTION); by = row -> row.output_order)
]);
DataFrame([name => string.(column) for (name, column) in pairs(eachcol(reference_nodes))])
````

```@raw html
</details>
```

| node | reference_substation | latitude | longitude |
|:--|:--|:--|:--|
| NQ | Ross 275 kV | -19.40447583 | 146.72660944 |
| CQ | Broadsound 275 kV | -22.82070323 | 149.40396673 |
| GG | Calliope River 275 kV | -23.85591742 | 151.19238386 |
| SQ | South Pine 275 kV | -27.32353959 | 152.97009811 |
| NNSW | Armidale 330 kV | -30.53268609 | 151.71300103 |
| CNSW | Wellington 330 kV | -32.52715739 | 148.96317058 |
| SNW | Sydney West 330 kV | -33.81606379 | 150.82795192 |
| SNSW | Canberra 330 kV | -35.21877263 | 148.99633658 |
| MEL | Thomastown 66 kV | -37.69368593 | 145.00993492 |
| SEV | Hazelwood 500 kV | -38.28115895 | 146.42834713 |
| WNV | Moorabool 220 kV | -38.03698679 | 144.29681453 |
| TAS | George Town 220 kV | -41.1285545 | 146.88533268 |
| CSA | Torrens Island 66 kV | -34.80784814 | 138.52315881 |
| SESA | South East 132 kV | -37.73334959 | 140.84043367 |
| NSA | Davenport 275 kV | -32.53699598 | 137.8130075 |


## Line endpoint coordinates

The baseline `Line.latitude` and `Line.longitude` columns each give the coordinates of the two endpoint buses as a string, in `id_bus_from;id_bus_to` order.
`Line.length` is the great-circle distance in km between the same two reference substations.

```@raw html
<details class="source-code"><summary>Show source code</summary>
```

````julia
line_endpoints = DataFrame([
    (
        line = row.source_name,
        from_lat = bus_by_name[row.bus_from].latitude,
        from_lon = bus_by_name[row.bus_from].longitude,
        to_lat = bus_by_name[row.bus_to].latitude,
        to_lon = bus_by_name[row.bus_to].longitude,
    ) for row in ParseISP.ISP26_LINE_CONVENTION
]);
DataFrame([name => string.(column) for (name, column) in pairs(eachcol(line_endpoints))])
````

```@raw html
</details>
```

| line | from_lat | from_lon | to_lat | to_lon |
|:--|:--|:--|:--|:--|
| CQ-NQ | -22.82070323 | 149.40396673 | -19.40447583 | 146.72660944 |
| CQ-GG | -22.82070323 | 149.40396673 | -23.85591742 | 151.19238386 |
| SQ-CQ | -27.32353959 | 152.97009811 | -22.82070323 | 149.40396673 |
| NNSW-SQ | -30.53268609 | 151.71300103 | -27.32353959 | 152.97009811 |
| NNSW-SQ (Terranora) | -30.53268609 | 151.71300103 | -27.32353959 | 152.97009811 |
| CNSW-NNSW | -32.52715739 | 148.96317058 | -30.53268609 | 151.71300103 |
| CNSW-SNW-NTH | -32.52715739 | 148.96317058 | -33.81606379 | 150.82795192 |
| CNSW-SNW-STH | -32.52715739 | 148.96317058 | -33.81606379 | 150.82795192 |
| SNSW-CNSW | -35.21877263 | 148.99633658 | -32.52715739 | 148.96317058 |
| SNSW-CSA | -35.21877263 | 148.99633658 | -34.80784814 | 138.52315881 |
| WNV-SNSW | -38.03698679 | 144.29681453 | -35.21877263 | 148.99633658 |
| MEL-WNV | -37.69368593 | 145.00993492 | -38.03698679 | 144.29681453 |
| SEV-MEL | -38.28115895 | 146.42834713 | -37.69368593 | 145.00993492 |
| TAS-SEV | -41.1285545 | 146.88533268 | -38.28115895 | 146.42834713 |
| WNV-SESA | -38.03698679 | 144.29681453 | -37.73334959 | 140.84043367 |
| WNV-CSA (Murraylink) | -38.03698679 | 144.29681453 | -34.80784814 | 138.52315881 |
| SESA-CSA | -37.73334959 | 140.84043367 | -34.80784814 | 138.52315881 |
| CSA-NSA | -34.80784814 | 138.52315881 | -32.53699598 | 137.8130075 |


The two CNSW–SNW lines share a pair of endpoints, as do NNSW–SQ and NNSW–SQ (Terranora). Each line keeps its own identity and limits.
Candidate augmentations, including Project Marinus, have blank coordinate strings.

## Reading the AEMO figure

Figure 76 draws flow paths as short schematic markers between subregions. The map above draws each corridor between reference substation coordinates, so its layout differs.
